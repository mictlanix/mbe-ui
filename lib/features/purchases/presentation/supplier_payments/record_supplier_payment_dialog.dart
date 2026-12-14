import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/core/widgets/responsive_form_grid.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/supplier_payment_rules.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/localize_supplier_payment_problem.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/order_applications_block.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_actions.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_providers.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/presentation/current_session_controller.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_session_banner.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';
import 'package:mbe_ui/core/design/design_theme_extensions.dart';

/// The longest reference and note a payment takes (spec 082 FR-006).
const _referenceMaxLength = 50;
const _notesMaxLength = 500;

/// "Registrar pago" (spec 082 FR-006–FR-011, research R6): the supplier,
/// method, amount, date, reference and notes, and, once a supplier is chosen,
/// that supplier's open orders to apply the payment to, all sent in one
/// request. Returns the recorded payment, or `null` when closed.
///
/// [fixedSupplierId] fixes the supplier (read-only) and [prefillOrderId] with
/// [prefillAmount] prefills the amount and that order's application: the order
/// screen's "Registrar pago" (FR-016).
///
/// Reachable only with SupplierPayment (21) create; the callers gate their
/// buttons. Create alone also applies at record time (Clarification Q1).
Future<SupplierPayment?> showRecordSupplierPaymentDialog(
  BuildContext context, {
  int? fixedSupplierId,
  int? prefillOrderId,
  Decimal? prefillAmount,
}) => showResponsiveDialog<SupplierPayment>(
  context,
  builder: (_) => RecordSupplierPaymentDialog(
    fixedSupplierId: fixedSupplierId,
    prefillOrderId: prefillOrderId,
    prefillAmount: prefillAmount,
  ),
);

class RecordSupplierPaymentDialog extends ConsumerStatefulWidget {
  const RecordSupplierPaymentDialog({
    super.key,
    this.fixedSupplierId,
    this.prefillOrderId,
    this.prefillAmount,
  });

  final int? fixedSupplierId;
  final int? prefillOrderId;
  final Decimal? prefillAmount;

  @override
  ConsumerState<RecordSupplierPaymentDialog> createState() =>
      _RecordSupplierPaymentDialogState();
}

