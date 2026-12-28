import 'dart:math' as math;

import 'package:data_table_2/data_table_2.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_search_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/core/widgets/timestamp_text.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/warehouse_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/warehouse.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';
import 'package:mbe_ui/features/inventory/presentation/inventory_product_picker.dart';
import 'package:mbe_ui/features/inventory/presentation/shared/inventory_name_cells.dart';
import 'package:mbe_ui/features/inventory/presentation/shared/inventory_warehouse_options.dart';
import 'package:mbe_ui/features/inventory/presentation/stock/stock_list_controller.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

const stockPath = '/inventory/stock';

/// Existencias (spec 087 US1–US3, contracts/ui-contract.md "Existencias"):
/// the analytics stock list of one warehouse or all of them, on any day from
/// the stock history's start, with value, cover and suggested quantity, the
/// quick-view chips, the KPI row, a total strip and export. Gated by
/// WarehouseStockReport (SystemObject 67) read, at the route.
///
/// Read-only: no row icons (§VI). A row tap opens the product's stock in
/// every warehouse. Value, the KPI row, the Sin costo chip and the Parámetros
/// link need the cost privilege (37/38/39 read, or administrator); without it
/// they are absent and the server sends no value keys either.
class StockListScreen extends ConsumerWidget {
  const StockListScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resolved = ref.watch(stockAnalyticsQueryProvider(query));
    if (resolved == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return _StockBody(query: resolved);
  }
}

void _goTo(BuildContext context, StockAnalyticsQuery query) =>
    context.go(query.toQuery().toUri(stockPath).toString());

/// "{code} {name}" with Products (0) read, otherwise the product's kind and
/// id.
String _productLabel(AppLocalizations l10n, WidgetRef ref, int productId) {
  final canRead = ref
      .watch(accessControlProvider)
      .can(SystemObject.products, AccessRight.read);
  final product = canRead
      ? ref.watch(productByIdProvider(productId)).value
      : null;
  return product == null
      ? entityRef(l10n, EntityKind.product, productId)
      : '${product.code} ${product.name}';
}

class _StockBody extends ConsumerWidget {
  const _StockBody({required this.query});

  final StockAnalyticsQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final cost = holdsCost(ref.watch(accessControlProvider));
    final today = ref.watch(analyticsTodayProvider);
    final day = query.day(today);
    // A day before the history: nothing is asked (FR-001, US2).
    final before = query.isBeforeHistory;
    final pageAsync = before ? null : ref.watch(stockPageProvider(query));
    final page = pageAsync?.value;
    final scope = l10n.inventoryStockScope(fmt.display.date(day));

    void openSheet() => showCatalogFilterSheet<ListQuery>(
      context,
      title: l10n.filtersButton,
      clearAllLabel: l10n.clearAllFilters,
      applyLabel: l10n.applyFilters,
      initial: query.toQuery().copyWith(pageIndex: 0),
      cleared: StockAnalyticsQuery(
        search: query.search,
        view: query.view,
      ).toQuery(),
      onApply: (applied) => context.go(applied.toUri(stockPath).toString()),
      builder: (draft, onChanged) =>
          _StockFiltersPanel(query: draft, onChanged: onChanged),
    );

    final activeFilters = query
        .toQuery()
        .facets
        .keys
        .where((k) => k != 'show')
        .length;

