import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_totals_strip.dart';

import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  AccountTotals totals() => AccountTotals(
    owed: Decimal.parse('147420.00'),
    overdue: Decimal.parse('40200.00'),
    buckets: domainBuckets(
      current: '107220.00',
      d1: '30000.00',
      d2: '10200.00',
      d3: '0.00',
      d4: '0.00',
    ),
  );

  testWidgets('shows owed, overdue and the five buckets as the server sums '
      'them', (tester) async {
    await harness.pumpChild(tester, ReceivablesTotalsStrip(totals: totals()));

    expect(find.text('Adeudo'), findsOneWidget);
    expect(find.text('Vencido'), findsOneWidget);
    expect(find.text('Al corriente'), findsOneWidget);
    expect(find.text('1–30'), findsOneWidget);
    expect(find.text('31–60'), findsOneWidget);
    expect(find.text('61–90'), findsOneWidget);
    expect(find.text('+90'), findsOneWidget);

    expect(
      tester.widget<Text>(key('receivables_totals_owed')).data,
      contains('147,420.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_totals_overdue')).data,
      contains('40,200.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_totals_current')).data,
      contains('107,220.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_totals_1_30')).data,
      contains('30,000.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_totals_31_60')).data,
      contains('10,200.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_totals_61_90')).data,
      contains('0.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_totals_90_plus')).data,
      contains('0.00'),
    );
  });

  testWidgets('wraps instead of overflowing at phone width', (tester) async {
    await harness.pumpChild(
      tester,
      ReceivablesTotalsStrip(totals: totals()),
      surface: const Size(360, 800),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('+90'), findsOneWidget);
  });

  testWidgets('owed and overdue are Home tiles above the bucket strip (#342)', (
    tester,
  ) async {
    await harness.pumpChild(tester, ReceivablesTotalsStrip(totals: totals()));

    final tiles = find.byType(KpiTileRow);
    expect(tiles, findsOneWidget);
    for (final k in ['receivables_totals_owed', 'receivables_totals_overdue']) {
      expect(find.descendant(of: tiles, matching: key(k)), findsOneWidget);
    }
    expect(
      find.descendant(
        of: find.byType(FactStripRow),
        matching: key('receivables_totals_current'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a phone keeps all seven in one strip, leaving the list its '
      'room (#342)', (tester) async {
    await harness.pumpChild(
      tester,
      ReceivablesTotalsStrip(totals: totals()),
      surface: const Size(360, 800),
    );

    expect(find.byType(KpiTileRow), findsNothing);
    expect(
      find.descendant(
        of: find.byType(FactStripRow),
        matching: key('receivables_totals_owed'),
      ),
      findsOneWidget,
    );
  });
}