class _RecordSupplierPaymentDialogState
    extends ConsumerState<RecordSupplierPaymentDialog> {
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  final _notes = TextEditingController();
  SupplierListItem? _supplier;
  FacilityListItem? _facility;
  int? _method;

  /// Null is "now": the server's default, and the only choice for today.
  DateTime? _date;
  Map<int, String> _typed = {};

  /// The user changed something: leaving asks first.
  bool _touched = false;

  /// The amount was edited: its error shows from then on, not on open.
  bool _amountEdited = false;
  bool _busy = false;
  AppError? _refusal;

  @override
  void initState() {
    super.initState();
    final amount = widget.prefillAmount;
    if (amount != null) _amount.text = amount.toString();
    final order = widget.prefillOrderId;
    if (order != null && amount != null) _typed = {order: amount.toString()};
  }

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    _notes.dispose();
    super.dispose();
  }

  int? get _supplierId => widget.fixedSupplierId ?? _supplier?.supplierId;

  /// A cash payment comes out of the caller's open session and is dated now
  /// (FR-009): the server refuses a date, so none is sent.
  bool get _isCash => _method == PaymentMethod.cash.code;

  Decimal? get _parsedAmount => parseAmount(_amount.text);

  /// An administrator with no facility names one for a non-cash payment; the
  /// server refuses it from anyone else (FR-010).
  bool get _needsFacility {
    final auth = ref.watch(authProvider).value;
    final facilityId = auth is AuthAuthenticated
        ? auth.user.settings?.facilityId
        : null;
    return ref.watch(accessControlProvider).isAdministrator &&
        facilityId == null &&
        _method != PaymentMethod.cash.code;
  }

  void _touch(VoidCallback change) => setState(() {
    _touched = true;
    _refusal = null;
    change();
  });

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: DateTime(2000),
      // A payment is never in the future (FR-006).
      lastDate: today,
    );
    if (picked == null) return;
    // simplified: the date picker has no time of day. Today means "now" (the
    // server's default); an earlier day is sent at noon. When a payment's
    // exact time matters, add a time picker.
    _touch(
      () => _date = picked == today
          ? null
          : DateTime(picked.year, picked.month, picked.day, 12),
    );
  }

  AppError _asError(AppError error, AppLocalizations l10n) {
    // A lost connection leaves the write's outcome unknown (spec 059).
    if (error is NetworkError) {
      return AppError.validation([
        FieldError(
          loc: const [],
          msg: l10n.supplierPaymentUnknownResult,
          type: 'error',
        ),
      ]);
    }
    return localizeSupplierPaymentProblem(error, l10n);
  }

  Future<CurrentSession?> _freshSession() async {
    try {
      return await ref.refresh(currentSessionControllerProvider.future);
    } on Object {
      return null;
    }
  }

  /// The typed applications checked against the orders on offer, which are
  /// only those of a loaded balance that is counting (a cutoff is set).
  ApplicationsCheck _applications(int supplierId, Decimal amount) {
    final balance = ref.read(supplierBalanceProvider(supplierId)).value;
    final offered = balance != null && balance.cutoff != null
        ? balance.orders
        : const <SupplierBalanceOrder>[];
    return validateApplications(typed: _typed, orders: offered, bound: amount);
  }

  /// Registrar is enabled only when the input can be sent (#424): supplier,
  /// method and a valid amount, a facility when one is needed, and no row
  /// above its balance nor a total above the amount. The inline errors name
  /// what is wrong; an empty required field speaks for itself.
  bool _canSubmit({required bool cashBlocked}) {
    final supplierId = _supplierId;
    final amount = _parsedAmount;
    if (_busy || cashBlocked) return false;
    if (supplierId == null || _method == null || amount == null) return false;
    if (_needsFacility && _facility == null) return false;
    return _applications(supplierId, amount).isValid;
  }

  Future<void> _submit() async {
    if (_busy) return;
    final supplierId = _supplierId;
    final method = _method;
    final amount = _parsedAmount;
    if (supplierId == null || method == null || amount == null) return;
    if (_needsFacility && _facility == null) return;

    // A cash payment needs the caller's session open today; re-read it right
    // before posting, as the refunds do, so a stale one is caught (spec 047).
    if (_isCash) {
      final fresh = await _freshSession();
      if (!mounted || fresh == null || !fresh.isValid) return;
    }

    final check = _applications(supplierId, amount);
    if (!check.isValid) return;

    setState(() {
      _busy = true;
      _refusal = null;
    });
    final navigator = Navigator.of(context);
    final result = await ref
        .read(supplierPaymentActionsProvider.notifier)
        .create(
          supplierId: supplierId,
          amount: amount,
          method: method,
          date: _isCash ? null : _date,
          reference: _reference.text,
          comment: _notes.text,
          facilityId: _needsFacility ? _facility?.facilityId : null,
          applications: [
            for (final e in check.amounts.entries)
              (orderId: e.key, amount: e.value),
          ],
        );
    if (!mounted) return;
    final error = result.error;
    if (error != null) {
      setState(() {
        _busy = false;
        _refusal = error;
      });
      return;
    }
    navigator.pop(result.payment);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final supplierId = _supplierId;
    final needsFacility = _needsFacility;
    final amountInvalid = _amountEdited && _parsedAmount == null;
    final refusal = _refusal;
    // Only a cash payment needs the caller's session.
    final current = _isCash
        ? ref.watch(currentSessionControllerProvider)
        : null;
    final session = current?.value;
    final cashBlocked = _isCash && !(session?.isValid ?? false);

    return ResponsiveDialog(
      key: const Key('record_supplier_payment_dialog'),
      title: l10n.supplierPaymentRecordTitle,
      maxWidth: 820,
      dismissible: !_busy,
      hasUnsavedChanges: () => _touched,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          ResponsiveFormGrid(
            maxColumns: 2,
            spacing: spacing.fieldGapHorizontal,
            children: [
              FormGridChild(_supplierField(l10n, supplierId)),
              FormGridChild(
                DropdownButtonFormField<int>(
                  key: const Key('sp_record_method'),
                  style: Theme.of(context).dropdownValue,
                  initialValue: _method,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.supplierPaymentFieldMethod,
                  ),
                  items: [
                    for (final m in supplierPaymentMethods)
                      DropdownMenuItem<int>(
                        value: m.code,
                        child: Text(paymentMethodLabel(l10n, m.code)),
                      ),
                  ],
                  onChanged: _busy ? null : (m) => _touch(() => _method = m),
                ),
              ),
              FormGridChild(
                TextField(
                  key: const Key('sp_record_amount'),
                  controller: _amount,
                  enabled: !_busy,
                  textAlign: TextAlign.end,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.supplierPaymentFieldAmount,
                    errorText: amountInvalid
                        ? l10n.supplierPaymentAmountInvalid
                        : null,
                  ),
                  onChanged: (_) => _touch(() => _amountEdited = true),
                ),
              ),
              // A cash payment is dated now: no date to pick (FR-009).
              if (!_isCash)
                FormGridChild(
                  InkWell(
                    key: const Key('sp_record_date'),
                    onTap: _busy ? null : _pickDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.supplierPaymentFieldDate,
                        enabled: !_busy,
                        suffixIcon: const Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(fmt.display.date(_date ?? DateTime.now())),
                    ),
                  ),
                ),
              FormGridChild(
                TextField(
                  key: const Key('sp_record_reference'),
                  controller: _reference,
                  enabled: !_busy,
                  maxLength: _referenceMaxLength,
                  decoration: InputDecoration(
                    labelText: l10n.supplierPaymentFieldReference,
                  ),
                  onChanged: (_) => _touch(() {}),
                ),
              ),
              if (needsFacility)
                FormGridChild(
                  CatalogEntityPicker<FacilityListItem>(
                    key: const Key('sp_record_facility'),
                    label: l10n.supplierPaymentFieldFacility,
                    enabled: !_busy,
                    displayStringForOption: (f) => f.name,
                    optionsBuilder: (search) async {
                      final result = await ref
                          .read(facilityRepositoryProvider)
                          .list(search: search.isEmpty ? null : search);
                      return result.items;
                    },
                    onSelected: (f) => _touch(() => _facility = f),
                    initialDisplayText: _facility?.name,
                  ),
                ),
              FormGridChild(
                TextField(
                  key: const Key('sp_record_notes'),
                  controller: _notes,
                  enabled: !_busy,
                  minLines: 2,
                  maxLines: 4,
                  maxLength: _notesMaxLength,
                  decoration: InputDecoration(
                    labelText: l10n.supplierPaymentFieldNotes,
                  ),
                  onChanged: (_) => _touch(() {}),
                ),
                span: FormGridSpan.full,
              ),
            ],
          ),
          if (_isCash && session != null) _cashNotice(l10n, session),
          if (supplierId != null) _balanceBlock(l10n, supplierId),
          if (refusal != null)
            ErrorBanner(
              key: const Key('sp_record_refusal'),
              error: _asError(refusal, l10n),
            ),
        ],
      ),
      secondaryAction: ResponsiveDialogAction(
        label: l10n.cancelButton,
        onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
      ),
      primaryAction: ResponsiveDialogAction(
        key: const Key('sp_record_submit'),
        label: l10n.supplierPaymentRecordSubmit,
        busy: _busy,
        // Disabled while the input can't be sent (#424). A cash payment with
        // no valid session is state, not a right (§IV); its notice says why.
        onPressed: _canSubmit(cashBlocked: cashBlocked) ? _submit : null,
      ),
    );
  }

  /// Where a cash payment comes from, or why it can't be made yet.
  Widget _cashNotice(AppLocalizations l10n, CurrentSession session) {
    if (session.isValid) {
      return InfoBanner(
        key: const Key('sp_record_cash_banner'),
        message: l10n.supplierPaymentCashValid(
          '${session.session!.cashSessionId}',
        ),
      );
    }
    return VoucherSessionBanner(
      kind: session.state == SessionState.stale
          ? VoucherSessionBannerKind.stale
          : VoucherSessionBannerKind.noSession,
      sessionId: session.session?.cashSessionId,
      purpose: VoucherSessionPurpose.supplierPayment,
    );
  }

  /// The supplier: a picker, or read-only when the order fixed it. Changing it
  /// clears the typed applications, which belong to the previous supplier's
  /// orders (edge case).
  Widget _supplierField(AppLocalizations l10n, int? supplierId) {
    final fixed = widget.fixedSupplierId;
    if (fixed != null) {
      final name = ref.watch(supplierBalanceProvider(fixed)).value;
      return InputDecorator(
        key: const Key('sp_record_supplier'),
        decoration: InputDecoration(
          labelText: l10n.supplierPaymentFieldSupplier,
          enabled: false,
        ),
        child: Text(
          name?.supplierName ?? entityRef(l10n, EntityKind.supplier, fixed),
        ),
      );
    }
    final supplier = _supplier;
    return CatalogEntityPicker<SupplierListItem>(
      key: const Key('sp_record_supplier'),
      label: l10n.supplierPaymentFieldSupplier,
      enabled: !_busy,
      displayStringForOption: (s) => '${s.code} — ${s.name}',
      optionsBuilder: (search) async {
        final result = await ref
            .read(supplierRepositoryProvider)
            .list(search: search.isEmpty ? null : search);
        return result.items;
      },
      onSelected: (s) => _touch(() {
        _supplier = s;
        _typed = {};
      }),
      initialDisplayText: supplier == null
          ? null
          : '${supplier.code} — ${supplier.name}',
    );
  }

  /// The supplier's owed / credit / net, then the orders to apply to (or why
  /// there are none).
  Widget _balanceBlock(AppLocalizations l10n, int supplierId) {
    final fmt = ref.watch(formattersProvider);
    final spacing = Theme.of(context).spacing;
    final balance = ref.watch(supplierBalanceProvider(supplierId));
    return balance.when(
      loading: () => const Center(
        key: Key('sp_record_balance_loading'),
        child: CircularProgressIndicator(),
      ),
      error: (error, _) => ErrorBanner(
        key: const Key('sp_record_balance_error'),
        error: error is AppError ? error : const AppError.server(),
      ),
      data: (b) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          FactStripRow(
            key: const Key('sp_record_balance'),
            facts: [
              CompactField(
                label: l10n.supplierPaymentBalanceOwed,
                child: Text(fmt.display.currency(b.owed.toString())),
              ),
              CompactField(
                label: l10n.supplierPaymentBalanceCredit,
                child: Text(fmt.display.currency(b.credit.toString())),
              ),
              CompactField(
                label: l10n.supplierPaymentBalanceNet,
                child: Text(fmt.display.currency(b.net.toString())),
              ),
            ],
            trailing: const SizedBox.shrink(),
          ),
          if (b.cutoff == null)
            InfoBanner(
              key: const Key('sp_record_cutoff_banner'),
              message: l10n.supplierPaymentCutoffNotSet,
            )
          else if (b.orders.isEmpty)
            InfoBanner(
              key: const Key('sp_record_no_orders'),
              message: l10n.supplierPaymentNoOpenOrders,
            )
          else
            OrderApplicationsBlock(
              orders: b.orders,
              typed: _typed,
              onTypedChanged: (t) => _touch(() => _typed = t),
              bound: _parsedAmount,
              boundIsCredit: false,
              keyPrefix: 'sp_',
              enabled: !_busy,
            ),
        ],
      ),
    );
  }
}
