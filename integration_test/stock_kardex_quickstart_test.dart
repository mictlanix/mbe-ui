import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/app/app.dart';
import 'package:mbe_ui/app/router/app_router.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/inventory/data/kardex_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/stock_analytics_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/stock_repository_impl.dart';
import 'package:mbe_ui/features/inventory/domain/entities/kardex.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';
import 'package:mbe_ui/features/inventory/presentation/stock/stock_list_screen.dart';

/// Spec 087's Existencias and Kardex in the REAL app (macOS desktop) against
/// a live mbe-api (task T032): open Existencias, pick Por reabastecer, set a
/// past day, open a row's kardex, page it, then open Reportes › Inventario ›
/// Kardex.
///
///   caffeinate -dims flutter test \
///     integration_test/stock_kardex_quickstart_test.dart -d macos \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env
///
/// Needs `MBE_POS_*` (the administrator; W = its point-of-sale warehouse).
/// **Read-only: it writes nothing.** The past day is the first of this month
/// (of last month on the 1st), picked in the date picker. The row is the
/// first Por reabastecer row of that day whose product still has stock in W
/// today (the product view lists only those), preferring one with more than
/// a page of kardex rows in the last 30 days. When its kardex fits one page,
/// the range is widened to 365 days through the address, and failing that
/// the warehouse's busiest product is opened instead.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPass = String.fromEnvironment('MBE_POS_PASSWORD');

const _wide = Size(1400, 1000);

/// How many Por reabastecer rows the row discovery reads.
const _scan = 10;

enum _Outcome { pass, fail, skip }

class _Result {
  _Result(this.name, this.outcome, this.detail);
  final String name;
  final _Outcome outcome;
  final String detail;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('Existencias and Kardex walkthrough (real app, live mbe-api)', (
    tester,
  ) async {
    if (_adminUser.isEmpty || _adminPass.isEmpty) {
      markTestSkipped('MBE_POS_USERNAME/_PASSWORD dart-defines are required.');
      return;
    }

    // Frame watchdog (as in 071/086): when the app window is not frontmost,
    // macOS can stop delivering frames and every pump then waits forever.
    // Drives a frame by hand after ~1.5 s without one; changes nothing when
    // frames flow.
    var kicks = 0;
    var lastTs = binding.currentSystemFrameTimeStamp;
    var lastWall = DateTime.now();
    DateTime? stalledSince;
    final watchdog = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final ts = binding.currentSystemFrameTimeStamp;
      final now = DateTime.now();
      if (ts != lastTs) {
        lastTs = ts;
        lastWall = now;
      }
      if (!binding.hasScheduledFrame ||
          binding.schedulerPhase != SchedulerPhase.idle) {
        stalledSince = null;
        return;
      }
      stalledSince ??= now;
      if (now.difference(stalledSince!) < const Duration(milliseconds: 1500)) {
        return;
      }
      final raw = lastTs + now.difference(lastWall);
      lastTs = raw;
      lastWall = now;
      stalledSince = null;
      kicks++;
      binding.handleBeginFrame(raw);
      binding.handleDrawFrame();
    });
    addTearDown(() {
      watchdog.cancel();
      // ignore: avoid_print
      print('QS: frame watchdog drove $kicks frame(s)');
    });

    void note(String text) {
      // ignore: avoid_print
      print('QS: $text');
    }

    // ------------------------------------------------------------------
    // API side (independent of the app's own session; reads only)
    // ------------------------------------------------------------------
    final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
    final auth = AuthRepositoryImpl(dio);
    final token = await auth.login(username: _adminUser, password: _adminPass);
    dio.options.headers['Authorization'] = 'Bearer $token';
    final me = await auth.me();
    final w = me.settings?.pointSaleWarehouseId;
    if (w == null) {
      markTestSkipped('the admin account has no point-of-sale warehouse.');
      return;
    }
    final stockRepo = StockAnalyticsRepositoryImpl(dio);
    final kardexRepo = KardexRepositoryImpl(dio);
    final productStock = StockRepositoryImpl(dio);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final pastDay = today.day > 1
        ? DateTime(today.year, today.month)
        : DateTime(today.year, today.month - 1);
    final yearAgo = DateTime(today.year, today.month, today.day - 364);

