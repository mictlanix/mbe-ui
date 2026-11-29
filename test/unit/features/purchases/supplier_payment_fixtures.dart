import 'package:decimal/decimal.dart';

import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';

Decimal dec(String v) => Decimal.parse(v);

/// An active, non-cash payment of 1,000.00 with 400.00 applied.
SupplierPaymentSummary paymentSummary({
  int id = 501,
  int? facilityId = 2,
  int? serial = 17,
  SupplierPaymentStatus status = SupplierPaymentStatus.active,
  int supplierId = 12,
  String? supplierName = 'Ferretera del Norte',
  String amount = '1000.00',
  int method = 3,
  String? reference = 'SPEI-889',
  int? cashSessionId,
  String applied = '400.00',
  String credit = '600.00',
}) => SupplierPaymentSummary(
  id: id,
  facilityId: facilityId,
  serial: serial,
  status: status,
  supplierId: supplierId,
  supplierName: supplierName,
  amount: dec(amount),
  method: method,
  date: DateTime(2026, 11, 20, 10, 30),
  reference: reference,
  cashSessionId: cashSessionId,
  applied: dec(applied),
  credit: dec(credit),
);

SupplierPaymentApplication application({
  int id = 9001,
  int orderId = 11080,
  String amount = '400.00',
  bool reversed = false,
}) => SupplierPaymentApplication(
  id: id,
  orderId: orderId,
  amount: dec(amount),
  date: DateTime(2026, 11, 21, 9),
  reversed: reversed,
);

/// A payment with one live application (400.00) and credit 600.00.
SupplierPayment payment({
  SupplierPaymentSummary? head,
  List<SupplierPaymentApplication>? applications,
}) => SupplierPayment(
  head: head ?? paymentSummary(),
  applications: applications ?? [application()],
);

/// The five legacy payments: no facility and no serial, nothing applied.
SupplierPayment legacyPayment() => payment(
  head: paymentSummary(
    id: 12,
    facilityId: null,
    serial: null,
    applied: '0.00',
    credit: '0.00',
  ),
  applications: const [],
);

/// Cancelled: credit 0 and every application reversed.
SupplierPayment cancelledPayment() => payment(
  head: paymentSummary(
    status: SupplierPaymentStatus.cancelled,
    applied: '0.00',
    credit: '0.00',
  ),
  applications: [application(reversed: true)],
);

/// A cash payment that belongs to cash session 77.
SupplierPayment cashPayment() => payment(
  head: paymentSummary(method: 1, cashSessionId: 77, reference: null),
);

SupplierBalanceOrder balanceOrder({
  int orderId = 11080,
  String total = '1160.00',
  String applied = '0.00',
  String balance = '1160.00',
  int day = 3,
}) => SupplierBalanceOrder(
  orderId: orderId,
  confirmed: DateTime(2026, 11, day),
  total: dec(total),
  applied: dec(applied),
  balance: dec(balance),
);

BalancePayment balancePayment({
  int paymentId = 501,
  String credit = '600.00',
}) => BalancePayment(
  paymentId: paymentId,
  facilityId: 2,
  serial: 17,
  date: DateTime(2026, 11, 20),
  amount: dec('1000.00'),
  credit: dec(credit),
);

/// Two open orders, 1,160.00 and 580.00, and one payment with credit.
SupplierBalance supplierBalance({
  DateTime? cutoff,
  bool withCutoff = true,
  List<SupplierBalanceOrder>? orders,
  List<BalancePayment>? payments,
}) => SupplierBalance(
  supplierId: 12,
  supplierName: 'Ferretera del Norte',
  cutoff: withCutoff ? (cutoff ?? DateTime(2026, 1, 1)) : null,
  owed: dec('1740.00'),
  credit: dec('600.00'),
  net: dec('1140.00'),
  orders:
      orders ??
      [
        balanceOrder(),
        balanceOrder(
          orderId: 11081,
          total: '580.00',
          balance: '580.00',
          day: 5,
        ),
      ],
  payments: payments ?? [balancePayment()],
);

/// An order that counts, with one live application.
PurchaseOrderPayments orderPayments({
  int orderId = 11080,
  bool counts = true,
  String balance = '760.00',
}) => PurchaseOrderPayments(
  orderId: orderId,
  supplierId: 12,
  counts: counts,
  total: dec('1160.00'),
  applied: counts ? dec('400.00') : Decimal.zero,
  balance: counts ? dec(balance) : null,
  applications: counts
      ? [
          OrderPaymentApplication(
            id: 9001,
            paymentId: 501,
            paymentSerial: 17,
            amount: dec('400.00'),
            date: DateTime(2026, 11, 21, 9),
            reversed: false,
          ),
        ]
      : const [],
);
