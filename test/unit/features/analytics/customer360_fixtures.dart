import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';

/// `GET /analytics/customers/{id}` bodies (spec 088). Sections are passed as
/// JSON maps; null leaves a section null, as the server does for a family the
/// user lacks.

Map<String, Object?> _row(
  Map<String, String?> values, {
  List<Map<String, Object?>> keys = const [],
  Map<String, String?> share = const {},
  Map<String, String?>? change,
}) => {
  'keys': keys,
  'values': values,
  'share': share,
  'change': ?change,
  'drill': <Object>[],
};

Map<String, Object?> _query(
  List<String> measures, {
  required Map<String, Object?> totals,
  List<Map<String, Object?>> rows = const [],
  Map<String, Object?>? others,
  String end = '2026-12-18',
}) => {
  'as_of': '2026-12-18T10:00:00Z',
  'definition': {'measures': measures, 'start': '2026-01-01', 'end': end},
  'rows': rows,
  'others': ?others,
  'totals': totals,
  'overlapping': false,
};

Map<String, Object?> customerSalesJson({
  bool withCollected = true,
  bool withMargin = true,
  bool withChange = true,
}) => _query(
  [
    'net_sales',
    'refunds',
    'collected',
    'gross_margin',
    'margin_pct',
    'cost_coverage',
  ],
  totals: _row({
    'net_sales': '125000.50',
    'refunds': '1200.00',
    if (withCollected) 'collected': '98000.00',
    if (withMargin) 'gross_margin': '31000.25',
    if (withMargin) 'margin_pct': '0.2480',
    if (withMargin) 'cost_coverage': '0.9000',
  }, change: withChange ? {'net_sales': '5000.00'} : null),
);

Map<String, Object?> _agingRow(String bucket, String amount, {String? share}) =>
    _row(
      {'receivable': amount},
      keys: [
        {'dimension': 'aging_bucket', 'value': bucket, 'label': bucket},
      ],
      share: {'receivable': ?share},
    );

/// Aging rows out of order with `61-90` missing, at [end] (the day the server
/// read the balance at, mbe-api#388).
Map<String, Object?> customerReceivableJson({
  bool unordered = true,
  String end = '2026-12-18',
}) {
  final rows = [
    _agingRow('1-30', '2000.00', share: '0.2000'),
    _agingRow('90+', '3000.00', share: '0.3000'),
    _agingRow('current', '4000.00', share: '0.4000'),
    _agingRow('31-60', '1000.00', share: '0.1000'),
  ];
  return _query(
    ['receivable', 'receivable_current', 'receivable_overdue'],
    rows: unordered ? rows : rows.reversed.toList(),
    end: end,
    totals: _row({
      'receivable': '10000.00',
      'receivable_current': '4000.00',
      'receivable_overdue': '6000.00',
    }),
  );
}

Map<String, Object?> customerTopProductsJson() => _query(
  ['net_sales'],
  rows: [
    _row(
      {'net_sales': '40000.00', 'units': '120.0000'},
      keys: [
        {'dimension': 'product', 'value': '77', 'label': 'Cemento gris 50 kg'},
      ],
    ),
    _row(
      {'net_sales': '15000.00', 'units': '300.0000'},
      keys: [
        {'dimension': 'product', 'value': '78', 'label': 'Varilla 3/8'},
      ],
    ),
  ],
  others: _row({'net_sales': '5000.00', 'units': '45.0000'}),
  totals: _row({'net_sales': '60000.00'}),
);

Map<String, Object?> customer360Json({
  Object? sales = _full,
  Object? receivable = _full,
  Object? topProducts = _full,
  String? lastPurchase = '2026-12-10T15:30:00Z',
  String? ordersPerMonth = '3.5000',
  String? daysBetweenOrders = '8.6900',
  String? owedCompany = '12500.00',
}) => {
  'as_of': '2026-12-18T10:00:00Z',
  'customer': 9,
  'customer_name': 'Ferretería El Clavo',
  'start': '2026-01-01',
  'end': '2026-12-18',
  'sales': identical(sales, _full) ? customerSalesJson() : sales,
  'receivable': identical(receivable, _full)
      ? customerReceivableJson()
      : receivable,
  'top_products': identical(topProducts, _full)
      ? customerTopProductsJson()
      : topProducts,
  'last_purchase': lastPurchase,
  'orders_per_month': ordersPerMonth,
  'days_between_orders': daysBetweenOrders,
  'credit_limit': '50000.00',
  'credit_utilization': '0.2000',
  'owed_company': owedCompany,
};

const _full = Object();

/// A domain value for tests that do not go through the wire.
Customer360 aCustomer360({
  Customer360Sales? sales = const Customer360Sales(
    values: {
      'net_sales': '125000.50',
      'refunds': '1200.00',
      'collected': '98000.00',
      'gross_margin': '31000.25',
      'margin_pct': '0.2480',
    },
    change: {'net_sales': '5000.00'},
  ),

  /// [anAging] unless given; null leaves the section out.
  Object? aging = _full,
  Customer360TopProducts? topProducts = const Customer360TopProducts(
    items: [
      CustomerTopProduct(
        productId: 77,
        code: null,
        name: 'Cemento gris 50 kg',
        netSales: '40000.00',
        units: '120.0000',
      ),
    ],
    others: '5000.00',
    othersUnits: '45.0000',
  ),
  DateTime? lastPurchase,
  String? daysBetweenOrders = '8.6900',
  String? owedCompany = '12500.00',
}) => Customer360(
  asOf: DateTime.utc(2026, 12, 18, 10),
  customerId: 9,
  customerName: 'Ferretería El Clavo',
  start: DateTime(2026, 1, 1),
  end: DateTime(2026, 12, 18),
  sales: sales,
  aging: identical(aging, _full) ? anAging() : aging as Customer360Aging?,
  topProducts: topProducts,
  lastPurchase: lastPurchase,
  ordersPerMonth: '3.5000',
  daysBetweenOrders: daysBetweenOrders,
  creditLimit: '50000.00',
  creditUtilization: '0.2000',
  owedCompany: owedCompany,
);

/// The receivable section at [day] (today in the fixtures by default).
Customer360Aging anAging({
  DateTime? day,
  Map<AgingBucket, String?> ranges = const {
    AgingBucket.current: '4000.00',
    AgingBucket.b1_30: '2000.00',
    AgingBucket.b31_60: '1000.00',
    AgingBucket.b90Plus: '3000.00',
  },
  Map<AgingBucket, String?> shares = const {},
  String? receivable = '10000.00',
  String? current = '4000.00',
  String? overdue = '6000.00',
}) => Customer360Aging(
  day: day ?? DateTime(2026, 12, 18),
  ranges: ranges,
  shares: shares,
  receivable: receivable,
  current: current,
  overdue: overdue,
);
