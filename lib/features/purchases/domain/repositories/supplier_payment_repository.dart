import 'package:decimal/decimal.dart';

import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';

/// One application of a payment to a purchase order, as it is sent.
typedef ApplicationRequest = ({int orderId, Decimal amount});

/// Supplier payments (spec 082), over the generated `SupplierPaymentsApi` and
/// `PurchaseOrdersApi`. Every method throws `AppError` on failure. Every write
/// returns the full payment, with its applications.
///
/// No method takes a facility restriction: reads and applies have none on the
/// server. The one facility a caller names is a new payment's, and only for an
/// administrator with no facility on a non-cash payment.
abstract class SupplierPaymentRepository {
  /// `GET /supplier-payments`. The server orders newest first.
  Future<SupplierPaymentPage> list({
    int? supplierId,
    int? facilityId,
    int? method,
    SupplierPaymentStatus? status,
    DateTime? from,
    DateTime? to,
    required int skip,
    required int limit,
  });

  /// `GET /supplier-payments/{id}`.
  Future<SupplierPayment> get(int id);

  /// `POST /supplier-payments`, with [applications] in one request. A cash
  /// payment ([method] is cash, code 1) passes no [date]: the server dates it
  /// now and refuses a date (422). A null [date] leaves the server default.
  Future<SupplierPayment> create({
    required int supplierId,
    required Decimal amount,
    required int method,
    DateTime? date,
    String? reference,
    String? comment,
    int? facilityId,
    List<ApplicationRequest> applications = const [],
  });

  /// `POST /supplier-payments/{id}/applications`: 1 to 50 distinct orders.
  /// One refusal refuses the whole call.
  Future<SupplierPayment> apply(int id, List<ApplicationRequest> applications);

  /// `POST /supplier-payments/{id}/applications/{applicationId}/reverse`.
  Future<SupplierPayment> reverse(
    int id,
    int applicationId, {
    required String reason,
  });

  /// `POST /supplier-payments/{id}/cancel`. Reverses every live application.
  Future<SupplierPayment> cancel(int id, {required String reason});

  /// `GET /supplier-payments/suppliers/{supplierId}/balance`.
  Future<SupplierBalance> supplierBalance(int supplierId);

  /// `GET /purchase-orders/{orderId}/payments`.
  Future<PurchaseOrderPayments> orderPayments(int orderId);
}
