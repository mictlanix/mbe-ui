import 'package:freezed_annotation/freezed_annotation.dart';

part 'kardex.freezed.dart';

/// One page of a product's kardex in one warehouse (spec 087 data-model.md).
/// Figures are the server's decimal strings.
///
/// [unitCost], [openingValue], [closingValue] and each row's `balanceValue`
/// and `movementValue` are absent without the cost privilege and null for an
/// uncosted product; the screen decides which by `holdsCost`, since the two
/// read the same once decoded. Values are at today's unit cost.
@freezed
abstract class KardexPage with _$KardexPage {
  const factory KardexPage({
    required DateTime asOf,
    String? warehouseName,
    required String opening,
    required String closing,

    /// The whole range's units in and out, unsigned.
    required String unitsIn,
    required String unitsOut,
    String? openingValue,
    String? closingValue,

    /// The row count of the whole range, for paging.
    required int total,
    required int pageIndex,
    required List<KardexEntry> rows,
    String? unitCost,
  }) = _KardexPage;
}

/// One movement of the ledger. The server's `source` name is not kept: it is
/// server text, so the label comes from [movementType] (071 research R5).
@freezed
abstract class KardexEntry with _$KardexEntry {
  const factory KardexEntry({
    /// Wall-clock time (spec 043).
    required DateTime date,

    /// The transaction type number.
    required int movementType,

    /// Null means there is no document to link.
    int? documentId,

    /// The number the document's own screen shows; null when it has none or
    /// the document does not resolve (mbe-api#423).
    String? folio,
    required int reference,

    /// Signed: an entry when positive, an exit when negative.
    required String quantity,
    required String balance,

    /// The running balance at today's unit cost; null when uncosted, and
    /// not shown without the cost privilege.
    String? balanceValue,

    /// The movement's own value at today's unit cost, signed like
    /// [quantity]; null when uncosted.
    String? movementValue,
  }) = _KardexEntry;
}

/// The document a movement came from, as built for a link (071 research R5).
@freezed
abstract class KardexDocumentRef with _$KardexDocumentRef {
  const factory KardexDocumentRef({
    required int type,
    required int id,
    int? facilityId,
    int? serial,
  }) = _KardexDocumentRef;
}
