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
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/core/widgets/record_link.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart'
    hide AgingBucket;
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/collection_performance_provider.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_filter_sheet.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_controller.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_totals_strip.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/utilization_cell.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/receivables_detail_link.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/history_missing_note.dart';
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
///
/// With SalesOrders (7) read and a receivables right (spec 088 US2), the
/// aging figures open the open credit orders behind them (the receivables
/// drill-down at the balances' day), and Exportar… exports that list for the
/// filter. "Saldo al" (mbe-api#388) reads the list at a past month-end, named
/// above the totals; a row still opens the customer's account as of today.
/// With the sales or receivables analytics family, an icon after the name
/// opens the customer's Cliente 360 (spec 088 US3, #565).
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
    // The day the balances are at: the server's month-end for "Saldo al".
    final balanceDay = filter.asOf == null ? today : view?.asOf ?? filter.asOf!;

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

    // Month-ends never recorded: the list's, and those behind the collection
    // figures while these show (#556).
    final missing = {
      ...?view?.missingMonthEnds,
      if (hasRows) ...?collection?.value.value?.missingMonthEnds,
    }.toList()..sort();

    // SalesOrders (7) read and AccountsReceivable (18) or
    // CustomerDebtReport (46) read: the receivables drill-down and its export.
    final canDrill = canOpenDetail(
      ref.watch(accessControlProvider),
      api.DetailKind.receivables,
    );
    void openDetail({
      int? customerId,
      AgingBucket? range,
      bool overdue = false,
      int? salesAgentId,
    }) => context.push(
      receivablesDetailLocation(
        asOf: balanceDay,
        customerId: customerId,
        range: range,
        overdue: overdue,
        facilityId: filter.facilityId,
        salesAgentId: salesAgentId,
      ),
    );

    final filterBar = CatalogFilterBar(
      actions: [
        if (canDrill)
          _ReceivablesExportButton(
            query: receivablesDetailQuery(
              asOf: balanceDay,
              customerId: filter.partyId,
              overdue: filter.overdueOnly,
              facilityId: filter.facilityId,
              salesAgentId: filter.salesAgentId,
            ),
            scope: view?.scope,
          ),
      ],
      filters: [ReceivablesFiltersButton(filter: filter)],
    );
    // The band and the totals share the filter bar's and the table's
    // inset, so the screen has one leading edge (#446).
    final header = view == null
        ? null
        : Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: spacing.fieldGapVertical,
              children: [
                _ScopeBanner(
                  scope: view.scope,
                  asOf: filter.asOf == null ? null : balanceDay,
                ),
                if (missing.isNotEmpty)
                  HistoryMissingNote(
                    key: const Key('receivables_history_missing'),
                    monthEnds: missing,
                  ),
                if (hasRows)
                  ReceivablesTotalsStrip(
                    totals: view.totals,
                    collection: collection,
                    // The tiles sum the filter, so they carry its branch and
                    // agent, not a customer.
                    onOpenDetail: canDrill
                        ? ({range, overdue = false}) => openDetail(
                            range: range,
                            overdue: overdue,
                            salesAgentId: filter.salesAgentId,
                          )
                        : null,
                  ),
              ],
            ),
          );
    final compact = LayoutBreakpoints.isCompact(context);
    // On a phone the table is sized to its rows inside the page's one scroll.
    Widget table(CatalogPage<PartyAccountSummary> page) => _SummaryTable(
      page: page,
      shrinkWrap: compact,
      canOpen360: canOpenCustomer360(ref.watch(accessControlProvider)),
      // A cell is one customer's figure, so the customer and the
      // branch narrow it.
      onOpenCell: canDrill
          ? (customerId, {range, overdue = false}) => openDetail(
              customerId: customerId,
              range: range,
              overdue: overdue,
            )
          : null,
      onPageChanged: (pageIndex) => context.go(
        filter
            .copyWith(pageIndex: pageIndex)
            .toQuery()
            .toUri(receivablesPath)
            .toString(),
      ),
    );
    // The note stands for the list: "no open accounts" would be untrue.
    final unrecorded =
        !viewAsync.isLoading &&
        !viewAsync.hasError &&
        view != null &&
        view.missingMonthEnds.isNotEmpty;
    final list = unrecorded
        ? const SizedBox.shrink()
        : CatalogListStateView<PartyAccountSummary>(
            state: viewAsync.whenData((v) => v.page),
            isFiltered: filter.isNarrowed,
            emptyMessage: l10n.receivablesEmpty,
            clearFiltersLabel: l10n.clearFiltersButton,
            onClearFilters: () => context.go(clearedPath),
            retryLabel: l10n.retryButton,
            onRetry: () => ref.invalidate(
              receivablesSummaryControllerProvider(listFilter),
            ),
            onData: table,
          );

    if (!compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.fieldGapVertical,
        children: [
          filterBar,
          ?header,
          Expanded(child: list),
        ],
      );
    }
    // A phone (spec 088 US7, as spec 087's stock list): every figure is a
    // wrapping fact, which at a large text size can outgrow the screen, so
    // the whole screen is one vertical scroll. The table is sized to its
    // rows and scrolls sideways inside itself; loading, failed and empty
    // fill what is left.
    final shown = viewAsync.hasError ? null : view;
    return CustomScrollView(
      key: const Key('receivables_compact_scroll'),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing.fieldGapVertical,
            children: [filterBar, ?header],
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: spacing.fieldGapVertical)),
        if (shown != null && shown.page.items.isNotEmpty)
          SliverToBoxAdapter(child: table(shown.page))
        else
          SliverFillRemaining(hasScrollBody: false, child: list),
      ],
    );
  }
}

