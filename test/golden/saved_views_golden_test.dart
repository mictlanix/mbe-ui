import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/app/router/shell_safe_router.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/saved_view_target.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_history_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedules_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/views/save_view_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_screen.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';

import '../unit/features/analytics/fake_saved_views_repository.dart';
import '../unit/features/analytics/saved_views_fixtures.dart';
import '../widget/features/analytics/analytics_harness.dart'
    show AnalyticsHarness;
import 'golden_harness.dart';

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._user);
  final User _user;
  @override
  Future<AuthState> build() async =>
      AuthState.authenticated(token: 't', user: _user);
}

/// Spec 092 T032 — Vistas guardadas, Envíos programados, the send history,
/// the save dialog and the schedule editor, light and dark, narrow and
/// wide. Faked data, today fixed.
///
/// Goldens are checked on the CI machine (mbe-ui#209), not locally.
void main() {
  late FakeSavedViewsRepository fake;

  final admin = AnalyticsHarness.user(
    rights: AnalyticsHarness.none,
    administrator: true,
    userId: 'admin',
  );

  setUpAll(loadGoldenFonts);
  setUp(() {
    fake = FakeSavedViewsRepository(
      views: [
        ...someSavedViews(),
        aSavedView(id: 6, name: 'Cobranza semanal', sharedWith: ['ana']),
      ],
      schedules: someSchedules(),
      sends: {1: someSends()},
    );
  });

  Future<void> matrix(
    WidgetTester tester,
    String name,
    String location,
    User who, {
    Widget? dialog,
  }) => expectGoldenMatrix(
    tester,
    name,
    (brightness, width) {
      final router = ShellSafeGoRouter(
        initialLocation: location,
        routes: [
          GoRoute(
            path: analyticsViewsPath,
            builder: (_, state) => Scaffold(
              body: SavedViewsScreen(query: ListQuery.fromUri(state.uri)),
            ),
          ),
          GoRoute(
            path: analyticsSchedulesPath,
            builder: (_, state) => Scaffold(
              body: SchedulesScreen(query: ListQuery.fromUri(state.uri)),
            ),
            routes: [
              GoRoute(
                path: ':scheduleId',
                builder: (_, state) => ScheduleHistoryScreen(
                  scheduleId: int.parse(state.pathParameters['scheduleId']!),
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/dialog',
            builder: (_, _) => Scaffold(body: Center(child: dialog)),
          ),
        ],
      );
      addTearDown(router.dispose);
      return Router.withConfig(
        key: ValueKey('$brightness$width'),
        config: router,
      );
    },
    overrides: [
      authProvider.overrideWith(() => _FixedAuthNotifier(who)),
      savedViewsRepositoryProvider.overrideWithValue(fake),
      analyticsTodayProvider.overrideWithValue(DateTime(2026, 12, 21)),
    ],
  );

  testWidgets('Vistas guardadas: own and shared', (tester) async {
    await matrix(tester, 'saved_views_list', analyticsViewsPath, admin);
  });

  testWidgets('Vistas guardadas: filtered to shared', (tester) async {
    await matrix(
      tester,
      'saved_views_list_shared',
      '$analyticsViewsPath?propietario=compartidas',
      admin,
    );
  });

  testWidgets('Vistas guardadas: empty', (tester) async {
    fake.views.clear();
    await matrix(tester, 'saved_views_empty', analyticsViewsPath, admin);
  });

  testWidgets('Vistas guardadas: error', (tester) async {
    fake.alwaysFail['listViews'] = const AppError.server();
    await matrix(tester, 'saved_views_error', analyticsViewsPath, admin);
  });

  testWidgets('Envíos programados: administrator', (tester) async {
    await matrix(tester, 'schedules_list_admin', analyticsSchedulesPath, admin);
  });

  testWidgets('Envíos programados: not an administrator', (tester) async {
    fake.schedules.removeWhere((s) => s.id == 3);
    await matrix(
      tester,
      'schedules_list_user',
      analyticsSchedulesPath,
      AnalyticsHarness.user(rights: AnalyticsHarness.none, userId: 'admin'),
    );
  });

  testWidgets('the send history, every outcome', (tester) async {
    await matrix(tester, 'schedule_history', analyticsSchedulePath(1), admin);
  });

  testWidgets('the save dialog', (tester) async {
    await matrix(
      tester,
      'save_view_dialog',
      '/dialog',
      admin,
      dialog: SaveViewDialog(
        mode: SaveViewMode.create,
        target: DashboardTarget.from(
          const DashboardChoice(),
          scope: const WideAccountsScope(),
        ),
      ),
    );
  });

  for (final (name, kind, schedule) in [
    ('weekly', SavedViewKind.report, null),
    ('monthly', SavedViewKind.report, someSchedules()[1]),
    ('dashboard', SavedViewKind.dashboard, null),
  ]) {
    testWidgets('the schedule editor: $name', (tester) async {
      await matrix(
        tester,
        'schedule_dialog_$name',
        '/dialog',
        admin,
        dialog: ScheduleDialog(
          viewId: 1,
          viewName: 'Ventas del mes',
          viewKind: kind,
          schedule: schedule,
        ),
      );
    });
  }
}
