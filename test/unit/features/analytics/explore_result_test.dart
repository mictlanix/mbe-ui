import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/explore_result.dart';

void main() {
  ExploreResult result(Map<String, String?> totals) => ExploreResult(
    asOf: DateTime(2026, 12, 17),
    totals: ExploreRow(values: totals),
  );

  test('coverage is the totals cost_coverage, absent when not received', () {
    expect(result({'cost_coverage': '0.8200'}).coverage, '0.8200');
    expect(result({'net_sales': '10.00'}).coverage, isNull);
  });

  test('a present null stays null and rows compare by value', () {
    final a = ExploreRow(
      keys: const [
        RowKey(dimension: api.DimensionKey.product, value: null, label: 'x'),
      ],
      values: const {'cost': null},
    );
    final b = ExploreRow(
      keys: const [
        RowKey(dimension: api.DimensionKey.product, value: null, label: 'x'),
      ],
      values: const {'cost': null},
    );
    expect(a, b);
    expect(a.values.containsKey('cost'), isTrue);
    expect(a.comparison, isNull);
  });
}
