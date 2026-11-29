import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';

part 'supplier_payment_detail_controller.g.dart';

/// One payment for its detail screen, keyed by id (spec 082 research R16). A
/// failed load keeps the repository's `AppError` (a missing payment is a
/// `NotFound`).
///
/// Writes go through `SupplierPaymentActions`, which puts the payment the
/// server returned straight into this provider, so no write needs another GET.
@riverpod
class SupplierPaymentDetailController
    extends _$SupplierPaymentDetailController {
  @override
  Future<SupplierPayment> build(int id) =>
      ref.watch(supplierPaymentRepositoryProvider).get(id);

  /// Re-fetches the payment, keeping the current one on screen meanwhile.
  Future<void> refresh() async {
    state = await AsyncValue.guard(
      () => ref.read(supplierPaymentRepositoryProvider).get(id),
    );
  }

  /// Shows [payment], the server's answer to a write.
  void put(SupplierPayment payment) => state = AsyncData(payment);
}