    final reorderToday = await stockRepo.list(
      StockAnalyticsQuery(warehouseId: w, view: StockView.reorder),
      today,
    );
    final reorderPast = await stockRepo.list(
      StockAnalyticsQuery(
        warehouseId: w,
        view: StockView.reorder,
        asOf: pastDay,
      ),
      today,
    );

    // The row whose kardex is opened: still stocked in W today, preferring
    // more than a page of rows in the default 30 days.
    StockPair? row;
    var rowKardexTotal = 0;
    for (final p in reorderPast.items.take(_scan)) {
      final ps = await productStock.product(p.productId);
      if (!ps.warehouses.any((r) => r.warehouseId == w)) continue;
      final k = await kardexRepo.page(
        KardexSelection.initial(
          today: today,
        ).copyWith(productId: () => p.productId, warehouseId: () => w),
      );
      if (row == null || k.total > rowKardexTotal) {
        row = p;
        rowKardexTotal = k.total;
      }
      if (rowKardexTotal > kardexPageSize) break;
    }
    note(
      'W$w; reorder today ${reorderToday.total}, at $pastDay '
      '${reorderPast.total}; row '
      '${row == null ? 'none' : '"${row.productCode}" ($rowKardexTotal kardex rows in 30 days)'}',
    );

    // ------------------------------------------------------------------
    // App boot (mirrors lib/main.dart)
    // ------------------------------------------------------------------
    await initializeDateFormatting();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await TokenStorage().clear();

