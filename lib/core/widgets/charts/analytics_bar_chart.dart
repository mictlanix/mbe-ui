import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/charts/chart_theme.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';

/// A ranking as horizontal bars, top to bottom in the order given, then an
/// "Otros" bar for [others] when it is set, in the neutral tone.
///
/// The chart formats nothing: [label] names bar `i` and [tooltip] is its
/// tooltip, shown on hover or long-press; bar `values.length` is the
/// "Otros" bar. With no bar at all it shows [emptyText].
///
/// The bars in [faded] are drawn in the neutral tone, like "Otros", for a
/// caller that marks some figures apart (spec 090: provisional months). The
/// chart doesn't say what the tone means: the caller's legend does.
class AnalyticsBarChart extends StatelessWidget {
  const AnalyticsBarChart({
    super.key,
    required this.values,
    this.others,
    this.faded = const {},
    required this.label,
    required this.tooltip,
    required this.emptyText,
    this.animate = ChartTheme.animateByDefault,
  });

  /// The ranked values, first at the top.
  final List<double> values;

  /// The rest, summed, drawn last. `null` draws no "Otros" bar.
  final double? others;

  /// Indexes of the bars drawn in the neutral tone.
  final Set<int> faded;

  final String Function(int index) label;
  final String Function(int index) tooltip;
  final String emptyText;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final chart = ChartTheme.of(context);
    final others = this.others;
    final bars = [...values, ?others];
    if (bars.isEmpty) {
      return SizedBox(
        height: chart.plotHeight,
        child: ListEmptyView(message: emptyText),
      );
    }
    final thickness = chart.spacing.md;
    final labelsWidth = chart.axisLabelWidth(context, [
      for (var i = 0; i < bars.length; i++) label(i),
    ]);
    return SizedBox(
      height: bars.length * (thickness + chart.spacing.sm),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Room for the widest label, but never more than half the chart:
          // a longer name is cut, and its tooltip carries it whole.
          final labelWidth = math.min(
            math.max(labelsWidth, chart.spacing.xxxl * 2 - chart.spacing.xs),
            constraints.maxWidth / 2 - chart.spacing.xs,
          );
          return BarChart(
            BarChartData(
              // A quarter turn clockwise: the first bar is at the top and bars
              // grow toward the end of the line.
              rotationQuarterTurns: 1,
              alignment: BarChartAlignment.spaceAround,
              barGroups: [
                for (final (i, value) in bars.indexed)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: value,
                        width: thickness,
                        color:
                            (others != null && i == values.length) ||
                                faded.contains(i)
                            ? chart.othersColor
                            : chart.seriesColor(0),
                        borderRadius: BorderRadius.all(
                          Radius.circular(chart.shapes.xs),
                        ),
                      ),
                    ],
                  ),
              ],
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: const AxisTitles(),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: labelWidth + chart.spacing.xs,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      meta: meta,
                      child: SizedBox(
                        width: labelWidth,
                        child: Text(
                          label(value.round()),
                          style: chart.axisLabelStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => chart.tooltipColor,
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  maxContentWidth: chart.spacing.xxxl * 4,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                      BarTooltipItem(
                        tooltip(groupIndex),
                        chart.tooltipStyle,
                        textAlign: TextAlign.start,
                        textDirection: Directionality.of(context),
                      ),
                ),
              ),
            ),
            duration: ChartTheme.duration(animate),
          );
        },
      ),
    );
  }
}
