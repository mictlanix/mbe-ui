import 'dart:async';
import 'dart:typed_data';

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
import 'package:mbe_ui/core/files/file_saver.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_dashboard_screen.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Automates specs/085-analytics-foundation/quickstart.md steps 1, 2, 4, 5, 6
/// and 7 against the REAL app (macOS desktop) and a live mbe-api (task T037).
///
///   caffeinate -dims flutter test \
///     integration_test/analytics_quickstart_test.dart \
///     -d macos --dart-define-from-file=.env.settings \
///     --dart-define-from-file=.env
///
/// `MBE_POS_*` is the administrator; `MBE_TEST_*` is `qanoaccess`, the
/// no-access account for step 1. Read-only apart from one small XLSX export.
///
/// The native macOS save panel can't be driven, so `fileSaverProvider` is
/// overridden with one that records the bytes and the name it was given:
/// everything up to the save (the job, the download, the name) is real.
///
/// Not here: the limited accounts (3) are in
/// `test/integration/analytics_live_test.dart`; the refused custom range (4)
/// can't be entered through the date range picker, which won't take an end
/// before its start, so it is covered by widget tests; the PDF limit and the
/// background export (8), phone width (9) and the largest text (10) are in
/// the widget tests and the manual walkthrough (T039).
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPass = String.fromEnvironment('MBE_POS_PASSWORD');
const _noAccessUser = String.fromEnvironment('MBE_TEST_USERNAME');
const _noAccessPass = String.fromEnvironment('MBE_TEST_PASSWORD');

const _wide = Size(1400, 1000);
const _tablero = '/analytics';
const _detail = '/analytics/detail';

enum _Outcome { pass, fail, skip }

class _Result {
  _Result(this.name, this.outcome, this.detail);
  final String name;
  final _Outcome outcome;
  final String detail;
}

/// Records what the app asked to save instead of opening the save panel.
class _RecordingSaver implements FileSaver {
  final saved = <(String, Uint8List)>[];

