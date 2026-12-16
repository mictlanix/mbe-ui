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
class AnalyticsBarChart extends StatelessWidget {
  const AnalyticsBarChart({
    super.key,
    required this.values,
    this.others,
    required this.label,
    required this.tooltip,
    required this.emptyText,
    this.animate = ChartTheme.animateByDefault,
  });

  /// The ranked values, first at the top.
  final List<double> values;

  /// The rest, summed, drawn last. `null` draws no "Otros" bar.
  final double? others;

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
    return SizedBox(
      height: bars.length * (thickness + chart.spacing.sm),
      child: BarChart(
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
                    color: others != null && i == values.length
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
                reservedSize: chart.spacing.xxxl * 2,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: SizedBox(
                    width: chart.spacing.xxxl * 2 - chart.spacing.xs,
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
      ),
    );
  }
}
