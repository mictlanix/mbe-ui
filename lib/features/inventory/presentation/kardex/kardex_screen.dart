import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/date_range_filter_chip.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/warehouse_repository_impl.dart';
import 'package:mbe_ui/features/inventory/presentation/inventory_product_picker.dart';
import 'package:mbe_ui/features/catalog/domain/entities/warehouse.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_body.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_controller.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';
import 'package:mbe_ui/features/inventory/presentation/shared/inventory_name_cells.dart';
import 'package:mbe_ui/features/inventory/presentation/shared/inventory_warehouse_options.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';

const kardexPath = '/inventory/kardex';

/// The Kardex as its own pushed page, for screens outside the shell (the
/// product view's "Ver kardex"): pushing the shell branch from there would
/// put a second shell on the root navigator.
const kardexPagePath = '$kardexPath/view';

/// The Kardex: one product's movements in one warehouse over a date range
/// (spec 071 US3; spec 087 US4 reads the analytics kardex, valued and paged
/// by the server; contracts/ui-contract.md "Kardex"). Gated by Kardex
/// (SystemObject 32) read.
///
/// Read-only. The product, warehouse and range live in the URL and are
/// picked in the filter sheet; a facts strip above the table always shows
/// them (research R2). A movement whose document has a screen the user can
/// read opens it on tap (FR-011).
class KardexScreen extends ConsumerStatefulWidget {
  const KardexScreen({super.key, required this.selection, this.pushed = false});

  final KardexSelection selection;

  /// Shown at [kardexPagePath] over the screen that pushed it: its own app
  /// bar with back, and selection changes replace this page instead of
  /// going to the tab.
  final bool pushed;

  @override
  ConsumerState<KardexScreen> createState() => _KardexScreenState();
}

class _KardexScreenState extends ConsumerState<KardexScreen> {
  void _openSheet() {
    final l10n = AppLocalizations.of(context)!;
    showCatalogFilterSheet<KardexSelection>(
      context,
      title: l10n.filtersButton,
      clearAllLabel: l10n.clearAllFilters,
      applyLabel: l10n.applyFilters,
      initial: widget.selection.copyWith(pageIndex: 0),
      cleared: KardexSelection.initial(),
      onApply: (applied) => _goTo(context, applied, pushed: widget.pushed),
      builder: (draft, onChanged) =>
          _KardexFiltersPanel(selection: draft, onChanged: onChanged),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final selection = widget.selection;
    final access = ref.watch(accessControlProvider);
    // Products (0) read: the sheet's Producto picker.
    final canReadProducts = access.can(SystemObject.products, AccessRight.read);
    // Warehouses (4) read: the sheet's Almacén picker.
    final canReadWarehouses = access.can(
      SystemObject.warehouses,
      AccessRight.read,
    );

    final defaults = KardexSelection.initial();
    final activeFilterCount =
        (selection.productId != null ? 1 : 0) +
        (selection.warehouseId != null ? 1 : 0) +
        (selection.from != defaults.from || selection.to != defaults.to
            ? 1
            : 0);

    // A phone scrolls the whole screen, so the cards two by two never
    // squeeze the table out; the table scrolls sideways inside itself (T029).
    final compact = LayoutBreakpoints.isCompact(context);
    final Widget body;
    switch (selection.state) {
      case KardexSelectionState.incomplete:
        // "Elegir" opens the sheet; it is absent when the sheet has no
        // picker for what is missing.
        final needsProducts = selection.productId == null && !canReadProducts;
        final needsWarehouses =
            selection.warehouseId == null && !canReadWarehouses;
        body = ListEmptyView(
          // What can't be picked names the missing permission (#584).
          message: switch ((needsProducts, needsWarehouses)) {
            (true, true) => l10n.inventoryKardexNoPickersMessage,
            (true, false) => l10n.inventoryKardexNoProductsMessage,
            (false, true) => l10n.inventoryKardexNoWarehousesMessage,
            (false, false) => l10n.inventoryKardexIncompletePrompt,
          },
          createLabel: needsProducts || needsWarehouses
              ? null
              : l10n.inventoryKardexIncompleteButton,
          onCreate: _openSheet,
        );
      case KardexSelectionState.reversed:
        body = _RangeMessage(
          key: const Key('kardex_range_reversed'),
          text: l10n.inventoryKardexRangeReversed,
        );
      case KardexSelectionState.beforeHistory:
        body = _RangeMessage(
          key: const Key('kardex_before_history'),
          text: l10n.analyticsNoDataStockHistory(
            ref.watch(formattersProvider).display.date(kStockHistoryStart),
          ),
        );
      case KardexSelectionState.ready:
        body = KardexReadyView(
          selection: selection,
          onPageChanged: (index) => _goTo(
            context,
            selection.copyWith(pageIndex: index),
            pushed: widget.pushed,
          ),
          sliver: compact,
        );
    }
    final productId = selection.productId;

    final header = <Widget>[
      CatalogFilterBar(
        actions: [
          if (productId != null)
            KardexExportButton(
              selection: selection,
              productLabel: _productLabel(l10n, ref, productId),
              productCode:
                  (canReadProducts
                      ? ref.watch(productByIdProvider(productId)).value?.code
                      : null) ??
                  '$productId',
            ),
        ],
        filters: [
          Badge.count(
            count: activeFilterCount,
            isLabelVisible: activeFilterCount > 0,
            child: IconButton.outlined(
              key: const Key('kardex_filter_button'),
              icon: const Icon(Icons.tune),
              tooltip: l10n.filtersTooltip,
              onPressed: _openSheet,
            ),
          ),
        ],
      ),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: spacing.cardPadding),
        child: _SelectionStrip(selection: selection),
      ),
    ];
    final Widget content = compact
        ? CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: spacing.fieldGapVertical,
                  children: header,
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(height: spacing.fieldGapVertical),
              ),
              if (selection.state == KardexSelectionState.ready)
                body
              else
                SliverFillRemaining(hasScrollBody: false, child: body),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.fieldGapVertical,
            children: [
              ...header,
              Expanded(child: body),
            ],
          );
    if (!widget.pushed) return content;
    // Read-only: no app bar actions (constitution §VI).
    return Scaffold(
      appBar: AppBar(
        leading: const RecordBackButton(fallback: kardexPath),
        title: Text(l10n.navInventoryKardex),
      ),
      body: content,
    );
  }
}

