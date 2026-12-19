import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// How much of the credit limit a customer uses (spec 083 FR-006): "Sin
/// límite" when there is none, else the ratio as `display.percent` renders it
/// (`112.00 %`). Past the limit it carries a warning icon and the error tone.
/// The tooltip gives the available credit, which the summary row has no column
/// for (spec Clarifications, Q1), and the company-wide balance the ratio reads,
/// which a branch's balance can be less than (mbe-api#388).
///
/// The widget formats nothing itself: the ratio goes through
/// `formattersProvider` (constitution §V).
class UtilizationCell extends ConsumerWidget {
  const UtilizationCell({super.key, required this.summary});

  final PartyAccountSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final ratio = summary.utilization;

    if (ratio == null) {
      return Text(l10n.receivablesNoLimit, softWrap: false);
    }

    final scheme = Theme.of(context).colorScheme;
    final over = summary.overLimit;
    final style = DefaultTextStyle.of(context).style;
    final text = Text(
      fmt.display.percent(ratio.toString()),
      softWrap: false,
      style: over ? style.copyWith(color: scheme.error) : null,
    );

    final available = summary.availableCredit;
    return Tooltip(
      message: [
        l10n.receivablesAvailableTooltip(
          fmt.display.currency(available?.toString()),
        ),
        l10n.receivablesOwedCompanyTooltip(
          fmt.display.currency(summary.owedCompany.toString()),
        ),
      ].join('\n'),
      child: over
          // A Wrap, not a Row: at the largest text size the icon drops to its
          // own line rather than overflowing and cutting the percent.
          ? Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: style.fontSize,
                  color: scheme.error,
                  semanticLabel: l10n.receivablesOverLimit,
                ),
                text,
              ],
            )
          : text,
    );
  }
}
