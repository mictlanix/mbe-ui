import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/applied_filter_field.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_export_button.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_suppliers_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/invoicing_section.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/purchases_section.dart';
import 'package:mbe_ui/features/analytics/presentation/range_period_chips.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/product_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_controller.dart'
    show kardexProductLabelProvider;
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Fiscal y proveedores (spec 091, contracts/ui-contract.md): Facturación
/// and Compras por proveedor, each present only with its family's rights
/// (the page needs one of them, see `_routeGate`). One vertical scroll at
/// every width; its period chips sit inline in the strip (the §VI exception
/// they share with Tablero and Cliente 360).
///
/// The period, branch, issuer and the Compras choices live in the address
/// (`from`, `to`, `facility`, `issuer`, `group`, `product`,
/// `supplier`); every change replaces it.
class FiscalSuppliersScreen extends ConsumerWidget {
  const FiscalSuppliersScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = Theme.of(context).spacing;
    final today = ref.watch(analyticsTodayProvider);
    final access = ref.watch(accessControlProvider);
    final q = FiscalSuppliersQuery.fromQuery(query, today);
    final showInvoicing = holdsFiscalFamily(access);
    final showPurchases = holdsPurchasesFamily(access);

    void apply(FiscalSuppliersQuery next) => context.replace(
      next.toQuery(today).toUri(analyticsFiscalPath).toString(),
    );

    final bar = CatalogFilterBar(
      filters: [
        _PeriodChips(query: q, onChanged: apply),
        _FiltersButton(
          query: q,
          showIssuer: showInvoicing,
          showPurchases: showPurchases,
          onChanged: apply,
        ),
        FiscalExportButton(
          query: q,
          showInvoicing: showInvoicing,
          showPurchases: showPurchases,
        ),
      ],
    );

    return SingleChildScrollView(
      key: const Key('fiscal_scroll'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          bar,
          Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.cardPadding,
              spacing.xs,
              spacing.cardPadding,
              spacing.sectionGap,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: spacing.sectionGap,
              children: [
                _ScopeLines(
                  query: q,
                  showInvoicing: showInvoicing,
                  showPurchases: showPurchases,
                ),
                if (showInvoicing) InvoicingSection(query: q),
                if (showPurchases)
                  PurchasesSection(
                    query: q,
                    onGroupBy: (g) => apply(q.copyWith(groupBy: g)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The period chips: Mes pasado (the default), Este año and Últimos 12
/// meses, and Personalizado. A picked range is validated as Tablero does
/// (085 FR-007): a refused one leaves the period as it is.
class _PeriodChips extends ConsumerWidget {
  const _PeriodChips({required this.query, required this.onChanged});

  final FiscalSuppliersQuery query;
  final ValueChanged<FiscalSuppliersQuery> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final today = ref.watch(analyticsTodayProvider);
    final lastMonth = FiscalSuppliersQuery.defaultRange(today);
    final (yearStart, yearEnd) = const DashboardChoice(
      period: PresetPeriod(PeriodPreset.thisYear),
    ).resolve(today);
    // The 1st of the month 11 months back, to today, as Cliente 360's.
    final last12 = (
      start: DateTime(today.year, today.month - 11, 1),
      end: DateTime(today.year, today.month, today.day),
    );

    return RangePeriodChips(
      keyPrefix: 'fiscal_period',
      start: query.start,
      end: query.end,
      presets: [
        (
          key: 'lastMonth',
          label: l10n.analyticsPeriodLastMonth,
          start: lastMonth.start,
          end: lastMonth.end,
        ),
        (
          key: 'year',
          label: l10n.analyticsPeriodThisYear,
          start: yearStart,
          end: yearEnd,
        ),
        (
          key: 'last12',
          label: l10n.customer360PeriodLast12,
          start: last12.start,
          end: last12.end,
        ),
      ],
      onChanged: (start, end) {
        final problem = DashboardChoice(
          period: CustomPeriod(start, end),
        ).validate();
        if (problem != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              key: const Key('fiscal_period_problem'),
              content: Text(switch (problem) {
                PeriodProblem.endBeforeStart =>
                  l10n.analyticsPeriodEndBeforeStart,
                PeriodProblem.tooLong => l10n.analyticsPeriodTooLong,
              }),
            ),
          );
          return;
        }
        onChanged(query.copyWith(start: start, end: end));
      },
    );
  }
}

/// The scope line (the period) and, when the server limited the scope to
/// the user's branch although no branch was asked for, "Solo tu sucursal".
class _ScopeLines extends ConsumerWidget {
  const _ScopeLines({
    required this.query,
    required this.showInvoicing,
    required this.showPurchases,
  });

  final FiscalSuppliersQuery query;
  final bool showInvoicing;
  final bool showPurchases;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final d = ref.watch(formattersProvider).display;
    // The server echoes the facility it scoped to. simplified: read from the
    // invoicing summary, or from Compras for a user without Facturación.
    final served = showInvoicing
        ? ref
              .watch(invoicingSummaryProvider(query.invoicingKey))
              .value
              ?.servedFacility
        : showPurchases
        ? ref
              .watch(
                purchasesTableProvider(
                  query.purchasesKey,
                  holdsCost(ref.watch(accessControlProvider)),
                ),
              )
              .value
              ?.servedFacility
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.fiscalScopeLine(d.date(query.start), d.date(query.end)),
          key: const Key('fiscal_scope'),
        ),
        if (query.facilityId == null && served != null)
          Text(
            l10n.fiscalBranchOnly,
            key: const Key('fiscal_branch_caption'),
            style: theme.textTheme.bodySmall,
          ),
      ],
    );
  }
}

