import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart'
    hide AgingBucket;
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The totals of the whole current filter (spec 083 FR-004): owed, overdue and
/// the five aging buckets, as the server sums them. Owed, overdue and current
/// are Home's tiles (#342, #446); the four overdue buckets, which break
/// overdue down, share one paged card beside them, so the totals take a
/// single row and the list keeps its room. No card is narrower than the
/// widest figure, so none wraps; when all four fit on the row they share its
/// full width. A phone keeps every figure in one strip of wrapping facts.
///
/// With [collection] (spec 088 US1) DSO and CEI join the row after Adeudo and
/// Vencido, and the paged card holds Al corriente, the four buckets and the
/// period's three amounts (one KPI row, breakdowns in one paged card).
///
/// With [onOpenDetail] (spec 088 US2) the Vencido, Al corriente and range
/// tiles open the open credit orders behind them.
class ReceivablesTotalsStrip extends ConsumerWidget {
  const ReceivablesTotalsStrip({
    super.key,
    required this.totals,
    this.collection,
    this.onOpenDetail,
  });

  final AccountTotals totals;

  /// The collection figures; null leaves them out (payables, or a user
  /// without a receivables right).
  final CollectionStripData? collection;

  /// Opens the receivables drill-down for a range, Al corriente
  /// ([AgingBucket.current]) or, with [overdue], Vencido. Null leaves the
  /// tiles without a tap (no SalesOrders (7) read).
  final void Function({AgingBucket? range, bool overdue})? onOpenDetail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final buckets = totals.buckets;

    // label, key suffix, amount, icon
    final figures = [
      (
        l10n.receivablesColOwed,
        'owed',
        totals.owed,
        Icons.account_balance_wallet_outlined,
      ),
      (
        l10n.receivablesColOverdue,
        'overdue',
        totals.overdue,
        Icons.event_busy_outlined,
      ),
      (
        l10n.receivablesColCurrent,
        'current',
        buckets.current,
        Icons.event_available_outlined,
      ),
      (l10n.receivablesColBucket1, '1_30', buckets.days1to30, Icons.schedule),
      (l10n.receivablesColBucket2, '31_60', buckets.days31to60, Icons.schedule),
      (l10n.receivablesColBucket3, '61_90', buckets.days61to90, Icons.schedule),
      (l10n.receivablesColBucket4, '90_plus', buckets.over90, Icons.schedule),
    ];
    // What each figure opens, by index: Adeudo nothing, Vencido the flag,
    // then Al corriente and the four ranges in [AgingBucket] order.
    VoidCallback? tapOf(int i) {
      final open = onOpenDetail;
      if (open == null || i == 0) return null;
      if (i == 1) return () => open(overdue: true);
      return () => open(range: AgingBucket.values[i - 2]);
    }

    String money(Object amount) => fmt.display.currency(amount.toString());

    final collection = this.collection;
    final c = collection == null
        ? null
        : collectionKpiTiles(
            collection: collection.value,
            periodLabel: collection.periodLabel,
            fmt: fmt,
            l10n: l10n,
            onRetry: collection.onRetry,
          );

    if (LayoutBreakpoints.isCompact(context)) {
      // Every figure as a wrapping fact (spec 088 US7): the aging ones, then
      // the five collection ones under the regular tiles' keys, each tapping
      // as its tile does.
      Widget fact(
        String label,
        Key key,
        String value, {
        VoidCallback? onTap,
        String? tooltip,
      }) {
        final field = CompactField(
          label: label,
          onTap: onTap,
          child: Text(value, key: key, softWrap: false),
        );
        return tooltip == null
            ? field
            : Tooltip(message: tooltip, child: field);
      }

      return FactStripRow(
        key: const Key('receivables_totals'),
        facts: [
          for (final (i, (label, key, amount, _)) in figures.indexed)
            fact(
              label,
              Key('receivables_totals_$key'),
              money(amount),
              onTap: tapOf(i),
            ),
          if (c != null)
            for (final t in [
              c.dso,
              c.cei,
              c.due,
              c.dueCollected,
              c.creditSales,
            ])
              fact(
                t.label,
                t.key!,
                t.value,
                onTap: t.onTap,
                tooltip: t.tooltip,
              ),
        ],
        trailing: const SizedBox.shrink(),
      );
    }

    // A bucket card shows one bucket at a time, so its label says what the
    // range is; the table's column headers stay short.
    final cardLabels = [
      l10n.receivablesTileBucket1,
      l10n.receivablesTileBucket2,
      l10n.receivablesTileBucket3,
      l10n.receivablesTileBucket4,
    ];
    final tiles = [
      for (final (i, (label, key, amount, icon)) in figures.indexed)
        KpiTile(
          key: Key('receivables_totals_$key'),
          icon: icon,
          value: money(amount),
          label: i < 3 ? label : cardLabels[i - 3],
          onTap: tapOf(i),
        ),
    ];
    return KpiTileRow(
      key: const Key('receivables_totals'),
      tiles: c == null
          ? tiles.sublist(0, 3)
          : [...tiles.sublist(0, 2), c.dso, c.cei],
      fillRow: true,
      group: KpiTileGroup(
        key: const Key('receivables_totals_buckets'),
        tiles: c == null
            ? tiles.sublist(3)
            : [...tiles.sublist(2), c.due, c.dueCollected, c.creditSales],
        previousButtonKey: const Key('receivables_totals_buckets_previous'),
        nextButtonKey: const Key('receivables_totals_buckets_next'),
        positionKey: const Key('receivables_totals_buckets_position'),
      ),
    );
  }
}

