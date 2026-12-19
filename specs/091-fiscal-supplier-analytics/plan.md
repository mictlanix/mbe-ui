# Implementation Plan: Fiscal and purchases-by-supplier analytics

**Branch**: `091-fiscal-supplier-analytics` | **Date**: 2026-12-19 | **Spec**: [spec.md](spec.md)

**Input**: the feature specification in `specs/091-fiscal-supplier-analytics/spec.md`. It closes mictlanix/mbe-roadmap#103 and is part of mictlanix/mbe-ui#238.

## Summary

A new Análisis page, **Fiscal y proveedores**, at `/analytics/fiscal`. It has two sections, each present only with its analytics family:
- **Facturación:** an issuer filter, one KPI row and a table by document type;
- **Compras por proveedor:** grouped by supplier, product or month, with a total row.

Every figure opens the documents or lines behind it where the server's drill-down allows it. Also in scope:
- the drill-down gains three kinds: `invoices`, `uninvoiced_lines` and `purchases`;
- Explorar's fiscal and purchases cells open them;
- Descargas CSV gains a Facturas file;
- Reportes gains a Fiscal y proveedores group, including Productos por proveedor, which opens the existing Products list filtered by a chosen supplier.

**Page and filters:**
- **Route:** a shell branch (51) in the Análisis group, gated by any of the fiscal and purchases read rights (23, 48, 20, 75) (research R2).
- **Strip:** period chips shared with Cliente 360, a filters sheet (branch for wide scope, issuer, product, supplier), Exportar…, and a "Solo tu sucursal" caption when the server forces the branch (R3).

**Facturación:**
- **KPI row:** Facturado, Facturas, IVA trasladado and Ventas sin facturar; Cobertura and Retraso promedio go in the paged group (R4).
- **With an issuer chosen:** the three sales-side figures are absent, with a caption, since the server can't split them by issuer.
- **Type table:** Factura, Nota de crédito and Recibo de pago × Timbrados, Cancelados, Pendientes and Total (R5).
  - The Factura counts come from the query.
  - The credit-note and receipt counts come from their drill-down totals.
  - The credit-note amount is "—" (no measure).
- **Drill-down:** every count and amount opens `invoices`, and Ventas sin facturar opens `uninvoiced_lines` (R6).

**Compras por proveedor:**
- **Agrupar por:** Proveedor, Producto or Mes (R7).
- **Columns:** purchases, orders, ordered, received and average purchase price.
  - By product or month: average sale price, and the difference as a percent with the cost privilege.
  - By supplier: the server has no sale price, so those columns are absent, with a caption.
- **Supplier names:** looked up on the client, since the server labels them by id.
- **Price history:** month grouping with a product filter, plus the `purchases` drill-down with previous price and change (R8).

**Shared analytics additions:**
- three drill-down kinds with columns, read checks (23, 7, 20) and titles;
- the `kMeasureDetail` entries (R9);
- `CsvFile.facturas`;
- `ReportGroup.fiscal` with six entries (R11);
- `NeedChoice.supplier` (R10).

**The probe and the analysis changed the plan in nine places** (see Spec changes). The server has every canvas KPI. What it lacks:
- sales-side measures by issuer;
- a sale price by supplier;
- supplier names;
- counts for every document type, and a credit-note amount.

These go in one mbe-api request (R14), and the UI shows what the server sends.

## Technical Context

**Language/Version**: Dart 3 / Flutter 3.47.7

**Primary Dependencies**:
- Riverpod 3 (generator), go_router (ShellSafeGoRouter), freezed;
- the generated `mbe_api_client` (built_value, dio);
- earlier specs' pieces:
  - 085: the drill-down and export;
  - 086: Explorar and Reportes;
  - 088: `ScreenTarget`, the choice dialog, the period chips;
  - 089: Descargas CSV;
  - 066: the fiscal document route;
  - 080: the purchase order route;
  - 050: the supplier name lookup.

**Storage**: none (online-only, §VII).

**Testing**: `flutter test` (unit, widget, golden), `test/integration/*_live_test.dart` against the test API, and `integration_test/` on macOS.

**Target Platform**: macOS, web, iOS, Android; back office.

**Project Type**: Flutter app, feature-first.

**Performance Goals**:
- Facturación: three queries per period, branch or issuer change (KPIs, type table, issuers), plus four one-row detail calls for the counts (stamped and cancelled credit notes and receipts);
- Compras: one query per grouping or filter change.

