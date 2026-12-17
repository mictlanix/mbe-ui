import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/applied_filter_field.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility_list_item.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// How many of the panel's choices differ from their default: the
/// comparison, and the branch for a wide user (a scoped user's branch is
/// fixed, not chosen).
int analyticsActiveFilterCount(DashboardChoice choice, AccountsScope scope) =>
    (choice.comparison != DashboardComparison.previousPeriod ? 1 : 0) +
    (scope is WideAccountsScope && choice.facilityId != null ? 1 : 0);

/// Tablero's badged filters button (constitution §VI), shaped like 083's
/// `ReceivablesFiltersButton`: it opens the shared filter panel with the
/// comparison and the branch. The panel reads the address, so every change
/// shows at once; [onChanged] gets the whole new choice.
class AnalyticsFiltersButton extends ConsumerWidget {
  const AnalyticsFiltersButton({
    super.key,
    required this.choice,
    required this.onChanged,
  });

  final DashboardChoice choice;
  final ValueChanged<DashboardChoice> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final count = analyticsActiveFilterCount(
      choice,
      ref.watch(accountsScopeProvider),
    );

    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: IconButton.outlined(
        key: const Key('analytics_filters'),
        icon: const Icon(Icons.tune),
        tooltip: l10n.filtersTooltip,
        onPressed: () => showCatalogFilterSheet(
          context,
          title: l10n.filtersButton,
          clearAllLabel: l10n.clearAllFilters,
          applyLabel: l10n.applyFilters,
          // The panel's own choices go back to their defaults; the period,
          // chosen in the row outside it, stays.
          onClearAll: () => onChanged(
            choice.copyWith(
              comparison: DashboardComparison.previousPeriod,
              facilityId: null,
            ),
          ),
          builder: (_) => CurrentListQueryBuilder(
            builder: (context, query) => AnalyticsFiltersPanel(
              choice: DashboardChoice.fromQuery(query),
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
  }
}

/// The panel's controls: "Comparar con" as two chips, and "Sucursal":
///
/// - wide scope with Read on Facilities (29): the facility picker, and
///   "Todas las sucursales" to go back to every branch;
/// - wide scope without it: a chosen branch shows read-only with a ✕ (#462);
/// - scoped: the user's own branch, read-only, with no ✕.
class AnalyticsFiltersPanel extends ConsumerWidget {
  const AnalyticsFiltersPanel({
    super.key,
    required this.choice,
    required this.onChanged,
  });

  final DashboardChoice choice;
  final ValueChanged<DashboardChoice> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final access = ref.watch(accessControlProvider);
    final scope = ref.watch(accountsScopeProvider);
    final canPickFacility =
        scope is WideAccountsScope &&
        (access.isAdministrator ||
            access.can(SystemObject.facilities, AccessRight.read));

    String facilityName(int id) =>
        ref.watch(facilityDisplayNameProvider(id)).value ??
        entityRef(l10n, EntityKind.facility, id);

    Widget comparisonChip(DashboardComparison value, String key, String text) =>
        ChoiceChip(
          key: Key(key),
          label: Text(text),
          selected: choice.comparison == value,
          onSelected: (_) => onChanged(choice.copyWith(comparison: value)),
        );

    final facilityId = choice.facilityId;
    return FilterFieldGrid(
      children: [
        WideFilterField(
          child: Text(
            l10n.analyticsCompareWith,
            style: theme.textTheme.titleSmall,
          ),
        ),
        WideFilterField(
          child: Wrap(
            spacing: spacing.xs,
            runSpacing: spacing.xs,
            children: [
              comparisonChip(
                DashboardComparison.previousPeriod,
                'analytics_compare_previous',
                l10n.analyticsComparePrevious,
              ),
              comparisonChip(
                DashboardComparison.samePeriodLastYear,
                'analytics_compare_last_year',
                l10n.analyticsCompareLastYear,
              ),
            ],
          ),
        ),
        if (canPickFacility)
          WideFilterField(
            child: Row(
              spacing: spacing.sm,
              children: [
                Expanded(
                  child: CatalogEntityPicker<FacilityListItem>(
                    key: const Key('analytics_filter_facility'),
                    label: l10n.analyticsBranch,
                    displayStringForOption: (f) => f.name,
                    optionsBuilder: (search) async {
                      final result = await ref
                          .read(facilityRepositoryProvider)
                          .list(search: search.isEmpty ? null : search);
                      return result.items;
                    },
                    onSelected: (f) =>
                        onChanged(choice.copyWith(facilityId: f.facilityId)),
                    initialDisplayText: facilityId == null
                        ? l10n.analyticsAllBranches
                        : facilityName(facilityId),
                  ),
                ),
                if (facilityId != null)
                  TextButton(
                    key: const Key('analytics_filter_facility_all'),
                    onPressed: () =>
                        onChanged(choice.copyWith(facilityId: null)),
                    child: Text(l10n.analyticsAllBranches),
                  ),
              ],
            ),
          )
        else if (scope is WideAccountsScope && facilityId != null)
          WideFilterField(
            child: AppliedFilterField(
              key: const Key('analytics_filter_facility_applied'),
              label: l10n.analyticsBranch,
              value: entityRef(l10n, EntityKind.facility, facilityId),
              removeTooltip: l10n.removeFilterTooltip,
              onRemove: () => onChanged(choice.copyWith(facilityId: null)),
            ),
          )
        else if (scope case ScopedAccountsScope(facilityId: final own))
          WideFilterField(
            child: AppliedFilterField(
              key: const Key('analytics_filter_facility_fixed'),
              label: l10n.analyticsBranch,
              value: facilityName(own),
            ),
          ),
      ],
    );
  }
}
