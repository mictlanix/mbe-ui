import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/export_button.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/saved_view_target.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_scope.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_columns.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_filter_sheet.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/filter_value_name.dart';
import 'package:mbe_ui/features/analytics/presentation/views/save_view_button.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/analytics/presentation/history_missing_note.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// An alert's drill-down (spec 085 US3, contracts/ui-contract.md
/// "Drill-down"): the documents behind it, 20 per page, with the server's
/// sums of the whole list, the period, branch and VAT the server applied, and
/// rows that open their document.
///
/// A top-level page pushed over Tablero, gated like it by any tile family's
/// read right (`_routeGate`); the server also needs READ on the kind's
/// documents: SalesOrders (7) for orders and lines, CustomerRefunds (22) for
/// refunds; Kardex (32) or Store movements (99) for movements. Read-only, so
/// the app bar has no record actions.
///
/// [query] is null for an address that doesn't parse, which shows the
/// not-found state, as does a kind this spec doesn't build.
class AnalyticsDetailScreen extends ConsumerWidget {
  const AnalyticsDetailScreen({super.key, required this.query});

  final DetailQuery? query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final q = query;
    if (q == null || !kBuiltDetailKinds.contains(q.kind)) {
      return Scaffold(
        appBar: AppBar(
          leading: const RecordBackButton(fallback: analyticsPath),
          title: Text(l10n.analyticsDashboardTitle),
        ),
        body: const _NotFound(),
      );
    }

    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final detail = ref.watch(detailPageProvider(q));
    final branch = _branchName(l10n, ref, q.facilityId);
    final scope = _scopeLine(l10n, fmt, ref, q, branch, detail.value?.asOf);

    // The list is empty because its month-end was never recorded (#556).
    final missing = !detail.isLoading && !detail.hasError
        ? detail.value?.missingMonthEnds ?? const <DateTime>[]
        : const <DateTime>[];

    final asOfList = q.asOfDate(ref.watch(analyticsTodayProvider)) != null;

    return Scaffold(
      appBar: AppBar(
        leading: const RecordBackButton(fallback: analyticsPath),
        title: Text(
          _title(l10n, fmt, q, branch),
          key: const Key('analytics_detail_title'),
        ),
        actions: [
          SaveViewButton(
            key: const Key('detail_save_view'),
            target: DetailTarget.from(
              q,
              scope: ref.watch(analyticsScopeProvider(_isCommissions(q))),
              today: ref.watch(analyticsTodayProvider),
            ),
          ),
          SizedBox(width: spacing.xs),
          Padding(
            padding: EdgeInsetsDirectional.only(
              end: LayoutBreakpoints.isExpanded(context)
                  ? spacing.screenMargin
                  : 0,
            ),
            child: ExportButton(
              buttonKey: const Key('analytics_export'),
              compact: !LayoutBreakpoints.isExpanded(context),
              onPressed: switch (detail.value) {
                final DetailPage page
                    when !detail.isLoading && page.page.total > 0 =>
                  () => showAnalyticsExportDialog(
                    context,
                    source: DetailExportSource(q),
                    title: _title(l10n, fmt, q, branch),
                    total: page.page.total,
                    scope: scope,
                  ),
                _ => null,
              },
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          CatalogFilterBar(
            filters: [
              AnalyticsDetailFiltersButton(query: q),
              // Spec 088: the receivables list narrowed to overdue orders.
              if (q.kind == api.DetailKind.receivables &&
                  q.flag == api.DetailFlag.overdue)
                Chip(
                  key: const Key('analytics_detail_flag_overdue'),
                  label: Text(l10n.receivablesFilterOverdueOnly),
                ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.screenMargin),
            child: Text(scope, key: const Key('analytics_detail_scope')),
          ),
          if (missing.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.screenMargin),
              child: HistoryMissingNote(
                key: const Key('analytics_detail_history_missing'),
                monthEnds: missing,
              ),
            )
          else
            Expanded(
              child: CatalogListStateView<api.AnalyticsDetailItem>(
                state: detail.whenData((d) => d.page),
                isFiltered: false,
                emptyMessage: asOfList
                    ? l10n.analyticsDetailEmptyAsOf
                    : l10n.analyticsDetailEmpty,
                clearFiltersLabel: l10n.clearAllFilters,
                onClearFilters: () {},
                retryLabel: l10n.retryButton,
                onRetry: () => ref.invalidate(detailPageProvider(q)),
                onData: (_) => _DetailBody(query: q, page: detail.value!),
              ),
            ),
        ],
      ),
    );
  }
}

/// The alert's label (with the branch for a refund alert), or the kind's
/// label when the address names no alert; receivables read "Cartera abierta
/// al {fecha}", the balance date.
String _title(
  AppLocalizations l10n,
  AppFormatters fmt,
  DetailQuery q,
  String? branch,
) {
  final key = q.alertKey;
  if (key != null) return alertLabel(l10n, key, facilityName: branch);
  return switch (q.kind) {
    api.DetailKind.receivables => l10n.receivablesDetailTitle(
      fmt.display.date(q.end),
    ),
    api.DetailKind.orders => l10n.analyticsDetailKindOrders,
    api.DetailKind.lines => l10n.analyticsDetailKindLines,
    api.DetailKind.refunds => l10n.analyticsDetailKindRefunds,
    api.DetailKind.movements => l10n.analyticsDetailKindMovements,
    api.DetailKind.commissionLines => l10n.analyticsDetailKindCommissionLines,
    api.DetailKind.invoices => l10n.analyticsDetailKindInvoices,
    api.DetailKind.uninvoicedLines => l10n.analyticsDetailKindUninvoicedLines,
    api.DetailKind.purchases => l10n.analyticsDetailKindPurchases,
    // Spec 089: named by the flag, the documents behind the figure.
    api.DetailKind.payments => switch (q.flag) {
      api.DetailFlag.collected => l10n.analyticsDetailKindPaymentsCollected,
      api.DetailFlag.paidOut => l10n.analyticsDetailKindRefundsPaidOut,
      api.DetailFlag.storeCredit => l10n.analyticsDetailKindStoreCredit,
      _ => l10n.analyticsDetailKindPayments,
    },
    _ => l10n.analyticsDetailKindStock,
  };
}

/// The branch's name with Facilities (29) read, otherwise "Sucursal #id";
/// null for every branch.
String? _branchName(AppLocalizations l10n, WidgetRef ref, int? facilityId) {
  if (facilityId == null) return null;
  final canRead = ref
      .watch(accessControlProvider)
      .can(SystemObject.facilities, AccessRight.read);
  final name = canRead
      ? ref.watch(facilityDisplayNameProvider(facilityId)).value
      : null;
  return name ?? entityRef(l10n, EntityKind.facility, facilityId);
}

/// The branch the scope line names: [branch], the one the address asks for,
/// else the only one a user limited to a branch gets, else every branch. Null
/// when a filter already names the branch.
String? _scopeBranch(
  AppLocalizations l10n,
  WidgetRef ref,
  DetailQuery q,
  String? branch,
) {
  if (branch != null) return branch;
  if (q.filters.any((f) => f.dimension == api.DimensionKey.facility)) {
    return null;
  }
  // Their own branch: read without Facilities (29), as Explorar does.
  return switch (ref.watch(analyticsScopeProvider(_isCommissions(q)))) {
    ScopedAccountsScope(:final facilityId) =>
      ref.watch(facilityDisplayNameProvider(facilityId)).value ??
          entityRef(l10n, EntityKind.facility, facilityId),
    _ => l10n.analyticsAllBranches,
  };
}

/// The overdue credit orders: a list of balances, the same with VAT or without
/// (#509).
bool _isOverdueBalance(DetailQuery q) =>
    q.kind == api.DetailKind.orders && q.flag == api.DetailFlag.overdue;

/// The sums that say nothing about [q]'s documents, which the server sends as
/// zeros that read as real figures: an overdue order is a balance (#509), and
/// a payment has only its amount (#617).
bool _hasOnlyAmount(DetailQuery q) =>
    _isOverdueBalance(q) || q.kind == api.DetailKind.payments;

bool _isCommissions(DetailQuery q) => q.kind == api.DetailKind.commissionLines;

/// What the server applied (FR-020): the period (or "Al {fecha}" for
/// `overdue`, whose period the server ignores, and for receivables, a
/// balance at their date), the branch, the list's filters by name and, for a
/// period, the VAT treatment, except for payments (#617) and commissions
/// (#625), which VAT doesn't affect. The "as of" date is the response's; until
/// it arrives, today.
String _scopeLine(
  AppLocalizations l10n,
  AppFormatters fmt,
  WidgetRef ref,
  DetailQuery q,
  String? branch,
  DateTime? asOf,
) {
  final d = fmt.display;
  final branchText = [
    ?_scopeBranch(l10n, ref, q, branch),
    for (final f in q.filters)
      filterScopeText(
        l10n,
        ref,
        f.dimension,
        f.value,
        commissions: _isCommissions(q),
      ),
  ].join(' · ');
  final date = q.asOfDate(asOf?.toLocal() ?? ref.watch(analyticsTodayProvider));
  if (date != null) {
    // A balance is the same with VAT or without (#509, #597).
    return l10n.analyticsDetailAsOfBalance(d.date(date), branchText);
  }
  final period = l10n.dateRangeFilterRange(d.date(q.start), d.date(q.end));
  if (q.kind == api.DetailKind.payments || _isCommissions(q)) {
    return '$period · $branchText';
  }
  final vat = q.vat == api.VatTreatment.included
      ? l10n.analyticsVatIncluded
      : l10n.analyticsVatExcluded;
  return l10n.analyticsDetailScope(period, branchText, vat);
}

/// The sums row and the table of a loaded page.
class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.query, required this.page});

  final DetailQuery query;
  final DetailPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final d = fmt.display;
    final sums = _hasOnlyAmount(query)
        ? {
            for (final MapEntry(:key, :value) in page.sums.entries)
              if (key == 'amount') key: value,
          }
        : page.sums;
    final rowsOpen = detailRowsOpen(
      ref.watch(accessControlProvider),
      query.kind,
    );

    // (key, icon, label, figure) of each sum the server sent.
    final figures = <(String, IconData, String, String)>[
      (
        'total',
        Icons.receipt_long_outlined,
        l10n.analyticsDetailRows(detailRowNoun(query.kind, query.flag)),
        d.count(page.page.total),
      ),
      if (sums.containsKey('amount'))
        (
          'amount',
          Icons.payments_outlined,
          query.flag == api.DetailFlag.overdue ||
                  query.kind == api.DetailKind.receivables
              ? l10n.analyticsDetailBalance
              : query.kind == api.DetailKind.commissionLines
              ? l10n.commissionColumnCommission
              : detailAmountLabel(l10n, query.kind),
          d.currency(sums['amount']),
        ),
      // The fiscal documents' sums (spec 091 research R6), each only when the
      // server sent it.
      if (query.kind == api.DetailKind.invoices) ...[
        if (sums.containsKey('invoiced'))
          (
            'invoiced',
            Icons.request_quote_outlined,
            l10n.analyticsMeasureInvoiced,
            d.currency(sums['invoiced']),
          ),
        if (sums.containsKey('output_vat'))
          (
            'output_vat',
            Icons.percent_outlined,
            l10n.analyticsMeasureOutputVat,
            d.currency(sums['output_vat']),
          ),
        if (sums.containsKey('payment_receipts'))
          (
            'payment_receipts',
            Icons.receipt_outlined,
            l10n.analyticsMeasurePaymentReceipts,
            d.currency(sums['payment_receipts']),
          ),
      ],
      if (query.kind == api.DetailKind.purchases &&
          sums.containsKey('received'))
        (
          'received',
          Icons.move_to_inbox_outlined,
          l10n.fiscalColReceived,
          d.quantity(sums['received']),
        ),
      // The commission lines' base (spec 090 research R8).
      if (query.kind == api.DetailKind.commissionLines &&
          sums.containsKey('base'))
        (
          'base',
          Icons.account_balance_wallet_outlined,
          l10n.commissionColumnBase,
          d.currency(sums['base']),
        ),
      // Movements (spec 087 research R7): units in, out and net, each the
      // server's sum.
      if (sums.containsKey('units_in'))
        (
          'units_in',
          Icons.south_west,
          l10n.analyticsMeasureUnitsIn,
          d.quantity(sums['units_in']),
        ),
      if (sums.containsKey('units_out'))
        (
          'units_out',
          Icons.north_east,
          l10n.analyticsMeasureUnitsOut,
          d.quantity(sums['units_out']),
        ),
      if (sums.containsKey('quantity'))
        (
          'quantity',
          Icons.inventory_2_outlined,
          query.kind == api.DetailKind.movements
              ? l10n.analyticsMeasureUnits
              : l10n.analyticsDetailQuantity,
          d.quantity(sums['quantity']),
        ),
      if (sums.containsKey('value'))
        (
          'value',
          Icons.inventory_outlined,
          l10n.analyticsColStockValue,
          d.currency(sums['value']),
        ),
      if (sums.containsKey('discount'))
        (
          'discount',
          Icons.percent_outlined,
          l10n.analyticsDetailDiscount,
          d.currency(sums['discount']),
        ),
      if (page.showsCost && sums.containsKey('cost'))
        (
          'cost',
          Icons.price_change_outlined,
          l10n.analyticsDetailCost,
          d.currency(sums['cost']),
        ),
      if (page.showsMargin && sums.containsKey('margin'))
        (
          'margin',
          Icons.trending_up,
          l10n.analyticsDetailMargin,
          d.currency(sums['margin']),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.screenMargin),
          // A phone shows the sums as a wrapping strip, as the Kardex does
          // (#342): six tiles at the largest text size left the table no
          // room (T035). Wider screens keep one row of tiles.
          child: LayoutBreakpoints.isCompact(context)
              ? FactStripRow(
                  key: const Key('analytics_detail_sums'),
                  facts: [
                    for (final (key, _, label, value) in figures)
                      CompactField(
                        label: label,
                        child: Text(
                          value,
                          key: Key('analytics_detail_sum_$key'),
                        ),
                      ),
                  ],
                  trailing: const SizedBox.shrink(),
                )
              : _SumsRow(figures: figures),
        ),
        if (page.partialCostCoverage case final coverage?)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.screenMargin),
            child: InfoBanner(
              key: const Key('analytics_detail_cost_coverage'),
              message: l10n.analyticsDetailCostCoverage(d.percent(coverage)),
            ),
          ),
        Expanded(
          child: DataTableView<api.AnalyticsDetailItem>(
            key: const Key('analytics_detail_table'),
            rows: page.page.items,
            pagination: page.page,
            onPageChanged: (index) =>
                goToDetail(context, query.copyWith(pageIndex: index)),
            frozenColumns: 1,
            onRowTap: rowsOpen
                ? (item) async {
                    final target = await ref.read(
                      detailRowTargetProvider(item).future,
                    );
                    if (target != null && context.mounted) {
                      context.push(target);
                    }
                  }
                : null,
            columns: detailColumns(
              l10n: l10n,
              fmt: fmt,
              kind: query.kind,
              flag: query.flag,
              page: page,
              showAgent: ref
                  .watch(accessControlProvider)
                  .can(SystemObject.commissionsBySalesPerson, AccessRight.read),
            ),
          ),
        ),
      ],
    );
  }
}