The two sections load independently.

**Constraints**:
- every figure comes from the server;
- rights mean absent;
- phone width and the largest text size;
- one vertical scroll.

**Scale/Scope**: one new screen, three drill-down kinds, one CSV file, six Reportes entries, one choice kind and one shared widget moved.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result | How |
|---|---|---|
| **I. Feature-first layers** | Pass | Everything lives in `lib/features/analytics`. The page reads the purchases feature's public `supplierDisplayNameProvider` and links to the invoicing, sales and purchases routes by path, as 088 links to sales orders. **Core:** `NavBranch`, the router. |
| **II. Riverpod** | Pass | The section providers are autoDispose and keyed by freezed keys, so a change to one section never reloads the other (contracts/repository.md). |
| **III. Contract-driven API** | Pass | Only generated clients. Responses are mapped to freezed entities. Errors use existing codes (R13). Server gaps go in one mbe-api issue (R14). |
| **IV. Deny-by-default RBAC** | Pass | Gates: the page needs any of 23/48/20/75 at read, each section its family, and each drill-down its document right (R1: 23, 7, 20). Diferencia needs the cost privilege. The Facturas card needs 113 and 23. Absent, never disabled. |
| **V. Material 3 / formatting** | Pass | **Components:** `CatalogFilterBar`, `KpiTileRow` and `KpiTileGroup`, `DataTableView` (fitted columns, frozen first column), `SegmentedButton`, `StatusChip`, `InfoBanner`, `ErrorBanner`, 085's export pieces. **Formatting:** money, quantity and percent go through `formattersProvider`; months through `monthYear`; RFCs, UUIDs, folios and dates are mono. |
| **VI. List and record surface** | Pass | No app-bar actions; Exportar… and the filters sit in the strip; one KPI row with a paged group; one vertical scroll at every width; tables scroll inside themselves. |
| **VII. Online-only** | Pass | Nothing cached. |

**Post-design re-check (after Phase 1):** Pass.
- **Additive changes to shared types:**
  - `NavBranch` gains 51;
  - `kBuiltDetailKinds` and `canOpenDetail` gain three kinds;
  - `kMeasureDetail` gains its R9 entries;
  - `CsvFile` gains `facturas`;
  - `ReportGroup` gains `fiscal`;
  - `NeedChoice` gains `supplier`;
  - `ReportChoice` gains `supplierId`.
- **Every switch site is updated:** the nav tree and `StatefulShellRoute` branches, `canOpenDetail`, `detail_columns`, the detail titles and sums, `reportGroupTitle`, the `CsvFile` switches, the choice dialog and `chosenLocation`.
- **Moving `Customer360PeriodChips` to `AnalyticsPeriodChips`** keeps Cliente 360's keys and behaviour; its golden must not change.

## Project Structure

### Documentation (this feature)

```text
specs/091-fiscal-supplier-analytics/
├── spec.md
├── plan.md              # this file
├── research.md          # R1–R15 (probe, decisions, mbe-api request)
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── ui-contract.md
│   └── repository.md
├── checklists/requirements.md
└── tasks.md             # /speckit-tasks
```

### Source Code (repository root)

```text
lib/core/navigation/nav_destinations.dart                  # NavBranch.analyticsFiscal = 51, Análisis entry
lib/app/router/app_router.dart                             # branch 51 (/analytics/fiscal)

lib/features/analytics/
├── domain/fiscal_suppliers_query.dart                     # query, PurchasesGroupBy, requests, drill targets
├── domain/entities/fiscal_suppliers.dart                  # InvoicingSummary, DocumentTypeRow, PurchasesRow/Table
├── domain/repositories/fiscal_suppliers_repository.dart
├── data/fiscal_suppliers_repository_impl.dart             # query ×4, detail total
├── domain/detail_query.dart                               # canOpenDetail: invoices, uninvoiced_lines, purchases
├── domain/measure_detail.dart                             # R9 entries
├── domain/csv_download.dart                               # CsvFile.facturas
├── domain/ready_reports.dart                              # ReportGroup.fiscal, six entries
├── domain/explore_definition.dart                         # NeedChoice.supplier
└── presentation/
    ├── analytics_paths.dart                               # analyticsFiscalPath
    ├── analytics_period_chips.dart                        # moved from customer360/
    ├── fiscal/fiscal_suppliers_providers.dart
    ├── fiscal/fiscal_suppliers_screen.dart                # strip, sections, Exportar…
    ├── fiscal/invoicing_section.dart                      # KPI row, type table
    ├── fiscal/purchases_section.dart                      # Agrupar por, table
    ├── detail/detail_columns.dart (+ titles, sums)        # the three kinds
    └── reports/report_choice_dialog.dart                  # supplier picker

lib/l10n/app_es.arb, app_en.arb                            # new keys (compact one-line style)

test/unit/features/analytics/{fiscal_suppliers_query,fiscal_suppliers_mapper,…}_test.dart
test/widget/features/analytics/{fiscal_suppliers_screen,detail (new kinds),downloads,reports}…
test/golden/fiscal_suppliers_golden_test.dart
test/integration/fiscal_suppliers_live_test.dart
integration_test/fiscal_suppliers_quickstart_test.dart
```

