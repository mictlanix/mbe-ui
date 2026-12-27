import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/charts/chart_theme.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';

/// A value per weekday and hour: 7 rows of 24 cells, each coloured from
/// `surfaceContainerHighest` (zero) to `primary` (the largest value). A
/// cell missing from [values] is left blank.
///
/// The chart formats nothing: [weekdayLabels] name the rows,
/// [hourLabels] the columns, and [tooltip] is a cell's tooltip, shown on
/// hover or long-press. When the 24 columns don't fit, the grid scrolls
/// sideways on its own, its weekday labels staying put.
class HeatmapChart extends StatefulWidget {
  const HeatmapChart({
    super.key,
    required this.values,
    required this.weekdayLabels,
    required this.hourLabels,
    required this.tooltip,
    required this.emptyText,
    this.animate = ChartTheme.animateByDefault,
  }) : assert(weekdayLabels.length == HeatmapChart.weekdays),
       assert(hourLabels.length == HeatmapChart.hours);

  static const weekdays = 7;
  static const hours = 24;

  /// Keyed by `(weekday, hour)`: weekday 0–6 is the row, top to bottom;
  /// hour 0–23 the column, from the start of the line.
  final Map<(int, int), double> values;

  final List<String> weekdayLabels;
  final List<String> hourLabels;

  final String Function(int weekday, int hour, double value) tooltip;

  /// Shown instead of an empty grid when there is no value.
  final String emptyText;

  /// Fades the cells in from the empty tone.
  final bool animate;

  @override
  State<HeatmapChart> createState() => _HeatmapChartState();
}

class _HeatmapChartState extends State<HeatmapChart> {
  (int, int)? _shown;

  void _show(Offset position, Size size) {
    final cell = HeatmapPainter.cellAt(
      position,
      size,
      Directionality.of(context),
    );
    final shown = cell != null && widget.values.containsKey(cell) ? cell : null;
    if (shown != _shown) setState(() => _shown = shown);
  }

  void _hide() {
    if (_shown != null) setState(() => _shown = null);
  }

  @override
  Widget build(BuildContext context) {
    final chart = ChartTheme.of(context);
    if (widget.values.isEmpty) {
      return SizedBox(
        height: chart.plotHeight,
        child: ListEmptyView(message: widget.emptyText),
      );
    }
    final direction = Directionality.of(context);
    final cellHeight = chart.spacing.lg;
    final minCellWidth = chart.spacing.lg;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final label in widget.weekdayLabels)
              SizedBox(
                height: cellHeight,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(label, style: chart.axisLabelStyle, maxLines: 1),
                ),
              ),
          ],
        ),
        SizedBox(width: chart.spacing.xs),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cellWidth = math.max(
                minCellWidth,
                constraints.maxWidth / HeatmapChart.hours,
              );
              final gridSize = Size(
                cellWidth * HeatmapChart.hours,
                cellHeight * HeatmapChart.weekdays,
              );
              final grid = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _grid(chart, gridSize, direction),
                  SizedBox(height: chart.spacing.xxs),
                  Row(
                    children: [
                      for (final label in widget.hourLabels)
                        SizedBox(
                          width: cellWidth,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                label,
                                style: chart.axisLabelStyle,
                                maxLines: 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              );
              if (gridSize.width <= constraints.maxWidth) return grid;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: grid,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _grid(ChartTheme chart, Size size, TextDirection direction) {
    final shown = _shown;
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          MouseRegion(
            onHover: (e) => _show(e.localPosition, size),
            onExit: (_) => _hide(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPressStart: (d) => _show(d.localPosition, size),
              onLongPressMoveUpdate: (d) => _show(d.localPosition, size),
              onLongPressEnd: (_) => _hide(),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: ChartTheme.duration(widget.animate),
                builder: (context, progress, _) => CustomPaint(
                  size: size,
                  painter: HeatmapPainter(
                    values: widget.values,
                    low: chart.scheme.surfaceContainerHighest,
                    high: chart.scheme.primary,
                    gap: chart.spacing.xxs / 2,
                    radius: chart.shapes.xs,
                    textDirection: direction,
                    progress: progress,
                  ),
                ),
              ),
            ),
          ),
          if (shown != null) _tooltip(chart, size, direction, shown),
        ],
      ),
    );
  }

  Widget _tooltip(
    ChartTheme chart,
    Size size,
    TextDirection direction,
    (int, int) cell,
  ) {
    final (weekday, hour) = cell;
    final rect = HeatmapPainter.cellRect(cell, size, direction);
    final gap = chart.spacing.xxs;
    // Toward the middle of the grid, so it stays inside it.
    final below = weekday < HeatmapChart.weekdays ~/ 2;
    final fromLeft = rect.center.dx < size.width / 2;
    return Positioned(
      left: fromLeft ? rect.left : null,
      right: fromLeft ? null : size.width - rect.right,
      top: below ? rect.bottom + gap : null,
      bottom: below ? null : size.height - rect.top + gap,
      child: IgnorePointer(
        child: Container(
          key: const Key('heatmap_tooltip'),
          constraints: BoxConstraints(maxWidth: chart.spacing.xxxl * 4),
          padding: EdgeInsets.symmetric(
            horizontal: chart.spacing.xs,
            vertical: chart.spacing.xxs,
          ),
          decoration: BoxDecoration(
            color: chart.tooltipColor,
            borderRadius: BorderRadius.circular(chart.shapes.xs),
          ),
          child: Text(
            widget.tooltip(weekday, hour, widget.values[cell]!),
            style: chart.tooltipStyle,
          ),
        ),
      ),
    );
  }
}

