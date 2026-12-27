import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:mbe_ui/core/branding/chart_palette.dart';
import 'package:mbe_ui/core/design/design.dart';

/// The colours, sizes and text styles every analytics chart draws with,
/// resolved from the active theme: `ColorScheme` and [ChartPalette] for
/// colour, the spacing and shape tokens for size, the text theme for labels (constitution §V). No
/// chart picks a colour or a size of its own.
///
/// Charts format no text: every label and tooltip string is the caller's.
class ChartTheme {
  ChartTheme.of(BuildContext context) : this._(Theme.of(context));

  ChartTheme._(ThemeData theme)
    : scheme = theme.colorScheme,
      spacing = theme.spacing,
      shapes = theme.shapes,
      textTheme = theme.textTheme;

  final ColorScheme scheme;
  final Spacing spacing;
  final Shapes shapes;
  final TextTheme textTheme;

  /// Whether a chart animates its changes unless told otherwise. Tests and
  /// goldens pass `animate: false`.
  static const animateByDefault = true;

  /// How long a chart takes to animate a change: none when [animate] is off,
  /// so one `pump` settles it.
  static Duration duration(bool animate) =>
      animate ? Durations.short3 : Duration.zero;

  List<Color> get _palette => [
    scheme.primary,
    ...ChartPalette.of(scheme.brightness),
  ];

  /// The [index]th series' or slice's colour, the brand's primary first,
  /// repeating past the palette.
  Color seriesColor(int index) => _palette[index % _palette.length];

  /// The comparison line: the first series' measure for the previous
  /// period, dashed in the neutral tone.
  Color get comparisonColor => scheme.outline;

  /// The "Otros" bar, the rest of a ranking, in the neutral tone.
  Color get othersColor => scheme.outline;

  /// The comparison line's dash: a dash, then a gap.
  List<int> get comparisonDashArray => [
    spacing.xs.round(),
    spacing.xxs.round(),
  ];

  /// A line's stroke width.
  double get lineWidth => spacing.xxs / 2;

  /// The dot of a point no line reaches.
  double get dotRadius => spacing.xxs;

  Color get gridColor => scheme.outlineVariant;

  /// A grid line: a hairline, as a divider.
  double get gridLineWidth => 1;

  TextStyle? get axisLabelStyle =>
      textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant);

  /// The width the widest of [labels] takes in [axisLabelStyle] at the
  /// current text size, rounded up, so an axis can reserve room for it
  /// rather than cut it (constitution §V).
  double axisLabelWidth(BuildContext context, Iterable<String> labels) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    var widest = 0.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: axisLabelStyle),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    return widest.ceilToDouble();
  }

  Color get tooltipColor => scheme.inverseSurface;

  TextStyle get tooltipStyle => (textTheme.bodySmall ?? const TextStyle())
      .copyWith(color: scheme.onInverseSurface);

  /// The height of a line chart's or a donut's plot.
  double get plotHeight => spacing.xxxl * 3;

  /// The least room left beside the plot for the value axis' labels.
  double get valueAxisSize => spacing.xxxl;

  /// Room left under the plot for the category axis' labels.
  double get categoryAxisSize => spacing.xl;

  /// A sparkline's height in a KPI tile.
  double get sparklineHeight => spacing.xl;
}
