import 'package:decimal/decimal.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';

/// Anything at or below this is treated as paid (spec 082 edge case: order
/// totals and rounding).
final _cent = Decimal.parse('0.01');

/// What the user may do with supplier payments (spec 082 data-model "Action
/// availability"). Pure: it needs the payment (where there is one), its cash
/// session state, and the user's rights.
///
/// A missing right means the control is absent, never disabled (§IV). The one
/// state-based disabled control, Registrar on a cash method without a valid
/// session, lives in the record dialog.
///
/// System objects: SupplierPayment = 21, PurchaseOrder (PurchasesOrders) = 20,
/// POS = 44 (reads a cash session).
class SupplierPaymentAvailability {
  const SupplierPaymentAvailability({
    required this.access,
    this.payment,
    this.sessionClosed,
  });

  final AccessControlService access;

  /// The payment on screen; null where there is none (the list, the order).
  final SupplierPaymentSummary? payment;

  /// Whether a cash payment's session has ended. Null when it is not known:
  /// no Read on POS, or the read failed. Then cancel is still offered and the
  /// server refuses (`cash_session.closed`, research R11).
  final bool? sessionClosed;

  bool _can(SystemObject object, AccessRight right) =>
      access.can(object, right);

  bool get canRead => _can(SystemObject.supplierPayment, AccessRight.read);

  /// Registrar pago, and its orders block (Clarification Q1: Create alone is
  /// enough to apply at record time).
  bool get canRecord => _can(SystemObject.supplierPayment, AccessRight.create);

  bool get _active =>
      payment != null && payment!.status == SupplierPaymentStatus.active;

  /// Aplicar: Update, an active payment that isn't legacy, with credit left.
  bool get canApply =>
      _can(SystemObject.supplierPayment, AccessRight.update) &&
      _active &&
      !payment!.isLegacy &&
      payment!.credit > _cent;

  /// ↶ on one application row: Delete, a live application, an active payment.
  bool canReverse(SupplierPaymentApplication application) =>
      _can(SystemObject.supplierPayment, AccessRight.delete) &&
      _active &&
      !application.reversed;

  /// Whether the applications table has an action column at all.
  bool get hasRowActions =>
      _can(SystemObject.supplierPayment, AccessRight.delete) && _active;

  /// Cancelar pago: Delete and an active payment. A cash payment whose session
  /// is closed can't be cancelled.
  bool get canCancel =>
      _can(SystemObject.supplierPayment, AccessRight.delete) &&
      _active &&
      !showSessionClosedNote;

  /// The note that replaces Cancelar pago on a cash payment whose session has
  /// ended.
  bool get showSessionClosedNote =>
      _active && payment!.isCash && sessionClosed == true;

  /// The cash session link: a cash payment, and Read on POS.
  bool get canOpenSession =>
      payment != null &&
      payment!.isCash &&
      _can(SystemObject.pos, AccessRight.read);

  /// Whether the cash session can be read, to learn if it is closed.
  bool get canReadSession => _can(SystemObject.pos, AccessRight.read);

  /// An order link, rather than plain text.
  bool get canOpenOrder => _can(SystemObject.purchasesOrders, AccessRight.read);

  /// The Pagos section on a confirmed order.
  bool get canSeeOrderSection => canRead;

  /// Registrar pago from the order: Create, an order that counts with a
  /// balance.
  bool canRecordFromOrder(PurchaseOrderPayments order) =>
      canRecord && order.counts && (order.balance ?? Decimal.zero) > _cent;

  /// Aplicar saldo a favor on the order: Update, an order that counts with a
  /// balance, and the supplier holds a payment with credit.
  bool canApplyCreditToOrder(
    PurchaseOrderPayments order, {
    required bool supplierHasCredit,
  }) =>
      _can(SystemObject.supplierPayment, AccessRight.update) &&
      order.counts &&
      (order.balance ?? Decimal.zero) > _cent &&
      supplierHasCredit;

  /// "Ver pagos" on a supplier's record.
  bool get canViewFromSupplier => canRead;
}
