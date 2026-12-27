import 'package:data_table_2/data_table_2.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/date_range_filter_chip.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/record_supplier_payment_dialog.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_availability.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_status_chip.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_filter.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_list_controller.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_paths.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_filter.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';
import 'package:mbe_ui/core/design/design_theme_extensions.dart';

/// Pagos a proveedores: the payments the server returns, newest first (spec
/// 082 US2, contracts/ui-contract.md "List"). Gated by SupplierPayment
/// (SystemObject 21) read, at the route.
///
/// A payment is never edited, so a row has no icons and its tap opens the
/// detail screen (§VI document reading). The endpoint has no free-text search,
/// so the filter row has no search box.
class SupplierPaymentsListScreen extends ConsumerWidget {
  const SupplierPaymentsListScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final filter = SupplierPaymentsFilter.fromQuery(query);
    final pageAsync = ref.watch(supplierPaymentsListControllerProvider(filter));
    final fmt = ref.watch(formattersProvider);
    final compact = LayoutBreakpoints.isCompact(context);
    final canRecord = SupplierPaymentAvailability(
      access: ref.watch(accessControlProvider),
    ).canRecord;
    final clearedPath = const ListQuery()
        .toUri(supplierPaymentsPath)
        .toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.fieldGapVertical,
      children: [
        CatalogFilterBar(
          filters: [
            Badge.count(
              count: filter.activeFilterCount,
              isLabelVisible: filter.activeFilterCount > 0,
              child: IconButton.outlined(
                key: const Key('supplier_payments_filters'),
                icon: const Icon(Icons.tune),
                tooltip: l10n.filtersTooltip,
                onPressed: () => showCatalogFilterSheet<ListQuery>(
                  context,
                  title: l10n.filtersButton,
                  clearAllLabel: l10n.clearAllFilters,
                  applyLabel: l10n.applyFilters,
                  initial: query.copyWith(pageIndex: 0),
                  cleared: const ListQuery(),
                  onApply: (applied) => context.go(
                    applied.toUri(supplierPaymentsPath).toString(),
                  ),
                  builder: (draft, onChanged) => _SupplierPaymentsFiltersPanel(
                    query: draft,
                    onChanged: onChanged,
                  ),
                ),
              ),
            ),
          ],
          actions: [
            // SupplierPayment (21) create. The short label keeps the button on
            // one line at the Compact tier.
            if (canRecord)
              FilledButton.icon(
                key: const Key('supplier_payments_new'),
                onPressed: () async {
                  final recorded = await showRecordSupplierPaymentDialog(
                    context,
                  );
                  if (recorded != null && context.mounted) {
                    context.push(supplierPaymentPath(recorded.id));
                  }
                },
                icon: const Icon(Icons.add),
                label: Text(
                  compact
                      ? l10n.supplierPaymentRecordActionShort
                      : l10n.supplierPaymentRecordAction,
                ),
              ),
          ],
        ),
        Expanded(
          child: CatalogListStateView<SupplierPaymentSummary>(
            state: pageAsync,
            isFiltered: filter.isNarrowed,
            emptyMessage: l10n.supplierPaymentEmpty,
            clearFiltersLabel: l10n.clearFiltersButton,
            onClearFilters: () => context.go(clearedPath),
            retryLabel: l10n.retryButton,
            onRetry: () =>
                ref.invalidate(supplierPaymentsListControllerProvider(filter)),
            onData: (page) => DataTableView<SupplierPaymentSummary>(
              key: const Key('supplier_payments_table'),
              columns: [
                DataTableColumn(
                  label: l10n.supplierPaymentColNumber,
                  size: ColumnSize.S,
                  cellBuilder: (context, p) => RecordIdText(
                    '${p.id}',
                    key: Key('supplier_payment_number_${p.id}'),
                  ),
                ),
                DataTableColumn.timestamp(
                  label: l10n.supplierPaymentColDate,
                  size: ColumnSize.S,
                  text: (p) => fmt.display.date(p.date),
                ),
                // Truncated with a tooltip.
                DataTableColumn.text(
                  label: l10n.supplierPaymentColSupplier,
                  size: ColumnSize.L,
                  text: (p) {
                    final name = p.supplierName;
                    return name == null || name.isEmpty
                        ? entityRef(l10n, EntityKind.supplier, p.supplierId)
                        : name;
                  },
                ),
                DataTableColumn.text(
                  label: l10n.supplierPaymentColMethod,
                  size: ColumnSize.M,
                  text: (p) => paymentMethodLabel(l10n, p.method),
                ),
                if (!compact)
                  DataTableColumn.text(
                    label: l10n.supplierPaymentColReference,
                    size: ColumnSize.M,
                    text: (p) => p.reference ?? emptyValuePlaceholder,
                  ),
                // Never truncated: amounts and status.
                DataTableColumn(
                  label: l10n.supplierPaymentColAmount,
                  size: ColumnSize.M,
                  numeric: true,
                  cellBuilder: (context, p) => Text(
                    fmt.display.currency(p.amount.toString()),
                    key: Key('supplier_payment_amount_${p.id}'),
                    softWrap: false,
                  ),
                ),
                DataTableColumn(
                  label: l10n.supplierPaymentColCredit,
                  size: ColumnSize.M,
                  numeric: true,
                  cellBuilder: (context, p) => Text(
                    // At the Compact tier the credit shows only above 0.
                    compact && p.credit <= Decimal.zero
                        ? ''
                        : fmt.display.currency(p.credit.toString()),
                    key: Key('supplier_payment_credit_${p.id}'),
                    softWrap: false,
                  ),
                ),
                DataTableColumn(
                  label: l10n.supplierPaymentColStatus,
                  fixedWidth: statusColumnWidth(context, [
                    for (final s in SupplierPaymentStatus.values)
                      supplierPaymentStatusLabel(l10n, s),
                  ]),
                  cellBuilder: (context, p) =>
                      SupplierPaymentStatusChip(status: p.status),
                ),
              ],
              rows: page.items,
              pagination: page,
              onPageChanged: (pageIndex) => context.go(
                query
                    .copyWith(pageIndex: pageIndex)
                    .toUri(supplierPaymentsPath)
                    .toString(),
              ),
              onRowTap: (p) => context.push(supplierPaymentPath(p.id)),
            ),
          ),
        ),
      ],
    );
  }
}

