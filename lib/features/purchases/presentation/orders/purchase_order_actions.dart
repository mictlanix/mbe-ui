import 'package:decimal/decimal.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/inventory/presentation/receipts/inventory_receipts_list_controller.dart';
import 'package:mbe_ui/features/purchases/data/purchase_order_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/purchase_order.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/purchase_order_repository.dart';
import 'package:mbe_ui/features/purchases/presentation/orders/purchase_order_detail_controller.dart';
import 'package:mbe_ui/features/purchases/presentation/orders/purchase_orders_list_controller.dart';
import 'package:mbe_ui/features/purchases/presentation/requests/purchase_request_detail_controller.dart';
import 'package:mbe_ui/features/purchases/presentation/requests/purchase_requests_list_controller.dart';
import 'package:mbe_ui/features/purchases/presentation/to_purchase/to_purchase_controller.dart';

part 'purchase_order_actions.g.dart';

/// What `create` and `createFromGroup` answer: the refusal, or the new
/// order's id to navigate to, how many lines it holds (counted on the
/// server's answer) and the request lines left out, with why (FR-018).
typedef PurchaseOrderOpened = ({
  AppError? error,
  int? id,
  int lines,
  List<SkippedRequestLine> skipped,
});

/// What `addRequestLines` answers: the refusal, or how many lines were added
/// and the ones left out, with why (FR-018).
typedef PurchaseOrderLinesAdded = ({
  AppError? error,
  int added,
  List<SkippedRequestLine> skipped,
});

/// The refusals after which the order on screen is stale: someone else
/// confirmed, cancelled or is writing it meanwhile (research R17, spec edge
/// case: concurrent confirm).
const _staleCodes = {
  api.ErrorCode.purchaseOrderPeriodAlreadyCancelled,
  api.ErrorCode.purchaseOrderPeriodConfirmedCannotCancel,
  api.ErrorCode.purchaseOrderPeriodNotConfirmed,
  api.ErrorCode.documentPeriodNotEditable,
  api.ErrorCode.lockPeriodBusy,
};

/// Whether [error] says the order on screen is stale. Keyed on the code,
/// never on the text.
bool isStaleOrderRefusal(AppError error) =>
    _staleCodes.contains(error.problem?.code);

/// Every write on a purchase order (spec 080 contracts/repository.md,
/// research R17).
///
/// Each method answers the [AppError] the server refused with, or `null`
/// when it went through, rather than throwing: the dialog or screen that
/// asked shows the refusal where the user is looking. On success the
/// returned order is put into its detail provider (when one is alive), and
/// the orders list, Por comprar and the purchase requests are invalidated:
/// every write may change a row's lines, total or status, which request
/// lines are pending (FR-009), and the order a request line shows. A stale
/// refusal re-fetches the detail and invalidates the same views.
///
/// Keep-alive because a write outlives the dialog that started it.
@Riverpod(keepAlive: true)
class PurchaseOrderActions extends _$PurchaseOrderActions {
  @override
  void build() {}

  /// `POST /purchase-orders`: a new draft.
  Future<PurchaseOrderOpened> create({
    required int supplierId,
    DateTime? estimatedReceiptDate,
    String? comment,
  }) async {
    final (:error, :order) = await _run(
      null,
      (r) => r.create(
        supplierId: supplierId,
        estimatedReceiptDate: estimatedReceiptDate,
        comment: comment,
      ),
    );
    return _opened(error, order);
  }

  /// `POST /purchase-orders/to-purchase`: a draft holding a Por comprar
  /// group's pending lines, or only [requestLineIds] of them (mbe-api#382).
  Future<PurchaseOrderOpened> createFromGroup({
    required int supplierId,
    required int facilityId,
    List<int>? requestLineIds,
  }) async {
    final (:error, :order) = await _run(
      null,
      (r) => r.createFromGroup(
        supplierId: supplierId,
        facilityId: facilityId,
        requestLineIds: requestLineIds,
      ),
    );
    // The group shown is stale: its lines went onto another order meanwhile.
    final code = error?.problem?.code;
    if (code == api.ErrorCode.purchaseOrderPeriodNothingPending ||
        code == api.ErrorCode.purchaseOrderPeriodLinesNotInGroup) {
      ref.invalidate(toPurchaseControllerProvider);
    }
    return _opened(error, order);
  }