    final header = <Widget>[
      CatalogFilterBar(
        search: CatalogSearchBar(
          key: const Key('stock_search'),
          label: l10n.inventoryStockSearchLabel,
          searchTooltip: l10n.searchButtonTooltip,
          initialValue: query.search,
          onSubmitted: (text) => _goTo(context, query.withSearch(text)),
        ),
        actions: [
          _StockExportButton(
            onPressed: page == null || pageAsync!.isLoading || page.total == 0
                ? null
                : () => showAnalyticsExportDialog(
                    context,
                    source: DetailExportSource(_exportQuery(query, today)),
                    title: l10n.navInventoryStock,
                    total: page.total,
                    scope: cost ? scope : fmt.display.date(day),
                  ),
          ),
        ],
        filters: [
          Badge.count(
            count: activeFilters,
            isLabelVisible: activeFilters > 0,
            child: IconButton.outlined(
              key: const Key('stock_filter_button'),
              icon: const Icon(Icons.tune),
              tooltip: l10n.filtersTooltip,
              onPressed: openSheet,
            ),
          ),
        ],
      ),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: spacing.cardPadding),
        child: _StockSelection(query: query, day: day),
      ),
      if (!before) ...[
        _StockViewChips(query: query),
        if (cost)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: spacing.xs,
              children: [
                _StockKpiRow(query: query),
                Text(scope, key: const Key('stock_scope')),
              ],
            ),
          ),
      ],
    ];
    // A phone, or enlarged text, scrolls the whole screen, so the header
    // never squeezes the table out; the table scrolls sideways inside itself.
    final scrolls =
        LayoutBreakpoints.isCompact(context) ||
        MediaQuery.textScalerOf(context).scale(1) > 1;
    final content = before
        ? _HistoryMessage(start: kStockHistoryStart)
        : _StockListState(query: query, state: pageAsync!, scrolls: scrolls);
    if (scrolls) {
      return CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: spacing.fieldGapVertical,
              children: header,
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: spacing.fieldGapVertical)),
          if (before)
            SliverFillRemaining(hasScrollBody: false, child: content)
          else
            content,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        ...header,
        Expanded(child: content),
      ],
    );
  }
}

/// Exportar… (`stock_export`): a labelled button, or an icon button on a
/// phone.
class _StockExportButton extends StatelessWidget {
  const _StockExportButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const key = Key('stock_export');
    const icon = Icon(Icons.download_outlined);
    if (LayoutBreakpoints.isCompact(context)) {
      return IconButton.outlined(
        key: key,
        icon: icon,
        tooltip: l10n.analyticsExploreExport,
        onPressed: onPressed,
      );
    }
    return OutlinedButton.icon(
      key: key,
      icon: icon,
      label: Text(l10n.analyticsExploreExport),
      onPressed: onPressed,
    );
  }
}

/// The export's list: the shown list's request, from its first page.
DetailQuery _exportQuery(StockAnalyticsQuery q, DateTime today) {
  final day = q.day(today);
  return DetailQuery(
    kind: api.DetailKind.stock,
    flag: q.view.flag,
    start: day,
    end: day,
    filters: [
      if (q.warehouseId != null)
        (dimension: api.DimensionKey.warehouse, value: '${q.warehouseId}'),
      if (q.productId != null)
        (dimension: api.DimensionKey.product, value: '${q.productId}'),
    ],
    sort: DetailSort.fromWire(q.sort.wire)!,
    search: q.search,
  );
}

/// The history's start, shown instead of the list (US2).
class _HistoryMessage extends ConsumerWidget {
  const _HistoryMessage({required this.start});

  final DateTime start;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    return ListEmptyView(
      key: const Key('stock_before_history'),
      message: l10n.analyticsNoDataStockHistory(fmt.display.date(start)),
    );
  }
}

/// Loading, failed, empty or the table. The server's
/// `analytics.before_history` shows the history message with its `earliest`.
/// [scrolls] builds a sliver for the whole-screen scroll, the table sized to
/// its rows.
class _StockListState extends ConsumerWidget {
  const _StockListState({
    required this.query,
    required this.state,
    required this.scrolls,
  });

  final StockAnalyticsQuery query;
  final AsyncValue<StockPage> state;
  final bool scrolls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = _message(context, ref);
    if (message != null) {
      return scrolls
          ? SliverFillRemaining(hasScrollBody: false, child: message)
          : message;
    }
    final page = state.value!;
    final table = _StockTable(query: query, page: page, shrinkWrap: scrolls);
    return scrolls ? SliverToBoxAdapter(child: table) : table;
  }

  /// What shows instead of the table, or null for the table.
  Widget? _message(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final page = state.value;
    if (page == null && state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.hasError) {
      final error = toAppError(state.error);
      final problem = error.problem;
      if (problem?.code == api.ErrorCode.analyticsPeriodBeforeHistory) {
        final earliest = problem!.params['earliest'];
        return _HistoryMessage(
          start:
              (earliest is String ? parseIsoDate(earliest) : null) ??
              kStockHistoryStart,
        );
      }
      return ListFailedView(
        error: error,
        retryLabel: l10n.retryButton,
        onRetry: () => ref.invalidate(stockPageProvider(query)),
      );
    }
    if (page == null) return const Center(child: CircularProgressIndicator());
    if (page.items.isEmpty) {
      return ListEmptyView(
        key: const Key('stock_view_empty'),
        message: l10n.inventoryStockViewEmpty,
      );
    }
    return null;
  }
}

