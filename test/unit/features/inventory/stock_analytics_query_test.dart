import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';

import 'stock_fixtures.dart';

void main() {
  final today = DateTime(2026, 12, 17);

  StockAnalyticsQuery parse(String query, {int? startingWarehouse}) =>
      StockAnalyticsQuery.fromQuery(
        ListQuery.fromUri(Uri.parse('/inventory/stock$query')),
        today,
        startingWarehouse: startingWarehouse,
      );

  group('URL', () {
    test('round trip, with defaults left out', () {
      final q = StockAnalyticsQuery(
        warehouseId: 7,
        asOf: DateTime(2026, 12, 1),
        productId: 18829,
        view: StockView.reorder,
        sort: StockSort.onHandDesc,
        pageIndex: 2,
      );
      final uri = q.toQuery().toUri('/inventory/stock');
      expect(uri.queryParameters, {
        'almacen': '7',
        'al': '2026-12-01',
        'producto': '18829',
        'vista': 'reabastecer',
        'sort': '-amount',
        'page': '3',
      });
      expect(StockAnalyticsQuery.fromQuery(ListQuery.fromUri(uri), today), q);
      expect(
        const StockAnalyticsQuery(warehouseId: 7).toQuery().toUri('/x').query,
        'almacen=7',
      );
      expect(const StockAnalyticsQuery().toQuery().toUri('/x').query, '');
    });

    test('every view round trips through its URL key', () {
      for (final view in StockView.values) {
        final q = StockAnalyticsQuery(view: view);
        expect(StockAnalyticsQuery.fromQuery(q.toQuery(), today).view, view);
      }
      expect(StockView.all.url, isNull);
    });

    test('almacen=todos is all warehouses, even with a starting one', () {
      final q = parse('?almacen=todos', startingWarehouse: 7);
      expect(q.allWarehouses, isTrue);
      expect(q.warehouseId, isNull);
      expect(q.toQuery().facet('almacen'), 'todos');
    });

    test('reads 071\'s warehouse key', () {
      expect(parse('?warehouse=4').warehouseId, 4);
      expect(parse('?almacen=5&warehouse=4').warehouseId, 5);
    });

    test('no warehouse in the URL starts on the starting one', () {
      expect(parse('', startingWarehouse: 7).warehouseId, 7);
      expect(parse('', startingWarehouse: 7).allWarehouses, isFalse);
      expect(parse('').warehouseId, isNull);
    });

    test('unreadable values fall back to the defaults', () {
      final q = parse('?almacen=x&al=2026-02-31&producto=y&vista=z&sort=q');
      expect(q.warehouseId, isNull);
      expect(q.asOf, isNull);
      expect(q.productId, isNull);
      expect(q.view, StockView.all);
      expect(q.sort, StockSort.codeAsc);
    });

    test('a future day is clamped to today, and today is null', () {
      expect(parse('?al=2027-01-01').asOf, isNull);
      expect(parse('?al=2026-12-17').asOf, isNull);
      expect(parse('?al=2026-12-16').asOf, DateTime(2026, 12, 16));
    });

    test('a day before the history is kept', () {
      final q = parse('?al=2025-01-01');
      expect(q.asOf, DateTime(2025, 1, 1));
      expect(q.isBeforeHistory, isTrue);
      expect(parse('?al=2025-02-07').isBeforeHistory, isFalse);
      expect(const StockAnalyticsQuery().isBeforeHistory, isFalse);
    });
  });

  group('changes', () {
    const base = StockAnalyticsQuery(
      warehouseId: 7,
      productId: 5,
      pageIndex: 4,
    );

    test('anything else resets the page', () {
      expect(base.withWarehouse(8).pageIndex, 0);
      expect(base.withAllWarehouses().pageIndex, 0);
      expect(base.withAsOf(DateTime(2026, 12, 1)).pageIndex, 0);
      expect(base.withProduct(6).pageIndex, 0);
      expect(base.withView(StockView.dead).pageIndex, 0);
      expect(base.withSort(StockSort.codeDesc).pageIndex, 0);
    });

    test('the product survives a change of warehouse', () {
      expect(base.withWarehouse(8).productId, 5);
      expect(base.withAllWarehouses().productId, 5);
    });

    test('choosing a warehouse leaves all warehouses, and back', () {
      final all = base.withAllWarehouses();
      expect(all.allWarehouses, isTrue);
      expect(all.warehouseId, isNull);
      final one = all.withWarehouse(9);
      expect(one.allWarehouses, isFalse);
      expect(one.warehouseId, 9);
    });
  });

  group('toDetailRequest', () {
    Map<api.DimensionKey, List<String>> filters(api.AnalyticsDetailRequest r) =>
        {for (final f in r.filters!) f.dimension: f.values.toList()};

    test('is kind stock at today for the warehouse, first page', () {
      final r = const StockAnalyticsQuery(
        warehouseId: 7,
      ).toDetailRequest(today);
      expect(r.kind, api.DetailKind.stock);
      expect(r.start, api.Date(2026, 12, 17));
      expect(r.end, api.Date(2026, 12, 17));
      expect(r.flag, isNull);
      expect(r.sort, 'document');
      expect(r.skip, 0);
      expect(r.limit, 50);
      expect(filters(r), {
        api.DimensionKey.warehouse: ['7'],
      });
    });

    test('carries the day, product, flag, sort and skip', () {
      final r = StockAnalyticsQuery(
        warehouseId: 7,
        asOf: DateTime(2026, 12, 1),
        productId: 18829,
        view: StockView.stockOut,
        sort: StockSort.lastMovementDesc,
        pageIndex: 3,
      ).toDetailRequest(today);
      expect(r.start, api.Date(2026, 12, 1));
      expect(r.end, api.Date(2026, 12, 1));
      expect(r.flag, api.DetailFlag.stockOut);
      expect(r.sort, '-date');
      expect(r.skip, 150);
      expect(filters(r), {
        api.DimensionKey.warehouse: ['7'],
        api.DimensionKey.product: ['18829'],
      });
    });

    test('all warehouses leaves the warehouse filter out', () {
      final r = const StockAnalyticsQuery(
        allWarehouses: true,
      ).toDetailRequest(today);
      expect(r.filters, isEmpty);
    });

    test('each view maps to its server flag', () {
      expect(
        {for (final v in StockView.values) v: v.flag},
        {
          StockView.all: null,
          StockView.reorder: api.DetailFlag.belowReorder,
          StockView.stockOut: api.DetailFlag.stockOut,
          StockView.dead: api.DetailFlag.dead,
          StockView.slow: api.DetailFlag.slow,
          StockView.uncosted: api.DetailFlag.uncosted,
        },
      );
    });
  });

  group('countRequest', () {
    test('is the same request with the view\'s flag and one row', () {
      final q = StockAnalyticsQuery(
        warehouseId: 7,
        asOf: DateTime(2026, 12, 1),
        productId: 5,
        view: StockView.all,
        pageIndex: 3,
      );
      final r = q.countRequest(StockView.dead, today);
      expect(r.flag, api.DetailFlag.dead);
      expect(r.limit, 1);
      expect(r.skip, 0);
      expect(r.start, api.Date(2026, 12, 1));
      expect(r.filters, hasLength(2));
      expect(q.countRequest(StockView.all, today).flag, isNull);
    });
  });

  group('kpiRequests', () {
    test('with no warehouse chosen: one request, five measures', () {
      final rs = const StockAnalyticsQuery(
        allWarehouses: true,
      ).kpiRequests(today);
      expect(rs, hasLength(1));
      expect(rs.single.measures.toList(), [
        api.MeasureKey.stockValue,
        api.MeasureKey.stockCostCoverage,
        api.MeasureKey.onHand,
        api.MeasureKey.suggestedQuantity,
        api.MeasureKey.turnover,
      ]);
      expect(rs.single.filters, isEmpty);
      expect(rs.single.facility, isNull);
    });

    test('over the 365 days ending on the day', () {
      final r = StockAnalyticsQuery(
        asOf: DateTime(2026, 12, 1),
      ).kpiRequests(today).single;
      expect(r.end, api.Date(2026, 12, 1));
      expect(r.start, api.Date(2025, 12, 1));
    });

    test('with a warehouse: stock by warehouse, turnover by branch', () {
      final rs = const StockAnalyticsQuery(
        warehouseId: 7,
      ).kpiRequests(today, facilityId: 8);
      expect(rs, hasLength(2));
      expect(rs[0].measures.toList(), [
        api.MeasureKey.stockValue,
        api.MeasureKey.stockCostCoverage,
        api.MeasureKey.onHand,
        api.MeasureKey.suggestedQuantity,
      ]);
      expect(rs[0].filters!.single.dimension, api.DimensionKey.warehouse);
      expect(rs[0].filters!.single.values.toList(), ['7']);
      expect(rs[0].facility, isNull);
      expect(rs[1].measures.toList(), [api.MeasureKey.turnover]);
      expect(rs[1].facility, 8);
      expect(rs[1].filters, isEmpty);
    });

    test('a warehouse whose branch is unknown asks no turnover', () {
      final rs = const StockAnalyticsQuery(warehouseId: 7).kpiRequests(today);
      expect(rs, hasLength(1));
      expect(rs.single.measures, isNot(contains(api.MeasureKey.turnover)));
    });

    test('the view, the product and the page do not change them', () {
      const a = StockAnalyticsQuery(warehouseId: 7);
      const b = StockAnalyticsQuery(
        warehouseId: 7,
        productId: 5,
        view: StockView.slow,
        pageIndex: 2,
      );
      expect(
        b.kpiRequests(today, facilityId: 8),
        a.kpiRequests(today, facilityId: 8),
      );
    });
  });

  group('StockRowLabels', () {
    StockRowLabels of(StockPair p, [StockView v = StockView.all]) =>
        StockRowLabels.of(p, v);

    test('a plain row has none', () {
      expect(of(aStockPair()), StockRowLabels.none);
    });

    test('Agotado: it sells and nothing is available', () {
      expect(of(aStockPair(available: '0.0000')).stockOut, isTrue);
      expect(of(aStockPair(available: '-2.0000')).stockOut, isTrue);
      expect(of(aStockPair(available: '1.0000')).stockOut, isFalse);
      expect(
        of(aStockPair(available: '0.0000', velocity: '0.0000')).stockOut,
        isFalse,
      );
    });

    test('a past day has no available, so no Agotado label', () {
      expect(of(aStockPair(available: null)).stockOut, isFalse);
    });

    test('below reorder: a suggested quantity above zero', () {
      expect(of(aStockPair(suggested: '12.0000')).belowReorder, isTrue);
      expect(of(aStockPair(suggested: '0.0000')).belowReorder, isFalse);
      expect(of(aStockPair(suggested: null)).belowReorder, isFalse);
    });

    test('slow: cover above 180 days, and it sells', () {
      expect(of(aStockPair(cover: '181.0000')).slow, isTrue);
      expect(of(aStockPair(cover: '180.0000')).slow, isFalse);
      expect(of(aStockPair(cover: null)).slow, isFalse);
      expect(of(aStockPair(cover: '365', velocity: '0')).slow, isFalse);
    });

    test('the chosen view wins over the figures', () {
      final p = aStockPair(available: '-1', suggested: '3', cover: '400');
      expect(
        of(p, StockView.reorder),
        const StockRowLabels(belowReorder: true),
      );
      expect(of(p, StockView.stockOut), const StockRowLabels(stockOut: true));
      expect(of(p, StockView.slow), const StockRowLabels(slow: true));
      expect(of(p, StockView.dead), StockRowLabels.none);
      expect(of(p, StockView.uncosted), StockRowLabels.none);
      // A plain row still carries the chip's label.
      expect(
        of(aStockPair(), StockView.stockOut),
        const StockRowLabels(stockOut: true),
      );
    });
  });

  test('kStockHistoryStart is the server\'s first day', () {
    expect(kStockHistoryStart, DateTime(2025, 2, 7));
  });
}