  @override
  Future<bool> save({
    required Uint8List bytes,
    required String filename,
  }) async {
    saved.add((filename, bytes));
    return true;
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('Análisis › Tablero walkthrough (real app, live mbe-api)', (
    tester,
  ) async {
    if (_adminUser.isEmpty || _adminPass.isEmpty) {
      markTestSkipped('MBE_POS_USERNAME/_PASSWORD dart-defines are required.');
      return;
    }
    // Frame watchdog: when the app window is not frontmost, macOS can stop
    // delivering frames and every pump then waits forever. Drives a frame by
    // hand after ~1.5 s without one; changes nothing when frames flow.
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
    // Step 0: the data, as admin, for "Este mes"
    // ------------------------------------------------------------------
    final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
    final auth = AuthRepositoryImpl(dio);
    final token = await auth.login(username: _adminUser, password: _adminPass);
    dio.options.headers['Authorization'] = 'Bearer $token';
    final analytics = AnalyticsRepositoryImpl(dio);
    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final request = DashboardRequest(
      start: DateTime(today.year, today.month),
      end: today,
      comparison: DashboardComparison.previousPeriod,
    );
    final dashboards = <AnalyticsFamily, FamilyDashboard>{
      for (final f in AnalyticsFamily.values)
        f: await analytics.familyDashboard(request, f),
    };
    final alerts = [
      for (final d in dashboards.values) ...d.alerts,
    ].where((a) => a.detail != null && a.count > 0).toList();
    // The alert to open (5, 6): a document kind whose rows open, the one
    // with the most rows so the drill-down pages.
    final documentAlerts =
        alerts
            .where(
              (a) =>
                  a.detail!.kind == api.DetailKind.orders ||
                  a.detail!.kind == api.DetailKind.refunds,
            )
            .toList()
          ..sort((a, b) => b.count.compareTo(a.count));
    final openAlert = documentAlerts.firstOrNull;
    // The alert to export (7): stock_outs when it is small, else the
    // smallest.
    final small = [...alerts]..sort((a, b) => a.count.compareTo(b.count));
    final exportAlert =
        alerts
            .where((a) => a.key == 'stock_outs' && a.count <= 2000)
            .firstOrNull ??
        small.firstOrNull;
    final facilities = await FacilityRepositoryImpl(dio).list(limit: 5);
    final branch = facilities.items.firstOrNull;
    // ignore: avoid_print
    print(
      'QS: alerts ${[for (final a in alerts) '${a.key}${a.facilityId == null ? '' : '/${a.facilityId}'}=${a.count}']}; '
      'open ${openAlert?.key}, export ${exportAlert?.key}; '
      'branch ${branch?.facilityId}',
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

    final saver = _RecordingSaver();
    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          fileSaverProvider.overrideWithValue(saver),
        ],
        child: const App(),
      ),
    );

    ProviderContainer container() =>
        ProviderScope.containerOf(tester.element(find.byType(App)));
    GoRouter router() => container().read(goRouterProvider);
    Uri uri() => currentRouteUri(router());
    String location() => uri().path;
    Map<String, String> params() => uri().queryParameters;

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

    Future<void> typeInto(String key, String text) async {
      final field = find.descendant(
        of: byKey(key),
        matching: find.byType(EditableText),
      );
      await pumpUntil(field);
      await tester.enterText(field.first, text);
      await pumpFor(const Duration(milliseconds: 300));
    }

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

    Future<void> signOut() async {
      await container().read(authProvider.notifier).signOut();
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

    /// Tablero's own scrollable: its first vertical one (the period chips
    /// scroll sideways).
    Finder tableroScroll() => find
        .descendant(
          of: find.byType(AnalyticsDashboardScreen),
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          ),
        )
        .first;

    /// Tablero has answered: the scope line or the no-data state, and no
    /// section still loading.
    Future<void> waitForTablero() async {
      // Back to the top first: a scrolled Tablero has unbuilt its scope line.
      await pumpUntilTrue(
        () => tableroScroll().evaluate().isNotEmpty,
        'Tablero on screen (now ${uri()})',
      );
      tester.state<ScrollableState>(tableroScroll()).position.jumpTo(0);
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

    Future<void> waitForDetail() async {
      await pumpUntilTrue(
        () =>
            (byKey('analytics_detail_sum_total').evaluate().isNotEmpty ||
                find.text(l10n.analyticsDetailEmpty).evaluate().isNotEmpty) &&
            !spinning(),
        'drill-down loaded',
        timeout: const Duration(seconds: 60),
      );
      await pumpFor(const Duration(milliseconds: 600));
    }

    String alertKey(AlertFigure a) => a.facilityId == null
        ? 'analytics_alert_${a.key}'
        : 'analytics_alert_${a.key}_${a.facilityId}';

    Map<String, String> sums() => {
      for (final e in keyPrefixed('analytics_detail_sum_').evaluate())
        (e.widget.key! as ValueKey<String>).value: textOf(
          find.byWidget(e.widget),
        ),
    };

    // ------------------------------------------------------------------
    // Steps
    // ------------------------------------------------------------------
    await login(_adminUser, _adminPass);
    final fmt = container().read(formattersProvider).display;

    await step('1a admin: Análisis › Tablero sits between Finanzas and '
        'Sistema and opens Tablero', () async {
      await revealNav('nav_dest_analytics-dashboard');
      final entry = byKey('nav_dest_analytics-dashboard');
      expect(
        find.descendant(
          of: entry,
          matching: find.text(l10n.analyticsDashboardTitle),
        ),
        findsOneWidget,
      );
      final group = byKey('nav_group_analytics');
      expect(group, findsOneWidget);
      final y = tester.getTopLeft(group).dy;
      if (byKey('nav_group_finance').evaluate().isNotEmpty) {
        expect(tester.getTopLeft(byKey('nav_group_finance')).dy, lessThan(y));
      }
      if (byKey('nav_group_system').evaluate().isNotEmpty) {
        expect(tester.getTopLeft(byKey('nav_group_system')).dy, greaterThan(y));
      }
      await tapFinder(entry);
      await pumpUntilTrue(() => location() == _tablero, 'the Tablero route');
      await waitForTablero();
    });

    await step('2 sections: one per family with figures, the alerts, the '
        'scope line', () async {
      await go(_tablero);
      await waitForTablero();
      expect(byKey('analytics_scope_line'), findsOneWidget);
      expect(byKey('analytics_alerts'), findsOneWidget);
      for (final a in alerts) {
        expect(byKey(alertKey(a)), findsOneWidget, reason: alertKey(a));
      }
      final shown = <String>[];
      for (final f in AnalyticsFamily.values) {
        if (!dashboards[f]!.hasSection) continue;
        final section = byKey('analytics_section_${f.name}');
        await tester.scrollUntilVisible(
          section,
          300,
          scrollable: tableroScroll(),
        );
        await pumpFor(const Duration(milliseconds: 200));
        expect(section, findsOneWidget, reason: f.name);
        for (final k in dashboards[f]!.kpis.take(3)) {
          expect(
            find.descendant(
              of: section,
              matching: byKey('analytics_kpi_${k.key}'),
            ),
            findsOneWidget,
            reason: '${f.name}/${k.key}',
          );
        }
        shown.add(f.name);
      }
      note('sections shown: $shown');
      await tester.scrollUntilVisible(
        byKey('analytics_scope_line'),
        -300,
        scrollable: tableroScroll(),
      );
    });

    skip(
      '3',
      'the limited accounts are in test/integration/analytics_live_test.dart '
          'and the manual walkthrough (T039)',
    );

    final lastStart = DateTime(today.year, today.month - 1, 1);
    final lastEnd = DateTime(today.year, today.month, 0);

    await step(
      '4a "Mes pasado": the address and the scope line follow',
      () async {
        await go(_tablero);
        await waitForTablero();
        await tapKey('analytics_period_lastMonth');
        await pumpUntilTrue(
          () => params()['period'] == PeriodPreset.lastMonth.urlValue,
          'period=mes-pasado',
        );
        await waitForTablero();
        final want = l10n.dateRangeFilterRange(
          fmt.date(lastStart),
          fmt.date(lastEnd),
        );
        await pumpUntilTrue(
          () => textOf(byKey('analytics_scope_line')).startsWith(want),
          'the scope line to show $want',
        );
        note('scope line: ${textOf(byKey('analytics_scope_line'))}');
      },
    );

    await step(
      '4b filter panel: same period last year and one branch',
      () async {
        if (branch == null) throw TestFailure('no facility to pick');
        await tapKey('analytics_filters');
        await tapKey('analytics_compare_last_year');
        await pumpUntilTrue(() => params()['vs'] == 'ly', 'vs=ly');
        await typeInto('analytics_filter_facility', branch.name);
        final option = find.descendant(
          of: find.byType(Tooltip),
          matching: find.text(branch.name),
        );
        await pumpUntil(option, timeout: const Duration(seconds: 30));
        await tester.tap(option.first);
        await pumpFor(const Duration(milliseconds: 500));
        await pumpUntilTrue(
          () => params()['facility'] == '${branch.facilityId}',
          'facility=${branch.facilityId}',
        );
        await tapKey('filter_sheet_apply_button');
        await waitForTablero();
        final line = textOf(byKey('analytics_scope_line'));
        note('scope line: $line');
        expect(line, contains(branch.name));
        expect(
          line,
          contains(
            l10n.dateRangeFilterRange(
              fmt.date(DateTime(lastStart.year - 1, lastStart.month, 1)),
              fmt.date(DateTime(lastEnd.year - 1, lastEnd.month, lastEnd.day)),
            ),
          ),
        );
      },
    );

    // ---- 1b: qanoaccess has no entry and no route ------------------------
    if (_noAccessUser.isNotEmpty && _noAccessPass.isNotEmpty) {
      await signOut();
      await login(_noAccessUser, _noAccessPass);
      await step(
        '1b qanoaccess: no Análisis, /analytics redirects home',
        () async {
          expect(byKey('nav_group_analytics'), findsNothing);
          expect(byKey('nav_dest_analytics-dashboard'), findsNothing);
          await go(_tablero);
          await pumpFor(const Duration(seconds: 1));
          expect(location(), '/');
          expect(byKey('analytics_alerts'), findsNothing);
        },
      );
    } else {
      skip('1b', 'MBE_TEST_USERNAME/_PASSWORD not given');
    }

    // Signing out and back in stands in for quitting the app: the shell and
    // Tablero are built afresh, and only the stored choice carries over.
    await signOut();
    await login(_adminUser, _adminPass);

    await step('4c reopened as admin: the choice is restored', () async {
      await revealNav('nav_dest_analytics-dashboard');
      await tapKey('nav_dest_analytics-dashboard');
      await pumpUntilTrue(
        () =>
            location() == _tablero &&
            params()['period'] == PeriodPreset.lastMonth.urlValue &&
            params()['vs'] == 'ly' &&
            params()['facility'] == '${branch?.facilityId}',
        'the remembered choice in the address (now ${uri()})',
      );
      await waitForTablero();
      expect(
        textOf(byKey('analytics_scope_line')),
        contains(branch?.name ?? '?'),
      );
    });

    await step('4d back to the defaults (hygiene)', () async {
      await go(_tablero);
      await waitForTablero();
      await tapKey('analytics_filters');
      await tapKey('filter_sheet_clear_all_button');
      await tapKey('filter_sheet_apply_button');
      await tapKey('analytics_period_thisMonth');
      await pumpUntilTrue(() => params().isEmpty, 'a bare address');
      await waitForTablero();
    });

    // ---- 5, 6: the drill-down and a row ---------------------------------
    if (openAlert == null) {
      skip('5-6', 'no orders or refunds alert with rows this month');
    } else {
      await step('5a open ${openAlert.key}: Documentos and the sum equal the '
          'alert', () async {
        await go(_tablero);
        await waitForTablero();
        await tapKey(alertKey(openAlert));
        await pumpUntilTrue(() => location() == _detail, 'the drill-down');
        await waitForDetail();
        note('title: ${textOf(byKey('analytics_detail_title'))}');
        final s = sums();
        note('sums: $s');
        expect(
          s['analytics_detail_sum_total'],
          fmt.count(openAlert.count),
          reason: 'count',
        );
        if (openAlert.amount != null) {
          expect(
            s['analytics_detail_sum_amount'],
            fmt.currency(openAlert.amount),
            reason: 'amount',
          );
        }
      });

      await step('5b sort and page: the sums do not change', () async {
        if (location() != _detail) throw TestFailure('not on the drill-down');
        final before = sums();
        await tapKey('analytics_detail_filters');
        await tapKey('analytics_detail_sort_amountDesc');
        await pumpUntilTrue(
          () => params()['sort'] == '-amount',
          'sort=-amount',
        );
        await tapKey('filter_sheet_apply_button');
        await waitForDetail();
        expect(sums(), before, reason: 'after sorting');
        if (openAlert.count > 20) {
          final next = find.descendant(
            of: byKey('analytics_detail_table'),
            matching: find.byIcon(Icons.chevron_right),
          );
          await tapFinder(next);
          await pumpUntilTrue(() => params()['page'] == '2', 'page=2');
          await waitForDetail();
          expect(sums(), before, reason: 'on page 2');
        } else {
          note('5b: ${openAlert.count} rows, one page: paging not tried');
        }
      });

      await step(
        '6 a row opens its document; back returns to the same page',
        () async {
          if (location() != _detail) throw TestFailure('not on the drill-down');
          final was = uri();
          final row = keyPrefixed('analytics_detail_row_');
          await pumpUntil(row);
          final rowKey =
              (row.evaluate().first.widget.key! as ValueKey<String>).value;
          await tapFinder(row);
          await pumpUntilTrue(
            () => location() != _detail,
            'the document to open',
          );
          await pumpFor(const Duration(seconds: 2));
          note('$rowKey opened ${uri()}');
          // The order workspace has its own back button; other documents use
          // RecordBackButton.
          await pumpFor(const Duration(seconds: 1));
          await tapKey(
            byKey('sales_order_workspace_back').evaluate().isNotEmpty
                ? 'sales_order_workspace_back'
                : 'record_back_button',
          );
          await pumpUntilTrue(
            () => location() == _detail,
            'back on the drill-down',
          );
          await waitForDetail();
          expect(uri().queryParameters, was.queryParameters);
        },
      );
    }

    // ---- 7: a small export ----------------------------------------------
    if (exportAlert == null) {
      skip('7', 'no alert with rows this month');
    } else {
      await step('7 export ${exportAlert.key} (${exportAlert.count} rows) to '
          'Excel: saved at once with a descriptive name', () async {
        await go(_tablero);
        await waitForTablero();
        await tapKey(alertKey(exportAlert));
        await pumpUntilTrue(() => location() == _detail, 'the drill-down');
        await waitForDetail();
        await tapKey('analytics_export');
        await tapKey('analytics_export_format_xlsx');
        await tapKey('analytics_export_confirm');
        // A ready job shows "Listo" for a moment while the app downloads it
        // on its own; Descargar is tapped only if no save follows.
        DateTime? readySince;
        await pumpUntilTrue(
          () {
            if (saver.saved.isNotEmpty) return true;
            if (byKey('analytics_export_failed').evaluate().isNotEmpty) {
              return true;
            }
            if (byKey('analytics_export_ready').evaluate().isNotEmpty) {
              readySince ??= DateTime.now();
              return DateTime.now().difference(readySince!) >
                  const Duration(seconds: 15);
            }
            return false;
          },
          'the export to be saved',
          timeout: const Duration(minutes: 2),
        );
        if (byKey('analytics_export_failed').evaluate().isNotEmpty) {
          throw TestFailure(
            'export failed: ${textOf(byKey('analytics_export_failed'))}',
          );
        }
        if (saver.saved.isEmpty) {
          note('7: not saved at once; tapping Descargar');
          await tapKey('analytics_export_download');
          await pumpUntilTrue(() => saver.saved.isNotEmpty, 'the save');
        } else {
          note('7: saved without a tap (Listo seen: ${readySince != null})');
        }
        await pumpUntil(find.text(l10n.analyticsExportSaved));
        await pumpUntilTrue(
          () => byKey('analytics_export_choose').evaluate().isEmpty,
          'the dialog to close',
        );
        final (name, bytes) = saver.saved.single;
        note('7: saved "$name", ${bytes.length} bytes');
        expect(name, endsWith('.xlsx'));
        expect(bytes.take(2).toList(), 'PK'.codeUnits);
      });
    }

    skip(
      '8, 9, 10',
      'the PDF limit and background export, phone width and largest text are '
          'in the widget tests and the manual walkthrough (T039)',
    );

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
  }, timeout: const Timeout(Duration(minutes: 30)));
}

String _short(Object e) {
  final s = e.toString().replaceAll('\n', ' ');
  return s.length > 400 ? '${s.substring(0, 400)}...' : s;
}
