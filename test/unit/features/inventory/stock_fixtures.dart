import 'package:decimal/decimal.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/inventory/domain/entities/stock.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';

/// A stock row for tests; override what the case is about.
StockRow aStockRow({
  int productId = 7,
  String productCode = 'A-100',
  String productName = 'Tornillo 1/4 caja',
  int warehouseId = 3,
  String onHand = '10',
  String reserved = '2',
  String available = '8',
  String incoming = '0',
}) => StockRow(
  productId: productId,
  productCode: productCode,
  productName: productName,
  warehouseId: warehouseId,
  onHand: Decimal.parse(onHand),
  reserved: Decimal.parse(reserved),
  available: Decimal.parse(available),
  incoming: Decimal.parse(incoming),
);

/// An in-transit holding for tests.
InTransitStock anInTransitStock({
  int facilityId = 2,
  int warehouseId = 9,
  String onHand = '4',
}) => InTransitStock(
  facilityId: facilityId,
  warehouseId: warehouseId,
  onHand: Decimal.parse(onHand),
);

/// A product's stock for tests: one warehouse and nothing in transit unless
/// overridden.
ProductStock aProductStock({
  int productId = 7,
  List<StockRow>? warehouses,
  List<InTransitStock> inTransit = const [],
}) => ProductStock(
  productId: productId,
  warehouses: warehouses ?? [aStockRow(productId: productId)],
  inTransit: inTransit,
);

/// One analytics stock item, as the server sends it for `kind: stock`.
/// [withCost] sends `value` (null when [value] is null) and `cost`; without
/// it neither key exists, as for a user with no cost privilege. A null
/// [available] and [reserved] are a past day.
Map<String, Object?> stockItemJson({
  int product = 7,
  String code = 'A-100',
  String name = 'Tornillo 1/4 caja',
  int warehouse = 3,
  String onHand = '10.0000',
  String? reserved = '2.0000',
  String? available = '8.0000',
  String inTransit = '0.0000',
  String velocity = '1.5000',
  String? cover = '6.0000',
  String reorderPoint = '5.0000',
  String suggested = '0.0000',
  String? lastMovement = '2026-12-10T09:30:00',
  bool withCost = true,
  String? value = '92.00',
  String? cost = '9.20',
  List<String> flags = const [],
}) => {
  'kind': 'stock',
  'id': product * 1000 + warehouse,
  'product': product,
  'product_code': code,
  'product_name': name,
  'warehouse': warehouse,
  'facility': 2,
  'quantity': onHand,
  if (withCost) 'cost': cost,
  'figures': {
    'values': {
      'on_hand': onHand,
      'reserved': reserved,
      'available': available,
      'in_transit': inTransit,
      'velocity': velocity,
      'cover': cover,
      'reorder_point': reorderPoint,
      'suggested': suggested,
      'last_movement': lastMovement,
      if (withCost) 'value': value,
    },
    'flags': flags,
  },
};

/// A stock page, as the server sends it. The default holds a costed item, an
/// uncosted one, and one per flag, with its figures: stock-out, below
/// reorder and slow.
Map<String, Object?> stockDetailJson({
  List<Map<String, Object?>>? items,
  int total = 6963,
  bool withCost = true,
}) => {
  'as_of': '2026-12-17T10:00:00Z',
  'items':
      items ??
      [
        stockItemJson(withCost: withCost),
        stockItemJson(
          product: 8,
          code: 'B-200',
          withCost: withCost,
          value: null,
          cost: null,
        ),
        stockItemJson(
          product: 9,
          code: 'C-300',
          onHand: '0.0000',
          available: '-1.0000',
          withCost: withCost,
          flags: const ['stock_out'],
        ),
        stockItemJson(
          product: 10,
          code: 'D-400',
          suggested: '12.0000',
          withCost: withCost,
          flags: const ['below_reorder'],
        ),
        stockItemJson(
          product: 11,
          code: 'E-500',
          cover: '365.0000',
          velocity: '0.0274',
          withCost: withCost,
          flags: const ['slow'],
        ),
        stockItemJson(
          product: 12,
          code: 'F-600',
          reserved: null,
          available: null,
          lastMovement: null,
          withCost: withCost,
        ),
      ],
  'total': total,
  'sums': {
    'quantity': '159110.4251',
    'suggested': '1044.1604',
    if (withCost) 'value': '6159998.60',
  },
};

/// A `POST /analytics/query` answer holding just [totals].
Map<String, Object?> stockKpiResponseJson(Map<String, String?> totals) => {
  'as_of': '2026-12-17T10:00:00Z',
  'definition': {
    'measures': totals.keys.toList(),
    'start': '2025-12-17',
    'end': '2026-12-17',
  },
  'rows': <Object>[],
  'totals': {
    'keys': <Object>[],
    'values': totals,
    'share': <String, String?>{},
    'drill': <Object>[],
  },
  'overlapping': false,
};

/// A domain pair for tests that don't go through the wire.
StockPair aStockPair({
  int productId = 7,
  String productCode = 'A-100',
  String productName = 'Tornillo 1/4 caja',
  int warehouseId = 3,
  String? onHand = '10.0000',
  String? reserved = '2.0000',
  String? available = '8.0000',
  String? inTransit = '0.0000',
  String? velocity = '1.5000',
  String? cover = '6.0000',
  String? reorderPoint = '5.0000',
  String? suggested = '0.0000',
  DateTime? lastMovement,
  bool costVisible = true,
  String? value = '92.00',
  String? unitCost = '9.20',
  Set<api.DetailFlag> flags = const {},
}) => StockPair(
  productId: productId,
  productCode: productCode,
  productName: productName,
  warehouseId: warehouseId,
  facilityId: 2,
  onHand: onHand,
  reserved: reserved,
  available: available,
  inTransit: inTransit,
  velocity: velocity,
  cover: cover,
  reorderPoint: reorderPoint,
  suggested: suggested,
  lastMovement: lastMovement ?? DateTime(2026, 12, 10, 9, 30),
  costVisible: costVisible,
  value: value,
  unitCost: unitCost,
  flags: flags,
);

/// A domain page for tests that don't go through the wire.
StockPage aStockAnalyticsPage({
  List<StockPair>? items,
  int? total,
  int pageIndex = 0,
  Map<String, String>? sums,
}) {
  final rows = items ?? [aStockPair()];
  return StockPage(
    asOf: DateTime(2026, 12, 17, 10),
    items: rows,
    total: total ?? rows.length,
    pageIndex: pageIndex,
    sums:
        sums ??
        const {'quantity': '10.0000', 'suggested': '0.0000', 'value': '92.00'},
  );
}
