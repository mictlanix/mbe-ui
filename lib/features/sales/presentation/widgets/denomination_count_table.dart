import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/features/sales/domain/denominations.dart';
import 'package:mbe_ui/features/sales/domain/money.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The bills of [kMxnDenominations]: $1,000 down to $20 (#415).
final kMxnBills = kMxnDenominations.sublist(0, 6);

/// The coins of [kMxnDenominations]: $10 down to $0.50 (#415).
final kMxnCoins = kMxnDenominations.sublist(6);

/// One compact count table (contracts/cash-session-screens.md §2, #415):
/// a header row ([heading] · Cantidad · Subtotal), then one row per
/// [denominations] entry with a narrow, right-aligned quantity field and its
/// right-aligned subtotal, so a denomination and its amount sit close
/// together. No `TextInputFormatter` — there are zero uses of one anywhere
/// in this codebase; quantity validation happens in
/// [CloseSessionFormController], matching the repo-wide convention of
/// validating in the controller rather than constraining input as it's
/// typed.
class DenominationCountTable extends ConsumerWidget {
  const DenominationCountTable({
    super.key,
    required this.heading,
    required this.denominations,
    required this.quantities,
    required this.onQuantityChanged,
    this.enabled = true,
  });

  /// The first column's header: Billetes, Monedas or Denominación.
  final String heading;

  /// The rows, in order.
  final List<String> denominations;

  /// Current quantity per denomination string; a missing key reads as 0.
  final Map<String, int> quantities;
  final void Function(String denomination, int quantity) onQuantityChanged;
  final bool enabled;

  /// The quantity column's width at the normal text size.
  static const quantityWidth = 80.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final fmt = ref.watch(formattersProvider);
    final scheme = theme.colorScheme;
    final headerStyle = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    const figures = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
    final quantityWidth = MediaQuery.textScalerOf(
      context,
    ).scale(DenominationCountTable.quantityWidth);

    Widget row(List<Widget> cells) => Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.xxs),
      child: Row(
        spacing: spacing.xs,
        children: [
          Expanded(child: cells[0]),
          SizedBox(width: quantityWidth, child: cells[1]),
          Expanded(child: cells[2]),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row([
          Text(
            heading,
            style: headerStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            l10n.cashSessionQuantityHeader,
            style: headerStyle,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            l10n.cashSessionSubtotalHeader,
            style: headerStyle,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ]),
        const Divider(height: 1),
        for (final denomination in denominations)
          row([
            // One line: a tight column scales the amount down, never wraps
            // or cuts it.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(fmt.display.currency(denomination), style: figures),
            ),
            // No visible label: the screen reader hears "Cantidad de $500".
            Semantics(
              label: l10n.cashSessionQuantityFieldLabel(
                fmt.display.currency(denomination),
              ),
              child: TextFormField(
                key: Key('cash_session_denomination_field_$denomination'),
                initialValue: '${quantities[denomination] ?? 0}',
                decoration: const InputDecoration(isDense: true),
                textAlign: TextAlign.end,
                style: figures,
                keyboardType: TextInputType.number,
                enabled: enabled,
                onChanged: (value) =>
                    onQuantityChanged(denomination, int.tryParse(value) ?? 0),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                fmt.display.currency(
                  extendedAmount(denomination, quantities[denomination] ?? 0),
                ),
                key: Key('cash_session_denomination_subtotal_$denomination'),
                style: figures,
              ),
            ),
          ]),
      ],
    );
  }
}
