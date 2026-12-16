import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/applied_filter_field.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_paths.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The payables summary's filter, from the address (spec 084 data-model
/// "Filter"). Payables are company-wide and have no sales agent, so a stray
/// `agent=` or `facility=` is dropped here, once: the badge, the drawer's
/// URLs and the controller all see the clean filter.
AccountsFilter payablesFilterFrom(ListQuery query) => AccountsFilter.fromQuery(
  query,
).copyWith(salesAgentId: null, facilityId: null);

/// The badged filters button of the payables summary (constitution §VI): it
/// opens the shared filter drawer, and every control inside it writes the
/// address, so Back returns to the same view.
class PayablesFiltersButton extends StatelessWidget {
  const PayablesFiltersButton({super.key, required this.filter});

  final AccountsFilter filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    void goTo(AccountsFilter updated) => context.go(
      updated.onFirstPage().toQuery().toUri(payablesPath).toString(),
    );

    return Badge.count(
      count: filter.activeFilterCount,
      isLabelVisible: filter.activeFilterCount > 0,
      child: IconButton.outlined(
        key: const Key('payables_filters_button'),
        icon: const Icon(Icons.tune),
        tooltip: l10n.filtersTooltip,
        onPressed: () => showCatalogFilterSheet(
          context,
          title: l10n.filtersButton,
          clearAllLabel: l10n.clearAllFilters,
          applyLabel: l10n.applyFilters,
          onClearAll: () => goTo(const AccountsFilter()),
          builder: (_) => CurrentListQueryBuilder(
            builder: (context, currentQuery) => PayablesFiltersPanel(
              filter: payablesFilterFrom(currentQuery),
              onChanged: goTo,
            ),
          ),
        ),
      ),
    );
  }
}

/// The drawer's controls (spec 084 FR-005, research R5): the sort and
/// "overdue only" for everyone, and the supplier facet only with Read on
/// Suppliers (3), because its options come from the supplier catalog. There is
/// no agent and no facility facet: payables are company-wide.
///
/// A supplier already in the address still filters when its control is
/// hidden; it then shows read-only, as "Proveedor #id", with a ✕ (#462).
/// [onChanged] returns the whole new filter; the caller resets the page.
class PayablesFiltersPanel extends ConsumerWidget {
  const PayablesFiltersPanel({
    super.key,
    required this.filter,
    required this.onChanged,
  });

  final AccountsFilter filter;
  final ValueChanged<AccountsFilter> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // Suppliers (3) read: the picker lists the supplier catalog.
    final canPickSupplier = ref
        .watch(accessControlProvider)
        .can(SystemObject.suppliers, AccessRight.read);

    String sortLabel(AccountsSort sort) => switch (sort) {
      AccountsSort.owed => l10n.receivablesSortOwed,
      AccountsSort.overdue => l10n.receivablesSortOverdue,
      AccountsSort.oldest => l10n.payablesSortOldest,
    };

    return FilterFieldGrid(
      children: [
        WideFilterField(
          child: Text(
            l10n.receivablesFilterSort,
            style: theme.textTheme.titleSmall,
          ),
        ),
        WideFilterField(
          child: RadioGroup<AccountsSort>(
            groupValue: filter.sort,
            onChanged: (value) {
              if (value != null) onChanged(filter.copyWith(sort: value));
            },
            child: Column(
              children: [
                for (final sort in AccountsSort.values)
                  RadioListTile<AccountsSort>(
                    key: Key('payables_sort_${sort.name}'),
                    value: sort,
                    contentPadding: EdgeInsets.zero,
                    title: Text(sortLabel(sort)),
                  ),
              ],
            ),
          ),
        ),
        WideFilterField(child: const Divider()),
        CheckboxListTile(
          key: const Key('payables_overdue_only'),
          value: filter.overdueOnly,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l10n.receivablesFilterOverdueOnly),
          onChanged: (value) =>
              onChanged(filter.copyWith(overdueOnly: value ?? false)),
        ),
        if (canPickSupplier)
          WideFilterField(
            child: CatalogEntityPicker<SupplierListItem>(
              key: const Key('payables_filter_supplier'),
              label: l10n.payablesFilterSupplier,
              // As supplierDisplayNameProvider names it, for the initial text.
              displayStringForOption: (s) => '${s.code} — ${s.name}',
              optionsBuilder: (search) async {
                final result = await ref
                    .read(supplierRepositoryProvider)
                    .list(search: search.isEmpty ? null : search);
                return result.items;
              },
              onSelected: (s) =>
                  onChanged(filter.copyWith(partyId: s.supplierId)),
              initialDisplayText: filter.partyId == null
                  ? l10n.receivablesFilterEveryone
                  : ref
                            .watch(supplierDisplayNameProvider(filter.partyId!))
                            .value ??
                        entityRef(l10n, EntityKind.supplier, filter.partyId!),
            ),
          )
        else if (filter.partyId != null)
          WideFilterField(
            child: AppliedFilterField(
              key: const Key('payables_filter_supplier_applied'),
              label: l10n.payablesFilterSupplier,
              value: entityRef(l10n, EntityKind.supplier, filter.partyId!),
              removeTooltip: l10n.removeFilterTooltip,
              onRemove: () => onChanged(filter.copyWith(partyId: null)),
            ),
          ),
      ],
    );
  }
}
