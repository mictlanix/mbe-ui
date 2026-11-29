import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/sales/data/cash_session_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/cash_session.dart';

/// A supplier's balance: what is owed, the credit held, the open orders and
/// the payments with credit (spec 082 contracts/repository.md). Invalidated
/// by every write for that supplier.
final supplierBalanceProvider = FutureProvider.autoDispose
    .family<SupplierBalance, int>(
      (ref, supplierId) => ref
          .watch(supplierPaymentRepositoryProvider)
          .supplierBalance(supplierId),
    );

/// An order's payments section data. Invalidated by every write that touches
/// the order.
final purchaseOrderPaymentsProvider = FutureProvider.autoDispose
    .family<PurchaseOrderPayments, int>(
      (ref, orderId) =>
          ref.watch(supplierPaymentRepositoryProvider).orderPayments(orderId),
    );

/// The cash session a cash payment belongs to, to learn whether it has ended
/// (research R11). Null when the user can't read sessions (no Read on POS) or
/// the read fails; the screen then still offers "Cancelar pago" and the server
/// refuses with `cash_session.closed` if the session is closed.
final paymentCashSessionProvider = FutureProvider.autoDispose
    .family<CashSession?, int>((ref, cashSessionId) async {
      final access = ref.watch(accessControlProvider);
      if (!access.can(SystemObject.pos, AccessRight.read)) return null;
      // simplified: a failed session read leaves the session unknown and
      // cancel offered; when that binds, show a "session unavailable" hint.
      try {
        return await ref
            .watch(cashSessionRepositoryProvider)
            .get(cashSessionId: cashSessionId);
      } on Object {
        return null;
      }
    });
