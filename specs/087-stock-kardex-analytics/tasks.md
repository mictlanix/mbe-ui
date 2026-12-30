---
description: "Task list for 087-stock-kardex-analytics"
---

# Tasks: Stock and kardex analytics (valued stock, restock and history)

**Input**: Design documents from `specs/087-stock-kardex-analytics/`

**Prerequisites**:
- plan.md and spec.md (with its Clarifications);
- research.md (R1–R14) and data-model.md;
- contracts/ui-contract.md and contracts/repository.md;
- quickstart.md.

The canvas artboards "Existencias extendida" and "Kardex con valor" stand in for wireframes. The precedents are spec 071's `lib/features/inventory/` stock and kardex code, and spec 086's `lib/features/analytics/` Reportes and Explorar.

**Tests**: The constitution's quality gates require tests, so test tasks sit inside each story, after the code they cover.

**Organization**: Grouped by user story (US1–US8, spec.md).
- **P1 (the MVP):** US1 valued stock, US2 past day, US3 chips, US4 valued kardex.
- **P2:**
  - US5 movements summary;
  - US6 Reportes Inventario group;
  - US7 Explorar taps;
  - US8 phone width.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallelizable (different files, no dependency on an incomplete task)
- **[Story]**: US1–US8 as above

## Cross-story notes

### Shared files

Do these sequentially, not in parallel:
- **`lib/features/inventory/presentation/stock/stock_list_screen.dart`:**
  - T012 (US1) rebuilds it, with the counts and KPIs;
  - T015 (US2) adds Al día and the history message;
  - T017 (US3) adds the chips and row labels;
  - T028 (US8) builds the compact tier.
- **`lib/features/inventory/presentation/stock/stock_list_controller.dart`:** T010 (US1) replaces it with the page, counts and KPI providers, and T016 (US3) makes the view drive the list.
- **`lib/features/inventory/presentation/kardex/kardex_screen.dart`:** T020 (US4) rebuilds it, and T029 (US8) builds the compact tier.
- **`lib/features/analytics/domain/ready_reports.dart` and `presentation/reports/reports_screen.dart`:** T023 (US5) adds the movements summary, and T025 (US6) adds the group and `ScreenTarget`.
- **`lib/features/analytics/domain/measure_detail.dart`, `domain/detail_query.dart` and `presentation/detail/detail_columns.dart`:** T026 (US7) touches `detail_query.dart` and `detail_columns.dart`, then T027 touches `measure_detail.dart`.
- **`lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`:** T003 adds every key once. If a later task needs another, add it there and run `flutter gen-l10n`. Never hand-edit `lib/l10n/app_localizations*.dart`.
- **`lib/core/errors/localize_problem.dart` and `specs/058-localized-api-errors/contracts/code-scope.tsv`:** only T007 touches them.
- **Fixtures:** `test/unit/features/inventory/stock_fixtures.dart` and `kardex_fixtures.dart` are rewritten by T006. Later tasks may add fixtures at the end of each file.

### Generated code

- After editing a freezed or `@riverpod` file, run `dart run build_runner build --delete-conflicting-outputs` at the repo root.
- Never run two build_runner processes at once, so tasks that both need it are not marked [P] against each other.
- Never pass `--build-filter`.
- If the run drifts unrelated freezed files (doc-only changes), revert them.
- No client regeneration is needed: `AnalyticsApi` already has `detail`, `query`, `kardex` and `exports` with the `kardex` source.

### Formatting

Format only the files you changed (`dart format <files>`). Never `dart format .`, and never format `lib/generated/`.

### Figures

- **Every figure goes through `formattersProvider`** (constitution §V). No `NumberFormat`, no `DateFormat`, no `toStringAsFixed`, and no `double` for server figures.
- **The client never adds, subtracts or derives a figure.** Row labels (R3) choose a label from server figures; they don't compute one.
- Ids and standalone dates in tables are mono.

### Cost

- Value, cost coverage, the Sin costo count and chip, Rotación, the Parámetros link, the kardex cost card and Saldo valor are **absent** without `holdsCost` (37/38/39 or admin).
- An uncosted value (null) shows "Sin costo" (Existencias) or an empty cell (kardex), never zero.
- With no cost privilege, the KPI request is never sent.

### Styling and errors

