import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/accounts/presentation/receivables/utilization_cell.dart';

import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  Future<void> pumpCell(WidgetTester tester, {String? utilization}) =>
      harness.pumpChild(
        tester,
        UtilizationCell(
          summary: domainSummary(
            utilization: utilization,
            creditLimit: utilization == null ? null : '85000.00',
            availableCredit: utilization == null ? null : '0.00',
          ),
        ),
      );

  testWidgets('no limit reads "Sin límite", with no percent', (tester) async {
    await pumpCell(tester);

    expect(find.text('Sin límite'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
  });

  testWidgets('within the limit shows the percent as the formatter renders it, '
      'with no warning', (tester) async {
    await pumpCell(tester, utilization: '0.34');

    expect(find.text('34.00 %'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
  });

  testWidgets('exactly at the limit is not over it', (tester) async {
    await pumpCell(tester, utilization: '1.00');

    expect(find.text('100.00 %'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
  });

  testWidgets('over the limit shows the warning and the error tone', (
    tester,
  ) async {
    await pumpCell(tester, utilization: '1.12');

    expect(find.text('112.00 %'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    final text = tester.widget<Text>(find.text('112.00 %'));
    final error = Theme.of(
      tester.element(find.text('112.00 %')),
    ).colorScheme.error;
    expect(text.style?.color, error);
    expect(
      tester
          .widget<Icon>(find.byIcon(Icons.warning_amber_rounded))
          .semanticLabel,
      'Sobre el límite',
    );
  });

  testWidgets('the tooltip gives the available credit', (tester) async {
    await pumpCell(tester, utilization: '0.34');

    final tooltip = tester.widget<Tooltip>(find.byType(Tooltip));
    expect(tooltip.message, startsWith('Disponible '));
    expect(tooltip.message, contains('0.00'));
  });

  testWidgets('the cell never imports or builds a NumberFormat itself', (
    tester,
  ) async {
    // The guard is formatting_guard_test.dart; this is the user-visible half:
    // the shown text is exactly what display.percent renders.
    await pumpCell(tester, utilization: '1.1341');

    expect(find.text('113.41 %'), findsOneWidget);
  });
}