/// What the figures cover, in one sentence (#565): the day of the balances
/// and every branch, or the one facility the server says it covered (FR-002).
/// The branch comes from the response's `scope`, not from the client's guess
/// at it.
class _ScopeBanner extends ConsumerWidget {
  const _ScopeBanner({required this.scope, required this.asOf});

  final AccountScope scope;

  /// The past day the balances are at, as the server answered it; null for
  /// today.
  final DateTime? asOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final name = _scopeFacilityName(ref, scope);
    final day = asOf == null
        ? null
        : ref.watch(formattersProvider).display.date(asOf);
    final message = switch ((day, name)) {
      (null, null) => l10n.receivablesScopeTodayAll,
      (null, final name?) => l10n.receivablesScopeTodayFacility(name),
      (final day?, null) => l10n.receivablesScopeAsOfAll(day),
      (final day?, final name?) => l10n.receivablesScopeAsOfFacility(day, name),
    };
    return InfoBanner(key: const Key('receivables_scope'), message: message);
  }
}

/// The one facility [scope] covers, by name with Facilities (29) read and
/// otherwise its id; null for every branch.
String? _scopeFacilityName(WidgetRef ref, AccountScope? scope) {
  final facilityId = scope?.facilityId;
  if (scope == null || scope.allFacilities || facilityId == null) return null;
  final canName = ref
      .watch(accessControlProvider)
      .can(SystemObject.facilities, AccessRight.read);
  return (canName
          ? ref.watch(facilityDisplayNameProvider(facilityId)).value
          : null) ??
      '#$facilityId';
}

/// Exportar… (spec 088 research R4): the receivables drill-down for
/// [query], the list's filter at today, through 085's export. Shown only
/// with the drill-down's rights; the server's first page gives the count,
/// so it waits for that and stays off for an empty list.
class _ReceivablesExportButton extends ConsumerWidget {
  const _ReceivablesExportButton({required this.query, required this.scope});

  final DetailQuery query;

  /// The list's scope as the server answered it, for the branch in the
  /// scope line.
  final AccountScope? scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final detail = ref.watch(detailPageProvider(query));
    final VoidCallback? onPressed = switch (detail.value) {
      final DetailPage page when !detail.isLoading && page.page.total > 0 =>
        () {
          final d = ref.read(formattersProvider).display;
          final date = d.date(query.end);
          showAnalyticsExportDialog(
            context,
            source: DetailExportSource(query),
            title: l10n.receivablesDetailTitle(date),
            total: page.page.total,
            scope: l10n.analyticsDetailAsOf(
              date,
              _scopeFacilityName(ref, scope) ?? l10n.analyticsAllBranches,
              query.vat == api.VatTreatment.included
                  ? l10n.analyticsVatIncluded
                  : l10n.analyticsVatExcluded,
            ),
          );
        },
      _ => null,
    };
    const key = Key('receivables_export');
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

class _SummaryTable extends ConsumerWidget {
  const _SummaryTable({
    required this.page,
    required this.onPageChanged,
    required this.canOpen360,
    required this.shrinkWrap,
    this.onOpenCell,
  });

  final CatalogPage<PartyAccountSummary> page;
  final ValueChanged<int> onPageChanged;

  /// Adds the icon after the name, which opens the row's Cliente 360.
  final bool canOpen360;

  /// Sizes the table to its rows, for the phone's one scroll.
  final bool shrinkWrap;

