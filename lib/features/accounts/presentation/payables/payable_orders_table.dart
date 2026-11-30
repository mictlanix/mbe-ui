import 'package:data_table_2/data_table_2.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/open_orders_table.dart'
    show agingBucketLabel;
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A supplier's open purchase orders, oldest due first as the server sends
/// them (spec 084 FR-008, FR-009, FR-011). Not paginated: it is one supplier's
/// set.
///
/// Nothing on a row is edited, and the order number is the way into the order,
/// so a row has no tap of its own: the number is a link only when [onOpen] is
/// given (the screen passes it with Read on purchase orders). The one icon is
/// ⊕ "Aplicar pago" (§VI: at most one direct row action), present only when
/// [onApply] is given, and empty on the orders [canApply] refuses.
///
/// A purchase order has no serial and no facility, so its number is its id,
/// shown as the Órdenes de compra list shows it. An order with no confirmed
/// receipt has no due date and reads "Sin recepción". There is no facility or
/// salesperson column: payables are company-wide.
///
/// At the Compact tier the table keeps number, due date, days and balance, and
/// the ⊕ (research R9).
class PayableOrdersTable extends ConsumerWidget {
  const PayableOrdersTable({
    super.key,
    required this.orders,
    this.onOpen,
    this.onApply,
    this.canApply,
  });

  final List<OpenDocument> orders;

  /// Called with the order whose number was tapped. Null: the number is plain
  /// text.
  final ValueChanged<OpenDocument>? onOpen;

  /// Called with the order whose ⊕ was tapped. Null: no ⊕ column at all.
  final ValueChanged<OpenDocument>? onApply;

  /// Whether this order offers ⊕. Null means every order does.
  final bool Function(OpenDocument order)? canApply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final compact = LayoutBreakpoints.isCompact(context);

    // An order in another currency shows it beside the figure: the display
    // formatter carries one symbol only (spec 054 R9). Every purchase order is
    // in pesos today (spec 032), so this stays a no-op. Never truncated.
    DataTableColumn<OpenDocument> money(
      String label,
      String keyName,
      Decimal Function(OpenDocument) amount,
    ) => DataTableColumn<OpenDocument>(
      label: label,
      size: ColumnSize.M,
      numeric: true,
      cellBuilder: (context, d) {
        final shown = fmt.display.currency(amount(d).toString());
        return Text(
          d.currency == Currency.mxn
              ? shown
              : '$shown ${currencyCodeLabel(d.currency)}',
          key: Key('payable_order_${keyName}_${d.id}'),
          softWrap: false,
        );
      },
    );

    return DataTableView<OpenDocument>(
      key: const Key('payable_orders_table'),
      shrinkWrap: true,
      margin: EdgeInsets.zero,
      rows: orders,
      columns: [
        DataTableColumn<OpenDocument>(
          label: l10n.payablesColOrder,
          size: ColumnSize.S,
          cellBuilder: (context, d) => _NumberCell(order: d, onOpen: onOpen),
        ),
        if (!compact)
          DataTableColumn.timestamp(
            label: l10n.receivableColDate,
            size: ColumnSize.S,
            text: (d) => fmt.display.date(d.date),
          ),
        DataTableColumn<OpenDocument>(
          label: l10n.receivableColDue,
          size: ColumnSize.S,
          cellBuilder: (context, d) => Text(
            d.dueDate == null
                ? l10n.payablesNoReceipt
                : fmt.display.date(d.dueDate),
            key: Key('payable_order_due_${d.id}'),
            softWrap: false,
          ),
        ),
        DataTableColumn<OpenDocument>(
          label: l10n.receivableColDays,
          size: ColumnSize.M,
          numeric: true,
          cellBuilder: (context, d) => Text(
            l10n.receivableDaysCell(d.daysPastDue, agingBucketLabel(l10n, d)),
            key: Key('payable_order_days_${d.id}'),
            softWrap: false,
          ),
        ),
        if (!compact)
          DataTableColumn.text(
            label: l10n.payablesColReceipts,
            size: ColumnSize.M,
            text: (d) => d.linked.isEmpty
                ? emptyValuePlaceholder
                : d.linked.map((l) => l.label).join(', '),
          ),
        if (!compact) money(l10n.receivableColTotal, 'total', (d) => d.total),
        if (!compact)
          money(
            l10n.receivableColDeductions,
            'deductions',
            (d) => d.deductions,
          ),
        if (!compact)
          money(l10n.receivableColApplied, 'applied', (d) => d.applied),
        money(l10n.receivableColBalance, 'balance', (d) => d.balance),
        if (onApply != null)
          DataTableColumn<OpenDocument>(
            label: l10n.receivableApplyPayment,
            size: ColumnSize.S,
            // The header says nothing visible; the label still reaches
            // assistive tech.
            header: const SizedBox.shrink(),
            cellBuilder: (context, d) {
              if (canApply != null && !canApply!(d)) {
                return const SizedBox.shrink();
              }
              return IconButton(
                key: Key('payable_order_apply_${d.id}'),
                icon: const Icon(Icons.add_circle_outline),
                tooltip: l10n.receivableApplyPayment,
                visualDensity: VisualDensity.compact,
                onPressed: () => onApply!(d),
              );
            },
          ),
      ],
    );
  }
}

/// The order's number: a link where the user can open the order (Read on
/// purchase orders), plain text where not (FR-011).
class _NumberCell extends StatelessWidget {
  const _NumberCell({required this.order, required this.onOpen});

  final OpenDocument order;
  final ValueChanged<OpenDocument>? onOpen;

  @override
  Widget build(BuildContext context) {
    final number = RecordIdText.inherit(
      '${order.id}',
      key: Key('payable_order_${order.id}'),
      overflow: TextOverflow.visible,
    );
    final open = onOpen;
    if (open == null) return number;
    return TextButton(
      key: Key('payable_order_link_${order.id}'),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        alignment: AlignmentDirectional.centerStart,
      ),
      onPressed: () => open(order),
      child: number,
    );
  }
}
