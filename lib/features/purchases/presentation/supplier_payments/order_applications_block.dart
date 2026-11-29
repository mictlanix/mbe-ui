import 'package:data_table_2/data_table_2.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/supplier_payment_rules.dart';
import 'package:mbe_ui/features/purchases/presentation/orders/purchase_order_link.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/application_amount_cell.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The orders block shared by the record dialog and the apply dialog (spec 082
/// research R6, R9, FR-007, FR-008): the supplier's open orders, oldest first,
/// with an "A pagar" amount each, an oldest-first fill, and a footer with the
/// running applied total and what stays as credit.
///
/// It holds no state of its own: [typed] is each order's text by id, and every
/// edit goes out through [onTypedChanged] with the whole new map. The caller
/// checks the same [typed] with `validateApplications` before it sends.
///
/// [bound] is the payment amount when recording and the payment's credit when
/// applying; [boundIsCredit] picks the wording of the footer error. [keyPrefix]
/// keeps the keys of the two dialogs apart (`sp_` and `sp_apply_`).
class OrderApplicationsBlock extends ConsumerWidget {
  const OrderApplicationsBlock({
    super.key,
    required this.orders,
    required this.typed,
    required this.onTypedChanged,
    required this.bound,
    required this.boundIsCredit,
    required this.keyPrefix,
    this.enabled = true,
  });

  final List<SupplierBalanceOrder> orders;
  final Map<int, String> typed;
  final ValueChanged<Map<int, String>> onTypedChanged;

  /// Null while the payment amount isn't valid yet: the bound check and the
  /// fill wait for it.
  final Decimal? bound;
  final bool boundIsCredit;
  final String keyPrefix;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final fmt = ref.watch(formattersProvider);
    final check = validateApplications(
      typed: typed,
      orders: orders,
      bound: bound,
    );
    final byId = {for (final o in orders) o.orderId: o};

    String rowMessage(int orderId, ApplicationRowError error) =>
        switch (error) {
          ApplicationRowError.invalid => l10n.supplierPaymentAmountInvalid,
          ApplicationRowError.aboveBalance =>
            l10n.supplierPaymentRowAboveBalance(
              fmt.display.currency(byId[orderId]!.balance.toString()),
            ),
        };

    final footerError = switch (check.footerError) {
      ApplicationFooterError.aboveBound =>
        boundIsCredit
            ? l10n.supplierPaymentFooterAboveCredit
            : l10n.supplierPaymentFooterAboveAmount,
      ApplicationFooterError.tooMany => l10n.supplierPaymentFooterTooMany,
      null => null,
    };
    final left = bound == null
        ? emptyValuePlaceholder
        : fmt.display.currency((bound! - check.applied).toString());

    return Column(
      key: Key('${keyPrefix}orders_block'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sm,
      children: [
        // A Wrap, not a Row: at the largest text size on a phone the button
        // drops under the title instead of overflowing.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: spacing.md,
          runSpacing: spacing.xs,
          children: [
            Text(
              l10n.supplierPaymentOrdersTitle,
              style: theme.textTheme.titleSmall,
            ),
            OutlinedButton(
              key: Key('${keyPrefix}orders_fill'),
              onPressed: enabled && bound != null && bound! > Decimal.zero
                  ? () => onTypedChanged({
                      for (final e in spreadOldestFirst(bound!, orders).entries)
                        e.key: e.value.toString(),
                    })
                  : null,
              child: Text(l10n.supplierPaymentOrdersFill),
            ),
          ],
        ),
        DataTableView<SupplierBalanceOrder>(
          key: Key('${keyPrefix}orders_table'),
          shrinkWrap: true,
          margin: EdgeInsets.zero,
          rows: orders,
          columns: [
            DataTableColumn(
              label: l10n.supplierPaymentColOrder,
              size: ColumnSize.S,
              numeric: true,
              cellBuilder: (context, o) =>
                  PurchaseOrderLink(orderId: o.orderId),
            ),
            DataTableColumn.timestamp(
              label: l10n.supplierPaymentColConfirmed,
              size: ColumnSize.S,
              text: (o) => fmt.display.date(o.confirmed),
            ),
            DataTableColumn(
              label: l10n.supplierPaymentColOrderTotal,
              size: ColumnSize.M,
              numeric: true,
              cellBuilder: (context, o) => Text(
                fmt.display.currency(o.total.toString()),
                softWrap: false,
              ),
            ),
            DataTableColumn(
              label: l10n.supplierPaymentColApplied,
              size: ColumnSize.M,
              numeric: true,
              cellBuilder: (context, o) => Text(
                fmt.display.currency(o.applied.toString()),
                softWrap: false,
              ),
            ),
            DataTableColumn(
              label: l10n.supplierPaymentColOrderBalance,
              size: ColumnSize.M,
              numeric: true,
              cellBuilder: (context, o) => Text(
                fmt.display.currency(o.balance.toString()),
                key: Key('${keyPrefix}order_balance_${o.orderId}'),
                softWrap: false,
              ),
            ),
            DataTableColumn(
              label: l10n.supplierPaymentColToPay,
              size: ColumnSize.M,
              numeric: true,
              cellBuilder: (context, o) => ApplicationAmountCell(
                key: Key('${keyPrefix}order_amount_${o.orderId}'),
                value: typed[o.orderId] ?? '',
                enabled: enabled,
                hasError: check.rowErrors.containsKey(o.orderId),
                onChanged: (text) =>
                    onTypedChanged({...typed, o.orderId: text}),
              ),
            ),
          ],
        ),
        // A refused row's message is listed here, not in the row, so the row
        // never grows (research R7).
        for (final e in check.rowErrors.entries)
          Text(
            '#${e.key} · ${rowMessage(e.key, e.value)}',
            key: Key('${keyPrefix}order_error_${e.key}'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            footerError ??
                l10n.supplierPaymentFooterNormal(
                  fmt.display.currency(check.applied.toString()),
                  left,
                ),
            key: Key('${keyPrefix}orders_footer'),
            style: footerError == null
                ? theme.textTheme.bodyMedium
                : theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
          ),
        ),
      ],
    );
  }
}
