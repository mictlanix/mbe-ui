# Implementation Plan: Stock and kardex analytics (valued stock, restock and history)

**Branch**: `087-stock-kardex-analytics` | **Date**: 2026-12-17 | **Spec**: [spec.md](spec.md)

**Input**: the feature specification in `specs/087-stock-kardex-analytics/spec.md`. It closes mictlanix/mbe-roadmap#95 and is part of mictlanix/mbe-ui#238.

## Summary

Spec 071's Existencias and Kardex move to the analytics routes, and Reportes and Explorar gain the inventory pieces.

- **Existencias** reads `POST /analytics/detail` with kind `stock`:
  - a past day, every warehouse, or a product;
  - six quick-view chips with the server's counts;
  - a KPI row from the server's figures: value, cost coverage, uncosted count and turnover;
  - columns Valor, Cobertura and Sugerido, and a total row;
  - export.

  The free-text search becomes a product picker, and "Mostrar sin existencia" goes away, because the server's list has neither.
- **Kardex** reads `GET /analytics/kardex`:
  - server paging and no day cap, from 2025-02-07;
  - the totals in and out come from the `movements` detail's sums;
  - with cost: today's unit cost and each row's balance value;
  - export.
- **Reportes:** an Inventario group of eight entries. Five open Existencias on a chip, one opens Kardex, and two open Explorar (turnover by branch, and movements by branch and type). A new `ScreenTarget` makes the screen entries possible.
- **Explorar:** movement, dead-stock and slow-stock cells open their lists. The drill-down gains a `movements` list. Movement types show their names.

**The probe changed the spec in six places**, and they are corrected in it:
- turnover exists only by branch;
- the kardex has no per-movement value, no opening or closing value, and no totals in or out;
- there is no movement value measure;
- there is no zero-stock switch;
- there is no text search;
- every value is at today's cost.

The missing pieces are requested in one mbe-api issue (research R14). Nothing is computed on the client to stand in for them.

## Technical Context

- **Language and version:** Dart 3 / Flutter 3.47, the repo's pinned stable.
- **Primary dependencies:**
  - Riverpod 3 (generator), go_router (`ShellSafeGoRouter`), freezed;
  - the built_value generated client `mbe_api_client` (`AnalyticsApi` already has detail, query, kardex and exports with the `kardex` source; no regeneration is needed);
  - 085's export flow and 086's Reportes and Explorar.
- **Storage:** none beyond the address.
- **Testing:** flutter_test unit and widget tests, the golden harness, one live test (`stock_kardex_live_test.dart`, extended), and one macOS device test (extended).
- **Target platform:** the back office on macOS, web, iOS and Android; the compact tier is required.
- **Project type:** a Flutter app, feature-first (`lib/features/inventory`, `lib/features/analytics`).
- **Performance goals:** Existencias asks for at most 9 requests on open: the list, six counts, and the KPIs (one query, or two when one warehouse is chosen, because turnover is asked by branch). A view or page change asks for the list only.
- **Constraints:**
  - every figure is a server decimal string through `formattersProvider`;
  - absent means hidden, and null means "Sin costo" or "—";
  - stock list pages are at most 100 rows (the app uses 50); kardex pages at most 500 (the app uses 50).
- **Scale:**
  - 2 screens reworked, 1 Reportes group, 1 new detail kind in the drill-down, 7 measures newly mapped;
  - about 60 strings;
  - no new error codes; 4 codes gain the kardex route.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result | How |
