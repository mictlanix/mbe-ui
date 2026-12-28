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
        search: 'tornillo',
        pageIndex: 2,
      );
      final uri = q.toQuery().toUri('/inventory/stock');
      expect(uri.queryParameters, {
        'search': 'tornillo',
        'warehouse': '7',
        'as-of': '2026-12-01',
        'product': '18829',
        'show': 'reorder',
        'sort': '-amount',
        'page': '3',
      });
      expect(StockAnalyticsQuery.fromQuery(ListQuery.fromUri(uri), today), q);
      expect(
        const StockAnalyticsQuery(warehouseId: 7).toQuery().toUri('/x').query,
        'warehouse=7',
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

    test('warehouse=all is all warehouses, even with a starting one', () {
      final q = parse('?warehouse=all', startingWarehouse: 7);
      expect(q.allWarehouses, isTrue);
      expect(q.warehouseId, isNull);
      expect(q.toQuery().facet('warehouse'), 'all');
    });

    test('a warehouse in the address wins over the starting one', () {
      expect(parse('?warehouse=4', startingWarehouse: 7).warehouseId, 4);
    });

    test('no warehouse in the URL starts on the starting one', () {
      expect(parse('', startingWarehouse: 7).warehouseId, 7);
      expect(parse('', startingWarehouse: 7).allWarehouses, isFalse);
      expect(parse('').warehouseId, isNull);
    });

    test('unreadable values fall back to the defaults', () {
      final q = parse('?warehouse=x&as-of=2026-02-31&product=y&show=z&sort=q');
      expect(q.warehouseId, isNull);
      expect(q.asOf, isNull);
      expect(q.productId, isNull);
      expect(q.view, StockView.all);
      expect(q.sort, StockSort.codeAsc);
    });

    test('a future day is clamped to today, and today is null', () {
      expect(parse('?as-of=2027-01-01').asOf, isNull);
      expect(parse('?as-of=2026-12-17').asOf, isNull);
      expect(parse('?as-of=2026-12-16').asOf, DateTime(2026, 12, 16));
    });

    test('a day before the history is kept', () {
      final q = parse('?as-of=2025-01-01');
      expect(q.asOf, DateTime(2025, 1, 1));
      expect(q.isBeforeHistory, isTrue);
      expect(parse('?as-of=2025-02-07').isBeforeHistory, isFalse);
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
      expect(base.withSearch('x').pageIndex, 0);
    });

    test('the search is trimmed, and blank is no search', () {
      expect(base.withSearch('  tornillo ').search, 'tornillo');
      expect(base.withSearch('   ').search, '');
      expect(base.withSearch('x').productId, 5);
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
      expect(r.search, isNull);
    });

    test('carries the search (mbe-api#387)', () {
      const q = StockAnalyticsQuery(warehouseId: 7, search: 'cemento');
      expect(q.toDetailRequest(today).search, 'cemento');
      expect(q.countRequest(StockView.dead, today).search, 'cemento');
    });

    test('the new sorts send the server\'s keys; only value needs cost', () {
      expect({for (final s in StockSort.values) s: s.wire}.values.skip(6), [
        '-value',
        'value',
        'cover',
        '-cover',
        '-suggested',
        'suggested',
        'name',
        '-name',
      ]);
      expect(StockSort.values.where((s) => s.needsCost), [
        StockSort.valueDesc,
        StockSort.valueAsc,
      ]);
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
    const balances = [
      api.MeasureKey.stockValue,
      api.MeasureKey.stockCostCoverage,
      api.MeasureKey.onHand,
      api.MeasureKey.suggestedQuantity,
    ];

    test('the balances over the day, turnover over the 365 days ending on '
        'it', () {
      final rs = StockAnalyticsQuery(
        allWarehouses: true,
        asOf: DateTime(2026, 12, 1),
      ).kpiRequests(today);
      expect(rs, hasLength(2));
      expect(rs.first.measures.toList(), balances);
      expect(rs.first.start, api.Date(2026, 12, 1));
      expect(rs.first.end, api.Date(2026, 12, 1));
      expect(rs.last.measures.toList(), [api.MeasureKey.turnover]);
      expect(rs.last.start, api.Date(2025, 12, 1));
      expect(rs.last.end, api.Date(2026, 12, 1));
      for (final r in rs) {
        expect(r.filters, isEmpty);
        expect(r.facility, isNull);
      }
    });

    test('no turnover before its year is in the history, whose first day the '
        'server needs too (#580)', () {
      final first = StockAnalyticsQuery(asOf: DateTime(2026, 2, 8));
      expect(first.coversTurnoverYear(today), isTrue);
      expect(first.kpiRequests(today), hasLength(2));

      final before = StockAnalyticsQuery(asOf: DateTime(2026, 2, 7));
      expect(before.coversTurnoverYear(today), isFalse);
      expect(before.kpiRequests(today).single.measures.toList(), balances);
    });

    test('the warehouse and the product filter both requests (#582)', () {
      final rs = const StockAnalyticsQuery(
        warehouseId: 7,
        productId: 5,
      ).kpiRequests(today);
      for (final r in rs) {
        expect(
          [for (final f in r.filters!) (f.dimension, f.values.toList().single)],
          [(api.DimensionKey.warehouse, '7'), (api.DimensionKey.product, '5')],
        );
      }
    });

    test('the view, the sort and the page do not change them', () {
      const a = StockAnalyticsQuery(warehouseId: 7);
      const b = StockAnalyticsQuery(
        warehouseId: 7,
        view: StockView.slow,
        sort: StockSort.onHandDesc,
        pageIndex: 2,
      );
      expect(b.kpiRequests(today), a.kpiRequests(today));
    });
  });

  group('StockRowLabels', () {
    StockRowLabels of(StockPair p, [StockView v = StockView.all]) =>
        StockRowLabels.of(p, v);

    test('a plain row has none', () {
      expect(of(aStockPair()), StockRowLabels.none);
    });

    test('Todo: the labels are the server\'s flags, not the figures', () {
      // Figures that once meant every label, and no flags: no label.
      expect(
        of(aStockPair(available: '-1', suggested: '3', cover: '400')),
        StockRowLabels.none,
      );
      expect(
        of(aStockPair(flags: {api.DetailFlag.stockOut})),
        const StockRowLabels(stockOut: true),
      );
      expect(
        of(
          aStockPair(flags: {api.DetailFlag.belowReorder, api.DetailFlag.slow}),
        ),
        const StockRowLabels(belowReorder: true, slow: true),
      );
      // Flags without a label (dead, uncosted) add none.
      expect(
        of(aStockPair(flags: {api.DetailFlag.dead, api.DetailFlag.uncosted})),
        StockRowLabels.none,
      );
    });

    test('the chosen view wins over the flags, except that Por reabastecer '
        'still says a row ran out (#588)', () {
      final p = aStockPair(
        flags: {
          api.DetailFlag.stockOut,
          api.DetailFlag.belowReorder,
          api.DetailFlag.slow,
        },
      );
      expect(
        of(p, StockView.reorder),
        const StockRowLabels(stockOut: true, belowReorder: true),
      );
      expect(
        of(aStockPair(), StockView.reorder),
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
