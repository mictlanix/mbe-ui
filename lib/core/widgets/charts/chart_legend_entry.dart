import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/charts/chart_theme.dart';

/// A chart's legend entry: the series' colour and its name.
class ChartLegendEntry extends StatelessWidget {
  const ChartLegendEntry({super.key, required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final chart = ChartTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: chart.spacing.sm,
          height: chart.spacing.sm,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(chart.shapes.xs),
          ),
        ),
        SizedBox(width: chart.spacing.xs),
        Flexible(child: Text(label, style: chart.textTheme.bodySmall)),
      ],
    );
  }
}
