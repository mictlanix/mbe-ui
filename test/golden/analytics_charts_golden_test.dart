import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/charts/analytics_bar_chart.dart';
import 'package:mbe_ui/core/widgets/charts/analytics_donut_chart.dart';
import 'package:mbe_ui/core/widgets/charts/analytics_line_chart.dart';
import 'package:mbe_ui/core/widgets/charts/heatmap_chart.dart';
import 'package:mbe_ui/core/widgets/charts/kpi_sparkline.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';

import 'golden_harness.dart';

/// Spec 085 T021 — the analytics charts and the KPI tile with a change,
/// a sparkline and the alert tone, drawn with `animate: false` and fixed
/// data so every frame is final.
void main() {
  setUpAll(loadGoldenFonts);

  Widget padded(Widget child) =>
      Padding(padding: const EdgeInsets.all(16), child: child);

  testWidgets('analytics line chart with comparison', (tester) async {
    const days = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
    await expectGoldenMatrix(
      tester,
      'analytics_line_chart',
      (_, _) => padded(
        AnalyticsLineChart(
          measures: const [
            [1200, 1800, 1500, 2200, 2600, 3100, 2400],
          ],
          comparison: const [1000, 1400, 1700, 1600, 2100, 2500, null],
          xLabel: (i) => days[i],
          yLabel: (v) => '\$${v.round()}',
          tooltip: (i) => 'Día ${days[i]}',
          emptyText: 'Sin datos',
          animate: false,
        ),
      ),
    );
  });

  testWidgets('analytics bar chart with Otros', (tester) async {
    const names = ['Cemento', 'Varilla', 'Block', 'Arena', 'Otros'];
    await expectGoldenMatrix(
      tester,
      'analytics_bar_chart',
      (_, _) => padded(
        AnalyticsBarChart(
          values: const [5400, 3900, 2600, 1200],
          others: 1800,
          label: (i) => names[i],
          tooltip: (i) => '${names[i]}: ventas',
          emptyText: 'Sin datos',
          animate: false,
        ),
      ),
    );
  });

  testWidgets('analytics donut chart', (tester) async {
    const names = ['Efectivo', 'Tarjeta', 'Transferencia'];
    await expectGoldenMatrix(
      tester,
      'analytics_donut_chart',
      (_, _) => padded(
        AnalyticsDonutChart(
          shares: const [0.55, 0.3, 0.15],
          label: (i) => names[i],
          emptyText: 'Sin datos',
          animate: false,
        ),
      ),
    );
  });

  testWidgets('heatmap chart', (tester) async {
    await expectGoldenMatrix(
      tester,
      'heatmap_chart',
      (_, _) => padded(
        HeatmapChart(
          values: {
            for (var weekday = 0; weekday < 7; weekday++)
              for (var hour = 8; hour < 20; hour++)
                (weekday, hour): ((weekday + 1) * (hour - 7) % 13).toDouble(),
          },
          weekdayLabels: const ['L', 'M', 'X', 'J', 'V', 'S', 'D'],
          hourLabels: [for (var h = 0; h < 24; h++) '$h'],
          emptyText: '',
          tooltip: (weekday, hour, value) => '$weekday $hour: $value',
          animate: false,
        ),
      ),
    );
  });

  testWidgets('kpi sparkline', (tester) async {
    await expectGoldenMatrix(
      tester,
      'kpi_sparkline',
      (_, _) => padded(
        const SizedBox(
          width: 160,
          child: KpiSparkline(values: [3, 5, 4, null, 6, 8, 7], animate: false),
        ),
      ),
    );
  });

  testWidgets('kpi tile with change, sparkline and alert', (tester) async {
    await expectGoldenMatrix(
      tester,
      'kpi_tile_change_sparkline_alert',
      (_, _) => padded(
        const KpiTileRow(
          tiles: [
            KpiTile(
              icon: Icons.account_balance_wallet_outlined,
              value: r'$12,345.00',
              label: 'Ventas',
              alert: 'Por encima del límite',
              change: KpiChange(
                text: '12.5%',
                direction: KpiChangeDirection.up,
                trend: KpiTrend.higherIsBetter,
              ),
              sparkline: KpiSparkline(
                values: [3, 5, 4, 6, 8, 7],
                animate: false,
              ),
            ),
          ],
        ),
      ),
    );
  });
}
