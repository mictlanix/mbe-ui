import 'dart:math' as math;

import 'package:data_table_2/data_table_2.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/record_link.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/domain/measure_detail.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_value_format.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Received rows per table page (research R7).
const kExploreTablePageSize = 50;

/// The measures the table and chart show, in the definition's order: the
/// chosen ones, without the hidden ones the request adds (FR-013) and
/// without any the server sent in no row, not in Otros and not in the totals
/// (cost without the privilege, FR-014).
List<api.MeasureKey> exploreShownMeasures(
  ExploreDefinition definition,
  ExploreResult result,
  ExploreCatalog? catalog,
) {
  final hidden = definition.hiddenMeasures(catalog);
  final sent = [...result.rows, ?result.others, result.totals];
  return [
    for (final m in definition.measures)
      if (!hidden.contains(m) &&
          sent.any((r) => r.values.containsKey(wireOf(m))))
        m,
  ];
}

/// The groupings whose values have an order of their own.
final _orderedDimensions = {
  api.DimensionKey.date,
  api.DimensionKey.weekday,
  api.DimensionKey.hour,
  api.DimensionKey.agingBucket,
  api.DimensionKey.dueBucket,
};

/// [result]'s rows as the table and the bars show them (#601): largest
/// [measure] first when the user chose neither an order nor a Top. A grouping
/// with an order of its own keeps it, and so do two or more groupings, whose
/// rows the server keeps together (each customer's ranges, for one). A row
/// without the figure goes last; equal ones keep the server's order.
List<ExploreRow> exploreRowsInOrder(
  ExploreDefinition definition,
  ExploreResult result,
  api.MeasureKey measure,
) {
  if (definition.sort != null ||
      definition.top != null ||
      definition.dimensions.length != 1 ||
      _orderedDimensions.contains(definition.dimensions.single)) {
    return result.rows;
  }
  Decimal? figure(ExploreRow r) =>
      Decimal.tryParse(r.values[wireOf(measure)] ?? '');
  final rows = [for (final (i, r) in result.rows.indexed) (figure(r), i, r)];
  rows.sort(
    (a, b) => switch ((a.$1, b.$1)) {
      (final x?, final y?) when x != y => y.compareTo(x),
      (null, _?) => 1,
      (_?, null) => -1,
      _ => a.$2.compareTo(b.$2),
    },
  );
  return [for (final (_, _, r) in rows) r];
}

/// What a table row is: a received row, the Otros row or the Total row.
enum ExploreRowKind { regular, others, total }

/// A row of the result table. Only [ExploreRowKind.regular] rows can ever be
/// tap targets; Otros and Total never are.
@immutable
class ExploreTableRow {
  const ExploreTableRow.regular(int this.index, this.row)
    : kind = ExploreRowKind.regular;
  const ExploreTableRow.others(this.row)
    : kind = ExploreRowKind.others,
      index = null;
  const ExploreTableRow.total(this.row)
    : kind = ExploreRowKind.total,
      index = null;

  final ExploreRowKind kind;

  /// The row's position in [exploreRowsInOrder]; null for Otros and Total.
  final int? index;
  final ExploreRow row;

  bool get isSummary => kind != ExploreRowKind.regular;

  /// The `<row>` of the cell keys `explore_cell_<row>_<measure>`: the index,
  /// or `others` / `total`.
  String get keyId => index?.toString() ?? kind.name;

  @override
  bool operator ==(Object other) =>
      other is ExploreTableRow &&
      other.kind == kind &&
      other.index == index &&
      other.row == row;

  @override
  int get hashCode => Object.hash(kind, index, row);
}

/// The key of a measure's value cell.
Key exploreCellKey(ExploreTableRow row, api.MeasureKey measure) =>
    Key('explore_cell_${row.keyId}_${wireOf(measure)}');

/// The result as a table (research R7): one column per dimension, then per
/// measure its value, its share when the server sent one, and its comparison
/// and change when a comparison is chosen. The received rows are paged 50 at
/// a time; the bold Total row shows on every page and Otros on the last.
/// Every figure is the server's, formatted by its unit, never recomputed.
///
/// A measure cell with a [cellTarget] pushes its drill-down; the whole row
/// does when its [rowTarget] is set (FR-015, clarification Q3). The cell's
/// own [InkWell] sits inside the row's, so it wins the tap and the row never
/// also fires.
class ExploreTable extends ConsumerStatefulWidget {
  const ExploreTable({
    super.key,
    required this.definition,
    required this.result,
    this.catalog,
  });

