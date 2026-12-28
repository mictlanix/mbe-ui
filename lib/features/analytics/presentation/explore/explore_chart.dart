import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/charts/analytics_bar_chart.dart';
import 'package:mbe_ui/core/widgets/charts/analytics_line_chart.dart';
import 'package:mbe_ui/core/widgets/charts/heatmap_chart.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_value_format.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/series_chart_card.dart'
    show plotValue;
import 'package:mbe_ui/features/analytics/presentation/explore/explore_table.dart'
    show exploreRowsInOrder, exploreShownMeasures;
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The most bars Explorar draws, about a screen of them (mbe-ui#525): enough
/// for the 24 hours of a day.
const kMaxExploreBars = 24;

/// The result's chart, picked from the definition's shape (research R6):
/// a line over dates, a bar ranking for one other dimension, or a weekday ×
/// hour heatmap. Any other shape, or no measure to draw, builds nothing.
///
/// The charts format nothing: every label and tooltip is built here from the
/// server's strings through `formattersProvider`; the parsed numbers only
/// place the marks.
class ExploreChart extends ConsumerWidget {
  const ExploreChart({
    super.key,
    required this.definition,
    required this.result,
    this.catalog,
  });

  final ExploreDefinition definition;
  final ExploreResult result;

  /// For the measures' units and fallback labels.
  final ExploreCatalog? catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final measures = exploreShownMeasures(definition, result, catalog);
    if (measures.isEmpty) return const SizedBox.shrink();
    final format = _Format(
      ref.watch(formattersProvider),
      AppLocalizations.of(context)!,
      catalog,
    );
    final chart = switch (definition.chartShape) {
      ChartShape.line => _line(format, measures),
      ChartShape.bar => _bar(context, format, measures.first),
      ChartShape.heatmap => _heatmap(context, format, measures.first),
      ChartShape.none => null,
    };
    if (chart == null) return const SizedBox.shrink();
    return KeyedSubtree(key: const Key('explore_chart'), child: chart);
  }

  Widget _line(_Format format, List<api.MeasureKey> measures) {
    final (rows, positions) = placeByDate(
      result.rows,
      (r) => r.keys.firstOrNull?.value,
    );
    final first = measures.first;
    final unit = format.unit(first);
    // simplified: the line chart draws at most two series, so only the first
    // two measures sharing the first one's unit are drawn; the table shows
    // every measure. Widen AnalyticsLineChart if users need more lines.
    final drawn = measures
        .where((m) => format.unit(m) == unit)
        .take(2)
        .toList();
    final firstWire = wireOf(first);
    final hasComparison =
        definition.comparison != ExploreComparison.none &&
        rows.any((r) => r.comparison != null);
    String x(int i) => i < rows.length ? format.rowLabel(rows[i]) : '';
    return AnalyticsLineChart(
      measures: [
        for (final m in drawn)
          [for (final r in rows) plotValue(r.values[wireOf(m)])],
      ],
      comparison: hasComparison
          ? [for (final r in rows) plotValue(r.comparison?[firstWire])]
          : null,
      legend: [
        for (final m in drawn) format.label(m),
        if (hasComparison)
          format.l10n.analyticsExploreColumnPart(
            format.label(first),
            format.previous(definition),
          ),
      ],
      positions: positions,
      xLabel: x,
      // A tick is a position on the axis, not a server figure; it is shown
      // in the first measure's unit.
      yLabel: (v) => format.value(first, v.toString()),
      tooltip: (i) => [
        x(i),
        for (final m in drawn)
          '${format.label(m)}: ${format.value(m, rows[i].values[wireOf(m)])}',
        if (hasComparison)
          '${format.l10n.analyticsExploreColumnPart(format.label(first), format.l10n.analyticsExploreColumnComparison)}'
              ': ${format.value(first, rows[i].comparison?[firstWire])}',
      ].join('\n'),
      emptyText: format.l10n.analyticsExploreEmptyResult,
    );
  }

  Widget _bar(BuildContext context, _Format format, api.MeasureKey measure) {
    final l10n = format.l10n;
    final wire = wireOf(measure);
    final all = exploreRowsInOrder(definition, result, measure);
    final cut = all.length > kMaxExploreBars;
    // The table's order: the user's, or the largest first (#601).
    final inTableOrder = definition.sort != null || definition.top != null;
    final rows = all.take(kMaxExploreBars).toList();
    // "Otros" sums what the Top left out, not what this chart does.
    final others = definition.showOthers && !cut ? result.others : null;
    ExploreRow row(int i) => i < rows.length ? rows[i] : others!;
    String name(int i) =>
        i < rows.length ? format.rowLabel(rows[i]) : l10n.analyticsOthers;
    final compared =
        definition.comparison != ExploreComparison.none &&
        rows.any((r) => r.comparison != null);
    final previous = format.previous(definition);
    final chart = AnalyticsBarChart(
      // A null figure draws no bar; its tooltip shows no value.
      values: [for (final r in rows) plotValue(r.values[wire]) ?? 0],
      others: others == null ? null : plotValue(others.values[wire]) ?? 0,
      comparison: compared
          ? (
              values: [for (final r in rows) plotValue(r.comparison?[wire])],
              others: plotValue(others?.comparison?[wire]),
              currentLabel: l10n.analyticsExploreBarCurrent,
              comparisonLabel: previous,
            )
          : null,
      fullScale: barFullScale(wire),
      label: name,
      tooltip: (i) => [
        '${name(i)}: ${format.value(measure, row(i).values[wire])}',
        if (compared)
          '$previous: ${format.value(measure, row(i).comparison?[wire])}',
      ].join('\n'),
      emptyText: l10n.analyticsExploreEmptyResult,
    );
    if (!cut) return chart;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: theme.spacing.xs,
      children: [
        chart,
        Text(
          inTableOrder
              ? l10n.analyticsExploreBarsFirst(rows.length, all.length)
              : l10n.analyticsExploreBarsLargest(rows.length, all.length),
          key: const Key('explore_bars_cut'),
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _heatmap(BuildContext context, _Format format, api.MeasureKey m) {
    final wire = wireOf(m);
    // The server's weekday runs 1 (Monday) to 7; the chart's rows 0 to 6.
    final cells = <(int, int), ExploreRow>{};
    for (final row in result.rows) {
      int? at(api.DimensionKey d) => int.tryParse(
        row.keys.where((k) => k.dimension == d).firstOrNull?.value ?? '',
      );
      final weekday = at(api.DimensionKey.weekday);
      final hour = at(api.DimensionKey.hour);
      if (weekday == null || weekday < 1 || weekday > 7) continue;
      if (hour == null || hour < 0 || hour > 23) continue;
      cells[(weekday - 1, hour)] = row;
    }
    // MaterialLocalizations' weekdays start on Sunday.
    final narrow = MaterialLocalizations.of(context).narrowWeekdays;
    return HeatmapChart(
      emptyText: format.l10n.analyticsExploreEmptyResult,
      values: {
        for (final MapEntry(:key, :value) in cells.entries)
          key: ?plotValue(value.values[wire]),
      },
      weekdayLabels: [for (var d = 1; d <= 7; d++) narrow[d % 7]],
      hourLabels: [
        for (var h = 0; h < HeatmapChart.hours; h++)
          format.fmt.display.count(h),
      ],
      tooltip: (weekday, hour, _) {
        final row = cells[(weekday, hour)];
        if (row == null) return '';
        return '${format.rowLabel(row)}: ${format.value(m, row.values[wire])}';
      },
    );
  }
}

class _Format {
  const _Format(this.fmt, this.l10n, this.catalog);

  final AppFormatters fmt;
  final AppLocalizations l10n;
  final ExploreCatalog? catalog;

  MeasureUnit unit(api.MeasureKey m) =>
      catalog?.measure(m)?.unit ?? MeasureUnit.unknown;

  String label(api.MeasureKey m) =>
      measureLabel(l10n, wireOf(m), catalog?.measure(m)?.fallbackLabel);

  String value(api.MeasureKey m, String? raw) =>
      formatValue(fmt, l10n, unit(m), raw);

  /// The comparison period's name.
  String previous(ExploreDefinition definition) =>
      definition.comparison == ExploreComparison.lastYear
      ? l10n.analyticsExploreBarLastYear
      : l10n.analyticsExploreBarPrevious;

  /// The row's keys as [rowKeyLabel] names them.
  String rowLabel(ExploreRow row) =>
      [for (final k in row.keys) rowKeyLabel(l10n, k)].join(' · ');
}
