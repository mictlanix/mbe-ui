import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/charts/chart_theme.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';

/// Shares of a whole as a donut, one slice per share in the order given,
/// with a legend beside it (under it when narrow).
///
/// The chart formats nothing: the slices carry no text, and [label] is
/// slice `i`'s legend entry. With no share above zero it shows [emptyText].
class AnalyticsDonutChart extends StatelessWidget {
  const AnalyticsDonutChart({
    super.key,
    required this.shares,
    required this.label,
    required this.emptyText,
    this.animate = ChartTheme.animateByDefault,
  });

  final List<double> shares;
  final String Function(int index) label;
  final String emptyText;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final chart = ChartTheme.of(context);
    if (!shares.any((s) => s > 0)) {
      return SizedBox(
        height: chart.plotHeight,
        child: ListEmptyView(message: emptyText),
      );
    }
    final size = chart.plotHeight;
    final donut = SizedBox.square(
      dimension: size,
      child: PieChart(
        PieChartData(
          centerSpaceRadius: size / 4,
          sectionsSpace: chart.spacing.xxs / 2,
          pieTouchData: PieTouchData(enabled: false),
          sections: [
            for (final (i, share) in shares.indexed)
              PieChartSectionData(
                value: share,
                color: chart.seriesColor(i),
                radius: size / 4,
                showTitle: false,
                title: '',
              ),
          ],
        ),
        duration: ChartTheme.duration(animate),
      ),
    );
    final legend = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, _) in shares.indexed)
          Padding(
            padding: EdgeInsets.symmetric(vertical: chart.spacing.xxs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: chart.spacing.sm,
                  height: chart.spacing.sm,
                  decoration: BoxDecoration(
                    color: chart.seriesColor(i),
                    borderRadius: BorderRadius.circular(chart.shapes.xs),
                  ),
                ),
                SizedBox(width: chart.spacing.xs),
                Flexible(
                  child: Text(label(i), style: chart.textTheme.bodySmall),
                ),
              ],
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= size * 2) {
          return Row(
            children: [
              donut,
              SizedBox(width: chart.spacing.lg),
              Expanded(child: legend),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            donut,
            SizedBox(height: chart.spacing.md),
            Align(alignment: AlignmentDirectional.centerStart, child: legend),
          ],
        );
      },
    );
  }
}