  final ExploreDefinition definition;
  final ExploreResult result;

  /// For the measures' units and fallback labels; a measure it lacks
  /// formats as a quantity.
  final ExploreCatalog? catalog;

  @override
  ConsumerState<ExploreTable> createState() => _ExploreTableState();
}

class _ExploreTableState extends ConsumerState<ExploreTable> {
  int _page = 0;

  @override
  void didUpdateWidget(ExploreTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result != widget.result) _page = 0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final definition = widget.definition;
    final result = widget.result;
    final catalog = widget.catalog;
    final cells = _Cells(ref.watch(formattersProvider), l10n);
    final access = ref.watch(accessControlProvider);
    final today = ref.watch(analyticsTodayProvider);
    void open(DetailQuery q) =>
        context.push(q.toUri(analyticsDetailPath).toString());
    final customerLinks = canOpenCustomer360(access);
    final grain = result.effectiveGrain;
    final measures = exploreShownMeasures(definition, result, catalog);
    final rows = measures.isEmpty
        ? result.rows
        : exploreRowsInOrder(definition, result, measures.first);
    DetailQuery? cellQuery(ExploreTableRow r, api.MeasureKey m) => r.isSummary
        ? null
        : cellTarget(r.row, m, definition, access, today: today, grain: grain);
    final rowQueries = [
      for (final r in rows)
        rowTarget(r, definition, access, today: today, grain: grain),
    ];
    DetailQuery? rowQuery(ExploreTableRow r) =>
        r.isSummary ? null : rowQueries[r.index!];

    // Otros is paged as the last received row, so it always lands on the
    // last page.
    final others = result.others;
    final stream = [
      for (final (i, r) in rows.indexed) ExploreTableRow.regular(i, r),
      if (definition.showOthers && others != null)
        ExploreTableRow.others(others),
    ];
    final total = ExploreTableRow.total(result.totals);
    // simplified: the whole result is held and paged on the client (the
    // server does not page a query), so a page size of 50 received rows plus
    // Total; when results grow past what fits in memory, ask mbe-api to page.
    final paged = stream.length > kExploreTablePageSize;
    final pageCount = (stream.length / kExploreTablePageSize).ceil();
    final page = paged ? _page.clamp(0, pageCount - 1) : 0;
    final start = page * kExploreTablePageSize;
    final pageRows = stream.sublist(
      start,
      paged
          ? (start + kExploreTablePageSize).clamp(0, stream.length)
          : stream.length,
    );
    final shown = [...pageRows, total];

    final everyRow = [...stream, total];
    final withComparison = definition.comparison != ExploreComparison.none;
    final cellStyle =
        theme.dataTableTheme.dataTextStyle ?? theme.textTheme.bodyMedium;
    final boldCell = cellStyle?.copyWith(fontWeight: FontWeight.bold);

    Widget bold(ExploreTableRow r, Widget child) => r.isSummary
        ? DefaultTextStyle.merge(
            style: const TextStyle(fontWeight: FontWeight.bold),
            child: child,
          )
        : child;

    // The columns whose heading's first line is wider than they are, with the
    // same column at the width that shows it whole (#566).
    final wider =
        Map<
          DataTableColumn<ExploreTableRow>,
          DataTableColumn<ExploreTableRow>
        >.identity();

    // [measure] alone for its value; with [part] ("% del total"…), a second
    // line says which of the measure's figures this is (#521).
    DataTableColumn<ExploreTableRow> figure(
      String measure,
      String Function(ExploreTableRow r) text, {
      String? part,
      Key Function(ExploreTableRow r)? key,
      DetailQuery? Function(ExploreTableRow r)? target,
    }) {
      // As wide as its widest shown figure, measured bold, and as the line of
      // the heading that tells it apart, so neither is cut.
      final width = math.max(
        textColumnWidth(context, [
          for (final r in shown) text(r),
        ], style: boldCell),
        textColumnWidth(context, [
          part ?? measure,
        ], style: tableHeadingStyle(context)),
      );
      DataTableColumn<ExploreTableRow> column(double width) =>
          DataTableColumn<ExploreTableRow>(
            label: part == null
                ? measure
                : l10n.analyticsExploreColumnPart(measure, part),
            header: part == null
                ? null
                : _PartHeader(
                    measure: measure,
                    part: part,
                    tooltip: l10n.analyticsExploreColumnPart(measure, part),
                  ),
            numeric: true,
            fixedWidth: width,
            cellBuilder: (context, r) {
              final cell = Text(
                text(r),
                key: key?.call(r),
                softWrap: false,
                maxLines: 1,
              );
              final query = target?.call(r);
              return bold(
                r,
                query == null
                    ? cell
                    : InkWell(onTap: () => open(query), child: cell),
              );
            },
          );
      final result = column(width);
      if (part != null) {
        final whole = textColumnWidth(context, [
          measure,
        ], style: tableHeadingStyle(context));
        if (whole > width) wider[result] = column(whole);
      }
      return result;
    }

