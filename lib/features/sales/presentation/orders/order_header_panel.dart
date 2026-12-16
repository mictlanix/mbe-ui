import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/async/critical_action_guard.dart';
import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/documents/presentation/document_actions.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/confirmable_text_field.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/responsive_form_grid.dart';
import 'package:mbe_ui/core/widgets/timestamp_text.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/taxpayer_recipient_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/catalog/domain/entities/employee_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/taxpayer_recipient_list_item.dart';
import 'package:mbe_ui/features/sales/domain/entities/sale.dart';
import 'package:mbe_ui/features/sales/presentation/capture/sale_customer_controller.dart';
import 'package:mbe_ui/features/sales/presentation/orders/order_payments_dialog.dart';
import 'package:mbe_ui/features/sales/presentation/refunds/refund_open_or_resume.dart';
import 'package:mbe_ui/features/sales/presentation/sale_editor.dart';
import 'package:mbe_ui/features/sales/presentation/unconfirmed_edits_resolver.dart';
import 'package:mbe_ui/features/sales/presentation/sales_order_write_scope.dart';
import 'package:mbe_ui/features/sales/presentation/widgets/pos_sale_status_chip.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The order screen's own header fields (spec 029 FR-016, FR-017,
/// contracts/sales-orders-screen.md §2.2) — everything the point-of-sale
/// capture step does not already show via `CustomerBar`.
///
/// Spec 032 reshapes it from the flat fifteen-field grid spec 029 shipped
/// into one raised card with three bands (FR-001):
///
///  1. a read-only **fact strip** — reference, status, date — as
///     uppercase-label-over-value blocks, so nothing that cannot be typed
///     into looks like a field (FR-002), with the disclosure control on its
///     trailing edge (FR-006);
///  2. the fields that are always relevant — due date, promise date,
///     salesperson (FR-003);
///  3. the remaining seven behind that disclosure, closed on arrival
///     (FR-004, FR-005).
///
/// Spec 037 removes balance from the strip and payment terms from the
/// always-visible row: both duplicated `CustomerBar`'s own balance and its
/// payment-terms dropdown directly above this panel, and the strip's copy of
/// balance did not reflect live data the way `CustomerBar`'s does (FR-001,
/// FR-003). It also reorders the disclosed group (FR-012).
///
/// The disclosure changes **visibility only**. Every editable field still
/// writes through a single [updateHeader] call the instant it changes —
/// there is no batching Save button here, the same "live surface" rule the
/// register's own header controls follow (FR-011).
///
/// [canEdit] is `can(salesOrders, update) && sale.isEditable` — every field
/// but priority is absent that control's editable face without it
/// (constitution §IV, FR-003; contracts/routes.md §5's "Header field edit"
/// row). [canEditPriority] is `can(salesOrders, update)` alone: priority is
/// the one field that survives completion (029 FR-027) — it lives inside the
/// disclosed group now, one press away rather than on screen.
class OrderHeaderPanel extends ConsumerStatefulWidget {
  const OrderHeaderPanel({
    super.key,
    required this.sale,
    required this.canEdit,
    required this.canEditPriority,
    required this.onStale,
  });

  final Sale sale;
  final bool canEdit;
  final bool canEditPriority;

  /// US2 scenario 5: called when a header edit is refused because the
  /// order is no longer a draft — re-reads the order's real state so this
  /// panel stops offering edits the server will keep refusing.
  final VoidCallback onStale;

  @override
  ConsumerState<OrderHeaderPanel> createState() => _OrderHeaderPanelState();
}

class _OrderHeaderPanelState extends ConsumerState<OrderHeaderPanel> {
  AppError? _error;

  /// FR-005: closed on arrival. Per-visit only — persisting it across
  /// navigations is a user-preference concern (spec 027), not asked for.
  bool _expanded = false;

  /// Built eagerly in [initState], not lazily on first use: the comment
  /// field now lives inside the disclosed group (FR-004), so a panel the
  /// user never expands would otherwise run this initializer from
  /// [dispose] — reading `ref` after the element is gone.
  late final ConfirmableFieldController _commentController;

  @override
  void initState() {
    super.initState();
    _commentController = ConfirmableFieldController(
      value: widget.sale.comment ?? '',
      parse: (text) => text,
      commit: _commitComment,
      unconfirmedEdits: ref.read(
        unconfirmedEditsProvider(salesOrderWritesScope).notifier,
      ),
    );
  }

  @override
  void didUpdateWidget(OrderHeaderPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sale.comment != widget.sale.comment) {
      _commentController.sync(value: widget.sale.comment ?? '');
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  /// Opens the pedido, once nothing this screen is still saving or holding
  /// unconfirmed can make it differ from what is on screen (spec 044 FR-009).
  ///
  /// The button is disabled while a write is in flight (the same reactive gate
  /// the workspace's other critical actions use), so what is left to settle
  /// here is typed-but-unconfirmed text, through the prompt the workspace
  /// already shows before it continues to delivery. "Seguir editando" cancels.
  Future<void> _viewPedido() async {
    final title = AppLocalizations.of(
      context,
    )!.documentSalesOrderTitle(widget.sale.id.toString().padLeft(8, '0'));
    final saleId = widget.sale.id;
    final proceed = await resolveUnconfirmedEdits(
      context,
      ref,
      salesOrderWritesScope,
    );
    if (!proceed || !mounted) return;
    await ref
        .read(documentActionsProvider)
        .preview(
          context,
          DocumentRef(
            kind: DocumentKind.salesOrder,
            recordId: saleId,
            title: title,
          ),
        );
  }

  Future<bool> _commitComment(String value) async {
    try {
      await ref
          .read(saleEditorProvider)
          .updateHeader(comment: value.isEmpty ? null : value);
      return true;
    } on Object {
      widget.onStale();
      return false;
    }
  }

  Future<void> _update({
    DateTime? promiseDate,
    Currency? currency,
    Priority? priority,
    int? salesperson,
    String? recipient,
  }) async {
    setState(() => _error = null);
    try {
      await ref
          .read(saleEditorProvider)
          .updateHeader(
            promiseDate: promiseDate,
            currency: currency,
            priority: priority,
            salesperson: salesperson,
            recipient: recipient,
          );
    } on AppError catch (e) {
      if (mounted) setState(() => _error = e);
      widget.onStale();
    }
  }

  Future<void> _pickPromiseDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.sale.promiseDate,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) await _update(promiseDate: picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final fmt = ref.watch(formattersProvider);
    final sale = widget.sale;
    final canEdit = widget.canEdit;
    final customer = ref
        .watch(saleCustomerControllerProvider(sale.customer))
        .value;

    return Card(
      // The screen already supplies the horizontal inset this card sits in,
      // so the theme's own all-round `cardPadding` margin would double it.
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(spacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _headerRow(context, l10n, fmt, sale, customer),
            // FR-007: the disclosed group reads as a group, not as more of
            // the same row.
            if (_expanded) ...[
              Divider(
                height: spacing.lg,
                color: theme.colorScheme.outlineVariant,
              ),
              // spec 037 FR-012: Priority, Currency, Exchange rate, Tax ID
              // (recipient), Comment — supersedes spec 032 FR-004's ordering.
              // Delivery details (ship-to) and Contact left this group in
              // spec 039: a destination now owns both, per shipment
              // (FR-050) — one fact, one place.
              ResponsiveFormGrid(
                // FR-016c: the four non-comment fields read on one line at the
                // large tier. Opt-in, so every other form's column count is
                // untouched.
                largeTierColumns: 4,
                // This grid is a band inside the panel, not a form of its own:
                // centred, its first column started well right of the header
                // row above it.
                alignment: AlignmentDirectional.centerStart,
                children: [
                  FormGridChild(
                    CompactField(
                      label: l10n.salesOrderPriorityLabel,
                      editable: widget.canEditPriority,
                      fillWidth: true,
                      enabled: widget.canEditPriority,
                      // Still a `DropdownButtonFormField`, stripped of its box
                      // rather than swapped for another control: the gating
                      // tests reach these fields by key and cast to this exact
                      // type (research R9a).
                      child: DropdownButtonFormField<Priority>(
                        key: const Key('sales_order_priority_field'),
                        initialValue: sale.priority,
                        isExpanded: true,
                        isDense: true,
                        // Same reason as the bare picker: a dropdown resolves
                        // its style from the theme (`titleMedium`, 16px), not
                        // from `CompactField`'s `DefaultTextStyle`.
                        style: theme.typeRoles.fieldInput,
                        decoration: _bareField,
                        items: [
                          for (final priority in Priority.values)
                            DropdownMenuItem(
                              value: priority,
                              child: Text(_priorityLabel(l10n, priority)),
                            ),
                        ],
                        onChanged: !widget.canEditPriority
                            ? null
                            : (priority) {
                                if (priority != null) {
                                  _update(priority: priority);
                                }
                              },
                      ),
                    ),
                  ),
                  // Spec 049 FR-005: both are multi-currency controls.
                  if (ref.watch(multiCurrencyEnabledProvider)) ...[
                    // FR-012: the artboard shows currency read-only in the
                    // strip and an editable exchange rate here. This product
                    // has it the other way round — currency is the editable
                    // one, the rate is server-derived — so the pair lives here
                    // rather than currency being duplicated into the strip.
                    FormGridChild(
                      CompactField(
                        label: l10n.salesOrderCurrencyLabel,
                        editable: canEdit,
                        fillWidth: true,
                        enabled: canEdit,
                        child: DropdownButtonFormField<Currency>(
                          key: const Key('sales_order_currency_field'),
                          initialValue: sale.currency,
                          // The Spanish label "MXN — Peso Mexicano" is wider than
                          // a six-column grid cell at some widths; without this
                          // the row overflows instead of ellipsizing.
                          isExpanded: true,
                          isDense: true,
                          // Same reason as the bare picker: a dropdown resolves
                          // its style from the theme (`titleMedium`, 16px), not
                          // from `CompactField`'s `DefaultTextStyle`.
                          style: theme.typeRoles.fieldInput,
                          decoration: _bareField,
                          items: [
                            for (final currency in Currency.values)
                              DropdownMenuItem(
                                value: currency,
                                child: Text(_currencyLabel(l10n, currency)),
                              ),
                          ],
                          onChanged: !canEdit
                              ? null
                              : (currency) {
                                  if (currency != null) {
                                    _update(currency: currency);
                                  }
                                },
                        ),
                      ),
                    ),
                    FormGridChild(
                      CompactField(
                        label: l10n.salesOrderExchangeRateLabel,
                        fillWidth: true,
                        child: Text(sale.exchangeRate),
                      ),
                    ),
                  ],
                  FormGridChild(
                    CompactField(
                      label: l10n.salesOrderRecipientLabel,
                      editable: canEdit,
                      fillWidth: true,
                      enabled: canEdit,
                      // The customer's own name for this tax id, when the
                      // order carries one — the slot the boxed version put
                      // beneath the field.
                      supportingText: sale.recipientName,
                      child: CatalogEntityPicker<TaxpayerRecipientListItem>(
                        key: const Key('sales_order_recipient_field'),
                        label: l10n.salesOrderRecipientLabel,
                        bare: true,
                        displayStringForOption: (r) => r.taxpayerRecipientId,
                        optionsBuilder: (query) async {
                          final result = await ref
                              .read(taxpayerRecipientRepositoryProvider)
                              .list(search: query.isEmpty ? null : query);
                          return result.items;
                        },
                        onSelected: (r) =>
                            _update(recipient: r.taxpayerRecipientId),
                        initialDisplayText: sale.recipient,
                        enabled: canEdit,
                      ),
                    ),
                  ),
                  // FR-016a's one exception: the comment is genuinely typed
                  // into and holds its own full-width run, so its box neither
                  // misleads nor pins another field's height.
                  FormGridChild(
                    ConfirmableTextField(
                      controller: _commentController,
                      enabled: canEdit,
                      fieldKey: const Key('sales_order_comment_field'),
                      decoration: InputDecoration(
                        labelText: l10n.salesOrderCommentLabel,
                      ),
                    ),
                    span: FormGridSpan.full,
                  ),
                ],
              ),
            ],
            // FR-009: outside the disclosed group — a refusal raised by a
            // field the user has since collapsed is still shown.
            if (_error != null) ...[
              SizedBox(height: spacing.sm),
              ErrorBanner(
                error: _error!,
                onDismiss: () => setState(() => _error = null),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// The panel's one always-visible row (spec 037 FR-016b): the three facts
  /// that cannot be typed into — reference, status, date — followed by the
  /// three fields that used to sit in a band of their own, with the disclosure
  /// control on the trailing edge.
  ///
  /// Merging the two bands is what the FR-016 conversion buys: once a field is
  /// a caption over a value rather than an outlined box, it sits beside a fact
  /// without looking like a form stapled underneath one. Collapsed, this row
  /// *is* the panel.
  ///
  /// US4 scenario 3 (spec 029): the outstanding balance stays visible without
  /// leaving the screen — it is the customer bar's now (FR-001/FR-002), and
  /// paid state itself reads off Status.
  Widget _headerRow(
    BuildContext context,
    AppLocalizations l10n,
    AppFormatters fmt,
    Sale sale,
    Customer? customer,
  ) {
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final canEdit = widget.canEdit;
    final canViewPedido = canOpenDocument(
      ref.watch(accessControlProvider),
      DocumentKind.salesOrder,
    );
    // spec 057 R9: "Devolver" on a paid order, absent — not disabled —
    // without Customer Refunds create and read.
    final canRefund = canStartRefund(ref.watch(accessControlProvider), sale);
    // spec 059 FR-016: the order's payments, once it has been confirmed.
    // Absent — not disabled — on a draft or a cancelled order and without
    // Customer Payments read.
    final canSeePayments =
        (sale.status == SaleStatus.completed ||
            sale.status == SaleStatus.paid) &&
        ref
            .watch(accessControlProvider)
            .can(SystemObject.customerPayments, AccessRight.read);
    final writesPending =
        ref.watch(pendingWritesProvider(salesOrderWritesScope)) > 0;

    final detailsToggle = TextButton.icon(
      key: const Key('sales_order_more_details_toggle'),
      onPressed: () => setState(() => _expanded = !_expanded),
      // The control names where it will take you, not where you are.
      label: Text(
        _expanded ? l10n.salesOrderFewerDetails : l10n.salesOrderMoreDetails,
      ),
      icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
      iconAlignment: IconAlignment.end,
    );

    return FactStripRow(
      facts: [
        CompactField(
          label: l10n.salesOrderReferenceLabel,
          child: Text(
            '${sale.serial ?? sale.id}',
            style: theme.typeRoles.recordId,
          ),
        ),
        CompactField(
          label: l10n.salesOrderStatusLabel,
          child: Text(posSaleStatusLabel(l10n, sale.status)),
        ),
        // #453: a date that stands alone is mono, like the reference.
        CompactField(
          label: l10n.salesOrderDateLabel,
          child: TimestampText.inherit(fmt.display.dateTime(sale.date)),
        ),
        CompactField(
          label: l10n.salesOrderDueDateLabel,
          child: TimestampText.inherit(fmt.display.dateTime(sale.dueDate)),
        ),
        // FR-016e: editable, but carries no affordance — the formatted
        // date-time already fills its column at the compact tier, and
        // an icon beside it truncates the value.
        CompactField(
          label: l10n.salesOrderPromiseDateLabel,
          editable: canEdit,
          enabled: canEdit,
          onTap: canEdit ? _pickPromiseDate : null,
          child: Text(fmt.display.dateTime(sale.promiseDate)),
        ),
        ConstrainedBox(
          // The one field here that is typed into rather than read, so
          // it needs a width to type in; the rest size to their content.
          // A *maximum* rather than a fixed width — at the compact tier
          // the row has less than this to give, and a fixed 200 simply
          // overflows the `Wrap` that holds it.
          constraints: const BoxConstraints(maxWidth: 200),
          child: CompactField(
            label: l10n.salesOrderSalespersonLabel,
            editable: canEdit,
            fillWidth: true,
            enabled: canEdit,
            child: CatalogEntityPicker<EmployeeListItem>(
              key: const Key('sales_order_salesperson_field'),
              label: l10n.salesOrderSalespersonLabel,
              bare: true,
              displayStringForOption: (e) => e.fullName,
              optionsBuilder: (query) async {
                final result = await ref
                    .read(employeeRepositoryProvider)
                    .list(
                      search: query.isEmpty ? null : query,
                      salesPerson: true,
                    );
                return result.items;
              },
              onSelected: (e) => _update(salesperson: e.employeeId),
              // spec 036 FR-017: renders an autofilled salesperson's
              // name on load — previously blank regardless of whether
              // one was already set (research.md R7).
              initialDisplayText: customer?.salesperson?.name,
              enabled: canEdit,
            ),
          ),
        ),
      ],
      // spec 044 FR-004: "Ver pedido" sits beside the toggle in the same
      // trailing group, which wraps rather than overflowing when a narrow
      // tier or a large text scale leaves it too little room (the row caps
      // this slot — `FactStripRow`). Absent — not disabled — without
      // sales-orders read.
      trailing: canViewPedido || canSeePayments || canRefund
          ? Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: spacing.sm,
              runSpacing: spacing.xs,
              children: [
                if (canViewPedido)
                  // A click here must not count as a click outside the comment field: on
                  // desktop and web that takes the field's focus, and losing focus
                  // discards its typed text before this can ask about it (FR-009).
                  TextFieldTapRegion(
                    child: OutlinedButton.icon(
                      key: const Key('sales_order_view_pedido_button'),
                      // Held while a write is in flight, so the document
                      // cannot be fetched a moment before the edit it should
                      // show has landed.
                      onPressed: writesPending ? null : _viewPedido,
                      icon: const Icon(Icons.description_outlined),
                      label: Text(l10n.salesOrderViewDocumentAction),
                    ),
                  ),
                if (canSeePayments)
                  TextFieldTapRegion(
                    child: OutlinedButton.icon(
                      key: const Key('sales_order_payments_button'),
                      onPressed: () =>
                          showOrderPaymentsDialog(context, orderId: sale.id),
                      icon: const Icon(Icons.payments_outlined),
                      label: Text(l10n.salesOrderPaymentsButton),
                    ),
                  ),
                if (canRefund)
                  TextFieldTapRegion(
                    child: RefundOrderButton(orderId: sale.id),
                  ),
                detailsToggle,
              ],
            )
          : detailsToggle,
    );
  }
}

/// Strips a Material form field of the box `CompactField` replaces (spec 037
/// FR-016), leaving the control itself — and its behaviour, its key and its
/// type — untouched.
const _bareField = InputDecoration(
  border: InputBorder.none,
  enabledBorder: InputBorder.none,
  focusedBorder: InputBorder.none,
  disabledBorder: InputBorder.none,
  filled: false,
  isDense: true,
  contentPadding: EdgeInsets.zero,
);

String _currencyLabel(AppLocalizations l10n, Currency currency) =>
    switch (currency) {
      Currency.mxn => l10n.currencyMxnLabel,
      Currency.usd => l10n.currencyUsdLabel,
      Currency.eur => l10n.currencyEurLabel,
    };

String _priorityLabel(AppLocalizations l10n, Priority priority) =>
    switch (priority) {
      Priority.low => l10n.salesOrderPriorityLow,
      Priority.normal => l10n.salesOrderPriorityNormal,
      Priority.high => l10n.salesOrderPriorityHigh,
      Priority.critical => l10n.salesOrderPriorityCritical,
    };
