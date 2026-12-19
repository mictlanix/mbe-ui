import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';

/// Spec 090 T007: the grouping's address form and the chart's range.
void main() {
  group('CommissionGroupBy.fromWire', () {
    test('no agent chosen: each value, absent and unknown read as agent', () {
      expect(
        CommissionGroupBy.fromWire(null, agentChosen: false),
        CommissionGroupBy.agent,
      );
      expect(
        CommissionGroupBy.fromWire('nope', agentChosen: false),
        CommissionGroupBy.agent,
      );
      expect(
        CommissionGroupBy.fromWire('agente', agentChosen: false),
        CommissionGroupBy.agent,
      );
      expect(
        CommissionGroupBy.fromWire('etiqueta', agentChosen: false),
        CommissionGroupBy.label,
      );
      expect(
        CommissionGroupBy.fromWire('participacion', agentChosen: false),
        CommissionGroupBy.participation,
      );
    });

    test('an agent chosen: agente and absent read as label', () {
      expect(
        CommissionGroupBy.fromWire('agente', agentChosen: true),
        CommissionGroupBy.label,
      );
      expect(
        CommissionGroupBy.fromWire(null, agentChosen: true),
        CommissionGroupBy.label,
      );
      expect(
        CommissionGroupBy.fromWire('nope', agentChosen: true),
        CommissionGroupBy.label,
      );
      expect(
        CommissionGroupBy.fromWire('participacion', agentChosen: true),
        CommissionGroupBy.participation,
      );
    });
  });

  group('CommissionSeriesKey', () {
    test('the range is five months before through the month', () {
      const key = CommissionSeriesKey(
        month: CommissionMonth(year: 2026, month: 8),
      );
      expect(key.months.map((m) => '${m.year}-${m.month}'), [
        '2026-3',
        '2026-4',
        '2026-5',
        '2026-6',
        '2026-7',
        '2026-8',
      ]);
      expect(key.start, DateTime(2026, 3, 1));
      expect(key.end, DateTime(2026, 8, 31));
    });

    test('the range crosses a year boundary', () {
      const key = CommissionSeriesKey(
        month: CommissionMonth(year: 2026, month: 2),
      );
      expect(key.months.first, const CommissionMonth(year: 2025, month: 9));
      expect(key.months.last, const CommissionMonth(year: 2026, month: 2));
      expect(key.start, DateTime(2025, 9, 1));
      expect(key.end, DateTime(2026, 2, 28));
    });

    test('keys with the same month and agent are equal', () {
      const a = CommissionSeriesKey(
        month: CommissionMonth(year: 2026, month: 8),
        agentId: 17,
      );
      const b = CommissionSeriesKey(
        month: CommissionMonth(year: 2026, month: 8),
        agentId: 17,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(
        a,
        isNot(
          const CommissionSeriesKey(
            month: CommissionMonth(year: 2026, month: 8),
          ),
        ),
      );
    });
  });

  test('summary keys compare by month, agent and grouping', () {
    const month = CommissionMonth(year: 2026, month: 8);
    expect(
      const CommissionSummaryKey(month: month),
      const CommissionSummaryKey(month: month),
    );
    expect(
      const CommissionSummaryKey(month: month),
      isNot(
        const CommissionSummaryKey(
          month: month,
          groupBy: CommissionGroupBy.label,
        ),
      ),
    );
  });
}
