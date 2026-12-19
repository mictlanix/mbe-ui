import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/features/analytics/domain/commission_detail_link.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import '../../../unit/features/commissions/commission_analytics_fixtures.dart';
import '../../../unit/features/commissions/commission_fixtures.dart';
import 'commission_harness.dart';

const _oct = CommissionMonth(year: 2026, month: 10);

/// Spec 090 T033: Exportar… on Comisiones del mes and on Mis comisiones.
void main() {
  late CommissionHarness h;

  setUp(() {
    h = CommissionHarness();
    h.analytics.summaryHandler = (k) async => october2026Summary(k);
    when(
      () => h.repo.getPeriod(_oct),
    ).thenAnswer((_) async => aPeriod(lines: const []));
    when(
      () => h.repo.getPeriod(_oct, agentId: 7),
    ).thenAnswer((_) async => aPeriod(lines: const []));
    when(() => h.repo.listPeriods()).thenAnswer((_) async => []);
    when(() => h.repo.listAgents()).thenAnswer((_) async => [anAgent()]);
  });

  Future<void> pump(
    WidgetTester tester, {
    String location = '/commissions/2026/10',
    User? who,
    Size surface = const Size(1400, 1800),
  }) => h.pump(tester, location: location, who: who, surface: surface);

  group('Comisiones del mes', () {
    testWidgets('a button, on with the month\'s lines; asks their count', (
      tester,
    ) async {
      await pump(tester);

      expect(key('commission_export'), findsOneWidget);
      expect(find.text('Exportar…'), findsOneWidget);
      expect(
        tester.widget<OutlinedButton>(key('commission_export')).onPressed,
        isNotNull,
      );
      final asked = h.detail.detailCalls.single;
      expect(
        asked,
        commissionLinesExportSource(
          start: DateTime(2026, 10, 1),
          end: DateTime(2026, 10, 31),
        ).query,
      );
    });

    testWidgets('the dialog gets the source with the chosen agent and the '
        'server count', (tester) async {
      await pump(tester, location: '/commissions/2026/10?agent=7');

      await tester.tap(key('commission_export'));
      await tester.pumpAndSettle();

      final dialog = tester.widget<AnalyticsExportDialog>(
        find.byType(AnalyticsExportDialog),
      );
      expect(
        dialog.source,
        commissionLinesExportSource(
          start: DateTime(2026, 10, 1),
          end: DateTime(2026, 10, 31),
          agentId: 7,
        ),
      );
      expect(dialog.total, h.detail.detailResult.page.total);
      expect(dialog.title, 'Comisiones');
      expect(find.textContaining('2026-10-01'), findsWidgets);
    });

    testWidgets('is off for an empty month', (tester) async {
      h.detail.detailHandler = (_) async => detailPageFixture(total: 0);
      await pump(tester);

      expect(
        tester.widget<OutlinedButton>(key('commission_export')).onPressed,
        isNull,
      );
    });

    testWidgets('is absent without Commissions (112) read', (tester) async {
      await pump(tester, who: CommissionHarness.user(commissions: 0));
      expect(key('commission_export'), findsNothing);
    });

    testWidgets('an icon button with a tooltip on a phone', (tester) async {
      await pump(tester, surface: const Size(360, 800));

      expect(tester.widget(key('commission_export')), isA<IconButton>());
      expect(find.byTooltip('Exportar…'), findsOneWidget);
    });

    testWidgets('an icon button with larger text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester);

      expect(tester.widget(key('commission_export')), isA<IconButton>());
    });
  });

  group('Mis comisiones', () {
    testWidgets('the agent has it, for their own month', (tester) async {
      await pump(
        tester,
        location: '/my-commissions/2026/10',
        who: CommissionHarness.agentUser(),
      );

      expect(key('commission_export'), findsOneWidget);
      await tester.tap(key('commission_export'));
      await tester.pumpAndSettle();
      final dialog = tester.widget<AnalyticsExportDialog>(
        find.byType(AnalyticsExportDialog),
      );
      expect(
        dialog.source,
        commissionLinesExportSource(
          start: DateTime(2026, 10, 1),
          end: DateTime(2026, 10, 31),
        ),
      );
    });
  });
}