/// The filters button, badged with how many filters are set: Sucursal for a
/// user who sees more than one branch, and Emisor when there is more than
/// one to choose (FR-004). Absent when it would hold nothing.
class _FiltersButton extends ConsumerWidget {
  const _FiltersButton({
    required this.query,
    required this.showIssuer,
    required this.showPurchases,
    required this.onChanged,
  });

  final FiscalSuppliersQuery query;
  final bool showIssuer;
  final bool showPurchases;
  final ValueChanged<FiscalSuppliersQuery> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(accessControlProvider);
    // Compras' product and supplier choices list their catalogs, so each
    // needs Products (0) or Suppliers (3) read; one already in the address
    // stays removable.
    final offersProduct =
        showPurchases &&
        (access.can(SystemObject.products, AccessRight.read) ||
            query.productId != null);
    final offersSupplier =
        showPurchases &&
        (access.can(SystemObject.suppliers, AccessRight.read) ||
            query.supplierId != null);
    final wide = ref.watch(accountsScopeProvider) is WideAccountsScope;
    final issuers = showIssuer
        ? ref.watch(fiscalIssuersProvider(query.periodKey)).value
        : null;
    final offersIssuer =
        showIssuer && ((issuers?.length ?? 0) > 1 || query.issuer != null);
    if (!wide && !offersIssuer && !offersProduct && !offersSupplier) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context)!;
    final count =
        (query.facilityId == null ? 0 : 1) +
        (query.issuer == null ? 0 : 1) +
        (query.productId == null ? 0 : 1) +
        (query.supplierId == null ? 0 : 1);
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: IconButton.outlined(
        key: const Key('fiscal_filters'),
        icon: const Icon(Icons.tune),
        tooltip: l10n.filtersTooltip,
        onPressed: () => showCatalogFilterSheet(
          context,
          title: l10n.filtersButton,
          clearAllLabel: l10n.clearAllFilters,
          applyLabel: l10n.applyFilters,
          onClearAll: () => onChanged(
            query.copyWith(
              facilityId: null,
              issuer: null,
              productId: null,
              supplierId: null,
            ),
          ),
          builder: (_) => CurrentListQueryBuilder(
            builder: (context, current) => _FiltersPanel(
              query: FiscalSuppliersQuery.fromQuery(
                current,
                ref.read(analyticsTodayProvider),
              ),
              showBranch: wide,
              showIssuer: offersIssuer,
              showProduct: offersProduct,
              showSupplier: offersSupplier,
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
  }
}

class _FiltersPanel extends ConsumerWidget {
  const _FiltersPanel({
    required this.query,
    required this.showBranch,
    required this.showIssuer,
    required this.showProduct,
    required this.showSupplier,
    required this.onChanged,
  });

  final FiscalSuppliersQuery query;
  final bool showBranch;
  final bool showIssuer;
  final bool showProduct;
  final bool showSupplier;
  final ValueChanged<FiscalSuppliersQuery> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final access = ref.watch(accessControlProvider);
    // 29: Facilities read lists the branches.
    final canPick = access.can(SystemObject.facilities, AccessRight.read);
    final facilityId = query.facilityId;
    final issuers =
        ref.watch(fiscalIssuersProvider(query.periodKey)).value ?? const [];
    // A chosen issuer stays listed even when the period no longer has it.
    final options = [
      ...issuers,
      if (query.issuer case final rfc?)
        if (!issuers.any((i) => i.rfc == rfc)) (rfc: rfc, name: rfc),
    ];

    return FilterFieldGrid(
      children: [
        if (showBranch && canPick)
          WideFilterField(
            child: Row(
              spacing: spacing.sm,
              children: [
                Expanded(
                  child: CatalogEntityPicker<FacilityListItem>(
                    key: const Key('fiscal_facility'),
                    label: l10n.analyticsBranch,
                    displayStringForOption: (f) => f.name,
                    optionsBuilder: (search) async {
                      final result = await ref
                          .read(facilityRepositoryProvider)
                          .list(search: search.isEmpty ? null : search);
                      return result.items;
                    },
                    onSelected: (f) =>
                        onChanged(query.copyWith(facilityId: f.facilityId)),
                    initialDisplayText: facilityId == null
                        ? l10n.analyticsAllBranches
                        : ref
                                  .watch(
                                    facilityDisplayNameProvider(facilityId),
                                  )
                                  .value ??
                              entityRef(l10n, EntityKind.facility, facilityId),
                  ),
                ),
                if (facilityId != null)
                  TextButton(
                    key: const Key('fiscal_facility_all'),
                    onPressed: () =>
                        onChanged(query.copyWith(facilityId: null)),
                    child: Text(l10n.analyticsAllBranches),
                  ),
              ],
            ),
          )
        else if (showBranch && facilityId != null)
          WideFilterField(
            child: AppliedFilterField(
              key: const Key('fiscal_facility_applied'),
              label: l10n.analyticsBranch,
              value: entityRef(l10n, EntityKind.facility, facilityId),
              removeTooltip: l10n.removeFilterTooltip,
              onRemove: () => onChanged(query.copyWith(facilityId: null)),
            ),
          ),
        if (showIssuer)
          WideFilterField(
            // A form field keeps its own value; re-keying it on the issuer
            // makes it follow one cleared from outside.
            child: KeyedSubtree(
              key: ValueKey(('issuer', query.issuer)),
              child: DropdownButtonFormField<String?>(
                key: const Key('fiscal_issuer'),
                style: Theme.of(context).dropdownValue,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.fiscalFilterIssuer),
                initialValue: query.issuer,
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(l10n.fiscalFilterAllIssuers),
                  ),
                  for (final (:rfc, :name) in options)
                    DropdownMenuItem(
                      value: rfc,
                      child: Text(
                        name == rfc ? rfc : '$rfc — $name',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (rfc) => onChanged(query.copyWith(issuer: rfc)),
              ),
            ),
          ),
        if (showProduct) _productField(context, ref),
        if (showSupplier) _supplierField(context, ref),
      ],
    );
  }
}

extension on _FiltersPanel {
  /// Producto: a picker of purchasable products, the chosen one by its
  /// "{code} {name}" (the Kardex's label), removable.
  Widget _productField(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final id = query.productId;
    final canPick = ref
        .watch(accessControlProvider)
        .can(SystemObject.products, AccessRight.read);
    final label = id == null
        ? null
        : (canPick ? ref.watch(kardexProductLabelProvider(id)).value : null) ??
              entityRef(l10n, EntityKind.product, id);
    if (!canPick && id != null) {
      return WideFilterField(
        child: AppliedFilterField(
          key: const Key('fiscal_product_applied'),
          label: l10n.fiscalFilterProduct,
          value: label!,
          removeTooltip: l10n.removeFilterTooltip,
          onRemove: () => onChanged(query.copyWith(productId: null)),
        ),
      );
    }
    return WideFilterField(
      child: Row(
        spacing: spacing.sm,
        children: [
          Expanded(
            child: CatalogEntityPicker<ProductListItem>(
              key: const Key('fiscal_product'),
              label: l10n.fiscalFilterProduct,
              displayStringForOption: (p) => p.name,
              optionImageUrl: (p) => p.photo,
              optionSubtitle: (p) => p.code,
              optionsBuilder: (search) async =>
                  (await ref
                          .read(productRepositoryProvider)
                          .list(
                            search: search.isEmpty ? null : search,
                            purchasable: true,
                            status: null,
                            limit: 10,
                          ))
                      .items,
              onSelected: (p) =>
                  onChanged(query.copyWith(productId: p.productId)),
              initialDisplayText: label,
            ),
          ),
          if (id != null)
            IconButton(
              key: const Key('fiscal_product_clear'),
              icon: const Icon(Icons.close),
              tooltip: l10n.removeFilterTooltip,
              onPressed: () => onChanged(query.copyWith(productId: null)),
            ),
        ],
      ),
    );
  }

  /// Proveedor: a picker of suppliers, the chosen one by name, removable.
  Widget _supplierField(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final id = query.supplierId;
    final canPick = ref
        .watch(accessControlProvider)
        .can(SystemObject.suppliers, AccessRight.read);
    final label = id == null
        ? null
        : (canPick ? ref.watch(supplierDisplayNameProvider(id)).value : null) ??
              entityRef(l10n, EntityKind.supplier, id);
    if (!canPick && id != null) {
      return WideFilterField(
        child: AppliedFilterField(
          key: const Key('fiscal_supplier_applied'),
          label: l10n.fiscalFilterSupplier,
          value: label!,
          removeTooltip: l10n.removeFilterTooltip,
          onRemove: () => onChanged(query.copyWith(supplierId: null)),
        ),
      );
    }
    return WideFilterField(
      child: Row(
        spacing: spacing.sm,
        children: [
          Expanded(
            child: CatalogEntityPicker<SupplierListItem>(
              key: const Key('fiscal_supplier'),
              label: l10n.fiscalFilterSupplier,
              // As supplierDisplayNameProvider names it.
              displayStringForOption: (s) => '${s.code} — ${s.name}',
              optionsBuilder: (search) async {
                final result = await ref
                    .read(supplierRepositoryProvider)
                    .list(search: search.isEmpty ? null : search);
                return result.items;
              },
              onSelected: (s) =>
                  onChanged(query.copyWith(supplierId: s.supplierId)),
              initialDisplayText: label,
            ),
          ),
          if (id != null)
            IconButton(
              key: const Key('fiscal_supplier_clear'),
              icon: const Icon(Icons.close),
              tooltip: l10n.removeFilterTooltip,
              onPressed: () => onChanged(query.copyWith(supplierId: null)),
            ),
        ],
      ),
    );
  }
}
