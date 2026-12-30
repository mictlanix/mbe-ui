import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/widgets/charts/analytics_bar_chart.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';

import '../../../unit/features/commissions/commission_analytics_fixtures.dart';
import '../../../unit/features/commissions/commission_fixtures.dart';
import 'commission_harness.dart';

const _oct = CommissionMonth(year: 2026, month: 10);
const _octPath = '/commissions/2026/10';

/// Spec 090 T014, T018, T022: the month screen's analytics section.
void main() {
  late CommissionHarness h;
  var status = CommissionPeriodStatus.open;
  DateTime? reopenedAt;

  CommissionPeriod periodOf(CommissionPeriodStatus s) {
    final base = aPeriod(status: s, lines: const []);
    return switch (s) {
      CommissionPeriodStatus.open =>
        reopenedAt == null
            ? base
            : base.copyWith(reopenedAt: reopenedAt, reopenedBy: 5),
      CommissionPeriodStatus.closed => base.copyWith(
        closedAt: DateTime(2026, 11, 2, 9),
        closedBy: 4,
      ),
      CommissionPeriodStatus.paid => base.copyWith(
        closedAt: DateTime(2026, 11, 2, 9),
        closedBy: 4,
        paidAt: DateTime(2026, 11, 4, 9),
        paidBy: 6,
      ),
    };
  }

  setUp(() {
    h = CommissionHarness();
    h.analytics.summaryHandler = (k) async => october2026Summary(k);
    status = CommissionPeriodStatus.open;
    reopenedAt = null;
    when(
      () => h.repo.getPeriod(_oct),
    ).thenAnswer((_) async => periodOf(status));
    when(() => h.repo.listPeriods()).thenAnswer((_) async => []);
    when(() => h.repo.listAgents()).thenAnswer((_) async => [anAgent()]);
  });

  String uri(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.toString();

  Finder inKpi(String key) => find.byKey(Key(key));

  group('Provisional (US1)', () {
    testWidgets('an open month shows it beside the status', (tester) async {
      await h.pump(tester, location: _octPath);

      expect(key('commission_provisional'), findsOneWidget);
      expect(find.text('Provisional'), findsOneWidget);
      expect(find.text('Abierto'), findsOneWidget);
    });

    testWidgets('a reopened month shows it too', (tester) async {
      reopenedAt = DateTime(2026, 11, 5, 9);
      await h.pump(tester, location: _octPath);

      expect(key('commission_provisional'), findsOneWidget);
      expect(find.textContaining('Reabierto el'), findsOneWidget);
    });

    for (final closed in [
      CommissionPeriodStatus.closed,
      CommissionPeriodStatus.paid,
    ]) {
      testWidgets('a ${closed.name} month does not', (tester) async {
        status = closed;
        await h.pump(tester, location: _octPath);

        expect(key('commission_provisional'), findsNothing);
      });
    }
  });

  group('the KPI row and the agents table (US1)', () {
    testWidgets('the row shows the server totals, nothing derived', (
      tester,
    ) async {
      // The server's totals differ from the rows' sum on purpose.
      h.analytics.summaryResult = const CommissionSummary(
        commission: '999.99',
        base: '12345.67',
        lines: 77,
        rows: [
          CommissionGroupRow(
            value: '7',
            label: 'Ana Ruiz',
            commission: '10.00',
            base: '100.00',
            lines: 1,
            drill: [(dimension: 'salesperson', value: '7')],
          ),
        ],
      );
      h.analytics.summaryHandler = null;
      await h.pump(tester, location: _octPath);

      expect(
        tester.widget<Text>(inKpi('commission_kpi_commission')).data,
        r'$999.99',
      );
      expect(
        tester.widget<Text>(inKpi('commission_kpi_base')).data,
        r'$12,345.67',
      );
      expect(tester.widget<Text>(inKpi('commission_kpi_lines')).data, '77');
    });

    testWidgets('the agents table: names, scheme, base, lines, commission and '
        'the total row', (tester) async {
      await h.pump(tester, location: _octPath);

      expect(key('commission_groups_table'), findsOneWidget);
      expect(find.text('Ana Ruiz'), findsOneWidget);
      expect(find.text('Pago total'), findsOneWidget);
      expect(find.text(r'$3,000.00'), findsWidgets);
      expect(find.text(r'$120.00'), findsOneWidget);
      expect(find.text('Total del mes'), findsOneWidget);
      // The total row carries the KPI totals.
      expect(find.text(r'$420.00'), findsNWidgets(2));
      expect(find.text(r'$6,000.00'), findsNWidgets(2));
      for (final label in [
        'Agente',
        'Esquema',
        'Base',
        'Partidas',
        'Comisión',
      ]) {
        expect(find.text(label), findsWidgets);
      }
    });

    testWidgets('an empty month says so and keeps the KPI row', (tester) async {
      h.analytics.summaryHandler = null;
      h.analytics.summaryResult = emptyCommissionSummary;
      await h.pump(tester, location: _octPath);

      expect(key('commission_month_empty'), findsOneWidget);
      expect(key('commission_groups_table'), findsNothing);
      expect(
        tester.widget<Text>(inKpi('commission_kpi_commission')).data,
        r'$0.00',
      );
    });

    testWidgets('a branch-scoped answer says whose agents these are', (
      tester,
    ) async {
      h.analytics.summaryHandler = null;
      h.analytics.summaryResult = aSummaryByAgent(branchOnly: true);
      await h.pump(tester, location: _octPath);

      expect(find.text('Solo agentes de tu sucursal.'), findsOneWidget);
    });

    testWidgets('no caption when the answer covers every agent', (
      tester,
    ) async {
      await h.pump(tester, location: _octPath);

      expect(key('commission_branch_only'), findsNothing);
    });

    testWidgets('a failed summary shows its banner; the audit line and the '
        'actions stay', (tester) async {
      status = CommissionPeriodStatus.closed;
      h.analytics.summaryHandler = (_) async => throw const AppError.server();
      when(() => h.repo.listPeriods()).thenAnswer(
        (_) async => [aPeriodSummary(status: CommissionPeriodStatus.closed)],
      );
      await h.pump(tester, location: _octPath);

      expect(key('commission_summary_error'), findsOneWidget);
      expect(key('commission_summary_retry'), findsOneWidget);
      expect(key('commission_groups_table'), findsNothing);
      expect(key('commission_audit_line'), findsOneWidget);
      expect(key('commission_month_strip'), findsOneWidget);

      // Reintentar asks again.
      h.analytics.summaryHandler = (k) async => october2026Summary(k);
      await tester.tap(key('commission_summary_retry'));
      await tester.pumpAndSettle();
      expect(key('commission_groups_table'), findsOneWidget);
      expect(key('commission_summary_error'), findsNothing);
    });
  });

  group('Agrupar por (US2)', () {
    testWidgets('Etiqueta shows the label rows and "Sin etiqueta"', (
      tester,
    ) async {
      final router = await h.pump(tester, location: _octPath);

      await tester.tap(key('commission_group_label'));
      await tester.pumpAndSettle();

      expect(uri(router), '$_octPath?group=label');
      expect(find.text('Premium'), findsOneWidget);
      expect(find.text('Sin etiqueta'), findsOneWidget);
      expect(find.text('(none)'), findsNothing);
      expect(find.text('Esquema'), findsNothing);
      expect(h.analytics.summaryCalls.last.groupBy, CommissionGroupBy.label);
    });

    testWidgets('Participación shows the participation rows', (tester) async {
      final router = await h.pump(tester, location: _octPath);

      await tester.tap(key('commission_group_participation'));
      await tester.pumpAndSettle();

      expect(uri(router), '$_octPath?group=participation');
      expect(find.text('VITALICIO'), findsOneWidget);
    });

    testWidgets('the address starts on its grouping', (tester) async {
      await h.pump(tester, location: '$_octPath?group=participation');

      expect(find.text('VITALICIO'), findsOneWidget);
      expect(key('commission_groups_table'), findsOneWidget);
    });

    testWidgets('with an agent chosen Agente is not offered and the default '
        'is Etiqueta', (tester) async {
      when(
        () => h.repo.getPeriod(_oct, agentId: 7),
      ).thenAnswer((_) async => periodOf(status));
      await h.pump(tester, location: '$_octPath?agent=7&group=agent');

      expect(key('commission_group_agent'), findsNothing);
      expect(h.analytics.summaryCalls.last.groupBy, CommissionGroupBy.label);
      expect(h.analytics.summaryCalls.last.agentId, 7);
      expect(find.text('Premium'), findsOneWidget);
    });

    testWidgets('a month change keeps the grouping', (tester) async {
      final router = await h.pump(tester, location: '$_octPath?group=label');
      when(() => h.repo.getPeriod(_oct.previous)).thenAnswer(
        (_) async => periodOf(status).copyWith(month: _oct.previous),
      );

      await tester.tap(key('commission_previous_month'));
      await tester.pumpAndSettle();

      expect(uri(router), '/commissions/2026/9?group=label');
    });

    testWidgets('clearing the agent returns to the default grouping', (
      tester,
    ) async {
      when(
        () => h.repo.getPeriod(_oct, agentId: 7),
      ).thenAnswer((_) async => periodOf(status));
      final router = await h.pump(tester, location: '$_octPath?agent=7');

      await tester.tap(find.byTooltip('Quitar filtro de agente'));
      await tester.pumpAndSettle();

      expect(uri(router), _octPath);
    });

    testWidgets('the KPI row equals the server for each grouping', (
      tester,
    ) async {
      await h.pump(tester, location: _octPath);
      for (final g in ['label', 'participation']) {
        await tester.tap(key('commission_group_$g'));
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(inKpi('commission_kpi_commission')).data,
          r'$420.00',
        );
      }
    });
  });

  group('the table at phone width', () {
    testWidgets('names and amounts become rows in a card', (tester) async {
      await h.pump(tester, location: _octPath, surface: const Size(400, 900));

      expect(key('commission_groups_table'), findsOneWidget);
      expect(
        tester.widget(key('commission_groups_table')),
        isNot(isA<DataTableView<Object?>>()),
      );
      expect(key('commission_group_row_7'), findsOneWidget);
      expect(key('commission_group_total'), findsOneWidget);
    });
  });

  group('the commission lines behind a figure (US4)', () {
    /// The addresses pushed to the drill-down route.
    final pushed = <String>[];

    GoRoute detailRoute() => GoRoute(
      path: '/analytics/detail',
      builder: (context, state) {
        pushed.add(state.uri.toString());
        return const Scaffold(body: Text('detail'));
      },
    );

    setUp(pushed.clear);

    Future<GoRouter> pumpOct(
      WidgetTester tester, {
      String location = _octPath,
      User? who,
      Size surface = const Size(1400, 1000),
    }) => h.pump(
      tester,
      location: location,
      who: who,
      surface: surface,
      extraRoutes: [detailRoute()],
    );

    testWidgets('the Comisión tile opens the month\'s lines', (tester) async {
      await pumpOct(tester);

      await tester.tap(key('commission_kpi_commission'));
      await tester.pumpAndSettle();

      expect(pushed, [
        '/analytics/detail?kind=commission_lines&from=2026-10-01&to=2026-10-31',
      ]);
    });

    testWidgets('a label row opens its lines, the unlabelled ones by ""', (
      tester,
    ) async {
      when(
        () => h.repo.getPeriod(_oct, agentId: 7),
      ).thenAnswer((_) async => periodOf(status));
      final router = await pumpOct(tester, location: '$_octPath?agent=7');

      await tester.tap(find.text('Premium'));
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sin etiqueta'));
      await tester.pumpAndSettle();

      expect(pushed, [
        '/analytics/detail?kind=commission_lines&from=2026-10-01&to=2026-10-31'
            '&f=salesperson%3A7&f=label%3A3',
        '/analytics/detail?kind=commission_lines&from=2026-10-01&to=2026-10-31'
            '&f=salesperson%3A7&f=label%3A',
      ]);
    });

    testWidgets('a participation row opens its lines', (tester) async {
      await pumpOct(tester, location: '$_octPath?group=participation');

      await tester.tap(find.text('VITALICIO'));
      await tester.pumpAndSettle();

      expect(pushed.single, contains('f=commission_participation%3A1'));
    });

    testWidgets('an agent row still chooses the agent, not the lines', (
      tester,
    ) async {
      final router = await pumpOct(tester);

      await tester.tap(find.text('Ana Ruiz'));
      await tester.pumpAndSettle();

      expect(uri(router), '$_octPath?agent=7');
      expect(pushed, isEmpty);
    });

    testWidgets('a zero figure is inert', (tester) async {
      h.analytics.summaryHandler = (k) async => const CommissionSummary(
        commission: '0.00',
        base: '10.00',
        lines: 2,
        rows: [
          CommissionGroupRow(
            value: '3',
            label: 'Premium',
            commission: '0.00',
            base: '10.00',
            lines: 2,
            drill: [(dimension: 'label', value: '3')],
          ),
        ],
      );
      await pumpOct(tester, location: '$_octPath?group=label');

      await tester.tap(key('commission_kpi_commission'), warnIfMissed: false);
      await tester.tap(find.text('Premium'));
      await tester.pumpAndSettle();

      expect(pushed, isEmpty);
    });

    testWidgets('without the right to open them nothing taps', (tester) async {
      await pumpOct(
        tester,
        who: CommissionHarness.user(commissions: 0),
        location: '$_octPath?group=label',
      );

      await tester.tap(key('commission_kpi_commission'), warnIfMissed: false);
      await tester.tap(find.text('Premium'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(pushed, isEmpty);
    });
  });

  group('the last 6 months (US3)', () {
    const aug = '/commissions/2026/8';
    final opened = <String>[];

    setUp(() {
      opened.clear();
      when(
        () => h.repo.getPeriod(august2026),
      ).thenAnswer((_) async => periodOf(status));
    });

    Future<GoRouter> pumpAug(WidgetTester tester) => h.pump(
      tester,
      location: aug,
      extraRoutes: [
        GoRoute(
          path: '/analytics/explore',
          builder: (context, state) {
            opened.add(state.uri.toString());
            return const Scaffold(body: Text('explorar'));
          },
        ),
      ],
    );

    BarChartData chart(WidgetTester tester) =>
        tester.widget<BarChart>(find.byType(BarChart)).data;

    String tooltip(WidgetTester tester, int i) => tester
        .widget<AnalyticsBarChart>(find.byType(AnalyticsBarChart))
        .tooltip(i);

    testWidgets('six slots, oldest first, the server\'s figures as the '
        'length', (tester) async {
      await pumpAug(tester);

      expect(key('commission_series'), findsOneWidget);
      expect(find.text('Últimos 6 meses'), findsOneWidget);
      final rods = [for (final g in chart(tester).barGroups) g.barRods.single];
      expect(rods.map((r) => r.toY), [
        120000.0,
        0.0,
        131859.75,
        140000.10,
        150000.0,
        167871.50,
      ]);
      for (final month in ['Marzo', 'Abril', 'Mayo', 'Junio', 'Julio']) {
        expect(find.text(month), findsOneWidget, reason: month);
      }
      expect(find.text('Agosto'), findsWidgets);
    });

    testWidgets('provisional months are lighter, with the legend', (
      tester,
    ) async {
      await pumpAug(tester);

      final rods = [for (final g in chart(tester).barGroups) g.barRods.single];
      expect(rods[4].color, rods[5].color);
      expect(rods[4].color, isNot(rods[0].color));
      expect(rods[2].color, rods[0].color);
      expect(find.text('Claro = provisional.'), findsOneWidget);
    });

    testWidgets('a tooltip is the month, the formatted commission and its '
        'status; an empty month says Sin partidas', (tester) async {
      await pumpAug(tester);

      expect(tooltip(tester, 0), 'Marzo de 2026\n\$120,000.00\nCerrado');
      expect(tooltip(tester, 4), 'Julio de 2026\n\$150,000.00\nProvisional');
      expect(tooltip(tester, 1), 'Abril de 2026\nSin partidas');
    });

    testWidgets('Abrir en Explorar opens the commission by month over the '
        'six months, as the shell tab it is (#624)', (tester) async {
      final router = await pumpAug(tester);

      await tester.tap(key('commission_series_explore'));
      await tester.pumpAndSettle();

      final uri = Uri.parse(opened.single);
      expect(uri.path, '/analytics/explore');
      expect(uri.toString(), contains('commission'));
      expect(uri.toString(), contains('2026-03-01'));
      expect(uri.toString(), contains('2026-08-31'));
      expect(uri.toString(), isNot(contains('salesperson')));
      // Pushing a shell tab over this page throws in the app.
      expect(router.canPop(), isFalse);
    });

    testWidgets('with an agent chosen the chart and Explorar are theirs', (
      tester,
    ) async {
      when(
        () => h.repo.getPeriod(august2026, agentId: 7),
      ).thenAnswer((_) async => periodOf(status));
      await h.pump(
        tester,
        location: '$aug?agent=7',
        extraRoutes: [
          GoRoute(
            path: '/analytics/explore',
            builder: (context, state) {
              opened.add(state.uri.toString());
              return const Scaffold(body: Text('explorar'));
            },
          ),
        ],
      );

      expect(h.analytics.seriesCalls.last.agentId, 7);
      await tester.tap(key('commission_series_explore'));
      await tester.pumpAndSettle();
      expect(opened.single, contains('salesperson'));
    });

    testWidgets('a failed series leaves the table alone, with its own '
        'retry', (tester) async {
      h.analytics.seriesHandler = (_) async => throw const AppError.network();
      await pumpAug(tester);

      expect(key('commission_series_error'), findsOneWidget);
      expect(key('commission_series_retry'), findsOneWidget);
      expect(key('commission_summary_error'), findsNothing);
      expect(key('commission_groups_table'), findsOneWidget);
      expect(key('commission_series_explore'), findsNothing);
    });
  });
}