  PurchaseOrderOpened _opened(AppError? error, PurchaseOrder? order) => (
    error: error,
    id: order?.id,
    lines: order?.lines.length ?? 0,
    skipped: order?.skipped ?? const <SkippedRequestLine>[],
  );

  /// `PUT /purchase-orders/{id}`. See [PurchaseOrderRepository.updateHeader].
  Future<AppError?> updateHeader(
    int id, {
    int? supplierId,
    DateTime? estimatedReceiptDate,
    bool clearDate = false,
    String? comment,
    bool clearComment = false,
  }) async => (await _run(
    id,
    (r) => r.updateHeader(
      id,
      supplierId: supplierId,
      estimatedReceiptDate: estimatedReceiptDate,
      clearDate: clearDate,
      comment: comment,
      clearComment: clearComment,
    ),
  )).error;

  /// `POST /purchase-orders/{id}/lines`.
  Future<AppError?> addLine(
    int id, {
    required int productId,
    required Decimal quantity,
  }) async => (await _run(
    id,
    (r) => r.addLine(id, productId: productId, quantity: quantity),
  )).error;

  /// `PUT /purchase-orders/{id}/lines/{lineId}`.
  Future<AppError?> updateLine(
    int id,
    int lineId, {
    Decimal? quantity,
    int? warehouseId,
    Decimal? price,
    Decimal? taxRate,
  }) async => (await _run(
    id,
    (r) => r.updateLine(
      id,
      lineId,
      quantity: quantity,
      warehouseId: warehouseId,
      price: price,
      taxRate: taxRate,
    ),
  )).error;

  /// `DELETE /purchase-orders/{id}/lines/{lineId}`.
  Future<AppError?> removeLine(int id, int lineId) async =>
      (await _run(id, (r) => r.removeLine(id, lineId))).error;

  /// `POST /purchase-orders/{id}/request-lines`. The lines added are the line
  /// count after minus the one on screen before (research R9); with no order
  /// on screen, every line counts as added.
  Future<PurchaseOrderLinesAdded> addRequestLines(
    int id, {
    required int requestId,
  }) async {
    final detail = purchaseOrderDetailControllerProvider(id);
    final before = ref.exists(detail)
        ? ref.read(detail).value?.lines.length ?? 0
        : 0;
    final (:error, :order) = await _run(
      id,
      (r) => r.addRequestLines(id, requestId: requestId),
    );
    if (order == null) {
      return (error: error, added: 0, skipped: const <SkippedRequestLine>[]);
    }
    return (
      error: null,
      added: order.lines.length - before,
      skipped: order.skipped,
    );
  }

  /// `POST /purchase-orders/{id}/confirm`. Confirming creates warehouse
  /// receipts, so their list is reloaded.
  Future<AppError?> confirm(int id) async {
    final error = (await _run(id, (r) => r.confirm(id))).error;
    if (error == null) ref.invalidate(inventoryReceiptsListControllerProvider);
    return error;
  }

  /// `POST /purchase-orders/{id}/cancel`.
  Future<AppError?> cancel(int id) async =>
      (await _run(id, (r) => r.cancel(id))).error;

  /// The one write path. [id] is the order written to (`null` for the
  /// creates), refreshed after a stale refusal.
  Future<({AppError? error, PurchaseOrder? order})> _run(
    int? id,
    Future<PurchaseOrder> Function(PurchaseOrderRepository r) write,
  ) async {
    final PurchaseOrder order;
    try {
      order = await write(ref.read(purchaseOrderRepositoryProvider));
    } on AppError catch (error) {
      if (id != null && isStaleOrderRefusal(error)) {
        final detail = purchaseOrderDetailControllerProvider(id);
        if (ref.exists(detail)) await ref.read(detail.notifier).refresh();
        invalidateViews();
      }
      return (error: error, order: null);
    }
    final detail = purchaseOrderDetailControllerProvider(order.id);
    if (ref.exists(detail)) ref.read(detail.notifier).put(order);
    invalidateViews();
    return (error: null, order: order);
  }

  /// Invalidates every view of orders besides the detail: after a write,
  /// and after a stale refusal, which means the order changed elsewhere.
  void invalidateViews() {
    ref.invalidate(purchaseOrdersListControllerProvider);
    ref.invalidate(toPurchaseControllerProvider);
    // Request lines show the number and state of the order they are on.
    ref.invalidate(purchaseRequestDetailControllerProvider);
    ref.invalidate(purchaseRequestsListControllerProvider);
  }
}
