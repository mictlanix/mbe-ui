# Contract: fiscal and purchases analytics repository

**Data model**: [../data-model.md](../data-model.md)

## `FiscalSuppliersRepository` (`lib/features/analytics/domain/repositories/fiscal_suppliers_repository.dart`)

Over the generated `AnalyticsApi`. Every call maps `DioException` to `AppError` (existing codes, R13).

| Method | Request | Returns |
|---|---|---|
| `invoicingSummary(FiscalSuppliersQuery q)` | `POST /analytics/query` with `q.invoicingKpiRequest()` | `InvoicingSummary` plus the served `facility` |
| `documentTypes(FiscalSuppliersQuery q)` | `POST /analytics/query` with `q.documentTypeRequest()` | the Factura counts per status, plus the Factura and Recibo stamped amounts |
| `documentCount(FiscalSuppliersQuery q, FiscalDocumentType t, FiscalDocumentStatus s)` | `POST /analytics/detail` with kind `invoices`, `limit` 1 | `int` (the response `total`) |
| `issuers(FiscalSuppliersQuery q)` | `POST /analytics/query` with `invoiced` by `issuer`, no issuer filter | `List<String>` (RFCs, the server's order) |
| `purchases(FiscalSuppliersQuery q, {required bool cost})` | `POST /analytics/query` with `q.purchasesRequest(cost: cost)` | `PurchasesTable` |

Drill-downs and exports go through 085's existing `AnalyticsRepository.detail` and the export pieces, with the `DetailQuery` values the query builds.

## Providers (`lib/features/analytics/presentation/fiscal/fiscal_suppliers_providers.dart`)

All are autoDispose:
- `invoicingSummaryProvider(FiscalKey)`;
- `documentTypesProvider(FiscalKey)`;
- `documentCountProvider((FiscalKey, type, status))`;
- `issuersProvider(PeriodKey)`;
- `purchasesTableProvider(PurchasesKey)`.

**What each provider is keyed by:**
- `FiscalKey`: period, branch and issuer;
- `PeriodKey`: period and branch;
- `PurchasesKey`: period, branch, grouping, product, supplier and cost.

A change to one section's key never reloads the other section.

## Fakes

`test/unit/features/analytics/fake_fiscal_suppliers_repository.dart`:
- records each call's query;
- takes a handler per method;
- defaults come from `fiscal_suppliers_fixtures.dart`, which holds the probe's November shapes (R1).
