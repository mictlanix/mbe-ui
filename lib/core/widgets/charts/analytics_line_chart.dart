import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/charts/chart_theme.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';

/// A series over time: up to two measures sharing one value axis, plus the
/// first measure's comparison as a dashed line. Point `i` of every list is
/// the same date. A `null` value leaves a gap in its line.
///
/// The chart formats nothing: [xLabel] names point `i` on the date axis,
/// [yLabel] a value-axis tick, and [tooltip] the whole tooltip for point
/// `i`, shown on hover or long-press. With no value at all it shows
/// [emptyText].
class AnalyticsLineChart extends StatelessWidget {
  const AnalyticsLineChart({
    super.key,
    required this.measures,
    this.comparison,
    required this.xLabel,
    required this.yLabel,
    required this.tooltip,
    required this.emptyText,
    this.animate = ChartTheme.animateByDefault,
  }) : assert(
         measures.length >= 1 && measures.length <= 2,
         'one or two measures',
       );

  /// One or two measures, drawn in the first and second series colours.
  final List<List<double?>> measures;

  /// The first measure over the comparison period, dashed. `null` draws no
  /// comparison line.
  final List<double?>? comparison;

  final String Function(int index) xLabel;
  final String Function(double value) yLabel;
  final String Function(int index) tooltip;
  final String emptyText;
  final bool animate;

  static List<FlSpot> _spots(List<double?> values) => [
    for (final (i, v) in values.indexed)
      v == null ? FlSpot.nullSpot : FlSpot(i.toDouble(), v),
  ];

  @override
  Widget build(BuildContext context) {
    final chart = ChartTheme.of(context);
    final comparison = this.comparison;
    final lines = [
      for (final (i, values) in measures.indexed)
        LineChartBarData(
          spots: _spots(values),
          color: chart.seriesColor(i),
          barWidth: chart.lineWidth,
          dotData: const FlDotData(show: false),
        ),
      if (comparison != null)
        LineChartBarData(
          spots: _spots(comparison),
          color: chart.comparisonColor,
          barWidth: chart.lineWidth,
          dashArray: chart.comparisonDashArray,
          dotData: const FlDotData(show: false),
        ),
    ];
    final hasValue = lines.any((l) => l.spots.any((s) => s.isNotNull()));
    if (!hasValue) {
      return SizedBox(
        height: chart.plotHeight,
        child: ListEmptyView(message: emptyText),
      );
    }
    // The value axis is as wide as its widest tick: the ticks lie between
    // the lowest and the highest value, and those two are the longest.
    final plotted = [
      for (final l in lines)
        for (final s in l.spots)
          if (s.isNotNull()) s.y,
    ];
    final valueAxisSize = math.max(
      chart.valueAxisSize,
      chart.axisLabelWidth(context, [
            yLabel(plotted.reduce(math.min)),
            yLabel(plotted.reduce(math.max)),
          ]) +
          chart.spacing.xs,
    );
    final points = [
      ...measures.map((m) => m.length),
      comparison?.length ?? 0,
    ].reduce(math.max);
    return SizedBox(
      height: chart.plotHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // As many date labels as fit side by side, each a whole number of
          // points apart.
          final labelWidth = chart.spacing.xxxl + chart.spacing.lg;
          final fit = math.max(1, (constraints.maxWidth / labelWidth).floor());
          final every = math.max(1, (points / fit).ceil());
          return LineChart(
            LineChartData(
              lineBarsData: lines,
              minX: 0,
              maxX: points > 1 ? (points - 1).toDouble() : 1,
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: valueAxisSize,
                    // Only the even ticks: the bounds would crowd them.
                    minIncluded: false,
                    maxIncluded: false,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(
                        yLabel(value),
                        style: chart.axisLabelStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: chart.categoryAxisSize,
                    interval: every.toDouble(),
                    getTitlesWidget: (value, meta) {
                      final index = value.round();
                      if (value != index.toDouble() ||
                          index < 0 ||
                          index >= points) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        // The first and last dates stay inside the chart.
                        fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                        child: Text(
                          xLabel(index),
                          style: chart.axisLabelStyle,
                          maxLines: 1,
                        ),
                      );
                    },
                  ),
                ),
              ),
              gridData: FlGridData(
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: chart.gridColor,
                  strokeWidth: chart.gridLineWidth,
                ),
              ),
              borderData: FlBorderData(show: false),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => chart.tooltipColor,
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  maxContentWidth: chart.spacing.xxxl * 4,
                  getTooltipItems: (spots) => [
                    // One tooltip for the point, whichever lines it touched.
                    for (final (i, spot) in spots.indexed)
                      i == 0
                          ? LineTooltipItem(
                              tooltip(spot.x.round()),
                              chart.tooltipStyle,
                              textAlign: TextAlign.start,
                              textDirection: Directionality.of(context),
                            )
                          : null,
                  ],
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
