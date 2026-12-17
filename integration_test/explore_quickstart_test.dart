import 'dart:async';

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
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_dashboard_screen.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';

/// Automates the device half of specs/086-explorar-reportes/quickstart.md
/// against the REAL app (macOS desktop) and a live mbe-api (task T036):
/// build a report in Explorar, open one from Reportes, tap a cell into the
/// drill-down, reopen the copied address, and tap a Tablero KPI.
///
///   caffeinate -dims flutter test \
///     integration_test/explore_quickstart_test.dart \
///     -d macos --dart-define-from-file=.env.settings \
///     --dart-define-from-file=.env
///
/// `MBE_POS_*` is the administrator. Read-only. This month may have no
/// sales on the test tenant (T002), so the reports run on "Este año".
///
/// Not here: the limited accounts, export, phone width and large text are in
/// the live test, the widget tests and the manual walkthrough (T038).
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPass = String.fromEnvironment('MBE_POS_PASSWORD');

const _wide = Size(1400, 1000);
const _year = PeriodPreset.thisYear;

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

  testWidgets('Análisis › Explorar and Reportes walkthrough (real app, live '
      'mbe-api)', (tester) async {
    if (_adminUser.isEmpty || _adminPass.isEmpty) {
      markTestSkipped('MBE_POS_USERNAME/_PASSWORD dart-defines are required.');
      return;
    }
    // Frame watchdog (as in 085's analytics_quickstart_test): when the app
    // window is not frontmost, macOS can stop delivering frames and every
    // pump then waits forever. Drives a frame by hand after ~1.5 s without
    // one; changes nothing when frames flow.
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
      Duration timeout = const Duration(seconds: 40),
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
      timeout: timeout ?? const Duration(seconds: 40),
    );

    Finder byKey(String k) => find.byKey(Key(k));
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

    String textOf(Finder f) {
      final w = tester.widget(f.first);
      if (w is Text) return w.data ?? w.textSpan?.toPlainText() ?? '';
      return find
          .descendant(of: f.first, matching: find.byType(Text))
          .evaluate()
          .map((e) => (e.widget as Text).data ?? '')
          .join(' ');
    }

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

    Future<void> go(String path) async {
      router().go(path);
      await pumpFor(const Duration(milliseconds: 500));
    }

    Future<void> recover() async {
      for (var i = 0; i < 4; i++) {
        final dlg = find.byType(Dialog);
        if (dlg.evaluate().isEmpty) break;
        Navigator.of(tester.element(dlg.first), rootNavigator: true).pop();
        await pumpFor(const Duration(milliseconds: 400));
      }
      tester.takeException();
    }

    void note(String text) {
      // ignore: avoid_print
      print('QS: $text');
    }

    final results = <_Result>[];
    Future<void> step(String name, Future<void> Function() body) async {
      try {
        await body();
        final ex = tester.takeException();
        if (ex != null) throw TestFailure('framework exception: ${_short(ex)}');
        results.add(_Result(name, _Outcome.pass, 'ok'));
      } catch (e) {
        await recover();
        results.add(_Result(name, _Outcome.fail, _short(e)));
      }
      // ignore: avoid_print
      print(
        'QS-STEP ${results.last.outcome.name.toUpperCase()} '
        '${results.last.name} :: ${results.last.detail}',
      );
    }

    void skip(String name, String why) {
      results.add(_Result(name, _Outcome.skip, why));
      // ignore: avoid_print
      print('QS-STEP SKIP $name :: $why');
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

    /// Explorar has answered: a table, an empty result, a needs-choice
    /// prompt or an error, and nothing loading or updating.
    Future<void> waitForExplore() async {
      await pumpUntilTrue(
        () => location() == analyticsExplorePath,
        'Explorar (now ${uri()})',
      );
      await pumpUntilTrue(
        () =>
            (byKey('explore_table').evaluate().isNotEmpty ||
                byKey('explore_empty_result').evaluate().isNotEmpty ||
                byKey('explore_needs_choice').evaluate().isNotEmpty ||
                byKey('explore_no_measures').evaluate().isNotEmpty ||
                byKey('explore_error').evaluate().isNotEmpty) &&
            byKey('explore_loading').evaluate().isEmpty &&
            byKey('explore_updating').evaluate().isEmpty &&
            byKey('explore_catalog_loading').evaluate().isEmpty,
        'Explorar result (now ${uri()})',
        timeout: const Duration(seconds: 60),
      );
      await pumpFor(const Duration(milliseconds: 600));
      if (byKey('explore_error').evaluate().isNotEmpty) {
        throw TestFailure('Explorar error: ${textOf(byKey('explore_error'))}');
      }
    }

    /// Every measure cell on screen, by key, with its text.
    Map<String, String> cells() => {
      for (final e in keyPrefixed('explore_cell_').evaluate())
        (e.widget.key! as ValueKey<String>).value: textOf(
          find.byWidget(e.widget),
        ),
    };

    /// Ticks or unticks the panel's checkbox [key].
    Future<void> setChecked(String key, bool on) async {
      final tile = byKey(key);
      await pumpUntil(tile);
      final value = tester.widget<CheckboxListTile>(tile.first).value;
      if (value == on) return;
      await tapFinder(tile);
      await pumpUntilTrue(
        () => tester.widget<CheckboxListTile>(tile.first).value == on,
        '$key to be ${on ? 'ticked' : 'unticked'}',
      );
    }

    /// The panel's ticked checkboxes under [prefix], as wire keys.
    List<String> ticked(String prefix) => [
      for (final e in keyPrefixed(prefix).evaluate())
        if (e.widget is CheckboxListTile &&
            (e.widget as CheckboxListTile).value == true)
          (e.widget.key! as ValueKey<String>).value.substring(prefix.length),
    ];

    Future<void> waitForDetail() async {
      await pumpUntilTrue(
        () =>
            location() == analyticsDetailPath &&
            (byKey('analytics_detail_sum_total').evaluate().isNotEmpty ||
                byKey('analytics_detail_table').evaluate().isNotEmpty) &&
            !spinning(),
        'drill-down loaded (now ${uri()})',
        timeout: const Duration(seconds: 60),
      );
      await pumpFor(const Duration(milliseconds: 600));
    }

    /// Tablero's own scrollable: its first vertical one.
    Finder tableroScroll() => find
        .descendant(
          of: find.byType(AnalyticsDashboardScreen),
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          ),
        )
        .first;

    Future<void> waitForTablero() async {
      await pumpUntilTrue(
        () => tableroScroll().evaluate().isNotEmpty,
        'Tablero on screen (now ${uri()})',
      );
      await pumpUntilTrue(
        () =>
            (byKey('analytics_scope_line').evaluate().isNotEmpty ||
                byKey('analytics_no_data').evaluate().isNotEmpty) &&
            keyPrefixed('analytics_section_loading_').evaluate().isEmpty,
        'Tablero loaded',
        timeout: const Duration(seconds: 60),
      );
      await pumpFor(const Duration(milliseconds: 600));
    }

    // ------------------------------------------------------------------
    // Steps
    // ------------------------------------------------------------------
    await login(_adminUser, _adminPass);

    await step(
      '1 build a report: Ventas brutas por Cliente, Este año',
      () async {
        await revealNav('nav_dest_analytics-explore');
        await tapKey('nav_dest_analytics-explore');
        await waitForExplore();
        note('opened on ${uri()}');
        // Add the new measure first so the definition never goes empty, then
        // drop every other measure and dimension.
        await setChecked('explore_measure_gross_sales', true);
        for (final m in ticked('explore_measure_')) {
          if (m != 'gross_sales') await setChecked('explore_measure_$m', false);
        }
        for (final d in ticked('explore_dimension_')) {
          if (d != 'customer') await setChecked('explore_dimension_$d', false);
        }
        await setChecked('explore_dimension_customer', true);
        await tapKey('explore_period_${_year.name}');
        await pumpUntilTrue(
          () =>
              query().facet('period') == _year.urlValue &&
              query().facetValues('m').join(',') == 'gross_sales' &&
              query().facetValues('d').join(',') == 'customer',
          'the address to carry the definition (now ${uri()})',
        );
        await waitForExplore();
        note('built ${uri()}');
        expect(byKey('explore_table'), findsOneWidget);
        expect(byKey('explore_cell_0_gross_sales'), findsOneWidget);
        expect(byKey('explore_cell_total_gross_sales'), findsOneWidget);
        note(
          'row 0 ${textOf(byKey('explore_cell_0_gross_sales'))}, total '
          '${textOf(byKey('explore_cell_total_gross_sales'))}',
        );
      },
    );

    var reportOpened = false;
    await step(
      '2 Reportes › Ventas por vendedor opens Explorar set up',
      () async {
        await revealNav('nav_dest_analytics-reports');
        await tapKey('nav_dest_analytics-reports');
        await pumpUntilTrue(
          () => location() == analyticsReportsPath,
          'Reportes (now ${uri()})',
        );
        await tapKey('reports_item_sales_by_salesperson');
        await waitForExplore();
        note('report opened ${uri()}');
        expect(query().facetValues('m'), ['net_sales', 'orders']);
        expect(query().facetValues('d'), ['salesperson']);
        // The template runs on Este mes, which may hold no sales here.
        await tapKey('explore_period_${_year.name}');
        await pumpUntilTrue(
          () => query().facet('period') == _year.urlValue,
          'period=${_year.urlValue}',
        );
        await waitForExplore();
        expect(byKey('explore_cell_0_net_sales'), findsOneWidget);
        reportOpened = true;
      },
    );

    await step('3 a Ventas netas cell opens its drill-down', () async {
      if (!reportOpened) throw TestFailure('the report did not open');
      final explore = uri();
      final cell = textOf(byKey('explore_cell_0_net_sales'));
      await tapKey('explore_cell_0_net_sales');
      await waitForDetail();
      note('drill-down ${uri()}');
      if (byKey('analytics_detail_sum_amount').evaluate().isNotEmpty) {
        note(
          'cell $cell vs amount '
          '${textOf(byKey('analytics_detail_sum_amount'))}',
        );
      }
      router().pop();
      await waitForExplore();
      expect(uri().toString(), explore.toString());
    });

    await step('4 the copied address reopens the same definition', () async {
      if (!reportOpened) throw TestFailure('the report did not open');
      await waitForExplore();
      final copied = uri().toString();
      final before = cells();
      expect(before, isNotEmpty);
      // Leave Explorar for another branch, then open the address.
      await go(analyticsReportsPath);
      await pumpUntilTrue(() => location() == analyticsReportsPath, 'Reportes');
      await go(copied);
      await waitForExplore();
      expect(uri().toString(), copied);
      expect(cells(), before);
      note('reopened $copied: ${before.length} cells equal');
    });

    await step('5 a Tablero KPI opens Explorar with its measure', () async {
      await go(
        '$analyticsPath?period=${Uri.encodeQueryComponent(_year.urlValue)}',
      );
      await waitForTablero();
      final tappable = find.byWidgetPredicate(
        (w) => w is KpiTileCard && w.tile.onTap != null,
      );
      await pumpUntil(tappable);
      final keys = [
        for (final e in tappable.evaluate())
          ((e.widget as KpiTileCard).tile.key! as ValueKey<String>).value,
      ];
      note('tappable KPIs: $keys');
      final k = keys.contains('analytics_kpi_net_sales')
          ? 'analytics_kpi_net_sales'
          : keys.first;
      await tapKey(k);
      await waitForExplore();
      note('$k opened ${uri()}');
      expect(query().facetValues('m'), isNotEmpty);
      if (k == 'analytics_kpi_net_sales') {
        expect(query().facetValues('m'), contains('net_sales'));
        expect(query().facet('period'), _year.urlValue);
      }
    });

    skip(
      '6',
      'limited accounts, export, phone width and large text: live test, '
          'widget tests and the manual walkthrough (T038)',
    );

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

String _short(Object e) {
  final s = e.toString().replaceAll('\n', ' ');
  return s.length > 400 ? '${s.substring(0, 400)}...' : s;
}