/// Almacén · Al día · Producto, always shown (contracts "Filter row").
class _StockSelection extends ConsumerWidget {
  const _StockSelection({required this.query, required this.day});

  final StockAnalyticsQuery query;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final warehouseId = query.warehouseId;
    final productId = query.productId;
    return FactStripRow(
      key: const Key('stock_selection'),
      facts: [
        CompactField(
          label: l10n.inventoryStockSelectionWarehouse,
          child: warehouseId == null
              ? Text(l10n.inventoryStockWarehouseAll)
              : InventoryWarehouseName(warehouseId: warehouseId),
        ),
        CompactField(
          label: l10n.inventoryStockFilterAsOf,
          child: TimestampText.inherit(fmt.display.date(day)),
        ),
        if (productId != null)
          CompactField(
            label: l10n.inventoryStockFilterProduct,
            child: Text(_productLabel(l10n, ref, productId)),
          ),
      ],
      trailing: const SizedBox.shrink(),
    );
  }
}

/// The quick views, each with its server count (FR-004). A count loading or
/// failed shows the label alone.
class _StockViewChips extends ConsumerWidget {
  const _StockViewChips({required this.query});

  final StockAnalyticsQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final counts = ref.watch(stockViewCountsProvider(query.countKey));
    // §VI exception: see plan.md Complexity Tracking. The chips are views of
    // the list, each with its count, and one tap must reach them (SC-003),
    // so they sit inline instead of in the filter panel.
    return SingleChildScrollView(
      key: const Key('stock_views'),
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: spacing.cardPadding),
      child: Row(
        spacing: spacing.xs,
        children: [
          for (final MapEntry(key: view, value: count) in counts.entries)
            ChoiceChip(
              key: Key('stock_view_${view.name}'),
              label: Text(switch (count) {
                AsyncData(:final value) => l10n.inventoryStockViewWithCount(
                  _viewLabel(l10n, view),
                  fmt.display.count(value),
                ),
                _ => _viewLabel(l10n, view),
              }),
              selected: query.view == view,
              onSelected: (_) => _goTo(context, query.withView(view)),
            ),
        ],
      ),
    );
  }
}

String _viewLabel(AppLocalizations l10n, StockView view) => switch (view) {
  StockView.all => l10n.inventoryStockViewAll,
  StockView.reorder => l10n.inventoryStockViewReorder,
  StockView.stockOut => l10n.inventoryStockViewStockOut,
  StockView.dead => l10n.inventoryStockViewDead,
  StockView.slow => l10n.inventoryStockViewSlow,
  StockView.uncosted => l10n.inventoryStockViewUncosted,
};

/// Valor al costo, Cobertura de costo, Sin costo and Rotación (FR-005), on
/// one row; the caller shows it only with the cost privilege. The KPIs follow
/// the warehouse and day only; Sin costo is the Sin costo view's count.
class _StockKpiRow extends ConsumerWidget {
  const _StockKpiRow({required this.query});

