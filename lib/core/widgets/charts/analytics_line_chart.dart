import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/charts/chart_legend_entry.dart';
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
    this.legend,
    this.positions,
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

  /// The lines' names, the measures' first and then the comparison's. With
  /// more than one line they show as a legend above (#598); `null` shows none.
  final List<String>? legend;

  /// Where each point sits on the date axis, ascending, in any unit: its day
  /// number, for one (mbe-ui#516). `null` spaces the points evenly.
  final List<double>? positions;

  final String Function(int index) xLabel;
  final String Function(double value) yLabel;
  final String Function(int index) tooltip;
  final String emptyText;
  final bool animate;

  double _x(int index) => positions?[index] ?? index.toDouble();

  LineChartBarData _line(
    ChartTheme chart,
    List<double?> values,
    Color color, [
    List<int>? dashArray,
  ]) {
    double? at(int i) => i < 0 || i >= values.length ? null : values[i];
    // A point with no neighbour has no line to show it (mbe-ui#532).
    final alone = {
      for (final (i, v) in values.indexed)
        if (v != null && at(i - 1) == null && at(i + 1) == null) _x(i),
    };
    return LineChartBarData(
      spots: [
        for (final (i, v) in values.indexed)
          v == null ? FlSpot.nullSpot : FlSpot(_x(i), v),
      ],
      color: color,
      barWidth: chart.lineWidth,
      dashArray: dashArray,
      dotData: alone.isEmpty
          ? const FlDotData(show: false)
          : FlDotData(
              checkToShowDot: (spot, _) => alone.contains(spot.x),
              getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                radius: chart.dotRadius,
                color: color,
                strokeWidth: 0,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chart = ChartTheme.of(context);
    final comparison = this.comparison;
    final lines = [
      for (final (i, values) in measures.indexed)
        _line(chart, values, chart.seriesColor(i)),
      if (comparison != null)
        _line(
          chart,
          comparison,
          chart.comparisonColor,
          chart.comparisonDashArray,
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
    var low = plotted.reduce(math.min);
    var high = plotted.reduce(math.max);
    if (low == high) {
      // One value has no range of its own: measure it from zero, with some
      // room beyond it.
      low = math.min(0, low * 1.2);
      high = high == 0 ? 1 : math.max(0, high * 1.2);
    }
    final valueAxisSize = math.max(
      chart.valueAxisSize,
      chart.axisLabelWidth(context, [yLabel(low), yLabel(high)]) +
          chart.spacing.xs,
    );
    final points = [
      ...measures.map((m) => m.length),
      comparison?.length ?? 0,
    ].reduce(math.max);
    final first = _x(0);
    final last = _x(points - 1);
    // A single point sits in the middle.
    final minX = last > first ? first : first - 1;
    final maxX = last > first ? last : last + 1;
    final xLabels = [for (var i = 0; i < points; i++) xLabel(i)];
    final plot = SizedBox(
      height: chart.plotHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final plotWidth = constraints.maxWidth - valueAxisSize;
          final lineChart = LineChart(
            LineChartData(
              lineBarsData: lines,
              minX: minX,
              maxX: maxX,
              minY: low,
              maxY: high,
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
                // The labels are placed below; this only leaves their room.
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: chart.categoryAxisSize,
                    getTitlesWidget: (_, _) => const SizedBox.shrink(),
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
                              tooltip(spot.spotIndex),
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
          return Stack(
            children: [
              Positioned.fill(child: lineChart),
              // The dates that fit, from the first one on: fl_chart also drew
              // the last one over its neighbour (mbe-ui#504).
              ..._dateLabels(
                context,
                chart,
                xLabels,
                width: constraints.maxWidth,
                center: (i) =>
                    valueAxisSize + (_x(i) - minX) / (maxX - minX) * plotWidth,
              ),
            ],
          );
        },
      ),
    );
    final legend = this.legend;
    if (legend == null || lines.length < 2) return plot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: chart.spacing.xs,
      children: [
        Wrap(
          spacing: chart.spacing.md,
          runSpacing: chart.spacing.xxs,
          children: [
            for (final (i, line) in lines.indexed)
              ChartLegendEntry(color: line.color!, label: legend[i]),
          ],
        ),
        plot,
      ],
    );
  }

  List<Widget> _dateLabels(
    BuildContext context,
    ChartTheme chart,
    List<String> labels, {
    required double width,
    required double Function(int index) center,
  }) {
    final placed = <Widget>[];
    var free = 0.0;
    for (final (i, label) in labels.indexed) {
      final x = center(i);
      if (label.isEmpty || x < free) continue;
      final size = chart.axisLabelWidth(context, [label]);
      // The first and last dates stay inside the chart.
      final left = math.max(0.0, math.min(x - size / 2, width - size));
      if (left < free) continue;
      placed.add(
        Positioned(
          left: left,
          bottom: 0,
          height: chart.categoryAxisSize,
          child: Center(
            child: Text(
              label,
              style: chart.axisLabelStyle,
              maxLines: 1,
              softWrap: false,
            ),
          ),
        ),
      );
      free = left + size + chart.spacing.sm;
    }
    return placed;
  }
}
