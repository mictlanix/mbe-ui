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
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_columns.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_filter_sheet.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_providers.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// An alert's drill-down (spec 085 US3, contracts/ui-contract.md
/// "Drill-down"): the documents behind it, 20 per page, with the server's
/// sums of the whole list, the period, branch and VAT the server applied, and
/// rows that open their document.
///
/// A top-level page pushed over Tablero, gated like it by any tile family's
/// read right (`_routeGate`); the server also needs READ on the kind's
/// documents: SalesOrders (7) for orders and lines, CustomerRefunds (22) for
/// refunds. Read-only, so the app bar has no record actions.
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

    return Scaffold(
      appBar: AppBar(
        leading: const RecordBackButton(fallback: analyticsPath),
        title: Text(
          _title(l10n, q, branch),
          key: const Key('analytics_detail_title'),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          CatalogFilterBar(filters: [AnalyticsDetailFiltersButton(query: q)]),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.screenMargin),
            child: Text(
              _scopeLine(l10n, fmt, ref, q, branch, detail.value?.asOf),
              key: const Key('analytics_detail_scope'),
            ),
          ),
          Expanded(
            child: CatalogListStateView<api.AnalyticsDetailItem>(
              state: detail.whenData((d) => d.page),
              isFiltered: false,
              emptyMessage: l10n.analyticsDetailEmpty,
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
/// label when the address names no alert.
String _title(AppLocalizations l10n, DetailQuery q, String? branch) {
  final key = q.alertKey;
  if (key != null) return alertLabel(l10n, key, facilityName: branch);
  return switch (q.kind) {
    api.DetailKind.orders => l10n.analyticsDetailKindOrders,
    api.DetailKind.lines => l10n.analyticsDetailKindLines,
    api.DetailKind.refunds => l10n.analyticsDetailKindRefunds,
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

/// What the server applied (FR-020): the period (or "Al {fecha}" for
/// `overdue`, whose period the server ignores), the branch and the VAT
/// treatment. The "as of" date is the response's; until it arrives, today.
String _scopeLine(
  AppLocalizations l10n,
  AppFormatters fmt,
  WidgetRef ref,
  DetailQuery q,
  String? branch,
  DateTime? asOf,
) {
  final d = fmt.display;
  final branchText = branch ?? l10n.analyticsAllBranches;
  final vat = q.vat == api.VatTreatment.included
      ? l10n.analyticsVatIncluded
      : l10n.analyticsVatExcluded;
  if (q.flag == api.DetailFlag.overdue) {
    final date = asOf?.toLocal() ?? ref.watch(analyticsTodayProvider);
    return l10n.analyticsDetailAsOf(d.date(date), branchText, vat);
  }
  final period = l10n.dateRangeFilterRange(d.date(q.start), d.date(q.end));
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
    final sums = page.sums;
    final rowsOpen = detailRowsOpen(
      ref.watch(accessControlProvider),
      query.kind,
    );

    KpiTile sum(String key, IconData icon, String label, String value) =>
        KpiTile(
          key: Key('analytics_detail_sum_$key'),
          icon: icon,
          value: value,
          label: label,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.screenMargin),
          child: KpiTileRow(
            key: const Key('analytics_detail_sums'),
            tiles: [
              sum(
                'total',
                Icons.receipt_long_outlined,
                l10n.analyticsDetailDocuments,
                d.count(page.page.total),
              ),
              if (sums.containsKey('amount'))
                sum(
                  'amount',
                  Icons.payments_outlined,
                  query.flag == api.DetailFlag.overdue
                      ? l10n.analyticsDetailBalance
                      : l10n.analyticsDetailAmount,
                  d.currency(sums['amount']),
                ),
              if (sums.containsKey('quantity'))
                sum(
                  'quantity',
                  Icons.inventory_2_outlined,
                  l10n.analyticsDetailQuantity,
                  d.quantity(sums['quantity']),
                ),
              if (sums.containsKey('discount'))
                sum(
                  'discount',
                  Icons.percent_outlined,
                  l10n.analyticsDetailDiscount,
                  d.currency(sums['discount']),
                ),
              if (page.showsCost)
                sum(
                  'cost',
                  Icons.price_change_outlined,
                  l10n.analyticsDetailCost,
                  d.currency(sums['cost']),
                ),
              if (page.showsMargin)
                sum(
                  'margin',
                  Icons.trending_up,
                  l10n.analyticsDetailMargin,
                  d.currency(sums['margin']),
                ),
            ],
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
            ),
          ),
        ),
      ],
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
