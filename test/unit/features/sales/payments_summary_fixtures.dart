import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';

/// A `POST /analytics/query` answer for Pagos' summary (spec 089): the
/// server's strings, so the mapper is exercised end to end. [rows] and
/// [others] are `(value, label, payments, collected)`.
Map<String, Object?> paymentsSummaryResponseJson({
  String dimension = 'payment_method',
  List<(String?, String, String?, String?)>? rows,
  (String?, String, String?, String?)? others,
  Map<String, String?>? totals,
  int? facility,
}) {
  Map<String, Object?> row((String?, String, String?, String?) r) => {
    'keys': [
      {'dimension': dimension, 'value': r.$1, 'label': r.$2},
    ],
    'values': {'payments': r.$3, 'collected': r.$4},
    'share': <String, String?>{},
    'drill': <Object>[],
  };
  return {
    'as_of': '2026-12-18T10:00:00Z',
    'definition': {
      'measures': ['payments', 'collected', 'refunds_paid_out'],
      'dimensions': [dimension],
      'start': '2025-03-01',
      'end': '2025-03-31',
      'facility': ?facility,
    },
    'rows': [for (final r in rows ?? _methodRows) row(r)],
    'others': others == null ? null : row(others),
    'totals': {
      'keys': <Object>[],
      'values':
          totals ??
          {
            'payments': '414',
            'collected': '5900709.47',
            'refunds_paid_out': '1200.00',
          },
      'share': <String, String?>{},
      'drill': <Object>[],
    },
    'overlapping': false,
  };
}

const _methodRows = <(String?, String, String?, String?)>[
  ('0', 'N/A', '0', '0.00'),
  ('1', 'Efectivo', '305', '1969580.62'),
  ('3', 'Transferencia', '99', '3394472.85'),
  ('4', 'Tarjeta', '10', '536656.00'),
];

/// The server's answer by method, as the strip shows it: four methods, the
/// first (No aplica) a zero row, no Otros.
PaymentsSummary aPaymentsSummary({bool branchOnly = false}) => PaymentsSummary(
  payments: 414,
  collected: '5900709.47',
  refundsPaidOut: '1200.00',
  rows: const [
    SummaryRow(value: '0', label: 'N/A', payments: 0, collected: '0.00'),
    SummaryRow(
      value: '1',
      label: 'Efectivo',
      payments: 305,
      collected: '1969580.62',
    ),
    SummaryRow(
      value: '3',
      label: 'Transferencia',
      payments: 99,
      collected: '3394472.85',
    ),
    SummaryRow(
      value: '4',
      label: 'Tarjeta',
      payments: 10,
      collected: '536656.00',
    ),
  ],
  branchOnly: branchOnly,
);

/// By branch: [count] branches named "Sucursal n", ids 1..count, one
/// payment each over [count] pesos, and an Otros when [withOthers].
PaymentsSummary aBranchSummary({int count = 3, bool withOthers = false}) =>
    PaymentsSummary(
      payments: count,
      collected: '${count * 100}.00',
      refundsPaidOut: '0.00',
      rows: [
        for (var i = 1; i <= count; i++)
          SummaryRow(
            value: '$i',
            label: 'Sucursal $i',
            payments: i,
            collected: '${i * 100}.00',
          ),
      ],
      others: withOthers
          ? const SummaryRow(
              value: '',
              label: 'Otros',
              payments: 2,
              collected: '40.00',
            )
          : null,
    );
