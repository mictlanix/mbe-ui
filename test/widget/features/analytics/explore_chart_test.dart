import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/widgets/charts/analytics_bar_chart.dart';
import 'package:mbe_ui/core/widgets/charts/analytics_line_chart.dart';
import 'package:mbe_ui/core/widgets/charts/heatmap_chart.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_chart.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// Three dated rows of net_sales, gross_sales and margin_pct with their
/// comparison; cost_of_sales never sent.
ExploreResult _dated() => ExploreResult(
  asOf: DateTime(2026, 12, 16),
  rows: [
    for (final (i, day) in ['2026-12-01', '2026-12-02', '2026-12-03'].indexed)
      ExploreRow(
        keys: [
          RowKey(dimension: api.DimensionKey.date, value: day, label: day),
        ],
        values: {
          'net_sales': '${100 + i}.00',
          'gross_sales': i == 1 ? null : '${110 + i}.00',
          'margin_pct': '0.30',
        },
        comparison: {'net_sales': '90.00'},
      ),
  ],
  totals: const ExploreRow(
    values: {'net_sales': '303.00', 'gross_sales': '223.00'},
  ),
);

ExploreDefinition _byDate(List<api.MeasureKey> measures) => ExploreDefinition(
  measures: measures,
  dimensions: const [api.DimensionKey.date],
);

