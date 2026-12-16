import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/catalog_action_icons.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/core/widgets/record_link.dart';
import 'package:mbe_ui/core/widgets/document_action_bar.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart' show toAppError;
import 'package:mbe_ui/core/widgets/responsive_form_grid.dart';
import 'package:mbe_ui/core/widgets/timestamp_text.dart';
import 'package:mbe_ui/features/inventory/presentation/shared/inventory_name_cells.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/presentation/orders/purchase_order_link.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/apply_supplier_payment_dialog.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/cancel_supplier_payment_dialog.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_actions.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_availability.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_detail_controller.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_providers.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_status_chip.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_paths.dart';
import 'package:mbe_ui/features/sales/presentation/payment/reversal_reason_dialog.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_widgets.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';

/// One supplier payment (spec 082 contracts/ui-contract.md "Screen"): the
/// amounts and status, the facts and the applications. Gated by SupplierPayment
/// (SystemObject 21) read, at the route.
///
/// A full screen with its own address, because a payment owns applications and
/// the order's Pagos section links to it (§VI record surface). `AppBar.actions`
/// stays empty; every action is in the body's action area.
class SupplierPaymentDetailScreen extends ConsumerWidget {
  /// [paymentId] is `null` for an address whose id isn't a number, which shows
  /// the not-found state instead of throwing.
  const SupplierPaymentDetailScreen({super.key, required this.paymentId});

  final int? paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final id = paymentId;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(
          leading: const RecordBackButton(fallback: supplierPaymentsPath),
          title: Text(l10n.navSupplierPayments),
        ),
        body: const _NotFound(),
      );
    }
    final detail = ref.watch(supplierPaymentDetailControllerProvider(id));

    return Scaffold(
      appBar: AppBar(
        leading: const RecordBackButton(fallback: supplierPaymentsPath),
        title: Text(
          detail.hasValue
              ? l10n.supplierPaymentTitle('$id')
              : l10n.navSupplierPayments,
        ),
      ),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => error is NotFoundError
            ? const _NotFound()
            : _LoadFailed(
                error: toAppError(error),
                onRetry: () =>
                    ref.invalidate(supplierPaymentDetailControllerProvider(id)),
              ),
        data: (payment) => _PaymentBody(payment: payment),
      ),
    );
  }
}

