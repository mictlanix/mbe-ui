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
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/analytics/data/fiscal_suppliers_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Spec 091's Fiscal y proveedores in the REAL app (macOS desktop) against a
/// live mbe-api (task T034): the page for November 2026 with its KPI row, a
/// tap on Factura › Cancelados into the drill-down, Compras grouped by
/// product, then Reportes › Fiscal y proveedores › Facturación del mes.
///
///   caffeinate -dims flutter test \
///     integration_test/fiscal_suppliers_quickstart_test.dart -d macos \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env
///
/// Needs `MBE_POS_*` (the administrator). Read-only: nothing is exported or
/// saved.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPass = String.fromEnvironment('MBE_POS_PASSWORD');

const _wide = Size(1400, 1000);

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

  testWidgets('Fiscal y proveedores walkthrough (real app, live mbe-api)', (
    tester,
  ) async {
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
    final november = FiscalSuppliersQuery(
      start: DateTime(2026, 11, 1),
      end: DateTime(2026, 11, 30),
    );
    final fiscal = FiscalSuppliersRepositoryImpl(dio);
    final server = await fiscal.invoicingSummary(november);
    final types = await fiscal.documentTypes(november);
    note(
      'server: ${server.invoiced}, ${server.invoices} facturas, '
      '${types.counts}',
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

    String? tileValue(String key) {
      final f = find.ancestor(
        of: byKey(key),
        matching: find.byType(KpiTileCard),
      );
      return f.evaluate().isEmpty
          ? null
          : tester.widget<KpiTileCard>(f.first).tile.value;
    }

    // ------------------------------------------------------------------
    // Steps
    // ------------------------------------------------------------------
    await login(_adminUser, _adminPass);
    final fmt = container().read(formattersProvider);

    await step('1 Fiscal y proveedores, November 2026: the KPI row matches '
        'the server', () async {
      router().go('$analyticsFiscalPath?desde=2026-11-01&hasta=2026-11-30');
      await pumpUntilTrue(
        () => location() == analyticsFiscalPath,
        'the page (now ${uri()})',
      );
      final invoiced = fmt.display.currency(server.invoiced);
      await pumpUntilTrue(
        () => tileValue('fiscal_kpi_invoiced') == invoiced,
        'Facturado = $invoiced (shows ${tileValue('fiscal_kpi_invoiced')})',
      );
      expect(
        tileValue('fiscal_kpi_invoices'),
        fmt.display.count(server.invoices!),
      );
      await pumpUntil(byKey('fiscal_types'));
      note('Facturado $invoiced; ${uri()}');
    });

    await step('2 Factura › Cancelados opens the documents, with the count '
        'of the table', () async {
      final n = types.count(
        FiscalDocumentType.invoice,
        FiscalDocumentStatus.cancelled,
      );
      if (n == 0) throw _Skip('no cancelled invoices');
      await tapKey('fiscal_type_invoice_cancelled');
      await pumpUntilTrue(
        () => location() == analyticsDetailPath,
        'the invoices drill-down (now ${uri()})',
      );
      await pumpUntilTrue(
        () =>
            byKey('analytics_detail_sum_total').evaluate().isNotEmpty &&
            !spinning(),
        'the count (now ${uri()})',
      );
      await pumpFor(const Duration(milliseconds: 600));
      expect(tileValue('analytics_detail_sum_total'), fmt.display.count(n));
      expect(
        textOf('analytics_detail_title'),
        l10n.analyticsDetailKindInvoices,
      );
      note('drill-down = $n documents; ${uri()}');
    });

    await step('3 Compras by product', () async {
      router().go('$analyticsFiscalPath?desde=2026-11-01&hasta=2026-11-30');
      await pumpUntilTrue(
        () => location() == analyticsFiscalPath,
        'the page (now ${uri()})',
      );
      await tapKey('fiscal_group_product');
      await pumpUntilTrue(
        () => query().facet('agrupar') == 'producto',
        'agrupar=producto (now ${uri()})',
      );
      await pumpUntil(byKey('fiscal_purchases_table'));
      await pumpUntilTrue(() => !spinning(), 'the table to load');
      note('Compras by product; ${uri()}');
    });

    await step('4 Reportes › Fiscal y proveedores › Facturación del mes '
        'opens the page', () async {
      await revealNav('nav_dest_analytics-reports');
      await tapKey('nav_dest_analytics-reports');
      await pumpUntilTrue(
        () => location() == analyticsReportsPath,
        'Reportes (now ${uri()})',
      );
      await pumpUntilTrue(
        () =>
            keyPrefixed('reports_group_').evaluate().isNotEmpty ||
            find.byType(ListFailedView).evaluate().isNotEmpty,
        'Reportes to settle',
      );
      await tester.scrollUntilVisible(
        byKey('reports_item_fiscal_month'),
        300,
        scrollable: find
            .ancestor(
              of: keyPrefixed('reports_group_').first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await pumpFor(const Duration(milliseconds: 300));
      await tapKey('reports_item_fiscal_month');
      await pumpUntilTrue(
        () => location() == analyticsFiscalPath,
        'the page (now ${uri()})',
      );
      await pumpUntil(byKey('fiscal_kpis'));
      note('Facturación del mes at ${uri()}');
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
