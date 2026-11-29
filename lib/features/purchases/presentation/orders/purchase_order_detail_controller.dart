import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/features/purchases/data/purchase_order_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/purchase_order.dart';

part 'purchase_order_detail_controller.g.dart';

/// One order for its detail screen, keyed by id (spec 080 research R11). A
/// failed load keeps the repository's `AppError` (a missing order is a
/// `NotFound`).
///
/// The order's receipts come with every load (mictlanix/mbe-api#355); the
/// supplier mismatches only with the write that raised them, so a reload
/// drops them.
///
/// Writes go through `PurchaseOrderActions`, which puts the order the server
/// returned straight into this provider.
@riverpod
class PurchaseOrderDetailController extends _$PurchaseOrderDetailController {
  @override
  Future<PurchaseOrder> build(int id) =>
      ref.watch(purchaseOrderRepositoryProvider).get(id);

  /// Re-fetches the order, keeping the current one on screen meanwhile.
  Future<void> refresh() async {
    state = await AsyncValue.guard(
      () => ref.read(purchaseOrderRepositoryProvider).get(id),
    );
  }

  /// Shows [order], the server's answer to a write.
  void put(PurchaseOrder order) => state = AsyncData(order);
}
