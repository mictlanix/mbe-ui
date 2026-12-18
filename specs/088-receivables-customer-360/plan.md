# Implementation Plan: Receivables analytics and Cliente 360

**Branch**: `088-receivables-customer-360` | **Date**: 2026-12-18 | **Spec**: [spec.md](spec.md)

**Input**: the feature specification in `specs/088-receivables-customer-360/spec.md`. It closes mictlanix/mbe-roadmap#97 and is part of mictlanix/mbe-ui#238.

## Summary

Spec 083's Cuentas por cobrar gains collection performance, drill-down and export. A new Cliente 360 screen shows one customer's picture. Reportes and Explorar gain the receivables pieces.

- **Cuentas por cobrar** (`/sales/receivables`):
  - **DSO and CEI** are tiles in the existing single KPI row.
  - **The collection amounts** (due in the period, collected of it, credit sales) join Al corriente and the ranges in its paged group.
  - **The collection period** is a filter facet (`cobranza` in the URL); the default is the last complete month.
  - **Drill-down:** with SalesOrders (7), the range, Al corriente and Vencido cells and tiles open the `receivables` detail.
  - **Exportar…** exports the open credit orders.
  - **A 360 column** opens Cliente 360.
- **Cliente 360** (`/analytics/customers/:id`, pushed) reads `GET /analytics/customers/{id}`:
  - a KPI row: sales, refunds, payments, margin, last purchase, orders per month;
  - today's aging;
  - top products;
  - the customer's refunds (from the refunds detail);
  - a credit card;
  - export with a new `CustomerExportSource`.

  It is reached from the receivables list, the account, the customer record ("Ver análisis"), Explorar's customer labels and Reportes.
- **Reportes:** a "Clientes y cobranza" group of five entries. Cliente 360 needs a customer choice, so `ScreenTarget` gains needs.
- **Explorar:**
  - receivable, current, overdue and open-orders cells open the `receivables` detail;
  - aging and due ranges are ordered and named;
  - "Sin agente" labels the empty agent row;
  - customer labels link to Cliente 360;
  - a 2025 note.

**The probe changed the spec in five places**, and they are corrected in it:
- the past month-end is read in Explorar, not on the list (a clarification);
- Pedidos por mes replaces purchase frequency in days;
- top products have no units;
- Cliente 360's balance is today's;
- the customer code needs the Customers right, because the 360 response has no code.

The missing pieces are requested in mictlanix/mbe-api#388 (research R15).

## Technical Context

- **Language and version:** Dart 3 / Flutter 3.47, the repo's pinned stable.
- **Primary dependencies:**
  - Riverpod 3 (generator), go_router (`ShellSafeGoRouter`), freezed;
  - the built_value generated client `mbe_api_client`. `AnalyticsApi` already has query, detail, the customer route and exports with the `customer` source, so no regeneration is needed.
  - 083's receivables screens, 085's drill-down, export and period chips, and 086's Reportes and Explorar.
- **Storage:** none beyond the address.
- **Testing:** flutter_test unit and widget tests, goldens, one live test (`receivables_customer360_live_test.dart`) and one macOS device test.
- **Target platform:** the back office on macOS, web, iOS and Android; the compact tier is required.
- **Project type:** a Flutter app, feature-first (`lib/features/accounts`, `lib/features/analytics`, `lib/features/catalog`).
- **Performance goals:**
  - Cuentas por cobrar adds one request (the collection query) on open, and again only when the period, branch or agent changes.
  - Cliente 360 asks for up to three on open: the customer route, the customer record (with 2) and the refunds page (with 22).
- **Constraints:**
  - every figure is a server decimal string through `formattersProvider`;
  - absent means hidden, and null means "—";
  - no client arithmetic, including no reordering into new totals (range rows are reordered for display only).
- **Scale:**
  - 1 screen extended (plus two link points);
  - 1 new screen;
  - 1 Reportes group;
  - 1 new detail kind;
  - 4 measures mapped;
  - about 70 strings;
  - no new error codes; the customer route is added to `code-scope.tsv`.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result | How |
