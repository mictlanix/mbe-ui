import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';
import 'package:mbe_ui/features/analytics/domain/repositories/fiscal_suppliers_repository.dart';

import 'fiscal_suppliers_fixtures.dart';

/// A scriptable [FiscalSuppliersRepository]: answers the fixtures, or
/// whatever a handler returns or throws. Every call is recorded.
class FakeFiscalSuppliersRepository implements FiscalSuppliersRepository {
  InvoicingSummary? summaryResult;
  DocumentTypeFigures typesResult = aDocumentTypeFigures();
  List<String> issuersResult = const ['DRA2110148A1', 'CAG190523ES5'];
  PurchasesTable? purchasesResult;

  /// The count each [documentCount] asks for, by `type/status`; others 0.
  Map<String, int> counts = {};

  Future<InvoicingSummary> Function(FiscalSuppliersQuery q)? summaryHandler;
  Future<DocumentTypeFigures> Function(FiscalSuppliersQuery q)? typesHandler;
  Future<int> Function(DetailQuery q)? countHandler;
  Future<List<String>> Function(FiscalSuppliersQuery q)? issuersHandler;
  Future<PurchasesTable> Function(FiscalSuppliersQuery q, bool cost)?
  purchasesHandler;

  final summaryCalls = <FiscalSuppliersQuery>[];
  final typesCalls = <FiscalSuppliersQuery>[];
  final countCalls = <DetailQuery>[];
  final issuersCalls = <FiscalSuppliersQuery>[];
  final purchasesCalls = <(FiscalSuppliersQuery, bool)>[];

  /// The key of a count: `credit_note/stamped`.
  static String countKey(FiscalDocumentType t, FiscalDocumentStatus s) =>
      '${t.wire}/${s.wire}';

  @override
  Future<InvoicingSummary> invoicingSummary(FiscalSuppliersQuery query) async {
    summaryCalls.add(query);
    final h = summaryHandler;
    if (h != null) return h(query);
    return summaryResult ??
        anInvoicingSummary(issuerScoped: query.issuer != null);
  }

  @override
  Future<DocumentTypeFigures> documentTypes(FiscalSuppliersQuery query) async {
    typesCalls.add(query);
    final h = typesHandler;
    return h != null ? h(query) : typesResult;
  }

  @override
  Future<int> documentCount(DetailQuery detail) async {
    countCalls.add(detail);
    final h = countHandler;
    if (h != null) return h(detail);
    String? v(api.DimensionKey d) => [
      for (final f in detail.filters)
        if (f.dimension == d) f.value,
    ].firstOrNull;
    final type = FiscalDocumentType.fromWire(v(api.DimensionKey.documentType));
    final status = FiscalDocumentStatus.fromWire(
      v(api.DimensionKey.documentStatus),
    );
    if (type == null || status == null) return 0;
    return counts[countKey(type, status)] ?? 0;
  }

  @override
  Future<List<String>> issuers(FiscalSuppliersQuery query) async {
    issuersCalls.add(query);
    final h = issuersHandler;
    return h != null ? h(query) : issuersResult;
  }

  @override
  Future<PurchasesTable> purchases(
    FiscalSuppliersQuery query, {
    required bool cost,
  }) async {
    purchasesCalls.add((query, cost));
    final h = purchasesHandler;
    if (h != null) return h(query, cost);
    final bySupplier = query.groupBy == PurchasesGroupBy.supplier;
    return purchasesResult ??
        aPurchasesTable(salePrice: !bySupplier, spread: !bySupplier && cost);
  }
}