  final StockAnalyticsQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final d = ref.watch(formattersProvider).display;
    // The figures can't be narrowed by text, so a search shows none rather
    // than the whole warehouse's (#582).
    final searching = query.search.isNotEmpty;
    final kpisAsync = searching
        ? const AsyncData<StockKpis?>(null)
        : ref.watch(stockKpisProvider(query.kpiKey));
    final noSearch = searching ? l10n.inventoryStockKpiNotSearched : null;
    if (kpisAsync.hasError && !kpisAsync.isLoading) {
      return ErrorBanner(
        key: const Key('stock_kpis_error'),
        error: toAppError(kpisAsync.error),
      );
    }
    final kpis = kpisAsync.value;
    final uncosted = ref
        .watch(stockViewCountsProvider(query.countKey))[StockView.uncosted]
        ?.value;
    final tiles = [
      KpiTile(
        key: const Key('stock_kpi_value'),
        icon: Icons.inventory_2_outlined,
        value: d.currency(kpis?.stockValue),
        label: l10n.inventoryStockKpiValue,
        tooltip: noSearch,
      ),
      KpiTile(
        key: const Key('stock_kpi_coverage'),
        icon: Icons.pie_chart_outline,
        value: d.percent(kpis?.costCoverage),
        label: l10n.analyticsMeasureCostCoverage,
        tooltip: noSearch,
      ),
      KpiTile(
        key: const Key('stock_kpi_uncosted'),
        icon: Icons.money_off_outlined,
        value: uncosted == null
            ? emptyValuePlaceholder
            : l10n.inventoryStockKpiUncostedCount(d.count(uncosted)),
        label: l10n.inventoryStockKpiUncosted,
      ),
      KpiTile(
        key: const Key('stock_kpi_turnover'),
        icon: Icons.autorenew,
        value: d.times(kpis?.turnover),
        label: l10n.inventoryStockKpiTurnover,
        tooltip:
            noSearch ??
            (query.coversTurnoverYear(ref.watch(analyticsTodayProvider))
                ? null
                : l10n.inventoryStockKpiTurnoverNoYear),
      ),
    ];
    if (!LayoutBreakpoints.isCompact(context)) {
      return KpiTileRow(
        key: const Key('stock_kpis'),
        fillRow: true,
        tiles: tiles,
      );
    }
    // A phone: two by two, each tile half the row.
    return LayoutBuilder(
      builder: (context, constraints) => KpiTileRow(
        key: const Key('stock_kpis'),
        tiles: tiles,
        tileWidth: KpiTileRow.twoUpWidth(constraints.maxWidth),
      ),
    );
  }
}

bool _zeroOrNull(String? s) {
  final parsed = s == null ? null : Decimal.tryParse(s);
  return parsed == null || parsed == Decimal.zero;
}

/// The page's pairs, paged by the server, 50 to a page. On a phone
/// Apartado and Por recibir are hidden, as in 071 (the product view shows
/// them), and the table scrolls sideways with Código frozen.
class _StockTable extends ConsumerWidget {
  const _StockTable({
    required this.query,
    required this.page,
    required this.shrinkWrap,
  });

  final StockAnalyticsQuery query;
  final StockPage page;

  /// Sized to its rows, inside the phone's scrolling screen.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final d = ref.watch(formattersProvider).display;
    final cost = holdsCost(ref.watch(accessControlProvider));
    final compact = LayoutBreakpoints.isCompact(context);
    final error = theme.colorScheme.error;

    final cellStyle =
        theme.dataTableTheme.dataTextStyle ?? theme.textTheme.bodyMedium;
    final headingStyle =
        theme.dataTableTheme.headingTextStyle ?? theme.textTheme.titleSmall;

    /// Never cut: as wide as its label and its widest value.
    double width(String label, Iterable<String> values) => math.max(
      textColumnWidth(context, [label], style: headingStyle),
      textColumnWidth(context, values, style: cellStyle),
    );

    /// A right-aligned figure, shown as the server sends it.
    DataTableColumn<StockPair> number(
      String label,
      String Function(StockPair p) text, {
      Key Function(StockPair p)? key,
    }) => DataTableColumn<StockPair>(
      label: label,
      numeric: true,
      fixedWidth: width(label, [for (final p in page.items) text(p)]),
      cellBuilder: (context, p) =>
          Text(text(p), key: key?.call(p), textAlign: TextAlign.end),
    );

    String value(StockPair p) => !p.costVisible
        ? emptyValuePlaceholder
        : p.value == null
        ? l10n.inventoryStockNoCost
        : d.currency(p.value);

    String suggested(StockPair p) => _zeroOrNull(p.suggested)
        ? emptyValuePlaceholder
        : d.quantity(p.suggested);

