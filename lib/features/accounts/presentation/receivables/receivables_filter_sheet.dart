import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/applied_filter_field.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/core/widgets/timestamp_text.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/collection_performance_provider.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/employee_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility_list_item.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The badged filters button of the receivables summary (constitution §VI):
/// it opens the shared filter drawer, and every control inside it writes the
/// address, so Back returns to the same view. A changed filter returns to
/// the first page, except the collection period, which leaves the list as it
/// was.
class ReceivablesFiltersButton extends ConsumerWidget {
  const ReceivablesFiltersButton({super.key, required this.filter});

  final AccountsFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    void goTo(AccountsFilter updated, AccountsFilter previous) => context.go(
      updated.after(previous).toQuery().toUri(receivablesPath).toString(),
    );

    return Badge.count(
      count: filter.activeFilterCount,
      isLabelVisible: filter.activeFilterCount > 0,
      child: IconButton.outlined(
        key: const Key('receivables_filters_button'),
        icon: const Icon(Icons.tune),
        tooltip: l10n.filtersTooltip,
        onPressed: () => showCatalogFilterSheet(
          context,
          title: l10n.filtersButton,
          clearAllLabel: l10n.clearAllFilters,
          applyLabel: l10n.applyFilters,
          onClearAll: () => goTo(const AccountsFilter(), filter),
          builder: (_) => CurrentListQueryBuilder(
            builder: (context, currentQuery) {
              final current = AccountsFilter.fromQuery(
                currentQuery,
                today: ref.read(analyticsTodayProvider),
              );
              return ReceivablesFiltersPanel(
                filter: current,
                onChanged: (updated) => goTo(updated, current),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The drawer's controls (spec 083 FR-005, research R5/R7/R8): the sort and
/// "overdue only" for everyone, and each facet only for the users who can use
/// it:
///
/// - customer: Read on Customers, because its options come from the customer
///   catalog;
/// - agent: an administrator, or Read on Employees, for the same reason;
/// - facility: the wide scope only, with Read on Facilities. A scoped user is
///   always held to their own.
///
/// A facet already in the address still filters when its control is hidden;
/// it then shows read-only, as the record's kind and number, with a ✕
/// (#462). A facility only does so in the wide scope, the only one where it
/// filters. The collection period (spec 088) shows to whoever sees the
/// collection figures, Read on 18 or 46. [onChanged] returns the whole new
/// filter; the caller resets the page.
class ReceivablesFiltersPanel extends ConsumerWidget {
  const ReceivablesFiltersPanel({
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
    final access = ref.watch(accessControlProvider);
    final scope = ref.watch(accountsScopeProvider);
    final fmt = ref.watch(formattersProvider);
    final today = ref.watch(analyticsTodayProvider);

    // Customers (2) read: the picker lists the customer catalog.
    final canPickCustomer = access.can(
      SystemObject.customers,
      AccessRight.read,
    );
    // Employees (6) read, or an administrator: the picker lists salespeople.
    final canPickAgent =
        access.isAdministrator ||
        access.can(SystemObject.employees, AccessRight.read);
    // Facilities (29) read: the picker lists the facility catalog. And only
    // the wide scope may narrow at all.
    final canPickFacility =
        scope is WideAccountsScope &&
        (access.isAdministrator ||
            access.can(SystemObject.facilities, AccessRight.read));

    String sortLabel(AccountsSort sort) => switch (sort) {
      AccountsSort.owed => l10n.receivablesSortOwed,
      AccountsSort.overdue => l10n.receivablesSortOverdue,
      AccountsSort.oldest => l10n.receivablesSortOldest,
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
                    key: Key('receivables_sort_${sort.name}'),
                    value: sort,
                    contentPadding: EdgeInsets.zero,
                    title: Text(sortLabel(sort)),
                  ),
              ],
            ),
          ),
        ),
        WideFilterField(child: const Divider()),
        if (canSeeCollection(access))
          WideFilterField(
            // Keyed by the value, so "Limpiar" resets the field.
            child: KeyedSubtree(
              key: ValueKey(filter.collectionPeriod),
              child: DropdownButtonFormField<CollectionPeriod>(
                key: const Key('receivables_collection_period'),
                style: theme.dropdownValue,
                initialValue: filter.collectionPeriod,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.receivablesCollectionPeriod,
                ),
                items: [
                  for (final period in collectionPeriodOptions(today))
                    DropdownMenuItem(
                      value: period,
                      child: Text(
                        collectionPeriodOptionLabel(period, today, fmt, l10n),
                      ),
                    ),
                ],
                onChanged: (period) {
                  if (period != null) {
                    onChanged(filter.copyWith(collectionPeriod: period));
                  }
                },
              ),
            ),
          ),
        WideFilterField(
          child: _AsOfField(filter: filter, onChanged: onChanged),
        ),
        CheckboxListTile(
          key: const Key('receivables_overdue_only'),
          value: filter.overdueOnly,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l10n.receivablesFilterOverdueOnly),
          onChanged: (value) =>
              onChanged(filter.copyWith(overdueOnly: value ?? false)),
        ),
        if (canPickCustomer)
          WideFilterField(
            child: CatalogEntityPicker<CustomerListItem>(
              key: const Key('receivables_filter_customer'),
              label: l10n.receivablesFilterCustomer,
              displayStringForOption: (c) => c.name,
              optionsBuilder: (search) async {
                final result = await ref
                    .read(customerRepositoryProvider)
                    .list(search: search.isEmpty ? null : search);
                return result.items;
              },
              onSelected: (c) =>
                  onChanged(filter.copyWith(partyId: c.customerId)),
              initialDisplayText: filter.partyId == null
                  ? l10n.receivablesFilterEveryone
                  : ref
                            .watch(customerDisplayNameProvider(filter.partyId!))
                            .value ??
                        entityRef(l10n, EntityKind.customer, filter.partyId!),
            ),
          )
        else if (filter.partyId != null)
          WideFilterField(
            child: AppliedFilterField(
              key: const Key('receivables_filter_customer_applied'),
              label: l10n.receivablesFilterCustomer,
              value: entityRef(l10n, EntityKind.customer, filter.partyId!),
              removeTooltip: l10n.removeFilterTooltip,
              onRemove: () => onChanged(filter.copyWith(partyId: null)),
            ),
          ),
        if (canPickAgent)
          WideFilterField(
            child: CatalogEntityPicker<EmployeeListItem>(
              key: const Key('receivables_filter_agent'),
              label: l10n.receivablesFilterAgent,
              displayStringForOption: (e) => e.fullName,
              optionsBuilder: (search) async {
                final result = await ref
                    .read(employeeRepositoryProvider)
                    .list(
                      search: search.isEmpty ? null : search,
                      salesPerson: true,
                    );
                return result.items;
              },
              onSelected: (e) =>
                  onChanged(filter.copyWith(salesAgentId: e.employeeId)),
              initialDisplayText: filter.salesAgentId == null
                  ? l10n.receivablesFilterEveryone
                  : ref
                            .watch(
                              employeeDisplayNameProvider(filter.salesAgentId!),
                            )
                            .value ??
                        entityRef(
                          l10n,
                          EntityKind.employee,
                          filter.salesAgentId!,
                        ),
            ),
          )
        else if (filter.salesAgentId != null)
          WideFilterField(
            child: AppliedFilterField(
              key: const Key('receivables_filter_agent_applied'),
              label: l10n.receivablesFilterAgent,
              value: entityRef(l10n, EntityKind.employee, filter.salesAgentId!),
              removeTooltip: l10n.removeFilterTooltip,
              onRemove: () => onChanged(filter.copyWith(salesAgentId: null)),
            ),
          ),
        if (canPickFacility)
          WideFilterField(
            child: CatalogEntityPicker<FacilityListItem>(
              key: const Key('receivables_filter_facility'),
              label: l10n.receivablesFilterFacility,
              displayStringForOption: (f) => f.name,
              optionsBuilder: (search) async {
                final result = await ref
                    .read(facilityRepositoryProvider)
                    .list(search: search.isEmpty ? null : search);
                return result.items;
              },
              onSelected: (f) =>
                  onChanged(filter.copyWith(facilityId: f.facilityId)),
              initialDisplayText: filter.facilityId == null
                  ? l10n.receivablesScopeAll
                  : ref
                            .watch(
                              facilityDisplayNameProvider(filter.facilityId!),
                            )
                            .value ??
                        entityRef(
                          l10n,
                          EntityKind.facility,
                          filter.facilityId!,
                        ),
            ),
          )
        else if (filter.facilityId != null && scope is WideAccountsScope)
          WideFilterField(
            child: AppliedFilterField(
              key: const Key('receivables_filter_facility_applied'),
              label: l10n.receivablesFilterFacility,
              value: entityRef(l10n, EntityKind.facility, filter.facilityId!),
              removeTooltip: l10n.removeFilterTooltip,
              onRemove: () => onChanged(filter.copyWith(facilityId: null)),
            ),
          ),
      ],
    );
  }
}

