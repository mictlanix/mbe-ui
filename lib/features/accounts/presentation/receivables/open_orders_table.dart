import 'package:data_table_2/data_table_2.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/order_salesperson_name.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_link_providers.dart'
    show orderLinkTargetProvider;
import 'package:mbe_ui/l10n/app_localizations.dart';

/// "Al corriente", "1–30", ... for an order's aging bucket; an unknown one
/// reads as the server sent it, never as a guess.
String agingBucketLabel(AppLocalizations l10n, OpenDocument d) =>
    switch (d.bucket) {
      AgingBucket.current => l10n.receivablesColCurrent,
      AgingBucket.days1to30 => l10n.receivablesColBucket1,
      AgingBucket.days31to60 => l10n.receivablesColBucket2,
      AgingBucket.days61to90 => l10n.receivablesColBucket3,
      AgingBucket.over90 => l10n.receivablesColBucket4,
      AgingBucket.unknown => d.bucketWire,
    };

/// A customer's open credit orders, oldest due first as the server sends them
/// (spec 083 FR-007, FR-009, FR-011). Not paginated: it is one customer's set.
///
/// Nothing on a row is edited, and the folio is the way into the order, so a
/// row has no tap of its own. The one icon is ⊕ "Aplicar pago" (§VI: at most
/// one direct row action), present only when [onApply] is given, and empty on
/// the orders [canApply] refuses.
///
/// At the Compact tier the table keeps folio, due date, days and balance, and
/// the ⊕ (research R9).
class OpenOrdersTable extends ConsumerWidget {
  const OpenOrdersTable({
    super.key,
    required this.orders,
    this.onApply,
    this.canApply,
  });

  final List<OpenDocument> orders;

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
    // formatter carries one symbol only (spec 054 R9). Never truncated.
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
          key: Key('receivable_order_${keyName}_${d.id}'),
          softWrap: false,
        );
      },
    );

    return DataTableView<OpenDocument>(
      key: const Key('receivable_orders_table'),
      shrinkWrap: true,
      margin: EdgeInsets.zero,
      rows: orders,
      columns: [
        DataTableColumn<OpenDocument>(
          label: l10n.receivableColFolio,
          size: ColumnSize.M,
          cellBuilder: (context, d) => _FolioCell(order: d),
        ),
        if (!compact)
          DataTableColumn.timestamp(
            label: l10n.receivableColDate,
            size: ColumnSize.S,
            text: (d) => fmt.display.date(d.date),
          ),
        DataTableColumn.timestamp(
          label: l10n.receivableColDue,
          size: ColumnSize.S,
          text: (d) => d.dueDate == null
              ? emptyValuePlaceholder
              : fmt.display.date(d.dueDate),
        ),
        DataTableColumn<OpenDocument>(
          label: l10n.receivableColDays,
          size: ColumnSize.M,
          numeric: true,
          cellBuilder: (context, d) => Text(
            l10n.receivableDaysCell(d.daysPastDue, agingBucketLabel(l10n, d)),
            key: Key('receivable_order_days_${d.id}'),
            softWrap: false,
          ),
        ),
        if (!compact)
          DataTableColumn.text(
            label: l10n.receivableColFacility,
            size: ColumnSize.S,
            text: (d) => d.facilityCode ?? emptyValuePlaceholder,
          ),
        if (!compact)
          DataTableColumn<OpenDocument>(
            label: l10n.receivableColSalesperson,
            size: ColumnSize.M,
            cellBuilder: (context, d) => OrderSalespersonName(document: d),
          ),
        if (!compact)
          DataTableColumn.text(
            label: l10n.receivableColInvoices,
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
                key: Key('receivable_apply_${d.id}'),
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

/// The order's folio: a link where the user can open the order (the same rule
/// the payment view uses, spec 059), plain text where not (FR-009).
class _FolioCell extends ConsumerWidget {
  const _FolioCell({required this.order});

  final OpenDocument order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = ref.watch(orderLinkTargetProvider(order.id)).value;
    if (target == null) {
      return Text(
        order.folio,
        key: Key('receivable_order_${order.id}'),
        softWrap: false,
      );
    }
    return TextButton(
      key: Key('receivable_order_link_${order.id}'),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        alignment: AlignmentDirectional.centerStart,
      ),
      onPressed: () => context.push(target),
      child: Text(
        order.folio,
        key: Key('receivable_order_${order.id}'),
        softWrap: false,
      ),
    );
  }
}