- **Spacing tokens, not literals** (`Theme.of(context).spacing`); check them in review.
- **Never match or show server prose** (§III). Refusals go through `AppError.localizedMessage` / `ErrorBanner`.

### Rights

A missing right means the control is absent. Cite the system-object number where a gate is written:
- Warehouse stock 67;
- Kardex 32;
- Store movements 99;
- Cost 37/38/39.

### Simplifications

Any shortcut carries a comment `// simplified: <ceiling>, <what to do when it binds>`. The ones this plan records:
- per-row labels from figures (R3);
- Rotación per branch (R2);
- kardex in/out from the movements detail (R4).

Each names mbe-api#387.

### Precedents to mirror

Read each file's API before copying:
- **071's code:** `stock_list_screen.dart`, `kardex_screen.dart`, `kardex_selection.dart`, `kardex_sources.dart`, `product_stock_screen.dart`.
- **085's code:** `holdsCost` (`analytics_family.dart`), `kStockHistoryStart` (`analytics_dashboard_screen.dart`; move it to the domain in T004), `showAnalyticsExportDialog` and `ExportSource` (`domain/export_job.dart`), and `DetailQuery`/`mapDetailPage`.
- **086's code:** `ready_reports.dart`, `reports_screen.dart` and `explore_table.dart`.
- **Tests:** `test/widget/features/inventory/inventory_harness.dart`, `test/widget/features/analytics/analytics_harness.dart`, and `test/golden/golden_harness.dart` (`expectGoldenMatrix`).

### Test-run traps

- Never run the whole suite with the `.env` defines (they flip tests that expect no credentials). Run live and device tests on their own with `--dart-define-from-file=.env.settings --dart-define-from-file=.env`.
- Device tests need `caffeinate -dims`.
- Riverpod 3 retries failed providers, so test containers need `retry: (_, _) => null`.
- Restore `test/golden/failures` and `test/screenshots/failures` after a local golden run (`git checkout -- <dir> && git clean -fdq <dir>`).
- Timers: use `fakeAsync` or `tester.pump(duration)`, never real waits.

---

## Phase 1: Setup

**Purpose**: a known-good baseline and the data to check against.

- [X] T001 Establish the baseline.
  - **Result** (2026-12-17): `flutter analyze` shows 1 info, the known unnecessary import in `test/widget/features/inventory/stock_kardex_large_text_test.dart` (predates this feature). The listed suites pass: 1,715 tests, no failures.
  - Run `flutter analyze` and these tests:
    - `test/unit/features/inventory/`, `test/widget/features/inventory/`;
    - `test/unit/features/analytics/`, `test/widget/features/analytics/`;
    - `test/unit/app/router/app_router_test.dart`, `test/unit/core/errors/catalog_coverage_test.dart`;
    - `test/unit/core/formatting_guard_test.dart`, `test/unit/core/l10n_parity_test.dart`.
  - Record any failure that predates this feature, so it isn't blamed on the new code.
  - Write the result (date, counts) as a **Result** line under this task.
- [X] T002 Quickstart step 0, as admin (`MBE_POS_*`), with a `python3 -I` probe from the repo root that reuses `tool/seed_test_accounts.py`'s `Api`/`read_env`. Never print a password.
  - **Result** (2026-12-17, admin `MBE_POS_*`, warehouse 7): stock total 6,963, `sums.value` 6159998.60, quantity 159110.4251, suggested 1044.1604; flag totals stock_out 57, below_reorder 79, dead 4468, slow 383, uncosted 283. The KPI query matches: stock_value 6159998.60, on_hand 159110.4251, suggested_quantity 1044.1604, coverage 0.9589. Turnover with `facility` 8 is 2.1332; the unfiltered five-measure query (incl. turnover) works. Kardex, product 18829 over 365 days: opening 2535, closing 2464, total 439, page 2 continues page 1 (443 − 150 = 293). Movements detail: units_in 124929, units_out 125000, total 439 (equals the kardex total); 2535 + 124929 − 125000 = 2464. All equalities hold.
  - Record as a **Result** line, for warehouse 7 today:
    - the stock list's `total` and `sums.value`;
    - each flag's `total`;
    - the KPI query's `stock_value`, which must equal `sums.value`;
    - one product's kardex `opening`, `closing` and row count over the last 365 days;
    - the movements detail's `units_in` and `units_out` for the same product and range, where opening + in − out must equal closing.
  - If any pair differs, stop and report it: the plan's reconciliation (R2, R4) depends on them.

