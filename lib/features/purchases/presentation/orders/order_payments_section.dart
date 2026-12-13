import 'package:decimal/decimal.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/features/purchases/domain/entities/purchase_order.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/apply_credit_to_order_dialog.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/record_supplier_payment_dialog.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_availability.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_link.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_providers.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_widgets.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// "Pagos": the order's total with tax, what has been applied and what is
/// left, with every application and the two ways to pay it from here (spec 082
/// FR-015, FR-016, research R13).
///
/// Nothing without SupplierPayment (SystemObject 21) read; the order screen
/// also shows it only for a confirmed order. It loads on its own, so the rest
/// of the order renders while it does, and a failure here stays here.
class OrderPaymentsSection extends ConsumerWidget {
  const OrderPaymentsSection({super.key, required this.order});

  final PurchaseOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final can = SupplierPaymentAvailability(
      access: ref.watch(accessControlProvider),
    );
    if (!can.canSeeOrderSection) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final data = ref.watch(purchaseOrderPaymentsProvider(order.id));

    return Column(
      key: const Key('po_payments_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sm,
      children: [
        Text(
          l10n.supplierPaymentOrderSectionTitle,
          style: theme.textTheme.titleMedium,
        ),
        data.when(
          loading: () => Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              key: const Key('po_payments_loading'),
              width: spacing.lg,
              height: spacing.lg,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          error: (error, _) => Column(
            key: const Key('po_payments_error'),
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.sm,
            children: [
              ErrorBanner(
                error: error is AppError ? error : const AppError.server(),
              ),
              OutlinedButton(
                key: const Key('po_payments_retry'),
                onPressed: () =>
                    ref.invalidate(purchaseOrderPaymentsProvider(order.id)),
                child: Text(l10n.retryButton),
              ),
            ],
          ),
          data: (payments) =>
              _Loaded(order: order, payments: payments, can: can),
        ),
      ],
    );
  }
}

class _Loaded extends ConsumerWidget {
  const _Loaded({
    required this.order,
    required this.payments,
    required this.can,
  });

  final PurchaseOrder order;
  final PurchaseOrderPayments payments;
  final SupplierPaymentAvailability can;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final fmt = ref.watch(formattersProvider);
    final supplierId = payments.supplierId ?? order.supplierId;
    // The supplier's balance says whether a cutoff exists and which payments
    // hold credit. A failed read only hides "Aplicar saldo a favor".
    final balanceAsync = supplierId == null
        ? null
        : ref.watch(supplierBalanceProvider(supplierId));
    final balance = balanceAsync?.value;

    if (!payments.counts) {
      // Which reason applies depends on the cutoff, so say nothing until the
      // balance has loaded rather than flash the wrong one (#414). Without a
      // balance to tell, say only that the order carries none.
      if (balanceAsync != null && balanceAsync.isLoading && balance == null) {
        return const SizedBox.shrink(key: Key('po_payments_not_counting'));
      }
      return InfoBanner(
        key: const Key('po_payments_not_counting'),
        message: balance == null
            ? l10n.supplierPaymentOrderNoBalance
            : balance.cutoff == null
            ? l10n.supplierPaymentOrderNoCutoff
            : l10n.supplierPaymentOrderBeforeCutoff,
      );
    }

    final orderBalance = payments.balance!;
    final canRecord = supplierId != null && can.canRecordFromOrder(payments);
    final canApplyCredit =
        supplierId != null &&
        balance != null &&
        can.canApplyCreditToOrder(
          payments,
          supplierHasCredit: balance.payments.isNotEmpty,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        FactStripRow(
          key: const Key('po_payments_figures'),
          facts: [
            CompactField(
              label: l10n.supplierPaymentOrderTotal,
              child: Text(
                fmt.display.currency(payments.total.toString()),
                key: const Key('po_payments_total'),
                softWrap: false,
              ),
            ),
            CompactField(
              label: l10n.supplierPaymentOrderPaid,
              child: Text(
                fmt.display.currency(payments.applied.toString()),
                key: const Key('po_payments_paid'),
                softWrap: false,
              ),
            ),
            CompactField(
              label: l10n.supplierPaymentOrderBalance,
              child: Text(
                fmt.display.currency(orderBalance.toString()),
                key: const Key('po_payments_balance'),
                softWrap: false,
              ),
            ),
          ],
          trailing: const SizedBox.shrink(),
        ),
        if (canRecord || canApplyCredit)
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              // SupplierPayment (21) create.
              if (canRecord)
                FilledButton(
                  key: const Key('po_payments_record'),
                  onPressed: () => _record(context, supplierId, orderBalance),
                  child: Text(l10n.supplierPaymentOrderRecord),
                ),
              // SupplierPayment (21) update.
              if (canApplyCredit)
                OutlinedButton(
                  key: const Key('po_payments_apply_credit'),
                  onPressed: () => _applyCredit(
                    context,
                    supplierId,
                    orderBalance,
                    balance.payments,
                  ),
                  child: Text(l10n.supplierPaymentOrderApplyCredit),
                ),
            ],
          ),
        if (payments.applications.isEmpty)
          Text(
            l10n.supplierPaymentOrderNoApplications,
            key: const Key('po_payments_empty'),
          )
        else
          DataTableView<OrderPaymentApplication>(
            key: const Key('po_payments_table'),
            shrinkWrap: true,
            margin: EdgeInsets.zero,
            rows: payments.applications,
            columns: [
              DataTableColumn(
                label: l10n.supplierPaymentColPayment,
                size: ColumnSize.S,
                numeric: true,
                cellBuilder: (context, a) =>
                    SupplierPaymentLink(paymentId: a.paymentId),
              ),
              DataTableColumn(
                label: l10n.supplierPaymentColApplied,
                size: ColumnSize.M,
                numeric: true,
                cellBuilder: (context, a) => Text(
                  fmt.display.currency(a.amount.toString()),
                  softWrap: false,
                ),
              ),
              DataTableColumn.timestamp(
                label: l10n.supplierPaymentColApplicationDate,
                size: ColumnSize.M,
                text: (a) => fmt.display.dateTime(a.date),
              ),
              DataTableColumn(
                label: l10n.supplierPaymentColApplicationStatus,
                size: ColumnSize.S,
                cellBuilder: (context, a) => a.reversed
                    ? const PaymentReversedChip()
                    : const Text(emptyValuePlaceholder),
              ),
            ],
          ),
      ],
    );
  }

  /// Registers a payment for this order's supplier with the balance prefilled;
  /// the actions provider refreshes the section, so only the confirmation is
  /// shown here and the user stays on the order (FR-016).
  Future<void> _record(
    BuildContext context,
    int supplierId,
    Decimal orderBalance,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final recorded = await showRecordSupplierPaymentDialog(
      context,
      fixedSupplierId: supplierId,
      prefillOrderId: order.id,
      prefillAmount: orderBalance,
    );
    if (recorded == null) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.supplierPaymentSnackRecorded)),
    );
  }

  Future<void> _applyCredit(
    BuildContext context,
    int supplierId,
    Decimal orderBalance,
    List<BalancePayment> credits,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final applied = await showApplyCreditToOrderDialog(
      context,
      orderId: order.id,
      supplierId: supplierId,
      orderBalance: orderBalance,
      payments: credits,
    );
    if (applied != true) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.supplierPaymentSnackApplied(1))),
    );
  }
}
