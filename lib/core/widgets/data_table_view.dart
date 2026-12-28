import 'dart:math' as math;

import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';

import 'catalog_pagination.dart';
import 'status_chip.dart';

/// A column in a [DataTableView]. If [comparator] is provided, the column
/// header is sortable (only when the table is unpaginated — see
/// [DataTableView.pagination]).
class DataTableColumn<T> {
  const DataTableColumn({
    required this.label,
    required this.cellBuilder,
    this.comparator,
    this.numeric = false,
    this.size = ColumnSize.M,
    this.fixedWidth,
    this.minWidth,
    this.header,
  }) : _fitText = null,
       _fitStyle = null;

  /// A column sized to its content: [DataTableView] measures [fitText] of
  /// each shown row, and the label, so every value reads whole (#368).
  const DataTableColumn._fitted({
    required this.label,
    required this.cellBuilder,
    required String Function(T item) fitText,
    TextStyle? Function(ThemeData theme)? fitStyle,
    this.comparator,
    this.numeric = false,
    this.size = ColumnSize.M,
  }) : fixedWidth = null,
       minWidth = null,
       header = null,
       _fitText = fitText,
       _fitStyle = fitStyle;

  /// A column as wide as its widest shown value (and its label), for content
  /// that must never be cut and whose width depends on the data, such as an
  /// amount (#460). [fitText] is the text [cellBuilder] shows, measured in
  /// the table's cell font; [size] then doesn't apply.
  factory DataTableColumn.fitted({
    required String label,
    required Widget Function(BuildContext context, T item) cellBuilder,
    required String Function(T item) fitText,
    Comparator<T>? comparator,
    bool numeric = false,
  }) => DataTableColumn<T>._fitted(
    label: label,
    cellBuilder: cellBuilder,
    fitText: fitText,
    fitStyle: (theme) =>
        theme.dataTableTheme.dataTextStyle ?? theme.textTheme.bodyMedium,
    comparator: comparator,
    numeric: numeric,
  );

  /// Convenience for a plain-text cell: wraps [text] in an ellipsis-on-
  /// overflow [Text] with a hover-tooltip fallback showing the full value
  /// (constitution §VI truncation rule). MUST NOT be used for totals/
  /// amounts, status badges, or other text the user needs in full — those
  /// MUST use the default constructor with a [cellBuilder] that never
  /// truncates, per the constitution's "never truncate critical info" rule.
  factory DataTableColumn.text({
    required String label,
    required String Function(T item) text,
    Comparator<T>? comparator,
    bool numeric = false,
    ColumnSize size = ColumnSize.M,
    double? fixedWidth,
  }) {
    return DataTableColumn<T>(
      label: label,
      numeric: numeric,
      comparator: comparator,
      size: size,
      fixedWidth: fixedWidth,
      cellBuilder: (context, item) {
        final value = text(item);
        return Tooltip(
          message: value,
          child: Text(value, overflow: TextOverflow.ellipsis, maxLines: 1),
        );
      },
    );
  }

  /// A plain-text cell for a record ID, folio, RFC or serial, set in the mono
  /// `recordId` role (spec 077 FR-019). Same truncation and tooltip behavior
  /// as [DataTableColumn.text]; the same rule applies: never for amounts or
  /// text the user needs in full. Product codes are *not* record IDs and stay
  /// in body text (spec 022 FR-028) — use [DataTableColumn.text] for them.
  /// An identifier is not a figure to compare, so the column always starts
  /// at the leading edge (constitution §VI, #469).
  factory DataTableColumn.id({
    required String label,
    required String Function(T item) text,
    Comparator<T>? comparator,
    ColumnSize size = ColumnSize.M,
    double? fixedWidth,
  }) => DataTableColumn<T>(
    label: label,
    comparator: comparator,
    size: size,
    fixedWidth: fixedWidth,
    cellBuilder: (context, item) =>
        _monoCell(text(item), Theme.of(context).typeRoles.recordId, false),
  );

