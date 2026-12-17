import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/charts/analytics_line_chart.dart';
import 'package:mbe_ui/core/widgets/charts/chart_theme.dart';
import 'package:mbe_ui/core/widgets/charts/kpi_sparkline.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
    locale: const Locale('es', 'MX'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(child: SizedBox(width: 800, child: child)),
    ),
  );

  AnalyticsLineChart line({
    List<List<double?>> measures = const [
      [10, null, 30, 25],
    ],
    List<double?>? comparison,
  }) => AnalyticsLineChart(
    measures: measures,
    comparison: comparison,
    xLabel: (i) => 'dia$i',
    yLabel: (v) => 'eje${v.round()}',
    tooltip: (i) => 'punto $i',
    emptyText: 'Sin datos',
    animate: false,
  );

  LineChartData dataOf(WidgetTester tester) =>
      tester.widget<LineChart>(find.byType(LineChart)).data;

  group('AnalyticsLineChart', () {
    testWidgets('renders a line per measure', (tester) async {
      await tester.pumpWidget(
        host(
          line(
            measures: const [
              [1, 2, 3],
              [3, 2, 1],
            ],
          ),
        ),
      );

      expect(find.byType(LineChart), findsOneWidget);
      expect(dataOf(tester).lineBarsData, hasLength(2));
      expect(find.text('Sin datos'), findsNothing);
    });

    testWidgets('a null value leaves a gap', (tester) async {
      await tester.pumpWidget(host(line()));

      final spots = dataOf(tester).lineBarsData.single.spots;
      expect(spots, hasLength(4));
      expect(spots[1].isNull(), isTrue);
      expect(spots[2], const FlSpot(2, 30));
    });

    testWidgets('the comparison is a dashed line, present only when given', (
      tester,
    ) async {
      await tester.pumpWidget(host(line()));
      expect(dataOf(tester).lineBarsData, hasLength(1));
      expect(dataOf(tester).lineBarsData.single.dashArray, isNull);

      await tester.pumpWidget(host(line(comparison: const [8, 9, 20, 22])));
      final bars = dataOf(tester).lineBarsData;
      expect(bars, hasLength(2));
      expect(bars.first.dashArray, isNull);
      expect(bars.last.dashArray, isNotEmpty);
      expect(bars.last.spots.map((s) => s.y), [8, 9, 20, 22]);
    });

    testWidgets('axis text comes from the callbacks', (tester) async {
      await tester.pumpWidget(host(line()));

      expect(find.text('dia0'), findsOneWidget);
      expect(find.text('dia3'), findsOneWidget);
      expect(find.textContaining('eje'), findsWidgets);
    });

    testWidgets('the tooltip text comes from the callback, once per point', (
      tester,
    ) async {
      await tester.pumpWidget(host(line(comparison: const [8, 9, 20, 22])));

      final data = dataOf(tester);
      final touched = [
        for (final (i, bar) in data.lineBarsData.indexed)
          LineBarSpot(bar, i, bar.spots[2]),
      ];
      final items = data.lineTouchData.touchTooltipData.getTooltipItems(
        touched,
      );
      expect(items, hasLength(2));
      expect(items.first?.text, 'punto 2');
      expect(items.last, isNull);
    });

    testWidgets('animate: false settles with one pump', (tester) async {
      await tester.pumpWidget(host(line()));
      expect(
        tester.widget<LineChart>(find.byType(LineChart)).duration,
        Duration.zero,
      );

      await tester.pumpWidget(host(line(comparison: const [1, 2, 3, 4])));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('animates by default', (tester) async {
      await tester.pumpWidget(
        host(
          AnalyticsLineChart(
            measures: const [
              [1, 2],
            ],
            xLabel: (i) => '',
            yLabel: (v) => '',
            tooltip: (i) => '',
            emptyText: 'Sin datos',
          ),
        ),
      );
      expect(
        tester.widget<LineChart>(find.byType(LineChart)).duration,
        ChartTheme.duration(true),
      );
    });

    testWidgets('no value at all shows the empty text', (tester) async {
      await tester.pumpWidget(
        host(
          line(
            measures: const [
              [null, null],
            ],
          ),
        ),
      );

      expect(find.byType(LineChart), findsNothing);
      expect(find.text('Sin datos'), findsOneWidget);
    });
  });

  group('KpiSparkline', () {
    testWidgets('draws a bare line: no axes, grid, border or touch', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const KpiSparkline(values: [1, null, 3, 2], animate: false)),
      );

      final data = dataOf(tester);
      expect(data.titlesData.show, isFalse);
      expect(data.gridData.show, isFalse);
      expect(data.borderData.show, isFalse);
      expect(data.lineTouchData.enabled, isFalse);
      expect(data.lineBarsData.single.spots[1].isNull(), isTrue);
      expect(
        tester.widget<LineChart>(find.byType(LineChart)).duration,
        Duration.zero,
      );
    });

    testWidgets('with no value it draws nothing but keeps its height', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const KpiSparkline(values: [null, null], animate: false)),
      );

      expect(find.byType(LineChart), findsNothing);
      expect(tester.getSize(find.byType(KpiSparkline)).height, greaterThan(0));
    });
  });
}
