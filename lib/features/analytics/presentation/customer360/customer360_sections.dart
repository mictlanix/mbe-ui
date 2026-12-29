import 'package:data_table_2/data_table_2.dart' show ColumnSize;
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
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/measure_detail.dart';
import 'package:mbe_ui/features/analytics/domain/receivables_detail_link.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_columns.dart'
    show detailRowTargetProvider;
import 'package:mbe_ui/features/analytics/presentation/detail/detail_providers.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

// Every figure is the server's, formatted through `formattersProvider`, never
// recomputed (spec 088 FR-019). Absent sections and keys are not shown; a
// value sent as null reads "—".

/// The customer and period filter of a tap into the drill-down: the period
/// and branch the server applied to [data].
DetailQuery _customerDetail(
  Customer360 data,
  int? facilityId,
  api.DetailKind kind, {
  api.DetailFlag? flag,
  int pageIndex = 0,
}) => DetailQuery(
  kind: kind,
  flag: flag,
  start: data.start,
  end: data.end,
  facilityId: facilityId,
  filters: [
    (dimension: api.DimensionKey.customer, value: '${data.customerId}'),
  ],
  pageIndex: pageIndex,
);

/// The drill-down a tap on [measure]'s tile opens, through `kMeasureDetail`
/// and `canOpenDetail` (spec 088 research R7), or null: Ventas netas needs
/// SalesOrders (7), Devoluciones CustomerRefunds (22).
DetailQuery? _measureTarget(
  AccessControlService access,
  Customer360 data,
  int? facilityId,
  api.MeasureKey measure,
) {
  final detail = kMeasureDetail[measure];
  if (detail == null || !canOpenDetail(access, detail.kind)) return null;
  return _customerDetail(data, facilityId, detail.kind, flag: detail.flag);
}

/// The server's absolute change as a tile's change line: the unsigned
/// amount, and the direction its sign. Nothing is compared on the client.
KpiChange? _amountChange(
  AppLocalizations l10n,
  AppFormatters fmt,
  String? change,
) {
  final parsed = change == null ? null : Decimal.tryParse(change);
  if (parsed == null) return null;
  return KpiChange(
    text: l10n.customer360AmountChange(
      fmt.display.currency(parsed.abs().toString()),
    ),
    direction: switch (parsed.sign) {
      > 0 => KpiChangeDirection.up,
      < 0 => KpiChangeDirection.down,
      _ => KpiChangeDirection.flat,
    },
    // Only net sales has a change.
    trend: KpiTrend.higherIsBetter,
  );
}

/// The KPI row `customer360_kpis` (spec 088 contracts/ui-contract.md): Ventas
/// netas with its change, Devoluciones, Pagos recibidos and Margen when sent,
/// then Última compra and Pedidos por mes paged in one card. Built only for
/// a response with a sales section.
class Customer360KpiRow extends ConsumerWidget {
  const Customer360KpiRow({
    super.key,
    required this.data,
    required this.facilityId,
  });

  final Customer360 data;
  final int? facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final d = fmt.display;
    final access = ref.watch(accessControlProvider);
    final sales = data.sales!;

    VoidCallback? tap(api.MeasureKey measure) {
      final target = _measureTarget(access, data, facilityId, measure);
      if (target == null) return null;
      return () => context.push(target.toUri(analyticsDetailPath).toString());
    }

    final margin = sales.has('gross_margin')
        ? d.currency(sales.grossMargin)
        : d.percent(sales.marginPct);
    final lastPurchase = data.lastPurchase;

