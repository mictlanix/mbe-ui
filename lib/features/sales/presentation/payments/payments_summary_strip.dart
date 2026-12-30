import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart' show toAppError;
import 'package:mbe_ui/features/analytics/domain/payments_detail_link.dart';
import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_summary_provider.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Pagos' summary (spec 089 US1, US2, contracts/ui-contract.md): one KPI
/// row with Pagos, Cobrado and Reembolsos pagados, the breakdown by payment
/// method or branch in one paged card, and a caption saying what it counts
/// and what it leaves out.
///
/// Without [summaryKey] (no period) it asks for one and makes no request.
/// With [canOpen] (CustomerPayments 8 read, see `canOpenDetail`) a non-zero
/// figure opens the payments behind it. The screen leaves this out for a
/// user without the payments family.
class PaymentsSummaryStrip extends ConsumerWidget {
  const PaymentsSummaryStrip({
    super.key,
    required this.summaryKey,
    required this.unapplied,
    required this.canOpen,
  });

  final PaymentsSummaryKey? summaryKey;

  /// The active list filters the summary doesn't apply, named in the
  /// caption.
  final List<UnappliedFilter> unapplied;

  final bool canOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final key = summaryKey;
    if (key == null) {
      return Text(
        l10n.paymentsSummaryNeedsPeriod,
        key: const Key('payments_summary_needs_period'),
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    final fmt = ref.watch(formattersProvider);
    final state = ref.watch(paymentsSummaryProvider(key));
    final summary = state.value;
    if (summary == null && state.hasError) {
      return _SummaryFailed(
        error: toAppError(state.error!),
        onRetry: () => ref.invalidate(paymentsSummaryProvider(key)),
      );
    }

    VoidCallback? open(
      api.DetailFlag flag, {
      ({api.DimensionKey dimension, String value})? row,
    }) {
      if (!canOpen) return null;
      final location = paymentsDetailLocation(
        start: key.start,
        end: key.end,
        facilityId: key.facilityId,
        customerId: key.customerId,
        methodCode: key.methodCode,
        cashSessionId: key.cashSessionId,
        flag: flag,
        row: row,
      );
      return location == null ? null : () => context.push(location);
    }

    final tiles = paymentsSummaryTiles(
      summary: summary,
      by: key.by,
      fmt: fmt,
      l10n: l10n,
      open: open,
    );
    final spacing = Theme.of(context).spacing;
    final caption = [
      l10n.paymentsSummaryCaption,
      if (unapplied.isNotEmpty)
        l10n.paymentsSummaryNotApplied(
          unapplied
              .map(
                (f) => switch (f) {
                  UnappliedFilter.verified =>
                    l10n.paymentsSummaryFilterVerified,
                  UnappliedFilter.search => l10n.paymentsSummaryFilterSearch,
                },
              )
              .join(', '),
        ),
      if (summary?.branchOnly ?? false) l10n.paymentsSummaryBranchOnly,
    ].join(' ');

    final Widget figures;
    if (LayoutBreakpoints.isCompact(context)) {
      // A phone keeps every figure as a wrapping fact, as Cuentas por cobrar
      // does (spec 088 US7), each tapping as its tile does.
      Widget fact(KpiTile t) {
        final field = CompactField(
          label: t.label,
          onTap: t.onTap,
          child: Text(t.value, key: t.key, softWrap: false),
        );
        return t.tooltip == null
            ? field
            : Tooltip(message: t.tooltip, child: field);
      }

      figures = FactStripRow(
        key: const Key('payments_summary'),
        facts: [
          for (final t in [...tiles.main, ...tiles.group]) fact(t),
        ],
        trailing: const SizedBox.shrink(),
      );
    } else {
      figures = KpiTileRow(
        key: const Key('payments_summary'),
        tiles: tiles.main,
        group: tiles.group.isEmpty
            ? null
            : KpiTileGroup(
                key: const Key('payments_summary_group'),
                tiles: tiles.group,
                previousButtonKey: const Key('payments_summary_group_previous'),
                nextButtonKey: const Key('payments_summary_group_next'),
                positionKey: const Key('payments_summary_group_position'),
              ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sm,
      children: [
        figures,
        Text(
          caption,
          key: const Key('payments_summary_caption'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// The summary's tiles (spec 089 contracts/ui-contract.md), every figure the
/// server's, formatted: counts as sent, money through the formatters. While
/// loading ([summary] null) every value reads "—". A figure opens the
/// payments behind it through [open] unless it is zero; a row with the
/// server's "none" value is labelled "Sin valor" and opens nothing.
///
/// - main: Pagos and Cobrado (collected), Reembolsos pagados (paid out);
/// - group: one tile per row, the largest Cobrado first and none for a row
///   with no payments and no amount (#619), the count in its tooltip; then
///   Otros.
({List<KpiTile> main, List<KpiTile> group}) paymentsSummaryTiles({
  required PaymentsSummary? summary,
  required SummaryBy by,
  required AppFormatters fmt,
  required AppLocalizations l10n,
  required VoidCallback? Function(
    api.DetailFlag flag, {
    ({api.DimensionKey dimension, String value})? row,
  })
  open,
}) {
  final d = fmt.display;
  String count(int? n) => n == null ? emptyValuePlaceholder : d.count(n);
  Decimal amount(String? value) =>
      (value == null ? null : Decimal.tryParse(value)) ?? Decimal.zero;
  bool nonZero(String? value) => amount(value) != Decimal.zero;

  final dimension = by == SummaryBy.facility
      ? api.DimensionKey.facility
      : api.DimensionKey.paymentMethod;

  KpiTile groupTile(SummaryRow row, {bool others = false}) {
    final label = others
        ? l10n.paymentsSummaryOthers
        : paymentsSummaryRowLabel(row, by, l10n);
    return KpiTile(
      key: Key(
        others
            ? 'payments_summary_row_others'
            : 'payments_summary_row_${row.value}',
      ),
      icon: by == SummaryBy.facility
          ? Icons.storefront_outlined
          : Icons.payments_outlined,
      value: d.currency(row.collected),
      label: label,
      tooltip: l10n.paymentsSummaryRowCount(count(row.payments)),
      // Otros has no key to list by.
      onTap: others || !nonZero(row.collected)
          ? null
          : open(
              api.DetailFlag.collected,
              row: (dimension: dimension, value: row.value),
            ),
    );
  }

  final rows = [
    for (final row in summary?.rows ?? const <SummaryRow>[])
      if ((row.payments ?? 0) > 0 || nonZero(row.collected)) row,
  ];
  rows.sort((a, b) => amount(b.collected).compareTo(amount(a.collected)));

  final payments = summary?.payments;
  return (
    main: [
      KpiTile(
        key: const Key('payments_kpi_payments'),
        icon: Icons.receipt_long_outlined,
        value: count(payments),
        label: l10n.analyticsMeasurePayments,
        onTap: (payments ?? 0) > 0 ? open(api.DetailFlag.collected) : null,
      ),
      KpiTile(
        key: const Key('payments_kpi_collected'),
        icon: Icons.payments_outlined,
        value: d.currency(summary?.collected),
        label: l10n.analyticsMeasureCollected,
        onTap: nonZero(summary?.collected)
            ? open(api.DetailFlag.collected)
            : null,
      ),
      KpiTile(
        key: const Key('payments_kpi_refunds_paid_out'),
        icon: Icons.currency_exchange,
        value: d.currency(summary?.refundsPaidOut),
        label: l10n.paymentsKpiRefundsPaidOut,
        onTap: nonZero(summary?.refundsPaidOut)
            ? open(api.DetailFlag.paidOut)
            : null,
      ),
    ],
    group: [
      for (final row in rows) groupTile(row),
      if (summary?.others case final others?) groupTile(others, others: true),
    ],
  );
}

/// A breakdown row's label: a payment method by its code in the app's
/// words (never the server's label), a branch by the server's name; the
/// server's "none" value is "Sin valor".
String paymentsSummaryRowLabel(
  SummaryRow row,
  SummaryBy by,
  AppLocalizations l10n,
) {
  if (row.value.isEmpty) return l10n.paymentsSummaryNoValue;
  return switch (by) {
    SummaryBy.method => switch (int.tryParse(row.value)) {
      final code? => paymentMethodLabel(l10n, code),
      null => row.label ?? row.value,
    },
    SummaryBy.facility => row.label ?? row.value,
  };
}

/// The summary's failure, in place of the row: the message for the
/// server's code and Reintentar. The list below keeps working.
class _SummaryFailed extends ConsumerWidget {
  const _SummaryFailed({required this.error, required this.onRetry});

  final AppError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final message =
        error.userMessage(l10n, ref.watch(formattersProvider)) ??
        l10n.paymentsSummaryFailed;
    return Wrap(
      key: const Key('payments_summary_failed'),
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: spacing.sm,
      children: [
        Text(message, style: Theme.of(context).textTheme.bodyMedium),
        TextButton(
          key: const Key('payments_summary_retry'),
          onPressed: onRetry,
          child: Text(l10n.retryButton),
        ),
      ],
    );
  }
}