/// What [ReceivablesTotalsStrip] needs for the collection figures: the
/// provider's state, the period as the labels name it, and how to ask again
/// after a failure.
class CollectionStripData {
  const CollectionStripData({
    required this.value,
    required this.periodLabel,
    required this.onRetry,
  });

  final AsyncValue<CollectionPerformance> value;
  final String periodLabel;
  final VoidCallback onRetry;
}

/// The collection period as the DSO and CEI labels name it ("DSO ·
/// noviembre de 2026"): a month by name, this month to [today], or the
/// number of months.
String collectionPeriodLabel(
  CollectionPeriod period,
  DateTime today,
  AppFormatters fmt,
  AppLocalizations l10n,
) => switch (period) {
  LastMonthPeriod() || MonthPeriod() => () {
    final start = period.range(today).start;
    return fmt.display.monthYear(start.year, start.month);
  }(),
  ThisMonthPeriod() => l10n.receivablesCollectionThisMonth(
    fmt.display.date(today),
  ),
  LastMonthsPeriod(:final months) => l10n.receivablesCollectionLastN(months),
};

/// The five collection tiles for [collection] (spec 088 US1, contracts/
/// ui-contract.md). Every figure is the server's, formatted:
///
/// - DSO as "{n} días", its change in days; null reads "—" with "Sin ventas
///   a crédito en el periodo";
/// - CEI as a percentage, its change in points;
/// - the three amounts as currency.
///
/// While loading every value reads "—"; after a failure too, with a retry
/// tooltip, and a tap runs [onRetry]. A change is the server's unsigned
/// magnitude, its sign drawn as the arrow.
({
  KpiTile dso,
  KpiTile cei,
  KpiTile due,
  KpiTile dueCollected,
  KpiTile creditSales,
})
collectionKpiTiles({
  required AsyncValue<CollectionPerformance> collection,
  required String periodLabel,
  required AppFormatters fmt,
  required AppLocalizations l10n,
  VoidCallback? onRetry,
}) {
  final perf = collection.value;
  final failed = perf == null && collection.hasError;
  final retry = failed ? onRetry : null;
  final failedTip = failed ? l10n.receivablesKpiRetry : null;
  final from = fmt.display.date(perf?.start);
  final to = fmt.display.date(perf?.end);

  KpiChangeDirection direction(Decimal d) => switch (d.sign) {
    > 0 => KpiChangeDirection.up,
    < 0 => KpiChangeDirection.down,
    _ => KpiChangeDirection.flat,
  };
  KpiChange? change(
    String? raw,
    KpiTrend trend,
    String Function(Decimal d) text,
  ) {
    final parsed = raw == null ? null : Decimal.tryParse(raw);
    if (parsed == null) return null;
    return KpiChange(
      text: text(parsed),
      direction: direction(parsed),
      trend: trend,
    );
  }

  final dso = perf?.dso;
  final dsoText = fmt.display.quantity(dso);
  KpiTile amount(String key, IconData icon, String label, String? value) =>
      KpiTile(
        key: Key('receivables_kpi_$key'),
        icon: icon,
        value: fmt.display.currency(value),
        label: label,
        tooltip: failedTip,
        onTap: retry,
      );

  return (
    dso: KpiTile(
      key: const Key('receivables_kpi_dso'),
      icon: Icons.timer_outlined,
      value: dsoText == emptyValuePlaceholder
          ? dsoText
          : l10n.analyticsDays(dsoText),
      label: l10n.receivablesKpiDso(periodLabel),
      tooltip:
          failedTip ??
          (perf == null
              ? null
              : dso == null
              ? l10n.receivablesKpiDsoNull
              : l10n.receivablesKpiDsoTooltip(from, to)),
      change: change(
        perf?.dsoChange,
        KpiTrend.lowerIsBetter,
        (d) => l10n.receivablesKpiDaysChange(
          fmt.display.quantity(d.abs().toString()),
        ),
      ),
      onTap: retry,
    ),
    cei: KpiTile(
      key: const Key('receivables_kpi_cei'),
      icon: Icons.percent,
      value: fmt.display.percent(perf?.cei),
      label: l10n.receivablesKpiCei(periodLabel),
      tooltip:
          failedTip ??
          (perf == null ? null : l10n.receivablesKpiCeiTooltip(from, to)),
      change: change(
        perf?.ceiChange,
        KpiTrend.higherIsBetter,
        (_) => l10n.receivablesKpiPointsChange(
          fmt.display.percentPoints(perf?.ceiChange),
        ),
      ),
      onTap: retry,
    ),
    due: amount(
      'due',
      Icons.event_note_outlined,
      l10n.receivablesKpiDue,
      perf?.dueInPeriod,
    ),
    dueCollected: amount(
      'due_collected',
      Icons.price_check,
      l10n.receivablesKpiDueCollected,
      perf?.dueCollected,
    ),
    creditSales: amount(
      'credit_sales',
      Icons.receipt_long_outlined,
      l10n.receivablesKpiCreditSales,
      perf?.creditSales,
    ),
  );
}