    final columns = <DataTableColumn<ExploreTableRow>>[
      for (final (i, d) in definition.dimensions.indexed)
        _dimensionColumn(
          context,
          l10n,
          d,
          i,
          shown,
          bold,
          customerLinks: customerLinks,
        ),
      // With no dimension, a column still names the Otros and Total rows.
      if (definition.dimensions.isEmpty)
        _dimensionColumn(context, l10n, null, 0, shown, bold),
      for (final m in measures)
        ...() {
          final wire = wireOf(m);
          final catalogMeasure = catalog?.measure(m);
          final unit = catalogMeasure?.unit ?? MeasureUnit.unknown;
          final label = measureLabel(l10n, wire, catalogMeasure?.fallbackLabel);
          return [
            figure(
              label,
              (r) => cells.value(unit, r.row.values[wire]),
              key: (r) => exploreCellKey(r, m),
              target: (r) => cellQuery(r, m),
            ),
            if (everyRow.any((r) => r.row.share.containsKey(wire)))
              figure(
                label,
                (r) => cells.value(MeasureUnit.ratio, r.row.share[wire]),
                part: l10n.analyticsExploreColumnShare,
              ),
            if (withComparison) ...[
              figure(
                label,
                (r) => cells.value(unit, r.row.comparison?[wire]),
                part: l10n.analyticsExploreColumnComparison,
              ),
              figure(
                label,
                (r) => cells.change(unit, r.row, wire),
                part: l10n.analyticsExploreColumnChange,
              ),
            ],
          ];
        }(),
    ];