  /// Opens a customer's figure in the receivables drill-down: a range, Al
  /// corriente ([AgingBucket.current]) or, with `overdue`, Vencido. Null
  /// keeps every cell plain text.
  final void Function(int customerId, {AgingBucket? range, bool overdue})?
  onOpenCell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final compact = LayoutBreakpoints.isCompact(context);
    final gap = Theme.of(context).spacing.xxs;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    // Never truncated: every amount. Each column is as wide as its widest
    // amount on the page, so a seven-digit balance reads whole (#460).
    //
    // [link] names the cell's figure for the drill-down (its key suffix, and
    // the range or the overdue flag); without one, or without
    // [onOpenCell], the cell is plain text. A zero figure stays plain text
    // too: it has no orders behind it to open.
    DataTableColumn<PartyAccountSummary> money(
      String label,
      String keyName,
      Decimal Function(PartyAccountSummary) amount, {
      ({String key, AgingBucket? range, bool overdue})? link,
    }) => DataTableColumn<PartyAccountSummary>.fitted(
      label: label,
      numeric: true,
      fitText: (s) => fmt.display.currency(amount(s).toString()),
      cellBuilder: (context, s) {
        final text = fmt.display.currency(amount(s).toString());
        final textKey = Key('receivables_${keyName}_${s.partyId}');
        final open = onOpenCell;
        if (link == null || open == null || amount(s) == Decimal.zero) {
          return Text(text, key: textKey, softWrap: false);
        }
        // RecordLink pads its label by [gap] on both sides and shifts it back
        // to the leading edge; a figure aligns on the trailing edge, so move
        // it on by both gaps to sit flush with the header, as plain text does.
        return Transform.translate(
          offset: Offset(rtl ? -2 * gap : 2 * gap, 0),
          child: RecordLink(
            key: Key('receivables_cell_${link.key}_${s.partyId}'),
            label: text,
            labelKey: textKey,
            onPressed: () =>
                open(s.partyId, range: link.range, overdue: link.overdue),
          ),
        );
      },
    );

    return DataTableView<PartyAccountSummary>(
      key: const Key('receivables_table'),
      columns: [
        DataTableColumn<PartyAccountSummary>(
          label: l10n.receivablesColCustomer,
          size: ColumnSize.L,
          // Room for the name and the icon beside it.
          minWidth:
              nameColumnMinWidth(context, [
                for (final s in page.items) s.name,
              ]) +
              (canOpen360 ? kMinInteractiveDimension - 8 : 0),
          cellBuilder: (context, s) {
            final name = Tooltip(
              message: s.name,
              child: Text(
                s.name,
                key: Key('receivables_row_${s.partyId}'),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            );
            if (!canOpen360) return name;
            // The button takes the tap, so it opens Cliente 360 and not the
            // row's account.
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: name),
                IconButton(
                  key: Key('receivables_360_${s.partyId}'),
                  tooltip: l10n.customer360Title,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.insights_outlined),
                  onPressed: () => context.push(customer360Path(s.partyId)),
                ),
              ],
            );
          },
        ),
        money(l10n.receivablesColOwed, 'owed', (s) => s.owed),
        money(
          l10n.receivablesColOverdue,
          'overdue',
          (s) => s.overdue,
          link: (key: 'overdue', range: null, overdue: true),
        ),
        if (!compact) ...[
          money(
            l10n.receivablesColCurrent,
            'current',
            (s) => s.buckets.current,
            link: (key: 'current', range: AgingBucket.current, overdue: false),
          ),
          money(
            l10n.receivablesColBucket1,
            'b1',
            (s) => s.buckets.days1to30,
            link: (key: '1_30', range: AgingBucket.b1_30, overdue: false),
          ),
          money(
            l10n.receivablesColBucket2,
            'b2',
            (s) => s.buckets.days31to60,
            link: (key: '31_60', range: AgingBucket.b31_60, overdue: false),
          ),
          money(
            l10n.receivablesColBucket3,
            'b3',
            (s) => s.buckets.days61to90,
            link: (key: '61_90', range: AgingBucket.b61_90, overdue: false),
          ),
          money(
            l10n.receivablesColBucket4,
            'b4',
            (s) => s.buckets.over90,
            link: (key: '90_plus', range: AgingBucket.b90Plus, overdue: false),
          ),
          money(l10n.receivablesColNet, 'net', (s) => s.net),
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
      shrinkWrap: shrinkWrap,
      onPageChanged: onPageChanged,
      onRowTap: (s) => context.push(receivableAccountPath(s.partyId)),
    );
  }
}
