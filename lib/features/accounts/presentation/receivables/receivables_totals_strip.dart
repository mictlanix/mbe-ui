import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The totals of the whole current filter (spec 083 FR-004): owed, overdue and
/// the five aging buckets, as the server sums them. Owed and overdue are
/// Home's tiles (#342); the buckets, which break owed down, stay a
/// `FactStripRow` under them. Both wrap, so a narrow window gets more lines.
/// A phone keeps all seven in one strip, so the list below keeps its room.
class ReceivablesTotalsStrip extends ConsumerWidget {
  const ReceivablesTotalsStrip({super.key, required this.totals});

  final AccountTotals totals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);

    Widget fact(String label, String key, Object amount) => CompactField(
      label: label,
      child: Text(
        fmt.display.currency(amount.toString()),
        key: Key('receivables_totals_$key'),
        softWrap: false,
      ),
    );

    final buckets = totals.buckets;
    final bucketFacts = [
      fact(l10n.receivablesColCurrent, 'current', buckets.current),
      fact(l10n.receivablesColBucket1, '1_30', buckets.days1to30),
      fact(l10n.receivablesColBucket2, '31_60', buckets.days31to60),
      fact(l10n.receivablesColBucket3, '61_90', buckets.days61to90),
      fact(l10n.receivablesColBucket4, '90_plus', buckets.over90),
    ];
    if (LayoutBreakpoints.isCompact(context)) {
      return FactStripRow(
        key: const Key('receivables_totals'),
        facts: [
          fact(l10n.receivablesColOwed, 'owed', totals.owed),
          fact(l10n.receivablesColOverdue, 'overdue', totals.overdue),
          ...bucketFacts,
        ],
        trailing: const SizedBox.shrink(),
      );
    }
    return Column(
      key: const Key('receivables_totals'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Theme.of(context).spacing.fieldGapVertical,
      children: [
        KpiTileRow(
          tiles: [
            KpiTile(
              key: const Key('receivables_totals_owed'),
              icon: Icons.account_balance_wallet_outlined,
              value: fmt.display.currency(totals.owed.toString()),
              label: l10n.receivablesColOwed,
            ),
            KpiTile(
              key: const Key('receivables_totals_overdue'),
              icon: Icons.event_busy_outlined,
              value: fmt.display.currency(totals.overdue.toString()),
              label: l10n.receivablesColOverdue,
            ),
          ],
        ),
        FactStripRow(facts: bucketFacts, trailing: const SizedBox.shrink()),
      ],
    );
  }
}