    return DataTableView<StockPair>(
      key: const Key('stock_table'),
      frozenColumns: 1,
      shrinkWrap: shrinkWrap,
      pagination: page.page,
      onPageChanged: (i) => _goTo(context, query.copyWith(pageIndex: i)),
      footer: _StockTotalStrip(query: query, page: page),
      columns: [
        DataTableColumn<StockPair>(
          label: l10n.inventoryStockColumnCode,
          // Sized to the longest code, never cut (#378).
          fixedWidth: textColumnWidth(context, [
            l10n.inventoryStockColumnCode,
            for (final p in page.items) p.productCode,
          ]),
          cellBuilder: (context, p) => Text(p.productCode),
        ),
        DataTableColumn<StockPair>(
          label: l10n.inventoryStockColumnProduct,
          size: ColumnSize.L,
          cellBuilder: (context, p) =>
              Tooltip(message: p.productName, child: Text(p.productName)),
        ),
        if (query.allWarehouses)
          DataTableColumn<StockPair>(
            label: l10n.inventoryStockColumnWarehouse,
            cellBuilder: (context, p) =>
                InventoryWarehouseName(warehouseId: p.warehouseId),
          ),
        number(l10n.inventoryStockColumnOnHand, (p) => d.quantity(p.onHand)),
        // Null on a past day: "—" (US2).
        if (!compact)
          number(
            l10n.inventoryStockColumnReserved,
            (p) => d.quantity(p.reserved),
          ),
        number(
          l10n.inventoryStockColumnAvailable,
          (p) => d.quantity(p.available),
        ),
        if (!compact)
          number(
            l10n.inventoryStockColumnIncoming,
            (p) => d.quantity(p.inTransit),
          ),
        if (cost)
          number(
            l10n.analyticsColStockValue,
            value,
            key: (p) => Key('stock_value_${p.productId}_${p.warehouseId}'),
          ),
        DataTableColumn<StockPair>(
          label: l10n.inventoryStockColumnCoverage,
          numeric: true,
          fixedWidth: width(l10n.inventoryStockColumnCoverage, [
            for (final p in page.items) _cover(l10n, d, p, query.view).text,
          ]),
          cellBuilder: (context, p) {
            final cover = _cover(l10n, d, p, query.view);
            return Text(
              cover.text,
              key: Key('stock_cover_${p.productId}_${p.warehouseId}'),
              textAlign: TextAlign.end,
              style: cover.alert ? TextStyle(color: error) : null,
            );
          },
        ),
        number(l10n.analyticsColStockSuggested, suggested),
      ],
      rows: page.items,
      onRowTap: (p) => context.push('$stockPath/products/${p.productId}'),
    );
  }
}

/// The list's totals, the last band of the table's card (FR-005, #583): the
/// server's pair count, its sums of Existencia, Valor (cost only) and
/// Sugerido, and "N por pedir" (the Por reabastecer count).
class _StockTotalStrip extends ConsumerWidget {
  const _StockTotalStrip({required this.query, required this.page});

  final StockAnalyticsQuery query;
  final StockPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final d = ref.watch(formattersProvider).display;
    final cost = holdsCost(ref.watch(accessControlProvider));
    final reorder = ref
        .watch(stockViewCountsProvider(query.countKey))[StockView.reorder]
        ?.value;
    final strong = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );
    return FactStripRow(
      key: const Key('stock_total'),
      factsAlignment: WrapCrossAlignment.end,
      facts: [
        Text(
          l10n.inventoryStockTotalRow(d.count(page.total)),
          key: const Key('stock_total_label'),
          style: strong,
        ),
        CompactField(
          label: l10n.inventoryStockColumnOnHand,
          child: Text(d.quantity(page.sums['quantity']), style: strong),
        ),
        if (cost)
          CompactField(
            label: l10n.analyticsColStockValue,
            child: Text(d.currency(page.sumValue), style: strong),
          ),
        CompactField(
          label: l10n.analyticsColStockSuggested,
          child: Text(d.quantity(page.sums['suggested']), style: strong),
        ),
        if (reorder != null)
          Text(
            l10n.inventoryStockToReorder(d.count(reorder)),
            key: const Key('stock_total_to_reorder'),
            style: strong,
          ),
      ],
      trailing: const SizedBox.shrink(),
    );
  }
}