    final compact = LayoutBreakpoints.isCompact(context);
    // A phone wraps the cards two by two, each half the row (T036); the
    // paged card, with its page buttons, takes a whole row.
    Widget row(double? tileWidth) => KpiTileRow(
      key: const Key('customer360_kpis'),
      fillRow: !compact,
      tileWidth: tileWidth,
      groupSpan: compact ? 2 : 1,
      tiles: [
        KpiTile(
          key: const Key('customer360_kpi_net_sales'),
          icon: Icons.point_of_sale_outlined,
          label: l10n.analyticsMeasureNetSales,
          value: d.currency(sales.netSales),
          change: _amountChange(l10n, fmt, sales.netSalesChange),
          onTap: tap(api.MeasureKey.netSales),
        ),
        KpiTile(
          key: const Key('customer360_kpi_refunds'),
          icon: Icons.assignment_return_outlined,
          label: l10n.analyticsMeasureRefunds,
          value: d.currency(sales.refunds),
          onTap: tap(api.MeasureKey.refunds),
        ),
        // Sent only to a user with the payments family.
        if (sales.hasCollected)
          KpiTile(
            key: const Key('customer360_kpi_collected'),
            icon: Icons.payments_outlined,
            label: l10n.customer360KpiCollected,
            value: d.currency(sales.collected),
          ),
        // Sent only to a user with cost (37/38/39).
        if (sales.hasMargin)
          KpiTile(
            key: const Key('customer360_kpi_margin'),
            icon: Icons.trending_up,
            label: l10n.customer360KpiMargin,
            value: margin,
            sparkline: sales.has('gross_margin') && sales.has('margin_pct')
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.percent(sales.marginPct),
                        key: const Key('customer360_kpi_margin_pct'),
                      ),
                      if (sales.partialCostCoverage case final coverage?)
                        Tooltip(
                          message: l10n.customer360MarginCoverageTooltip,
                          child: Text(
                            l10n.customer360MarginCoverage(d.percent(coverage)),
                            key: const Key('customer360_kpi_margin_coverage'),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ),
                    ],
                  )
                : null,
          ),
      ],
      group: KpiTileGroup(
        key: const Key('customer360_kpi_more'),
        previousButtonKey: const Key('customer360_kpi_more_previous'),
        nextButtonKey: const Key('customer360_kpi_more_next'),
        tiles: [
          KpiTile(
            key: const Key('customer360_kpi_last_purchase'),
            icon: Icons.event_outlined,
            label: l10n.customer360KpiLastPurchase,
            value: lastPurchase == null
                ? l10n.customer360NoPurchases
                : d.date(lastPurchase.toLocal()),
          ),
          KpiTile(
            key: const Key('customer360_kpi_orders_per_month'),
            icon: Icons.receipt_long_outlined,
            label: l10n.customer360KpiOrdersPerMonth,
            value: d.quantity(data.ordersPerMonth),
          ),
          KpiTile(
            key: const Key('customer360_kpi_days_between_orders'),
            icon: Icons.date_range_outlined,
            label: l10n.customer360KpiDaysBetweenOrders,
            value: d.quantity(data.daysBetweenOrders),
          ),
        ],
      ),
    );
    if (!compact) return row(null);
    return LayoutBuilder(
      builder: (context, constraints) =>
          row(KpiTileRow.twoUpWidth(constraints.maxWidth)),
    );
  }
}

/// A section card: its title, then [child].
class Customer360Card extends StatelessWidget {
  const Customer360Card({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(spacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing.fieldGapVertical,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            child,
          ],
        ),
      ),
    );
  }
}

/// A table's title, then the table (#563): no card, because the table draws
/// its own border.
class AnalyticsTableSection extends StatelessWidget {
  const AnalyticsTableSection({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.fieldGapVertical,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        child,
      ],
    );
  }
}

String _agingLabel(AppLocalizations l10n, AgingBucket bucket) =>
    switch (bucket) {
      AgingBucket.current => l10n.receivablesColCurrent,
      AgingBucket.b1_30 => l10n.receivablesRange30,
      AgingBucket.b31_60 => l10n.receivablesRange60,
      AgingBucket.b61_90 => l10n.receivablesRange90,
      AgingBucket.b90Plus => l10n.receivablesRangeOver90,
    };

/// Antigüedad del saldo `customer360_aging`: the balance at the server's day
/// ("(hoy)" and "Saldo actual" for today, "Saldo al" a past month-end,
/// mbe-api#388) and the ranges the server sent, in fixed order (a range it
/// left out is absent, never zero), each with the server's share where sent.
/// With SalesOrders (7) and a receivables right (18 or 46), each range
/// that is not zero opens its orders at that day (spec 088 research R3).
class Customer360AgingCard extends ConsumerWidget {
  const Customer360AgingCard({
    super.key,
    required this.data,
    required this.facilityId,
  });

  final Customer360 data;
  final int? facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final d = ref.watch(formattersProvider).display;
    final aging = data.aging!;
    final today = ref.watch(analyticsTodayProvider);
    final past = aging.day.isBefore(
      DateTime(today.year, today.month, today.day),
    );
    final canOpen = canOpenDetail(
      ref.watch(accessControlProvider),
      api.DetailKind.receivables,
    );

