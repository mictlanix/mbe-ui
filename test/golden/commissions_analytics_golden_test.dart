import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/app/router/shell_safe_router.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/commissions/data/commission_analytics_repository_impl.dart';
import 'package:mbe_ui/features/commissions/data/commission_repository_impl.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';
import 'package:mbe_ui/features/commissions/presentation/mine/my_commissions_screen.dart';
import 'package:mbe_ui/features/commissions/presentation/periods/commission_periods_screen.dart';

import '../unit/features/analytics/fake_analytics_repository.dart';
import '../unit/features/commissions/commission_analytics_fixtures.dart';
import '../unit/features/commissions/commission_fixtures.dart';
import '../unit/features/commissions/fake_commission_analytics_repository.dart';
import '../widget/features/commissions/commission_harness.dart';
import 'golden_harness.dart';

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._user);
  final User _user;
  @override
  Future<AuthState> build() async =>
      AuthState.authenticated(token: 't', user: _user);
}

/// Spec 090 T038: Comisiones del mes (open with the chart and its faded
/// months, closed, by label, the branch caption, empty, a failed summary)
/// and Mis comisiones, light and dark, narrow and wide. Faked data.
///
/// Goldens are checked on the CI machine (mbe-ui#209), not locally.
void main() {
  const august = CommissionMonth(year: 2026, month: 8);
  // Tall, so the chart under the table is in the picture.
  const height = 1500.0;

  late MockCommissionRepository repo;
  late FakeCommissionAnalyticsRepository analytics;

  setUpAll(loadGoldenFonts);
  setUp(() {
    repo = MockCommissionRepository();
    analytics = FakeCommissionAnalyticsRepository();
    when(() => repo.listPeriods()).thenAnswer((_) async => []);
    when(() => repo.listAgents()).thenAnswer((_) async => [anAgent()]);
    when(
      () => repo.getPeriod(august),
    ).thenAnswer((_) async => aPeriod(lines: const []));
  });

  Future<void> matrix(
    WidgetTester tester,
    String name,
    String location,
    User who,
  ) => expectGoldenMatrix(
    tester,
    name,
    (brightness, width) {
      final router = ShellSafeGoRouter(
        initialLocation: location,
        routes: [
          commissionMonthRoute(),
          ShellRoute(
            builder: (_, _, child) => Scaffold(body: child),
            routes: [myCommissionsRoute()],
          ),
        ],
      );
      addTearDown(router.dispose);
      return Router.withConfig(
        key: ValueKey('$brightness$width'),
        config: router,
      );
    },
    height: height,
    overrides: <Override>[
      authProvider.overrideWith(() => _FixedAuthNotifier(who)),
      commissionRepositoryProvider.overrideWithValue(repo),
      commissionAnalyticsRepositoryProvider.overrideWithValue(analytics),
      analyticsRepositoryProvider.overrideWithValue(FakeAnalyticsRepository()),
      employeeDisplayNameProvider.overrideWith(
        (ref, id) async => 'Empleado $id',
      ),
    ],
  );

  final admin = CommissionHarness.user(administrator: true);
  const month = '/commissions/2026/8';

  testWidgets('the month, open: the chart with its provisional months', (
    tester,
  ) async {
    await matrix(tester, 'commissions_month_open', month, admin);
  });

  testWidgets('the month, closed', (tester) async {
    when(() => repo.getPeriod(august)).thenAnswer(
      (_) async => aPeriod(
        status: CommissionPeriodStatus.closed,
        lines: const [],
      ).copyWith(closedAt: DateTime(2026, 9, 2, 9), closedBy: 4),
    );
    analytics.seriesResult = _allClosed();
    await matrix(tester, 'commissions_month_closed', month, admin);
  });

  testWidgets('the month, by label', (tester) async {
    await matrix(
      tester,
      'commissions_month_by_label',
      '$month?group=label',
      admin,
    );
  });

  testWidgets('the month, branch caption', (tester) async {
    analytics.summaryResult = aSummaryByAgent(branchOnly: true);
    await matrix(tester, 'commissions_month_branch_only', month, admin);
  });

  testWidgets('the month, empty', (tester) async {
    analytics.summaryResult = emptyCommissionSummary;
    await matrix(tester, 'commissions_month_empty', month, admin);
  });

  testWidgets('the month, the summary failed', (tester) async {
    analytics.summaryHandler = (_) async => throw const AppError.server();
    await matrix(tester, 'commissions_month_error', month, admin);
  });

  testWidgets('Mis comisiones', (tester) async {
    await matrix(
      tester,
      'commissions_mine',
      '/my-commissions/2026/8',
      CommissionHarness.agentUser(),
    );
  });
}

CommissionSeries _allClosed() {
  final series = aSeries();
  return CommissionSeries(
    months: series.months,
    slots: [for (final p in series.slots) p?.copyWith(provisional: false)],
  );
}