---

## Phase 2: Foundational (blocks all user stories)

**Purpose**: strings, domain types, the repositories, the error texts and the kardex export source the stories use.

- [X] T003 [P] Add every string of [contracts/ui-contract.md](contracts/ui-contract.md) to `lib/l10n/app_es.arb` and `lib/l10n/app_en.arb`, reusing existing `inventoryStock*`, `inventoryKardex*` and `analyticsMeasure*` keys where the text matches. Run `flutter gen-l10n` and keep `test/unit/core/l10n_parity_test.dart` green.
  - **Existencias:**
    - columns Valor, Cobertura and Sugerido;
    - "Todos los almacenes", Al día, Hoy, Producto, Ordenar por and its three keys;
    - the six chip labels;
    - the four KPI labels, "Rotación (anual) · {sucursal}", "{n} productos" and the scope line "Al {fecha} · valores al costo actual";
    - "Total · {n} productos", "{n} por pedir", "{n} días", "Agotado", "{n} días · lento", "Sin costo";
    - "No hay productos en esta vista.", "El historial de inventario empieza el {fecha}.";
    - the Parámetros link, and Exportar….
  - **Kardex:** Entradas, Salidas, "Costo unitario actual", Saldo valor.
  - **Reportes:** the Inventario group title and the eight report titles.
