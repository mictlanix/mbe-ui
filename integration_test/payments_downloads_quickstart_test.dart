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
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/app/app.dart';
import 'package:mbe_ui/app/router/app_router.dart';
import 'package:mbe_ui/core/files/file_saver.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/sales/data/payments_summary_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_list_screen.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Spec 089's Pagos summary and Descargas CSV in the REAL app (macOS
/// desktop) against a live mbe-api (task T036): Pagos for March 2025 with
/// its KPI row, a tap on EFT into the drill-down, the Pagos file from
/// Análisis › Descargas CSV, then Reportes › Pagos recibidos.
///
///   caffeinate -dims flutter test \
///     integration_test/payments_downloads_quickstart_test.dart -d macos \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env
///
/// Needs `MBE_POS_*` (the administrator). It starts one export job (the
/// server keeps it 24 hours for its owner) and saves nothing to disk: the
/// file saver is replaced by one that records the file's name.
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

  testWidgets('Payments summary and CSV downloads walkthrough (real app, '
      'live mbe-api)', (tester) async {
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
    final me = await auth.me();
    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastMonthStart = DateTime(today.year, today.month - 1, 1);
    final lastMonthEnd = DateTime(today.year, today.month, 0);
    // March 2025 in the admin's branch: the period the quickstart uses.
    final key = PaymentsSummaryKey(
      start: DateTime(2025, 3, 1),
      end: DateTime(2025, 3, 31),
      facilityId: me.settings?.facilityId,
    );
    final server = await PaymentsSummaryRepositoryImpl(dio).summary(key);
    note('server summary: ${server.payments} pagos, ${server.collected}');
    final saver = _RecordingSaver();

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
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          // No native save panel: the file's name and size are recorded.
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

    await step('1 Pagos, March 2025: the KPI row and the method group match '
        'the server', () async {
      router().go('$paymentsPath?date-from=2025-03-01&date-to=2025-03-31');
      await pumpUntilTrue(
        () => location() == paymentsPath,
        'Pagos (now ${uri()})',
      );
      final collected = fmt.display.currency(server.collected);
      await pumpUntilTrue(
        () => tileValue('payments_kpi_collected') == collected,
        'Cobrado = $collected (shows ${tileValue('payments_kpi_collected')})',
      );
      expect(
        tileValue('payments_kpi_payments'),
        fmt.display.count(server.payments!),
      );
      expect(byKey('payments_summary_group'), findsOneWidget);
      expect(byKey('payments_export'), findsOneWidget);
      note('Cobrado $collected; ${uri()}');
    });

    await step('2 tap EFT: the drill-down totals its figure', () async {
      final row = server.rows.where((r) => r.value == '3').firstOrNull;
      if (row == null) throw _Skip('no EFT row');
      final figure = fmt.display.currency(row.collected);
      // The group shows one tile at a time: page to EFT.
      for (var i = 0; i < server.rows.length; i++) {
        if (byKey(
          'payments_summary_row_3',
        ).hitTestable().evaluate().isNotEmpty) {
          break;
        }
        await tapKey('payments_summary_group_next');
      }
      await tapKey('payments_summary_row_3');
      await pumpUntilTrue(
        () => location() == analyticsDetailPath,
        'the payments drill-down (now ${uri()})',
      );
      await pumpUntilTrue(
        () =>
            byKey('analytics_detail_sum_amount').evaluate().isNotEmpty &&
            !spinning(),
        'the Importe sum (now ${uri()})',
      );
      await pumpFor(const Duration(milliseconds: 600));
      expect(tileValue('analytics_detail_sum_amount'), figure);
      expect(
        textOf('analytics_detail_title'),
        l10n.analyticsDetailKindPaymentsCollected,
      );
      note('drill-down = $figure; ${uri()}');
    });

    await step(
      '3 Análisis › Descargas CSV: the Pagos file downloads at once',
      () async {
        router().go(paymentsPath);
        await pumpUntil(keyPrefixed('nav_dest_'));
        await revealNav('nav_dest_analytics-downloads');
        await tapKey('nav_dest_analytics-downloads');
        await pumpUntilTrue(
          () => location() == analyticsDownloadsPath,
          'Descargas CSV (now ${uri()})',
        );
        await pumpUntil(byKey('downloads_card_pagos'));
        await tapKey('downloads_button_pagos');
        await pumpUntilTrue(
          () =>
              saver.saved.isNotEmpty ||
              byKey('downloads_recent_table').evaluate().isNotEmpty,
          'the export to start',
        );
        await pumpUntilTrue(
          () => saver.saved.isNotEmpty,
          'the file to be saved',
        );
        final name = saver.saved.single;
        expect(name, endsWith('.csv'));
        await pumpUntil(byKey('downloads_recent_table'));
        note('saved $name (${saver.bytes} bytes)');
      },
    );

    await step(
      '4 Reportes › Pagos recibidos lands on Pagos for last month',
      () async {
        await revealNav('nav_dest_analytics-reports');
        await tapKey('nav_dest_analytics-reports');
        await pumpUntilTrue(
          () => location() == analyticsReportsPath,
          'Reportes (now ${uri()})',
        );
        await pumpUntilTrue(
          () =>
              keyPrefixed('reports_group_').evaluate().isNotEmpty ||
              byKey('reports_none').evaluate().isNotEmpty ||
              byKey('reports_no_match').evaluate().isNotEmpty ||
              find.byType(ListFailedView).evaluate().isNotEmpty,
          'Reportes to settle',
        );
        if (keyPrefixed('reports_group_').evaluate().isEmpty) {
          throw TestFailure(
            'Reportes shows no groups: none='
            '${byKey('reports_none').evaluate().length} no_match='
            '${byKey('reports_no_match').evaluate().length} failed='
            '${find.byType(ListFailedView).evaluate().length} ${uri()} '
            '${find.descendant(of: find.byType(ListFailedView), matching: find.byType(Text)).evaluate().map((e) => (e.widget as Text).data).join(' | ')}',
          );
        }
        await tester.scrollUntilVisible(
          byKey('reports_item_payments_received'),
          300,
          scrollable: find
              .ancestor(
                of: keyPrefixed('reports_group_').first,
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await pumpFor(const Duration(milliseconds: 300));
        await tapKey('reports_item_payments_received');
        await pumpUntilTrue(
          () => location() == paymentsPath,
          'Pagos (now ${uri()})',
        );
        expect(query().facet('date-from'), formatIsoDate(lastMonthStart));
        expect(query().facet('date-to'), formatIsoDate(lastMonthEnd));
        await pumpUntil(byKey('payments_kpi_collected'));
        note('Pagos recibidos at ${uri()}');
      },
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

/// Records what the app saves instead of opening a save panel.
class _RecordingSaver implements FileSaver {
  final saved = <String>[];
  var bytes = 0;

  @override
  Future<bool> save({
    required Uint8List bytes,
    required String filename,
  }) async {
    saved.add(filename);
    this.bytes = bytes.length;
    return true;
  }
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
