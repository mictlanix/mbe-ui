import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_dashboard_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/dashboard_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/family_section.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

const _tall = Size(1280, 4000);

/// A drill as the mapper builds it: one measure, its own dates.
ExploreDefinition _drill(
  api.MeasureKey measure,
  DateTime start,
  DateTime end, {
  int? facility,
  ExploreComparison comparison = ExploreComparison.previous,
}) => ExploreDefinition(
  period: CustomPeriod(start, end),
  facility: facility,
  comparison: comparison,
  measures: [measure],
);

/// [family]'s fixture with its KPI given [drill].
FamilyDashboard _withDrill(AnalyticsFamily family, ExploreDefinition? drill) {
  final base = familyDashboardFixture(family);
  final k = base.kpis.single;
  return FamilyDashboard(
    family: family,
    asOf: base.asOf,
    start: base.start,
    end: base.end,
    comparisonStart: base.comparisonStart,
    comparisonEnd: base.comparisonEnd,
    kpis: [
      KpiFigure(
        key: k.key,
        value: k.value,
        comparison: k.comparison,
        change: k.change,
        changePct: k.changePct,
        sparkline: k.sparkline,
        drill: drill,
      ),
    ],
    series: base.series,
    alerts: base.alerts,
  );
}

/// [family]'s fixture with its chart given [drill].
FamilyDashboard _withSeriesDrill(
  AnalyticsFamily family,
  ExploreDefinition? drill,
) {
  final base = familyDashboardFixture(family);
  final s = base.series.single;
  return FamilyDashboard(
    family: family,
    asOf: base.asOf,
    start: base.start,
    end: base.end,
    comparisonStart: base.comparisonStart,
    comparisonEnd: base.comparisonEnd,
    kpis: base.kpis,
    series: [
      SeriesFigure(key: s.key, chart: s.chart, data: s.data, drill: drill),
    ],
    alerts: base.alerts,
  );
}

KpiTileCard _card(WidgetTester tester, String k) => tester.widget<KpiTileCard>(
  find.ancestor(of: key(k), matching: find.byType(KpiTileCard)),
);

/// Tablero and Explorar as two branches of a stateful shell, as in the app;
/// `shell_back` returns to Tablero's branch.
final _routes = <RouteBase>[
  StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => Scaffold(
      body: Column(
        children: [
          TextButton(
            key: const Key('shell_back'),
            onPressed: () => shell.goBranch(0),
            child: const Text('Tablero'),
          ),
          Expanded(child: shell),
        ],
      ),
    ),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: analyticsPath,
            builder: (context, state) =>
                AnalyticsDashboardScreen(query: ListQuery.fromUri(state.uri)),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: analyticsExplorePath,
            builder: (context, state) => const Text('Explorar'),
          ),
        ],
      ),
    ],
  ),
];

