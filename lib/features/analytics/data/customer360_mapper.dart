import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/data/history_missing.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';

/// Pure mapper from `AnalyticsCustomerResponse` to [Customer360] (spec 088).
/// Figures stay decimal strings and nothing is derived (FR-019). A section
/// the server sent as null is null here; within a section, a key the server
/// left out is absent from the map, apart from one it sent as null. The
/// generated client decodes an absent section and a null one the same way,
/// so the two both read as "the user may not see it".
Customer360 mapCustomer360(api.AnalyticsCustomerResponse r) => Customer360(
  asOf: r.asOf,
  customerId: r.customer,
  customerName: r.customerName,
  start: r.start.toDateTime(),
  end: r.end.toDateTime(),
  sales: switch (r.sales) {
    final s? => Customer360Sales(
      values: s.totals.values.toMap(),
      change: s.totals.change?.toMap() ?? const {},
    ),
    null => null,
  },
  aging: switch (r.receivable) {
    final s? => _mapAging(s),
    null => null,
  },
  topProducts: switch (r.topProducts) {
    final s? => Customer360TopProducts(
      items: [for (final row in s.rows) _mapTopProduct(row)],
      others: s.others?.values['net_sales'],
      othersUnits: s.others?.values['units'],
    ),
    null => null,
  },
  lastPurchase: r.lastPurchase,
  ordersPerMonth: r.ordersPerMonth,
  daysBetweenOrders: r.daysBetweenOrders,
  creditLimit: r.creditLimit,
  creditUtilization: r.creditUtilization,
  owedCompany: r.owedCompany,
  missingMonthEnds: missingMonthEnds(r.warnings),
);

/// The ranges come in the server's order; they are placed in [AgingBucket]
/// order, and one the server did not send is not added.
Customer360Aging _mapAging(api.AnalyticsQueryResponse s) {
  final sent = <AgingBucket, api.AnalyticsRow>{};
  for (final row in s.rows) {
    final key = row.keys
        .where((k) => k.dimension == api.DimensionKey.agingBucket)
        .firstOrNull;
    final bucket = AgingBucket.fromWire(key?.value);
    if (bucket != null) sent[bucket] = row;
  }
  final ordered = [
    for (final b in AgingBucket.values)
      if (sent[b] case final row?) (b, row),
  ];
  return Customer360Aging(
    day: s.definition.end.toDateTime(),
    ranges: {for (final (b, row) in ordered) b: row.values['receivable']},
    shares: {
      for (final (b, row) in ordered)
        if (row.share.containsKey('receivable')) b: row.share['receivable'],
    },
    receivable: s.totals.values['receivable'],
    current: s.totals.values['receivable_current'],
    overdue: s.totals.values['receivable_overdue'],
  );
}

CustomerTopProduct _mapTopProduct(api.AnalyticsRow row) {
  final key = row.keys
      .where((k) => k.dimension == api.DimensionKey.product)
      .firstOrNull;
  return CustomerTopProduct(
    productId: int.tryParse(key?.value ?? ''),
    // The route names a product by its label only; there is no code field.
    code: null,
    name: key?.label ?? '',
    netSales: row.values['net_sales'],
    units: row.values['units'],
  );
}
