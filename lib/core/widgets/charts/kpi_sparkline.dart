import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/charts/chart_theme.dart';

/// A KPI's trend as a bare line under its figure: no axes, grid, border or
/// touch. A `null` value leaves a gap. With no value at all it draws
/// nothing but keeps its height, so tiles in a row stay level.
class KpiSparkline extends StatelessWidget {
  const KpiSparkline({
    super.key,
    required this.values,
    this.animate = ChartTheme.animateByDefault,
  });

  final List<double?> values;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final chart = ChartTheme.of(context);
    final spots = [
      for (final (i, v) in values.indexed)
        v == null ? FlSpot.nullSpot : FlSpot(i.toDouble(), v),
    ];
    final hasValue = spots.any((s) => s.isNotNull());
    return SizedBox(
      height: chart.sparklineHeight,
      width: double.infinity,
      child: !hasValue
          ? null
          : LineChart(
              LineChartData(
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    color: chart.seriesColor(0),
                    barWidth: chart.lineWidth,
                    dotData: const FlDotData(show: false),
                  ),
                ],
                titlesData: const FlTitlesData(show: false),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                lineTouchData: const LineTouchData(enabled: false),
                minX: 0,
                maxX: values.length > 1 ? values.length - 1 : 1,
              ),
              duration: ChartTheme.duration(animate),
            ),
    );
  }
}
