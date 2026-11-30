import 'package:decimal/decimal.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_account_provider.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_summary_controller.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_actions.dart';

part 'payables_actions.g.dart';

/// The writes of the payables screens (spec 084 FR-012, FR-014, research R11):
/// applying a supplier payment's credit to an open purchase order.
///
/// The write itself is spec 082's [SupplierPaymentActions.apply], so the
/// payment, its detail, the Pagos a proveedores list, the supplier's balance
/// and the order's own Pagos section refresh exactly as they do there, and a
/// stale refusal reloads them. This adds the two views this feature owns: the
/// supplier's account and the summary, whose totals, buckets and rows all
/// move.
///
/// Keep-alive: a write outlives the dialog that started it, so the provider
/// must not dispose between the request and its refresh.
@Riverpod(keepAlive: true)
class PayablesActions extends _$PayablesActions {
  @override
  void build() {}

  /// Applies [amount] of payment [paymentId] to purchase order [orderId] of
  /// supplier [supplierId]. Returns the refusal, or null when it went through.
  ///
  /// The two views are invalidated either way: a refusal means the screen was
  /// out of date (an order settled, a payment used up elsewhere), and the
  /// fresh read is what the user needs next (US3 #5).
  Future<AppError?> apply({
    required int paymentId,
    required int orderId,
    required int supplierId,
    required Decimal amount,
  }) async {
    final refusal = await ref
        .read(supplierPaymentActionsProvider.notifier)
        .apply(paymentId, [
          (orderId: orderId, amount: amount),
        ], supplierId: supplierId);
    ref.invalidate(payableAccountProvider(supplierId));
    // Every filter and page: the figures of any of them may have moved.
    ref.invalidate(payablesSummaryControllerProvider);
    return refusal;
  }
}
