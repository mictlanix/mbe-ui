import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';
import 'package:mbe_ui/features/commissions/presentation/periods/commission_month_screen.dart';

/// Spec 090 T015: the month's address carries the agent and the grouping.
void main() {
  const month = CommissionMonth(year: 2026, month: 8);

  /// What the month route reads from [path].
  ({int? agentId, CommissionGroupBy groupBy}) parse(String path) {
    final q = Uri.parse(path).queryParameters;
    final agentId = int.tryParse(q['agent'] ?? '');
    return (
      agentId: agentId,
      groupBy: CommissionGroupBy.fromWire(
        q['agrupar'],
        agentChosen: agentId != null,
      ),
    );
  }

  test('the default grouping is left out', () {
    expect(commissionMonthPath(month), '/commissions/2026/8');
    expect(
      commissionMonthPath(month, groupBy: CommissionGroupBy.agent),
      '/commissions/2026/8',
    );
    expect(
      commissionMonthPath(month, agentId: 17, groupBy: CommissionGroupBy.label),
      '/commissions/2026/8?agent=17',
    );
  });

  test('another grouping is written as agrupar', () {
    expect(
      commissionMonthPath(month, groupBy: CommissionGroupBy.label),
      '/commissions/2026/8?agrupar=etiqueta',
    );
    expect(
      commissionMonthPath(
        month,
        agentId: 17,
        groupBy: CommissionGroupBy.participation,
      ),
      '/commissions/2026/8?agent=17&agrupar=participacion',
    );
  });

  test('every address round-trips', () {
    for (final agentId in [null, 17]) {
      for (final g in CommissionGroupBy.values) {
        // With an agent chosen, agent is not a grouping.
        if (agentId != null && g == CommissionGroupBy.agent) continue;
        final read = parse(
          commissionMonthPath(month, agentId: agentId, groupBy: g),
        );
        expect(read.agentId, agentId);
        expect(read.groupBy, g);
      }
    }
  });

  test('an agent chosen downgrades agente to etiqueta', () {
    final read = parse('/commissions/2026/8?agent=17&agrupar=agente');
    expect(read.groupBy, CommissionGroupBy.label);
  });
}
