import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_filter_sheet.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_summary_controller.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_totals_strip.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/utilization_cell.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Cuentas por pagar: which suppliers the company owes, and how late (spec 084
/// US1, contracts/ui-contract.md "Summary"). Gated by AccountsPayable
/// (SystemObject 19) read, at the route.
///
/// It is company-wide: no facility, no agent, no scope banner. A band says
/// from which date balances count, or that they start at go-live and nothing
/// is listed yet (FR-007). As on Cuentas por cobrar, a row has no icons and
/// its tap opens the supplier's account (§VI document reading), and the
/// endpoint has no free-text search, so the filter row has none either.
///
/// At the Compact tier the table keeps supplier, owed, overdue and used. The
/// buckets and net are one tap away in the account.
class PayablesSummaryScreen extends ConsumerWidget {
  const PayablesSummaryScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    // Stray `agent=` and `facility=` keys are dropped here, once (data-model
    // "Filter"), so the badge, the drawer's URLs and the controller all see
    // the same clean filter.
    final filter = payablesFilterFrom(query);

    final viewAsync = ref.watch(payablesSummaryControllerProvider(filter));
    final view = viewAsync.value;
    // Before go-live nothing counts: the band says so and the body is empty,
    // with no totals and no empty-list text (SC-008).
    final beforeGoLive = view != null && view.cutoff == null;
    final hasRows = view != null && view.page.items.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.fieldGapVertical,
      children: [
        CatalogFilterBar(filters: [PayablesFiltersButton(filter: filter)]),
        // The band and the totals share the filter bar's and the table's
        // inset, so the screen has one leading edge (#446).
        if (view != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: spacing.fieldGapVertical,
              children: [
                InfoBanner(
                  key: const Key('payables_cutoff'),
                  message: beforeGoLive
                      ? l10n.payablesCutoffNotSet
                      : l10n.payablesCutoffSince(fmt.display.date(view.cutoff)),
                ),
                if (view.totals case final totals? when hasRows)
                  ReceivablesTotalsStrip(totals: totals),
              ],
            ),
          ),
        Expanded(
          child: beforeGoLive
              ? const SizedBox.shrink()
              : CatalogListStateView<PartyAccountSummary>(
                  state: viewAsync.whenData((v) => v.page),
                  isFiltered: filter.isNarrowed,
                  emptyMessage: l10n.payablesEmpty,
                  clearFiltersLabel: l10n.clearFiltersButton,
                  onClearFilters: () => context.go(payablesPath),
                  retryLabel: l10n.retryButton,
                  onRetry: () =>
                      ref.invalidate(payablesSummaryControllerProvider(filter)),
                  onData: (page) => _SummaryTable(
                    page: page,
                    onPageChanged: (pageIndex) => context.go(
                      filter
                          .copyWith(pageIndex: pageIndex)
                          .toQuery()
                          .toUri(payablesPath)
                          .toString(),
                    ),
                  ),
                ),
        ),
      ],
    );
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
        key: Key('payables_${keyName}_${s.partyId}'),
        softWrap: false,
      ),
    );

    return DataTableView<PartyAccountSummary>(
      key: const Key('payables_table'),
      columns: [
        DataTableColumn<PartyAccountSummary>(
          label: l10n.payablesColSupplier,
          size: ColumnSize.L,
          cellBuilder: (context, s) => Tooltip(
            message: s.name,
            child: Text(
              s.name,
              key: Key('payables_row_${s.partyId}'),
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
          // Bounded content: ⚠ and `128.00 %` must never be cut (FR-006).
          fixedWidth: 128,
          numeric: true,
          cellBuilder: (context, s) => UtilizationCell(
            key: Key('payables_use_${s.partyId}'),
            summary: s,
          ),
        ),
      ],
      rows: page.items,
      pagination: page,
      onPageChanged: onPageChanged,
      onRowTap: (s) => context.push(payableAccountPath(s.partyId)),
    );
  }
}
