import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/charts/analytics_line_chart.dart';
import 'package:mbe_ui/core/widgets/charts/chart_legend_entry.dart';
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
    List<String>? legend,
  }) => AnalyticsLineChart(
    measures: measures,
    comparison: comparison,
    legend: legend,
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

    testWidgets('a legend names the lines when there is more than one (#598)', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(line(comparison: const [1, 2, 3, 4], legend: const ['A', 'B'])),
      );
      final colors = [
        for (final e in tester.widgetList<ChartLegendEntry>(
          find.byType(ChartLegendEntry),
        ))
          (e.label, e.color),
      ];
      final bars = dataOf(tester).lineBarsData;
      expect(colors, [('A', bars[0].color), ('B', bars[1].color)]);

      await tester.pumpWidget(host(line(legend: const ['A'])));
      expect(find.byType(ChartLegendEntry), findsNothing);
    });

    testWidgets('a null value leaves a gap', (tester) async {
      await tester.pumpWidget(host(line()));

      final spots = dataOf(tester).lineBarsData.single.spots;
      expect(spots, hasLength(4));
      expect(spots[1].isNull(), isTrue);
      expect(spots[2], const FlSpot(2, 30));
    });

    bool dotAt(LineChartBarData bar, int i) =>
        bar.dotData.show && bar.dotData.checkToShowDot(bar.spots[i], bar);

    testWidgets('one date shows its value and its comparison as dots (#532)', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          line(
            measures: const [
              [355965.4],
            ],
            comparison: const [200000],
          ),
        ),
      );
      var data = dataOf(tester);
      expect(data.lineBarsData, hasLength(2));
      expect(data.lineBarsData.every((b) => dotAt(b, 0)), isTrue);

      for (final v in [355965.4, 0.0, -20.0]) {
        await tester.pumpWidget(
          host(
            line(
              measures: [
                [v],
              ],
            ),
          ),
        );
        data = dataOf(tester);
        expect(dotAt(data.lineBarsData.single, 0), isTrue);
        // Inside the plotted range, in the middle.
        expect(data.minY, lessThanOrEqualTo(v));
        expect(data.maxY, greaterThanOrEqualTo(v));
        expect(data.maxY, greaterThan(data.minY));
        expect((data.minX + data.maxX) / 2, 0);
        expect(find.text('dia0'), findsOneWidget);
      }
    });

    testWidgets('only a point between two gaps gets a dot (#532)', (
      tester,
    ) async {
      await tester.pumpWidget(host(line()));
      final bar = dataOf(tester).lineBarsData.single;
      expect(
        [
          for (final i in [0, 2, 3]) dotAt(bar, i),
        ],
        [true, false, false],
      );

      await tester.pumpWidget(
        host(
          line(
            measures: const [
              [1, 2, 3],
            ],
          ),
        ),
      );
      expect(dataOf(tester).lineBarsData.single.dotData.show, isFalse);
    });

    testWidgets('points sit at their dates, and the tooltip is still theirs '
        '(#516)', (tester) async {
      await tester.pumpWidget(
        host(
          AnalyticsLineChart(
            measures: const [
              [10, 20, 30, 40],
            ],
            positions: const [5, 14, 15, 19],
            xLabel: (i) => 'dia$i',
            yLabel: (v) => '',
            tooltip: (i) => 'punto $i',
            emptyText: '',
            animate: false,
          ),
        ),
      );
      final data = dataOf(tester);
      final spots = data.lineBarsData.single.spots;
      expect(spots.map((s) => s.x), [5, 14, 15, 19]);
      expect((data.minX, data.maxX), (5, 19));
      final items = data.lineTouchData.touchTooltipData.getTooltipItems([
        LineBarSpot(data.lineBarsData.single, 0, spots[3]),
      ]);
      expect(items.single?.text, 'punto 3');
    });

    for (final (width, scale) in [
      (320.0, 1.0),
      (320.0, 1.3),
      (800.0, 1.0),
      (800.0, 1.3),
    ]) {
      testWidgets('date labels never overlap at $width px, text ×$scale '
          '(#504)', (tester) async {
        for (final n in [2, 7, 28, 31, 92]) {
          await tester.pumpWidget(
            MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: AnalyticsLineChart(
                      measures: [
                        [for (var i = 0; i < n; i++) i.toDouble()],
                      ],
                      xLabel: (i) => '2025-03-${'$i'.padLeft(2, '0')}',
                      yLabel: (v) => '\$${v.round()}',
                      tooltip: (i) => '',
                      emptyText: '',
                      animate: false,
                    ),
                  ),
                ),
              ),
            ),
          );
          final chart = tester.getRect(find.byType(AnalyticsLineChart));
          final rects = [
            for (final e in find.textContaining('2025-03-').evaluate())
              tester.getRect(find.byWidget(e.widget)),
          ]..sort((a, b) => a.left.compareTo(b.left));
          expect(rects, isNotEmpty);
          expect(rects.first.left, greaterThanOrEqualTo(chart.left));
          expect(rects.last.right, lessThanOrEqualTo(chart.right + 0.5));
          for (var i = 1; i < rects.length; i++) {
            expect(rects[i].left, greaterThan(rects[i - 1].right));
          }
        }
      });
    }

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