|---|---|---|
| **I. Feature-first layers** | Pass | Stock and kardex code stays in `lib/features/inventory/{domain,data,presentation}`. It imports 085's `holdsCost`, export flow and history constant, which are shipped and tested. Reportes and Explorar changes stay in `lib/features/analytics`, which imports 071's `kardexSourceLabel`. Cross-feature imports go through public files only, and are recorded in Complexity Tracking. |
| **II. Riverpod** | Pass | autoDispose families for the page, the counts (keyed without view and page) and the KPIs (keyed on warehouse and day). Nothing is kept alive. |
| **III. Contract-driven API** | Pass | **Calls:** only the generated `AnalyticsApi`. **DTOs:** mapped to freezed entities. **Errors:** every code of the newly called kardex route already has a message, and `code-scope.tsv` gains the route ([contracts/repository.md](contracts/repository.md)). **Server gaps:** filed as an mbe-api issue, never patched (R14). |
| **IV. Deny-by-default RBAC** | Pass | Routes keep 67 and 32. Cost columns, KPIs, the Sin costo chip, the Parámetros link and kardex value are **absent** without `holdsCost`, and the server sends no keys either. `movements` lists need 32 or 99. Reportes entries are listed by their target's gate. |
| **V. Material 3 / formatting** | Pass | **Components:** `CatalogFilterBar`, `showCatalogFilterSheet`, `CatalogEntityPicker`, `DataTableView` (frozen Código), `CatalogPagination`, `KpiTileRow`, `FactStripRow`, `ErrorBanner`, `ListMessageView`. **Formatting:** dates mono; figures through `formattersProvider`. **Largest text size:** tests on both screens. |
| **VI. List and record surface** | **Exception (recorded)** | Existencias stays a list screen: a filter row, a list, pagination, with a KPI row as 083 and 084 have. Its facets (warehouse, day, product, sort) are in the panel. **The quick-view chip row breaks** "chips must not sit inline". It is justified in Complexity Tracking, as 085's period chips were. Kardex keeps 071's layout. |
| **VII. Online-only** | Pass | Nothing is cached. |

**Post-design re-check (after Phase 1):** Pass, with the one §VI exception.
- **No shared widget changes.** `ScreenTarget` is additive to a sealed type that 086 owns, and both of its switch sites are updated.
- **Behaviour changes in 071's screens are intended by the spec**, and their tests are rewritten:
  - search becomes a product picker;
  - the zero-stock switch is removed;
  - the 366-day cap is removed;
  - server paging.

## Project Structure

### Documentation (this feature)

```text
specs/087-stock-kardex-analytics/
├── plan.md
├── research.md          # R1–R14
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
lib/features/inventory/
├── domain/
│   ├── entities/stock_analytics.dart   # StockAnalyticsQuery, StockView, StockSort, StockPair, StockPage, StockKpis, labels (R3)
│   ├── entities/kardex.dart            # replaced: KardexPage, KardexEntry, KardexTotals
│   └── repositories/stock_analytics_repository.dart, kardex_repository.dart
├── data/
│   ├── stock_analytics_repository_impl.dart
│   ├── stock_analytics_mapper.dart     # stock and kardex mapping
│   └── kardex_repository_impl.dart     # replaced: analytics kardex + movements totals
└── presentation/
    ├── stock/stock_list_screen.dart    # reworked (chips, KPIs, columns, total, export)
    ├── stock/stock_list_controller.dart # replaced: page, counts, KPIs providers
    ├── kardex/kardex_screen.dart       # reworked (cards, server paging, value, export)
    ├── kardex/kardex_controller.dart   # replaced: page and totals providers
    └── kardex/kardex_selection.dart    # cap removed, beforeHistory, page

lib/features/analytics/
├── domain/ready_reports.dart           # ReportGroup.inventario, ScreenTarget, 8 entries
├── domain/measure_detail.dart          # 7 measures mapped (R7)
├── domain/detail_query.dart            # canOpenDetail(movements)
├── domain/export_job.dart              # KardexExportSource
├── presentation/detail/detail_columns.dart   # movements columns
├── presentation/explore/explore_table.dart   # movement_type labels
└── presentation/reports/reports_screen.dart  # ScreenTarget navigation

lib/l10n/app_{es,en}.arb                # about 60 strings
specs/058-localized-api-errors/contracts/code-scope.tsv   # kardex route on 4 codes

test/unit/features/inventory/           # query, mapper, repository, labels, selection
test/widget/features/inventory/         # stock list, kardex, large text (rewritten)
test/unit/features/analytics/           # ready reports, measure detail, canOpenDetail
test/widget/features/analytics/         # reports group, movements detail, Explorar taps
test/golden/inventory_analytics_golden_test.dart
test/integration/stock_kardex_live_test.dart       # extended
integration_test/stock_kardex_quickstart_test.dart # extended
```

