import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/app/app.dart';
import 'package:mbe_ui/app/router/app_router.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/accounts/data/receivables_analytics_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_totals_strip.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Spec 088's Cuentas por cobrar and Cliente 360 in the REAL app (macOS
/// desktop) against a live mbe-api (task T040): change the collection period
/// and see DSO follow, open a range cell's drill-down, open Cliente 360 from
/// the 360 column, then Reportes › Clientes y cobranza › Cliente 360.
///
///   caffeinate -dims flutter test \
///     integration_test/receivables_customer360_quickstart_test.dart -d macos \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env
///
/// Needs `MBE_POS_*` (the administrator). **Read-only: it writes nothing.**
/// The customer is found at run time: the first row of the list (largest
/// balance first) with a non-zero range cell.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPass = String.fromEnvironment('MBE_POS_PASSWORD');

const _wide = Size(1400, 1000);

/// The cell links in the order they are preferred: the aging ranges first,
/// Vencido last (it is a flag, not a range).
const _buckets = ['current', '1_30', '31_60', '61_90', '90_plus', 'overdue'];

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

  testWidgets('Receivables and Cliente 360 walkthrough (real app, live '
      'mbe-api)', (tester) async {
    if (_adminUser.isEmpty || _adminPass.isEmpty) {
      markTestSkipped('MBE_POS_USERNAME/_PASSWORD dart-defines are required.');
      return;
    }

    // Frame watchdog (as in 071/086/087): when the app window is not
    // frontmost, macOS can stop delivering frames and every pump then waits
    // forever. Drives a frame by hand after ~1.5 s without one; changes
    // nothing when frames flow.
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
    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // The period picked in step 1, and the server's figures for it (the
    // admin is wide: every branch, as the app sends).
    const picked = CollectionPeriod.lastMonths(3);
    final pickedPerf = await ReceivablesAnalyticsRepositoryImpl(
      dio,
    ).collection(picked, today);
    note('server DSO for last 3 months: ${pickedPerf.dso}');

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
    String? textOf(String key) {
      final f = byKey(key);
      return f.evaluate().isEmpty ? null : tester.widget<Text>(f.first).data;
    }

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

    /// The DSO tile's label ("DSO · {periodo}").
    String dsoLabel() => tester
        .widget<KpiTileCard>(
          find
              .ancestor(
                of: byKey('receivables_kpi_dso'),
                matching: find.byType(KpiTileCard),
              )
              .first,
        )
        .tile
        .label;

    Future<void> waitForSummary() async {
      await pumpUntilTrue(
        () =>
            byKey('receivables_table').evaluate().isNotEmpty &&
            byKey('receivables_kpi_dso').evaluate().isNotEmpty &&
            !spinning(),
        'Cuentas por cobrar loaded (now ${uri()})',
      );
      await pumpFor(const Duration(milliseconds: 600));
    }

    Future<void> waitFor360(int id) async {
      await pumpUntilTrue(
        () => location() == customer360Path(id),
        'Cliente 360 of $id (now ${uri()})',
      );
      await pumpUntilTrue(
        () =>
            byKey('customer360_kpis').evaluate().isNotEmpty &&
            byKey('customer360_aging').evaluate().isNotEmpty &&
            !spinning(),
        'Cliente 360 sections (now ${uri()})',
      );
      await pumpFor(const Duration(milliseconds: 600));
    }

    Future<void> back(String toPath) async {
      await tapKey('record_back_button');
      await pumpUntilTrue(
        () => location() == toPath,
        'back on $toPath (now ${uri()})',
      );
    }

    // ------------------------------------------------------------------
    // Steps
    // ------------------------------------------------------------------
    await login(_adminUser, _adminPass);

    // The fixture, read off the list: the first row with a range link.
    int? customerId;
    String? customerName;
    String? cellKey;

    await step('1 Cuentas por cobrar: change the collection period, DSO '
        'follows', () async {
      await revealNav('nav_dest_receivables');
      await tapKey('nav_dest_receivables');
      await pumpUntilTrue(
        () => location() == receivablesPath,
        'Cuentas por cobrar (now ${uri()})',
      );
      await waitForSummary();
      final fmt = container().read(formattersProvider);
      final before = dsoLabel();
      note('DSO before: "$before" = "${textOf('receivables_kpi_dso')}"');

      await tapKey('receivables_filters_button');
      await tapKey('receivables_collection_period');
      final option = l10n.receivablesCollectionLastN(3);
      await tapFinder(find.text(option).last);
      if (byKey('filter_sheet_apply_button').evaluate().isNotEmpty) {
        await tapKey('filter_sheet_apply_button');
        await pumpUntilTrue(
          () => byKey('filter_sheet_apply_button').evaluate().isEmpty,
          'the filter panel to close',
        );
      }
      await pumpUntilTrue(
        () => query().facet('collection') == picked.toUrl(),
        'collection=${picked.toUrl()} (now ${uri()})',
      );

      final label = l10n.receivablesKpiDso(
        collectionPeriodLabel(picked, today, fmt, l10n),
      );
      final shown = fmt.display.quantity(pickedPerf.dso);
      final value = shown == emptyValuePlaceholder
          ? shown
          : l10n.analyticsDays(shown);
      await pumpUntilTrue(
        () =>
            byKey('receivables_kpi_dso').evaluate().isNotEmpty &&
            dsoLabel() == label &&
            textOf('receivables_kpi_dso') == value,
        'DSO "$label" = "$value" (shows "${dsoLabel()}" = '
        '"${textOf('receivables_kpi_dso')}")',
      );
      expect(before, isNot(label));
      note('DSO after: "$label" = "$value"; ${uri()}');
    });

    await step('2 tap a non-zero range cell: the drill-down and its '
        'Saldo', () async {
      if (location() != receivablesPath) {
        router().go(receivablesPath);
      }
      await waitForSummary();
      for (final b in _buckets) {
        final f = inKey(
          'receivables_table',
          keyPrefixed('receivables_cell_${b}_'),
        );
        if (f.evaluate().isEmpty) continue;
        cellKey = ((f.evaluate().first.widget.key!) as ValueKey<String>).value;
        break;
      }
      final key = cellKey;
      if (key == null) throw _Skip('no non-zero aging cell on the first page');
      customerId = int.parse(key.split('_').last);
      customerName = textOf('receivables_row_$customerId');
      // The cell's figure is its RecordLink's label.
      final figure = tester
          .widget<Text>(
            find.descendant(of: byKey(key), matching: find.byType(Text)).first,
          )
          .data;
      note('cell $key = $figure (customer "$customerName")');
      await tapKey(key);
      await pumpUntilTrue(
        () => location() == analyticsDetailPath,
        'the receivables drill-down (now ${uri()})',
      );
      await pumpUntilTrue(
        () =>
            byKey('analytics_detail_sum_amount').evaluate().isNotEmpty &&
            !spinning(),
        'the Saldo sum (now ${uri()})',
      );
      await pumpFor(const Duration(milliseconds: 600));
      final sum = find.ancestor(
        of: byKey('analytics_detail_sum_amount'),
        matching: find.byType(KpiTileCard),
      );
      final tile = tester.widget<KpiTileCard>(sum.first).tile;
      expect(tile.label, l10n.analyticsDetailBalance);
      note('drill-down Saldo = ${tile.value} (cell $figure); ${uri()}');
      if (tile.value != figure) {
        note('MISMATCH: the Saldo sum differs from the cell figure');
      }
      expect(tile.value, figure);
    });

    await step('3 back to Cuentas por cobrar', () async {
      if (location() != analyticsDetailPath) throw _Skip('no drill-down open');
      await back(receivablesPath);
      await waitForSummary();
    });

    await step('4 open Cliente 360 from the icon beside the name', () async {
      final id = customerId;
      if (id == null) throw _Skip('no customer found in step 2');
      if (location() != receivablesPath) router().go(receivablesPath);
      await waitForSummary();
      await tapKey('receivables_360_$id');
      await waitFor360(id);
      expect(
        inKey('customer360_aging', byKey('customer360_aging_balance')),
        findsWidgets,
      );
      note('Cliente 360 at ${uri()}');
    });

    await step('5 Reportes › Clientes y cobranza › Cliente 360: pick the '
        'customer, land on Cliente 360', () async {
      final id = customerId;
      final name = customerName;
      if (id == null || name == null) throw _Skip('no customer found');
      // The pushed Cliente 360 has no side navigation: back to the shell.
      router().go(receivablesPath);
      await pumpUntil(keyPrefixed('nav_dest_'));
      await revealNav('nav_dest_analytics-reports');
      await tapKey('nav_dest_analytics-reports');
      await pumpUntilTrue(
        () => location() == analyticsReportsPath,
        'Reportes (now ${uri()})',
      );
      // The groups are a lazy list: scroll Clientes y cobranza into view.
      await pumpUntil(keyPrefixed('reports_group_'));
      await tester.scrollUntilVisible(
        byKey('reports_item_customer_360'),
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
        inKey('reports_group_cobranza', byKey('reports_item_customer_360')),
        findsOneWidget,
      );
      await tapKey('reports_item_customer_360');
      await pumpUntil(byKey('reports_choice_dialog'));
      // Type the name; the suggestions are plain-text rows.
      final field = find.descendant(
        of: byKey('reports_choice_customer'),
        matching: find.byType(TextFormField),
      );
      await pumpUntil(field);
      await tester.enterText(field, name);
      final option = find.descendant(
        of: find.byType(ListTile),
        matching: find.text(name),
      );
      final plain = find.text(name);
      await pumpUntilTrue(
        () => option.evaluate().isNotEmpty || plain.evaluate().length > 1,
        'suggestion "$name"',
        timeout: const Duration(seconds: 30),
      );
      await tester.tap(
        option.evaluate().isNotEmpty ? option.first : plain.last,
      );
      await pumpFor(const Duration(milliseconds: 500));
      await tapKey('reports_choice_confirm');
      await waitFor360(id);
      note('Cliente 360 from Reportes at ${uri()}');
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

/// A step with nothing to check on this tenant; printed with [why].
class _Skip implements Exception {
  _Skip(this.why);
  final String why;
}

String _short(Object e) {
  final s = e.toString().replaceAll('\n', ' ');
  return s.length > 400 ? '${s.substring(0, 400)}...' : s;
}