  /// A plain-text cell for a date and/or time, set in the mono `timestamp`
  /// role (spec 077 FR-019). The caller formats the value through
  /// `formattersProvider`, as everywhere else.
  ///
  /// Unless [fixedWidth] is set, the column is as wide as its widest shown
  /// value (and its label), so a date or date-time is never cut (#368);
  /// [size] then doesn't apply.
  factory DataTableColumn.timestamp({
    required String label,
    required String Function(T item) text,
    Comparator<T>? comparator,
    bool numeric = false,
    ColumnSize size = ColumnSize.M,
    double? fixedWidth,
  }) {
    Widget cell(BuildContext context, T item) =>
        _monoCell(text(item), Theme.of(context).typeRoles.timestamp, numeric);
    if (fixedWidth != null) {
      return DataTableColumn<T>(
        label: label,
        numeric: numeric,
        comparator: comparator,
        size: size,
        fixedWidth: fixedWidth,
        cellBuilder: cell,
      );
    }
    return DataTableColumn<T>._fitted(
      label: label,
      numeric: numeric,
      comparator: comparator,
      size: size,
      cellBuilder: cell,
      fitText: text,
    );
  }

  static Widget _monoCell(String value, TextStyle style, bool numeric) =>
      Tooltip(
        message: value,
        child: Text(
          value,
          style: style,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          textAlign: numeric ? TextAlign.end : null,
        ),
      );

  final String label;
  final Widget Function(BuildContext context, T item) cellBuilder;
  final Comparator<T>? comparator;
  final bool numeric;

  /// Relative column width (`data_table_2`'s [ColumnSize]) — lets a screen
  /// give a wide free-text column (e.g. a name) more room than narrow
  /// columns (e.g. a code or status) without affecting any other catalog.
  /// Ignored when [fixedWidth] is set.
  final ColumnSize size;

  /// Absolute column width in pixels at the normal text size, for short,
  /// bounded content (e.g. a code or status badge) that shouldn't grow with
  /// the table's relative `size` distribution. Takes precedence over [size]
  /// when set. [DataTableView] scales it with the text size, so content that
  /// fits at the normal size still fits at the largest (#330): use it for the
  /// columns that must never truncate (status, folio, amounts).
  final double? fixedWidth;

  /// For a flexible column of names, its width when the table is too narrow and
  /// scrolls sideways, padding included, at the normal text size ([DataTableView]
  /// scales it); see [nameColumnMinWidth]. While the table fits, the column
  /// takes its share of the space as usual. Null shrinks it to a few characters
  /// by its [size]. Ignored when [fixedWidth] is set.
  final double? minWidth;

  /// Optional custom header content, replacing the default `Text(label)`
  /// header — for a column whose header needs more than a single string
  /// (e.g. several tooltip-wrapped sub-labels for a merged column). [label]
  /// is still required for accessibility/semantics purposes when this is set.
  final Widget? header;

  /// The text a content-sized column is measured by (#368), or `null`.
  final String Function(T item)? _fitText;

  /// The style [_fitText] is measured in; `null` means the mono `timestamp`
  /// role of [DataTableColumn.timestamp].
  final TextStyle? Function(ThemeData theme)? _fitStyle;
}

/// The [DataTableColumn.fixedWidth] of a status column whose chips can read
/// any of [labels] (each status family's label function over its values):
/// the widest chip plus the cell's padding, so no status is ever cut
/// (constitution §VI, #337). Measured at the normal text size; the table
/// scales it.
double statusColumnWidth(BuildContext context, Iterable<String> labels) =>
    StatusChip.widthFor(context, labels) + _columnSpacing / 2 + kTableMargin;

