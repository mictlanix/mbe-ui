import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';

import '../../../unit/features/sales/payments_summary_fixtures.dart';
import 'payments_list_screen_test.dart';

/// Spec 089 US2 (T017, Pagos side): every figure of the strip opens the
/// payments behind it.
void main() {
  late PaymentsMocks mocks;
  late SummaryFakes fakes;

  setUp(() {
    mocks = PaymentsMocks();
    fakes = SummaryFakes();
    stubPayments(mocks.payments, [testPayment()]);
    stubSearch(mocks.payments, [testPayment()]);
  });

  final detailRoute = GoRoute(
    path: analyticsDetailPath,
    builder: (_, _) =>
        const Scaffold(body: Text('detail', key: Key('detail_stand_in'))),
  );

  Finder byKey(String k) => find.byKey(Key(k));

  Future<GoRouter> pump(
    WidgetTester tester, {
    User? user,
    String location = '/sales/payments?date-from=2025-03-01&date-to=2025-03-31',
  }) async {
    final (router, _) = await pumpPaymentsSummary(
      tester,
      mocks,
      fakes,
      user: user,
      initialLocation: location,
      extraRoutes: [detailRoute],
    );
    return router;
  }

  /// The detail query the last push opened.
  DetailQuery opened(GoRouter router) {
    expect(byKey('detail_stand_in'), findsOneWidget);
    return DetailQuery.fromUri(currentRouteUri(router))!;
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(byKey('payments_summary_group_next'));
    await tester.pumpAndSettle();
  }

  Future<void> tapTile(WidgetTester tester, String key) async {
    await tester.tap(byKey(key));
    await tester.pumpAndSettle();
  }

  final march = DateTime(2025, 3, 1);
  final marchEnd = DateTime(2025, 3, 31);

  group('the three figures', () {
    testWidgets('Pagos and Cobrado open the collected payments of the '
        'period and branch', (tester) async {
      final router = await pump(tester);

      await tapTile(tester, 'payments_kpi_payments');
      var q = opened(router);
      expect(q.kind, api.DetailKind.payments);
      expect(q.flag, api.DetailFlag.collected);
      expect(q.start, march);
      expect(q.end, marchEnd);
      expect(q.facilityId, 9);
      expect(q.filters, isEmpty);

      router.pop();
      await tester.pumpAndSettle();
      await tapTile(tester, 'payments_kpi_collected');
      q = opened(router);
      expect(q.kind, api.DetailKind.payments);
      expect(q.flag, api.DetailFlag.collected);
      expect(q.facilityId, 9);
    });

    testWidgets('Reembolsos pagados opens the paid-out flag', (tester) async {
      final router = await pump(tester);

      await tapTile(tester, 'payments_kpi_refunds_paid_out');

      final q = opened(router);
      expect(q.kind, api.DetailKind.payments);
      expect(q.flag, api.DetailFlag.paidOut);
    });

    testWidgets('the list\'s customer, method and cash session narrow the '
        'drill-down', (tester) async {
      final router = await pump(
        tester,
        location:
            '/sales/payments?date-from=2025-03-01&date-to=2025-03-31'
            '&customer=7&method=4&cash-session=77',
      );

      await tapTile(tester, 'payments_kpi_collected');

      final q = opened(router);
      expect(q.filters, [
        (dimension: api.DimensionKey.customer, value: '7'),
        (dimension: api.DimensionKey.paymentMethod, value: '4'),
        (dimension: api.DimensionKey.cashSession, value: '77'),
      ]);
    });

    testWidgets('a zero figure is inert', (tester) async {
      fakes.summary.result = const PaymentsSummary(
        payments: 0,
        collected: '0.00',
        refundsPaidOut: '0.00',
      );
      final router = await pump(tester);

      for (final k in [
        'payments_kpi_payments',
        'payments_kpi_collected',
        'payments_kpi_refunds_paid_out',
      ]) {
        await tester.tap(byKey(k));
        await tester.pumpAndSettle();
        expect(byKey('detail_stand_in'), findsNothing, reason: k);
      }
      expect(currentRouteUri(router).path, '/sales/payments');
    });
  });

  group('the breakdown', () {
    testWidgets('a method tile opens the collected payments of that method '
        'and the list\'s branch', (tester) async {
      final router = await pump(tester);
      await next(tester); // 1: Efectivo

      await tapTile(tester, 'payments_summary_row_1');

      final q = opened(router);
      expect(q.kind, api.DetailKind.payments);
      expect(q.flag, api.DetailFlag.collected);
      expect(q.facilityId, 9);
      expect(q.filters, [
        (dimension: api.DimensionKey.paymentMethod, value: '1'),
      ]);
    });

    testWidgets('a method tile replaces the list\'s own method filter', (
      tester,
    ) async {
      fakes.summary.result = aPaymentsSummary();
      final router = await pump(
        tester,
        location:
            '/sales/payments?date-from=2025-03-01&date-to=2025-03-31&method=4',
      );
      await next(tester);

      await tapTile(tester, 'payments_summary_row_1');

      expect(opened(router).filters, [
        (dimension: api.DimensionKey.paymentMethod, value: '1'),
      ]);
    });

    testWidgets('the zero row is inert', (tester) async {
      final router = await pump(tester);

      // The first tile is No aplica, 0 payments, 0.00.
      await tapTile(tester, 'payments_summary_row_0');

      expect(byKey('detail_stand_in'), findsNothing);
      expect(currentRouteUri(router).path, '/sales/payments');
    });

    testWidgets('a branch tile opens that branch, and no method filter', (
      tester,
    ) async {
      final router = await pump(
        tester,
        user: summaryUser(editor: true, administrator: true),
        location:
            '/sales/payments?scope=all&date-from=2025-03-01&date-to=2025-03-31'
            '&resumen=sucursal',
      );
      expect(fakes.summary.calls.single.by, SummaryBy.facility);
      await next(tester); // 2: Sucursal 2

      await tapTile(tester, 'payments_summary_row_2');

      final q = opened(router);
      expect(q.facilityId, 2);
      expect(q.flag, api.DetailFlag.collected);
      expect(q.filters, isEmpty);
    });

    testWidgets('Otros opens nothing, and a "Sin valor" row opens nothing', (
      tester,
    ) async {
      fakes.summary.result = const PaymentsSummary(
        payments: 5,
        collected: '70.00',
        refundsPaidOut: '0.00',
        rows: [
          SummaryRow(value: '', label: '', payments: 3, collected: '30.00'),
        ],
        others: SummaryRow(
          value: '',
          label: 'x',
          payments: 2,
          collected: '40.00',
        ),
      );
      final router = await pump(tester);

      await tapTile(tester, 'payments_summary_row_');
      expect(byKey('detail_stand_in'), findsNothing);
      await next(tester);
      await tapTile(tester, 'payments_summary_row_others');
      expect(byKey('detail_stand_in'), findsNothing);
      expect(currentRouteUri(router).path, '/sales/payments');
    });
  });

  group('rights', () {
    testWidgets('the payments family without Customer Payments (8) shows the '
        'figures and no taps', (tester) async {
      final router = await pump(
        tester,
        user: paymentsUser(
          customerPaymentsRead: false,
          extraRights: {SystemObject.receivedPayments: 2},
        ),
      );
      // Without 8 the screen's own list is not offered; the strip may still
      // sit above a refusal, so look at the strip only.
      expect(byKey('payments_summary'), findsOneWidget);
      for (final k in [
        'payments_kpi_payments',
        'payments_kpi_collected',
        'payments_kpi_refunds_paid_out',
      ]) {
        await tester.tap(byKey(k));
        await tester.pumpAndSettle();
        expect(byKey('detail_stand_in'), findsNothing, reason: k);
      }
      await next(tester);
      await tapTile(tester, 'payments_summary_row_1');
      expect(byKey('detail_stand_in'), findsNothing);
      expect(currentRouteUri(router).path, '/sales/payments');
    });
  });
}
