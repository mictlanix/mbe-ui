import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/inventory/domain/entities/inventory_document_status.dart';
import 'package:mbe_ui/features/purchases/domain/below_minimum.dart';

part 'purchase_request.freezed.dart';

/// The state of a purchase request (spec 079 data-model). Only a draft is
/// editable.
enum PurchaseRequestStatus { draft, submitted, approved, cancelled }

/// One row of the requests list or the approval queue. The "Borrador #{id}"
/// text of an unnumbered draft is built by the presentation layer from l10n.
@freezed
abstract class PurchaseRequestSummary with _$PurchaseRequestSummary {
  const factory PurchaseRequestSummary({
    required int id,

    /// Null until the first submit.
    int? serial,
    required PurchaseRequestStatus status,
    required int warehouseId,
    int? facilityId,
    required DateTime date,
    String? comment,
    required int creatorId,
    required int updaterId,

    /// Set on approve, cleared on reject.
    int? approverId,
    DateTime? approvalTime,
    required int lineCount,
    PurchaseRequestRejection? lastRejection,

    /// Server-joined names (mbe-api#374, #376); null when the server sends
    /// none, and the screens then look the id up.
    String? warehouseName,
    String? facilityName,
    String? creatorName,
    String? updaterName,
  }) = _PurchaseRequestSummary;
}

/// The latest rejection of a request (mictlanix/mbe-api#352). The server
/// drops it once the request is approved; a draft or resubmitted request
/// keeps it.
typedef PurchaseRequestRejection = ({
  String reason,
  int rejectedById,
  DateTime? rejectedAt,
  String? rejectedByName,
});

/// A page of requests.
typedef PurchaseRequestPage = CatalogPage<PurchaseRequestSummary>;

/// A line of a request.
@freezed
abstract class PurchaseRequestLine with _$PurchaseRequestLine {
  const factory PurchaseRequestLine({
    required int id,
    required int productId,

    /// Empty when the server sends none.
    required String productCode,
    required String productName,
    required Decimal quantity,

    /// The line's destination: any facility, never in transit.
    int? warehouseId,

    /// Server-joined name (mbe-api#378); null when the server sends none,
    /// and the screens then look the id up.
    String? warehouseName,

    /// The purchase mark.
    required bool toPurchase,
    int? minOrderQty,

    /// The live purchase order holding this line.
    int? purchaseOrderId,
    InventoryDocumentStatus? purchaseOrderStatus,
  }) = _PurchaseRequestLine;
}

/// A request in full. Of the server's coded `warnings`, only the
/// below-minimum one (`purchase_request.below_minimum`, mbe-api#361) is kept.
@freezed
abstract class PurchaseRequest with _$PurchaseRequest {
  const factory PurchaseRequest({
    required int id,
    int? serial,
    required PurchaseRequestStatus status,
    required int warehouseId,
    int? facilityId,
    required DateTime date,

    /// An empty string is treated as no note by the mapper.
    String? comment,
    required int creatorId,
    required int updaterId,
    int? approverId,
    DateTime? approvalTime,
    required int lineCount,
    required List<PurchaseRequestLine> lines,
    PurchaseRequestRejection? lastRejection,

    /// Server-joined names (mbe-api#374, #376); null when the server sends
    /// none, and the screens then look the id up.
    String? warehouseName,
    String? facilityName,
    String? creatorName,
    String? updaterName,

    /// The write's below-minimum warnings (the line it added or changed).
    /// Empty on a plain load.
    @Default(<BelowMinimum>[]) List<BelowMinimum> belowMinimumWarnings,
  }) = _PurchaseRequest;
}

/// The outcome of one id in a bulk approval.
@freezed
abstract class BulkApproveOutcome with _$BulkApproveOutcome {
  const factory BulkApproveOutcome({
    required int requestId,
    required bool approved,

    /// Built from the result's `code` and `params` when refused.
    ApiProblem? problem,
  }) = _BulkApproveOutcome;
}