**Structure Decision:** the inventory feature keeps ownership of its screens. Analytics gains only the Reportes and Explorar pieces. 071's `StockRepository.product` and the product stock view are unchanged.

## Phase 0 and Phase 1 outputs

- [research.md](research.md), R1–R14:
  - the data sources and their probe results;
  - KPIs and counts;
  - row labels;
  - kardex;
  - Reportes;
  - the address;
  - layout;
  - rights;
  - errors;
  - accounts;
  - the mbe-api requests.
- [data-model.md](data-model.md).
- [contracts/ui-contract.md](contracts/ui-contract.md) and [contracts/repository.md](contracts/repository.md).
- [quickstart.md](quickstart.md).

## Spec changes made by planning

Each is corrected in spec.md:
- **Existencias** (FR-001, FR-007): no "Mostrar sin existencia" (the unflagged list is pairs with stock, sales or reservations); search is a product picker; sorting is by code, on hand or last movement.
- **Rotación** (FR-005): for one warehouse it is that warehouse's branch turnover, labelled with the branch.
- **Kardex** (FR-011):
  - Costo unitario is one card (today's cost), not a column;
  - Saldo valor is the server's balance value;
  - Valor del movimiento, and the opening and closing values, are absent until mbe-api sends them;
  - Documento shows the type and the document number (the analytics kardex has no folio).
- **Movements summary** (FR-015): no value column; the server has no movement value measure.
- **Values** are at today's cost, said in the scope line and the kardex card (R5).

## Found during implementation

- **Selection name:** the kardex selection kept its 071 name, `KardexSelection`, not `KardexAnalyticsSelection`.
- **Absent versus null:** the generated client decodes an absent and a null figure the same way. `StockPair.costVisible` comes from whether the `value` key is present. Kardex cost visibility follows `holdsCost`.
- **Existencias totals:** they sit in a strip under the paged table (`stock_total`), not in a table row. `DataTableView`'s pagination needs its rows to be exactly the page's items.
- **Compact tier:** at phone width, both screens scroll as one page, with the table sized to its rows and scrolling sideways inside itself. Two-by-two KPI tiles plus a fixed table overflowed at the largest text size. `KpiTileRow.twoUpWidth` was added for the two-by-two wrap.
- **Documento cell:** it uses a new string, "{tipo} {número}" (`inventoryKardexDocumentRef`). `entityRef` covers catalog kinds, not document numbers.
- **Reportes:**
  - `ScreenTarget`s open with `go`, because Existencias and Kardex are shell branches.
  - `ExploreTarget` gained `lastMonths` for the rolling 12-month turnover report.
  - The two locations are literals in the domain, pinned to `stockPath` and `kardexPath` by a test.
- **Movements drill-down:** its first, frozen column is Folio, as for orders and lines.
- **Quantity totals:** they print with every decimal the server sends and no grouping (for example 159110.4251). This is `formattersProvider`'s existing `quantity` behaviour, not new to this spec.
- **071 tests:** the 071 live and device tests were rewritten for the analytics routes. Their stock-list and kardex cases went with the removed repositories.

## Known gaps (recorded, not built)

- **Every server gap in research R14**, filed as one mbe-api issue during this plan's hand-off.
- **Row labels** in Todo are derived from the item's figures at the default thresholds (R3), until the server sends item flags.
- **Lots and serials** (legacy §25, §26, §29) are out, as spec 071 decided.
- **Guardar vista** is in spec 8.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|---|---|---|
| §VI: chips inline below the filter row (Existencias quick views) | They are views of the list, each with its count, which is the restock answer at a glance (US3, SC-003: one tap). Same reasoning as 085's inline period chips. | The chip choice inside the filter panel hides the counts and takes two taps, which breaks SC-003 and the canvas. |
| Cross-feature imports (inventory ↔ analytics) | Inventory needs 085's cost gate, export flow and history start. Explorar needs 071's movement-type names. | Copying them would fork the rules (cost gate, labels) that must stay one. |
| `// simplified:` per-row labels (R3) | The stock list has no item flags. | Labels only in a chip's view lose the canvas's mixed Todo view. |
