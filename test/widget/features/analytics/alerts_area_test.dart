import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/alerts_area.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// The overdue-credit-orders alert for branch 12, with VAT included.
AlertFigure _overdueAlert() => AlertFigure(
  key: 'overdue_credit_orders',
  facilityId: 12,
  count: 4,
  amount: '25000.00',
  detail: DetailQuery(
    kind: api.DetailKind.orders,
    flag: api.DetailFlag.overdue,
    start: DateTime(2026, 12, 1),
    end: DateTime(2026, 12, 16),
    facilityId: 12,
    vat: api.VatTreatment.included,
  ).toRequest(),
);

void main() {
  late AnalyticsHarness harness;
  setUp(() => harness = AnalyticsHarness());

  Future<GoRouter> pump(
    WidgetTester tester,
    List<AlertFigure> alerts, {
    User? who,
  }) => harness.pumpRouter(
    tester,
    who: who,
    location: analyticsPath,
    routes: [
      GoRoute(
        path: analyticsPath,
        builder: (_, _) => Scaffold(
          body: SingleChildScrollView(child: AlertsArea(alerts: alerts)),
        ),
      ),
      GoRoute(
        path: analyticsDetailPath,
        builder: (_, _) => const Scaffold(body: Text('detail')),
      ),
    ],
  );

  // A tile's key is on its figure; the card around it is an InkWell with a
  // chevron only when it has an onTap.
  Finder inkWellOf(String tileKey) =>
      find.ancestor(of: key(tileKey), matching: find.byType(InkWell));
  Finder chevronIn(String tileKey) => find.descendant(
    of: inkWellOf(tileKey),
    matching: find.byIcon(Icons.chevron_right),
  );

  testWidgets('tapping an alert pushes its drill-down with every field and '
      'the alert key', (tester) async {
    final router = await pump(tester, [
      _overdueAlert(),
    ], who: AnalyticsHarness.admin());

    expect(chevronIn('analytics_alert_overdue_credit_orders_12'), findsOne);
    await tester.tap(key('analytics_alert_overdue_credit_orders_12'));
    await tester.pumpAndSettle();

    final uri = currentRouteUri(router);
    expect(uri.path, analyticsDetailPath);
    expect(uri.queryParameters, {
      'alert': 'overdue_credit_orders',
      'kind': 'orders',
      'flag': 'overdue',
      'from': '2026-12-01',
      'to': '2026-12-16',
      'facility': '12',
      'vat': 'included',
    });
    // Pushed: Tablero is still underneath.
    expect(router.canPop(), isTrue);
  });

  testWidgets('the payables alert has no detail and is not tappable', (
    tester,
  ) async {
    final router = await pump(tester, [
      alertWithoutDetail,
    ], who: AnalyticsHarness.admin());

    expect(key('analytics_alert_payables_overdue'), findsOne);
    expect(find.textContaining('2 · '), findsOne);
    expect(inkWellOf('analytics_alert_payables_overdue'), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    await tester.tap(key('analytics_alert_payables_overdue'));
    await tester.pumpAndSettle();
    expect(currentRouteUri(router).path, analyticsPath);
  });

  testWidgets('with SalesByCustomer (34) only, the overdue-orders alert shows '
      'its count but is not tappable', (tester) async {
    final router = await pump(tester, [
      alertWithDetail(),
    ], who: AnalyticsHarness.user(rights: AnalyticsHarness.salesOnly));

    expect(find.textContaining('4 · '), findsOne);
    expect(inkWellOf('analytics_alert_overdue_credit_orders'), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    await tester.tap(key('analytics_alert_overdue_credit_orders'));
    await tester.pumpAndSettle();
    expect(currentRouteUri(router).path, analyticsPath);
  });

  testWidgets('with SalesOrders (7) added, the same alert opens', (
    tester,
  ) async {
    final router = await pump(
      tester,
      [alertWithDetail()],
      who: AnalyticsHarness.user(
        rights: {...AnalyticsHarness.salesOnly, SystemObject.salesOrders: 2},
      ),
    );

    expect(chevronIn('analytics_alert_overdue_credit_orders'), findsOne);
    await tester.tap(key('analytics_alert_overdue_credit_orders'));
    await tester.pumpAndSettle();
    expect(currentRouteUri(router).path, analyticsDetailPath);
  });

  testWidgets('a refund alert for two branches shows two tiles, each naming '
      'its branch', (tester) async {
    AlertFigure refund(int facility) => AlertFigure(
      key: 'refund_rate',
      facilityId: facility,
      count: 1,
      amount: '10.00',
    );
    await pump(tester, [refund(1), refund(2)], who: AnalyticsHarness.admin());

    expect(key('analytics_alert_refund_rate_1'), findsOne);
    expect(key('analytics_alert_refund_rate_2'), findsOne);
    expect(find.text('Devoluciones en Sucursal 1'), findsOne);
    expect(find.text('Devoluciones en Sucursal 2'), findsOne);
  });
}
