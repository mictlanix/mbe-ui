import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';

/// Pure mappers from the analytics responses to Existencias's types.
/// Decimals stay strings; a cost key the server did not send stays absent
/// (`costVisible` false), apart from one it sent as null (an uncosted
/// product).

StockPage mapStockPage(
  api.AnalyticsDetailResponse r, {
  required int pageIndex,
}) => StockPage(
  asOf: r.asOf,
  items: [for (final item in r.items) mapStockPair(item)],
  total: r.total,
  pageIndex: pageIndex,
  sums: {for (final e in r.sums.entries) e.key: ?e.value},
);

StockPair mapStockPair(api.AnalyticsDetailItem item) {
  final figures = item.figures?.values;
  String? figure(String key) => figures?[key];
  final costVisible = figures?.containsKey('value') ?? false;
  return StockPair(
    // A stock item always names its product and warehouse.
    productId: item.product ?? 0,
    productCode: item.productCode ?? '',
    productName: item.productName ?? '',
    warehouseId: item.warehouse ?? 0,
    facilityId: item.facility,
    onHand: figure('on_hand') ?? item.quantity,
    reserved: figure('reserved'),
    available: figure('available'),
    inTransit: figure('in_transit'),
    velocity: figure('velocity'),
    cover: figure('cover'),
    reorderPoint: figure('reorder_point'),
    suggested: figure('suggested'),
    lastMovement: switch (figure('last_movement')) {
      final s? => DateTime.tryParse(s),
      null => null,
    },
    costVisible: costVisible,
    value: costVisible ? figure('value') : null,
    unitCost: costVisible ? item.cost : null,
    flags: {...?item.figures?.flags},
  );
}

/// The KPIs from one or two query responses: each figure is read from
/// whichever response asked for it, in its totals row.
StockKpis mapStockKpis(Iterable<api.AnalyticsQueryResponse> responses) {
  String? total(String key) {
    for (final r in responses) {
      final values = r.totals.values;
      if (values.containsKey(key)) return values[key];
    }
    return null;
  }

  return StockKpis(
    stockValue: total('stock_value'),
    costCoverage: total('stock_cost_coverage'),
    onHand: total('on_hand'),
    suggestedQuantity: total('suggested_quantity'),
    turnover: total('turnover'),
  );
}
