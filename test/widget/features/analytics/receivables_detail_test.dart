import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/receivables_detail_link.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/analytics_detail_screen.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_link_providers.dart'
    show orderLinkTargetProvider;
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import '../../../golden/golden_harness.dart' show loadGoldenFonts;
import 'analytics_detail_compact_test.dart' show expectNothingCutOutsideTable;
import 'analytics_harness.dart';

/// Spec 088 T016: the `receivables` drill-down, the open credit orders
/// behind a receivables figure, from the fake's receivables page
/// (`receivablesDetailPageFixture`: an overdue order, a current one and one
/// without figures, Saldo 4,709.50).
void main() {
  late AnalyticsHarness harness;
  setUp(() => harness = AnalyticsHarness());

  final today = DateTime(2026, 12, 18);

  Future<GoRouter> pump(
    WidgetTester tester,
    String location, {
    User? who,
    Size surface = AnalyticsHarness.desktop,
  }) => harness.pumpRouter(
    tester,
    location: location,
    who: who ?? AnalyticsHarness.admin(),
    surface: surface,
    extraOverrides: [
      orderLinkTargetProvider.overrideWith(
        (ref, id) async => '/sales/orders/$id',
      ),
    ],
    routes: [
      GoRoute(
        path: analyticsPath,
        builder: (_, _) => const Scaffold(body: Text('tablero')),
      ),
      GoRoute(
        path: analyticsDetailPath,
        builder: (_, state) =>
            AnalyticsDetailScreen(query: DetailQuery.fromUri(state.uri)),
      ),
      GoRoute(
        path: '/sales/orders/:id',
        builder: (_, state) =>
            Scaffold(body: Text('pedido ${state.pathParameters['id']}')),
      ),
    ],
  );

  String text(WidgetTester tester, String k) =>
      tester.widget<Text>(key(k)).data!;

  testWidgets('the title, the balance-date scope, the columns and the Saldo '
      'sum', (tester) async {
    await pump(
      tester,
      receivablesDetailLocation(
        asOf: today,
        customerId: 4,
        range: AgingBucket.b31_60,
      ),
    );

    expect(key('analytics_detail_not_found'), findsNothing);
    expect(
      text(tester, 'analytics_detail_title'),
      'Cartera abierta al 2026-12-18',
    );
    expect(
      text(tester, 'analytics_detail_scope'),
      'Al 2026-12-18 · Todas las sucursales · Cliente #4 · '
      'Rango de antigüedad: 31–60 días · Sin IVA',
    );
    expect(text(tester, 'analytics_detail_sum_amount'), r'$4,709.50');
    expect(text(tester, 'analytics_detail_sum_total'), '3');

    for (final label in [
      'Folio',
      'Fecha',
      'Sucursal',
      'Cliente',
      'Vendedor',
      'Vencimiento',
      'Días vencido',
      'Rango',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    // The sum tile and the column.
    expect(find.text('Saldo'), findsAtLeast(2));

    // The overdue order: folio, due date, days and range.
    expect(key('analytics_detail_row_344062'), findsOne);
    expect(find.text('20489'), findsWidgets);
    expect(find.text(r'$3,199.00'), findsOne);
    expect(find.text('2026-11-09'), findsOne);
    expect(find.text('39'), findsOne);
    expect(find.text('31–60 días'), findsOne);
    // The current one, not yet due.
    expect(find.text('-7'), findsOne);
    expect(find.text('Al corriente'), findsOne);

    // Folio is frozen.
    final table = tester.widget<DataTableView<api.AnalyticsDetailItem>>(
      key('analytics_detail_table'),
    );
    expect(table.frozenColumns, 1);

    final request = harness.repository.detailCalls.single.toRequest();
    expect(request.kind, api.DetailKind.receivables);
    expect(request.start.toDateTime(), today);
    expect(request.end.toDateTime(), today);
  });

  testWidgets('"Solo vencidos" shows only with the overdue flag', (
    tester,
  ) async {
    await pump(tester, receivablesDetailLocation(asOf: today, overdue: true));
    expect(key('analytics_detail_flag_overdue'), findsOne);
    expect(find.text('Solo vencidos'), findsOne);
  });

  testWidgets('no flag chip without the flag', (tester) async {
    await pump(
      tester,
      receivablesDetailLocation(asOf: today, range: AgingBucket.current),
    );
    expect(key('analytics_detail_flag_overdue'), findsNothing);
  });

  testWidgets('the filters panel has no period: the list is a balance at '
      'one date', (tester) async {
    await pump(tester, receivablesDetailLocation(asOf: today));
    await tester.tap(key('analytics_detail_filters'));
    await tester.pumpAndSettle();

    expect(find.text('Ordenar por'), findsOne);
    expect(key('detail_period_thisMonth'), findsNothing);
  });

  testWidgets('a row opens its sales order', (tester) async {
    final router = await pump(tester, receivablesDetailLocation(asOf: today));

    await tester.tap(key('analytics_detail_row_344062'));
    await tester.pumpAndSettle();

    expect(currentRouteUri(router).path, '/sales/orders/344062');
    expect(find.text('pedido 344062'), findsOne);
  });

  testWidgets('without SalesOrders (7) read the rows open nothing', (
    tester,
  ) async {
    await pump(
      tester,
      receivablesDetailLocation(asOf: today),
      who: AnalyticsHarness.user(
        rights: const {SystemObject.accountsReceivable: 2},
      ),
    );

    final table = tester.widget<DataTableView<api.AnalyticsDetailItem>>(
      key('analytics_detail_table'),
    );
    expect(table.onRowTap, isNull);
  });

  testWidgets('compact: the sums and the table lay out at phone width', (
    tester,
  ) async {
    await pump(
      tester,
      receivablesDetailLocation(asOf: today, overdue: true),
      surface: AnalyticsHarness.phone,
    );

    expect(tester.takeException(), isNull);
    expect(key('analytics_detail_sums'), findsOne);
    expect(key('analytics_detail_sum_amount'), findsOne);
    expect(key('analytics_detail_row_344062'), findsOne);
    expect(key('analytics_detail_flag_overdue'), findsOne);
  });

  // Spec 088 T037: last, as it loads the real fonts for the rest of the file.
  group('compact at the largest text size', () {
    setUpAll(loadGoldenFonts);

    testWidgets('nothing overflows and nothing outside the table is cut', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue =
          TextSizeLevel.extraLarge.factor;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(
        tester,
        receivablesDetailLocation(asOf: today, overdue: true),
        surface: AnalyticsHarness.phone,
      );

      expect(tester.takeException(), isNull);
      expect(key('analytics_detail_scope'), findsOne);
      expect(key('analytics_detail_sum_amount'), findsOne);
      expect(key('analytics_detail_row_344062'), findsOne);
      expect(key('analytics_detail_flag_overdue'), findsOne);
      expectNothingCutOutsideTable(tester);
      // The page itself never scrolls sideways.
      expect(
        tester.getRect(find.byType(AppBar)).width,
        AnalyticsHarness.phone.width,
      );
    });
  });
}
