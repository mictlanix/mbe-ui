import 'package:decimal/decimal.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_account_provider.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_summary_controller.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/supplier_payment_repository.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_detail_controller.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_providers.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_list_controller.dart';
import 'package:mbe_ui/features/sales/presentation/current_session_controller.dart';

part 'supplier_payment_actions.g.dart';

/// The refusals after which what is on screen is stale: someone else already
/// cancelled or reversed, or an order's balance or the payment's credit moved
/// meanwhile (research R16, spec edge cases "concurrent cancel" and "balance
/// changed since the form loaded").
const _staleCodes = {
  api.ErrorCode.supplierPaymentPeriodAlreadyCancelled,
  api.ErrorCode.supplierPaymentPeriodApplicationAlreadyReversed,
  api.ErrorCode.supplierPaymentPeriodCancelled,
  api.ErrorCode.supplierPaymentPeriodAmountExceedsBalance,
  api.ErrorCode.supplierPaymentPeriodAmountsExceedCredit,
  api.ErrorCode.lockPeriodBusy,
};

/// Whether [error] says what is on screen is stale. Keyed on the code, never
/// on the text.
bool isStaleSupplierPaymentRefusal(AppError error) =>
    _staleCodes.contains(error.problem?.code);

/// The stale refusals that mean the work is already done: the payment was
/// cancelled, or the application reversed, elsewhere. Retrying can only
/// repeat them, so their dialog closes and the detail says so (#425).
const _resolvedCodes = {
  api.ErrorCode.supplierPaymentPeriodAlreadyCancelled,
  api.ErrorCode.supplierPaymentPeriodApplicationAlreadyReversed,
  api.ErrorCode.supplierPaymentPeriodCancelled,
};

bool isResolvedSupplierPaymentRefusal(AppError error) =>
    _resolvedCodes.contains(error.problem?.code);

/// Every write on a supplier payment (spec 082 contracts/repository.md,
/// research R16).
///
/// Each method answers the [AppError] the server refused with, or `null` when
/// it went through, rather than throwing: the dialog that asked shows the
/// refusal where the user is looking. On success the payment the server
/// returned goes straight into its detail provider (no extra GET), and the
/// list, the supplier's balance, the Pagos section of every order touched and,
/// for a cash payment, the caller's cash session are invalidated, so every open
/// view shows the new figures (FR-019). A stale refusal reloads the detail and
/// the balances.
///
/// Keep-alive because a write outlives the dialog that started it.
@Riverpod(keepAlive: true)
class SupplierPaymentActions extends _$SupplierPaymentActions {
  @override
  void build() {}

  /// `POST /supplier-payments`. Answers the refusal, or the new payment.
  Future<({AppError? error, SupplierPayment? payment})> create({
    required int supplierId,
    required Decimal amount,
    required int method,
    DateTime? date,
    String? reference,
    String? comment,
    int? facilityId,
    List<ApplicationRequest> applications = const [],
  }) => _run(
    (r) => r.create(
      supplierId: supplierId,
      amount: amount,
      method: method,
      date: date,
      reference: reference,
      comment: comment,
      facilityId: facilityId,
      applications: applications,
    ),
    orders: [for (final a in applications) a.orderId],
    supplierId: supplierId,
  );

  /// `POST /supplier-payments/{id}/applications`.
  Future<AppError?> apply(
    int id,
    List<ApplicationRequest> applications, {
    int? supplierId,
  }) async => (await _run(
    (r) => r.apply(id, applications),
    paymentId: id,
    orders: [for (final a in applications) a.orderId],
    supplierId: supplierId,
  )).error;

  /// `POST /supplier-payments/{id}/applications/{applicationId}/reverse`.
  Future<AppError?> reverse(
    int id,
    int applicationId, {
    required String reason,
  }) async => (await _run(
    (r) => r.reverse(id, applicationId, reason: reason),
    paymentId: id,
  )).error;

  /// `POST /supplier-payments/{id}/cancel`.
  Future<AppError?> cancel(int id, {required String reason}) async =>
      (await _run((r) => r.cancel(id, reason: reason), paymentId: id)).error;

  /// The one write path. [paymentId] is the payment written to (null for a
  /// create), reloaded after a stale refusal. [orders] and [supplierId] are
  /// what the request named; the response's applications add the rest.
  Future<({AppError? error, SupplierPayment? payment})> _run(
    Future<SupplierPayment> Function(SupplierPaymentRepository r) write, {
    int? paymentId,
    List<int> orders = const [],
    int? supplierId,
  }) async {
    final SupplierPayment payment;
    try {
      payment = await write(ref.read(supplierPaymentRepositoryProvider));
    } on AppError catch (error) {
      if (isStaleSupplierPaymentRefusal(error)) {
        _staleRefresh(paymentId, supplierId);
      }
      return (error: error, payment: null);
    }
    final detail = supplierPaymentDetailControllerProvider(payment.id);
    if (ref.exists(detail)) ref.read(detail.notifier).put(payment);
    ref.invalidate(supplierPaymentsListControllerProvider);
    ref.invalidate(supplierBalanceProvider(payment.head.supplierId));
    // The supplier's account may sit under the payment (#474).
    ref.invalidate(payableAccountProvider(payment.head.supplierId));
    ref.invalidate(payablesSummaryControllerProvider);
    final touched = {
      ...orders,
      for (final a in payment.applications) a.orderId,
    };
    for (final orderId in touched) {
      ref.invalidate(purchaseOrderPaymentsProvider(orderId));
    }
    // A cash payment moves the caller's session figures and expected cash.
    if (payment.head.isCash) {
      ref.invalidate(currentSessionControllerProvider);
      ref.invalidate(paymentCashSessionProvider(payment.head.cashSessionId!));
    }
    return (error: null, payment: payment);
  }

  void _staleRefresh(int? paymentId, int? supplierId) {
    if (paymentId != null) {
      final detail = supplierPaymentDetailControllerProvider(paymentId);
      if (ref.exists(detail)) ref.read(detail.notifier).refresh();
    }
    if (supplierId != null) {
      ref.invalidate(supplierBalanceProvider(supplierId));
      ref.invalidate(payableAccountProvider(supplierId));
    } else {
      ref.invalidate(supplierBalanceProvider);
      ref.invalidate(payableAccountProvider);
    }
    ref.invalidate(payablesSummaryControllerProvider);
    ref.invalidate(purchaseOrderPaymentsProvider);
    ref.invalidate(supplierPaymentsListControllerProvider);
  }
}
