import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';

import 'commission_harness.dart';

const _august = '/my-commissions/2026/8';

/// Spec 090 T025, T026: Mis comisiones, a commission agent's own month.
void main() {
  late CommissionHarness h;
  setUp(() => h = CommissionHarness());

  Future<GoRouter> pump(
    WidgetTester tester, {
    String location = _august,
    Size surface = const Size(1400, 1000),
  }) => h.pump(
    tester,
    who: CommissionHarness.agentUser(),
    location: location,
    surface: surface,
  );

  String uri(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.toString();

  group('the screen', () {
    testWidgets('titled Mis comisiones, with the month and the server '
        'figures', (tester) async {
      await pump(tester);

      expect(find.text('Mis comisiones'), findsOneWidget);
      expect(find.text('Agosto de 2026'), findsOneWidget);
      expect(
        tester.widget<Text>(key('commission_kpi_commission')).data,
        r'$167,871.50',
      );
      expect(key('commission_groups_table'), findsOneWidget);
    });

    testWidgets('asks the server without an agent, grouped by label', (
      tester,
    ) async {
      await pump(tester);

      final call = h.analytics.summaryCalls.first;
      expect(call.agentId, isNull);
      expect(call.groupBy, CommissionGroupBy.label);
    });

    testWidgets('has no audit line, banner, agent filter, actions or agent '
        'names', (tester) async {
      await pump(tester);

      expect(key('commission_audit_line'), findsNothing);
      expect(key('commission_live_notice'), findsNothing);
      expect(key('commission_month_filter_button'), findsNothing);
      expect(key('commission_agent_chip'), findsNothing);
      expect(key('commission_group_agente'), findsNothing);
      expect(find.text('Agente'), findsNothing);
      expect(find.text('Esquema'), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      // The chart is theirs; Explorar is not.
      expect(key('commission_series'), findsOneWidget);
      expect(key('commission_series_explore'), findsNothing);
    });

    testWidgets('the groupings are Etiqueta and Participación', (tester) async {
      final router = await pump(tester);

      expect(key('commission_group_etiqueta'), findsOneWidget);
      expect(key('commission_group_participacion'), findsOneWidget);

      await tester.tap(key('commission_group_participacion'));
      await tester.pumpAndSettle();
      expect(uri(router), '$_august?agrupar=participacion');
      expect(
        h.analytics.summaryCalls.last.groupBy,
        CommissionGroupBy.participation,
      );
    });

    testWidgets('the strip and the content share the card inset', (
      tester,
    ) async {
      await pump(tester);

      final strip = tester.getTopLeft(key('my_commissions_strip'));
      final kpis = tester.getTopLeft(key('commission_kpis'));
      expect(strip.dx, kpis.dx);
    });

    testWidgets('a failed summary shows the banner and a retry', (
      tester,
    ) async {
      h.analytics.summaryHandler = (_) async => throw const AppError.network();
      await pump(tester);

      expect(key('commission_summary_error'), findsOneWidget);
      expect(key('commission_summary_retry'), findsOneWidget);
    });
  });

  group('Provisional (from the series slot)', () {
    testWidgets('a provisional month shows it', (tester) async {
      await pump(tester);
      expect(key('commission_provisional'), findsOneWidget);
    });

    testWidgets('a closed month does not', (tester) async {
      await pump(tester, location: '/my-commissions/2026/6');
      expect(key('commission_provisional'), findsNothing);
    });

    testWidgets('a month with no row does not', (tester) async {
      await pump(tester, location: '/my-commissions/2026/4');
      expect(key('commission_provisional'), findsNothing);
    });
  });

  group('the month arrows', () {
    testWidgets('previous goes to the month before, keeping nothing else', (
      tester,
    ) async {
      final router = await pump(tester);

      await tester.tap(key('commission_previous_month'));
      await tester.pumpAndSettle();

      expect(uri(router), '/my-commissions/2026/7');
    });

    testWidgets('next goes forward, and is hidden on the current month', (
      tester,
    ) async {
      final router = await pump(tester);
      await tester.tap(key('commission_next_month'));
      await tester.pumpAndSettle();
      expect(uri(router), '/my-commissions/2026/9');

      final now = DateTime.now();
      router.go('/my-commissions/${now.year}/${now.month}');
      await tester.pumpAndSettle();
      expect(key('commission_next_month'), findsNothing);
    });
  });

  testWidgets('at phone width the figures and the groups fit', (tester) async {
    await pump(tester, surface: const Size(360, 800));

    expect(tester.takeException(), isNull);
    expect(key('commission_kpis'), findsOneWidget);
    expect(key('commission_group_row_1'), findsOneWidget);
  });
}
