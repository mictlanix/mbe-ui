import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';

/// November 2026 on the test API, as spec 091 research R1 recorded it.

Map<String, Object?> _definition({
  required List<String> measures,
  List<String> dimensions = const [],
  int? facility,
}) => {
  'measures': measures,
  'dimensions': dimensions,
  'start': '2026-11-01',
  'end': '2026-11-30',
  'facility': ?facility,
};

Map<String, Object?> _response({
  required Map<String, Object?> definition,
  List<Map<String, Object?>> rows = const [],
  required Map<String, String?> totals,
  Map<String, Object?>? others,
}) => {
  'as_of': '2026-12-19T10:00:00Z',
  'definition': definition,
  'rows': rows,
  'others': others,
  'totals': {
    'keys': <Object>[],
    'values': totals,
    'share': <String, String?>{},
    'drill': <Object>[],
  },
  'overlapping': false,
};

Map<String, Object?> _key(String dimension, String? value, String label) => {
  'dimension': dimension,
  'value': value,
  'label': label,
};

/// The KPI row query's answer.
Map<String, Object?> invoicingResponseJson({
  bool issuer = false,
  int? facility,
}) => _response(
  definition: _definition(
    measures: [
      'invoiced',
      'invoices',
      'output_vat',
      if (!issuer) ...['uninvoiced_sales', 'invoice_coverage', 'invoicing_lag'],
    ],
    facility: facility,
  ),
  totals: {
    'invoiced': '469.03',
    'invoices': '17',
    'output_vat': '74.97',
    if (!issuer) ...{
      'uninvoiced_sales': '172.43',
      'invoice_coverage': '0.4898',
      'invoicing_lag': '1.0',
    },
  },
);

/// The type × status query's answer: only the combinations that exist.
Map<String, Object?> documentTypesResponseJson() {
  Map<String, Object?> row(
    String type,
    String status,
    String invoices,
    String invoiced,
    String receipts,
  ) => {
    'keys': [
      _key('document_type', type, type),
      _key('document_status', status, status),
    ],
    'values': {
      'invoices': invoices,
      'invoiced': invoiced,
      'payment_receipts': receipts,
    },
    'share': <String, String?>{},
    'drill': <Object>[],
  };
  return _response(
    definition: _definition(
      measures: ['invoices', 'invoiced', 'payment_receipts'],
      dimensions: ['document_type', 'document_status'],
    ),
    rows: [
      row('credit_note', 'cancelled', '0', '0.00', '0.00'),
      row('invoice', 'cancelled', '19', '524.21', '0.00'),
      row('invoice', 'pending', '10', '406.06', '0.00'),
      row('invoice', 'stamped', '17', '469.03', '0.00'),
      row('payment_receipt', 'cancelled', '0', '0.00', '2.00'),
    ],
    totals: {
      'invoices': '46',
      'invoiced': '1399.30',
      'payment_receipts': '2.00',
    },
  );
}

/// The issuers query's answer.
Map<String, Object?> issuersResponseJson(List<String> rfcs) => _response(
  definition: _definition(measures: ['invoiced'], dimensions: ['issuer']),
  rows: [
    for (final rfc in rfcs)
      {
        'keys': [_key('issuer', rfc, rfc)],
        'values': {'invoiced': '1.00'},
        'share': <String, String?>{},
        'drill': <Object>[],
      },
  ],
  totals: {'invoiced': '1.00'},
);

/// Compras por proveedor's answer by supplier, product or month.
Map<String, Object?> purchasesResponseJson({
  String dimension = 'supplier',
  bool salePrice = false,
  bool spread = false,
  List<(String?, String)>? rows,
  int? facility,
}) {
  final keys = rows ?? [('86', '86')];
  Map<String, Object?> row((String?, String) k) => {
    'keys': [_key(dimension, k.$1, k.$2)],
    'values': {
      'purchases': '1050.60',
      'purchase_orders': '10',
      'purchase_quantity': '24.9380',
      'received_quantity': '3.0000',
      'average_purchase_price': '42.13',
      if (salePrice) 'average_sale_price': '63.20',
      if (spread) 'purchase_sale_spread_pct': '0.5001',
    },
    'share': <String, String?>{},
    'drill': [
      {
        'dimension': dimension,
        'values': [k.$1 ?? ''],
      },
    ],
  };
  return _response(
    definition: _definition(
      measures: [
        'purchases',
        'purchase_orders',
        'purchase_quantity',
        'received_quantity',
        'average_purchase_price',
        if (salePrice) 'average_sale_price',
        if (spread) 'purchase_sale_spread_pct',
      ],
      dimensions: [dimension],
      facility: facility,
    ),
    rows: [for (final k in keys) row(k)],
    totals: {
      'purchases': '1050.60',
      'purchase_orders': '10',
      'purchase_quantity': '24.9380',
      'received_quantity': '3.0000',
      'average_purchase_price': '42.13',
      if (salePrice) 'average_sale_price': '63.20',
      if (spread) 'purchase_sale_spread_pct': '0.5001',
    },
  );
}

/// An `invoices` detail answer holding only a total.
Map<String, Object?> detailTotalJson(int total) => {
  'as_of': '2026-12-19T10:00:00Z',
  'items': <Object>[],
  'total': total,
  'sums': <String, String>{},
};

// ---- domain values, for the tests that don't go through the wire ----

InvoicingSummary anInvoicingSummary({bool issuerScoped = false}) =>
    InvoicingSummary(
      invoiced: '469.03',
      invoices: 17,
      outputVat: '74.97',
      uninvoicedSales: issuerScoped ? null : '172.43',
      coverage: issuerScoped ? null : '0.4898',
      lagDays: issuerScoped ? null : '1.0',
      issuerScoped: issuerScoped,
    );

DocumentTypeFigures aDocumentTypeFigures() => const DocumentTypeFigures(
  invoiceCounts: {
    FiscalDocumentStatus.stamped: 17,
    FiscalDocumentStatus.cancelled: 19,
    FiscalDocumentStatus.pending: 10,
  },
  invoiceTotal: '469.03',
);

PurchasesRow aPurchasesRow({
  String value = '86',
  String label = '86',
  bool salePrice = false,
  bool spread = false,
}) => PurchasesRow(
  value: value,
  label: label,
  purchases: '1050.60',
  orders: 10,
  ordered: '24.9380',
  received: '3.0000',
  avgPurchasePrice: '42.13',
  avgSalePrice: salePrice ? '63.20' : null,
  spreadPct: spread ? '0.5001' : null,
  drill: [(dimension: 'supplier', value: value)],
);

PurchasesTable aPurchasesTable({
  bool salePrice = false,
  bool spread = false,
  List<PurchasesRow>? rows,
}) => PurchasesTable(
  rows: rows ?? [aPurchasesRow(salePrice: salePrice, spread: spread)],
  totals: aPurchasesRow(salePrice: salePrice, spread: spread),
  hasSalePrice: salePrice,
  hasSpread: spread,
);
