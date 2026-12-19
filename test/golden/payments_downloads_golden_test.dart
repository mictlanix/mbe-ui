import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/app/router/shell_safe_router.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/downloads/downloads_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_tracker.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/cash_session_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/customer_payment_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/payment_method_option_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/payments_summary_repository_impl.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_list_screen.dart';

import '../unit/features/analytics/analytics_fixtures.dart';
import '../unit/features/analytics/fake_analytics_repository.dart';
import '../unit/features/sales/fake_payments_summary_repository.dart';
import '../widget/features/analytics/analytics_harness.dart'
    show AnalyticsHarness;
import '../widget/features/sales/payments_list_screen_test.dart'
    show PaymentsMocks, stubPayments, summaryUser, testPayment;
import 'golden_harness.dart';

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._user);
  final User _user;
  @override
  Future<AuthState> build() async =>
      AuthState.authenticated(token: 't', user: _user);
}

/// The tracker holding one job of each status, without polling.
class _SeededTracker extends ExportTracker {
  @override
  Map<int, ExportJob> build() {
    ExportJob job(
      int id,
      ExportJobStatus status, {
      DateTime? expiry,
      int? rows,
    }) => exportJobFixture(status: status, id: id, format: ExportFormat.csv)
        .copyWith(
          title: 'Pagos',
          filename: 'pagos_2026-11-01_2026-11-30.csv',
          expiryTime: expiry,
          rowCount: rows,
        );
    return {
      41: job(41, ExportJobStatus.ready, expiry: DateTime.utc(2099), rows: 17),
      42: job(42, ExportJobStatus.running),
      43: job(43, ExportJobStatus.ready, expiry: DateTime.utc(2000), rows: 9),
      44: job(44, ExportJobStatus.failed),
    };
  }
}

/// Spec 089 T034 — Pagos with the summary (data, no period, error) and
/// Descargas CSV (three cards and one job of each status; Pagos-only
/// access), light and dark, compact (narrow) and expanded (wide). Faked
/// data, today fixed.
///
/// Goldens are checked on the CI machine (mbe-ui#209), not locally.
void main() {
  late PaymentsMocks mocks;
  late FakePaymentsSummaryRepository summary;
  late FakeAnalyticsRepository analytics;

  setUpAll(loadGoldenFonts);
  setUp(() {
    mocks = PaymentsMocks();
    stubPayments(mocks.payments, [
      for (var i = 1; i <= 6; i++)
        testPayment(id: 500 + i, serial: i, amount: '${i * 250}.00'),
    ]);
    summary = FakePaymentsSummaryRepository();
    analytics = FakeAnalyticsRepository();
  });

  Future<void> matrix(
    WidgetTester tester,
    String name,
    String location,
    String routePath,
    User who,
    Widget Function(GoRouterState state) screen, {
    List<Override> extra = const [],
  }) => expectGoldenMatrix(
    tester,
    name,
    (brightness, width) {
      final router = ShellSafeGoRouter(
        initialLocation: location,
        routes: [
          GoRoute(
            path: routePath,
            builder: (_, state) => Scaffold(body: screen(state)),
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
      customerPaymentRepositoryProvider.overrideWithValue(mocks.payments),
      customerRepositoryProvider.overrideWithValue(mocks.customers),
      paymentMethodOptionRepositoryProvider.overrideWithValue(mocks.options),
      cashSessionRepositoryProvider.overrideWithValue(mocks.cashSessions),
      paymentsSummaryRepositoryProvider.overrideWithValue(summary),
      analyticsRepositoryProvider.overrideWithValue(analytics),
      analyticsTodayProvider.overrideWithValue(DateTime(2026, 12, 18)),
      facilityDisplayNameProvider.overrideWith(
        (ref, id) async => 'Sucursal $id',
      ),
      ...extra,
    ],
  );

  Widget pagos(GoRouterState state) =>
      PaymentsListScreen(query: ListQuery.fromUri(state.uri));
  Widget downloads(GoRouterState state) =>
      DownloadsScreen(query: ListQuery.fromUri(state.uri));

  testWidgets('Pagos: the summary for March 2025', (tester) async {
    await matrix(
      tester,
      'payments_summary',
      '/sales/payments?date-from=2025-03-01&date-to=2025-03-31',
      '/sales/payments',
      summaryUser(),
      pagos,
    );
  });

  testWidgets('Pagos: no period, so no summary figures', (tester) async {
    await matrix(
      tester,
      'payments_summary_no_period',
      '/sales/payments',
      '/sales/payments',
      summaryUser(),
      pagos,
    );
  });

  testWidgets('Pagos: the summary failed', (tester) async {
    summary.handler = (_) async => throw const AppError.server();
    await matrix(
      tester,
      'payments_summary_error',
      '/sales/payments?date-from=2025-03-01&date-to=2025-03-31',
      '/sales/payments',
      summaryUser(),
      pagos,
    );
  });

  testWidgets('Descargas CSV: three files, one job of each status', (
    tester,
  ) async {
    await matrix(
      tester,
      'downloads_admin',
      analyticsDownloadsPath,
      analyticsDownloadsPath,
      AnalyticsHarness.admin(),
      downloads,
      extra: [exportTrackerProvider.overrideWith(_SeededTracker.new)],
    );
  });

  testWidgets('Descargas CSV: Pagos only, fixed branch', (tester) async {
    await matrix(
      tester,
      'downloads_payments_only',
      analyticsDownloadsPath,
      analyticsDownloadsPath,
      AnalyticsHarness.user(
        rights: const {
          SystemObject.downloadCSVFiles: 2,
          SystemObject.customerPayments: 2,
          SystemObject.receivedPayments: 2,
        },
      ),
      downloads,
    );
  });
}
