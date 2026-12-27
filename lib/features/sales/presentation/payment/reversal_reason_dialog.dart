import 'package:flutter/material.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Asks why an application is being reversed, naming what is being reversed
/// (spec 059 C4). One dialog for the register, Pagos and Pedidos.
///
/// The reason is mandatory (1–500 characters, per the API contract), so
/// confirm stays disabled until the trimmed text is not empty (FR-002).
/// [amount] is the application's amount already formatted for display, and
/// [orderId] the order it was applied to.
///
/// [targetLabel] replaces the subject line when given: spec 082 reverses a
/// supplier payment's application to a purchase order, which the customer
/// payment wording ("applied to sales order") would misname. Without it, every
/// existing call site keeps its text.
///
/// Returns the trimmed reason, or `null` when the user cancels.
///
/// With [submit] the dialog runs the reversal itself: confirm calls it behind
/// a busy flag, a returned [AppError] shows in the dialog, which stays open,
/// and `null` closes it with the reason. Without [submit] (the register) it
/// returns the reason on confirm and the caller does the work.
///
/// A refusal that [closesOn] accepts closes the dialog instead, returning
/// `null`: one saying the work was already done elsewhere ("already
/// reversed"), where retrying can only repeat it (#425). The caller, which
/// saw the error through [submit], says so on the screen behind.
Future<String?> showReversalReasonDialog(
  BuildContext context, {
  required String amount,
  required int orderId,
  bool orderHasRefunds = false,
  String? targetLabel,
  Future<AppError?> Function(String reason)? submit,
  bool Function(AppError error)? closesOn,
}) {
  return showResponsiveDialog<String>(
    context,
    builder: (context) => _ReversalReasonDialog(
      amount: amount,
      orderId: orderId,
      orderHasRefunds: orderHasRefunds,
      targetLabel: targetLabel,
      submit: submit,
      closesOn: closesOn,
    ),
  );
}

class _ReversalReasonDialog extends StatefulWidget {
  const _ReversalReasonDialog({
    required this.amount,
    required this.orderId,
    required this.orderHasRefunds,
    required this.targetLabel,
    required this.submit,
    required this.closesOn,
  });

  final String amount;
  final int orderId;
  final bool orderHasRefunds;
  final String? targetLabel;
  final Future<AppError?> Function(String reason)? submit;
  final bool Function(AppError error)? closesOn;

  @override
  State<_ReversalReasonDialog> createState() => _ReversalReasonDialogState();
}

class _ReversalReasonDialogState extends State<_ReversalReasonDialog> {
  final _controller = TextEditingController();
  bool _busy = false;
  AppError? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final reason = _controller.text.trim();
    if (reason.isEmpty || _busy) return;
    final submit = widget.submit;
    if (submit == null) {
      Navigator.of(context).pop(reason);
      return;
    }
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await submit(reason);
    if (!mounted) return;
    if (error == null) {
      navigator.pop(reason);
      return;
    }
    if (widget.closesOn?.call(error) ?? false) {
      navigator.pop();
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    return ResponsiveDialog(
      key: const Key('reversal_reason_dialog'),
      title: l10n.paymentReverseTitle,
      maxWidth: 440,
      dismissible: !_busy,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          Text(
            widget.targetLabel ??
                l10n.paymentReverseSubject(widget.amount, '${widget.orderId}'),
            key: const Key('reversal_subject'),
          ),
          if (widget.orderHasRefunds)
            Container(
              key: const Key('reversal_refund_warning'),
              padding: EdgeInsets.all(spacing.sm),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: theme.shapes.smRadius,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: spacing.sm,
                children: [
                  Icon(
                    Icons.warning_amber_outlined,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                  Expanded(
                    child: Text(
                      l10n.paymentReverseRefundWarning,
                      style: TextStyle(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          TextField(
            key: const Key('reversal_reason_field'),
            controller: _controller,
            autofocus: true,
            enabled: !_busy,
            maxLength: 500,
            decoration: InputDecoration(
              labelText: l10n.paymentReverseReasonLabel,
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (_error != null) ErrorBanner(error: _error!),
        ],
      ),
      secondaryAction: ResponsiveDialogAction(
        label: l10n.cancelButton,
        onPressed: _busy ? null : () => Navigator.of(context).pop(),
      ),
      primaryAction: ResponsiveDialogAction(
        key: const Key('reversal_reason_confirm'),
        destructive: true,
        label: l10n.paymentReverseConfirm,
        busy: _busy,
        onPressed: _controller.text.trim().isEmpty ? null : _confirm,
      ),
    );
  }
}
