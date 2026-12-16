import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The totals of the whole current filter (spec 083 FR-004): owed, overdue and
/// the five aging buckets, as the server sums them. Owed, overdue and current
/// are Home's tiles (#342, #446); the four overdue buckets, which break
/// overdue down, share one paged card beside them, so the totals take a
/// single row and the list keeps its room. No card is narrower than the
/// widest figure, so none wraps; when all four fit on the row they share its
/// full width. A phone keeps all seven in one strip.
class ReceivablesTotalsStrip extends ConsumerWidget {
  const ReceivablesTotalsStrip({super.key, required this.totals});

  final AccountTotals totals;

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
    String money(Object amount) => fmt.display.currency(amount.toString());

    if (LayoutBreakpoints.isCompact(context)) {
      return FactStripRow(
        key: const Key('receivables_totals'),
        facts: [
          for (final (label, key, amount, _) in figures)
            CompactField(
              label: label,
              child: Text(
                money(amount),
                key: Key('receivables_totals_$key'),
                softWrap: false,
              ),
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
        ),
    ];
    return KpiTileRow(
      key: const Key('receivables_totals'),
      tiles: tiles.sublist(0, 3),
      fillRow: true,
      group: KpiTileGroup(
        key: const Key('receivables_totals_buckets'),
        tiles: tiles.sublist(3),
        previousButtonKey: const Key('receivables_totals_buckets_previous'),
        nextButtonKey: const Key('receivables_totals_buckets_next'),
        positionKey: const Key('receivables_totals_buckets_position'),
      ),
    );
  }
}
