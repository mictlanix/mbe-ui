import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_result_view.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// Spec 091 (T016): Explorar's fiscal and purchases cells open the documents
/// and purchase lines behind them, for a holder of the right of their kind.

const _tall = Size(1600, 2000);

api.AnalyticsFilter _drill(api.DimensionKey d, String v) => api.AnalyticsFilter(
  (b) => b
    ..dimension = d
    ..values.add(v),
);

ExploreRow _row(String value, Map<String, String?> values) => ExploreRow(
  keys: [
    RowKey(dimension: api.DimensionKey.issuer, value: value, label: value),
  ],
  values: values,
  drill: [_drill(api.DimensionKey.issuer, value)],
);

const _byIssuer = ExploreDefinition(
  measures: [api.MeasureKey.invoiced],
  dimensions: [api.DimensionKey.issuer],
  comparison: ExploreComparison.none,
);

void main() {
  late AnalyticsHarness harness;
  late List<Uri> opened;

  setUp(() {
    harness = AnalyticsHarness();
    opened = [];
    harness.repository.queryResult = ExploreResult(
      asOf: DateTime(2026, 12, 16, 10),
      rows: [
        _row('DRA2110148A1', {
          'invoiced': '469.03',
          'invoices': '17',
          'output_vat': '74.97',
          'payment_receipts': '0.00',
          'uninvoiced_sales': '172.43',
          'standalone_invoiced': '12.00',
          'invoice_coverage': '0.4898',
          'purchases': '1050.60',
          'purchase_orders': '10',
          'purchase_quantity': '24.938',
          'received_quantity': '3',
          'average_purchase_price': '42.12',
        }),
      ],
      totals: const ExploreRow(values: {'invoiced': '469.03'}),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    ExploreDefinition definition = _byIssuer,
    User? who,
  }) => harness.pumpRouter(
    tester,
    location: analyticsExplorePath,
    who:
        who ??
        AnalyticsHarness.user(
          rights: const {
            SystemObject.fiscalDocuments: 2,
            SystemObject.salesOrders: 2,
            SystemObject.purchasesOrders: 2,
          },
        ),
    surface: _tall,
    routes: [
      GoRoute(
        path: analyticsExplorePath,
        builder: (_, _) => Scaffold(
          body: SingleChildScrollView(
            child: ExploreResultView(
              definition: definition.copyWith(view: ExploreView.table),
              catalog: catalogFixture(),
              onViewChanged: (_) {},
            ),
          ),
        ),
      ),
      GoRoute(
        path: analyticsDetailPath,
        builder: (_, state) {
          opened.add(state.uri);
          return const Text('Detalle');
        },
      ),
    ],
  );

  const kinds = {
    api.MeasureKey.invoiced: 'invoices',
    api.MeasureKey.invoices: 'invoices',
    api.MeasureKey.outputVat: 'invoices',
    api.MeasureKey.paymentReceipts: 'invoices',
    api.MeasureKey.uninvoicedSales: 'uninvoiced_lines',
    api.MeasureKey.purchases: 'purchases',
    api.MeasureKey.purchaseQuantity: 'purchases',
    api.MeasureKey.receivedQuantity: 'purchases',
    api.MeasureKey.purchaseOrders: 'purchases',
  };

  for (final e in kinds.entries) {
    testWidgets('a ${e.key.name} cell opens ${e.value} with the issuer', (
      tester,
    ) async {
      await pump(tester, definition: _byIssuer.copyWith(measures: [e.key]));

      await tester.tap(find.byKey(Key('explore_cell_0_${wireOf(e.key)}')));
      await tester.pumpAndSettle();

      final uri = opened.single;
      expect(uri.path, analyticsDetailPath);
      expect(uri.queryParameters['kind'], e.value);
      final f = uri.queryParametersAll['f']!;
      expect(f, contains('issuer:DRA2110148A1'));
      // Receipts add their type to the row's own filter.
      expect(
        f.contains('document_type:payment_receipt'),
        e.key == api.MeasureKey.paymentReceipts,
      );
    });
  }

  for (final m in [
    api.MeasureKey.standaloneInvoiced,
    api.MeasureKey.invoiceCoverage,
    api.MeasureKey.averagePurchasePrice,
  ]) {
    testWidgets('a ${m.name} cell does not tap', (tester) async {
      await pump(tester, definition: _byIssuer.copyWith(measures: [m]));

      await tester.tap(
        find.byKey(Key('explore_cell_0_${wireOf(m)}')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(opened, isEmpty);
    });
  }

  testWidgets('without the right of the kind the cell does not tap', (
    tester,
  ) async {
    await pump(
      tester,
      who: AnalyticsHarness.user(
        rights: const {SystemObject.fiscalDocumentsReport: 2},
      ),
    );

    await tester.tap(find.byKey(const Key('explore_cell_0_invoiced')));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
    expect(find.text('Detalle'), findsNothing);
  });
}
