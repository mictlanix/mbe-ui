import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/collection_performance_provider.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_filter_sheet.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_controller.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_totals_strip.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/utilization_cell.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Cuentas por cobrar: who owes what and how late (spec 083 US1, contracts/
/// ui-contract.md "Summary"). Gated by AccountsReceivable (SystemObject 18)
/// read, at the route.
///
/// A receivable is a view of the server's figures, not a record, so a row has
/// no icons and its tap opens the customer's account (§VI document reading).
/// The endpoint has no free-text search, so the filter row has none either.
///
/// At the Compact tier the table keeps customer, owed, overdue and used
/// (research R9). The buckets, net and agent are one tap away in the account.
///
/// Above the list, the collection figures over the filter's period, branch
/// and agent (spec 088 US1), for whoever holds Read on 18 or 46. They load on
/// their own: a failure there leaves the list and its totals working.
class ReceivablesSummaryScreen extends ConsumerWidget {
  const ReceivablesSummaryScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final today = ref.watch(analyticsTodayProvider);
    final filter = AccountsFilter.fromQuery(query, today: today);
    final scope = ref.watch(accountsScopeProvider);
    final clearedPath = receivablesPath;

    // A scoped user with no facility has nothing to scope a request to, so
    // none is sent (spec Edge Cases).
    if (scope is NoFacilityScope) {
      return Padding(
        padding: EdgeInsets.all(spacing.md),
        child: InfoBanner(
          key: const Key('receivables_no_facility'),
          message: l10n.receivablesNoFacility,
        ),
      );
    }

    // The collection period changes the figures, never the list, so the list
    // is keyed without it and a new period does not reload the page.
    final listFilter = filter.copyWith(
      collectionPeriod: const CollectionPeriod.lastMonth(),
    );
    final viewAsync = ref.watch(
      receivablesSummaryControllerProvider(listFilter),
    );

    // A facility the server refused: the page was loaded without it, so say so
    // and drop it from the address to keep the two in step.
    ref.listen(receivablesSummaryControllerProvider(listFilter), (_, next) {
      if (next.value?.facilityRefused != true) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.receivablesFacilityRefused)));
      context.go(
        filter
            .copyWith(facilityId: null)
            .onFirstPage()
            .toQuery()
            .toUri(receivablesPath)
            .toString(),
      );
    });

    final view = viewAsync.value;
    final hasRows = view != null && view.page.items.isNotEmpty;

    // AccountsReceivable (18) or CustomerDebtReport (46) read: the
    // receivables analytics family the collection query needs.
    CollectionStripData? collection;
    if (canSeeCollection(ref.watch(accessControlProvider))) {
      final key = collectionKeyOf(filter);
      collection = CollectionStripData(
        value: ref.watch(collectionPerformanceProvider(key)),
        periodLabel: collectionPeriodLabel(
          filter.collectionPeriod,
          today,
          ref.watch(formattersProvider),
          l10n,
        ),
        onRetry: () => ref.invalidate(collectionPerformanceProvider(key)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.fieldGapVertical,
      children: [
        CatalogFilterBar(filters: [ReceivablesFiltersButton(filter: filter)]),
        // The band and the totals share the filter bar's and the table's
        // inset, so the screen has one leading edge (#446).
        if (view != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: spacing.fieldGapVertical,
              children: [
                _ScopeBanner(scope: view.scope),
                if (hasRows)
                  ReceivablesTotalsStrip(
                    totals: view.totals,
                    collection: collection,
                  ),
              ],
            ),
          ),
        Expanded(
          child: CatalogListStateView<PartyAccountSummary>(
            state: viewAsync.whenData((v) => v.page),
            isFiltered: filter.isNarrowed,
            emptyMessage: l10n.receivablesEmpty,
            clearFiltersLabel: l10n.clearFiltersButton,
            onClearFilters: () => context.go(clearedPath),
            retryLabel: l10n.retryButton,
            onRetry: () => ref.invalidate(
              receivablesSummaryControllerProvider(listFilter),
            ),
            onData: (page) => _SummaryTable(
              page: page,
              onPageChanged: (pageIndex) => context.go(
                filter
                    .copyWith(pageIndex: pageIndex)
                    .toQuery()
                    .toUri(receivablesPath)
                    .toString(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Todas las sucursales", or the one facility the server says it covered
/// (FR-002). The text comes from the response's `scope`, not from the client's
/// guess at it.
class _ScopeBanner extends ConsumerWidget {
  const _ScopeBanner({required this.scope});

  final AccountScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final facilityId = scope.facilityId;
    final String message;
    if (scope.allFacilities || facilityId == null) {
      message = l10n.receivablesScopeAll;
    } else {
      // Facilities (29) read names it; without it the id stands in.
      final canName = ref
          .watch(accessControlProvider)
          .can(SystemObject.facilities, AccessRight.read);
      final name =
          (canName
              ? ref.watch(facilityDisplayNameProvider(facilityId)).value
              : null) ??
          '#$facilityId';
      message = l10n.receivablesScopeFacility(name);
    }
    return InfoBanner(key: const Key('receivables_scope'), message: message);
  }
}

class _SummaryTable extends ConsumerWidget {
  const _SummaryTable({required this.page, required this.onPageChanged});

  final CatalogPage<PartyAccountSummary> page;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final compact = LayoutBreakpoints.isCompact(context);

    // Never truncated: every amount. Each column is as wide as its widest
    // amount on the page, so a seven-digit balance reads whole (#460).
    DataTableColumn<PartyAccountSummary> money(
      String label,
      String keyName,
      String Function(PartyAccountSummary) amount,
    ) => DataTableColumn<PartyAccountSummary>.fitted(
      label: label,
      numeric: true,
      fitText: (s) => fmt.display.currency(amount(s)),
      cellBuilder: (context, s) => Text(
        fmt.display.currency(amount(s)),
        key: Key('receivables_${keyName}_${s.partyId}'),
        softWrap: false,
      ),
    );

    return DataTableView<PartyAccountSummary>(
      key: const Key('receivables_table'),
      columns: [
        DataTableColumn<PartyAccountSummary>(
          label: l10n.receivablesColCustomer,
          size: ColumnSize.L,
          cellBuilder: (context, s) => Tooltip(
            message: s.name,
            child: Text(
              s.name,
              key: Key('receivables_row_${s.partyId}'),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ),
        money(l10n.receivablesColOwed, 'owed', (s) => s.owed.toString()),
        money(
          l10n.receivablesColOverdue,
          'overdue',
          (s) => s.overdue.toString(),
        ),
        if (!compact) ...[
          money(
            l10n.receivablesColCurrent,
            'current',
            (s) => s.buckets.current.toString(),
          ),
          money(
            l10n.receivablesColBucket1,
            'b1',
            (s) => s.buckets.days1to30.toString(),
          ),
          money(
            l10n.receivablesColBucket2,
            'b2',
            (s) => s.buckets.days31to60.toString(),
          ),
          money(
            l10n.receivablesColBucket3,
            'b3',
            (s) => s.buckets.days61to90.toString(),
          ),
          money(
            l10n.receivablesColBucket4,
            'b4',
            (s) => s.buckets.over90.toString(),
          ),
          money(l10n.receivablesColNet, 'net', (s) => s.net.toString()),
        ],
        DataTableColumn<PartyAccountSummary>(
          label: l10n.receivablesColUtilization,
          // Bounded content: ⚠ and `112.00 %` must never be cut (FR-006).
          fixedWidth: 128,
          numeric: true,
          cellBuilder: (context, s) => UtilizationCell(
            key: Key('receivables_use_${s.partyId}'),
            summary: s,
          ),
        ),
        if (!compact)
          DataTableColumn.text(
            label: l10n.receivablesColAgent,
            size: ColumnSize.M,
            text: (s) => s.salesAgentName ?? emptyValuePlaceholder,
          ),
      ],
      rows: page.items,
      pagination: page,
      onPageChanged: onPageChanged,
      onRowTap: (s) => context.push(receivableAccountPath(s.partyId)),
    );
  }
}
