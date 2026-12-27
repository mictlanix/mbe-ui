import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/widgets/catalog_action_icons.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/product_list_item.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_settings.dart';
import 'package:mbe_ui/features/commissions/presentation/settings/product_label_dialog.dart';
import 'package:mbe_ui/features/commissions/presentation/settings/product_labels_controller.dart';
import 'package:mbe_ui/features/commissions/presentation/settings/settings_scaffold.dart';
import 'package:mbe_ui/features/commissions/presentation/shared/commission_label_dropdown.dart';
import 'package:mbe_ui/features/commissions/presentation/shared/commission_lookups.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Productos: the products that have a commission label (spec 078 FR-016,
/// research R10). The endpoint has no text search, so the filter row has no
/// search box; the Etiqueta and Producto facets live in the filter drawer.
/// Server-side paging, 20 a page. "+ Asignar etiqueta" and the row's edit
/// are PUTs (Update); removing the label needs Delete, inside the dialog.
class CommissionProductLabelsSection extends ConsumerStatefulWidget {
  const CommissionProductLabelsSection({super.key});

  @override
  ConsumerState<CommissionProductLabelsSection> createState() =>
      _CommissionProductLabelsSectionState();
}

class _CommissionProductLabelsSectionState
    extends ConsumerState<CommissionProductLabelsSection> {
  /// The Producto facet's display text; the controller only keeps its id.
  String? _productName;

  void _openSheet() {
    final l10n = AppLocalizations.of(context)!;
    final controller = ref.read(productLabelsControllerProvider.notifier);
    showCatalogFilterSheet<_LabelFilters>(
      context,
      title: l10n.filtersButton,
      clearAllLabel: l10n.clearAllFilters,
      applyLabel: l10n.applyFilters,
      initial: (
        labelId: controller.labelId,
        productId: controller.productId,
        productName: _productName,
      ),
      cleared: (labelId: null, productId: null, productName: null),
      onApply: (applied) {
        setState(() => _productName = applied.productName);
        controller.setFilters(
          labelId: applied.labelId,
          productId: applied.productId,
        );
      },
      builder: (draft, onChanged) =>
          _FiltersPanel(filters: draft, onChanged: onChanged),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final access = ref.watch(accessControlProvider);
    // Commissions (112) Update: assigning a label is a PUT.
    final canUpdate = access.can(
      SystemObject.commissionsBySalesPerson,
      AccessRight.update,
    );
    final controller = ref.read(productLabelsControllerProvider.notifier);
    final state = ref.watch(productLabelsControllerProvider);
    final filterCount =
        (controller.labelId != null ? 1 : 0) +
        (controller.productId != null ? 1 : 0);
    final labelNames = {
      for (final l in ref.watch(commissionLabelsProvider).value ?? const [])
        l.id: l.name,
    };

    return CommissionSettingsScaffold(
      section: CommissionSettingsSection.products,
      actions: [
        if (canUpdate)
          FilledButton(
            key: const Key('commission_assign_label_button'),
            onPressed: () => showCommissionProductLabelDialog(context),
            child: Text(l10n.commissionAssignLabelAction),
          ),
      ],
      filters: [
        Badge.count(
          count: filterCount,
          isLabelVisible: filterCount > 0,
          child: IconButton.outlined(
            key: const Key('commission_products_filter_button'),
            icon: const Icon(Icons.tune),
            tooltip: l10n.filtersTooltip,
            onPressed: _openSheet,
          ),
        ),
      ],
      body: CatalogListStateView<CommissionProductLabel>(
        state: state.whenData(
          (v) => CatalogPage(
            items: v.page.items,
            total: v.page.total,
            pageIndex: v.pageIndex,
            pageSize: commissionProductLabelsPageSize,
          ),
        ),
        isFiltered: filterCount > 0,
        emptyMessage: l10n.commissionProductLabelsEmpty,
        createLabel: canUpdate ? l10n.commissionAssignLabelAction : null,
        onCreate: canUpdate
            ? () => showCommissionProductLabelDialog(context)
            : null,
        clearFiltersLabel: l10n.clearFiltersButton,
        onClearFilters: () {
          setState(() => _productName = null);
          controller.clearFilters();
        },
        retryLabel: l10n.retryButton,
        onRetry: () => ref.invalidate(productLabelsControllerProvider),
        onData: (page) => DataTableView<CommissionProductLabel>(
          key: const Key('commission_product_labels_table'),
          columns: [
            DataTableColumn.text(
              label: l10n.columnCode,
              size: ColumnSize.S,
              text: (p) => p.productCode,
            ),
            DataTableColumn.text(
              label: l10n.commissionProductLabelProduct,
              size: ColumnSize.L,
              text: (p) => p.productName,
            ),
            DataTableColumn.text(
              label: l10n.commissionProductLabelLabel,
              size: ColumnSize.M,
              text: (p) =>
                  labelNames[p.labelId] ??
                  entityRef(l10n, EntityKind.label, p.labelId),
            ),
          ],
          rows: page.items,
          pagination: page,
          onPageChanged: controller.setPage,
          rowActionsBuilder: (context, p) => buildCatalogRowActions(
            editTooltip: l10n.editActionTooltip,
            editKey: Key('commission_product_label_edit_${p.productId}'),
            onEdit: canUpdate
                ? () => showCommissionProductLabelDialog(context, existing: p)
                : null,
          ),
        ),
      ),
    );
  }
}

/// What the drawer edits. The product's name is kept only to show it.
typedef _LabelFilters = ({int? labelId, int? productId, String? productName});

/// The drawer's Etiqueta and Producto facets.
class _FiltersPanel extends ConsumerWidget {
  const _FiltersPanel({required this.filters, required this.onChanged});

  final _LabelFilters filters;
  final ValueChanged<_LabelFilters> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Padding(
      padding: EdgeInsets.all(spacing.cardPadding),
      child: FilterFieldGrid(
        children: [
          CommissionLabelDropdown(
            key: const Key('commission_products_label_filter'),
            label: l10n.commissionLabelFilterLabel,
            value: filters.labelId,
            allowClear: true,
            onChanged: (labelId) => onChanged((
              labelId: labelId,
              productId: filters.productId,
              productName: filters.productName,
            )),
          ),
          WideFilterField(
            child: CatalogEntityPicker<ProductListItem>(
              key: const Key('commission_products_product_filter'),
              label: l10n.commissionProductFilterLabel,
              initialDisplayText: filters.productId == null
                  ? null
                  : filters.productName,
              displayStringForOption: (p) => p.name,
              optionsBuilder: (query) async {
                final trimmed = query.trim();
                if (trimmed.isEmpty) return const [];
                final result = await ref
                    .read(productRepositoryProvider)
                    .list(
                      search: trimmed,
                      status: EntityStatus.active,
                      limit: 10,
                    );
                return result.items;
              },
              onSelected: (p) => onChanged((
                labelId: filters.labelId,
                productId: p.productId,
                productName: p.name,
              )),
              optionImageUrl: (p) => p.photo,
              optionSubtitle: (p) => p.code,
            ),
          ),
        ],
      ),
    );
  }
}
