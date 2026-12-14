import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/localize_supplier_payment_problem.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_actions.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The longest reason the server takes (spec 082 FR-013, FR-014).
const _reasonMaxLength = 500;

/// "Cancelar pago" (spec 082 FR-014, research R12): says how many live
/// applications cancelling reverses, asks for a reason (1 to 500 characters)
/// and cancels. Returns `true` once cancelled, `null` when the user went back.
///
/// Reachable only with SupplierPayment (21) delete, on an active payment whose
/// cash session, if any, is still open; the detail screen gates its button.
/// The dismiss label is "Volver", so there aren't two "Cancelar" buttons.
Future<bool?> showCancelSupplierPaymentDialog(
  BuildContext context,
  SupplierPayment payment,
) => showResponsiveDialog<bool>(
  context,
  builder: (_) => CancelSupplierPaymentDialog(payment: payment),
);

class CancelSupplierPaymentDialog extends ConsumerStatefulWidget {
  const CancelSupplierPaymentDialog({super.key, required this.payment});

  final SupplierPayment payment;

  @override
  ConsumerState<CancelSupplierPaymentDialog> createState() =>
      _CancelSupplierPaymentDialogState();
}

class _CancelSupplierPaymentDialogState
    extends ConsumerState<CancelSupplierPaymentDialog> {
  final _reason = TextEditingController();
  bool _busy = false;
  AppError? _refusal;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final reason = _reason.text.trim();
    if (reason.isEmpty || reason.length > _reasonMaxLength || _busy) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.read(formattersProvider);
    setState(() {
      _busy = true;
      _refusal = null;
    });
    final error = await ref
        .read(supplierPaymentActionsProvider.notifier)
        .cancel(widget.payment.id, reason: reason);
    if (!mounted) return;
    // Cancelled elsewhere: nothing is left to do here, so close (no discard
    // prompt) and say so over the reloaded detail (#425).
    final resolved = error != null && isResolvedSupplierPaymentRefusal(error)
        ? error.localizedMessage(l10n, fmt)
        : null;
    if (resolved != null) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(resolved)));
      return;
    }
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
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final live = widget.payment.liveApplications.toList();
    final sum = live.fold(Decimal.zero, (sum, a) => sum + a.amount);
    final reasonLength = _reason.text.trim().length;
    final refusal = _refusal;

    return ResponsiveDialog(
      key: const Key('cancel_supplier_payment_dialog'),
      title: l10n.supplierPaymentCancelTitle,
      maxWidth: 480,
      dismissible: !_busy,
      hasUnsavedChanges: () => _reason.text.isNotEmpty,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          Text(
            live.isEmpty
                ? l10n.supplierPaymentCancelNoApplications
                : l10n.supplierPaymentCancelWithApplications(
                    live.length,
                    fmt.display.currency(sum.toString()),
                  ),
            key: const Key('sp_cancel_summary'),
          ),
          TextField(
            key: const Key('sp_cancel_reason'),
            controller: _reason,
            autofocus: true,
            enabled: !_busy,
            maxLength: _reasonMaxLength,
            decoration: InputDecoration(
              labelText: l10n.supplierPaymentCancelReason,
            ),
            onChanged: (_) => setState(() => _refusal = null),
          ),
          if (refusal != null)
            ErrorBanner(
              key: const Key('sp_cancel_refusal'),
              error: localizeSupplierPaymentProblem(refusal, l10n),
            ),
        ],
      ),
      secondaryAction: ResponsiveDialogAction(
        key: const Key('sp_cancel_back'),
        label: l10n.supplierPaymentBack,
        onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
      ),
      primaryAction: ResponsiveDialogAction(
        key: const Key('sp_cancel_confirm'),
        destructive: true,
        label: l10n.supplierPaymentCancelConfirm,
        busy: _busy,
        onPressed: reasonLength == 0 ? null : _confirm,
      ),
    );
  }
}