/// The [DataTableColumn.fixedWidth] of a column of short identifiers that
/// must not be cut (a product code the user checks against the goods): the
/// widest of [texts] in the table's cell font plus the cell's padding
/// (constitution §VI, #337). Measured at the normal text size; the table
/// scales it. Pass [style] when the cells set their own, e.g. the mono
/// `recordId` role of a [DataTableColumn.id] column (#372).
double textColumnWidth(
  BuildContext context,
  Iterable<String> texts, {
  TextStyle? style,
}) {
  final theme = Theme.of(context);
  style ??= theme.dataTableTheme.dataTextStyle ?? theme.textTheme.bodyMedium;
  var widest = 0.0;
  for (final text in texts) {
    final width = _textWidth(context, text, style);
    if (width > widest) widest = width;
  }
  return widest.ceilToDouble() + _columnSpacing / 2 + kTableMargin;
}

/// The [DataTableColumn.minWidth] of a column of names: its widest text, set in
/// bold for the summary rows, but at most 40% of a phone's screen or a quarter
/// of a wider one, so that frozen it never covers the figures (spec 086
/// research R18, #523).
double nameColumnMinWidth(BuildContext context, Iterable<String> texts) {
  final theme = Theme.of(context);
  final scale = MediaQuery.textScalerOf(context).scale(100) / 100;
  final share = LayoutBreakpoints.isCompact(context) ? 0.4 : 0.25;
  final cap = MediaQuery.sizeOf(context).width * share / math.max(scale, 1);
  final names = textColumnWidth(
    context,
    texts,
    style: (theme.dataTableTheme.dataTextStyle ?? theme.textTheme.bodyMedium)
        ?.copyWith(fontWeight: FontWeight.bold),
  );
  // Values as short as "1" still leave room for some of the heading.
  return math.min(cap, math.max(names, _minFlexibleWidth[ColumnSize.L]!));
}

/// The style of a table's headings, to measure one with [textColumnWidth].
TextStyle? tableHeadingStyle(BuildContext context) {
  final theme = Theme.of(context);
  return theme.dataTableTheme.headingTextStyle ?? theme.textTheme.titleSmall;
}