    tester.view.physicalSize = _wide;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const App(),
      ),
    );

    ProviderContainer container() =>
        ProviderScope.containerOf(tester.element(find.byType(App)));
    GoRouter router() => container().read(goRouterProvider);
    Uri uri() => currentRouteUri(router());
    String location() => uri().path;
    ListQuery query() => ListQuery.fromUri(uri());

    // ------------------------------------------------------------------
    // Harness helpers
    // ------------------------------------------------------------------
    Future<void> pumpFor(Duration d) async {
      final end = DateTime.now().add(d);
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> pumpUntilTrue(
      bool Function() cond,
      String what, {
      Duration timeout = const Duration(seconds: 60),
    }) async {
      final end = DateTime.now().add(timeout);
      while (true) {
        await tester.pump(const Duration(milliseconds: 100));
        if (cond()) return;
        if (DateTime.now().isAfter(end)) {
          throw TestFailure('Timed out waiting for: $what');
        }
      }
    }

    Future<void> pumpUntil(Finder f, {Duration? timeout}) => pumpUntilTrue(
      () => f.evaluate().isNotEmpty,
      '$f',
      timeout: timeout ?? const Duration(seconds: 60),
    );

    Finder byKey(String k) => find.byKey(Key(k));
    Finder inKey(String key, Finder f) =>
        find.descendant(of: byKey(key), matching: f);
    Finder keyPrefixed(String prefix) => find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith(prefix),
    );
    bool spinning() =>
        find.byType(CircularProgressIndicator).evaluate().isNotEmpty;

    Future<void> tapFinder(Finder f) async {
      await pumpUntil(f);
      await tester.ensureVisible(f.first);
      await pumpFor(const Duration(milliseconds: 300));
      await pumpUntil(f.hitTestable());
      await tester.tap(f.hitTestable().first);
      await pumpFor(const Duration(milliseconds: 400));
    }

    Future<void> tapKey(String k) => tapFinder(byKey(k));

    Future<void> login(String user, String pass) async {
      await pumpUntilTrue(
        () => byKey('login_username_field').hitTestable().evaluate().isNotEmpty,
        'login screen',
      );
      await tester.enterText(byKey('login_username_field').hitTestable(), user);
      await tester.enterText(byKey('login_password_field').hitTestable(), pass);
      await pumpFor(const Duration(milliseconds: 200));
      await tester.tap(byKey('login_password_field').hitTestable());
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await pumpUntilTrue(
        () => byKey('login_username_field').evaluate().isEmpty,
        'login to finish',
      );
      await pumpFor(const Duration(seconds: 1));
    }

    Future<void> recover() async {
      for (var i = 0; i < 4; i++) {
        final dlg = find.byType(Dialog);
        if (dlg.evaluate().isEmpty) break;
        Navigator.of(tester.element(dlg.first), rootNavigator: true).pop();
        await pumpFor(const Duration(milliseconds: 400));
      }
      final ex = tester.takeException();
      if (ex != null) note('swallowed exception: ${_short(ex)}');
    }

    final results = <_Result>[];
    Future<void> step(String name, Future<void> Function() body) async {
      try {
        await body().timeout(const Duration(minutes: 4));
        final ex = tester.takeException();
        if (ex != null) throw TestFailure('framework exception: ${_short(ex)}');
        results.add(_Result(name, _Outcome.pass, 'ok'));
      } on _Skip catch (s) {
        results.add(_Result(name, _Outcome.skip, s.why));
      } catch (e) {
        note('failed at ${uri()}');
        await recover();
        results.add(_Result(name, _Outcome.fail, _short(e)));
      }
      // ignore: avoid_print
      print(
        'QS-STEP ${results.last.outcome.name.toUpperCase()} '
        '${results.last.name} :: ${results.last.detail}',
      );
    }

    /// Scrolls the side navigation until [key] is built.
    Future<void> revealNav(String key) async {
      if (byKey(key).evaluate().isNotEmpty) return;
      final nav = find
          .ancestor(
            of: keyPrefixed('nav_dest_').first,
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(byKey(key), 200, scrollable: nav);
      await pumpFor(const Duration(milliseconds: 300));
    }

    /// The stock table shows [code] (the list for the current address has
    /// arrived) and nothing is loading.
    Future<void> waitForStockRow(String code) async {
      await pumpUntil(inKey('stock_table', find.text(code)));
      await pumpUntilTrue(() => !spinning(), 'the stock list to settle');
      await pumpFor(const Duration(milliseconds: 600));
    }

    Future<void> waitForKardex() async {
      await pumpUntilTrue(
        () =>
            !spinning() &&
            byKey('kardex_summary').evaluate().isNotEmpty &&
            byKey('kardex_table').evaluate().isNotEmpty,
        'the kardex loaded (now ${uri()})',
      );
      await pumpFor(const Duration(milliseconds: 600));
    }

    String dateText(KardexEntry e) =>
        container().read(formattersProvider).display.dateTime(e.date);

    // ------------------------------------------------------------------
    // Steps
    // ------------------------------------------------------------------
    await login(_adminUser, _adminPass);

    await step('1 open Existencias from the side navigation', () async {
      await revealNav('nav_dest_inventory-stock');
      await tapKey('nav_dest_inventory-stock');
      await pumpUntilTrue(
        () => location() == stockPath,
        'Existencias (now ${uri()})',
      );
      await pumpUntil(byKey('stock_table'));
      await pumpUntil(byKey('stock_view_reorder'));
      await pumpUntilTrue(() => !spinning(), 'Existencias to settle');
      note('opened on ${uri()}');
    });

    await step('2 pick Por reabastecer: the address and the rows', () async {
      if (reorderToday.items.isEmpty) {
        throw _Skip('W$w has nothing to reorder today');
      }
      await tapKey('stock_view_reorder');
      await pumpUntilTrue(
        () => query().facet('show') == StockView.reorder.url,
        'show=reorder (now ${uri()})',
      );
      await waitForStockRow(reorderToday.items.first.productCode);
      expect(
        tester.widget<ChoiceChip>(byKey('stock_view_reorder')).selected,
        isTrue,
      );
      for (final p in reorderToday.items.take(5)) {
        expect(inKey('stock_table', find.text(p.productCode)), findsWidgets);
      }
      note('${reorderToday.total} to reorder; ${uri()}');
    });

    await step(
      '3 set a past day (${formatIsoDate(pastDay)}) in the date picker',
      () async {
        if (reorderPast.items.isEmpty) {
          throw _Skip('W$w had nothing to reorder on $pastDay');
        }
        // Al día sits in the filter panel.
        await tapKey('stock_filter_button');
        await tapKey('stock_as_of');
        await pumpUntil(find.byType(CalendarDatePicker));
        final loc = MaterialLocalizations.of(
          tester.element(find.byType(CalendarDatePicker)),
        );
        if (pastDay.month != today.month) {
          await tapFinder(find.byTooltip(loc.previousMonthTooltip));
        }
        await tapFinder(
          find.descendant(
            of: find.byType(CalendarDatePicker),
            matching: find.text('1'),
          ),
        );
        await tapFinder(
          find.descendant(
            of: find.byType(DatePickerDialog),
            matching: find.text(loc.okButtonLabel),
          ),
        );
        await pumpUntilTrue(
          () => query().facet('as-of') == formatIsoDate(pastDay),
          'as-of=${formatIsoDate(pastDay)} (now ${uri()})',
        );
        await pumpUntil(byKey('stock_as_of_today'));
        await tapKey('filter_sheet_apply_button');
        await pumpUntilTrue(
          () => byKey('filter_sheet_apply_button').evaluate().isEmpty,
          'the filter panel to close',
        );
        expect(query().facet('show'), StockView.reorder.url);
        await waitForStockRow(reorderPast.items.first.productCode);
        // Apartado and Disponible are not kept for a past day: "—".
        expect(
          inKey('stock_table', find.text(emptyValuePlaceholder)),
          findsWidgets,
        );
        note('${reorderPast.total} to reorder on $pastDay; ${uri()}');
      },
    );

    var kardexOpen = false;
    await step('4 open a row\'s kardex: the row, then "Ver kardex"', () async {
      final r = row;
      if (r == null) {
        throw _Skip('no Por reabastecer row of $pastDay still stocked in W$w');
      }
      if (query().facet('as-of') != formatIsoDate(pastDay)) {
        router().go(
          StockAnalyticsQuery(
            warehouseId: w,
            view: StockView.reorder,
            asOf: pastDay,
          ).toQuery().toUri(stockPath).toString(),
        );
      }
      final anchor = inKey('stock_table', find.text(r.productCode));
      await waitForStockRow(r.productCode);
      await tapFinder(anchor);
      await pumpUntilTrue(
        () => location() == '$stockPath/products/${r.productId}',
        'the product view (now ${uri()})',
      );
      await tapKey('product_stock_kardex_$w');
      await pumpUntilTrue(
        () => location() == kardexPagePath,
        'the kardex page (now ${uri()})',
      );
      expect(uri().queryParameters['product'], '${r.productId}');
      expect(uri().queryParameters['warehouse'], '$w');
      await waitForKardex();
      await pumpUntil(
        inKey('kardex_selection', find.textContaining(r.productCode)),
      );
      kardexOpen = true;
      note('kardex ${uri()}');
    });

    await step(
      '5 page the kardex: page 2 shows the server\'s page 2',
      () async {
        if (!kardexOpen) throw _Skip('no kardex open');
        var sel = KardexSelection.fromUri(uri(), today: today);
        var k1 = await kardexRepo.page(sel);
        if (k1.total <= kardexPageSize) {
          // Widen to a year through the address, as the range picker would.
          sel = sel.copyWith(from: yearAgo, to: today);
          k1 = await kardexRepo.page(sel);
          if (k1.total <= kardexPageSize) {
            final busiest = await _busiestProduct(dio, w, yearAgo, today);
            if (busiest == null) throw _Skip('no product in W$w has two pages');
            sel = sel.copyWith(productId: () => busiest);
            k1 = await kardexRepo.page(sel);
          }
          router().replace(sel.toUri(kardexPagePath).toString());
          await pumpUntilTrue(
            () => KardexSelection.fromUri(uri(), today: today) == sel,
            'the widened kardex (now ${uri()})',
          );
          await waitForKardex();
        }
        if (k1.total <= kardexPageSize) throw _Skip('${k1.total} rows');
        await pumpUntil(
          inKey('kardex_table', find.text(dateText(k1.rows.first))),
        );
        final k2 = await kardexRepo.page(sel.copyWith(pageIndex: 1));
        final loc = MaterialLocalizations.of(
          tester.element(byKey('kardex_table')),
        );
        await tapFinder(
          find.descendant(
            of: byKey('kardex_table'),
            matching: find.byTooltip(loc.nextPageTooltip),
          ),
        );
        await pumpUntilTrue(
          () => uri().queryParameters['page'] == '2',
          'page=2 (now ${uri()})',
        );
        await waitForKardex();
        await pumpUntil(
          inKey('kardex_table', find.text(dateText(k2.rows.first))),
        );
        final last1 = k1.rows.last;
        final first2 = k2.rows.first;
        note(
          '${k1.total} rows; page 1 ends ${last1.balance}, page 2 starts '
          '${first2.quantity} → ${first2.balance}; ${uri()}',
        );
      },
    );

    await step('6 Reportes › Inventario › Kardex opens the Kardex', () async {
      // The pushed kardex page has no side navigation: back to the shell.
      if (location() == kardexPagePath) {
        router().go(stockPath);
        await pumpUntil(keyPrefixed('nav_dest_'));
      }
      await revealNav('nav_dest_analytics-reports');
      await tapKey('nav_dest_analytics-reports');
      await pumpUntilTrue(
        () => location() == analyticsReportsPath,
        'Reportes (now ${uri()})',
      );
      // The groups are a lazy list: scroll Inventario into view.
      await pumpUntil(keyPrefixed('reports_group_'));
      await tester.scrollUntilVisible(
        byKey('reports_item_kardex'),
        300,
        scrollable: find
            .ancestor(
              of: keyPrefixed('reports_group_').first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await pumpFor(const Duration(milliseconds: 300));
      expect(
        inKey('reports_group_inventario', byKey('reports_item_kardex')),
        findsOneWidget,
      );
      await tapKey('reports_item_kardex');
      await pumpUntilTrue(
        () => location() == kardexPath,
        'the Kardex (now ${uri()})',
      );
      await pumpUntil(byKey('kardex_filter_button'));
      note('Kardex at ${uri()}');
    });

    await container().read(authProvider.notifier).signOut();
    await pumpFor(const Duration(seconds: 1));

    note('==== RESULTS ====');
    for (final r in results) {
      note(
        '${r.outcome.name.toUpperCase().padRight(4)} ${r.name} :: ${r.detail}',
      );
    }
    final failed = results.where((r) => r.outcome == _Outcome.fail).toList();
    expect(
      failed,
      isEmpty,
      reason: failed.map((r) => '${r.name}: ${r.detail}').join('\n'),
    );
  }, timeout: const Timeout(Duration(minutes: 20)));
}

/// W's product with the most movement documents over the range.
Future<int?> _busiestProduct(
  Dio dio,
  int warehouseId,
  DateTime from,
  DateTime to,
) async {
  final repo = AnalyticsRepositoryImpl(dio);
  final request = ExploreDefinition(
    period: CustomPeriod(from, to),
    comparison: ExploreComparison.none,
    measures: const [api.MeasureKey.movementDocuments],
    dimensions: const [api.DimensionKey.product],
    filters: [
      ExploreFilter(
        dimension: api.DimensionKey.warehouse,
        value: '$warehouseId',
      ),
    ],
    top: 1,
    sort: const ExploreSort(key: 'movement_documents', descending: true),
  ).toRequest(to, const WideAccountsScope(), catalog: await repo.catalog())!;
  final value = (await repo.query(request)).rows.firstOrNull?.keys.single.value;
  return value == null ? null : int.tryParse(value);
}

/// A step with nothing to check on this tenant; printed with [why].
class _Skip implements Exception {
  _Skip(this.why);
  final String why;
}

String _short(Object e) {
  final s = e.toString().replaceAll('\n', ' ');
  return s.length > 400 ? '${s.substring(0, 400)}...' : s;
}
