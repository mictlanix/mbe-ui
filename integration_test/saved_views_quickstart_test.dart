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
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';

/// Automates the device half of specs/092-saved-views-schedules/quickstart.md
/// against the REAL app (macOS desktop) and a live mbe-api (task T034): save
/// an Explorar report as a view, find it in Vistas guardadas, open it back
/// on Explorar, schedule it weekly, pause the schedule, and delete the view
/// (its schedule goes with it).
///
///   caffeinate -dims flutter test \
///     integration_test/saved_views_quickstart_test.dart \
///     -d macos --dart-define-from-file=.env.settings \
///     --dart-define-from-file=.env
///
/// `MBE_POS_*` is the administrator. It writes one view named `qa092 device
/// …` and one schedule, both deleted at the end, even after a failed step.
///
/// Not here: sharing, the refusals and the other accounts are in the live
/// test; phone width and large text in the widget tests and the manual
/// walkthrough (T037).
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPass = String.fromEnvironment('MBE_POS_PASSWORD');

const _wide = Size(1400, 1000);
const _year = PeriodPreset.thisYear;

enum _Outcome { pass, fail }

class _Result {
  _Result(this.name, this.outcome, this.detail);
  final String name;
  final _Outcome outcome;
  final String detail;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('Análisis › Vistas guardadas and Envíos programados '
      'walkthrough (real app, live mbe-api)', (tester) async {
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
            byKey('explore_catalog_loading').evaluate().isEmpty,
        'Explorar result (now ${uri()})',
        timeout: const Duration(seconds: 60),
      );
      await pumpFor(const Duration(milliseconds: 600));
      if (byKey('explore_error').evaluate().isNotEmpty) {
        throw TestFailure('Explorar error: ${textOf(byKey('explore_error'))}');
      }
    }

    final name = 'qa092 device ${DateTime.now().millisecondsSinceEpoch}';
    int? viewId;
    int? scheduleId;

    Future<int?> findViewId() async {
      final views = await container().read(savedViewsProvider.future);
      return views.where((v) => v.name == name).firstOrNull?.id;
    }

    await login(_adminUser, _adminPass);

    await step('1 save an Explorar report as a view', () async {
      await go('$analyticsExplorePath?m=net_sales&period=${_year.urlValue}');
      await waitForExplore();
      await tapKey('explore_save_view');
      await pumpUntil(byKey('save_view_dialog'));
      await tester.enterText(byKey('save_view_name'), name);
      // Guardar turns on once there is a name (#567).
      await tester.pump();
      await tapKey('save_view_submit');
      await pumpUntil(find.text('Vista guardada'));
      viewId = await findViewId();
      expect(viewId, isNotNull);
      note('saved view $viewId');
    });

    await step('2 find it in Vistas guardadas', () async {
      await revealNav('nav_dest_analytics-views');
      await tapKey('nav_dest_analytics-views');
      await pumpUntilTrue(
        () => location() == analyticsViewsPath,
        'Vistas guardadas (now ${uri()})',
      );
      await pumpUntil(find.text(name));
    });

    await step('3 open it on Explorar with the saved measure', () async {
      await tapFinder(find.text(name));
      await waitForExplore();
      expect(query().facetValues('m'), contains('net_sales'));
      note('opened ${uri()}');
    });

    await step('4 schedule it weekly', () async {
      final id = viewId ?? (throw TestFailure('no view from step 1'));
      await go(analyticsViewsPath);
      await tapKey('view_actions_$id');
      await tapKey('view_schedule_$id');
      await pumpUntil(byKey('schedule_dialog'));
      await tapKey('schedule_submit');
      await pumpUntil(find.text('Envío programado'));
      final schedules = await container().read(schedulesProvider.future);
      scheduleId = schedules.where((s) => s.viewId == id).firstOrNull?.id;
      expect(scheduleId, isNotNull);
      note('schedule $scheduleId');
    });

    await step('5 pause it from the list', () async {
      final id = scheduleId ?? (throw TestFailure('no schedule from step 4'));
      await revealNav('nav_dest_analytics-schedules');
      await tapKey('nav_dest_analytics-schedules');
      await pumpUntil(byKey('schedule_enabled_$id'));
      expect(
        tester.widget<Switch>(byKey('schedule_enabled_$id')).value,
        isTrue,
      );
      await tapKey('schedule_enabled_$id');
      await pumpUntilTrue(
        () =>
            tester.widget<Switch>(byKey('schedule_enabled_$id')).value == false,
        'the switch to read paused',
      );
    });

    await step('6 delete the view, and its schedule goes with it', () async {
      final id = viewId ?? (throw TestFailure('no view from step 1'));
      await go(analyticsViewsPath);
      await tapKey('view_actions_$id');
      await tapKey('view_delete_$id');
      await pumpUntil(byKey('delete_view_dialog'));
      await tapKey('delete_view_confirm');
      await pumpUntil(find.text('Vista eliminada'));
      viewId = null;
      final schedules = await container().read(schedulesProvider.future);
      expect(schedules.where((s) => s.id == scheduleId), isEmpty);
    });

    // Whatever failed, leave nothing behind.
    final leftover = viewId ?? await findViewId();
    if (leftover != null) {
      try {
        await container().read(savedViewsProvider.notifier).remove(leftover);
        note('cleaned up view $leftover');
      } on AppError catch (e) {
        note('view $leftover already gone: $e');
      }
    }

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
