import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/charts/chart_legend_entry.dart';
import 'package:mbe_ui/core/widgets/charts/chart_theme.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';

/// The bars of the comparison period (mbe-ui#534): one value per bar, null
/// where there is none, [others] for the "Otros" bar, and the two periods'
/// names for the legend.
typedef BarComparison = ({
  List<double?> values,
  double? others,
  String currentLabel,
  String comparisonLabel,
});

/// A ranking as horizontal bars, top to bottom in the order given, then an
/// "Otros" bar for [others] when it is set, in the neutral tone.
///
/// The chart formats nothing: [label] names bar `i` and [tooltip] is its
/// tooltip, shown on hover or long-press anywhere on the bar's row; bar
/// `values.length` is the "Otros" bar. With no bar at all it shows
/// [emptyText].
///
/// With a [comparison], each bar has a thinner one under it for the other
/// period, and a legend above tells them apart.
///
/// The bars in [faded] are drawn in the neutral tone, like "Otros", for a
/// caller that marks some figures apart (spec 090: provisional months). The
/// chart doesn't say what the tone means: the caller's legend does.
class AnalyticsBarChart extends StatefulWidget {
  const AnalyticsBarChart({
    super.key,
    required this.values,
    this.others,
    this.comparison,
    this.fullScale,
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

  /// The same bars over the comparison period; null draws none.
  final BarComparison? comparison;

  /// The value that fills the chart, for a share of a whole: 1 for 100 %
  /// (mbe-ui#519). A larger value still fits. Null scales the bars to the
  /// largest one.
  final double? fullScale;

  /// Indexes of the bars drawn in the neutral tone.
  final Set<int> faded;

  final String Function(int index) label;
  final String Function(int index) tooltip;
  final String emptyText;
  final bool animate;

  @override
  State<AnalyticsBarChart> createState() => _AnalyticsBarChartState();
}

class _AnalyticsBarChartState extends State<AnalyticsBarChart> {
  final _tooltip = OverlayPortalController();

  /// The bar whose tooltip is shown.
  int? _touched;

  void _touch(int? index) {
    if (index == _touched) return;
    setState(() => _touched = index);
    index == null ? _tooltip.hide() : _tooltip.show();
  }

  /// The page's scroll position. The tooltip is drawn over the page, so it
  /// would stay there while its bar scrolls away (#602).
  ScrollPosition? _scroll;

  void _hide() => _touch(null);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll == _scroll) return;
    _scroll?.removeListener(_hide);
    _scroll = scroll?..addListener(_hide);
  }

