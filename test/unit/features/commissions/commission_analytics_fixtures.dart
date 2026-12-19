import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';

/// August 2026, the month of quickstart step 0.
const august2026 = CommissionMonth(year: 2026, month: 8);

/// A row of the query answer: `(value, label, commission, base, lines)`.
typedef CommissionJsonRow = (String?, String, String?, String?, String?);

/// A `POST /analytics/query` answer for the month summary (spec 090): the
/// server's strings, so the mapper is exercised end to end. The drill of a
/// row is the filter on its own value (`[""]` when the value is null).
Map<String, Object?> commissionSummaryResponseJson({
  String dimension = 'salesperson',
  List<CommissionJsonRow>? rows,
  Map<String, String?>? totals,
  int? facility,
}) {
  Map<String, Object?> row(CommissionJsonRow r) => {
    'keys': [
      {'dimension': dimension, 'value': r.$1, 'label': r.$2},
    ],
    'values': {
      'commission': r.$3,
      'commission_base': r.$4,
      'commission_lines': r.$5,
    },
    'share': <String, String?>{},
    'drill': [
      {
        'dimension': dimension,
        'values': [r.$1 ?? ''],
      },
    ],
  };
  return {
    'as_of': '2026-12-19T10:00:00Z',
    'definition': {
      'measures': ['commission', 'commission_base', 'commission_lines'],
      'dimensions': [dimension],
      'start': '2026-08-01',
      'end': '2026-08-31',
      'facility': ?facility,
    },
    'rows': [for (final r in rows ?? _agentRows) row(r)],
    'others': null,
    'totals': {
      'keys': <Object>[],
      'values':
          totals ??
          {
            'commission': '167871.50',
            'commission_base': '10176392.38',
            'commission_lines': '941',
          },
      'share': <String, String?>{},
      'drill': <Object>[],
    },
    'overlapping': false,
  };
}

const _agentRows = <CommissionJsonRow>[
  ('17', 'LAURA BUREOS ROLDAN', '25763.59', '2562826.94', '232'),
  ('54', 'MARIA PEREZ', '60000.00', '3000000.00', '300'),
  ('76', 'JUAN LOPEZ', '82107.91', '4613565.44', '409'),
];

const _labelRows = <CommissionJsonRow>[
  ('1', 'CONCRETOS', '112936.48', '5000000.00', '107'),
  ('2', 'VITALICIO', '54935.02', '5061835.88', '815'),
  (null, '(none)', '0.00', '114556.50', '19'),
];

const _participationRows = <CommissionJsonRow>[
  ('1', 'CLIENTE VITALICIO', '165095.03', '9000000.00', '679'),
  ('2', 'CANALIZACIÓN', '0.00', '500000.00', '170'),
  ('3', 'ATENCIÓN EN CAMPO', '2776.47', '676392.38', '92'),
];

/// The month series answer: `(month first day, status, commission)`.
Map<String, Object?> commissionSeriesResponseJson({
  List<(String, String, String)>? rows,
  int? facility,
}) {
  Map<String, Object?> row((String, String, String) r) => {
    'keys': [
      {'dimension': 'date', 'value': r.$1, 'label': r.$1.substring(0, 7)},
      {'dimension': 'commission_status', 'value': r.$2, 'label': r.$2},
    ],
    'values': {'commission': r.$3},
    'share': <String, String?>{},
    'drill': <Object>[],
  };
  return {
    'as_of': '2026-12-19T10:00:00Z',
    'definition': {
      'measures': ['commission'],
      'dimensions': ['date', 'commission_status'],
      'grain': 'month',
      'start': '2026-03-01',
      'end': '2026-08-31',
      'facility': ?facility,
    },
    'rows': [for (final r in rows ?? _seriesRows) row(r)],
    'others': null,
    'totals': {
      'keys': <Object>[],
      'values': {'commission': '0.00'},
      'share': <String, String?>{},
      'drill': <Object>[],
    },
    'overlapping': false,
  };
}