/// The drawer's facets (research R5): Proveedor, Método, Estado, Sucursal and
/// the date range. Each change writes the URL and returns to the first page.
class _SupplierPaymentsFiltersPanel extends ConsumerWidget {
  const _SupplierPaymentsFiltersPanel({
    required this.query,
    required this.onChanged,
  });

  final ListQuery query;
  final ValueChanged<ListQuery> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(accessControlProvider);
    // Suppliers (3) and Facilities (29) read: each picker lists its catalog.
    final canReadSuppliers = access.can(
      SystemObject.suppliers,
      AccessRight.read,
    );
    final canReadFacilities = access.can(
      SystemObject.facilities,
      AccessRight.read,
    );
    final filter = SupplierPaymentsFilter.fromQuery(query);
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final supplierId = filter.supplierId;
    final facilityId = filter.facilityId;
    final supplierName = supplierId == null || !canReadSuppliers
        ? null
        : ref.watch(supplierDisplayNameProvider(supplierId)).value;
    final facilityName = facilityId == null || !canReadFacilities
        ? null
        : ref.watch(facilityDisplayNameProvider(facilityId)).value;

    Widget facet(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.sm,
      children: [
        Text(label, style: theme.textTheme.titleSmall),
        child,
      ],
    );

    return FilterFieldGrid(
      children: [
        if (canReadSuppliers)
          WideFilterField(
            child: CatalogEntityPicker<SupplierListItem>(
              key: const Key('supplier_payments_supplier_filter'),
              label: l10n.supplierPaymentFacetSupplier,
              // As supplierDisplayNameProvider names it, for the initial text.
              displayStringForOption: (s) => '${s.code} — ${s.name}',
              optionsBuilder: (search) async {
                final result = await ref
                    .read(supplierRepositoryProvider)
                    .list(search: search.isEmpty ? null : search);
                return result.items;
              },
              onSelected: (s) =>
                  onChanged(query.withFacet('supplier', '${s.supplierId}')),
              initialDisplayText:
                  supplierName ??
                  (supplierId == null
                      ? null
                      : entityRef(l10n, EntityKind.supplier, supplierId)),
            ),
          ),
        DropdownButtonFormField<int?>(
          key: Key('supplier_payments_method_filter_${filter.method}'),
          style: Theme.of(context).dropdownValue,
          initialValue: filter.method,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.supplierPaymentFacetMethod,
          ),
          items: [
            DropdownMenuItem<int?>(
              value: null,
              child: Text(l10n.supplierPaymentFilterAll),
            ),
            for (final method in PaymentMethod.values)
              DropdownMenuItem<int?>(
                value: method.code,
                child: Text(paymentMethodLabel(l10n, method.code)),
              ),
          ],
          onChanged: (code) => onChanged(
            query.withFacet('method', code == null ? null : '$code'),
          ),
        ),
        facet(
          l10n.supplierPaymentFacetStatus,
          Wrap(
            key: const Key('supplier_payments_status_filter'),
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              ChoiceChip(
                key: const Key('supplier_payments_status_all'),
                label: Text(l10n.supplierPaymentFilterAll),
                selected: filter.status == null,
                onSelected: (_) => onChanged(query.withFacet('status', null)),
              ),
              for (final status in SupplierPaymentStatus.values)
                ChoiceChip(
                  key: Key('supplier_payments_status_${status.name}'),
                  label: Text(supplierPaymentStatusLabel(l10n, status)),
                  selected: filter.status == status,
                  onSelected: (_) =>
                      onChanged(query.withFacet('status', status.name)),
                ),
            ],
          ),
        ),
        // Every reader sees every facility: the server has no limit here.
        if (canReadFacilities)
          WideFilterField(
            child: CatalogEntityPicker<FacilityListItem>(
              key: const Key('supplier_payments_facility_filter'),
              label: l10n.supplierPaymentFacetFacility,
              displayStringForOption: (f) => f.name,
              optionsBuilder: (search) async {
                final result = await ref
                    .read(facilityRepositoryProvider)
                    .list(search: search.isEmpty ? null : search);
                return result.items;
              },
              onSelected: (f) =>
                  onChanged(query.withFacet('facility', '${f.facilityId}')),
              initialDisplayText:
                  facilityName ??
                  (facilityId == null
                      ? null
                      : entityRef(l10n, EntityKind.facility, facilityId)),
            ),
          ),
        facet(
          l10n.supplierPaymentFacetDate,
          DateRangeFilterChip(
            key: const Key('supplier_payments_date_filter'),
            from: filter.from,
            to: filter.to,
            isToday: false,
            onChanged: (range) => onChanged(
              query
                  .withFacet('from', encodePaymentsDateFacet(range.start))
                  .withFacet('to', encodePaymentsDateFacet(range.end)),
            ),
            onClear: () =>
                onChanged(query.withFacet('from', null).withFacet('to', null)),
          ),
        ),
      ],
    );
  }
}
