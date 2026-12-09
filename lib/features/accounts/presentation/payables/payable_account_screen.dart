import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/documents/presentation/document_actions.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart' show toAppError;
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/domain/account_side.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_account_provider.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_orders_table.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_payments_table.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_statement_email.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_actions.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/apply_payment_to_order_dialog.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivable_account_header.dart';
import 'package:mbe_ui/features/purchases/presentation/orders/purchase_order_detail_screen.dart'
    show purchaseOrdersPath;
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/localize_supplier_payment_problem.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';

/// One supplier's account (spec 084 US2, contracts/ui-contract.md "Account"):
/// the supplier's figures, their open purchase orders and the payments with
/// credit that can be applied. Gated by AccountsPayable (SystemObject 19)
/// read, at the route.
///
/// A full screen because it owns two collections and needs its own address
/// (§VI record surface). `AppBar.actions` stays empty: the statement buttons
/// sit in the body's header. There is no facility, so the header has no scope
/// note.
class PayableAccountScreen extends ConsumerWidget {
  /// [supplierId] is `null` for an address whose id isn't a number, which shows
  /// the not-found state instead of throwing.
  const PayableAccountScreen({super.key, required this.supplierId});

  final int? supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final id = supplierId;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(
          leading: const RecordBackButton(fallback: payablesPath),
          title: Text(l10n.payablesMenuTitle),
        ),
        body: const _NotFound(),
      );
    }
    final account = ref.watch(payableAccountProvider(id));

    return Scaffold(
      appBar: AppBar(
        leading: const RecordBackButton(fallback: payablesPath),
        title: Text(account.value?.summary.name ?? l10n.payablesMenuTitle),
      ),
      body: account.when(
        // An apply reloads the account; keep it on screen meanwhile, so the
        // body (and a refusal it is showing) isn't thrown away for a spinner.
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => error is NotFoundError
            ? const _NotFound()
            : _LoadFailed(
                error: toAppError(error),
                onRetry: () => ref.invalidate(payableAccountProvider(id)),
              ),
        data: (data) => _AccountBody(account: data),
      ),
    );
  }
}

