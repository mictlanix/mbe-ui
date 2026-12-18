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
import 'package:mbe_ui/features/accounts/presentation/receivables/applicable_payments_table.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/apply_payment_to_order_dialog.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/open_orders_table.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivable_account_header.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivable_account_provider.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_actions.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/statement_email.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';

/// One customer's account (spec 083 US2, contracts/ui-contract.md "Account"):
/// the customer's figures, their open orders and the payments that can be
/// applied. Gated by AccountsReceivable (SystemObject 18) read, at the route.
///
/// A full screen because it owns two collections and needs its own address
/// (§VI record surface). `AppBar.actions` stays empty: the statement buttons
/// sit in the body's header.
class ReceivableAccountScreen extends ConsumerWidget {
  /// [customerId] is `null` for an address whose id isn't a number, which shows
  /// the not-found state instead of throwing.
  const ReceivableAccountScreen({super.key, required this.customerId});

  final int? customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final id = customerId;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(
          leading: const RecordBackButton(fallback: receivablesPath),
          title: Text(l10n.receivablesMenuTitle),
        ),
        body: const _NotFound(),
      );
    }
    final account = ref.watch(receivableAccountProvider(id));

    return Scaffold(
      appBar: AppBar(
        leading: const RecordBackButton(fallback: receivablesPath),
        title: Text(account.value?.summary.name ?? l10n.receivablesMenuTitle),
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
                onRetry: () => ref.invalidate(receivableAccountProvider(id)),
              ),
        data: (data) => _AccountBody(account: data),
      ),
    );
  }
}

/// Back to the summary: pops when something is underneath, otherwise goes to
/// it.
void _backToList(BuildContext context) => backToList(context, receivablesPath);

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Padding(
      padding: EdgeInsets.all(spacing.screenMargin),
      child: Column(
        key: const Key('receivable_account_not_found'),
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.fieldGapVertical,
        children: [
          InfoBanner(message: l10n.receivableAccountNotFound),
          OutlinedButton(
            key: const Key('receivable_account_back_to_list'),
            onPressed: () => _backToList(context),
            child: Text(l10n.receivablesBackToList),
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
        key: const Key('receivable_account_load_failed'),
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.fieldGapVertical,
        children: [
          ErrorBanner(error: error),
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              OutlinedButton(
                key: const Key('receivable_account_back_to_list'),
                onPressed: () => _backToList(context),
                child: Text(l10n.receivablesBackToList),
              ),
              FilledButton(
                key: const Key('receivable_account_retry_button'),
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
/// that can be applied. When nothing is open the orders section says so, and
/// the header (with its statement actions) stays (spec Edge Cases).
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
    final applied = AppLocalizations.of(context)!.receivableApplied;
    final result = await showApplyPaymentToOrderDialog(
      context,
      order: order,
      payments: _account.payments,
      onApply: (paymentId, amount) => ref
          .read(receivablesActionsProvider.notifier)
          .apply(
            paymentId: paymentId,
            saleId: order.id,
            customerId: _account.summary.partyId,
            amount: amount,
          ),
    );
    if (result == null || !mounted) return;
    setState(() => _refusal = result.refusal);
    if (result.applied) {
      messenger.showSnackBar(SnackBar(content: Text(applied)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    // CustomerPayments (8) update: the same right spec 059 asks to apply.
    final canUpdatePayments = ref
        .watch(accessControlProvider)
        .can(SystemObject.customerPayments, AccessRight.update);
    // ⊕ shows only where some payment can go to some order (FR-011).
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
            actions: _StatementActions(summary: _account.summary),
          ),
          if (refusal != null)
            ErrorBanner(
              key: const Key('receivable_account_refusal'),
              error: refusal,
              onDismiss: () => setState(() => _refusal = null),
            ),
          Text(l10n.receivableOrdersTitle, style: theme.textTheme.titleMedium),
          if (_account.documents.isEmpty)
            Text(
              l10n.receivablesNoOpenOrders,
              key: const Key('receivable_orders_empty'),
            )
          else
            OpenOrdersTable(
              orders: _account.documents,
              onApply: canUpdatePayments && anyApplicable ? _apply : null,
              canApply: (o) => paymentsFor(o, _account.payments).isNotEmpty,
            ),
          Text(
            l10n.receivablePaymentsTitle,
            style: theme.textTheme.titleMedium,
          ),
          ApplicablePaymentsTable(payments: _account.payments),
        ],
      ),
    );
  }
}

/// "Estado de cuenta" and "Enviar por correo" (spec 083 FR-014, FR-015). Read
/// on AccountsReceivable (18) is enough for both, and it is this screen's own
/// gate, so they are always offered here (FR-003). In the body, never the
/// AppBar (§VI). Cliente 360 joins them with the sales or receivables
/// analytics family (spec 088 US3).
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
          key: const Key('receivable_statement_view'),
          onPressed: () => ref
              .read(documentActionsProvider)
              .preview(
                context,
                DocumentRef(
                  kind: DocumentKind.customerStatement,
                  recordId: summary.partyId,
                  title: l10n.receivableStatementTitle(summary.name),
                ),
              ),
          child: Text(l10n.receivableStatement),
        ),
        OutlinedButton.icon(
          key: const Key('receivable_statement_email'),
          onPressed: () =>
              sendStatementByEmail(context, ref, customerId: summary.partyId),
          icon: const Icon(Icons.email_outlined),
          label: Text(l10n.receivableEmailAction),
        ),
        if (canOpenCustomer360(ref.watch(accessControlProvider)))
          OutlinedButton.icon(
            key: const Key('receivable_account_360'),
            onPressed: () => context.push(customer360Path(summary.partyId)),
            icon: const Icon(Icons.insights_outlined),
            label: Text(l10n.customer360Title),
          ),
      ],
    );
  }
}