/// A Cobertura cell (FR-003): "Agotado", "{n} días · lento" or "{n} días";
/// [alert] (error colour) for a stock-out or below its reorder point. The
/// label comes from [StockRowLabels], never computed here.
({String text, bool alert}) _cover(
  AppLocalizations l10n,
  DisplayFormatters d,
  StockPair pair,
  StockView view,
) {
  final labels = StockRowLabels.of(pair, view);
  if (labels.stockOut) {
    return (text: l10n.inventoryStockCoverStockOut, alert: true);
  }
  final days = d.quantity(pair.cover);
  final text = days == emptyValuePlaceholder
      ? days
      : labels.slow
      ? l10n.inventoryStockCoverSlow(days)
      : l10n.inventoryStockCoverDays(days);
  return (text: text, alert: labels.belowReorder);
}

/// The panel's facets (contracts "Filter panel"): Almacén with "Todos los
/// almacenes", Al día, Producto, Ordenar por, and with the cost privilege the
/// Parámetros link. Each change writes the URL and returns to the first page.
class _StockFiltersPanel extends ConsumerWidget {
  const _StockFiltersPanel({required this.query, required this.onChanged});

  final ListQuery query;
  final ValueChanged<ListQuery> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(stockAnalyticsQueryProvider(query));
    if (q == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final access = ref.watch(accessControlProvider);
    // Warehouses (4) read: the picker lists warehouses.
    final canReadWarehouses = access.can(
      SystemObject.warehouses,
      AccessRight.read,
    );
    // Products (0) read: the picker lists products.
    final canReadProducts = access.can(SystemObject.products, AccessRight.read);
    final cost = holdsCost(access);
    final warehouseId = q.warehouseId;
    final warehouseName = warehouseId == null || !canReadWarehouses
        ? null
        : ref.watch(warehouseDisplayNameProvider(warehouseId)).value;
    final productId = q.productId;

    void goTo(StockAnalyticsQuery updated) => onChanged(updated.toQuery());

    return FilterFieldGrid(
      children: [
        WideFilterField(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.sm,
            children: [
              if (canReadWarehouses)
                CatalogEntityPicker<Warehouse>(
                  // Rebuilt on a switch to and from "Todos", whose text it
                  // shows.
                  key: ValueKey('stock_warehouse_filter_${q.allWarehouses}'),
                  label: l10n.inventoryStockFilterWarehouse,
                  displayStringForOption: (w) => w.name,
                  optionSubtitle: (w) => w.facilityName,
                  optionsBuilder: (search) => inventoryFilterWarehouseOptions(
                    ref.read(warehouseRepositoryProvider),
                    search,
                  ),
                  onSelected: (w) => goTo(q.withWarehouse(w.warehouseId)),
                  initialDisplayText: q.allWarehouses
                      ? l10n.inventoryStockWarehouseAll
                      : warehouseName ??
                            (warehouseId == null
                                ? null
                                : entityRef(
                                    l10n,
                                    EntityKind.warehouse,
                                    warehouseId,
                                  )),
                ),
              // No warehouse filter at all: for a branch-scoped user the
              // server limits it to their branch.
              ChoiceChip(
                key: const Key('stock_warehouse_all'),
                label: Text(l10n.inventoryStockWarehouseAll),
                selected: q.allWarehouses,
                onSelected: (_) => goTo(q.withAllWarehouses()),
              ),
            ],
          ),
        ),
        _AsOfField(query: q, onChanged: goTo),
        if (canReadProducts)
          WideFilterField(
            child: Row(
              children: [
                Expanded(
                  child: InventoryProductPicker(
                    key: const Key('stock_product_filter'),
                    label: l10n.inventoryStockFilterProduct,
                    onSelected: (p) => goTo(q.withProduct(p.productId)),
                    initialDisplayText: productId == null
                        ? null
                        : _productLabel(l10n, ref, productId),
                  ),
                ),
                if (productId != null)
                  IconButton(
                    key: const Key('stock_product_clear'),
                    icon: const Icon(Icons.close),
                    tooltip: l10n.removeFilterTooltip,
                    onPressed: () => goTo(q.withProduct(null)),
                  ),
              ],
            ),
          ),
        DropdownButtonFormField<StockSort>(
          key: const Key('stock_sort'),
          style: Theme.of(context).dropdownValue,
          initialValue: q.sort,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.analyticsSortBy),
          items: [
            for (final s in StockSort.values)
              if (cost || !s.needsCost)
                DropdownMenuItem(
                  key: Key('stock_sort_${s.name}'),
                  value: s,
                  child: Text(_sortLabel(l10n, s)),
                ),
          ],
          onChanged: (s) {
            if (s != null) goTo(q.withSort(s));
          },
        ),
        if (cost)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('stock_parameters'),
              onPressed: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                router.go(
                  _parametersDefinition
                      .toQuery()
                      .toUri(analyticsExplorePath)
                      .toString(),
                );
              },
              child: Text(l10n.inventoryStockParameters),
            ),
          ),
      ],
    );
  }
}