- [X] T004 [P] Move `kStockHistoryStart` from `lib/features/analytics/presentation/dashboard/analytics_dashboard_screen.dart` to `lib/features/analytics/domain/analytics_family.dart`, beside `holdsCost`, and update its importers. It is a domain rule that inventory now needs, and the presentation file must not be imported across features.
- [X] T005 Create `lib/features/inventory/domain/entities/stock_analytics.dart` (freezed), following [data-model.md](data-model.md):
  - **Types:** `StockView` (with its URL value and `api.DetailFlag`), `StockSort`, `StockAnalyticsQuery`, `StockPair`, `StockPage`, `StockKpis`, and `StockRowLabels`.
  - **Query methods:** `fromQuery(ListQuery, today, {int? startingWarehouse})` (reading 071's `warehouse` key too), `toQuery()`, `toDetailRequest(today)`, `countRequest(view, today)`, `kpiRequests(today, {int? facilityId})` and `isBeforeHistory`.
  - **`StockRowLabels.of(pair, view)`** applies research R3's rules, with the `// simplified:` comment naming mbe-api#387.
  - **Kardex:** replace `lib/features/inventory/domain/entities/kardex.dart` with `KardexPage`, `KardexEntry` and `KardexTotals`. In `lib/features/inventory/presentation/kardex/kardex_selection.dart`:
    - remove `kardexMaxRangeDays` and `tooLong`;
    - add `beforeHistory` and `page`;
    - add `toKardexRequest`/query params and `toMovementsRequest`.

  Run build_runner. Add these tests:
  - **`test/unit/features/inventory/stock_analytics_query_test.dart`:**
    - the round trip, with defaults left out;
    - `todos`, and the old `warehouse` key;
    - a future day clamped, a day before history kept;
    - the page reset;
    - the request's filters, flag, sort, skip and limit;
    - `countRequest` with limit 1;
    - turnover by facility;
    - every label rule, and the view winning.
  - **Rewrite `kardex_selection_test.dart`:** no cap, `beforeHistory`, reversed, page.
- [X] T006 Create the repositories and mapping, following [contracts/repository.md](contracts/repository.md).
  - **Stock:**
    - `lib/features/inventory/domain/repositories/stock_analytics_repository.dart`, with `list`, `count` and `kpis`;
    - `lib/features/inventory/data/stock_analytics_repository_impl.dart`, through `AnalyticsApi`;
    - `lib/features/inventory/data/stock_analytics_mapper.dart`, which keeps absent and null apart.
  - **Kardex:**
    - replace `KardexRepository.read` with `page` and `totals`;
    - rewrite `kardex_repository_impl.dart` on `AnalyticsApi.kardex` and the `movements` detail.
  - **Remove** `StockRepository.list` and `StockRepositoryImpl.list`, and their tests. Keep `StockRepository.product`.
  - **Fixtures:** rewrite `test/unit/features/inventory/stock_fixtures.dart` and `kardex_fixtures.dart` with the analytics shapes. Cover:
    - an item with and without cost;
    - an uncosted item;
    - a past-day item;
    - one item per flag;
    - a two-page kardex;
    - the movements sums.
  - **Fakes:** `fake_stock_analytics_repository.dart`, and update the kardex fake.
  - **Tests:** mapper and repository tests (`stock_analytics_repository_impl_test.dart`, rewrite `kardex_repository_impl_test.dart`) covering:
    - the request each call sends;
    - absent versus null;
    - `before_history` mapped to an `AppError` with `earliest`.

  Run build_runner.
- [X] T007 Errors (research R12).
  - In `specs/058-localized-api-errors/contracts/code-scope.tsv`, add `GET /analytics/kardex` to the route column of `analytics.before_history`, `kardex.range_reversed`, `facility.other_facility` and `auth.forbidden`.
  - Confirm `lib/core/errors/localize_problem.dart` already localizes all four; add any that's missing.
  - Keep `test/unit/core/errors/catalog_coverage_test.dart` green.
- [X] T008 [P] Add `KardexExportSource` to `lib/features/analytics/domain/export_job.dart`, following [contracts/repository.md](contracts/repository.md): it sets `..kardex`, and its file name is `kardex-<code>-<from>-<to>`. Add a case to `test/unit/features/analytics/export_job_test.dart` (or the existing export source test). US4 (T020) uses it.

**Checkpoint**: strings, entities, repositories and errors are done. The stories can start.

---

## Phase 3: User Story 1 — Valued stock (Priority: P1) 🎯 MVP

**Goal**: Existencias reads the analytics stock list for a warehouse or all of them, with Valor, Cobertura and Sugerido, a KPI row, a total row and export.

**Independent Test**: as admin, warehouse 7 today. Compare every column, the KPIs and the total row with quickstart step 0. As `qa071s`, no value column, KPI row or Parámetros link.

- [X] T009 [P] [US1] Update the product picker reuse: confirm the `CatalogEntityPicker<ProductListItem>` used by 071's kardex filter can be reused by Existencias. If it is private to `kardex_screen.dart`, move it to `lib/features/inventory/presentation/inventory_product_picker.dart` and update the kardex import. No behaviour change.
- [X] T010 [US1] Replace `lib/features/inventory/presentation/stock/stock_list_controller.dart` with providers:
  - `stockAnalyticsQueryProvider(ListQuery)`, which resolves the starting warehouse with 071's `stockStartingWarehouse`;
  - `stockPageProvider(StockAnalyticsQuery)`;
  - `stockKpisProvider`, keyed on the warehouse and day, built only with `holdsCost`, and resolving the warehouse's facility for turnover from the warehouse list. For one warehouse it sends two queries (stock measures by warehouse, turnover by facility); for "Todos" one;
  - `stockViewCountsProvider`, keyed on the warehouse, day and product only: one `count` call per visible view (Sin costo only with cost), each failing on its own. The KPI row's Sin costo and the total row's "N por pedir" read it.

  Remove 071's `StockListController` and `StockQuery`. Run build_runner. Rewrite `test/unit/features/inventory/stock_list_controller_test.dart` (rename it `stock_providers_test.dart`) to check:
  - one list request per page change;
  - no KPI request without cost;
  - the KPIs not re-asked on a page change;
  - one KPI query for "Todos", two for one warehouse (the second filtered by facility);
  - six counts with cost, five without, and one failed count leaving the others.
- [X] T011 [US1] Build the filter panel in `stock_list_screen.dart`'s `_StockFiltersPanel`:
  - Almacén, with "Todos los almacenes" (`stock_warehouse_all`). For a branch-scoped user, "Todos" means their own branch: the server scopes it silently;
  - Producto (`stock_product_filter`);
  - Ordenar por (`stock_sort`);
  - the Parámetros link (`stock_parameters`, cost only).

  Remove the search field and "Mostrar sin existencia". The Parámetros link opens Explorar's location with `on_hand`, `days_of_cover`, `suggested_quantity` and `dead_stock_quantity` by `warehouse`; build it with 086's `ExploreDefinition.toQuery()`, with a `StockOptionsChoice` at the server's defaults so the options show and can be changed.
- [X] T012 [US1] Rebuild the body of `stock_list_screen.dart`, following [contracts/ui-contract.md](contracts/ui-contract.md):
  - **KPI row and scope line** (`stock_kpis`, `stock_scope`). Rotación is labelled with the branch for one warehouse; its `// simplified:` comment names mbe-api#387.
  - **Table** `stock_table`:
    - `frozenColumns: 1`;
    - Almacén only for "Todos";
    - Valor only with cost;
    - cells for Cobertura and Sugerido, with labels from `StockRowLabels`;
    - a bold total row: "Total · {n} productos", the sums, and "{n} por pedir" from `stockViewCountsProvider`'s reorder count.
  - **Pagination:** `CatalogPagination`, 50 per page.
  - **Exportar…** (`stock_export`): a body button in the title row that calls `showAnalyticsExportDialog` with a `DetailExportSource` built from the current request.
  - **Row tap:** opens the product stock view as before.
- [X] T013 [US1] Rewrite `test/widget/features/inventory/stock_list_screen_test.dart` for US1:
  - the columns with and without cost;
  - "Sin costo" for an uncosted row;
  - "Todos" adds Almacén;
  - the KPI row and scope line, and their absence without cost;
  - the total row;
  - the product filter narrows the request;
  - the sort keys;
  - paging;
  - the export dialog opens with the stock source;
  - a row opens the product view;
  - an `ErrorBanner` from a code;
  - a branch-scoped user's "Todos" sending no warehouse filter (the server scopes it).

**Checkpoint**: US1 works on its own.

---

## Phase 4: User Story 2 — A past day (Priority: P1)

**Goal**: Al día shows any day from 2025-02-07. Apartado and Disponible read "—", and an earlier day shows the history message.

**Independent Test**: set 2025-06-30, then 2025-02-01, and compare with the server.

- [X] T014 [US2] Add the Al día control (`stock_as_of`) to the filter panel: a date picker bounded by `kStockHistoryStart` and today, with "Hoy" clearing it. Add the day to the filter-row summary (`stock_selection`, `FactStripRow`, date in mono).
- [X] T015 [US2] In `stock_list_screen.dart`:
  - show "—" for null `reserved` and `available`;
  - for `isBeforeHistory`, show `ListMessageView` (`stock_before_history`) with the formatted start date, and send no list, count or KPI request;
  - make the scope line use the chosen day.

  Add widget tests for:
  - the "—" cells;
  - the history message with no requests;
  - "Hoy" clearing `al` from the URL;
  - a server `analytics.before_history` showing the same message.

**Checkpoint**: US1 and US2 work.

---

## Phase 5: User Story 3 — Quick views (Priority: P1)

**Goal**: the chips Todo, Por reabastecer, Agotados, Sin movimiento, Lentos and Sin costo, with server counts. One tap filters the list.

**Independent Test**: each chip's count equals the server's flag total, and its list holds only that flag's pairs.

- [X] T016 [US3] In `stock_list_controller.dart`, make the chosen view drive the list: the page provider sends the view's flag, and a view change resets the page. Run build_runner. Add unit tests:
  - each view's flag in the list request;
  - a view change asks for the list only, with no counts or KPIs re-asked.
- [X] T017 [US3] Add the chip row (`stock_views`, `ChoiceChip`s `stock_view_<value>`) below the filter row in `stock_list_screen.dart`:
  - a label with its count, or without the number while loading or on failure;
  - selecting a chip writes `vista` and resets the page;
  - the empty view shows "No hay productos en esta vista." (`stock_view_empty`).

  Add the `// §VI exception: see plan.md Complexity Tracking` comment. Show the row labels (Agotado in error colour, "· lento", a below-reorder highlight) through `StockRowLabels`. Add widget tests for:
  - the counts;
  - the chip filtering the request with its flag;
  - Sin costo absent without cost;
  - the labels in Todo and in a chip's view;
  - the empty view;
  - a `vista` deep link.

**Checkpoint**: all Existencias stories (US1–US3) work.

---

## Phase 6: User Story 4 — Valued kardex (Priority: P1)

**Goal**: Kardex reads the analytics kardex, with server paging, no day cap, the in/out cards, the cost card, Saldo valor and export.

**Independent Test**: a product over a year: the opening, two pages of rows and the closing equal the server's, and the second page's balance continues the first.

- [X] T018 [US4] Replace `lib/features/inventory/presentation/kardex/kardex_controller.dart` with:
  - `kardexPageProvider(KardexAnalyticsSelection)` (50 per page);
  - `kardexTotalsProvider` (the selection without its page).

  Run build_runner. Rewrite `test/unit/features/inventory/kardex_controller_test.dart`:
  - the skip for page 2;
  - totals asked once per range;
  - no request for incomplete, reversed or before-history selections.
- [X] T019 [P] [US4] Update the kardex filter's range picker: its first date is `kStockHistoryStart`, and there is no maximum length. Remove the "too long" message and its l10n key use (keep the key if 071's other screens use it).
- [X] T020 [US4] Rebuild `kardex_screen.dart`'s body, following [contracts/ui-contract.md](contracts/ui-contract.md):
  - **Cards** (`kardex_summary`): Saldo inicial, Entradas, Salidas and Saldo final, plus Costo unitario actual with cost. Its `// simplified:` comment for in/out names mbe-api#387.
  - **Table** `kardex_table`:
    - Fecha (mono), Origen (`kardexSourceLabel`);
    - Documento ("{tipo} {número}" via `entityRef`, linked by `kardexDocumentRoute` with a ref built from type and id; sales orders through `orderLinkTargetProvider`);
    - Entrada, Salida and Saldo;
    - Saldo valor (cost only, empty when null).
  - **Pagination:** `CatalogPagination`, server-side.
  - **Exportar…** (`kardex_export`) with `KardexExportSource`.
  - **States:** the before-history message, reversed, incomplete, and empty with the cards shown.

  Check that the product stock view's "Ver kardex" still lands on a ready selection.