    // Every grouping stays in view while the figures scroll, unless they would
    // leave no room for one figure: then only the first does (#542).
    final scale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(100) / 100,
    );
    final groupings = math.max(1, definition.dimensions.length);
    double width(DataTableColumn<ExploreTableRow> c) =>
        (c.fixedWidth ?? c.minWidth!) * scale;
    final needed =
        columns.take(groupings).fold(0.0, (sum, c) => sum + width(c)) +
        columns
            .skip(groupings)
            .fold(0.0, (widest, c) => math.max(widest, width(c)));

    // Widens the headings that are cut, first to last, with the room the table
    // has to spare at [available]; without it the figures keep priority.
    List<DataTableColumn<ExploreTableRow>> fitted(double available) {
      // The table's margins, and the pixel data_table_2 asks for.
      var spare =
          available -
          2 * kTableMargin -
          1 -
          columns.fold(0.0, (sum, c) => sum + width(c));
      return [
        for (final c in columns)
          () {
            final whole = wider[c];
            if (whole == null) return c;
            final more = width(whole) - width(c);
            if (more > spare) return c;
            spare -= more;
            return whole;
          }(),
      ];
    }

    Widget table(int frozen, double available) =>
        DataTableView<ExploreTableRow>(
          key: const Key('explore_table'),
          frozenColumns: frozen,
          shrinkWrap: true,
          margin: EdgeInsets.zero,
          columns: fitted(available),
          rows: pageRows,
          totalRow: total,
          onRowTap: (r) => open(rowQuery(r)!),
          rowTappable: (r) => rowQuery(r) != null,
          pagination: paged
              ? CatalogPage(
                  items: pageRows,
                  total: stream.length,
                  pageIndex: page,
                  pageSize: kExploreTablePageSize,
                )
              : null,
          onPageChanged: paged ? (p) => setState(() => _page = p) : null,
        );
    return LayoutBuilder(
      builder: (context, constraints) => table(
        needed + kTableMargin <= constraints.maxWidth ? groupings : 1,
        constraints.maxWidth,
      ),
    );
  }

  /// Explorar's served period and branch as Cliente 360's address; null
  /// (its defaults) while the served dates are unknown.
  ListQuery? _customer360Query(int customerId) {
    final served = widget.result.served;
    if (served == null) return null;
    return Customer360Query(
      customerId: customerId,
      start: served.start,
      end: served.end,
      facilityId: widget.definition.facility,
    ).toQuery(ref.read(analyticsTodayProvider));
  }

  DataTableColumn<ExploreTableRow> _dimensionColumn(
    BuildContext context,
    AppLocalizations l10n,
    api.DimensionKey? dimension,
    int position,
    List<ExploreTableRow> shown,
    Widget Function(ExploreTableRow r, Widget child) bold, {
    bool customerLinks = false,
  }) {
    final theme = Theme.of(context);
    String text(ExploreTableRow r) {
      if (r.isSummary) {
        if (position != 0) return '';
        return r.kind == ExploreRowKind.total
            ? l10n.analyticsExploreTotal
            : l10n.analyticsOthers;
      }
      final key = r.row.keys.where((k) => k.dimension == dimension).firstOrNull;
      if (key == null) return '';
      return rowKeyLabel(l10n, key);
    }

    // A date is set in the mono timestamp role (constitution §VI) and never
    // cut; any other dimension is a name, cut with a tooltip.
    final date = dimension == api.DimensionKey.date;
    final mono = theme.typeRoles.timestamp;

    return DataTableColumn<ExploreTableRow>(
      label: dimension == null
          ? ''
          : dimensionLabel(
              l10n,
              wireOf(dimension),
              widget.catalog?.dimensions[dimension]?.fallbackLabel,
            ),
      size: ColumnSize.L,
      fixedWidth: date
          ? textColumnWidth(context, [
              for (final r in shown) text(r),
            ], style: mono.copyWith(fontWeight: FontWeight.bold))
          : null,
      minWidth: nameColumnMinWidth(context, [for (final r in shown) text(r)]),
      cellBuilder: (context, r) {
        final value = text(r);
        final customerId = customerLinks && !r.isSummary
            ? _customerId(r.row, dimension)
            : null;
        return bold(
          r,
          Tooltip(
            message: value,
            child: customerId == null
                ? Text(
                    value,
                    style: !date
                        ? null
                        : r.isSummary
                        ? mono.copyWith(fontWeight: FontWeight.bold)
                        : mono,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  )
                // Cliente 360 opens at the period the server used here, so
                // its balance is at the same day (mbe-api#388).
                : RecordLink(
                    key: Key('explore_customer_360_$customerId'),
                    label: value,
                    ellipsize: true,
                    onPressed: () => context.push(
                      customer360Path(
                        customerId,
                        query: _customer360Query(customerId),
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}

/// The heading of a measure's share, comparison or change: the measure, then
/// which of its figures it is.
class _PartHeader extends StatelessWidget {
  const _PartHeader({
    required this.measure,
    required this.part,
    required this.tooltip,
  });

  final String measure;
  final String part;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final line in [measure, part])
          Text(
            line,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    ),
  );
}

/// The customer id of [row]'s `customer` key when [dimension] is that key,
/// else null.
int? _customerId(ExploreRow row, api.DimensionKey? dimension) {
  if (dimension != api.DimensionKey.customer) return null;
  final key = row.keys.where((k) => k.dimension == dimension).firstOrNull;
  return int.tryParse(key?.value ?? '');
}

/// A cell's text: a null figure is an empty cell, never zero (FR-014).
class _Cells {
  const _Cells(this.fmt, this.l10n);

  final AppFormatters fmt;
  final AppLocalizations l10n;

  String value(MeasureUnit unit, String? raw) =>
      raw == null ? '' : formatValue(fmt, l10n, unit, raw);

  /// A ratio's change in percentage points from `change`; any other unit's
  /// `change_pct` as a percentage. The sign is the received string's.
  String change(MeasureUnit unit, ExploreRow row, String wire) {
    final ratio = unit == MeasureUnit.ratio;
    final raw = ratio ? (row.change?[wire]) : (row.changePct?[wire]);
    if (raw == null) return '';
    final parsed = Decimal.tryParse(raw);
    if (parsed == null) return emptyValuePlaceholder;
    final sign = switch (parsed.sign) {
      > 0 => '+',
      < 0 => '-',
      _ => '',
    };
    final magnitude = ratio
        ? l10n.analyticsChangePoints(fmt.display.percentPoints(raw))
        : fmt.display.percent(parsed.abs().toString());
    return '$sign$magnitude';
  }
}
