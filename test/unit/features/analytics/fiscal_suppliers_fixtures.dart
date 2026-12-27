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
    String documents, {
    String invoiced = '0.00',
    String credited = '0.00',
    String receipts = '0.00',
  }) => {
    'keys': [
      _key('document_type', type, type),
      _key('document_status', status, status),
    ],
    'values': {
      'fiscal_documents': documents,
      'invoiced': invoiced,
      'credited': credited,
      'payment_receipts': receipts,
    },
    'share': <String, String?>{},
    'drill': <Object>[],
  };
  return _response(
    definition: _definition(
      measures: [
        'fiscal_documents',
        'invoiced',
        'credited',
        'payment_receipts',
      ],
      dimensions: ['document_type', 'document_status'],
    ),
    rows: [
      row('credit_note', 'cancelled', '3', credited: '12.00'),
      row('credit_note', 'stamped', '2', credited: '40.50'),
      row('invoice', 'cancelled', '19', invoiced: '524.21'),
      row('invoice', 'pending', '10', invoiced: '406.06'),
      row('invoice', 'stamped', '17', invoiced: '469.03'),
      row('payment_receipt', 'cancelled', '4', receipts: '2.00'),
    ],
    totals: {
      'fiscal_documents': '55',
      'invoiced': '1399.30',
      'credited': '52.50',
      'payment_receipts': '2.00',
    },
  );
}

/// The issuers query's answer.
Map<String, Object?> issuersResponseJson(List<(String, String)> issuers) =>
    _response(
      definition: _definition(measures: ['invoiced'], dimensions: ['issuer']),
      rows: [
        for (final (rfc, name) in issuers)
          {
            'keys': [_key('issuer', rfc, name)],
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
  final keys = rows ?? [('86', 'DEACERO')];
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

/// [documentTypesResponseJson] as a domain value.
DocumentTypeFigures aDocumentTypeFigures() => const DocumentTypeFigures(
  counts: {
    FiscalDocumentType.invoice: {
      FiscalDocumentStatus.stamped: 17,
      FiscalDocumentStatus.cancelled: 19,
      FiscalDocumentStatus.pending: 10,
    },
    FiscalDocumentType.creditNote: {
      FiscalDocumentStatus.stamped: 2,
      FiscalDocumentStatus.cancelled: 3,
    },
    FiscalDocumentType.paymentReceipt: {FiscalDocumentStatus.cancelled: 4},
  },
  totals: {
    FiscalDocumentType.invoice: '469.03',
    FiscalDocumentType.creditNote: '40.50',
  },
);

PurchasesRow aPurchasesRow({
  String value = '86',
  String label = 'DEACERO',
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