    Widget row(AgingBucket bucket) {
      // A range at zero has no orders to list (#600).
      final amount = Decimal.tryParse(aging.ranges[bucket] ?? '');
      final linked = canOpen && amount != Decimal.zero;
      final share = aging.shares[bucket];
      final content = Padding(
        padding: EdgeInsets.symmetric(vertical: spacing.xs),
        child: Row(
          spacing: spacing.sm,
          children: [
            Expanded(
              child: Text(
                _agingLabel(l10n, bucket),
                style: linked
                    ? TextStyle(color: theme.colorScheme.primary)
                    : null,
              ),
            ),
            if (share != null)
              Text(
                d.percent(share),
                key: Key('customer360_aging_share_${bucket.wire}'),
                style: theme.textTheme.bodySmall,
              ),
            Text(
              d.currency(aging.ranges[bucket]),
              key: Key('customer360_aging_amount_${bucket.wire}'),
            ),
          ],
        ),
      );
      if (!linked) {
        return KeyedSubtree(
          key: Key('customer360_aging_${bucket.wire}'),
          child: content,
        );
      }
      return InkWell(
        key: Key('customer360_aging_${bucket.wire}'),
        onTap: () => context.push(
          receivablesDetailLocation(
            asOf: past ? aging.day : today,
            customerId: data.customerId,
            range: bucket,
            facilityId: facilityId,
          ),
        ),
        child: content,
      );
    }

    return Customer360Card(
      key: const Key('customer360_aging'),
      title: past ? l10n.customer360AgingPast : l10n.customer360Aging,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CompactField(
            label: past
                ? l10n.customer360BalanceAt(d.date(aging.day))
                : l10n.customer360BalanceToday,
            child: Text(
              d.currency(aging.receivable),
              key: const Key('customer360_aging_balance'),
              style: theme.textTheme.titleLarge,
            ),
          ),
          for (final bucket in AgingBucket.values)
            if (aging.ranges.containsKey(bucket)) row(bucket),
        ],
      ),
    );
  }
}

/// Productos más comprados `customer360_top_products`: the server's top
/// products with their net units and net sales, and Otros. The response labels each
/// product with its code and name together and sends no separate code, so
/// one Producto column holds the label (no Código column).
class Customer360TopProductsSection extends ConsumerWidget {
  const Customer360TopProductsSection({super.key, required this.top});

  final Customer360TopProducts top;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final d = ref.watch(formattersProvider).display;
    final others = top.others;
    final rows = [
      ...top.items,
      // Display only: the server's Otros figure in a row of its own.
      if (others != null)
        CustomerTopProduct(
          productId: null,
          code: null,
          name: l10n.analyticsOthers,
          netSales: others,
          units: top.othersUnits,
        ),
    ];

    return AnalyticsTableSection(
      key: const Key('customer360_top_products'),
      title: l10n.customer360TopProducts,
      child: top.items.isEmpty
          ? Text(
              l10n.customer360TopEmpty,
              key: const Key('customer360_top_empty'),
            )
          : DataTableView<CustomerTopProduct>(
              key: const Key('customer360_top_products_table'),
              shrinkWrap: true,
              margin: EdgeInsets.zero,
              rows: rows,
              columns: [
                DataTableColumn<CustomerTopProduct>.text(
                  label: l10n.analyticsColProduct,
                  size: ColumnSize.L,
                  text: (p) => p.name,
                ),
                DataTableColumn<CustomerTopProduct>.fitted(
                  label: l10n.analyticsMeasureUnits,
                  numeric: true,
                  fitText: (p) => d.quantity(p.units),
                  cellBuilder: (context, p) => Text(d.quantity(p.units)),
                ),
                DataTableColumn<CustomerTopProduct>.fitted(
                  label: l10n.analyticsMeasureNetSales,
                  numeric: true,
                  fitText: (p) => d.currency(p.netSales),
                  cellBuilder: (context, p) => Text(d.currency(p.netSales)),
                ),
              ],
            ),
    );
  }
}

/// Devoluciones `customer360_refunds`, only with CustomerRefunds (22): the
/// refunds drill-down for the customer and period, a page at a time, each
/// row opening its refund.
// simplified: pages of the drill-down's fixed 20 (`kDetailPageSize`) rather
// than the 10 the plan names, because `DetailQuery` has no page size; when
// it gains one, pass 10 here.
class Customer360RefundsSection extends ConsumerStatefulWidget {
  const Customer360RefundsSection({
    super.key,
    required this.data,
    required this.facilityId,
  });

  final Customer360 data;
  final int? facilityId;

  @override
  ConsumerState<Customer360RefundsSection> createState() =>
      _Customer360RefundsSectionState();
}

