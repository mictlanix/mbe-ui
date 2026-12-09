import 'package:built_collection/built_collection.dart';
import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:one_of/any_of.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/supplier_payment_repository.dart';

final supplierPaymentRepositoryProvider = Provider<SupplierPaymentRepository>(
  (ref) => SupplierPaymentRepositoryImpl(ref.watch(dioProvider)),
);

/// `SupplierPaymentRepository` backed by the generated `SupplierPaymentsApi`
/// and `PurchaseOrdersApi` (spec 082 contracts/repository.md).
class SupplierPaymentRepositoryImpl implements SupplierPaymentRepository {
  SupplierPaymentRepositoryImpl(Dio dio)
    : _api = api.SupplierPaymentsApi(dio, appSerializers),
      _orders = api.PurchaseOrdersApi(dio, appSerializers);

  final api.SupplierPaymentsApi _api;
  final api.PurchaseOrdersApi _orders;

  @override
  Future<SupplierPaymentPage> list({
    int? supplierId,
    int? facilityId,
    int? method,
    SupplierPaymentStatus? status,
    DateTime? from,
    DateTime? to,
    required int skip,
    required int limit,
  }) async {
    try {
      final result = (await _api.listSupplierPaymentsApiV1SupplierPaymentsGet(
        supplier: supplierId,
        facility: facilityId,
        method: method,
        status: status == null ? null : _statusToApi(status),
        from: from?.toDate(),
        to: to?.toDate(),
        skip: skip,
        limit: limit,
      )).data;
      if (result == null) throw const AppError.server();
      return SupplierPaymentPage(
        items: result.items.map(_summary).toList(),
        total: result.total,
        pageIndex: skip ~/ limit,
        pageSize: limit,
      );
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<SupplierPayment> get(int id) => _payment(
    () =>
        _api.getSupplierPaymentApiV1SupplierPaymentsPaymentIdGet(paymentId: id),
  );

  @override
  Future<SupplierPayment> create({
    required int supplierId,
    required Decimal amount,
    required int method,
    DateTime? date,
    String? reference,
    String? comment,
    int? facilityId,
    List<ApplicationRequest> applications = const [],
  }) => _payment(
    () => _api.createSupplierPaymentApiV1SupplierPaymentsPost(
      supplierPaymentCreate: api.SupplierPaymentCreate((b) {
        b.supplier = supplierId;
        _setAmount1(b.amount, amount);
        b.method = _methodToApi(method);
        b.date = date;
        b.reference = _blankToNull(reference);
        b.comment = _blankToNull(comment);
        b.facility = facilityId;
        if (applications.isNotEmpty) {
          b.applications = ListBuilder<api.ApplicationItem>(
            applications.map(_item),
          );
        }
      }),
    ),
  );

  @override
  Future<SupplierPayment> apply(
    int id,
    List<ApplicationRequest> applications,
  ) => _payment(
    () =>
        _api.applySupplierPaymentApiV1SupplierPaymentsPaymentIdApplicationsPost(
          paymentId: id,
          applicationsCreate: api.ApplicationsCreate(
            (b) => b.applications = ListBuilder<api.ApplicationItem>(
              applications.map(_item),
            ),
          ),
        ),
  );

  @override
  Future<SupplierPayment> reverse(
    int id,
    int applicationId, {
    required String reason,
  }) => _payment(
    () => _api
        .reverseSupplierPaymentApplicationApiV1SupplierPaymentsPaymentIdApplicationsApplicationIdReversePost(
          paymentId: id,
          applicationId: applicationId,
          reversalRequest: api.ReversalRequest((b) => b.reason = reason.trim()),
        ),
  );

  @override
  Future<SupplierPayment> cancel(int id, {required String reason}) => _payment(
    () => _api.cancelSupplierPaymentApiV1SupplierPaymentsPaymentIdCancelPost(
      paymentId: id,
      reversalRequest: api.ReversalRequest((b) => b.reason = reason.trim()),
    ),
  );

  @override
  Future<SupplierBalance> supplierBalance(int supplierId) async {
    try {
      final result =
          (await _api
                  .getSupplierBalanceApiV1SupplierPaymentsSuppliersSupplierIdBalanceGet(
                    supplierId: supplierId,
                  ))
              .data;
      if (result == null) throw const AppError.server();
      return _balance(result);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<PurchaseOrderPayments> orderPayments(int orderId) async {
    try {
      final result =
          (await _orders
                  .getPurchaseOrderPaymentsApiV1PurchaseOrdersOrderIdPaymentsGet(
                    orderId: orderId,
                  ))
              .data;
      if (result == null) throw const AppError.server();
      return _orderPayments(result);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  Future<SupplierPayment> _payment(
    Future<Response<api.SupplierPaymentResponse>> Function() call,
  ) async {
    try {
      final result = (await call()).data;
      if (result == null) throw const AppError.server();
      return _toPayment(result);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }
}

/// The wire carries amounts as decimal strings (`anyOf: [string, num]`): the
/// String arm, key `0`. Copied from `expense_voucher_repository_impl.dart`,
/// as spec 081 copied its own; each body has its own wrapper type.
void _setAmount1(api.Amount1Builder builder, Decimal value) {
  builder.anyOf = AnyOf2<String, num>(values: {0: value.toString()});
}

api.ApplicationItem _item(ApplicationRequest a) => api.ApplicationItem((b) {
  b.purchaseOrder = a.orderId;
  _setAmount1(b.amount, a.amount);
});

/// The generated `api.PaymentMethod`'s members are named after their wire
/// numbers (`number1`, `number28`, ...), as in `customer_payment_repository_
/// impl.dart`.
api.PaymentMethod _methodToApi(int code) =>
    api.PaymentMethod.valueOf('number$code');

api.PaymentStatus _statusToApi(SupplierPaymentStatus status) =>
    switch (status) {
      SupplierPaymentStatus.active => api.PaymentStatus.completed,
      SupplierPaymentStatus.cancelled => api.PaymentStatus.cancelled,
    };

/// An unknown wire value is a mapping error, never a guess.
SupplierPaymentStatus _status(api.PaymentStatus status) {
  if (status == api.PaymentStatus.completed) {
    return SupplierPaymentStatus.active;
  }
  if (status == api.PaymentStatus.cancelled) {
    return SupplierPaymentStatus.cancelled;
  }
  throw AppError.server(
    message: 'Unexpected supplier payment status: ${status.name}',
  );
}

/// A blank reference or note goes as null, which leaves the field unset.
String? _blankToNull(String? value) {
  final trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

/// An unparseable decimal string is a mapping error.
Decimal _decimal(String value) {
  final parsed = Decimal.tryParse(value);
  if (parsed == null) {
    throw AppError.server(message: 'Unexpected decimal value: $value');
  }
  return parsed;
}

SupplierPaymentSummary _summary(api.SupplierPaymentSummary s) =>
    SupplierPaymentSummary(
      id: s.supplierPaymentId,
      facilityId: s.facility,
      serial: s.serial,
      status: _status(s.status),
      supplierId: s.supplier,
      supplierName: s.supplierName,
      amount: _decimal(s.amount),
      method: s.method,
      date: s.date,
      reference: _blankToNull(s.reference),
      comment: _blankToNull(s.comment),
      cashSessionId: s.cashSession,
      applied: _decimal(s.applied),
      credit: _decimal(s.credit),
      facilityName: s.facilityName,
      creatorName: s.creatorName,
    );

SupplierPayment _toPayment(api.SupplierPaymentResponse r) => SupplierPayment(
  head: SupplierPaymentSummary(
    id: r.supplierPaymentId,
    facilityId: r.facility,
    serial: r.serial,
    status: _status(r.status),
    supplierId: r.supplier,
    supplierName: r.supplierName,
    amount: _decimal(r.amount),
    method: r.method,
    date: r.date,
    reference: _blankToNull(r.reference),
    comment: _blankToNull(r.comment),
    cashSessionId: r.cashSession,
    applied: _decimal(r.applied),
    credit: _decimal(r.credit),
    facilityName: r.facilityName,
    creatorName: r.creatorName,
  ),
  applications: [
    for (final a in r.applications ?? BuiltList<api.Application>())
      SupplierPaymentApplication(
        id: a.purchaseOrderPaymentId,
        orderId: a.purchaseOrder,
        amount: _decimal(a.amount),
        date: a.date,
        reversed: a.cancelled,
      ),
  ],
);

SupplierBalance _balance(api.SupplierBalance b) => SupplierBalance(
  supplierId: b.supplier,
  supplierName: b.supplierName,
  cutoff: b.cutoff,
  owed: _decimal(b.owed),
  credit: _decimal(b.credit),
  net: _decimal(b.net),
  orders: [
    for (final o in b.orders ?? BuiltList<api.SupplierBalanceOrder>())
      SupplierBalanceOrder(
        orderId: o.purchaseOrderId,
        confirmed: o.confirmed,
        total: _decimal(o.total),
        applied: _decimal(o.applied),
        balance: _decimal(o.balance),
      ),
  ],
  payments: [
    for (final p in b.payments ?? BuiltList<api.SupplierBalancePayment>())
      BalancePayment(
        paymentId: p.supplierPaymentId,
        facilityId: p.facility,
        serial: p.serial,
        date: p.date,
        amount: _decimal(p.amount),
        credit: _decimal(p.credit),
      ),
  ],
);

PurchaseOrderPayments _orderPayments(api.PurchaseOrderBalance b) =>
    PurchaseOrderPayments(
      orderId: b.purchaseOrderId,
      supplierId: b.supplier,
      counts: b.counts,
      total: _decimal(b.total),
      applied: _decimal(b.applied),
      balance: b.balance == null ? null : _decimal(b.balance!),
      applications: [
        for (final a
            in b.applications ?? BuiltList<api.PurchaseOrderApplication>())
          OrderPaymentApplication(
            id: a.purchaseOrderPaymentId,
            paymentId: a.supplierPayment,
            paymentSerial: a.serial,
            amount: _decimal(a.amount),
            date: a.date,
            reversed: a.cancelled,
          ),
      ],
    );

AppError _toAppError(DioException error) {
  final mapped = error.error;
  return mapped is AppError ? mapped : mapDioException(error);
}
