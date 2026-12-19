import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/features/analytics/data/fiscal_suppliers_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';

part 'fiscal_suppliers_providers.g.dart';

/// Facturación's KPI row for [query]'s period, branch and issuer (spec 091
/// US1). Pass `query.invoicingKey`, so a Compras change never reloads it.
/// Every failure is an `AppError` (the repository's contract).
@riverpod
Future<InvoicingSummary> invoicingSummary(
  Ref ref,
  FiscalSuppliersQuery query,
) => ref.watch(fiscalSuppliersRepositoryProvider).invoicingSummary(query);

/// The type table's Factura counts and totals. Pass `query.invoicingKey`.
@riverpod
Future<DocumentTypeFigures> documentTypes(
  Ref ref,
  FiscalSuppliersQuery query,
) => ref.watch(fiscalSuppliersRepositoryProvider).documentTypes(query);

/// How many documents of [type] and [status] the period holds: the
/// `invoices` drill-down's total, for the types the summary query can't
/// count (research R5). Pass `query.invoicingKey`.
// simplified: four small detail calls, until the server has a document-count
// measure over every type (mbe-api#399); drop them then.
@riverpod
Future<int> documentCount(
  Ref ref,
  FiscalSuppliersQuery query,
  FiscalDocumentType type,
  FiscalDocumentStatus status,
) => ref
    .watch(fiscalSuppliersRepositoryProvider)
    .documentCount(query.documentCountQuery(type, status));

/// The issuers present in the period. Pass `query.periodKey`.
@riverpod
Future<List<String>> fiscalIssuers(Ref ref, FiscalSuppliersQuery query) =>
    ref.watch(fiscalSuppliersRepositoryProvider).issuers(query);

/// Compras por proveedor's table (spec 091 US3). Pass `query.purchasesKey`,
/// so choosing an issuer never reloads it; [cost] says the user may see the
/// difference.
@riverpod
Future<PurchasesTable> purchasesTable(
  Ref ref,
  FiscalSuppliersQuery query,
  bool cost,
) => ref.watch(fiscalSuppliersRepositoryProvider).purchases(query, cost: cost);
