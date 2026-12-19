import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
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

    test('the export names stamped and cancelled, never pending (the server '
        'answers 500 to a filter naming it, mbe-api#399)', () {
      final q = base().invoicesDetail(allStatuses: true);
      expect([for (final f in q.filters) f.value], ['stamped', 'cancelled']);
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

    test('a supplier filter drops the sale price and the spread too: the '
        'server refuses them filtered by supplier', () {
      final q = base().copyWith(
        groupBy: PurchasesGroupBy.product,
        supplierId: 86,
      );
      expect(q.canAskSalePrice, isFalse);
      final m = measures(q.purchasesRequest(cost: true));
      expect(m, isNot(contains('averageSalePrice')));
      expect(m, isNot(contains('purchaseSaleSpreadPct')));
      expect(
        base().copyWith(groupBy: PurchasesGroupBy.month).canAskSalePrice,
        isTrue,
      );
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

  group('the export sources (T025)', () {
    test('Facturación: the invoices with every status named, for the period, '
        'branch and issuer', () {
      final q = base().copyWith(issuer: 'DRA2110148A1', facilityId: 51);
      final d = q.invoicesExport().query;
      expect(d.kind, api.DetailKind.invoices);
      expect(d.start, DateTime(2026, 11));
      expect(d.end, DateTime(2026, 11, 30));
      expect(d.facilityId, 51);
      expect(d.filters, [
        (dimension: api.DimensionKey.issuer, value: 'DRA2110148A1'),
        (dimension: api.DimensionKey.documentStatus, value: 'stamped'),
        (dimension: api.DimensionKey.documentStatus, value: 'cancelled'),
      ]);
      // One request filter holding the two statuses (pending is refused by
      // the server, mbe-api#399).
      final f = d.toRequest().filters!.last;
      expect(f.values.toList(), ['stamped', 'cancelled']);
    });

    test('Compras: the purchase lines under the product and supplier '
        'choices', () {
      final d = base()
          .copyWith(productId: 7, supplierId: 86)
          .purchasesExport()
          .query;
      expect(d.kind, api.DetailKind.purchases);
      expect(d.filters, [
        (dimension: api.DimensionKey.product, value: '7'),
        (dimension: api.DimensionKey.supplier, value: '86'),
      ]);
    });

    test('an issuer does not narrow Compras', () {
      expect(
        base().copyWith(issuer: 'X').purchasesExport().query.filters,
        isEmpty,
      );
    });
  });

  group('purchasesExplore (FR-009)', () {
    test('by supplier: the supplier measures and dimension, as a table', () {
      final d = base().purchasesExplore(cost: true);
      expect(d.dimensions, [api.DimensionKey.supplier]);
      expect(d.measures, [
        api.MeasureKey.purchases,
        api.MeasureKey.purchaseOrders,
        api.MeasureKey.purchaseQuantity,
        api.MeasureKey.receivedQuantity,
        api.MeasureKey.averagePurchasePrice,
      ]);
      expect(d.view, ExploreView.table);
      expect(d.comparison, ExploreComparison.none);
      expect(d.top, isNull);
    });

    test('by month with a product: the price history', () {
      final d = base()
          .copyWith(groupBy: PurchasesGroupBy.month, productId: 7)
          .purchasesExplore(cost: true);
      expect(d.dimensions, [api.DimensionKey.date]);
      expect(d.grain, api.Grain.month);
      expect(d.measures, contains(api.MeasureKey.averagePurchasePrice));
      expect(d.measures, contains(api.MeasureKey.averageSalePrice));
      expect(d.measures, contains(api.MeasureKey.purchaseSaleSpreadPct));
      expect(
        d.period,
        CustomPeriod(DateTime(2026, 11), DateTime(2026, 11, 30)),
      );
      expect(d.filters, [
        const ExploreFilter(dimension: api.DimensionKey.product, value: '7'),
      ]);
    });

    test('by product it keeps the top 100, and the branch travels', () {
      final d = base()
          .copyWith(groupBy: PurchasesGroupBy.product, facilityId: 51)
          .purchasesExplore(cost: false);
      expect(d.top, kPurchasesProductTop);
      expect(d.facility, 51);
      expect(d.measures, isNot(contains(api.MeasureKey.purchaseSaleSpreadPct)));
    });
  });
}