class _Customer360RefundsSectionState
    extends ConsumerState<Customer360RefundsSection> {
  int _pageIndex = 0;

  @override
  void didUpdateWidget(Customer360RefundsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new period or branch starts again from the first page.
    if (oldWidget.data.start != widget.data.start ||
        oldWidget.data.end != widget.data.end ||
        oldWidget.facilityId != widget.facilityId) {
      _pageIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final d = ref.watch(formattersProvider).display;
    final query = _customerDetail(
      widget.data,
      widget.facilityId,
      api.DetailKind.refunds,
      pageIndex: _pageIndex,
    );
    final state = ref.watch(detailPageProvider(query));

    final Widget child = switch (state) {
      AsyncValue(hasError: true, :final error) when !state.isLoading => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.xs,
        children: [
          if (error is AppError) ErrorBanner(error: error),
          TextButton(
            key: const Key('customer360_refunds_retry'),
            onPressed: () => ref.invalidate(detailPageProvider(query)),
            child: Text(l10n.retryButton),
          ),
        ],
      ),
      AsyncValue(:final value?) when value.page.total == 0 => Text(
        l10n.refundsEmpty,
        key: const Key('customer360_refunds_empty'),
      ),
      AsyncValue(:final value?) => DataTableView<api.AnalyticsDetailItem>(
        key: const Key('customer360_refunds_table'),
        shrinkWrap: true,
        margin: EdgeInsets.zero,
        rows: value.page.items,
        pagination: value.page,
        onPageChanged: (index) => setState(() => _pageIndex = index),
        onRowTap: (item) async {
          final target = await ref.read(detailRowTargetProvider(item).future);
          if (target != null && context.mounted) context.push(target);
        },
        columns: [
          DataTableColumn<api.AnalyticsDetailItem>.id(
            label: l10n.analyticsColFolio,
            size: ColumnSize.S,
            text: (i) => i.folio ?? emptyValuePlaceholder,
          ),
          DataTableColumn<api.AnalyticsDetailItem>.timestamp(
            label: l10n.analyticsColDate,
            text: (i) => d.date(i.date?.toLocal()),
          ),
          DataTableColumn<api.AnalyticsDetailItem>.fitted(
            label: l10n.receivableColAmount,
            numeric: true,
            fitText: (i) => d.currency(i.amount),
            cellBuilder: (context, i) => Text(d.currency(i.amount)),
          ),
        ],
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };

    return AnalyticsTableSection(
      key: const Key('customer360_refunds'),
      title: l10n.analyticsMeasureRefunds,
      child: child,
    );
  }
}

/// Crédito `customer360_credit`: the balance at the aging card's day, the
/// credit limit, its use and the company-wide balance it reads (research R1,
/// mbe-api#388), and what is overdue. "Ver cartera del
/// cliente" opens 083's account with Accounts receivable (18) read; a
/// branch-scoped user is told the limit and use cover the whole company.
class Customer360CreditCard extends ConsumerWidget {
  const Customer360CreditCard({super.key, required this.data});

  final Customer360 data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final d = ref.watch(formattersProvider).display;
    final aging = data.aging!;
    final canOpenAccount = ref
        .watch(accessControlProvider)
        .can(SystemObject.accountsReceivable, AccessRight.read);
    final scoped = ref.watch(accountsScopeProvider) is! WideAccountsScope;

    Widget fact(String key, String label, String value) => CompactField(
      label: label,
      child: Text(value, key: Key('customer360_credit_$key')),
    );

    return Customer360Card(
      key: const Key('customer360_credit'),
      title: l10n.customer360Credit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.fieldGapVertical,
        children: [
          fact(
            'balance',
            l10n.receivablesBalance,
            d.currency(aging.receivable),
          ),
          fact(
            'limit',
            l10n.analyticsMeasureCreditLimit,
            d.currency(data.creditLimit),
          ),
          fact(
            'utilization',
            l10n.analyticsMeasureCreditUtilization,
            d.percent(data.creditUtilization),
          ),
          fact(
            'owed_company',
            l10n.customer360OwedCompany,
            d.currency(data.owedCompany),
          ),
          fact(
            'overdue',
            l10n.receivablesColOverdue,
            d.currency(aging.overdue),
          ),
          if (scoped)
            Text(
              l10n.customer360CompanyWide,
              key: const Key('customer360_company_wide'),
              style: theme.textTheme.bodySmall,
            ),
          if (canOpenAccount)
            TextButton(
              key: const Key('customer360_open_account'),
              onPressed: () =>
                  context.push('$receivablesPath/${data.customerId}'),
              child: Text(l10n.customer360OpenAccount),
            ),
        ],
      ),
    );
  }
}
