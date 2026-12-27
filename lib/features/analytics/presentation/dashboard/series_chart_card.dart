import 'package:data_table_2/data_table_2.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/charts/analytics_bar_chart.dart';
import 'package:mbe_ui/core/widgets/charts/analytics_donut_chart.dart';
import 'package:mbe_ui/core/widgets/charts/analytics_line_chart.dart';
import 'package:mbe_ui/core/widgets/charts/heatmap_chart.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart'
    show RowKey;
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_value_format.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/dashboard_providers.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A series' plot position. Only the chart's geometry reads it: every text
/// the chart shows is formatted from the server's string (FR-012).
double? plotValue(String? value) =>
    value == null ? null : Decimal.tryParse(value)?.toDouble();

/// One dashboard series in a card: its label, then the chart its `chart`
/// hint names (data-model §"What each chart kind reads"). A kind this app
/// doesn't know is shown as a table of its rows.
///
/// The charts format nothing; every axis, date and tooltip text is built
/// here with `formattersProvider` and passed to them as callbacks
/// (research R8, R10).
class SeriesChartCard extends ConsumerWidget {
  const SeriesChartCard({super.key, required this.series, this.onOpenExplore});

  final SeriesFigure series;

  /// "Abrir en Explorar" (#511); null leaves the action out.
  final VoidCallback? onOpenExplore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final l10n = AppLocalizations.of(context)!;
    final units = ref.watch(measureUnitsProvider).value ?? const {};
    final format = _SeriesFormat(
      fmt: ref.watch(formattersProvider),
      l10n: l10n,
      units: units,
    );
    return Card(
      key: Key('analytics_series_${series.key}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(spacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: spacing.sm,
          children: [_header(context, l10n), _chart(context, format)],
        ),
      ),
    );
  }

  /// The series' name and its action: an icon at compact width, where a text
  /// button would take a line of its own on every card.
  Widget _header(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final title = Text(
      seriesLabel(l10n, series.key),
      style: theme.textTheme.titleSmall,
    );
    final open = onOpenExplore;
    if (open == null) return title;
    final key = Key('analytics_series_explore_${series.key}');
    if (LayoutBreakpoints.isCompact(context)) {
      return Row(
        children: [
          Expanded(child: title),
          IconButton(
            key: key,
            onPressed: open,
            tooltip: l10n.analyticsOpenInExplore,
            icon: const Icon(Icons.query_stats),
          ),
        ],
      );
    }
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: theme.spacing.sm,
      children: [
        title,
        TextButton(
          key: key,
          onPressed: open,
          child: Text(l10n.analyticsOpenInExplore),
        ),
      ],
    );
  }

  Widget _chart(BuildContext context, _SeriesFormat format) {
    final data = series.data;
    final measure = data.measures.firstOrNull;
    if (measure == null) return _table(format);
    final l10n = format.l10n;
    return switch (series.chart) {
      ChartKind.line => _line(format, measure),
      ChartKind.bar => _bar(format, measure),
      ChartKind.donut => AnalyticsDonutChart(
        shares: [
          for (final row in data.rows) plotValue(row.share[measure]) ?? 0,
          if (data.others case final others?)
            plotValue(others.share[measure]) ?? 0,
        ],
        label: (i) {
          final row = i < data.rows.length ? data.rows[i] : data.others!;
          final name = i < data.rows.length
              ? format.rowLabel(row)
              : l10n.analyticsOthers;
          return '$name · ${format.fmt.display.percent(row.share[measure])}';
        },
        emptyText: l10n.analyticsNoData,
      ),
      ChartKind.heatmap => _heatmap(context, format, measure),
      ChartKind.unknown => _table(format),
    };
  }

  Widget _line(_SeriesFormat format, String first) {
    final data = series.data;
    final (rows, positions) = placeByDate(
      data.rows,
      (r) => r.keys.firstOrNull?.value,
    );
    final measures = data.measures.take(2).toList();
    final hasComparison = rows.any((r) => r.comparison != null);
    String x(int i) => i < rows.length ? format.rowDate(rows[i]) : '';
    return AnalyticsLineChart(
      measures: [
        for (final m in measures)
          [for (final r in rows) plotValue(r.values[m])],
      ],
      comparison: hasComparison
          ? [for (final r in rows) plotValue(r.comparison?[first])]
          : null,
      positions: positions,
      xLabel: x,
      // A tick is a position on the axis, not a server figure; it is shown
      // in the first measure's unit.
      yLabel: (v) => format.value(first, v.toString()),
      tooltip: (i) => [
        x(i),
        for (final m in measures) format.value(m, rows[i].values[m]),
      ].join('\n'),
      emptyText: format.l10n.analyticsNoData,
    );
  }

  Widget _bar(_SeriesFormat format, String measure) {
    final data = series.data;
    final rows = data.rows;
    if (!data.grouped) {
      return _measureBars(format);
    }
    final others = data.others;
    String name(int i) => i < rows.length
        ? format.rowLabel(rows[i])
        : format.l10n.analyticsOthers;
    String? raw(int i) =>
        i < rows.length ? rows[i].values[measure] : others?.values[measure];
    return AnalyticsBarChart(
      values: [for (final r in rows) plotValue(r.values[measure]) ?? 0],
      others: others == null ? null : plotValue(others.values[measure]) ?? 0,
      fullScale: barFullScale(measure),
      label: name,
      tooltip: (i) => '${name(i)}: ${format.value(measure, raw(i))}',
      emptyText: format.l10n.analyticsNoData,
    );
  }

  /// A series without a dimension ("Cobrado vs. vencido") has no rows: its
  /// figures are the totals, one bar per measure.
  Widget _measureBars(_SeriesFormat format) {
    final totals = series.data.totals.values;
    final measures = [
      for (final m in series.data.measures)
        if (plotValue(totals[m]) != null) m,
    ];
    String name(int i) => measureLabel(format.l10n, measures[i]);
    return AnalyticsBarChart(
      values: [for (final m in measures) plotValue(totals[m])!],
      label: name,
      tooltip: (i) =>
          '${name(i)}: ${format.value(measures[i], totals[measures[i]])}',
      emptyText: format.l10n.analyticsNoData,
    );
  }

  Widget _heatmap(BuildContext context, _SeriesFormat format, String measure) {
    // The server's weekday runs 1 (Monday) to 7; the chart's rows 0 to 6.
    final cells = <(int, int), SeriesRow>{};
    for (final row in series.data.rows) {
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
      emptyText: format.l10n.analyticsNoData,
      values: {
        for (final MapEntry(:key, :value) in cells.entries)
          key: ?plotValue(value.values[measure]),
      },
      weekdayLabels: [for (var d = 1; d <= 7; d++) narrow[d % 7]],
      hourLabels: [
        for (var h = 0; h < HeatmapChart.hours; h++)
          format.fmt.display.count(h),
      ],
      tooltip: (weekday, hour, _) {
        final row = cells[(weekday, hour)];
        if (row == null) return '';
        return '${format.rowLabel(row)}: ${format.value(measure, row.values[measure])}';
      },
    );
  }

  /// A kind this app can't draw: the rows' dimension labels and every
  /// measure.
  Widget _table(_SeriesFormat format) {
    final data = series.data;
    final dimensions = data.rows.firstOrNull?.keys ?? const <SeriesKey>[];
    return DataTableView<SeriesRow>(
      key: Key('analytics_series_table_${series.key}'),
      shrinkWrap: true,
      margin: EdgeInsets.zero,
      columns: [
        for (final (i, d) in dimensions.indexed)
          DataTableColumn<SeriesRow>.text(
            // simplified: no labels for dimensions yet, so the header is the
            // server's dimension key; add labels when Explorar (#238) does.
            label: d.dimension.name,
            size: ColumnSize.M,
            text: (r) => i < r.keys.length ? format.keyLabel(r.keys[i]) : '',
          ),
        for (final m in data.measures)
          DataTableColumn<SeriesRow>.fitted(
            label: kpiLabel(format.l10n, m),
            numeric: true,
            fitText: (r) => format.value(m, r.values[m]),
            cellBuilder: (context, r) =>
                Text(format.value(m, r.values[m]), softWrap: false),
          ),
      ],
      rows: data.rows,
    );
  }
}

/// A series' figures formatted by their measure's unit (research R10).
class _SeriesFormat {
  const _SeriesFormat({
    required this.fmt,
    required this.l10n,
    required this.units,
  });

  final AppFormatters fmt;
  final AppLocalizations l10n;
  final Map<String, MeasureUnit> units;

  String value(String measure, String? value) =>
      formatValue(fmt, l10n, units[measure] ?? MeasureUnit.unknown, value);

  /// A row's key as Explorar names it.
  String keyLabel(SeriesKey k) => rowKeyLabel(
    l10n,
    RowKey(dimension: k.dimension, value: k.value, label: k.label),
  );

  /// The row's keys' names joined with " / ".
  String rowLabel(SeriesRow row) => row.keys.map(keyLabel).join(' / ');

  /// A line's point: its date formatted, or the server's label when the
  /// first key isn't a date.
  String rowDate(SeriesRow row) {
    final key = row.keys.firstOrNull;
    if (key == null) return '';
    final date = key.dimension == api.DimensionKey.date
        ? parseIsoDate(key.value)
        : null;
    return date == null ? key.label : fmt.display.date(date);
  }
}
