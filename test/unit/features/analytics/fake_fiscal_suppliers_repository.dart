import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';
import 'package:mbe_ui/features/analytics/domain/repositories/fiscal_suppliers_repository.dart';

import 'fiscal_suppliers_fixtures.dart';

/// A scriptable [FiscalSuppliersRepository]: answers the fixtures, or
/// whatever a handler returns or throws. Every call is recorded.
class FakeFiscalSuppliersRepository implements FiscalSuppliersRepository {
  InvoicingSummary? summaryResult;
  DocumentTypeFigures typesResult = aDocumentTypeFigures();
  List<FiscalIssuer> issuersResult = const [
    (rfc: 'DRA2110148A1', name: 'DISTRIBUIDORA RAMOS'),
    (rfc: 'CAG190523ES5', name: 'CAG190523ES5'),
  ];
  PurchasesTable? purchasesResult;

  Future<InvoicingSummary> Function(FiscalSuppliersQuery q)? summaryHandler;
  Future<DocumentTypeFigures> Function(FiscalSuppliersQuery q)? typesHandler;
  Future<List<FiscalIssuer>> Function(FiscalSuppliersQuery q)? issuersHandler;
  Future<PurchasesTable> Function(FiscalSuppliersQuery q, bool cost)?
  purchasesHandler;

  final summaryCalls = <FiscalSuppliersQuery>[];
  final typesCalls = <FiscalSuppliersQuery>[];
  final issuersCalls = <FiscalSuppliersQuery>[];
  final purchasesCalls = <(FiscalSuppliersQuery, bool)>[];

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
  Future<List<FiscalIssuer>> issuers(FiscalSuppliersQuery query) async {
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
    return purchasesResult ?? aPurchasesTable(salePrice: true, spread: cost);
  }
}