|---|---|---|
| **I. Feature-first layers** | Pass | **Accounts:** the collection repository and the list changes stay in `lib/features/accounts`. **Analytics:** Cliente 360 is analytics-owned in `lib/features/analytics`, beside the drill-down. **Catalog:** the customer record gains a link only; it imports the 360 path and its gate helper from analytics' public files. Recorded in Complexity Tracking. |
| **II. Riverpod** | Pass | Everything is autoDispose: the collection provider is keyed without page or sort; Cliente 360 is keyed on its query. |
| **III. Contract-driven API** | Pass | **Calls:** only the generated `AnalyticsApi` and the existing customer repository. **DTOs:** mapped to freezed entities. **Errors:** every code is already localized, and `code-scope.tsv` gains the customer route ([contracts/repository.md](contracts/repository.md)). **Server gaps:** filed as one mbe-api issue, never patched (R15). |
| **IV. Deny-by-default RBAC** | Pass | Each control and section is absent without its right (research R10). Cliente 360's sections follow what the server sends. Reportes entries are listed by their target's gate. |
| **V. Material 3 / formatting** | Pass | **Components:** `CatalogFilterBar`, `showCatalogFilterSheet`, `KpiTileRow` and `KpiTileGroup`, `FactStripRow`, `DataTableView`, `ErrorBanner`, `ListMessageView`, `RecordBackButton`, and 085's period chips and export dialog. **Formatting:** dates and ids mono; figures through `formattersProvider`. **Largest text size:** tests on both screens. |
| **VI. List and record surface** | **Exception (recorded)** | Cuentas por cobrar stays a list screen with one KPI row; its new facet is in the panel. Cliente 360 is a record view in one vertical scroll. **Its period chips sit inline**, the same exception as 085's Tablero, recorded in Complexity Tracking. App-bar actions stay empty: Exportar… is in the filter row and the 360 entries are body controls. |
| **VII. Online-only** | Pass | Nothing is cached. |

**Post-design re-check (after Phase 1):** Pass, with the one §VI exception.
- **Additive changes to shared types:**
  - `MeasureDetail` gains an optional filter;
  - `ScreenTarget` gains needs and a location builder;
  - `showReportChoiceDialog` gains needs.
- **Every switch site is updated:** `canOpenDetail`, `kBuiltDetailKinds`, the export source switch and Reportes navigation.

## Project Structure

### Documentation (this feature)

```text
specs/088-receivables-customer-360/
├── plan.md
├── research.md          # R1–R15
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
lib/features/accounts/
├── domain/accounts_filter.dart                       # + collectionPeriod (cobranza)
├── domain/entities/collection_performance.dart       # CollectionPeriod, CollectionPerformance
├── domain/repositories/receivables_analytics_repository.dart
├── data/receivables_analytics_repository_impl.dart
└── presentation/receivables/
    ├── receivables_summary_screen.dart               # 360 column, cell links, Exportar…
    ├── receivables_totals_strip.dart                 # DSO/CEI tiles, group additions, tile taps
    ├── receivables_filter_sheet.dart                 # Periodo de cobranza
    ├── collection_performance_provider.dart
    └── receivable_account_screen.dart                # Cliente 360 button

lib/features/analytics/
├── domain/entities/customer360.dart                  # Customer360Query, Customer360, AgingBucket, DueBucket
├── domain/repositories/analytics_repository.dart     # + customer(Customer360Query)
├── data/analytics_repository_impl.dart, customer360_mapper.dart
├── data/analytics_mapper.dart                        # range ordering
├── domain/measure_detail.dart                        # receivables mappings, optional filter
├── domain/receivables_detail_link.dart               # shared drill-down builder (accounts and Cliente 360)
├── domain/detail_query.dart                          # canOpenDetail(receivables)
├── domain/export_job.dart                            # CustomerExportSource
├── domain/ready_reports.dart                         # ReportGroup.cobranza, ScreenTarget needs, 5 entries
├── presentation/customer360/customer360_screen.dart (+ sections)
├── presentation/detail/detail_columns.dart           # receivables columns and sum
├── presentation/explore/explore_table.dart           # labels, customer link, 2025 note
└── presentation/reports/report_choice_dialog.dart, reports_screen.dart

lib/features/catalog/presentation/customer_form.dart  # Ver análisis
lib/app/router/app_router.dart                        # /analytics/customers/:id and gate
lib/l10n/app_{es,en}.arb                              # about 70 strings
specs/058-localized-api-errors/contracts/code-scope.tsv

test/unit/features/accounts/ , test/widget/features/accounts/
test/unit/features/analytics/ , test/widget/features/analytics/
test/widget/features/catalog/                         # Ver análisis
test/golden/receivables_customer360_golden_test.dart
test/integration/receivables_customer360_live_test.dart
integration_test/receivables_customer360_quickstart_test.dart
```

**Structure Decision:**
- **Accounts** owns the list and its collection figures.
- **Analytics** owns Cliente 360, the drill-down kind, Reportes and Explorar.
- **Catalog** gets a link only.

## Phase 0 and Phase 1 outputs

- [research.md](research.md), R1–R15:
  - the probe;
  - collection figures and their placement;
  - taps;
  - export;
  - the past month-end;
  - Explorar;
  - Cliente 360 route and layout, and its entry points;
  - Reportes;
  - rights;
  - errors;
  - accounts;
  - layout;
  - data oddities;
  - the mbe-api request.
- [data-model.md](data-model.md).
- [contracts/ui-contract.md](contracts/ui-contract.md) and [contracts/repository.md](contracts/repository.md).
- [quickstart.md](quickstart.md).

## Spec changes made by planning

