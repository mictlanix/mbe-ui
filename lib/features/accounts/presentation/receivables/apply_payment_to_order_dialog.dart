import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/inline_error_text.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/accounts/domain/account_side.dart';
import 'package:mbe_ui/features/accounts/domain/apply_amount_rules.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Payments that can be applied to [order]: in its currency, with something
/// left (more than 0.01, the server's own threshold). Shared by the dialog and
/// by the screen deciding whether to offer ⊕ at all (spec 083 FR-011).
List<ApplicablePayment> paymentsFor(
  OpenDocument order,
  List<ApplicablePayment> payments,
) => [
  for (final p in payments)
    if (p.currency == order.currency && p.unapplied > _cent) p,
];

final _cent = Decimal.parse('0.01');

/// What the dialog closed with. A dismissed dialog closes with null instead.
class ApplyToOrderResult {
  const ApplyToOrderResult({this.refusal});

  /// The server's refusal, or null when the application went through.
  final AppError? refusal;

  bool get applied => refusal == null;
}

/// "Aplicar pago a {folio}": picks one of the party's payments and an amount,
/// and applies it to [order] (spec 083 US3, FR-011, FR-012; spec 084 US3).
///
/// The write is [onApply]'s: spec 059's through `ReceivablesActions` for a
/// customer, spec 082's through `PayablesActions` for a supplier. Both also
/// refresh the account and the summary. On a refusal the dialog closes and the
/// screen says why (US3 #5): the account was out of date, and it has already
/// been read again.
///
/// [orderLabel] is the title's order, [order]'s folio by default: a purchase
/// order has no folio, so payables passes its number. [side] picks the three
/// strings that name the order ("pedido" or "orden").
Future<ApplyToOrderResult?> showApplyPaymentToOrderDialog(
  BuildContext context, {
  required OpenDocument order,
  required List<ApplicablePayment> payments,
  required Future<AppError?> Function(int paymentId, Decimal amount) onApply,
  String? orderLabel,
  AccountSide side = AccountSide.customer,
}) => showResponsiveDialog<ApplyToOrderResult>(
  context,
  builder: (_) => _ApplyDialog(
    order: order,
    payments: paymentsFor(order, payments),
    onApply: onApply,
    orderLabel: orderLabel ?? order.folio,
    side: side,
  ),
);

class _ApplyDialog extends ConsumerStatefulWidget {
  const _ApplyDialog({
    required this.order,
    required this.payments,
    required this.onApply,
    required this.orderLabel,
    required this.side,
  });

  final OpenDocument order;
  final List<ApplicablePayment> payments;
  final Future<AppError?> Function(int paymentId, Decimal amount) onApply;
  final String orderLabel;
  final AccountSide side;

  @override
  ConsumerState<_ApplyDialog> createState() => _ApplyDialogState();
}

class _ApplyDialogState extends ConsumerState<_ApplyDialog> {
  final _amount = TextEditingController();
  late ApplicablePayment? _payment = widget.payments.firstOrNull;

  /// Whether the user changed the amount themselves. Until then it follows the
  /// chosen payment's default.
  bool _edited = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _followDefault();
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _followDefault() {
    final payment = _payment;
    if (payment == null) return;
    _amount.text = defaultApplyAmount(
      widget.order.balance,
      payment.unapplied,
    ).toString();
  }

  ApplyAmountError? get _error {
    final payment = _payment;
    if (payment == null) return null;
    return validateApplyAmount(
      _amount.text,
      balance: widget.order.balance,
      unapplied: payment.unapplied,
    );
  }

  bool get _canConfirm => _payment != null && !_busy && _error == null;

  Future<void> _confirm() async {
    final payment = _payment;
    final amount = parseApplyAmount(_amount.text);
    if (!_canConfirm || payment == null || amount == null) return;
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    final refusal = await widget.onApply(payment.id, amount);
    if (!mounted) return;
    navigator.pop(ApplyToOrderResult(refusal: refusal));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final fmt = ref.watch(formattersProvider);
    final order = widget.order;
    final supplier = widget.side == AccountSide.supplier;
    final currency = currencyCodeLabel(order.currency);
    String money(Decimal value) =>
        '${fmt.display.currency(value.toString())} $currency';

    final payment = _payment;
    final error = _error;
    final max = payment == null
        ? null
        : defaultApplyAmount(order.balance, payment.unapplied);

    return ResponsiveDialog(
      key: const Key('apply_to_order_dialog'),
      title: l10n.receivableApplyTitle(widget.orderLabel),
      maxWidth: 560,
      dismissible: !_busy,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          Text(
            supplier
                ? l10n.payableApplyOrderBalance(money(order.balance))
                : l10n.receivableApplyOrderBalance(money(order.balance)),
            key: const Key('apply_to_order_balance'),
            style: theme.textTheme.titleMedium,
          ),
          if (widget.payments.isEmpty)
            Text(
              supplier
                  ? l10n.payableApplyNoPayments
                  : l10n.receivableApplyNoPayments,
              key: const Key('apply_to_order_none'),
            )
          else ...[
            RadioGroup<int>(
              groupValue: payment?.id,
              onChanged: (id) {
                if (_busy || id == null) return;
                setState(() {
                  _payment = widget.payments.firstWhere((p) => p.id == id);
                  if (!_edited) _followDefault();
                });
              },
              child: Column(
                children: [
                  for (final p in widget.payments)
                    RadioListTile<int>(
                      key: Key('apply_to_order_payment_${p.id}'),
                      value: p.id,
                      enabled: !_busy,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.receivableApplyPaymentOption(
                          '${p.id}',
                          fmt.display.date(p.date),
                          p.methodCode == null
                              ? emptyValuePlaceholder
                              : paymentMethodLabel(l10n, p.methodCode!),
                          money(p.unapplied),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            TextField(
              key: const Key('apply_to_order_amount'),
              controller: _amount,
              enabled: !_busy,
              textAlign: TextAlign.end,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.receivableApplyAmount,
                prefixText: '$currency  ',
                helperText: max == null
                    ? null
                    : l10n.receivableApplyMax(money(max)),
                helperMaxLines: 2,
              ),
              onChanged: (_) => setState(() => _edited = true),
            ),
            if (error != null)
              InlineErrorText(switch (error) {
                ApplyAmountError.empty => l10n.receivableApplyAmountEmpty,
                ApplyAmountError.notPositive =>
                  l10n.receivableApplyAmountNotPositive,
                ApplyAmountError.tooManyDecimals =>
                  l10n.receivableApplyAmountDecimals,
                ApplyAmountError.aboveBalance =>
                  supplier
                      ? l10n.payableApplyAmountAboveBalance(
                          money(order.balance),
                        )
                      : l10n.receivableApplyAmountAboveBalance(
                          money(order.balance),
                        ),
                ApplyAmountError.aboveUnapplied =>
                  l10n.receivableApplyAmountAboveUnapplied(
                    money(payment!.unapplied),
                  ),
              }, key: const Key('apply_to_order_error')),
          ],
        ],
      ),
      secondaryAction: ResponsiveDialogAction(
        label: l10n.cancelButton,
        onPressed: _busy ? null : () => Navigator.of(context).pop(),
      ),
      primaryAction: ResponsiveDialogAction(
        key: const Key('apply_to_order_submit'),
        label: l10n.receivableApplySubmit,
        busy: _busy,
        onPressed: _canConfirm ? _confirm : null,
      ),
    );
  }
}