/// Paints a [HeatmapChart]'s cells: one rounded rectangle per value, its
/// colour lerped from [low] to [high] by the value's share of the largest,
/// and nothing where a cell has no value.
class HeatmapPainter extends CustomPainter {
  HeatmapPainter({
    required this.values,
    required this.low,
    required this.high,
    required this.gap,
    required this.radius,
    required this.textDirection,
    this.progress = 1,
  });

  final Map<(int, int), double> values;
  final Color low;
  final Color high;
  final double gap;
  final double radius;
  final TextDirection textDirection;

  /// How far the cells have faded in, 0 to 1.
  final double progress;

  /// The `(weekday, hour)` under [position] in a grid of [size], or `null`
  /// outside it. Hour 0 is at the start of the line.
  static (int, int)? cellAt(
    Offset position,
    Size size,
    TextDirection direction,
  ) {
    if (!(Offset.zero & size).contains(position)) return null;
    final row = (position.dy / (size.height / HeatmapChart.weekdays)).floor();
    var column = (position.dx / (size.width / HeatmapChart.hours)).floor();
    if (direction == TextDirection.rtl) {
      column = HeatmapChart.hours - 1 - column;
    }
    if (row < 0 || row >= HeatmapChart.weekdays) return null;
    if (column < 0 || column >= HeatmapChart.hours) return null;
    return (row, column);
  }

  /// [cell]'s whole slot in a grid of [size], gap included.
  static Rect cellRect((int, int) cell, Size size, TextDirection direction) {
    final (weekday, hour) = cell;
    final width = size.width / HeatmapChart.hours;
    final height = size.height / HeatmapChart.weekdays;
    final column = direction == TextDirection.rtl
        ? HeatmapChart.hours - 1 - hour
        : hour;
    return Rect.fromLTWH(column * width, weekday * height, width, height);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final largest = values.values.fold<double>(0, math.max);
    final paint = Paint();
    for (final MapEntry(key: cell, :value) in values.entries) {
      final (weekday, hour) = cell;
      if (weekday < 0 || weekday >= HeatmapChart.weekdays) continue;
      if (hour < 0 || hour >= HeatmapChart.hours) continue;
      final share = largest > 0 ? (value / largest).clamp(0.0, 1.0) : 0.0;
      paint.color = Color.lerp(low, high, share * progress)!;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          cellRect(cell, size, textDirection).deflate(gap / 2),
          Radius.circular(radius),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(HeatmapPainter oldDelegate) =>
      !mapEquals(values, oldDelegate.values) ||
      low != oldDelegate.low ||
      high != oldDelegate.high ||
      gap != oldDelegate.gap ||
      radius != oldDelegate.radius ||
      textDirection != oldDelegate.textDirection ||
      progress != oldDelegate.progress;
}