Each is corrected in spec.md:
- **Collection figures** (US1, FR-001..FR-003, FR-018, SC-001):
  - they live in the single KPI row, with DSO and CEI as tiles and the amounts in the paged group, not in a separate section;
  - the period is a filter facet.

  The reason is the one-KPI-row rule for list screens.
- **Cliente 360's header** (FR-011): the code shows only with the Customers right, because the 360 response carries no code.
- **Cliente 360 from a row** (FR-006): only when the user can open it.
- **Explorar** (FR-017): due ranges are ordered and named too.

## Found during implementation

- **Live shapes:**
  - The customer route's `receivable` and `top_products` are analytics query results.
  - Top-product rows carry one label ("FC250… CONCRETO …") and no separate code, so Productos is one column.
  - The customer route never refuses an early range with `analytics.before_history`: its aging is always today's, and an early range returns zero sales.
- **Cuentas por cobrar:**
  - **Collection period:** it counts toward the filter badge but not toward `isNarrowed`. Changing it doesn't reload the list: the list controller is keyed on the filter with the period reset.
  - **Tile states:** `KpiTile` has no loading placeholder, so the collection tiles read "—" while loading. After a failure they read "—" and a tap retries.
  - **Al corriente** moves into the group only when the collection set is present, because payables shares the strip.
  - **DSO and its label:** DSO uses `analyticsDays` (a decimal). The labels read "DSO · noviembre de 2026": there is no short-month formatter.
  - **Drill-down filters:** cells carry the customer and branch; tiles carry the branch and agent. Zero amounts are plain text. Linked money cells are offset so they end flush with the column, because `RecordLink` has no alignment option.
  - **Exportar…** watches the receivables detail page for its row count, which costs one extra detail request per visit for users with 7.
  - **Phone tier:** the strip has 12 facts, without the DSO/CEI change. The page is one `CustomScrollView` with the table sized to its rows. A background refresh shows no spinner on a phone, because `CatalogListStateView`'s refresh layout can't sit in a scroll; 087 has the same gap.
  - **Name clash:** `party_account.dart` is imported with `hide AgingBucket`.
- **Drill-down:**
  - `DetailPage` keeps raw items, and the columns map them with `mapReceivableOrderRow`.
  - The detail's Periodo facet is hidden for receivables, since it is a balance at one date.
  - "Solo vencidos" is a display chip.
- **Explorar:**
  - The scope line shows the server's served date (2026-11-15 → 2026-10-31).
  - **Range order:** rows that share every non-range key stay together in the order first seen, sorted by range inside each group.
  - **Fixed filter:** in an `aging_bucket` row, Al corriente opens only on the `current` row.
  - **Empty agent:** the empty agent or salesperson row reads "Sin agente" and is inert. The Explorar goldens were updated for it.
  - **Customer link:** it opens Cliente 360 at its default period, and very long names in it aren't ellipsized.
  - **Live-test fix:** "Ventas a crédito y cobranza por mes" was refused (`analytics.before_history`) because of its previous-period comparison, so it now has no comparison. With mbe-api#386 open, it shows the 12 months' totals.
- **Cliente 360:**
  - **Route gate:** an `AnyPrivilegeGate` built from the sales and receivables read pairs, which agrees with `canOpenCustomer360` (tested).
  - **Refunds:** pages of 20, because `DetailQuery`'s page size is fixed. Refunds, Última compra, Pedidos por mes and top products show only with the sales section.
  - **Period chips:** new chips, because 085's presets lack Últimos 12 meses. In December, Últimos 12 meses and Este año are the same range, and only the first is selected.
  - **Sucursal** is in a filter panel, as on Tablero.
  - **Mono:** Última compra, the scope line and the subline aren't mono (a tile value is a string; dates inside sentences follow `TimestampText`).
  - **Phone tier:** one scroll. The KPIs wrap two by two; the paged card takes the full row.
- **Reportes:**
  - `ReportChoice` moved to `ready_reports.dart`. `ExploreTarget` gained `completeMonths`.
  - Keys follow the existing `reports_item_<id>` scheme.

## Known gaps (recorded, not built)

- **Every server gap in research R15**, filed as mictlanix/mbe-api#388.
- **mbe-api#386 (date grain):** it affects "Ventas a crédito y cobranza por mes". Its fallback is in research R9.
- **The list's "Saldo al"** waits for R15 item 1.
- **Guardar vista** is in spec 8.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|---|---|---|
| §VI: period chips inline on Cliente 360 | The period is the screen's main choice. This reuses 085's Tablero chips and their recorded exception. | Putting it in a panel hides the period that every figure depends on. |
| Cross-feature imports (catalog/accounts → analytics) | The record's "Ver análisis", the account's button and the 360 column need the 360 path and its gate. | Duplicating the gate would fork the rights rule. |
| `// simplified:` client-side order of range rows (R6) | The server returns ranges unordered. Display order only; no figure changes. | Showing server order breaks FR-017 and reads wrong. |
