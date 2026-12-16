import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/inventory/domain/entities/inventory_document_status.dart';

part 'purchase_order.freezed.dart';

/// One row of the purchase orders list (spec 080 data-model). The status is
/// the warehouse-document one: draft, completed (Confirmada), cancelled.
@freezed
abstract class PurchaseOrderSummary with _$PurchaseOrderSummary {
  const factory PurchaseOrderSummary({
    /// The order number.
    required int id,
    required InventoryDocumentStatus status,
    int? supplierId,
    String? supplierName,

    /// The wall-clock value the server holds; the UI shows the date only.
    DateTime? estimatedReceiptDate,
    String? comment,
    required int creatorId,
    required int updaterId,
    required DateTime createdAt,
    required DateTime modifiedAt,
    required int lineCount,
    required Decimal subtotal,
    required Decimal tax,
    required Decimal total,
  }) = _PurchaseOrderSummary;
}

/// A page of orders.
typedef PurchaseOrderPage = CatalogPage<PurchaseOrderSummary>;

/// A line of an order. The product code and name are snapshotted on the order.
@freezed
abstract class PurchaseOrderLine with _$PurchaseOrderLine {
  const factory PurchaseOrderLine({
    required int id,
    required int productId,
    required String productCode,
    required String productName,
    int? warehouseId,

    /// Server-joined name (mbe-api#378); null when the server sends none,
    /// and the screens then look the id up.
    String? warehouseName,

    /// More than 0, up to 4 decimals.
    required Decimal quantity,

    /// Unit price before tax, 0 or more, up to 7 decimals.
    required Decimal price,

    /// A fraction: 0 up to (not including) 1.
    required Decimal taxRate,
    required Decimal amount,

    /// The request line this line came from.
    int? requestLineId,
    int? requestId,

    /// Null on a non-stockable product.
    Decimal? quantityReceived,
    Decimal? quantityPending,
  }) = _PurchaseOrderLine;
}

/// An entry receipt of an order: every one the server links to it,
/// complementary and cancelled ones included (mictlanix/mbe-api#355).
@freezed
abstract class OrderReceipt with _$OrderReceipt {
  const factory OrderReceipt({
    required int id,
    required int warehouseId,
    required int facilityId,
    required int lineCount,
    required InventoryDocumentStatus status,

    /// Server-joined names (mbe-api#378); null when the server sends none,
    /// and the screens then look the ids up.
    String? warehouseName,
    String? facilityName,
  }) = _OrderReceipt;
}

/// Why a request line was left out of an order (mictlanix/mbe-api#353).
/// [other] is a code this client doesn't know yet.
enum SkippedLineReason { onLiveOrder, requestNotApproved, notMarked, other }

/// A request line the server left out, with the order already holding it
/// when [reason] is [SkippedLineReason.onLiveOrder].
typedef SkippedRequestLine = ({SkippedLineReason reason, int? orderId});

/// A product added to an order whose supplier is not the order's
/// (`purchase_order.supplier_mismatch`, mictlanix/mbe-api#353).
typedef SupplierMismatch = ({String productCode, String? productSupplierName});

/// An order in full. Of the server's coded `warnings`, only the supplier
/// mismatch is kept: price 0 is computed from the lines (research R10).
@freezed
abstract class PurchaseOrder with _$PurchaseOrder {
  const factory PurchaseOrder({
    required int id,
    required InventoryDocumentStatus status,
    int? supplierId,
    String? supplierName,
    DateTime? estimatedReceiptDate,
    String? comment,
    required int creatorId,
    required int updaterId,
    required DateTime createdAt,
    required DateTime modifiedAt,
    required int lineCount,
    required Decimal subtotal,
    required Decimal tax,
    required Decimal total,
    required List<PurchaseOrderLine> lines,

    /// Server-joined names of [creatorId] and [updaterId] (mbe-api#374).
    String? creatorName,
    String? updaterName,

    /// The request lines the write left out. Empty on a plain load.
    @Default(<SkippedRequestLine>[]) List<SkippedRequestLine> skipped,

    /// The write's supplier-mismatch warnings. Empty on a plain load.
    @Default(<SupplierMismatch>[]) List<SupplierMismatch> supplierMismatches,

    /// Oldest first.
    @Default(<OrderReceipt>[]) List<OrderReceipt> receipts,
  }) = _PurchaseOrder;
}

/// One pending purchase-request line in a Por comprar group.
@freezed
abstract class ToPurchaseLine with _$ToPurchaseLine {
  const factory ToPurchaseLine({
    required int requestLineId,
    required int requestId,
    int? serial,
    required int productId,
    required String productCode,
    String? productName,
    required Decimal quantity,
    required int warehouseId,

    /// 0 means "sin costo".
    required Decimal cost,
  }) = _ToPurchaseLine;
}

/// Pending lines for one supplier and facility.
@freezed
abstract class ToPurchaseGroup with _$ToPurchaseGroup {
  const factory ToPurchaseGroup({
    /// Null is "Sin proveedor": no order can be created from it.
    int? supplierId,
    String? supplierName,
    required int facilityId,
    required int lineCount,
    required Decimal estimatedTotal,
    required List<ToPurchaseLine> lines,
  }) = _ToPurchaseGroup;
}

/// A page of Por comprar groups.
typedef ToPurchasePage = CatalogPage<ToPurchaseGroup>;

/// What an order email returned.
@freezed
abstract class OrderEmailReceipt with _$OrderEmailReceipt {
  const factory OrderEmailReceipt({
    required List<String> recipients,
    required DateTime sentAt,
  }) = _OrderEmailReceipt;
}