- [X] T021 [US4] Rewrite `test/widget/features/inventory/kardex_screen_test.dart`. Keep 071's still-valid cases (selection prompt, reversed, document links, rights) and cover:
  - the cards from the page and the totals;
  - the cost card and Saldo valor, and their absence without cost;
  - "Sin costo" with a null unit cost;
  - page 2 asking skip 50;
  - a two-year range accepted;
  - before history;
  - the export source;
  - an `ErrorBanner` with the localized `facility.other_facility` message for another branch's warehouse in the address.

**Checkpoint**: the MVP (US1–US4) is complete.

---

## Phase 7: User Story 5 — Movements summary in Explorar (Priority: P2)

**Goal**: Explorar names movement types, and a ready-made report opens movements by sucursal × tipo.

**Independent Test**: open the report. The rows are named types, and the units match the server's query.

- [X] T022 [P] [US5] In `lib/features/analytics/presentation/explore/explore_table.dart` (and the chart's axis labels in `explore_chart.dart`), when a row key's dimension is `movement_type`, label it with `kardexSourceLabel(l10n, int.parse(value))`, falling back to the server label on a parse failure. Add a widget test.
- [X] T023 [US5] Add `ReportGroup.inventario` and the `movements_summary` entry to `lib/features/analytics/domain/ready_reports.dart`, with its title in `readyReportTitle`:
  - an `ExploreTarget` with `movement_documents`, `units_in` and `units_out`;
  - dimensions `facility` and `movement_type`;
  - the period Mes pasado.

  Add `reportGroupTitle`'s case, and the group's place in `groupReports` (after Utilidad). Add tests in `test/unit/features/analytics/ready_reports_test.dart`.

---

## Phase 8: User Story 6 — Reportes Inventario group (Priority: P2)

**Goal**: the eight inventory reports, each listed only when the user can open its target.

**Independent Test**:
- as admin, all eight;
- as `qa071s`, the four stock chips without Existencias valorizadas and Rotación;
- as `qa071k`, Kardex.

- [X] T024 [P] [US6] Add `ScreenTarget({required String location, required bool Function(AccessControlService) gate})` to the sealed `ReportTarget` in `ready_reports.dart`, with empty `needs`. Make `ReadyReport.listed` honour its gate.
- [X] T025 [US6] Add the remaining seven entries of research R8 to `kReadyReports`:
  - `stock_valued`, `stock_reorder`, `stock_outs`, `stock_dead` and `stock_slow` as `ScreenTarget`s on the Existencias path with their `vista`, gated on 67, with `stock_valued` also on `holdsCost`;
  - `kardex` (32);
  - `stock_turnover`: an `ExploreTarget` with `turnover` and `days_of_inventory` by `facility` over the last 12 months.

  In `lib/features/analytics/presentation/reports/reports_screen.dart`'s `_open`, push a `ScreenTarget`'s location. Add tests:
  - unit: the listing per rights for admin, 67 only, 32 only, and none;
  - widget (`test/widget/features/analytics/reports_screen_test.dart`): the group shows, and tapping Por reabastecer lands on Existencias with the chip selected (SC-003).

---

## Phase 9: User Story 7 — Explorar taps for movement, dead and slow (Priority: P2)

**Goal**: these cells open their lists, and the drill-down shows movements.

**Independent Test**: tap units in by warehouse, and Sin movimiento by warehouse. The lists' sums equal the cells.

- [X] T026 [P] [US7] In `lib/features/analytics/domain/detail_query.dart`, make `canOpenDetail(movements)` require 32 or 99 read. In `lib/features/analytics/presentation/detail/detail_columns.dart`:
  - add `movements` to `kBuiltDetailKinds`;
  - add its columns (fecha, documento, origen via `kardexSourceLabel`, almacén, producto, cantidad signed);
  - add its sums (units in, out, net).

  Add unit and widget tests for the columns and the rights.
- [X] T027 [US7] In `lib/features/analytics/domain/measure_detail.dart`, add research R7's rows to `kMeasureDetail`:
  - `units_in`, `units_out` and `movement_documents` → `movements`, where `movement_documents` doesn't reconcile;
  - `dead_stock_*` → `stock`/`dead`;
  - `slow_stock_*` → `stock`/`slow`.

  Extend `test/unit/features/analytics/measure_detail_test.dart`, and add a widget case to the Explorar table test that a dead-stock cell opens the stock list with the `dead` flag.

---

## Phase 10: User Story 8 — Phone width (Priority: P2)

**Goal**: both screens are fully usable at phone width and at the largest text size.

**Independent Test**: at a 390-wide window with the largest text, there is no overflow and every action is reachable.

- [X] T028 [US8] Build the compact tier in `stock_list_screen.dart`:
  - the chips in one sideways-scrolling row;
  - KPIs wrapping two by two;
  - Apartado and Por recibir hidden as in 071;
  - Exportar as an icon button;
  - the table scrolling inside itself with Código frozen.

  Use core's compact breakpoints.
- [X] T029 [US8] Build the compact tier in `kardex_screen.dart`: the cards wrap two by two, and the table scrolls inside itself.
- [X] T030 [US8] Update `test/widget/features/inventory/stock_kardex_large_text_test.dart` (and fix its known unnecessary import only if this task touches that line) to cover both screens at the compact width and the largest text, with chips, KPIs and the total row. Add `test/golden/inventory_analytics_golden_test.dart` with `expectGoldenMatrix` for Existencias (Todo with cost) and Kardex (with cost), regular and compact. Restore the failure directories after the run.

---

## Phase 11: Polish & cross-cutting

- [X] T031 [P] Extend `test/integration/stock_kardex_live_test.dart` (live, on its own). Cover:
  - **Result** (2026-12-17): 11 steps pass against the dev API. Fixtures are found at run time (admin's warehouse W12, busiest product 18812). The list sums equal the KPI query; every chip count equals its list total; kardex page 2 continues page 1; 700 + 79,746 − 80,446 = 0 = closing; `qa071k` and `qa071s` get no cost keys; both before-history refusals return `analytics.before_history`; the movements summary by facility equals the movements detail sums. 071's stock-list and kardex cases were dropped with their repositories; the product stock view case was kept.
  - admin: the list sums equal the KPI query;
  - each chip's count equals its list's `total`;
  - kardex page 2 continues page 1's balance;
  - opening + in − out = closing;
  - `qa071s`: no value keys;
  - `qa071k`: kardex without `unit_cost`;
  - a before-history refusal;
  - the movements summary: Explorar's `units_in` and `units_out` by facility for last month equal the `movements` detail's sums for the same facility and period (SC-001).
- [X] T032 [P] Extend `integration_test/stock_kardex_quickstart_test.dart` (macOS, `caffeinate -dims`). It should:
  - **Result** (2026-12-17): 6 steps pass on macOS in about 30 s. The test opens Existencias, picks Por reabastecer (21 rows, `vista=reabastecer`), sets 2026-12-01 ("—" shown), opens a row's kardex, pages it (widening to 365 days through the address when the row has one page), and opens Reportes › Inventario › Kardex.
  - open Existencias;
  - pick Por reabastecer;
  - set a past day;
  - open a row's kardex;
  - page it;
  - open Reportes › Inventario › Kardex.
- [X] T033 Run the final checks and write a **Result** line under this task:
  - **Result** (2026-12-17): `flutter analyze` clean. The unit, widget, contract and helper suites pass without the `.env` defines: 9,393 tests. Goldens: the 8 new inventory goldens pass; the 38 failures are the known machine drift on this Mac (mbe-ui#209) and the core-widgets coverage check, whose listed files all predate this branch. The live and device tests pass on their own (T031, T032). The guard greps over changed lib files find no `NumberFormat`, `DateFormat`, `toStringAsFixed` or `double.parse`, and no new spacing literal.
  - `flutter analyze`;
  - `dart format` on the changed files;
  - the guard tests (formatting, l10n parity, catalog coverage, serializers guard);
  - the unit, widget and golden suites without the `.env` defines;
  - the live and device tests on their own.

  Grep the changed files for `NumberFormat`, `DateFormat`, `toStringAsFixed`, `double.parse` on server figures, and spacing literals. Update plan.md's "Found during implementation" if anything new turns up.
- [X] T034 Manual walkthrough (quickstart steps 1–12) on desktop, web and phone, tracked in mbe-ui#488 (label `test`). Tick this task when the issue closes, with a **Coverage** note. **Result (2026-12-27, mbe-ui#488):** all the checks ran on Chrome and an Android phone, largest text size included; the problems found were filed. See Coverage notes below.

---

## Dependencies & execution order

- **Setup (T001–T002)** → **Foundational (T003–T008)** → the stories.
- **US1 (T009–T013)** comes before US2 and US3, which extend its screen.
  - **US2 (T014–T015)** and **US3 (T016–T017)** are sequential on `stock_list_screen.dart`.
  - **US4 (T018–T021)** is independent of US1–US3 after the foundation.
- **US5 (T022–T023)**, **US6 (T024–T025)** and **US7 (T026–T027)** need only the foundation, except that US6's chip entries need US3's `vista`. US5's T023 adds the group that T025 fills, so do T023 before T025.
- **US8 (T028–T030)** comes after US1–US4.
- **Polish (T031–T034)** comes last.

## Parallel examples

- **After T004 and T003:** T005 (entities) runs while T007 (errors) and T008 (export source) run.
- **After the foundation, two lanes:**
  - Existencias: T009 → T010 → T011 → T012 → T013 → T014 → T015 → T016 → T017;
  - Kardex: T018 → T019 → T020 → T021.

  The analytics lane (T022, T024, T026) runs beside both: different files, no build_runner except where noted.
- **Polish:** T031 and T032 together.

## Implementation strategy

- **MVP:** US1–US4. Existencias valued with chips and a past day, plus the valued kardex. It replaces 071's two screens.
- **Then:**
  - US6 and US5 (Reportes);
  - US7 (Explorar taps);
  - US8 (phone tier and goldens).
- **Each checkpoint is demoable** against quickstart.md.

## Coverage notes (T034, 2026-12-27)

- **Ran:** Existencias and Kardex with and without cost, quick views, past days, Documento links, Reportes › Inventario, Explorar taps, exports, English, reload and the phone steps.
- **Not checked:** a full two-year Kardex range, since the history starts on 2025-02-07; macOS by hand.
- **Follow-ups:** #580–#589. Every follow-up in mbe-ui is fixed and closed, as are mbe-api#422–#425.
- **Canvas, Existencias:** one chip for Por reabastecer and Bajo reorden, no "Mostrar sin existencia" or "Guardar vista", totals in a strip without Apartado, Disponible or Por recibir.
- **Canvas, Kardex:** no unit cost column (the current cost is on a card), and no money value on Entradas and Salidas.