void main() {
  final today = AnalyticsHarness.today; // 2026-12-16

  group('dashboardExploreDefinition', () {
    test('the preset is kept, with Tablero comparison and branch, when the '
        'drill dates equal its period', () {
      const choice = DashboardChoice(
        period: PresetPeriod(PeriodPreset.thisMonth),
        comparison: DashboardComparison.samePeriodLastYear,
        facilityId: 3,
      );
      final d = dashboardExploreDefinition(
        _drill(
          api.MeasureKey.netSales,
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 16),
        ),
        choice,
        today,
      );
      expect(d.period, const PresetPeriod(PeriodPreset.thisMonth));
      expect(d.comparison, ExploreComparison.lastYear);
      expect(d.facility, 3);
      expect(d.measures, [api.MeasureKey.netSales]);
    });

    test('a custom range of its own dates when they differ', () {
      final drill = _drill(
        api.MeasureKey.collected,
        today,
        today,
        facility: 5,
        comparison: ExploreComparison.none,
      );
      final d = dashboardExploreDefinition(
        drill,
        const DashboardChoice(
          comparison: DashboardComparison.samePeriodLastYear,
        ),
        today,
      );
      expect(d, drill);
      expect(d.period, CustomPeriod(today, today));
    });
  });

  test('a figure compared with nothing stays so (#511)', () {
    final d = dashboardExploreDefinition(
      _drill(
        api.MeasureKey.orders,
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 16),
        comparison: ExploreComparison.none,
      ),
      const DashboardChoice(comparison: DashboardComparison.samePeriodLastYear),
      today,
    );
    expect(d.period, const PresetPeriod(PeriodPreset.thisMonth));
    expect(d.comparison, ExploreComparison.none);
  });

  group('chart action (#511)', () {
    late AnalyticsHarness h;

    setUp(() => h = AnalyticsHarness());

    const action = 'analytics_series_explore_net_sales_by_day';
    final chartDrill = _drill(
      api.MeasureKey.netSales,
      DateTime(2026, 11, 1),
      DateTime(2026, 11, 30),
      facility: 3,
    ).copyWith(dimensions: [api.DimensionKey.date], grain: api.Grain.day);

    Widget section(ExploreDefinition? drill) => FamilySection(
      family: AnalyticsFamily.sales,
      choice: const DashboardChoice(),
      state: AsyncData(
        FamilyDashboardView(
          dashboard: _withSeriesDrill(AnalyticsFamily.sales, drill),
        ),
      ),
      onRetry: () {},
    );

    testWidgets('shown when Explorar can reproduce the chart', (tester) async {
      await h.pumpChild(tester, section(chartDrill));
      expect(key(action), findsOneWidget);
      expect(find.text('Abrir en Explorar'), findsOneWidget);
    });

    testWidgets('absent without a report, without the right, or when the '
        'catalog lacks a measure or a dimension', (tester) async {
      await h.pumpChild(tester, section(null));
      expect(key(action), findsNothing);

      await h.pumpChild(
        tester,
        section(chartDrill),
        who: AnalyticsHarness.user(rights: AnalyticsHarness.none),
      );
      expect(key(action), findsNothing);

      final full = h.repository.catalogResult;
      for (final catalog in [
        ExploreCatalog(dimensions: full.dimensions),
        ExploreCatalog(measures: full.measures),
      ]) {
        h.repository.catalogResult = catalog;
        await h.pumpChild(tester, section(chartDrill));
        expect(key(action), findsNothing);
      }
    });

    testWidgets('opens the chart\'s own report with the preset, branch and '
        'comparison; back leaves Tablero unchanged', (tester) async {
      h.repository.dashboards[AnalyticsFamily.sales] = _withSeriesDrill(
        AnalyticsFamily.sales,
        chartDrill,
      );
      const tablero = '/analytics?period=last-month&vs=ly&facility=3';
      final router = await h.pumpRouter(
        tester,
        routes: _routes,
        location: tablero,
        who: AnalyticsHarness.admin(),
        surface: _tall,
      );
      await tester.tap(key(action));
      await tester.pumpAndSettle();

      final uri = router.routerDelegate.currentConfiguration.uri;
      expect(uri.path, analyticsExplorePath);
      expect(
        ExploreDefinition.fromQuery(ListQuery.fromUri(uri), null, today).$1,
        const ExploreDefinition(
          period: PresetPeriod(PeriodPreset.lastMonth),
          facility: 3,
          comparison: ExploreComparison.lastYear,
          measures: [api.MeasureKey.netSales],
          dimensions: [api.DimensionKey.date],
          grain: api.Grain.day,
        ),
      );

      await tester.tap(key('shell_back'));
      await tester.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        tablero,
      );
    });
  });

  group('tile tap', () {
    late AnalyticsHarness h;

    setUp(() => h = AnalyticsHarness());

    final netSalesDrill = _drill(
      api.MeasureKey.netSales,
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 16),
    );

    Widget section(ExploreDefinition? drill) => FamilySection(
      family: AnalyticsFamily.sales,
      choice: const DashboardChoice(),
      state: AsyncData(
        FamilyDashboardView(
          dashboard: _withDrill(AnalyticsFamily.sales, drill),
        ),
      ),
      onRetry: () {},
    );

    testWidgets('a tile with a drill, Explorar rights and a catalog measure '
        'is tappable', (tester) async {
      await h.pumpChild(tester, section(netSalesDrill));
      expect(_card(tester, 'analytics_kpi_net_sales').tile.onTap, isNotNull);
    });

    testWidgets('a tile without a drill is not tappable', (tester) async {
      await h.pumpChild(tester, section(null));
      expect(_card(tester, 'analytics_kpi_net_sales').tile.onTap, isNull);
    });

    testWidgets('a user without any measure family right cannot tap it', (
      tester,
    ) async {
      await h.pumpChild(
        tester,
        section(netSalesDrill),
        who: AnalyticsHarness.user(rights: AnalyticsHarness.none),
      );
      expect(_card(tester, 'analytics_kpi_net_sales').tile.onTap, isNull);
    });

    testWidgets('a measure the catalog does not offer is not tappable', (
      tester,
    ) async {
      h.repository.catalogResult = const ExploreCatalog();
      await h.pumpChild(tester, section(netSalesDrill));
      expect(_card(tester, 'analytics_kpi_net_sales').tile.onTap, isNull);
    });
  });

  group('from Tablero', () {
    late AnalyticsHarness h;

    setUp(() => h = AnalyticsHarness());

    testWidgets('a tap opens Explorar with the measure, the preset, the '
        'branch and the comparison, and back leaves Tablero unchanged', (
      tester,
    ) async {
      h.repository.dashboards[AnalyticsFamily.sales] = _withDrill(
        AnalyticsFamily.sales,
        // Last month, as the server echoes it for `last-month`.
        _drill(
          api.MeasureKey.netSales,
          DateTime(2026, 11, 1),
          DateTime(2026, 11, 30),
          facility: 3,
        ),
      );
      const tablero = '/analytics?period=last-month&vs=ly&facility=3';
      final router = await h.pumpRouter(
        tester,
        routes: _routes,
        location: tablero,
        who: AnalyticsHarness.admin(),
        surface: _tall,
      );
      final storedBefore = h.prefs.getKeys().map(h.prefs.get).toList();

      await tester.tap(
        find.ancestor(
          of: key('analytics_kpi_net_sales'),
          matching: find.byType(KpiTileCard),
        ),
      );
      await tester.pumpAndSettle();

      final uri = router.routerDelegate.currentConfiguration.uri;
      expect(uri.path, analyticsExplorePath);
      final (opened, _) = ExploreDefinition.fromQuery(
        ListQuery.fromUri(uri),
        null,
        today,
      );
      expect(opened.measures, [api.MeasureKey.netSales]);
      expect(opened.dimensions, isEmpty);
      expect(opened.period, const PresetPeriod(PeriodPreset.lastMonth));
      expect(opened.facility, 3);
      expect(opened.comparison, ExploreComparison.lastYear);

      await tester.tap(key('shell_back'));
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        tablero,
      );
      expect(
        DashboardChoice.fromQuery(
          ListQuery.fromUri(router.routerDelegate.currentConfiguration.uri),
        ),
        const DashboardChoice(
          period: PresetPeriod(PeriodPreset.lastMonth),
          comparison: DashboardComparison.samePeriodLastYear,
          facilityId: 3,
        ),
      );
      expect(h.prefs.getKeys().map(h.prefs.get).toList(), storedBefore);
    });

    testWidgets('collected_today on this month opens a custom range of today', (
      tester,
    ) async {
      h.repository.dashboards[AnalyticsFamily.payments] = _withDrill(
        AnalyticsFamily.payments,
        _drill(api.MeasureKey.collected, today, today),
      );
      final router = await h.pumpRouter(
        tester,
        routes: _routes,
        location: '/analytics?period=this-month',
        who: AnalyticsHarness.admin(),
        surface: _tall,
      );

      await tester.tap(
        find.ancestor(
          of: key('analytics_kpi_collected_today'),
          matching: find.byType(KpiTileCard),
        ),
      );
      await tester.pumpAndSettle();

      final uri = router.routerDelegate.currentConfiguration.uri;
      expect(uri.path, analyticsExplorePath);
      final (opened, _) = ExploreDefinition.fromQuery(
        ListQuery.fromUri(uri),
        null,
        today,
      );
      expect(opened.measures, [api.MeasureKey.collected]);
      expect(opened.period, CustomPeriod(today, today));
    });
  });
}
