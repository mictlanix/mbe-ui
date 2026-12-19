import 'package:freezed_annotation/freezed_annotation.dart';

part 'payments_summary.freezed.dart';

/// What Pagos' breakdown is grouped by (spec 089 research R3): the payment
/// method by default, or the branch. URL key `resumen`.
enum SummaryBy {
  method('metodo'),
  facility('sucursal');

  const SummaryBy(this.wire);

  /// The value in the address.
  final String wire;

  /// [value] read from the address; absent or unknown is [method].
  static SummaryBy fromWire(String? value) =>
      values.where((b) => b.wire == value).firstOrNull ?? method;
}

/// What one Pagos summary query needs (spec 089 data-model.md). Value
/// equality keys the provider, so paging, sorting, the search box and
/// Verificación, which are not part of it, never ask again.
///
/// A null [facilityId] asks for every branch; for a user who may not see
/// them the server forces their own, and the summary says so
/// ([PaymentsSummary.branchOnly]).
@freezed
abstract class PaymentsSummaryKey with _$PaymentsSummaryKey {
  const factory PaymentsSummaryKey({
    required DateTime start,
    required DateTime end,
    int? facilityId,
    int? customerId,
    int? methodCode,
    int? cashSessionId,
    @Default(SummaryBy.method) SummaryBy by,
  }) = _PaymentsSummaryKey;
}

/// One row of the breakdown, as the server sends it: [value] is the payment
/// method's code or the facility's id as a string (`""` for none), and
/// [label] the server's label (shown for branches; methods are labelled by
/// the app).
@freezed
abstract class SummaryRow with _$SummaryRow {
  const factory SummaryRow({
    required String value,
    String? label,
    int? payments,
    String? collected,
  }) = _SummaryRow;
}

/// Pagos' summary for a [PaymentsSummaryKey] (spec 089 US1). Every figure is
/// the server's: money as decimal strings, counts as sent.
@freezed
abstract class PaymentsSummary with _$PaymentsSummary {
  const factory PaymentsSummary({
    int? payments,
    String? collected,
    String? refundsPaidOut,
    @Default(<SummaryRow>[]) List<SummaryRow> rows,
    SummaryRow? others,

    /// The key asked for every branch, but the server limited the answer to
    /// one (a Payments Editor reader without 101).
    @Default(false) bool branchOnly,
  }) = _PaymentsSummary;
}