/// March to August 2026 with April missing (no lines): three closed months
/// and two provisional ones.
const _seriesRows = <(String, String, String)>[
  ('2026-03-01', 'closed', '120000.00'),
  ('2026-05-01', 'closed', '131859.75'),
  ('2026-06-01', 'closed', '140000.10'),
  ('2026-07-01', 'provisional', '150000.00'),
  ('2026-08-01', 'provisional', '167871.50'),
];

CommissionGroupRow _domainRow(String dimension, CommissionJsonRow r) =>
    CommissionGroupRow(
      value: r.$1,
      label: r.$2,
      commission: r.$3,
      base: r.$4,
      lines: int.parse(r.$5!),
      drill: [(dimension: dimension, value: r.$1 ?? '')],
    );

/// August 2026 by agent, as the repository maps it.
CommissionSummary aSummaryByAgent({bool branchOnly = false}) =>
    CommissionSummary(
      commission: '167871.50',
      base: '10176392.38',
      lines: 941,
      rows: [for (final r in _agentRows) _domainRow('salesperson', r)],
      branchOnly: branchOnly,
    );

/// August 2026 by label, with a `(none)` row (value null, drill `""`).
CommissionSummary aSummaryByLabel() => CommissionSummary(
  commission: '167871.50',
  base: '10176392.38',
  lines: 941,
  rows: [for (final r in _labelRows) _domainRow('label', r)],
);

/// August 2026 by participation.
CommissionSummary aSummaryByParticipation() => CommissionSummary(
  commission: '167871.50',
  base: '10176392.38',
  lines: 941,
  rows: [
    for (final r in _participationRows)
      _domainRow('commission_participation', r),
  ],
);

/// An empty month: totals 0.00 and no rows.
const emptyCommissionSummary = CommissionSummary(
  commission: '0.00',
  base: '0.00',
  lines: 0,
);

/// The series ending August 2026, as the repository maps it: April has no
/// slot.
CommissionSeries aSeries() {
  const key = CommissionSeriesKey(month: august2026);
  CommissionSeriesPoint p(int month, String commission, bool provisional) =>
      CommissionSeriesPoint(
        month: CommissionMonth(year: 2026, month: month),
        commission: commission,
        provisional: provisional,
      );
  return CommissionSeries(
    months: key.months,
    slots: [
      p(3, '120000.00', false),
      null,
      p(5, '131859.75', false),
      p(6, '140000.10', false),
      p(7, '150000.00', true),
      p(8, '167871.50', true),
    ],
  );
}

/// October 2026 as spec 078's month tests read it (agents 7 and 8, total
/// 420.00 over 6 lines): by agent, by label of agent 7 (Premium and the
/// unlabelled lines) and by participation. Agent 8 has no server name.
CommissionSummary october2026Summary(CommissionSummaryKey k) {
  CommissionGroupRow row(
    String dimension,
    String? value,
    String? label,
    String commission,
    int lines,
  ) => CommissionGroupRow(
    value: value,
    label: label,
    commission: commission,
    base: '${lines * 1000}.00',
    lines: lines,
    drill: [(dimension: dimension, value: value ?? '')],
  );
  if (k.agentId == 7) {
    return CommissionSummary(
      commission: '120.00',
      base: '3000.00',
      lines: 3,
      rows: switch (k.groupBy) {
        CommissionGroupBy.participation => [
          row('commission_participation', '1', 'VITALICIO', '120.00', 3),
        ],
        _ => [
          row('label', '3', 'Premium', '100.00', 2),
          row('label', null, '(none)', '20.00', 1),
        ],
      },
    );
  }
  return CommissionSummary(
    commission: '420.00',
    base: '6000.00',
    lines: 6,
    rows: switch (k.groupBy) {
      CommissionGroupBy.label => [
        row('label', '3', 'Premium', '400.00', 5),
        row('label', null, '(none)', '20.00', 1),
      ],
      CommissionGroupBy.participation => [
        row('commission_participation', '1', 'VITALICIO', '420.00', 6),
      ],
      _ => [
        row('salesperson', '7', 'Ana Ruiz', '120.00', 3),
        row('salesperson', '8', null, '300.00', 3),
      ],
    },
  );
}