/// Back to the summary: pops when something is underneath, otherwise goes to
/// it.
void _backToList(BuildContext context) => backToList(context, payablesPath);

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Padding(
      padding: EdgeInsets.all(spacing.screenMargin),
      child: Column(
        key: const Key('payable_account_not_found'),
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.fieldGapVertical,
        children: [
          InfoBanner(message: l10n.payableAccountNotFound),
          OutlinedButton(
            key: const Key('payable_account_back_to_list'),
            onPressed: () => _backToList(context),
            child: Text(l10n.payableAccountBackToList),
          ),
        ],
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.error, required this.onRetry});

  final AppError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Padding(
      padding: EdgeInsets.all(spacing.screenMargin),
      child: Column(
        key: const Key('payable_account_load_failed'),
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.fieldGapVertical,
        children: [
          ErrorBanner(error: error),
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              OutlinedButton(
                key: const Key('payable_account_back_to_list'),
                onPressed: () => _backToList(context),
                child: Text(l10n.payableAccountBackToList),
              ),
              FilledButton(
                key: const Key('payable_account_retry_button'),
                onPressed: onRetry,
                child: Text(l10n.retryButton),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The loaded account: the header, then the open orders, then the payments
/// with credit. When nothing is open the orders section says so, and the
/// header (with its statement actions) stays (spec Edge Cases).
class _AccountBody extends ConsumerStatefulWidget {
  const _AccountBody({required this.account});

  final PartyAccount account;

  @override
  ConsumerState<_AccountBody> createState() => _AccountBodyState();
}

class _AccountBodyState extends ConsumerState<_AccountBody> {
  /// The last apply's refusal, shown above the orders. The account was already
  /// read again, so what it names is already fresh (US3 #5).
  AppError? _refusal;

  PartyAccount get _account => widget.account;

  Future<void> _apply(OpenDocument order) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final supplierId = _account.summary.partyId;
    final result = await showApplyPaymentToOrderDialog(
      context,
      order: order,
      // A purchase order has no folio: its number is its id.
      orderLabel: '${order.id}',
      side: AccountSide.supplier,
      payments: _account.payments,
      onApply: (paymentId, amount) => ref
          .read(payablesActionsProvider.notifier)
          .apply(
            paymentId: paymentId,
            orderId: order.id,
            supplierId: supplierId,
            amount: amount,
          ),
    );
    if (result == null || !mounted) return;
    final refusal = result.refusal;
    // `purchase_order.not_confirmed` reads as a payment message here, not as
    // the printing one spec 080 gave it.
    setState(
      () => _refusal = refusal == null
          ? null
          : localizeSupplierPaymentProblem(refusal, l10n),
    );
    if (result.applied) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.receivableApplied)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final access = ref.watch(accessControlProvider);
    // PurchasesOrders (20) read: a PO number links to the order only for a
    // user who can open it (FR-011).
    final canOpenOrders = access.can(
      SystemObject.purchasesOrders,
      AccessRight.read,
    );
    // SupplierPayment (21) update: the same right spec 082 asks to apply.
    final canUpdatePayments = access.can(
      SystemObject.supplierPayment,
      AccessRight.update,
    );
    // ⊕ shows only where some payment can go to some order (FR-012).
    final anyApplicable = _account.documents.any(
      (o) => paymentsFor(o, _account.payments).isNotEmpty,
    );
    final refusal = _refusal;

    return SingleChildScrollView(
      padding: EdgeInsets.all(spacing.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          ReceivableAccountHeader(
            summary: _account.summary,
            showScopeNote: false,
            actions: _StatementActions(summary: _account.summary),
          ),
          if (refusal != null)
            ErrorBanner(
              key: const Key('payable_account_refusal'),
              error: refusal,
              onDismiss: () => setState(() => _refusal = null),
            ),
          Text(
            l10n.payableAccountOrdersTitle,
            style: theme.textTheme.titleMedium,
          ),
          if (_account.documents.isEmpty)
            Text(
              l10n.payableAccountNothingOpen,
              key: const Key('payable_orders_empty'),
            )
          else
            PayableOrdersTable(
              orders: _account.documents,
              onOpen: canOpenOrders
                  ? (o) => context.push('$purchaseOrdersPath/${o.id}')
                  : null,
              onApply: canUpdatePayments && anyApplicable ? _apply : null,
              canApply: (o) => paymentsFor(o, _account.payments).isNotEmpty,
            ),
          Text(
            l10n.payableAccountPaymentsTitle,
            style: theme.textTheme.titleMedium,
          ),
          PayablePaymentsTable(payments: _account.payments),
        ],
      ),
    );
  }
}

/// "Estado de cuenta" and "Enviar por correo" (spec 084 FR-015, FR-016). Read
/// on AccountsPayable (19) is enough for both, and it is this screen's own
/// gate, so they are always offered here (FR-003). In the body, never the
/// AppBar (§VI).
class _StatementActions extends ConsumerWidget {
  const _StatementActions({required this.summary});

  final PartyAccountSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Wrap(
      spacing: spacing.sm,
      runSpacing: spacing.sm,
      alignment: WrapAlignment.end,
      children: [
        OutlinedButton(
          key: const Key('payable_statement_view'),
          onPressed: () => ref
              .read(documentActionsProvider)
              .preview(
                context,
                DocumentRef(
                  kind: DocumentKind.supplierStatement,
                  recordId: summary.partyId,
                  title: l10n.receivableStatementTitle(summary.name),
                ),
              ),
          child: Text(l10n.receivableStatement),
        ),
        OutlinedButton.icon(
          key: const Key('payable_statement_email'),
          onPressed: () => sendPayableStatementByEmail(
            context,
            ref,
            supplierId: summary.partyId,
          ),
          icon: const Icon(Icons.email_outlined),
          label: Text(l10n.receivableEmailAction),
        ),
      ],
    );
  }
}