/// The "Periodo de cobranza" choices, in the contract's order: last month
/// (the default), this month, the last 3, 6 and 12 months, then each of the
/// last 12 complete months.
/// Saldo al (mbe-api#388): a day from the first stored month-end to today;
/// "Hoy" clears it.
class _AsOfField extends ConsumerWidget {
  const _AsOfField({required this.filter, required this.onChanged});

  final AccountsFilter filter;
  final ValueChanged<AccountsFilter> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final now = ref.watch(analyticsTodayProvider);
    final today = DateTime(now.year, now.month, now.day);
    final asOf = filter.asOf;

    Future<void> pick() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: asOf ?? today,
        firstDate: kReceivablesHistoryStart,
        lastDate: today,
      );
      if (picked == null || !context.mounted) return;
      onChanged(
        filter.copyWith(
          asOf: DateUtils.isSameDay(picked, today) ? null : picked,
        ),
      );
    }

    return InkWell(
      key: const Key('receivables_as_of'),
      onTap: pick,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.receivablesFilterAsOf,
          suffixIcon: asOf == null
              ? const Icon(Icons.calendar_today_outlined)
              : TextButton(
                  key: const Key('receivables_as_of_today'),
                  onPressed: () => onChanged(filter.copyWith(asOf: null)),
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

List<CollectionPeriod> collectionPeriodOptions(DateTime today) => [
  const CollectionPeriod.lastMonth(),
  const CollectionPeriod.thisMonth(),
  for (final n in CollectionPeriod.lastMonthsChoices)
    CollectionPeriod.lastMonths(n),
  ...CollectionPeriod.recentMonths(today),
];

/// A choice as the dropdown reads it: "Mes pasado (noviembre de 2026)",
/// "Este mes (al {hoy})", "Últimos 3 meses", or a month by name.
String collectionPeriodOptionLabel(
  CollectionPeriod period,
  DateTime today,
  AppFormatters fmt,
  AppLocalizations l10n,
) {
  final start = period.range(today).start;
  return switch (period) {
    LastMonthPeriod() => l10n.receivablesCollectionLastMonth(
      fmt.display.monthYear(start.year, start.month),
    ),
    ThisMonthPeriod() => l10n.receivablesCollectionThisMonth(
      fmt.display.date(today),
    ),
    LastMonthsPeriod(:final months) => l10n.receivablesCollectionLastN(months),
    MonthPeriod(:final year, :final month) => fmt.display.monthYear(
      year,
      month,
      capitalize: true,
    ),
  };
}
