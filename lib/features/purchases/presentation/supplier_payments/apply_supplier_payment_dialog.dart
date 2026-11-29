import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/supplier_payment_rules.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/localize_supplier_payment_problem.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/order_applications_block.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_actions.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_providers.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// "Aplicar pago" (spec 082 FR-012, US3, research R9): apply what is left of
/// [payment]'s credit to its supplier's open orders, up to 50 in one request,
/// with the record form's entry, totals and checks, bounded by the credit.
/// Returns how many orders it applied to, or `null` when closed.
///
/// Reachable only with SupplierPayment (21) update, on an active, non-legacy
/// payment with credit; the detail screen gates its button.
Future<int?> showApplySupplierPaymentDialog(
  BuildContext context,
  SupplierPayment payment,
) => showResponsiveDialog<int>(
  context,
  builder: (_) => ApplySupplierPaymentDialog(payment: payment),
);

class ApplySupplierPaymentDialog extends ConsumerStatefulWidget {
  const ApplySupplierPaymentDialog({super.key, required this.payment});

  final SupplierPayment payment;

  @override
  ConsumerState<ApplySupplierPaymentDialog> createState() =>
      _ApplySupplierPaymentDialogState();
}

class _ApplySupplierPaymentDialogState
    extends ConsumerState<ApplySupplierPaymentDialog> {
  Map<int, String> _typed = {};
  bool _busy = false;
  AppError? _refusal;

  SupplierPaymentSummary get _head => widget.payment.head;

  Future<void> _submit(ApplicationsCheck check) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _refusal = null;
    });
    final navigator = Navigator.of(context);
    final error = await ref.read(supplierPaymentActionsProvider.notifier).apply(
      _head.id,
      [
        for (final e in check.amounts.entries)
          (orderId: e.key, amount: e.value),
      ],
      supplierId: _head.supplierId,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _refusal = error;
      });
      return;
    }
    navigator.pop(check.amounts.length);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final balance = ref.watch(supplierBalanceProvider(_head.supplierId));
    final orders = balance.value?.cutoff == null
        ? const <SupplierBalanceOrder>[]
        : balance.value!.orders;
    final check = validateApplications(
      typed: _typed,
      orders: orders,
      bound: _head.credit,
    );
    final refusal = _refusal;

    return ResponsiveDialog(
      key: const Key('apply_supplier_payment_dialog'),
      title: l10n.supplierPaymentApplyTitle,
      maxWidth: 820,
      dismissible: !_busy,
      hasUnsavedChanges: () => _typed.isNotEmpty,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          Text(
            l10n.supplierPaymentApplyAvailable(
              fmt.display.currency(_head.credit.toString()),
            ),
            key: const Key('sp_apply_available'),
          ),
          balance.when(
            loading: () => const Center(
              key: Key('sp_apply_loading'),
              child: CircularProgressIndicator(),
            ),
            error: (error, _) => ErrorBanner(
              key: const Key('sp_apply_balance_error'),
              error: error is AppError ? error : const AppError.server(),
            ),
            data: (b) {
              if (b.cutoff == null) {
                return InfoBanner(
                  key: const Key('sp_apply_cutoff_banner'),
                  message: l10n.apiErrorSupplierPaymentCutoffNotSet,
                );
              }
              if (b.orders.isEmpty) {
                return InfoBanner(
                  key: const Key('sp_apply_no_orders'),
                  message: l10n.supplierPaymentApplyNoOrders,
                );
              }
              return OrderApplicationsBlock(
                orders: b.orders,
                typed: _typed,
                onTypedChanged: (t) => setState(() {
                  _typed = t;
                  _refusal = null;
                }),
                bound: _head.credit,
                boundIsCredit: true,
                keyPrefix: 'sp_apply_',
                enabled: !_busy,
              );
            },
          ),
          if (refusal != null)
            ErrorBanner(
              key: const Key('sp_apply_refusal'),
              error: localizeSupplierPaymentProblem(refusal, l10n),
            ),
        ],
      ),
      secondaryAction: ResponsiveDialogAction(
        label: l10n.cancelButton,
        onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
      ),
      primaryAction: ResponsiveDialogAction(
        key: const Key('sp_apply_submit'),
        label: l10n.supplierPaymentApplySubmit,
        busy: _busy,
        // At least one valid row, and nothing refused.
        onPressed: check.amounts.isNotEmpty && check.isValid
            ? () => _submit(check)
            : null,
      ),
    );
  }
}