/// Explorar with the inventory measures by warehouse and the stock options at
/// the server's defaults, shown so they can be changed (FR-006).
const _parametersDefinition = ExploreDefinition(
  measures: [
    api.MeasureKey.onHand,
    api.MeasureKey.daysOfCover,
    api.MeasureKey.suggestedQuantity,
    api.MeasureKey.deadStockQuantity,
  ],
  dimensions: [api.DimensionKey.warehouse],
  stock: StockOptionsChoice(
    velocityDays: 90,
    deadDays: 180,
    slowCoverDays: 180,
  ),
);

String _sortLabel(AppLocalizations l10n, StockSort s) {
  final name = switch (s) {
    StockSort.codeAsc || StockSort.codeDesc => l10n.inventoryStockColumnCode,
    StockSort.onHandAsc ||
    StockSort.onHandDesc => l10n.inventoryStockColumnOnHand,
    StockSort.lastMovementAsc ||
    StockSort.lastMovementDesc => l10n.analyticsColStockLastMovement,
    StockSort.valueDesc || StockSort.valueAsc => l10n.analyticsColStockValue,
    StockSort.coverAsc ||
    StockSort.coverDesc => l10n.inventoryStockColumnCoverage,
    StockSort.suggestedDesc ||
    StockSort.suggestedAsc => l10n.analyticsColStockSuggested,
    StockSort.nameAsc || StockSort.nameDesc => l10n.inventoryStockColumnProduct,
  };
  return s.wire.startsWith('-')
      ? l10n.analyticsExploreSortDescending(name)
      : l10n.analyticsExploreSortAscending(name);
}

/// Al día (US2): a day from the stock history's start to today; "Hoy" clears
/// it.
class _AsOfField extends ConsumerWidget {
  const _AsOfField({required this.query, required this.onChanged});

  final StockAnalyticsQuery query;
  final ValueChanged<StockAnalyticsQuery> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final today = ref.watch(analyticsTodayProvider);
    final asOf = query.asOf;

    Future<void> pick() async {
      final current = query.day(today);
      final picked = await showDatePicker(
        context: context,
        initialDate: current.isBefore(kStockHistoryStart)
            ? kStockHistoryStart
            : current,
        firstDate: kStockHistoryStart,
        lastDate: today,
      );
      if (picked == null || !context.mounted) return;
      onChanged(
        query.withAsOf(DateUtils.isSameDay(picked, today) ? null : picked),
      );
    }

    return InkWell(
      key: const Key('stock_as_of'),
      onTap: pick,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.inventoryStockFilterAsOf,
          suffixIcon: asOf == null
              ? const Icon(Icons.calendar_today_outlined)
              : TextButton(
                  key: const Key('stock_as_of_today'),
                  onPressed: () => onChanged(query.withAsOf(null)),
                  child: Text(l10n.analyticsPeriodToday),
                ),
        ),
        child: asOf == null
            ? Text(l10n.analyticsPeriodToday)
            : TimestampText.inherit(fmt.display.date(asOf)),
      ),
    );
  }
}
