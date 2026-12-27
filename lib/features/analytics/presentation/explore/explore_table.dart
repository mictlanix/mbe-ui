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
import 'package:mbe_ui/core/layout/breakpoints.dart';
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

  /// The row's position in [ExploreResult.rows]; null for Otros and Total.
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
    DetailQuery? cellQuery(ExploreTableRow r, api.MeasureKey m) => r.isSummary
        ? null
        : cellTarget(r.row, m, definition, access, today: today, grain: grain);
    final rowQueries = [
      for (final r in result.rows)
        rowTarget(r, definition, access, today: today, grain: grain),
    ];
    DetailQuery? rowQuery(ExploreTableRow r) =>
        r.isSummary ? null : rowQueries[r.index!];

    // Otros is paged as the last received row, so it always lands on the
    // last page.
    final others = result.others;
    final stream = [
      for (final (i, r) in result.rows.indexed) ExploreTableRow.regular(i, r),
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
    final shown = [
      ...stream.sublist(
        start,
        paged
            ? (start + kExploreTablePageSize).clamp(0, stream.length)
            : stream.length,
      ),
      total,
    ];

    final measures = exploreShownMeasures(definition, result, catalog);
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

    DataTableColumn<ExploreTableRow> figure(
      String label,
      String Function(ExploreTableRow r) text, {
      Key Function(ExploreTableRow r)? key,
      DetailQuery? Function(ExploreTableRow r)? target,
    }) => DataTableColumn<ExploreTableRow>(
      label: label,
      numeric: true,
      // As wide as its widest shown figure, measured bold, so none is cut.
      fixedWidth: textColumnWidth(context, [
        for (final r in shown) text(r),
      ], style: boldCell),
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
          query == null ? cell : InkWell(onTap: () => open(query), child: cell),
        );
      },
    );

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
                l10n.analyticsExploreColumnShare(label),
                (r) => cells.value(MeasureUnit.ratio, r.row.share[wire]),
              ),
            if (withComparison) ...[
              figure(
                l10n.analyticsExploreColumnComparison(label),
                (r) => cells.value(unit, r.row.comparison?[wire]),
              ),
              figure(
                l10n.analyticsExploreColumnChange(label),
                (r) => cells.change(unit, r.row, wire),
              ),
            ],
          ];
        }(),
    ];

    return DataTableView<ExploreTableRow>(
      key: const Key('explore_table'),
      shrinkWrap: true,
      margin: EdgeInsets.zero,
      columns: columns,
      rows: shown,
      onRowTap: (r) => open(rowQuery(r)!),
      rowTappable: (r) => rowQuery(r) != null,
      pagination: paged
          ? CatalogPage(
              items: shown,
              // Every page carries its Total row.
              total: stream.length + pageCount,
              pageIndex: page,
              pageSize: kExploreTablePageSize + 1,
            )
          : null,
      onPageChanged: paged ? (p) => setState(() => _page = p) : null,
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
    // On Compact the first column is frozen while the table scrolls
    // sideways. Flexible, it would take every leftover pixel of the table's
    // scrolling width and overflow the screen, so it gets its names' width,
    // at most 40% of the screen (FR-024, research R18).
    double? compactWidth() {
      if (position != 0 || !LayoutBreakpoints.isCompact(context)) return null;
      final scale = MediaQuery.textScalerOf(context).scale(100) / 100;
      final cap = MediaQuery.sizeOf(context).width * 0.4 / math.max(scale, 1);
      return math.min(
        cap,
        textColumnWidth(
          context,
          [for (final r in shown) text(r)],
          style:
              (theme.dataTableTheme.dataTextStyle ?? theme.textTheme.bodyMedium)
                  ?.copyWith(fontWeight: FontWeight.bold),
        ),
      );
    }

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
          : compactWidth(),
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
                    style: date ? mono : null,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  )
                // Cliente 360 opens at the period the server used here, so
                // its balance is at the same day (mbe-api#388).
                : RecordLink(
                    key: Key('explore_customer_360_$customerId'),
                    label: value,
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
