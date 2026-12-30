import 'package:freezed_annotation/freezed_annotation.dart';

part 'fiscal_suppliers.freezed.dart';

/// An issuer present in the period. [name] is the RFC when it has none.
typedef FiscalIssuer = ({String rfc, String name});

/// A fiscal document's type; [wire] is the server's `document_type` value
/// (spec 091 research R1). Declaration order is the type table's row order.
enum FiscalDocumentType {
  invoice('invoice'),
  creditNote('credit_note'),
  paymentReceipt('payment_receipt');

  const FiscalDocumentType(this.wire);

  final String wire;

  static FiscalDocumentType? fromWire(String? value) =>
      values.where((t) => t.wire == value).firstOrNull;
}

/// A fiscal document's status; [wire] is the server's `document_status`
/// value. Declaration order is the type table's column order.
enum FiscalDocumentStatus {
  stamped('stamped'),
  cancelled('cancelled'),
  pending('pending');

  const FiscalDocumentStatus(this.wire);

  final String wire;

  /// Null for a status the app doesn't know: the caller shows the server's
  /// label instead.
  static FiscalDocumentStatus? fromWire(String? value) =>
      values.where((s) => s.wire == value).firstOrNull;
}

/// Facturación's KPI row, as the server sent it (spec 091 data-model.md).
/// A figure the server left out, or that was not asked for, is null: absent,
/// never zero.
@freezed
abstract class InvoicingSummary with _$InvoicingSummary {
  const factory InvoicingSummary({
    String? invoiced,
    int? invoices,
    String? outputVat,
    String? uninvoicedSales,
    String? coverage,
    String? lagDays,

    /// True when an issuer was chosen, so the three sales-side figures
    /// (Ventas sin facturar, Cobertura, Retraso) were not asked for: the
    /// server can't split them by issuer (research R4).
    @Default(false) bool issuerScoped,

    /// The facility the server served, when it limited the scope.
    int? servedFacility,
  }) = _InvoicingSummary;
}

/// What one query by document type and status gives the type table (research
/// R5). The server lists only the combinations that exist, so a missing one
/// is none.
@freezed
abstract class DocumentTypeFigures with _$DocumentTypeFigures {
  const factory DocumentTypeFigures({
    /// How many documents of each type and status, from `fiscal_documents`.
    @Default({}) Map<FiscalDocumentType, Map<FiscalDocumentStatus, int>> counts,

    /// Each type's stamped total: `invoiced`, `credited` or
    /// `payment_receipts`.
    @Default({}) Map<FiscalDocumentType, String?> totals,
  }) = _DocumentTypeFigures;

  const DocumentTypeFigures._();

  int count(FiscalDocumentType type, FiscalDocumentStatus status) =>
      counts[type]?[status] ?? 0;
}

/// One row of Compras por proveedor: a supplier, a product or a month, as
/// the server sent it. A figure it did not send (or did not get asked for)
/// is null.
@freezed
abstract class PurchasesRow with _$PurchasesRow {
  const factory PurchasesRow({
    /// The key value: a supplier or product id, or the month's first day.
    String? value,

    /// The server's label: the supplier's or product's name.
    String? label,
    String? purchases,
    int? orders,
    String? ordered,
    String? received,
    String? avgPurchasePrice,
    String? avgSalePrice,
    String? spreadPct,

    /// The server's drill for the row: the filters that open its lines.
    @Default([]) List<({String dimension, String value})> drill,
  }) = _PurchasesRow;
}

/// Compras por proveedor's table: the rows (suppliers largest first), the
/// grand total and the measures asked for, which decide the columns.
@freezed
abstract class PurchasesTable with _$PurchasesTable {
  const factory PurchasesTable({
    required List<PurchasesRow> rows,
    required PurchasesRow totals,

    /// The server's "others" row, when it sent one.
    PurchasesRow? others,

    /// Whether the average sale price was asked for, and the difference.
    @Default(false) bool hasSalePrice,
    @Default(false) bool hasSpread,

    /// The facility the server served, when it limited the scope.
    int? servedFacility,
  }) = _PurchasesTable;
}