void main() {
  late AnalyticsHarness harness;

  setUp(() => harness = AnalyticsHarness());

  Future<void> pump(
    WidgetTester tester,
    ExploreDefinition definition,
    ExploreResult result,
  ) => harness.pumpChild(
    tester,
    ExploreChart(
      definition: definition,
      result: result,
      catalog: catalogFixture(),
    ),
  );

  testWidgets('a date shape draws a line of the measures sharing the first '
      "one's unit, a null as a gap, and the comparison", (tester) async {
    await pump(
      tester,
      _byDate(const [
        api.MeasureKey.netSales,
        api.MeasureKey.marginPct,
        api.MeasureKey.costOfSales,
        api.MeasureKey.grossSales,
      ]),
      _dated(),
    );

    final chart = tester.widget<AnalyticsLineChart>(
      find.byType(AnalyticsLineChart),
    );
    // margin_pct is a ratio and cost_of_sales was never sent.
    expect(chart.measures, [
      [100.0, 101.0, 102.0],
      [110.0, null, 112.0],
    ]);
    expect(chart.comparison, [90.0, 90.0, 90.0]);
    // The server's labels name the dates.
    expect(chart.xLabel(1), '2026-12-02');
    expect(chart.tooltip(0), contains('Ventas netas'));
    // More than one line: each is named (#598).
    expect(find.text('Ventas netas'), findsOneWidget);
    expect(find.text('Ventas netas · Periodo anterior'), findsOneWidget);
    expect(chart.legend, hasLength(3));
  });

  testWidgets('no comparison draws no comparison line', (tester) async {
    await pump(
      tester,
      _byDate(const [
        api.MeasureKey.netSales,
      ]).copyWith(comparison: ExploreComparison.none),
      _dated(),
    );

    final chart = tester.widget<AnalyticsLineChart>(
      find.byType(AnalyticsLineChart),
    );
    expect(chart.comparison, isNull);
    // A single line needs no legend (#598).
    expect(find.text('Ventas netas'), findsNothing);
  });

  testWidgets('one other dimension draws bars of the first measure with '
      'Otros', (tester) async {
    final definition = ExploreDefinition(
      measures: const [api.MeasureKey.netSales, api.MeasureKey.grossSales],
      dimensions: const [api.DimensionKey.salesperson],
    );
    await pump(tester, definition, exploreResultFixture());

    final chart = tester.widget<AnalyticsBarChart>(
      find.byType(AnalyticsBarChart),
    );
    expect(chart.values, [600000.0, 400000.0]);
    expect(chart.others, 200000.0);
    expect(chart.label(0), 'Ana López');
    // The empty salesperson (spec 088 research R6).
    expect(chart.label(1), 'Sin agente');
    expect(chart.label(2), 'Otros');
  });

  testWidgets('a movement type bar is named by its number (spec 087 R6)', (
    tester,
  ) async {
    final definition = ExploreDefinition(
      measures: const [api.MeasureKey.unitsIn],
      dimensions: const [api.DimensionKey.movementType],
    );
    await pump(
      tester,
      definition,
      ExploreResult(
        asOf: DateTime(2026, 12, 16),
        rows: const [
          ExploreRow(
            keys: [
              RowKey(
                dimension: api.DimensionKey.movementType,
                value: '4',
                label: '4',
              ),
            ],
            values: {'units_in': '10.0000'},
          ),
        ],
        totals: const ExploreRow(values: {'units_in': '10.0000'}),
      ),
    );

    final chart = tester.widget<AnalyticsBarChart>(
      find.byType(AnalyticsBarChart),
    );
    expect(chart.label(0), 'Entrada de almacén');
  });

  testWidgets('with Otros off the bar chart has no Otros bar', (tester) async {
    final definition = ExploreDefinition(
      measures: const [api.MeasureKey.netSales],
      dimensions: const [api.DimensionKey.salesperson],
      showOthers: false,
    );
    await pump(tester, definition, exploreResultFixture());

    final chart = tester.widget<AnalyticsBarChart>(
      find.byType(AnalyticsBarChart),
    );
    expect(chart.others, isNull);
  });

  testWidgets('weekday × hour with one measure draws a heatmap, Monday '
      'first', (tester) async {
    final definition = ExploreDefinition(
      measures: const [api.MeasureKey.netSales],
      dimensions: const [api.DimensionKey.weekday, api.DimensionKey.hour],
    );
    ExploreRow cell(String weekday, String hour, String? value) => ExploreRow(
      keys: [
        RowKey(
          dimension: api.DimensionKey.weekday,
          value: weekday,
          label: 'Día $weekday',
        ),
        RowKey(dimension: api.DimensionKey.hour, value: hour, label: hour),
      ],
      values: {'net_sales': value},
    );
    await pump(
      tester,
      definition,
      ExploreResult(
        asOf: DateTime(2026, 12, 16),
        rows: [
          cell('1', '9', '10.00'),
          cell('7', '23', '20.00'),
          cell('3', '12', null),
        ],
        totals: const ExploreRow(values: {'net_sales': '30.00'}),
      ),
    );

    final chart = tester.widget<HeatmapChart>(find.byType(HeatmapChart));
    expect(chart.values, {(0, 9): 10.0, (6, 23): 20.0});
  });

  testWidgets('any other shape builds no chart', (tester) async {
    final definition = ExploreDefinition(
      measures: const [api.MeasureKey.netSales],
      dimensions: const [
        api.DimensionKey.salesperson,
        api.DimensionKey.facility,
      ],
    );
    await pump(tester, definition, exploreResultFixture());

    expect(find.byKey(const Key('explore_chart')), findsNothing);
    expect(find.byType(AnalyticsBarChart), findsNothing);
  });

  testWidgets('a measure the server never sent is not charted', (tester) async {
    await pump(tester, _byDate(const [api.MeasureKey.costOfSales]), _dated());

    expect(find.byKey(const Key('explore_chart')), findsNothing);
  });

  group('many bars (#525)', () {
    ExploreResult labels(int n) => ExploreResult(
      asOf: DateTime(2026, 12, 16),
      rows: [
        for (var i = 0; i < n; i++)
          ExploreRow(
            keys: [
              RowKey(
                dimension: api.DimensionKey.label,
                value: '$i',
                label: 'Etiqueta $i',
              ),
            ],
            // Not in order: 7 steps through every index of a prime length.
            values: {'net_sales': '${(i * 7) % n}.00'},
            comparison: {'net_sales': i == 0 ? null : '5.00'},
          ),
      ],
      others: const ExploreRow(values: {'net_sales': '900.00'}),
      totals: const ExploreRow(),
    );
    const byLabel = ExploreDefinition(
      measures: [api.MeasureKey.netSales],
      dimensions: [api.DimensionKey.label],
      comparison: ExploreComparison.none,
    );
    AnalyticsBarChart bars(WidgetTester tester) =>
        tester.widget<AnalyticsBarChart>(find.byType(AnalyticsBarChart));
    final note = find.byKey(const Key('explore_bars_cut'));

    testWidgets('without a Top the largest are drawn, and it says so', (
      tester,
    ) async {
      await pump(tester, byLabel, labels(31));
      expect(bars(tester).values, [
        for (var v = 30; v > 30 - kMaxExploreBars; v--) v.toDouble(),
      ]);
      expect(bars(tester).others, isNull);
      expect(tester.widget<Text>(note).data, contains('más grandes de 31'));
    });

    testWidgets('with a Top or a sort the first rows are, in the order of the '
        'table', (tester) async {
      await pump(tester, byLabel.copyWith(top: 50), labels(31));
      expect(bars(tester).values.take(3), [0, 7, 14]);
      expect(bars(tester).values, hasLength(kMaxExploreBars));
      expect(tester.widget<Text>(note).data, contains('orden de la tabla'));
    });

    testWidgets('as many as fit are drawn largest first, with Otros', (
      tester,
    ) async {
      await pump(tester, byLabel, labels(kMaxExploreBars - 1));
      expect(bars(tester).values, [
        for (var v = kMaxExploreBars - 2; v >= 0; v--) v.toDouble(),
      ]);
      expect(bars(tester).others, 900);
      expect(note, findsNothing);
    });

    testWidgets('the comparison is drawn and told in the tooltip (#534)', (
      tester,
    ) async {
      await pump(
        tester,
        byLabel.copyWith(comparison: ExploreComparison.lastYear),
        labels(3),
      );
      final chart = bars(tester);
      expect(chart.comparison!.values, [5, 5, null]);
      expect(find.text('Periodo actual'), findsOneWidget);
      expect(find.text('Mismo periodo del año anterior'), findsOneWidget);
      expect(
        chart.tooltip(0),
        'Etiqueta 2: \$2.00\nMismo periodo del año anterior: \$5.00',
      );

      await pump(tester, byLabel, labels(3));
      expect(bars(tester).comparison, isNull);
    });
  });

  testWidgets('a line follows its dates whatever the sort (#516)', (
    tester,
  ) async {
    final dated = _dated();
    await pump(
      tester,
      _byDate(const [api.MeasureKey.netSales]),
      ExploreResult(
        asOf: dated.asOf,
        rows: [dated.rows[2], dated.rows[0]],
        totals: dated.totals,
      ),
    );
    final chart = tester.widget<AnalyticsLineChart>(
      find.byType(AnalyticsLineChart),
    );
    expect(chart.measures.single, [100, 102]);
    expect(chart.positions![1] - chart.positions![0], 2);
    expect(chart.xLabel(1), '2026-12-03');
  });
}
