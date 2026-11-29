import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/supplier_payment_rules.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/localize_supplier_payment_problem.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_actions.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// "Aplicar saldo a favor" (spec 082 FR-016, US5 #4, research R10): from an
/// order, choose one of its supplier's payments that still holds credit and
/// apply up to the smaller of that credit and the order's balance. Returns
/// `true` once applied, `null` when closed.
///
/// [payments] is the supplier balance's list (credit above 0, oldest first),
/// which the order section already read. Reachable only with SupplierPayment
/// (21) update; the section gates its button.
Future<bool?> showApplyCreditToOrderDialog(
  BuildContext context, {
  required int orderId,
  required int supplierId,
  required Decimal orderBalance,
  required List<BalancePayment> payments,
}) => showResponsiveDialog<bool>(
  context,
  builder: (_) => ApplyCreditToOrderDialog(
    orderId: orderId,
    supplierId: supplierId,
    orderBalance: orderBalance,
    payments: payments,
  ),
);

class ApplyCreditToOrderDialog extends ConsumerStatefulWidget {
  const ApplyCreditToOrderDialog({
    super.key,
    required this.orderId,
    required this.supplierId,
    required this.orderBalance,
    required this.payments,
  });

  final int orderId;
  final int supplierId;
  final Decimal orderBalance;
  final List<BalancePayment> payments;

  @override
  ConsumerState<ApplyCreditToOrderDialog> createState() =>
      _ApplyCreditToOrderDialogState();
}

class _ApplyCreditToOrderDialogState
    extends ConsumerState<ApplyCreditToOrderDialog> {
  late BalancePayment _chosen = widget.payments.first;
  late final TextEditingController _amount = TextEditingController(
    text: _maxFor(_chosen).toString(),
  );
  bool _touched = false;
  bool _busy = false;
  AppError? _refusal;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// The smaller of the payment's credit and the order's balance.
  Decimal _maxFor(BalancePayment p) =>
      p.credit < widget.orderBalance ? p.credit : widget.orderBalance;

  Decimal? get _parsed {
    final value = parseAmount(_amount.text);
    return value == null || value > _maxFor(_chosen) ? null : value;
  }

  Future<void> _submit() async {
    final amount = _parsed;
    if (amount == null || _busy) return;
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _refusal = null;
    });
    final error = await ref.read(supplierPaymentActionsProvider.notifier).apply(
      _chosen.paymentId,
      [(orderId: widget.orderId, amount: amount)],
      supplierId: widget.supplierId,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _refusal = error;
      });
      return;
    }
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final fmt = ref.watch(formattersProvider);
    final max = _maxFor(_chosen);
    final refusal = _refusal;
    final overMax = parseAmount(_amount.text) != null && _parsed == null;

    return ResponsiveDialog(
      key: const Key('apply_credit_to_order_dialog'),
      title: l10n.supplierPaymentApplyCreditTitle,
      maxWidth: 520,
      dismissible: !_busy,
      hasUnsavedChanges: () => _touched,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          Text(
            l10n.supplierPaymentApplyCreditChoose,
            style: theme.textTheme.titleSmall,
          ),
          RadioGroup<int>(
            groupValue: _chosen.paymentId,
            onChanged: (id) {
              if (id == null || _busy) return;
              setState(() {
                _touched = true;
                _chosen = widget.payments.firstWhere((p) => p.paymentId == id);
                // The default for the new choice: as much as fits.
                _amount.text = _maxFor(_chosen).toString();
                _refusal = null;
              });
            },
            child: Column(
              children: [
                for (final p in widget.payments)
                  RadioListTile<int>(
                    key: Key('sp_credit_option_${p.paymentId}'),
                    value: p.paymentId,
                    title: Text(
                      l10n.supplierPaymentApplyCreditOption(
                        '${p.paymentId}',
                        fmt.display.currency(p.credit.toString()),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          TextField(
            key: const Key('sp_credit_amount'),
            controller: _amount,
            enabled: !_busy,
            textAlign: TextAlign.end,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              labelText: l10n.supplierPaymentApplyCreditAmount,
              helperText: l10n.supplierPaymentApplyCreditMax(
                fmt.display.currency(max.toString()),
              ),
              errorText: overMax
                  ? l10n.supplierPaymentApplyCreditMax(
                      fmt.display.currency(max.toString()),
                    )
                  : null,
            ),
            onChanged: (_) => setState(() {
              _touched = true;
              _refusal = null;
            }),
          ),
          if (refusal != null)
            ErrorBanner(
              key: const Key('sp_credit_refusal'),
              error: localizeSupplierPaymentProblem(refusal, l10n),
            ),
        ],
      ),
      secondaryAction: ResponsiveDialogAction(
        label: l10n.cancelButton,
        onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
      ),
      primaryAction: ResponsiveDialogAction(
        key: const Key('sp_credit_submit'),
        label: l10n.supplierPaymentApplySubmit,
        busy: _busy,
        onPressed: _parsed == null ? null : _submit,
      ),
    );
  }
}
