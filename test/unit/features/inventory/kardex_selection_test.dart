import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';

void main() {
  final today = DateTime(2026, 11, 17);

  KardexSelection range(DateTime from, DateTime to) =>
      KardexSelection(productId: 1, warehouseId: 2, from: from, to: to);

  KardexSelection ofDays(int days) {
    final from = DateTime(2025, 3, 1);
    return range(from, DateTime(2025, 3, 1 + days - 1));
  }

  group('default range', () {
    test('is today - 29 days through today, 30 days inclusive', () {
      final s = KardexSelection.initial(today: today);
      expect(s.from, DateTime(2026, 10, 19));
      expect(s.to, today);
      expect(s.to.difference(s.from).inDays + 1, 30);
      expect(s.productId, isNull);
      expect(s.warehouseId, isNull);
    });

    test('drops the time of day of today', () {
      final s = KardexSelection.initial(today: DateTime(2026, 11, 17, 15, 30));
      expect(s.to, DateTime(2026, 11, 17));
    });
  });

  group('state', () {
    test('missing product is incomplete', () {
      final s = KardexSelection.initial(
        today: today,
      ).copyWith(warehouseId: () => 2);
      expect(s.state, KardexSelectionState.incomplete);
    });

    test('missing warehouse is incomplete', () {
      final s = KardexSelection.initial(
        today: today,
      ).copyWith(productId: () => 1);
      expect(s.state, KardexSelectionState.incomplete);
    });

    test('to before from is reversed', () {
      final s = range(DateTime(2026, 11, 17), DateTime(2026, 11, 16));
      expect(s.state, KardexSelectionState.reversed);
    });

    test('one day range is ready', () {
      final d = DateTime(2026, 11, 17);
      expect(range(d, d).state, KardexSelectionState.ready);
    });

    test('365 days is ready', () {
      expect(ofDays(365).state, KardexSelectionState.ready);
    });

    test('has no length cap: ten years is ready', () {
      expect(ofDays(3650).state, KardexSelectionState.ready);
    });

    test('from before the stock history is beforeHistory', () {
      final s = range(
        kStockHistoryStart.subtract(const Duration(days: 1)),
        today,
      );
      expect(s.state, KardexSelectionState.beforeHistory);
    });

    test('from on the first history day is ready', () {
      expect(
        range(kStockHistoryStart, today).state,
        KardexSelectionState.ready,
      );
    });

    test('default range with both ids is ready', () {
      final s = KardexSelection.initial(
        today: today,
      ).copyWith(productId: () => 1, warehouseId: () => 2);
      expect(s.state, KardexSelectionState.ready);
    });

    test('incomplete wins over reversed and beforeHistory', () {
      final s = KardexSelection(
        from: DateTime(2026, 11, 17),
        to: DateTime(2026, 11, 1),
      );
      expect(s.state, KardexSelectionState.incomplete);
      final long = KardexSelection(
        warehouseId: 2,
        from: DateTime(2020, 1, 1),
        to: DateTime(2026, 1, 1),
      );
      expect(long.state, KardexSelectionState.incomplete);
    });

    test('reversed wins over beforeHistory', () {
      final s = range(DateTime(2026, 11, 17), DateTime(2020, 1, 1));
      expect(s.state, KardexSelectionState.reversed);
    });
  });

  group('URL', () {
    test('round trip', () {
      final s = range(DateTime(2026, 1, 5), DateTime(2026, 2, 9));
      final uri = s.toUri('/inventory/kardex');
      expect(uri.path, '/inventory/kardex');
      expect(uri.queryParameters, {
        'product': '1',
        'warehouse': '2',
        'from': '2026-01-05',
        'to': '2026-02-09',
      });
      expect(KardexSelection.fromUri(uri, today: today), s);
    });

    test('the page is 1-based in the URL and left out on the first', () {
      final s = range(DateTime(2026, 1, 5), DateTime(2026, 2, 9));
      expect(s.toUri('/k').queryParameters.containsKey('page'), isFalse);
      final third = s.copyWith(pageIndex: 2);
      expect(third.toUri('/k').queryParameters['page'], '3');
      expect(KardexSelection.fromUri(third.toUri('/k'), today: today), third);
    });

    test('a bad page falls back to the first', () {
      for (final page in ['0', '-2', 'x', '']) {
        final s = KardexSelection.fromUri(
          Uri.parse('/k?product=1&warehouse=2&page=$page'),
          today: today,
        );
        expect(s.pageIndex, 0, reason: page);
      }
    });

    test('toUri omits missing ids', () {
      final uri = KardexSelection.initial(
        today: today,
      ).toUri('/inventory/kardex');
      expect(uri.queryParameters.containsKey('product'), isFalse);
      expect(uri.queryParameters.containsKey('warehouse'), isFalse);
    });

    test('empty query falls back to defaults', () {
      final s = KardexSelection.fromUri(
        Uri.parse('/inventory/kardex'),
        today: today,
      );
      expect(s, KardexSelection.initial(today: today));
    });

    test('garbage dates fall back to defaults without throwing', () {
      final s = KardexSelection.fromUri(
        Uri.parse('/inventory/kardex?from=abc&to=2026-13-45&product=1'),
        today: today,
      );
      final d = KardexSelection.initial(today: today);
      expect(s.from, d.from);
      expect(s.to, d.to);
      expect(s.productId, 1);
    });

    test('non-numeric product is treated as missing', () {
      final s = KardexSelection.fromUri(
        Uri.parse('/inventory/kardex?product=abc&warehouse=2'),
        today: today,
      );
      expect(s.productId, isNull);
      expect(s.warehouseId, 2);
      expect(s.state, KardexSelectionState.incomplete);
    });

    test('empty ids are treated as missing', () {
      final s = KardexSelection.fromUri(
        Uri.parse('/inventory/kardex?product=&warehouse='),
        today: today,
      );
      expect(s.productId, isNull);
      expect(s.warehouseId, isNull);
    });
  });

  group('requests', () {
    final s = range(DateTime(2026, 1, 5), DateTime(2026, 2, 9));

    test('the kardex request carries the range and skips by page', () {
      final r = s.copyWith(pageIndex: 2).toKardexRequest();
      expect(r.product, 1);
      expect(r.warehouse, 2);
      expect(r.start, api.Date(2026, 1, 5));
      expect(r.end, api.Date(2026, 2, 9));
      expect(r.skip, 100);
      expect(r.limit, 50);
    });

    test('the movements request is one row over the same product, '
        'warehouse and range', () {
      final r = s.copyWith(pageIndex: 2).toMovementsRequest();
      expect(r.kind, api.DetailKind.movements);
      expect(r.start, api.Date(2026, 1, 5));
      expect(r.end, api.Date(2026, 2, 9));
      expect(r.skip, 0);
      expect(r.limit, 1);
      expect(
        {for (final f in r.filters!) f.dimension: f.values.toList()},
        {
          api.DimensionKey.product: ['1'],
          api.DimensionKey.warehouse: ['2'],
        },
      );
    });
  });

  group('equality', () {
    test('equal values are equal with the same hashCode', () {
      final a = range(DateTime(2026, 1, 1), DateTime(2026, 1, 2));
      final b = range(DateTime(2026, 1, 1), DateTime(2026, 1, 2));
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.copyWith(productId: () => 3), isNot(a));
      expect(a.copyWith(pageIndex: 1), isNot(a));
    });
  });
}
