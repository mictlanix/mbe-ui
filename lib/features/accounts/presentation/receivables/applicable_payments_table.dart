import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_list_screen.dart'
    show paymentsPath;
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The customer's payments that still have something to apply (spec 083
/// FR-008): number, date, method, currency, amount and what is left.
///
/// A row opens the payment in Pagos, where spec 059's "Aplicar a pedido" is,
/// but only for a user with Read on Customer Payments (8); without it the row
/// is not a link. Not paginated: the server sends the customer's whole set.
class ApplicablePaymentsTable extends ConsumerWidget {
  const ApplicablePaymentsTable({super.key, required this.payments});

  final List<ApplicablePayment> payments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final canOpen = ref
        .watch(accessControlProvider)
        .can(SystemObject.customerPayments, AccessRight.read);

    if (payments.isEmpty) {
      return Text(
        l10n.receivablesNoPayments,
        key: const Key('receivable_payments_empty'),
      );
    }

    return DataTableView<ApplicablePayment>(
      key: const Key('receivable_payments_table'),
      shrinkWrap: true,
      margin: EdgeInsets.zero,
      rows: payments,
      columns: [
        DataTableColumn<ApplicablePayment>(
          label: l10n.receivableColPayment,
          size: ColumnSize.S,
          numeric: true,
          cellBuilder: (context, p) => RecordIdText(
            '#${p.id}',
            key: Key('receivable_payment_${p.id}'),
            textAlign: TextAlign.end,
          ),
        ),
        DataTableColumn.timestamp(
          label: l10n.receivableColDate,
          size: ColumnSize.S,
          text: (p) => fmt.display.date(p.date),
        ),
        DataTableColumn.text(
          label: l10n.receivableColMethod,
          size: ColumnSize.M,
          text: (p) => p.methodCode == null
              ? emptyValuePlaceholder
              : paymentMethodLabel(l10n, p.methodCode!),
        ),
        DataTableColumn.text(
          label: l10n.receivableColCurrency,
          size: ColumnSize.S,
          text: (p) => currencyCodeLabel(p.currency),
        ),
        // Never truncated: amounts.
        DataTableColumn<ApplicablePayment>(
          label: l10n.receivableColAmount,
          size: ColumnSize.M,
          numeric: true,
          cellBuilder: (context, p) => Text(
            fmt.display.currency(p.amount.toString()),
            key: Key('receivable_payment_amount_${p.id}'),
            softWrap: false,
          ),
        ),
        DataTableColumn<ApplicablePayment>(
          label: l10n.receivableColUnapplied,
          size: ColumnSize.M,
          numeric: true,
          cellBuilder: (context, p) => Text(
            fmt.display.currency(p.unapplied.toString()),
            key: Key('receivable_payment_unapplied_${p.id}'),
            softWrap: false,
          ),
        ),
      ],
      onRowTap: canOpen ? (p) => context.push('$paymentsPath/${p.id}') : null,
    );
  }
}