/// [text]'s width on one line in [style], at the normal text size.
double _textWidth(BuildContext context, String text, TextStyle? style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// Shared sortable/paginated data table for list screens (constitution
/// §VI — shared data tables MUST live in `core/widgets/`, not be
/// reimplemented per module). Backed by `data_table_2`: renders a plain
/// `DataTable2` when [pagination] is `null`, or a `PaginatedDataTable2`
/// driven by [pagination] otherwise (research.md §1/§2) — one widget, one
/// `fixedLeftColumns`/frozen-column code path for both. Optionally renders
/// trailing row actions (e.g. view/edit/delete), which callers gate with
/// `AccessControlService.can()`.
class DataTableView<T> extends StatefulWidget {
  const DataTableView({
    super.key,
    required this.columns,
    required this.rows,
    this.rowActionsBuilder,
    this.onRowTap,
    this.rowTappable,
    this.pagination,
    this.onPageChanged,
    this.minWidth,
    this.shrinkWrap = false,
    this.margin,
    this.frozenColumns = 1,
    this.footer,
    this.totalRow,
  }) : assert(
         pagination == null || onPageChanged != null,
         'onPageChanged is required when pagination is supplied',
       ),
       assert(
         totalRow == null || pagination == null || shrinkWrap,
         'a paginated table with a totalRow must be shrink-wrapped',
       );

  final List<DataTableColumn<T>> columns;

  /// The rows to render. When [pagination] is supplied, this MUST be
  /// exactly [pagination]'s `items` (the current page).
  final List<T> rows;
  final List<Widget> Function(BuildContext context, T item)? rowActionsBuilder;
  final void Function(T item)? onRowTap;

  /// With [onRowTap], decides per row whether it taps: a row it returns
  /// false for gets no tap and no hover cursor. Null makes every row tap.
  final bool Function(T item)? rowTappable;

  /// When non-null, renders via `PaginatedDataTable2` driven by this page
  /// state instead of a plain `DataTable2` (research.md §1/§2, FR-002).
  final CatalogPage<T>? pagination;

  /// Required when [pagination] is supplied. Called with the new 0-based
  /// page index when the user navigates pages.
  final ValueChanged<int>? onPageChanged;

  /// `data_table_2`'s own horizontal-scroll floor: when the table's natural
  /// column width is narrower than [minWidth], the table scrolls within its
  /// own region instead of shrinking columns to fit. For a screen whose
  /// column count is not fixed (e.g. spec 033's pricing grid, one column per
  /// price list) this confines the scroll to the table rather than the page,
  /// per constitution §VI ("avoid horizontal scrolling on data tables
  /// wherever possible" — this is the "wherever possible" exception, not a
  /// reimplementation of table sizing by the caller). Left `null`, table
  /// width behaves exactly as it does today.
  final double? minWidth;

  /// Sizes the table to its rows so it never scrolls vertically, for a table
  /// embedded in a scrolling page (an unbounded-height host `DataTable2`
  /// cannot lay itself out in). The height is computed here, from the same
  /// row-height and divider values passed to the table, so no caller
  /// supplies or guesses a height. Paginated, it fits the current page plus
  /// the paginator, so a short list grows row by row up to one full page.
  final bool shrinkWrap;

  /// Overrides the surrounding `Card` margin (default: the theme's), e.g.
  /// `EdgeInsets.zero` to align the table flush with sibling content.
  final EdgeInsetsGeometry? margin;

  /// How many leading columns identify a row (its folio, code or name) and
  /// stay in view when the table is too narrow and scrolls sideways (#330).
  /// The first by default; e.g. 2 when a photo comes before the code. Has no
  /// effect while the table fits.
  final int frozenColumns;

  /// The table's totals, drawn as the last band of its card, in the heading
  /// row's tint (#583). Always whole and in view: it does not scroll with the
  /// rows.
  final Widget? footer;

  /// A row of [columns] drawn last on every page and left out of the
  /// paginator's count (#599). Unlike [footer] it lines up with the columns.
  final T? totalRow;

  @override
  State<DataTableView<T>> createState() => _DataTableViewState<T>();
}

/// Row-divider thickness, passed to both table kinds.
const _dividerThickness = 1.0;

/// Space between columns, passed to both table kinds. data_table_2's default
/// is 56, which left list rows wrapping amounts and dates onto a second line
/// while columns sat far apart; 24 matches the table's own side margin.
const _columnSpacing = 24.0;

/// data_table_2's default outer margin on each side, kept as is.
const kTableMargin = 24.0;

/// One row-action icon: an `IconButton` at `VisualDensity.compact`
/// (`buildCatalogRowActions`), 48 less 2 × 4.
const _rowActionWidth = 40.0;

/// `PaginatedDataTable2`'s footer: a fixed 56 in data_table_2
/// (`_getFooter`), not themable.
const _paginatorHeight = 56.0;

/// The narrowest a truncatable column gets, by [ColumnSize], at the normal
/// text size, before the table scrolls sideways instead (#330): a few
/// characters and the ellipsis. Kept small, because truncating a text column
/// is preferred to scrolling (constitution §VI); what forces the scroll is
/// mostly the fixed-width columns that must not truncate.
const _minFlexibleWidth = {
  ColumnSize.S: 40.0,
  ColumnSize.M: 56.0,
  ColumnSize.L: 72.0,
};

class _DataTableViewState<T> extends State<DataTableView<T>> {
  int? _sortColumnIndex;
  bool _sortAscending = true;
  _CatalogDataTableSource<T>? _source;

  @override
  void didUpdateWidget(DataTableView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _source?._update(widget);
  }

  @override
  void dispose() {
    _source?.dispose();
    super.dispose();
  }

  /// The text-size factor widths and heights grow by, never below 1: the
  /// small level keeps the normal layout rather than tightening it.
  double _scale(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(100) / 100 < 1
      ? 1
      : MediaQuery.textScalerOf(context).scale(100) / 100;

  List<DataColumn> _buildColumns({
    required bool sortable,
    required bool scrolls,
  }) {
    final scale = _scale(context);
    // With no flexible column nothing would take the space left over, and the
    // table would stop short of its card (#524): the column that names the
    // rows takes it.
    final stretched =
        !scrolls && widget.columns.every((c) => _widthOf(c) != null)
        ? (widget.frozenColumns - 1).clamp(0, widget.columns.length - 1)
        : null;
    return [
      for (final (i, column) in widget.columns.indexed)
        DataColumn2(
          // One line, ellipsized, with the full label on hover (#330).
          label:
              column.header ??
              Tooltip(
                message: column.label,
                child: Text(
                  column.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          numeric: column.numeric,
          size: column.size,
          fixedWidth: switch (_widthOf(column) ??
              (scrolls ? column.minWidth : null)) {
            final width? when i != stretched => width * scale,
            _ => null,
          },
          onSort: !sortable || column.comparator == null
              ? null
              : (columnIndex, ascending) {
                  setState(() {
                    _sortColumnIndex = columnIndex;
                    _sortAscending = ascending;
                  });
                },
        ),
      if (widget.rowActionsBuilder != null)
        DataColumn2(label: const Text(''), fixedWidth: _actionsColumnWidth()),
    ];
  }

  /// A column's width at the normal text size: its [DataTableColumn.fixedWidth],
  /// or, for a content-sized column, its widest shown value or label plus the
  /// cell's padding (#368). `null` for a flexible column.
  double? _widthOf(DataTableColumn<T> column) {
    final fitText = column._fitText;
    if (fitText == null) return column.fixedWidth;
    final theme = Theme.of(context);
    final heading = tableHeadingStyle(context);
    final cellStyle =
        column._fitStyle?.call(theme) ?? theme.typeRoles.timestamp;
    var widest = _textWidth(context, column.label, heading);
    for (final item in [...widget.rows, ?widget.totalRow]) {
      final width = _textWidth(context, fitText(item), cellStyle);
      if (width > widest) widest = width;
    }
    return widest.ceilToDouble() + _columnSpacing / 2 + kTableMargin;
  }

  /// The row-actions column, sized to the most icons any shown row has
  /// (constitution §VI caps that at two) rather than a fixed 150, which left
  /// a one-icon column mostly empty and took width from the data columns. At
  /// least one icon wide, so the column doesn't shift as pages change.
  double _actionsColumnWidth() {
    final builder = widget.rowActionsBuilder!;
    var most = 1;
    for (final item in [...widget.rows, ?widget.totalRow]) {
      final count = builder(context, item).length;
      if (count > most) most = count;
    }
    return most * _rowActionWidth + _columnSpacing / 2 + kTableMargin;
  }

  /// The narrowest the table can be without truncating a fixed-width column
  /// or squeezing a flexible one below [_minFlexibleWidth]; past it the table
  /// scrolls sideways (constitution §VI). Never below the caller's
  /// [DataTableView.minWidth].
  double _minTableWidth(double scale) {
    var width = 2 * kTableMargin;
    for (final column in widget.columns) {
      // A declared width already includes the cell's padding (#523).
      final declared = _widthOf(column) ?? column.minWidth;
      width += declared != null
          ? declared * scale
          : _minFlexibleWidth[column.size]! * scale + _columnSpacing;
    }
    // data_table_2 asks for more room than its fixed columns fill.
    width += 1;
    if (widget.rowActionsBuilder != null) width += _actionsColumnWidth();
    final own = widget.minWidth;
    return own != null && own > width ? own : width;
  }

  DataRow _buildRow(T item) {
    return DataRow(
      onSelectChanged:
          widget.onRowTap == null || !(widget.rowTappable?.call(item) ?? true)
          ? null
          : (_) => widget.onRowTap!(item),
      cells: [
        for (final column in widget.columns)
          // A cell's text stays on one line and ellipsizes rather than
          // wrapping under the fixed row height and being cut off (#330,
          // #340). A cell that sets its own maxLines keeps it.
          DataCell(
            DefaultTextStyle.merge(
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              child: column.cellBuilder(context, item),
            ),
          ),
        if (widget.rowActionsBuilder != null)
          DataCell(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: widget.rowActionsBuilder!(context, item),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // data_table_2 carries its own dataRowHeight/headingRowHeight/
    // dividerThickness constructor params rather than reading them from
    // DataTableThemeData (research R5) -- this is the one place any screen
    // touches table sizing; no screen may pass these itself.
    //
    // Density.table*RowHeight is null on touch platforms (tables render as
    // card lists there -- out of scope, FR-025) but this widget still
    // renders a DataTable2 on every platform today since that compact-tier
    // transformation isn't built yet, so a concrete fallback is required;
    // the pointer-density values are the correct fallback until it lands.
    final density = Theme.of(context).density;
    // Heights grow with the text size, so one line of text never clips
    // (#330); at the normal size they are the density's own.
    final scale = _scale(context);
    final headingRowHeight = (density.tableHeadingRowHeight ?? 48) * scale;
    final dataRowHeight = (density.tableDataRowHeight ?? 44) * scale;
    final minWidth = _minTableWidth(scale);
    final pagination = widget.pagination;
    // PaginatedDataTable2 counts every row it draws, so a table with a
    // totalRow is the plain one with a paginator of our own.
    if (pagination != null && widget.totalRow == null) {
      _source ??= _CatalogDataTableSource<T>(widget, _buildRow);
      final table = _scrollable(
        minWidth,
        (scrolls, frozen) => PaginatedDataTable2(
          // PaginatedDataTable2 only reads `initialFirstRowIndex` once, at
          // first mount — it never re-seeds its internal row cursor from a
          // changed value on rebuild (the same "initialValue only seeds once"
          // Flutter behavior seen elsewhere in this codebase). Without this
          // key, invalidating the underlying provider after a create/update/
          // delete while viewing any page other than the first resets
          // `pagination.pageIndex` back to 0, but this widget's own cursor
          // stays on the old page — so it renders rows past the end of the
          // freshly-fetched page-0 data and the table appears empty. Keying
          // by pageIndex forces a fresh element (and a fresh
          // `initialFirstRowIndex`) whenever the page actually changes,
          // whether from user navigation or from a post-mutation reset.
          key: ValueKey(pagination.pageIndex),
          columns: _buildColumns(sortable: false, scrolls: scrolls),
          headingRowHeight: headingRowHeight,
          dataRowHeight: dataRowHeight,
          dividerThickness: _dividerThickness,
          columnSpacing: _columnSpacing,
          horizontalMargin: kTableMargin,
          minWidth: minWidth,
          fixedLeftColumns: frozen,
          fixedColumnsColor: frozen == 0 ? null : _frozenColor(context),
          fixedCornerColor: frozen == 0 ? null : _frozenCornerColor(context),
          border: frozen == 0 ? null : _frozenBorder(context),
          source: _source!,
          showCheckboxColumn: false,
          rowsPerPage: pagination.pageSize,
          availableRowsPerPage: [pagination.pageSize],
          onRowsPerPageChanged: null,
          initialFirstRowIndex: pagination.pageIndex * pagination.pageSize,
          onPageChanged: (firstRowIndex) =>
              widget.onPageChanged!(firstRowIndex ~/ pagination.pageSize),
          // Otherwise a result set smaller than one page (e.g. 3 price lists
          // on a 20-row page) renders 17 invisible blank rows, leaving a large
          // empty gap below the real data — this is what made a short
          // catalog's table look like it had "extra padding" compared to a
          // longer one that always fills its page.
          renderEmptyRowsInTheEnd: false,
          // With a [margin] or shrink-wrapped, the Card is ours (below), so
          // [margin] applies; otherwise the library's Card has the theme's.
          wrapInCard:
              !widget.shrinkWrap &&
              widget.margin == null &&
              widget.footer == null,
        ),
      );
      if (!widget.shrinkWrap) {
        if (widget.margin == null && widget.footer == null) return table;
        return _card(context, Expanded(child: table), table);
      }

      final height =
          headingRowHeight +
          pagination.items.length * dataRowHeight +
          (pagination.items.length + 1) * _dividerThickness +
          _paginatorHeight;
      if (widget.footer != null) {
        return _card(context, SizedBox(height: height, child: table), table);
      }
      return SizedBox(
        height: height + _cardChrome(context),
        child: _card(context, table, table),
      );
    }

    final rows = [...widget.rows];
    final sortColumnIndex = _sortColumnIndex;
    if (pagination == null &&
        sortColumnIndex != null &&
        sortColumnIndex < widget.columns.length) {
      final comparator = widget.columns[sortColumnIndex].comparator;
      if (comparator != null) {
        rows.sort(_sortAscending ? comparator : (a, b) => comparator(b, a));
      }
    }

    // `PaginatedDataTable2` wraps itself in a `Card` by default
    // (`wrapInCard: true`), giving every paginated catalog table a
    // consistent surface/elevation and internal padding. Plain `DataTable2`
    // has no such option, so a non-paginated table (e.g. the pricing tool's
    // per-product price grid, which has no meaningful "page 2") would
    // otherwise look inconsistent with the rest of the app — matched here
    // explicitly so all catalog/list tables render identically regardless
    // of whether they paginate (constitution §VI: implemented once, shared).
    const dividerThickness = _dividerThickness;
    assert(widget.footer == null, 'footer needs pagination');
    rows.addAll([?widget.totalRow]);
    final table = _scrollable(
      minWidth,
      (scrolls, frozen) => DataTable2(
        showCheckboxColumn: false,
        sortColumnIndex: _sortColumnIndex,
        sortAscending: _sortAscending,
        columns: _buildColumns(sortable: pagination == null, scrolls: scrolls),
        headingRowHeight: headingRowHeight,
        dataRowHeight: dataRowHeight,
        dividerThickness: dividerThickness,
        columnSpacing: _columnSpacing,
        horizontalMargin: kTableMargin,
        minWidth: minWidth,
        fixedLeftColumns: frozen,
        fixedColumnsColor: frozen == 0 ? null : _frozenColor(context),
        fixedCornerColor: frozen == 0 ? null : _frozenCornerColor(context),
        border: frozen == 0 ? null : _frozenBorder(context),
        rows: [for (final item in rows) _buildRow(item)],
      ),
    );
    if (!widget.shrinkWrap) return _card(context, table, table);

    final height =
        headingRowHeight +
        rows.length * dataRowHeight +
        (rows.length + 1) * dividerThickness;
    if (pagination != null) {
      return Card(
        margin: widget.margin,
        semanticContainer: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: height, child: table),
            _Paginator(page: pagination, onPageChanged: widget.onPageChanged!),
          ],
        ),
      );
    }
    return SizedBox(
      height: height + _cardChrome(context),
      child: _card(context, table, table),
    );
  }

  /// The card around a paginated [table]; with a [DataTableView.footer],
  /// around [sizedTable] and the footer's band under it.
  Widget _card(BuildContext context, Widget sizedTable, Widget table) {
    final footer = widget.footer;
    if (footer == null) {
      return Card(
        margin: widget.margin,
        semanticContainer: false,
        child: table,
      );
    }
    final theme = Theme.of(context);
    return Card(
      margin: widget.margin,
      semanticContainer: false,
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          sizedTable,
          DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer,
              border: Border(
                top: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: kTableMargin,
                vertical: theme.spacing.md,
              ),
              child: footer,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the table with [DataTableView.frozenColumns] frozen only when it is narrower
  /// than [minWidth] and so scrolls sideways (#330): a table that fits keeps
  /// the single-table layout, and one that scrolls keeps the column that
  /// identifies each row in view. The table keeps its own single vertical
  /// scroll either way (constitution §VI).
  Widget _scrollable(
    double minWidth,
    Widget Function(bool scrolls, int frozen) table,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final scrolls = constraints.maxWidth < minWidth;
      return table(
        scrolls,
        scrolls && widget.columns.length > widget.frozenColumns
            ? widget.frozenColumns
            : 0,
      );
    },
  );

  /// The frozen columns' background. It is opaque, so the columns that
  /// scroll under them don't show through, and it is the heading row's
  /// tint rather than the card's, so the frozen columns read as a band of
  /// their own while the table scrolls sideways.
  Color _frozenColor(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainer;

  /// The frozen columns' heading cell: one step darker than the band below
  /// it and than the scrolling headings beside it.
  Color _frozenCornerColor(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerHigh;

  /// A hairline on the right edge of the last frozen column, in the same
  /// colour and width as the table's dividers. `data_table_2` applies one
  /// border to both halves, so the scrolling half also gets this line at
  /// its far right end, where it lies along the card's own edge.
  TableBorder _frozenBorder(BuildContext context) => TableBorder(
    right: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
  );

  /// The vertical space the surrounding `Card` adds: its margin (ours, or
  /// the theme's) plus its shape's border.
  double _cardChrome(BuildContext context) {
    final cardTheme = Theme.of(context).cardTheme;
    final margin =
        (widget.margin ?? cardTheme.margin ?? const EdgeInsets.all(4)).resolve(
          Directionality.of(context),
        );
    return margin.vertical + (cardTheme.shape?.dimensions.vertical ?? 0);
  }
}

/// `PaginatedDataTable2`'s footer, for a table that draws its own: the range
/// of rows shown and the previous and next page.
class _Paginator extends StatelessWidget {
  const _Paginator({required this.page, required this.onPageChanged});

  final CatalogPage<Object?> page;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final first = page.pageIndex * page.pageSize;
    final last = first + page.items.length;
    return IconTheme.merge(
      data: const IconThemeData(opacity: 0.54),
      child: SizedBox(
        height: _paginatorHeight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Text(
                l10n.pageRowsInfoTitle(first + 1, last, page.total, false),
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(width: 32),
            IconButton(
              icon: const Icon(Icons.chevron_left),
              padding: EdgeInsets.zero,
              tooltip: l10n.previousPageTooltip,
              onPressed: page.pageIndex == 0
                  ? null
                  : () => onPageChanged(page.pageIndex - 1),
            ),
            const SizedBox(width: 24),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              padding: EdgeInsets.zero,
              tooltip: l10n.nextPageTooltip,
              onPressed: last >= page.total
                  ? null
                  : () => onPageChanged(page.pageIndex + 1),
            ),
            const SizedBox(width: 14),
          ],
        ),
      ),
    );
  }
}

/// Adapts [DataTableView.rows]/[DataTableView.pagination] to the
/// `DataTableSource` model `PaginatedDataTable2` requires. Only the
/// current page's rows are ever held in memory — [getRow] returns `null`
/// for any other index, which `PaginatedDataTable2` renders as a blank/
/// loading row per `DataTableSource.getRow`'s documented contract.
class _CatalogDataTableSource<T> extends DataTableSource {
  _CatalogDataTableSource(this._widget, this._buildRow);

  DataTableView<T> _widget;
  final DataRow Function(T item) _buildRow;

  void _update(DataTableView<T> widget) {
    _widget = widget;
    notifyListeners();
  }

  @override
  DataRow? getRow(int index) {
    final pagination = _widget.pagination;
    if (pagination == null) return null;
    final firstIndex = pagination.pageIndex * pagination.pageSize;
    final localIndex = index - firstIndex;
    if (localIndex < 0 || localIndex >= _widget.rows.length) return null;
    return _buildRow(_widget.rows[localIndex]);
  }

  @override
  int get rowCount => _widget.pagination?.total ?? 0;

  @override
  bool get isRowCountApproximate => false;

  @override
  int get selectedRowCount => 0;
}