/// Writes [selection] to the URL: the tab goes to itself; the pushed page
/// replaces itself, so the screen under it stays and back returns there.
void _goTo(
  BuildContext context,
  KardexSelection selection, {
  required bool pushed,
}) => pushed
    ? context.replace(selection.toUri(kardexPagePath).toString())
    : context.go(selection.toUri(kardexPath).toString());

/// The product's "{code} {name}", or its kind and id without Products read or when it
/// can't be read.
String _productLabel(AppLocalizations l10n, WidgetRef ref, int productId) {
  // Products (0) read: the name comes from the catalog.
  final canRead = ref
      .watch(accessControlProvider)
      .can(SystemObject.products, AccessRight.read);
  final label = canRead
      ? ref.watch(kardexProductLabelProvider(productId)).value
      : null;
  return label ?? entityRef(l10n, EntityKind.product, productId);
}

/// Producto · Almacén · Rango, always shown (research R2).
class _SelectionStrip extends ConsumerWidget {
  const _SelectionStrip({required this.selection});

  final KardexSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final productId = selection.productId;
    final warehouseId = selection.warehouseId;
    return FactStripRow(
      key: const Key('kardex_selection'),
      facts: [
        CompactField(
          label: l10n.inventoryKardexSelectionProduct,
          child: Text(
            productId == null
                ? emptyValuePlaceholder
                : _productLabel(l10n, ref, productId),
          ),
        ),
        CompactField(
          label: l10n.inventoryKardexSelectionWarehouse,
          child: warehouseId == null
              ? const Text(emptyValuePlaceholder)
              : InventoryWarehouseName(warehouseId: warehouseId),
        ),
        CompactField(
          label: l10n.inventoryKardexSelectionRange,
          child: Text(
            l10n.dateRangeFilterRange(
              fmt.display.date(selection.from),
              fmt.display.date(selection.to),
            ),
          ),
        ),
      ],
      trailing: const SizedBox.shrink(),
    );
  }
}

/// An invalid range's text, shown instead of loading (FR-009).
class _RangeMessage extends StatelessWidget {
  const _RangeMessage({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.screenMargin),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
      ),
    );
  }
}

/// The sheet's facets (spec 071 ui-contract): Producto with Products read,
/// Almacén with Warehouses (4) read, and Rango.
class _KardexFiltersPanel extends ConsumerWidget {
  const _KardexFiltersPanel({required this.selection, required this.onChanged});

  final KardexSelection selection;
  final ValueChanged<KardexSelection> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = selection;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final access = ref.watch(accessControlProvider);
    // Products (0) read: the picker lists products.
    final canReadProducts = access.can(SystemObject.products, AccessRight.read);
    // Warehouses (4) read: the picker lists warehouses.
    final canReadWarehouses = access.can(
      SystemObject.warehouses,
      AccessRight.read,
    );
    final productId = s.productId;
    final warehouseId = s.warehouseId;
    final warehouseName = warehouseId == null || !canReadWarehouses
        ? null
        : ref.watch(warehouseDisplayNameProvider(warehouseId)).value;

    return FilterFieldGrid(
      children: [
        if (canReadProducts)
          WideFilterField(
            child: InventoryProductPicker(
              key: const Key('kardex_product_filter'),
              label: l10n.inventoryKardexFilterProduct,
              onSelected: (p) =>
                  onChanged(s.copyWith(productId: () => p.productId)),
              initialDisplayText: productId == null
                  ? null
                  : _productLabel(l10n, ref, productId),
            ),
          ),
        if (canReadWarehouses)
          WideFilterField(
            child: CatalogEntityPicker<Warehouse>(
              key: const Key('kardex_warehouse_filter'),
              label: l10n.inventoryKardexFilterWarehouse,
              displayStringForOption: (w) => w.name,
              optionSubtitle: (w) => w.facilityName,
              optionsBuilder: (search) => inventoryFilterWarehouseOptions(
                ref.read(warehouseRepositoryProvider),
                search,
              ),
              onSelected: (w) =>
                  onChanged(s.copyWith(warehouseId: () => w.warehouseId)),
              initialDisplayText:
                  warehouseName ??
                  (warehouseId == null
                      ? null
                      : entityRef(l10n, EntityKind.warehouse, warehouseId)),
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing.sm,
          children: [
            Text(
              l10n.inventoryKardexFilterRange,
              style: theme.textTheme.titleSmall,
            ),
            // The real range, never "Hoy"; clearing returns to the last 30
            // days. Any length from the stock history's start (spec 087 R4).
            DateRangeFilterChip(
              from: s.from,
              to: s.to,
              isToday: false,
              firstDate: kStockHistoryStart,
              onChanged: (range) => onChanged(
                s.copyWith(
                  from: DateUtils.dateOnly(range.start),
                  to: DateUtils.dateOnly(range.end),
                ),
              ),
              onClear: () {
                final defaults = KardexSelection.initial();
                onChanged(s.copyWith(from: defaults.from, to: defaults.to));
              },
            ),
          ],
        ),
      ],
    );
  }
}
