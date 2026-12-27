import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';

/// Fiscal y proveedores' reads (spec 091 contracts/repository.md). Every
/// figure is as the server sent it; nothing is summed or derived. Errors are
/// `AppError`s.
abstract interface class FiscalSuppliersRepository {
  /// Facturación's KPI row for the period, branch and issuer.
  Future<InvoicingSummary> invoicingSummary(FiscalSuppliersQuery query);

  /// The type table's counts and totals by document type and status.
  Future<DocumentTypeFigures> documentTypes(FiscalSuppliersQuery query);

  /// The issuers present in the period, in the server's order.
  Future<List<FiscalIssuer>> issuers(FiscalSuppliersQuery query);

  /// Compras por proveedor's table; [cost] says the user may see the
  /// difference.
  Future<PurchasesTable> purchases(
    FiscalSuppliersQuery query, {
    required bool cost,
  });
}
