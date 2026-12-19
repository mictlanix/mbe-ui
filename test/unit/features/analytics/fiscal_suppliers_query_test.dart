import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';

void main() {
  final today = DateTime(2026, 12, 19);
  final lastMonth = (start: DateTime(2026, 11), end: DateTime(2026, 11, 30));

  FiscalSuppliersQuery parse(String query) => FiscalSuppliersQuery.fromQuery(
    ListQuery.fromUri(Uri.parse('/x?$query')),
    today,
  );

  FiscalSuppliersQuery base() =>
      FiscalSuppliersQuery(start: lastMonth.start, end: lastMonth.end);

  group('address', () {
    test('the default is the last complete month and is left out', () {
      final q = parse('');
      expect(q.start, lastMonth.start);
      expect(q.end, lastMonth.end);
      expect(q.groupBy, PurchasesGroupBy.supplier);
      expect(q.toQuery(today).facets, isEmpty);
    });

    test('every value round trips, in the canonical order', () {
      final q = FiscalSuppliersQuery(
        start: DateTime(2026, 1, 5),
        end: DateTime(2026, 3, 9),
        facilityId: 51,
        issuer: 'DRA2110148A1',
        groupBy: PurchasesGroupBy.month,
        productId: 7,
        supplierId: 86,
      );
      final uri = q.toQuery(today).toUri('/analytics/fiscal');
      expect(
        uri.query,
        'desde=2026-01-05&hasta=2026-03-09&sucursal=51&emisor=DRA2110148A1'
        '&agrupar=mes&producto=7&proveedor=86',
      );
      expect(FiscalSuppliersQuery.fromQuery(ListQuery.fromUri(uri), today), q);
    });

    test('unreadable values fall back to their defaults', () {
      final q = parse('desde=x&sucursal=a&agrupar=zzz&producto=-&emisor=');
      expect(q.start, lastMonth.start);
      expect(q.facilityId, isNull);
      expect(q.groupBy, PurchasesGroupBy.supplier);
      expect(q.productId, isNull);
      expect(q.issuer, isNull);
    });

    test('an end before the start takes the default for both', () {
      final q = parse('desde=2026-05-10&hasta=2026-05-01');
      expect(q.start, lastMonth.start);
      expect(q.end, lastMonth.end);
    });
  });

  group('requests', () {
    List<String> measures(api.AnalyticsQueryRequest r) => [
      for (final m in r.measures) m.name,
    ];

    test('the KPI row asks for the six measures', () {
      expect(measures(base().invoicingKpiRequest()), [
        'invoiced',
        'invoices',
        'outputVat',
        'uninvoicedSales',
        'invoiceCoverage',
        'invoicingLag',
      ]);
    });

    test('an issuer drops the three sales-side measures and filters', () {
      final r = base().copyWith(issuer: 'DRA2110148A1').invoicingKpiRequest();
      expect(measures(r), ['invoiced', 'invoices', 'outputVat']);
      expect(r.filters!.single.dimension, api.DimensionKey.issuer);
      expect(r.filters!.single.values.toList(), ['DRA2110148A1']);
    });

    test('the type table groups by type and status', () {
      final r = base().documentTypeRequest();
      expect(r.dimensions!.toList(), [
        api.DimensionKey.documentType,
        api.DimensionKey.documentStatus,
      ]);
      expect(measures(r), ['invoices', 'invoiced', 'paymentReceipts']);
    });

    test('a count asks for the cell the tap opens', () {
      final q = base()
          .copyWith(issuer: 'X')
          .documentCountQuery(
            FiscalDocumentType.creditNote,
            FiscalDocumentStatus.cancelled,
          );
      expect(q.kind, api.DetailKind.invoices);
      expect(q.filters, [
        (dimension: api.DimensionKey.issuer, value: 'X'),
        (dimension: api.DimensionKey.documentType, value: 'credit_note'),
        (dimension: api.DimensionKey.documentStatus, value: 'cancelled'),
      ]);
    });

    test('the export names every status', () {
      final q = base().invoicesDetail(allStatuses: true);
      expect(
        [for (final f in q.filters) f.value],
        ['stamped', 'cancelled', 'pending'],
      );
    });

    test('by supplier there is no sale price and no spread', () {
      final r = base().purchasesRequest(cost: true);
      expect(measures(r), [
        'purchases',
        'purchaseOrders',
        'purchaseQuantity',
        'receivedQuantity',
        'averagePurchasePrice',
      ]);
      expect(r.dimensions!.single, api.DimensionKey.supplier);
    });

    test('by product the sale price shows, the spread only with cost', () {
      final q = base().copyWith(groupBy: PurchasesGroupBy.product);
      expect(
        measures(q.purchasesRequest(cost: false)),
        contains('averageSalePrice'),
      );
      expect(
        measures(q.purchasesRequest(cost: false)),
        isNot(contains('purchaseSaleSpreadPct')),
      );
      expect(
        measures(q.purchasesRequest(cost: true)),
        contains('purchaseSaleSpreadPct'),
      );
      expect(q.purchasesRequest(cost: true).top, kPurchasesProductTop);
    });

    test('by month the grain is month and the filters reach the request', () {
      final r = base()
          .copyWith(
            groupBy: PurchasesGroupBy.month,
            productId: 7,
            supplierId: 86,
          )
          .purchasesRequest(cost: false);
      expect(r.grain, api.Grain.month);
      expect(r.dimensions!.single, api.DimensionKey.date);
      expect(
        [for (final f in r.filters!) f.dimension],
        [api.DimensionKey.product, api.DimensionKey.supplier],
      );
    });
  });
}