**Structure decision:** the page belongs to analytics. Unlike 088–090, it extends no existing screen, since the clarification chose a new page and left the invoice and purchases lists unchanged.

## Phase 0 and Phase 1 outputs

- [research.md](research.md):
  - R1 the probe; R2 placement; R3 filters and address;
  - R4 the KPI row; R5 the type table; R6 the drill-downs; R7 Compras; R8 price history and Explorar;
  - R9 export, CSV and Explorar cells; R10 Productos por proveedor; R11 Reportes;
  - R12 phone; R13 errors; R14 the mbe-api request; R15 accounts and data.
- [data-model.md](data-model.md): page state, the section entities, the shared additions, routes, rules.
- [contracts/ui-contract.md](contracts/ui-contract.md): the page, both sections, the drill-downs, Descargas, Reportes, strings.
- [contracts/repository.md](contracts/repository.md): the repository, providers, fakes.
- [quickstart.md](quickstart.md): accounts, the server's figures, automated runs, manual walkthrough.

## Spec changes made by planning

1. **With an issuer chosen,** Ventas sin facturar, Cobertura and Retraso promedio are absent and a caption explains why (R4). The server can't split sales-side measures by issuer; FR-004 is narrowed.
2. **By supplier,** P. venta prom. and Diferencia are absent and a caption explains why. They show when grouped by product or month (R7). The server has no sale price per supplier; FR-007 is narrowed.
3. **The type table's Nota de crédito Total is "—".** The server has no credit-note amount (R5); FR-003 says so. Its counts and the receipt counts come from drill-down totals, which are exact, since each cell opens what it counts.
4. **Descargas CSV gains only Facturas.** Compras already exists from spec 089 (R9); FR-013 is narrowed.
5. **Drill-down needs the document's right:** 23 for documents, 7 for unbilled lines, 20 for purchase lines (R1, R6). A holder of 48 or 75 alone sees the figures but can't open them. This is recorded in FR-005, FR-008 and the edge cases.
6. **Productos por proveedor asks for a supplier first**, then opens the Products list filtered by it (R10), instead of opening the list with its filter waiting; FR-010 and US5 reworded.
7. **One Exportar… in the page's strip** offers each visible section's source (R9), instead of one per section; FR-011 reworded.
8. **The type table has no total row** (R5). The server's grand totals would mix invoice lines and receipts, and the client may not sum (FR-016); the KPI row already carries Facturado and Facturas. An empty period shows the three rows at zero, not an empty state. FR-003 and US1 reworded.
9. **Pendientes cells are guarded** (R5): the `invoices` drill-down with `document_status=pending` alone returns 500, so credit-note and receipt pending counts show "—" and no Pendientes cell opens a drill-down until mbe-api#399 is fixed. Recorded as an edge case.

## Known gaps (recorded, not built)

- **Supplier names** are looked up per row until the server labels them (R14).
- **The four detail calls** for the credit-note and receipt counts stay until a document-count measure exists (R14).
- **Pending documents can't be drilled into** (the detail's pending-only filter returns 500), until the server is fixed (R5, R14).
- **The purchases drill-down has no folio** until the server sends it (R14).
- **Standalone invoices** (`standalone_invoiced`) are not shown on the page or mapped in Explorar, since there is no drill-down for them. The canvas doesn't draw them.

## Complexity Tracking

No violations.