/// Back to the list: pops when something is underneath, otherwise goes to the
/// list.
void _backToList(BuildContext context) =>
    backToList(context, supplierPaymentsPath);

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Padding(
      padding: EdgeInsets.all(spacing.screenMargin),
      child: Column(
        key: const Key('supplier_payment_not_found'),
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.fieldGapVertical,
        children: [
          InfoBanner(message: l10n.supplierPaymentNotFound),
          OutlinedButton(
            key: const Key('supplier_payment_back_to_list'),
            onPressed: () => _backToList(context),
            child: Text(l10n.supplierPaymentNotFoundBack),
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
        key: const Key('supplier_payment_load_failed'),
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.fieldGapVertical,
        children: [
          ErrorBanner(error: error),
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              OutlinedButton(
                key: const Key('supplier_payment_back_to_list'),
                onPressed: () => _backToList(context),
                child: Text(l10n.supplierPaymentNotFoundBack),
              ),
              FilledButton(
                key: const Key('supplier_payment_retry_button'),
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

/// The loaded payment, as a column of sections: the amounts and status, the
/// facts, the banners, the applications, then the refusal and the action area.
class _PaymentBody extends ConsumerStatefulWidget {
  const _PaymentBody({required this.payment});

  final SupplierPayment payment;

  @override
  ConsumerState<_PaymentBody> createState() => _PaymentBodyState();
}

class _PaymentBodyState extends ConsumerState<_PaymentBody> {
  /// The last action's refusal, shown above the action area. The dialogs show
  /// their own refusals.
  AppError? _actionError;

  SupplierPayment get _payment => widget.payment;

  /// The action area, left to right: Cancelar pago, then Aplicar. Each follows
  /// [SupplierPaymentAvailability] and is absent, never disabled, without its
  /// right (§IV).
  Widget? _actionButtons(SupplierPaymentAvailability can) {
    final l10n = AppLocalizations.of(context)!;
    final destructive = [
      // SupplierPayment (21) delete, on an active payment. A cash payment
      // whose session is closed shows the note instead (FR-014).
      if (can.canCancel)
        DestructiveActionButton(
          key: const Key('sp_cancel'),
          label: l10n.supplierPaymentCancelAction,
          onPressed: _cancel,
        ),
    ];
    final actions = [
      // SupplierPayment (21) update, on an active payment with credit.
      if (can.canApply)
        FilledButton(
          key: const Key('sp_apply'),
          onPressed: _apply,
          child: Text(l10n.supplierPaymentApplyAction),
        ),
    ];
    if (destructive.isEmpty && actions.isEmpty) return null;
    return DocumentActionBar(
      key: const Key('supplier_payment_actions'),
      destructive: destructive,
      actions: actions,
    );
  }

  /// Asks why, then cancels: the payment stays on screen cancelled, with every
  /// application reversed.
  Future<void> _cancel() async {
    setState(() => _actionError = null);
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final cancelled = await showCancelSupplierPaymentDialog(context, _payment);
    if (cancelled != true || !mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.supplierPaymentSnackCancelled)),
    );
  }

  /// Asks why, then reverses one application. The dialog runs the write and
  /// stays open on a refusal, so only the confirmation is shown here. An
  /// "already reversed" refusal closes it and says so here instead (#425).
  Future<void> _reverse(SupplierPaymentApplication application) async {
    setState(() => _actionError = null);
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final fmt = ref.read(formattersProvider);
    final amount = fmt.display.currency(application.amount.toString());
    AppError? refusal;
    final reason = await showReversalReasonDialog(
      context,
      amount: amount,
      orderId: application.orderId,
      targetLabel: l10n.supplierPaymentReverseTarget(
        amount,
        '${application.orderId}',
      ),
      submit: (reason) async => refusal = await ref
          .read(supplierPaymentActionsProvider.notifier)
          .reverse(_payment.id, application.id, reason: reason),
      closesOn: (error) =>
          isResolvedSupplierPaymentRefusal(error) &&
          error.localizedMessage(l10n, fmt) != null,
    );
    if (!mounted) return;
    if (reason == null) {
      final message = refusal?.localizedMessage(l10n, fmt);
      if (message != null) {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.supplierPaymentSnackReversed)),
    );
  }

  /// Opens the apply dialog; the detail takes the server's answer through the
  /// actions provider, so only the confirmation is shown here.
  Future<void> _apply() async {
    setState(() => _actionError = null);
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final applied = await showApplySupplierPaymentDialog(context, _payment);
    if (applied == null || !mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.supplierPaymentSnackApplied(applied))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).spacing;
    final payment = _payment;
    final head = payment.head;
    // A cash payment's session, to learn whether it has ended (research R11).
    // Unknown, with no Read on POS or a failed read: cancel stays offered.
    final sessionId = head.cashSessionId;
    final session = sessionId == null
        ? null
        : ref.watch(paymentCashSessionProvider(sessionId)).value;
    final can = SupplierPaymentAvailability(
      access: ref.watch(accessControlProvider),
      payment: head,
      sessionClosed: session == null ? null : session.end != null,
    );
    final actionBar = _actionButtons(can);
    final actionError = _actionError;
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: EdgeInsets.all(spacing.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.sectionGap,
        children: [
          _HeaderFacts(payment: payment, can: can),
          if (head.isLegacy)
            InfoBanner(
              key: const Key('supplier_payment_legacy_banner'),
              message: l10n.supplierPaymentLegacyBanner,
            ),
          if (head.isCancelled)
            InfoBanner(
              key: const Key('supplier_payment_cancelled_banner'),
              message: l10n.supplierPaymentCancelledBanner,
            ),
          if (can.showSessionClosedNote)
            InfoBanner(
              key: const Key('supplier_payment_session_closed_note'),
              message: l10n.supplierPaymentSessionClosedNote,
            ),
          _ApplicationsSection(payment: payment, can: can, onReverse: _reverse),
          if (actionError != null)
            ErrorBanner(
              key: const Key('supplier_payment_refusal'),
              error: actionError,
            ),
          ?actionBar,
        ],
      ),
    );
  }
}

/// The amounts and status on one strip, then the facts.
class _HeaderFacts extends ConsumerWidget {
  const _HeaderFacts({required this.payment, required this.can});

  final SupplierPayment payment;
  final SupplierPaymentAvailability can;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final head = payment.head;
    final supplier = head.supplierName;

    Widget text(String? value, String key, {bool id = false}) {
      final shown = value == null || value.isEmpty
          ? emptyValuePlaceholder
          : value;
      return id
          ? RecordIdText.inherit(shown, key: Key(key))
          : Text(shown, key: Key(key));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        FactStripRow(
          key: const Key('supplier_payment_facts'),
          facts: [
            CompactField(
              label: l10n.supplierPaymentFactAmount,
              child: Text(
                fmt.display.currency(head.amount.toString()),
                key: const Key('supplier_payment_amount'),
                softWrap: false,
              ),
            ),
            CompactField(
              label: l10n.supplierPaymentFactApplied,
              child: Text(
                fmt.display.currency(head.applied.toString()),
                key: const Key('supplier_payment_applied'),
                softWrap: false,
              ),
            ),
            CompactField(
              label: l10n.supplierPaymentFactCredit,
              child: Text(
                fmt.display.currency(head.credit.toString()),
                key: const Key('supplier_payment_credit'),
                softWrap: false,
              ),
            ),
          ],
          trailing: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SupplierPaymentStatusChip(status: head.status),
          ),
        ),
        ResponsiveFormGrid(
          key: const Key('supplier_payment_detail_band'),
          spacing: spacing.fieldGapHorizontal,
          alignment: AlignmentDirectional.centerStart.resolve(
            Directionality.of(context),
          ),
          children: [
            FormGridChild(
              CompactField(
                label: l10n.supplierPaymentFactSupplier,
                child: text(
                  supplier == null || supplier.isEmpty
                      ? entityRef(l10n, EntityKind.supplier, head.supplierId)
                      : supplier,
                  'supplier_payment_supplier',
                ),
              ),
            ),
            FormGridChild(
              CompactField(
                label: l10n.supplierPaymentFactMethod,
                child: Text(
                  paymentMethodLabel(l10n, head.method),
                  key: const Key('supplier_payment_method'),
                ),
              ),
            ),
            FormGridChild(
              CompactField(
                label: l10n.supplierPaymentFactDate,
                child: TimestampText.inherit(
                  fmt.display.dateTime(head.date),
                  key: const Key('supplier_payment_date'),
                ),
              ),
            ),
            FormGridChild(
              CompactField(
                label: l10n.supplierPaymentFactFacility,
                child: head.facilityId == null
                    ? const Text(emptyValuePlaceholder)
                    : InventoryFacilityName(
                        facilityId: head.facilityId!,
                        name: head.facilityName,
                      ),
              ),
            ),
            FormGridChild(
              CompactField(
                label: l10n.supplierPaymentFactSerial,
                child: text(
                  head.serial?.toString(),
                  'supplier_payment_serial',
                  id: true,
                ),
              ),
            ),
            FormGridChild(
              CompactField(
                label: l10n.supplierPaymentFactReference,
                child: text(head.reference, 'supplier_payment_reference'),
              ),
            ),
            FormGridChild(
              CompactField(
                label: l10n.supplierPaymentFactNotes,
                child: text(head.comment, 'supplier_payment_comment'),
              ),
            ),
            FormGridChild(
              CompactField(
                label: l10n.supplierPaymentFactCashSession,
                child: _CashSessionFact(head: head, can: can),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The cash session a cash payment belongs to: a link with Read on POS (44),
/// plain text without it, a dash for a non-cash payment.
class _CashSessionFact extends StatelessWidget {
  const _CashSessionFact({required this.head, required this.can});

  final SupplierPaymentSummary head;
  final SupplierPaymentAvailability can;

  @override
  Widget build(BuildContext context) {
    final sessionId = head.cashSessionId;
    if (sessionId == null) {
      return const Text(
        emptyValuePlaceholder,
        key: Key('supplier_payment_cash_session'),
      );
    }
    final label = AppLocalizations.of(
      context,
    )!.supplierPaymentCashSessionLink('$sessionId');
    if (!can.canOpenSession) {
      return Text(label, key: const Key('supplier_payment_cash_session'));
    }
    return RecordLink(
      key: const Key('supplier_payment_cash_session'),
      label: label,
      onPressed: () => context.push('/sales/cash-sessions/$sessionId'),
    );
  }
}

/// The applications, reversed ones included and marked (FR-004).
class _ApplicationsSection extends ConsumerWidget {
  const _ApplicationsSection({
    required this.payment,
    required this.can,
    required this.onReverse,
  });

  final SupplierPayment payment;
  final SupplierPaymentAvailability can;

  /// ↶ on a live application row.
  final void Function(SupplierPaymentApplication application) onReverse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final fmt = ref.watch(formattersProvider);
    final applications = payment.applications;

    return Column(
      key: const Key('supplier_payment_applications'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sm,
      children: [
        Text(
          l10n.supplierPaymentApplicationsTitle,
          style: theme.textTheme.titleMedium,
        ),
        if (applications.isEmpty)
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: spacing.lg),
              child: Text(
                l10n.supplierPaymentApplicationsEmpty,
                key: const Key('supplier_payment_applications_empty'),
              ),
            ),
          )
        else
          DataTableView<SupplierPaymentApplication>(
            key: const Key('supplier_payment_applications_table'),
            shrinkWrap: true,
            margin: EdgeInsets.zero,
            rows: applications,
            // SupplierPayment (21) delete: one direct icon on a live row. The
            // whole column is dropped without the right (§IV).
            rowActionsBuilder: can.hasRowActions
                ? (context, a) => can.canReverse(a)
                      ? buildCatalogRowActions(
                          editTooltip: l10n.supplierPaymentReverseAction,
                          primaryAction: CatalogRowAction(
                            key: Key('sp_reverse_${a.id}'),
                            icon: Icons.undo,
                            tooltip: l10n.supplierPaymentReverseAction,
                            onPressed: () => onReverse(a),
                          ),
                        )
                      : const <Widget>[]
                : null,
            columns: [
              DataTableColumn(
                label: l10n.supplierPaymentColOrder,
                size: ColumnSize.S,
                cellBuilder: (context, a) =>
                    PurchaseOrderLink(orderId: a.orderId),
              ),
              DataTableColumn(
                label: l10n.supplierPaymentColApplied,
                size: ColumnSize.M,
                numeric: true,
                cellBuilder: (context, a) => Text(
                  fmt.display.currency(a.amount.toString()),
                  key: Key('supplier_payment_application_amount_${a.id}'),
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
}