  @override
  void dispose() {
    _scroll?.removeListener(_hide);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chart = ChartTheme.of(context);
    final others = widget.others;
    final bars = [...widget.values, ?others];
    if (bars.isEmpty) {
      return SizedBox(
        height: chart.plotHeight,
        child: ListEmptyView(message: widget.emptyText),
      );
    }
    final comparison = widget.comparison;
    final compared = comparison == null
        ? null
        : [...comparison.values, if (others != null) comparison.others];
    final thickness = chart.spacing.md;
    final gap = chart.spacing.xxs / 2;
    final rowHeight =
        thickness +
        (compared == null ? 0 : gap + thickness / 2) +
        chart.spacing.sm;
    final labelsWidth = chart.axisLabelWidth(context, [
      for (var i = 0; i < bars.length; i++) widget.label(i),
    ]);
    // The scale always includes zero, where the bars start.
    final plotted = [0.0, ?widget.fullScale, ...bars, ...?compared?.nonNulls];
    final low = plotted.reduce(math.min);
    final high = plotted.reduce(math.max);
    final range = high > low ? high - low : 1.0;

    final plot = SizedBox(
      height: bars.length * rowHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Room for the widest label, but never more than half the chart:
          // a longer name is cut, and its tooltip carries it whole.
          final labelWidth = math.min(
            math.max(labelsWidth, chart.spacing.xxxl * 2 - chart.spacing.xs),
            constraints.maxWidth / 2 - chart.spacing.xs,
          );
          final plotStart = labelWidth + chart.spacing.xs;
          final perUnit = (constraints.maxWidth - plotStart) / range;

          BarChartRodData rod(double value, double width, Color color) =>
              BarChartRodData(
                toY: value,
                width: width,
                color: color,
                // fl_chart draws a bar at least as long as its two corners,
                // which made every small value look the same (mbe-ui#525).
                borderRadius: BorderRadius.circular(
                  math.min(chart.shapes.xs, value.abs() * perUnit / 2),
                ),
              );

          final barChart = BarChart(
            BarChartData(
              // A quarter turn clockwise: the first bar is at the top and bars
              // grow toward the end of the line.
              rotationQuarterTurns: 1,
              alignment: BarChartAlignment.spaceAround,
              minY: low,
              maxY: low + range,
              barGroups: [
                for (final (i, value) in bars.indexed)
                  BarChartGroupData(
                    x: i,
                    barsSpace: gap,
                    barRods: [
                      rod(
                        value,
                        thickness,
                        i == widget.values.length || widget.faded.contains(i)
                            ? chart.othersColor
                            : chart.seriesColor(0),
                      ),
                      if (compared != null)
                        rod(
                          compared[i] ?? 0,
                          thickness / 2,
                          chart.comparisonColor,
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
                    reservedSize: plotStart,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      meta: meta,
                      child: SizedBox(
                        width: labelWidth,
                        child: Text(
                          widget.label(value.round()),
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
              // fl_chart places a turned chart's tooltip rows away from its
              // bar (mbe-ui#529), so this widget draws its own.
              barTouchData: const BarTouchData(enabled: false),
            ),
            duration: ChartTheme.duration(widget.animate),
          );

          int rowAt(Offset position) =>
              (position.dy ~/ rowHeight).clamp(0, bars.length - 1);
          return OverlayPortal.overlayChildLayoutBuilder(
            controller: _tooltip,
            overlayChildBuilder: (context, info) {
              final i = _touched;
              if (i == null || i >= bars.length) return const SizedBox.shrink();
              final end = math.max(0.0, math.max(bars[i], compared?[i] ?? 0));
              Offset place(double x) => MatrixUtils.transformPoint(
                info.childPaintTransform,
                Offset(x, (i + 0.5) * rowHeight),
              );
              return IgnorePointer(
                child: CustomSingleChildLayout(
                  delegate: _TooltipLayout(
                    barEnd: place(plotStart + (end - low) * perUnit),
                    chartStart: place(0).dx,
                    chartEnd: place(constraints.maxWidth).dx,
                    gap: chart.spacing.xs,
                    maxWidth: chart.spacing.xxxl * 4,
                  ),
                  child: DecoratedBox(
                    key: const Key('bar_chart_tooltip'),
                    decoration: BoxDecoration(
                      color: chart.tooltipColor,
                      borderRadius: BorderRadius.circular(chart.shapes.xs),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(chart.spacing.xs),
                      child: Text(widget.tooltip(i), style: chart.tooltipStyle),
                    ),
                  ),
                ),
              );
            },
            child: MouseRegion(
              onHover: (e) => _touch(rowAt(e.localPosition)),
              onExit: (_) => _touch(null),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onLongPressStart: (d) => _touch(rowAt(d.localPosition)),
                onLongPressMoveUpdate: (d) => _touch(rowAt(d.localPosition)),
                onLongPressEnd: (_) => _touch(null),
                onLongPressCancel: () => _touch(null),
                child: barChart,
              ),
            ),
          );
        },
      ),
    );
    if (comparison == null) return plot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: chart.spacing.xs,
      children: [
        Wrap(
          spacing: chart.spacing.md,
          runSpacing: chart.spacing.xxs,
          children: [
            ChartLegendEntry(
              color: chart.seriesColor(0),
              label: comparison.currentLabel,
            ),
            ChartLegendEntry(
              color: chart.comparisonColor,
              label: comparison.comparisonLabel,
            ),
          ],
        ),
        plot,
      ],
    );
  }
}

/// Puts the tooltip right after the end of its bar, level with it, or as far
/// toward the end of the chart as it fits.
class _TooltipLayout extends SingleChildLayoutDelegate {
  const _TooltipLayout({
    required this.barEnd,
    required this.chartStart,
    required this.chartEnd,
    required this.gap,
    required this.maxWidth,
  });

  final Offset barEnd;
  final double chartStart;
  final double chartEnd;
  final double gap;
  final double maxWidth;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: math.min(maxWidth, chartEnd - chartStart),
        maxHeight: constraints.maxHeight,
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    math.max(chartStart, math.min(barEnd.dx + gap, chartEnd - childSize.width)),
    (barEnd.dy - childSize.height / 2).clamp(
      0,
      math.max(0, size.height - childSize.height),
    ),
  );

  @override
  bool shouldRelayout(_TooltipLayout old) =>
      old.barEnd != barEnd ||
      old.chartStart != chartStart ||
      old.chartEnd != chartEnd ||
      old.gap != gap ||
      old.maxWidth != maxWidth;
}
