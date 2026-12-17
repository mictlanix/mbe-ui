import 'package:freezed_annotation/freezed_annotation.dart';

part 'kardex.freezed.dart';

/// One page of a product's kardex in one warehouse (spec 087 data-model.md).
/// Figures are the server's decimal strings.
///
/// [unitCost] and each row's `balanceValue` are absent without the cost
/// privilege and null for an uncosted product; the screen decides which by
/// `holdsCost`, since the two read the same once decoded.
@freezed
abstract class KardexPage with _$KardexPage {
  const factory KardexPage({
    required DateTime asOf,
    String? warehouseName,
    required String opening,
    required String closing,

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
    required int reference,

    /// Signed: an entry when positive, an exit when negative.
    required String quantity,
    required String balance,

    /// The running balance at today's unit cost; null when uncosted, and
    /// not shown without the cost privilege.
    String? balanceValue,
  }) = _KardexEntry;
}

/// The range's totals in and out, from the movements detail's sums.
@freezed
abstract class KardexTotals with _$KardexTotals {
  const factory KardexTotals({String? unitsIn, String? unitsOut}) =
      _KardexTotals;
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
