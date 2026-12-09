import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';

part 'supplier_payment.freezed.dart';

/// A supplier payment's state. There is no draft: a payment is active until it
/// is cancelled (spec 082 research R4).
enum SupplierPaymentStatus { active, cancelled }

/// One row of the supplier payments list, and the head of a payment's detail
/// (spec 082 data-model). The identifier shown everywhere is [id]; [serial] is
/// a secondary fact (research R2).
@freezed
abstract class SupplierPaymentSummary with _$SupplierPaymentSummary {
  const SupplierPaymentSummary._();

  const factory SupplierPaymentSummary({
    required int id,

    /// Null on a legacy payment.
    int? facilityId,

    /// Null on a legacy payment.
    int? serial,
    required SupplierPaymentStatus status,
    required int supplierId,

    /// Falls back to `#supplierId` where shown.
    String? supplierName,
    required Decimal amount,

    /// The wire code. An unknown code shows raw (`paymentMethodLabel`).
    required int method,
    required DateTime date,
    String? reference,
    String? comment,

    /// Set exactly when the payment is cash.
    int? cashSessionId,

    /// The sum of the live applications.
    required Decimal applied,

    /// 0 once cancelled, and for a legacy payment.
    required Decimal credit,

    /// Server-joined names (mbe-api#374); null when none, and the screens
    /// then look the facility up.
    String? facilityName,
    String? creatorName,
  }) = _SupplierPaymentSummary;

  /// A payment imported from the previous system: no facility and no serial.
  /// It can't be applied (the server's `legacy` test uses the same nulls).
  bool get isLegacy => facilityId == null && serial == null;

  bool get isCash => cashSessionId != null;

  bool get isCancelled => status == SupplierPaymentStatus.cancelled;
}

/// A page of payments.
typedef SupplierPaymentPage = CatalogPage<SupplierPaymentSummary>;

/// A payment with its applications, in server order (reversed ones included).
@freezed
abstract class SupplierPayment with _$SupplierPayment {
  const SupplierPayment._();

  const factory SupplierPayment({
    required SupplierPaymentSummary head,
    required List<SupplierPaymentApplication> applications,
  }) = _SupplierPayment;

  int get id => head.id;

  /// The live applications: what cancelling would reverse.
  Iterable<SupplierPaymentApplication> get liveApplications =>
      applications.where((a) => !a.reversed);
}

/// Part of one payment assigned to one purchase order. Never deleted: a
/// reversed one stays, marked. The applier is not mapped (research R3).
@freezed
abstract class SupplierPaymentApplication with _$SupplierPaymentApplication {
  const factory SupplierPaymentApplication({
    required int id,
    required int orderId,
    required Decimal amount,
    required DateTime date,
    required bool reversed,
  }) = _SupplierPaymentApplication;
}

/// An application as the order's Pagos section sees it: also names the payment.
@freezed
abstract class OrderPaymentApplication with _$OrderPaymentApplication {
  const factory OrderPaymentApplication({
    required int id,
    required int paymentId,

    /// Null on a legacy payment.
    int? paymentSerial,
    required Decimal amount,
    required DateTime date,
    required bool reversed,
  }) = _OrderPaymentApplication;
}

/// An order's total, applied amount and balance, with its applications
/// (`GET /purchase-orders/{id}/payments`).
@freezed
abstract class PurchaseOrderPayments with _$PurchaseOrderPayments {
  const factory PurchaseOrderPayments({
    required int orderId,
    int? supplierId,

    /// False: the order was confirmed before the cutoff, or there is no
    /// cutoff. It then carries no balance.
    required bool counts,

    /// With tax.
    required Decimal total,
    required Decimal applied,

    /// Null exactly when [counts] is false.
    Decimal? balance,
    required List<OrderPaymentApplication> applications,
  }) = _PurchaseOrderPayments;
}

/// An order that still has a balance, as the supplier balance lists it.
@freezed
abstract class SupplierBalanceOrder with _$SupplierBalanceOrder {
  const factory SupplierBalanceOrder({
    required int orderId,
    required DateTime confirmed,
    required Decimal total,
    required Decimal applied,
    required Decimal balance,
  }) = _SupplierBalanceOrder;
}

/// A payment that still holds credit, as the supplier balance lists it.
@freezed
abstract class BalancePayment with _$BalancePayment {
  const factory BalancePayment({
    required int paymentId,
    required int facilityId,
    required int serial,
    required DateTime date,
    required Decimal amount,
    required Decimal credit,
  }) = _BalancePayment;
}

/// What the company owes one supplier and the credit the supplier holds
/// (`GET /supplier-payments/suppliers/{id}/balance`).
@freezed
abstract class SupplierBalance with _$SupplierBalance {
  const factory SupplierBalance({
    required int supplierId,
    required String supplierName,

    /// Null: no order accepts payments yet, so every payment stays as credit.
    DateTime? cutoff,
    required Decimal owed,
    required Decimal credit,
    required Decimal net,

    /// More than 0.01 left, oldest first. The client doesn't filter them.
    required List<SupplierBalanceOrder> orders,

    /// Credit above 0, oldest first.
    required List<BalancePayment> payments,
  }) = _SupplierBalance;
}

/// The payment methods the record form offers: every SAT method except "No
/// aplica" and "Por definir", neither of which is a way money left the company
/// (spec 082 research R6).
final List<PaymentMethod> supplierPaymentMethods = [
  for (final m in PaymentMethod.values)
    if (m != PaymentMethod.na && m != PaymentMethod.toBeDefined) m,
];