/// The sums as one row of tiles (the list-screen convention, #446): when
/// they don't all fit on it, the count and the first sum stay tiles and the
/// rest page in one card. Six sums at the largest text size otherwise took
/// two rows and left the table no room at 1280 × 800 (T035).
class _SumsRow extends StatelessWidget {
  const _SumsRow({required this.figures});

  final List<(String, IconData, String, String)> figures;

  @override
  Widget build(BuildContext context) {
    KpiTile tile((String, IconData, String, String) f) => KpiTile(
      key: Key('analytics_detail_sum_${f.$1}'),
      icon: f.$2,
      label: f.$3,
      value: f.$4,
    );
    final width = KpiTileRow.widthFor(context, [for (final f in figures) f.$4]);
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = KpiTileRow.spacing;
        final fit = ((constraints.maxWidth + gap) / (width + gap)).floor();
        final fitsOneRow = figures.length <= fit;
        return KpiTileRow(
          key: const Key('analytics_detail_sums'),
          tileWidth: width,
          tiles: [
            for (final f in fitsOneRow ? figures : figures.take(2)) tile(f),
          ],
          group: fitsOneRow
              ? null
              : KpiTileGroup(
                  key: const Key('analytics_detail_sums_more'),
                  previousButtonKey: const Key(
                    'analytics_detail_sums_previous',
                  ),
                  nextButtonKey: const Key('analytics_detail_sums_next'),
                  tiles: [for (final f in figures.skip(2)) tile(f)],
                ),
        );
      },
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Padding(
      padding: EdgeInsets.all(spacing.screenMargin),
      child: Column(
        key: const Key('analytics_detail_not_found'),
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.fieldGapVertical,
        children: [
          InfoBanner(message: l10n.analyticsDetailNotFound),
          OutlinedButton(
            key: const Key('analytics_detail_back_to_dashboard'),
            onPressed: () => backToList(context, analyticsPath),
            child: Text(l10n.analyticsDetailBackToDashboard),
          ),
        ],
      ),
    );
  }
}
