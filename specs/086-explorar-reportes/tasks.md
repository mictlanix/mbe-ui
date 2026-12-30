---
description: "Task list for 086-explorar-reportes"
---

# Tasks: Explorar and Reportes (report builder and index of ready-made reports)

**Input**: Design documents from `specs/086-explorar-reportes/`

**Prerequisites**: plan.md, spec.md (with its Clarifications), research.md (R1–R19), data-model.md, contracts/ui-contract.md, contracts/repository.md, contracts/error-messages.md, quickstart.md. The canvas artboards Explorer and Reports stand in for wireframes. Spec 085's `lib/features/analytics/` and its tasks are the precedent for most structure here.

**Tests**: The constitution's quality gates require tests, so test tasks sit inside each story, after the code they cover.

**Organization**: Grouped by user story (US1–US6, spec.md). US1 (Explorar), US2 (Reportes) and US3 (drill-down) are P1 and together are the MVP. US4 (address and export), US5 (Tablero) and US6 (phone width) are P2. Phase 2 holds what two or more stories share.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallelizable (different files, no dependency on an incomplete task)
- **[Story]**: US1 Explorar · US2 Reportes · US3 drill-down · US4 address and export · US5 Tablero · US6 phone width

## Cross-story notes

- **Shared files.** Do these sequentially, not in parallel:
  - `lib/features/analytics/presentation/explore/explore_result_view.dart`: T017 (US1) creates it. T022 (US2) adds the "needs a choice" state, T026 (US3) adds the cost-coverage link, and T030 (US4) checks the address notes.
  - `lib/features/analytics/presentation/explore/explore_table.dart`: T016 (US1) creates it with no taps. T026 (US3) adds cell and row taps.
  - `lib/features/analytics/presentation/explore/explore_screen.dart`: T011 creates a stub, T018 (US1) builds it, T029 (US4) adds Exportar…, and T032 (US6) adds the compact layout.
  - `lib/features/analytics/presentation/reports/reports_screen.dart`: T011 creates a stub, T021 (US2) builds it, and T032 (US6) checks its compact layout.
  - `lib/features/analytics/presentation/detail/detail_filter_sheet.dart`: only T023 (US2) touches it.
  - `lib/features/analytics/presentation/export/export_dialog.dart` and `export_tracker.dart`: only T028 (US4) touches them.
  - `lib/app/router/app_router.dart` and `lib/core/navigation/nav_destinations.dart`: only T011 touches them.
  - `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`: T003 adds every key once. If a later task needs another, add it there and run `flutter gen-l10n`. Never hand-edit `lib/l10n/app_localizations*.dart`.
  - `lib/core/errors/localize_problem.dart` and `specs/058-localized-api-errors/contracts/code-scope.tsv`: only T010 touches them.
  - `lib/features/analytics/domain/analytics_family.dart`: only T004 touches it.
  - `lib/features/analytics/domain/dashboard_figures.dart` and `lib/features/analytics/data/analytics_mapper.dart`: T006 and T008 add the result types and mappers. T031 (US5) adds `KpiFigure.drill`.
  - `test/unit/features/analytics/fake_analytics_repository.dart` and `analytics_fixtures.dart`: T008 extends them. Later tasks may add fixtures at the end of the file.
- **Generated code.** After editing a freezed or `@riverpod` file, run `dart run build_runner build --delete-conflicting-outputs` at the repo root. Never run two build_runner processes at once, so tasks that both need it are not marked [P] against each other. Never pass `--build-filter`. If the run drifts unrelated freezed files (doc-only changes), revert them. No client regeneration is needed: `AnalyticsApi` already has `catalog`, `query` and `exports`.
- **Formatting.** Format only the files you changed (`dart format <files>`). Never `dart format .`, and never format `lib/generated/`.
- **Every figure goes through `formattersProvider`** (constitution §V) by the measure's unit, using 085's `formatValue`. No `NumberFormat`, no `DateFormat`, no `toStringAsFixed`, no `double` for server figures: the wire carries decimals as strings. The UI never adds, subtracts or derives a server figure (spec rules). Client-side paging of a received result is display only. Ids and standalone dates in tables are mono.
- **Cost.** Show a cost or margin figure only when the server sent it (FR-014). A measure absent from a row's `values` shows as an empty cell. Never render a zero in its place.
- **Spacing tokens, not literals** (`Theme.of(context).spacing`). No automated guard catches a literal, so check it in review. Charts take colours from `ColorScheme`.
- **Never match or show server prose** (§III). Show refusals through `AppError.localizedMessage` / `ErrorBanner`, which build the text from the error's `code`. Never show the catalog's English `label` or `definition` except as the labelled fallback of R5.
- **Rights.** A missing right means the control is absent, never disabled, except where the spec says "disabled with the reason" (dimensions and the chart view). Cite the system-object number in a comment where a gate is written: Sales family 34/35/36/40/41/47/51/52/53/55/61/62/63, Payments 33/109, Inventory 67/32/99, Receivables 18/46, Payables 19, Fiscal 23/48, Commissions 112, Purchases 20/75, Cost 37/38/39, all-facilities 101, CustomerRefunds 22, SalesOrders 7, Customers, Employees, Suppliers, Products, Labels READ for their pickers.
- **Simplifications.** Any shortcut carries a comment `// simplified: <ceiling>, <what to do when it binds>`. The ones this plan records: a client-side measure → documents map (R8); sort in the panel, not the table headers (R7); client-side paging of the received rows (R7); no filter for brand, model and other dimensions without a picker (R11).
- **Precedents to mirror** (read each file's API before copying):
  - `lib/features/analytics/` (085) for the choice codec, the store, the repository, the labels, the period chips, the filter sheet and the detail screen.
  - `lib/features/accounts/presentation/receivables/receivables_filter_sheet.dart` for the customer, salesperson and facility pickers.
  - `lib/features/accounts/presentation/payables/payables_filter_sheet.dart` for the supplier picker, and `lib/core/widgets/label_multi_picker.dart` for labels.
  - Tests: `test/widget/features/analytics/analytics_harness.dart` and `test/unit/features/analytics/{fake_analytics_repository,analytics_fixtures}.dart`, and `test/golden/golden_harness.dart` (`expectGoldenMatrix`).
- **Test-run traps**: never run the whole suite with the `.env` defines (they flip tests that expect no credentials). Run live and device tests with `--dart-define-from-file=.env.settings --dart-define-from-file=.env` on their own. Device tests need `caffeinate -dims`. Riverpod 3 retries failed providers, so test containers need `retry: (_, _) => null`. Create a shared harness in `setUp`, never once per file. Golden failure PNGs are tracked, so restore `test/golden/failures` and `test/screenshots/failures` after a local golden run (`git checkout -- <dir> && git clean -fdq <dir>`). Timers: use `fakeAsync` or `tester.pump(duration)`, never real waits.

---

## Phase 1: Setup

**Purpose**: a known-good baseline and the data to check against.

- [X] T001 Run `flutter analyze` and the existing tests this feature touches: `test/unit/core/navigation/`, `test/unit/app/router/app_router_test.dart`, `test/unit/core/errors/catalog_coverage_test.dart`, `test/unit/features/analytics/`, `test/widget/features/analytics/`, `test/widget/core/widgets/data_table_view_test.dart`, `test/unit/core/formatting_guard_test.dart` and `test/unit/core/l10n_parity_test.dart`. Record any failure that predates this feature (machine-drift golden failures are known: mbe-ui#209) so it isn't blamed on the new code. Write the result (date, counts) as a **Result** line under this task.
  - **Result** (2026-12-17): `flutter analyze` shows 1 info, the known unnecessary import in `test/widget/features/inventory/stock_kardex_large_text_test.dart` (predates this feature). The 743 tests in the listed suites pass; no golden failure appeared in them.
- [X] T002 Quickstart step 0. As admin (`MBE_POS_*`), call `POST /api/v1/analytics/query` with `{"measures":["net_sales","gross_sales"],"dimensions":["salesperson"],"start":"<1st of this month>","end":"<today>","comparison":"previous_period","top":5}`. Also, as admin, call the query with `{"measures":["on_hand","stock_value"],"dimensions":["warehouse"],"start":"<today>","end":"<today>"}` and `POST /api/v1/analytics/detail` with kind `stock` and the first row's `drill` filters. Record, as a **Result** line, the date, the row count, whether `others` is present, one row's `gross_sales`, whether that stock row's `on_hand` and `stock_value` equal the detail's `sums.quantity` and `sums.value` (if they don't, take stock out of SC-005 and `kMeasureDetail`'s `reconciles`), and the measure keys `GET /analytics/catalog` returns for admin, for `qa085sales` (`MBE_QA085SALES_*`) and for `qanoaccess` (`MBE_TEST_*`). If the catalog's admin measure count differs from the 76 generated `MeasureKey` values, note which keys differ (T010's coverage test needs it). Do not probe credentials by hand, and never print a password.
  - **Result** (2026-12-17, admin `MBE_POS_*`): this month has no sales (0 rows), so the check ran from 2026-09-18 to today: 5 rows, `others` present, first row `gross_sales` 983747.29; from 2025-01-01 the first row is 166507784.45. `totals` is a row (keys: change, change_pct, comparison, drill, keys, share, values). Stock: the first warehouse row has `on_hand` 4.0000 and `stock_value` 128.53, and the `stock` detail's `sums` are quantity 4.0000 and value 128.53, so they match and stock stays in SC-005. Catalogs: admin 76 measures (the same count as the 76 generated `MeasureKey` values); `qa085sales` 10 measures, none sensitive; `qanoaccess` (`MBE_TEST_*`) gets 403 `auth.forbidden`.

---

## Phase 2: Foundational (blocks all user stories)

**Purpose**: strings, domain types, the repository, the error texts and the two routes that every story uses.

- [X] T003 [P] Add every string of [contracts/error-messages.md](contracts/error-messages.md) to `lib/l10n/app_es.arb` and `lib/l10n/app_en.arb`: the nav labels, the 76 measure names (`analyticsMeasure*`, research R5's vocabulary), the 26 dimension names (`analyticsDimension*`), the five grains, the Explorar panel, result and states, the Reportes group titles, about 22 report titles, the search hint, the empty states and the choice dialog, and the drill-down's "Periodo". Add the five error-code messages with their `{max}`, `{given}`, `{measure}`, `{dimension}` and `{sort}` placeholders. Run `flutter gen-l10n`. Keep `test/unit/core/l10n_parity_test.dart` green.
- [X] T004 [P] In `lib/features/analytics/domain/analytics_family.dart`, add `kExploreOnlyFamilyObjects` (commissions: `commissionsBySalesPerson` 112; purchases: `purchasesOrders` 20 and `productsBySupplierReport` 75) and a const `kMeasureFamilyReadPairs` (the READ pairs of `kFamilyObjects` plus the new map; a const literal, because the nav tree is const). `AnalyticsFamily` stays at six, so Tablero is unchanged. Create `lib/features/analytics/domain/explore_catalog.dart`: `ExploreCatalog`, `CatalogMeasure`, `CatalogDimension` with `applies(measure, dimension)`, `disabledReason(dimension, chosenMeasures)` and `measuresByFamily` ([data-model.md](data-model.md)). Add `test/unit/features/analytics/explore_catalog_test.dart` (applies, disabled reason, grouping) and a family-pairs test that `kMeasureFamilyReadPairs` equals the list derived from the maps, as 085 did for `kTileFamilyReadPairs`.
- [X] T005 [P] Create `lib/features/analytics/domain/explore_definition.dart` (freezed): `ExploreDefinition`, `ExploreComparison`, `ExploreFilter`, `ExploreSort`, `StockOptionsChoice` (bounds: velocity 30–365, dead 90/180/365, slow cover 30–730, lead 0–120, cover 1–365), `ExploreView`, `NeedChoice`, `DefinitionNote`, and `ChartShape` with `chartShape` (research R6). Implement `fromQuery(ListQuery, ExploreCatalog?, today)` (total; returns the notes for dropped measures, dropped dimensions and a clamped period), `toQuery()` (leaves out defaults, keys per research R3), `toRequest(today, scope)` (adding `cost_coverage` as a hidden measure when a margin measure is chosen without it, the catalog has it and fewer than 12 are chosen; never written to the URL), `hiddenMeasures`, `toJson`/`fromJson` and `isRunnable`. Reuse `PeriodChoice` and its validation from `dashboard_choice.dart`; do not copy them. Enforce the invariants of [data-model.md](data-model.md) (12 measures, 3 dimensions, no duplicates, sort and filters follow the chosen measures, grain only with `date`). Create `lib/features/analytics/data/explore_definition_store.dart` (SharedPreferences `analytics.explore.<userId>`, `read`/`write`, like `dashboard_choice_store.dart`, plus its provider). Add `test/unit/features/analytics/explore_definition_test.dart` (round trip, defaults left out, unknown keys ignored, measures and dimensions dropped with notes, period clamped, the 13th measure and 4th dimension refused, `chartShape` for each shape, `toRequest` grouping filter values per dimension, `vat` as the enum, `cost_coverage` added hidden with a margin measure and not added at 12 measures or when already chosen) and `explore_definition_store_test.dart`.
- [X] T006 [P] Create `lib/features/analytics/domain/explore_result.dart`: `ExploreResult`, `ExploreRow`, `RowKey` ([data-model.md](data-model.md)), keeping decimals as strings (`String?`: the generated maps are `BuiltMap<String, String?>`) and absent keys absent. `totals` is an `ExploreRow` (the generated `AnalyticsRow`), so it carries share, comparison, change and change % too. `effectiveGrain` comes from the response's `definition.grain`. `coverage` is `totals.values['cost_coverage']`, whether the user chose it or the request added it hidden (U1 of the analysis, FR-013).
- [X] T007 [P] Create `lib/features/analytics/domain/measure_detail.dart`: `MeasureDetail`, the const `kMeasureDetail` (research R8 table: sales, refund and stock measures; everything else absent), `cellTarget(row, measure, definition, access)` and `rowTarget(row, definition, access)` returning a `DetailQuery?`. A line-level dimension (product, brand, model, label) switches orders to lines. Use `canOpenDetail` from `detail_query.dart` for rights. Add `test/unit/features/analytics/measure_detail_test.dart` (every mapped measure's kind and flag, the line-level switch, unmapped measures, Otros and Total rows, no rights, row target only when all mapped cells agree, the filters and period carried).
- [X] T008 Extend the repository and mapper. In `lib/features/analytics/domain/repositories/analytics_repository.dart` add `catalog()` and `query(api.AnalyticsQueryRequest)` ([contracts/repository.md](contracts/repository.md)); keep `createDetailExport` for now (T028 renames it). In `lib/features/analytics/data/analytics_mapper.dart` add `mapExploreCatalog` (skip unknown keys; keep the English label only as the fallback) and `mapExploreResult`. Implement both in `analytics_repository_impl.dart`, and make `measureUnits()` read through `catalog()` so there is one call. Add `exploreCatalogProvider` (keepAlive, reset on session change, `auth.forbidden` → an empty catalog) in `lib/features/analytics/presentation/explore/explore_providers.dart`, and point `measureUnitsProvider` (`dashboard/dashboard_providers.dart`) at it. Extend `fake_analytics_repository.dart` (`catalogResult`, `queryResult`, `queryHandler`, `queryCalls`) and `analytics_fixtures.dart` (`catalogFixture`, `queryResponseJson`, `exploreResultFixture`). Add mapper and repository tests. Run build_runner. Keep 085's repository and dashboard tests green.
- [X] T009 [P] In `lib/features/analytics/presentation/analytics_labels.dart` add `measureLabel(l10n, key, fallback)`, `dimensionLabel(l10n, key, fallback)` and `grainLabel(l10n, grain)` (research R5; fallback catalog label, then raw key). Add `test/unit/features/analytics/measure_labels_test.dart`: every `api.MeasureKey.values`, `api.DimensionKey.values` and `api.Grain.values` has a non-fallback string in both locales, so a regenerated client with a new key fails the test. Needs T003.
- [X] T010 Localize the five codes (research R17). In `lib/core/errors/localize_problem.dart` add `analytics.too_many_dimensions`, `analytics.dimension_not_applicable`, `analytics.sort_invalid`, `analytics.period_not_month_end` and `analytics.stock_options_invalid` to `localizedErrorCodes` and the switch, reading params with `stringParam`/`intParam` and passing `{measure}` and `{dimension}` through T009's `measureLabel` and `dimensionLabel`. In `specs/058-localized-api-errors/contracts/code-scope.tsv` flip those three rows that exist to IN, add the two missing rows (`analytics.period_not_month_end`, `analytics.stock_options_invalid`), and add `POST /analytics/query` to the route column of `analytics.period_invalid`, `analytics.before_history`, `auth.forbidden` and `facility.other_facility`. Keep `catalog_coverage_test.dart` green. Needs T003 and T009.
- [X] T011 Add the two destinations and routes. In `lib/core/navigation/nav_destinations.dart` add `NavBranch.analyticsReports = 47` and `analyticsExplore = 48`, and the destinations `analytics-reports` (`Icons.summarize_outlined`) and `analytics-explore` (`Icons.query_stats`) after Tablero in the `analytics` group, each with `AnyPrivilegeGate(kMeasureFamilyReadPairs)`. In `lib/app/router/app_router.dart` append two `StatefulShellBranch`es (47 `/analytics/reports`, 48 `/analytics/explore`) and put their `_routeGate` clauses before the `/analytics` prefix clause. Add `analyticsReportsPath` and `analyticsExplorePath` to `presentation/analytics_paths.dart`. Create stub `reports/reports_screen.dart` and `explore/explore_screen.dart` (a title only; T021 and T018 build them). Update the tests that hard-code the counts (research R1): `nav_destinations_test.dart` (the group now has three entries; 49 destinations; branches 0..48) and `app_router_test.dart` (49 branches; the new branches' paths and gates; a user with no measure family is redirected home from both). Needs T003 and T004.

**Checkpoint**: strings, domain types, the repository, the error texts and the routes are done. Stories can start.

---

## Phase 3: User Story 1 - Build a report in Explorar (P1)

**Goal**: choose measures, dimensions, period and comparison, and see the server's chart and table for them.

**Independent Test**: as admin, build "Ventas netas and Margen % by Sucursal, Este mes vs. periodo anterior" and compare every cell, the totals and the Otros row with the server's response for the same definition (quickstart step 2).

- [X] T012 [US1] In `lib/features/analytics/presentation/explore/explore_providers.dart` add: `exploreDefinitionProvider` (the definition decoded from the route's `ListQuery` against the catalog, falling back to the stored definition when the URL has no `m` (FR-021a), then to the default: `net_sales` by `date`/`month`, Este mes, previous period, or the catalog's first measure), `exploreResultProvider(api.AnalyticsQueryRequest)` (autoDispose family; only the current key is watched, research R14), and a 400 ms debounce helper for typed fields. Branch scope comes from `accountsScopeProvider`, as in Tablero. Add provider unit tests (default definition, stored definition, no-sales default, superseded request is dropped, debounce with `fakeAsync`). Run build_runner.
- [X] T013 [P] [US1] Create `explore/explore_definition_panel.dart` with the ten sections of [contracts/ui-contract.md](contracts/ui-contract.md) in order, keyed as listed. Reuse `AnalyticsPeriodChips` and the branch picker from Tablero. The measure list is grouped by family, searchable, a checkbox each, capped at 12 with the helper. Dimensions are checkboxes, disabled with their reason (`disabledReason`) and capped at 3 with the helper. Offer only the catalog's grains. VAT shows only when a chosen measure is VAT-affected, and the inventory options only when an inventory measure is chosen, with the bounds from T005 and refusal text for out-of-bound values. "Ordenar por" lists only the chosen measures and dimensions. The panel is a pure view: it takes an `ExploreDefinition` and calls `onChanged`.
- [X] T014 [P] [US1] Create `explore/explore_filter_section.dart` (research R11): one row per filterable dimension that applies to the chosen measures, among customer, salesperson, product, supplier, warehouse, label and payment method (not facility: the panel's Sucursal sets it), each shown only with its picker's list right. "Agregar" opens its picker (`CatalogEntityPicker`, `LabelMultiPicker` for labels, a dropdown for the payment method); each pick adds an `AppliedFilterField` chip with `onRemove`. Chips decoded from an address resolve names through the existing display-name providers (facility, employee, warehouse; a facility chip can arrive from an address or a row) and by-id reads with the `entityRef` fallback for customer, product, supplier and label. Chips of a dimension without a picker (from an address) show and can be removed, but cannot be added.
- [X] T015 [P] [US1] Create `explore/explore_chart.dart`: from `ChartShape` and the result, build `AnalyticsLineChart` (every chosen measure of the first measure's unit, plus the first measure's comparison series), `AnalyticsBarChart` (first measure, with the Otros bar) or `HeatmapChart` (weekday 1–7 Monday first, hour 0–23), formatting through callbacks and `formatValue`. Date labels use the server's row labels. `none` builds nothing.
- [X] T016 [P] [US1] Create `explore/explore_table.dart`: `DataTableView<ExploreTableRow>` with one leading column per dimension (the server's label, "Sin valor" for a null key), then per measure the value, the share when sent, and the comparison and change when a comparison is chosen, all formatted by unit (`change_pct` as a percentage, ratio changes through `percentPoints`). Append the Otros row (unless `showOthers` is off) and a bold Total row from `totals`, with its share, comparison and change like any row; neither gets a tap. A null figure shows an empty cell, never zero. Measures in `hiddenMeasures` get no column. A measure absent from every row and from `totals` gets no column. Page the received rows 50 at a time with `CatalogPagination`; Total shows on every page and Otros on the last. No taps yet (T026).
- [X] T017 [US1] Create `explore/explore_result_view.dart`: the view tabs (the heatmap tab only for that shape; "Gráfica y tabla" disabled with the reason when no chart fits, opening on "Solo tabla"), the scope line (period, comparison period, branch, VAT, as-of through `formattersProvider`), the notes as `InfoBanner`s (overlapping; cost coverage with the figure from `coverage` and a "Ver partidas sin costo" action wired in T026; commissions grain raised, from `effectiveGrain`; dropped and clamped notes from the definition), then the chart and table. Handle the states of the contract: no measure, loading, updating (previous result plus `LinearProgressIndicator`), empty (with the before-history text), error (`ErrorBanner` with Reintentar; the definition stays), no catalog measures. Needs T015 and T016.
- [X] T018 [US1] Build `explore/explore_screen.dart` over the T011 stub: title row, the definition panel in a left column and the result in the rest (Expanded and Medium; T032 adds Compact). Every change in the panel writes the new definition to the URL with `context.replace` and to the store, and reloads through `exploreResultProvider`. Needs T012, T013, T014 and T017.
- [X] T019 [US1] Add widget tests in `test/widget/features/analytics/explore_screen_test.dart` using `AnalyticsHarness`: panel lists the catalog's measures by family with Spanish names and the search filters them; changing a measure, dimension or period calls the fake repository with the matching request; the 13th measure and 4th dimension are disabled with their helpers; a dimension a chosen measure rejects is disabled with the reason, and the other way round; the grain offers only the catalog's grains and only with Fecha; top N accepts 1–100 and the Otros toggle hides the row; sort lists only chosen keys and the request carries the server's sort string; VAT and inventory options show only when they apply; the result shows rows, share, comparison, change, Otros and Total exactly as the fake sent them; a result with no cost keys shows no cost column; the overlap, coverage and grain notes (the coverage note shows for Utilidad bruta chosen alone, with no Cobertura de costo column); every state of the contract; a rapid second change shows only the second result. Extend `AnalyticsHarness` with a `commissionsOnly` preset if a test needs it. Needs T018.

**Checkpoint**: Explorar builds and shows reports. This is a mid-branch checkpoint.

---

## Phase 4: User Story 2 - Open a ready-made report (P1)

**Goal**: find a report by name and open it already set up.

**Independent Test**: open each report as admin and confirm it opens Explorar (or the documents list) with its definition and the server's result (quickstart step 6).

- [X] T020 [P] [US2] Create `lib/features/analytics/domain/ready_reports.dart`: `ReadyReport`, `ReportGroup`, `ExploreTarget` and `DocumentTarget`, and the const `kReadyReports` with every entry of research R9's table (ids stable, kept for spec 8; a template carries no period except "Resumen de ventas por mes", which sets Este año), `listed(catalog, access)` (every measure in the catalog; the picker rights for a needed choice: Customers READ for customer, Employees READ or administrator for salesperson; `canOpenDetail` for a document list) and `matches(query, l10n)` (accent- and case-insensitive over the localized title). Add `test/unit/features/analytics/ready_reports_test.dart`: each definition validates against a full catalog, profit reports are absent without cost measures, a choice report is absent without its picker right (clarification Q2), a document list follows `canOpenDetail`, a group with nothing listed is hidden, and the search matches across groups.
- [X] T021 [US2] Build `reports/reports_screen.dart` over the T011 stub: `CatalogFilterBar` with search only, a card per listed group with `ListTile`s and chevrons (keys of the contract), "Ningún reporte coincide con «…»" and "No tienes reportes disponibles". Opening an Explorar report goes to `/analytics/explore?<definition>` (with `need=` when it asks for a choice). Opening "Partidas vendidas" goes to `/analytics/detail?kind=lines` for Este mes. Create `reports/report_choice_dialog.dart` (`ResponsiveDialog`, customer and salesperson pickers each shown by its gate, "Ver pedidos" enabled when one is set) for "Pedidos de un cliente o vendedor", opening `/analytics/detail?kind=orders` with that filter. No Favoritos or Mis vistas tabs (FR-025). Needs T011 and T020.
- [X] T022 [US2] In `explore_result_view.dart`, add the "needs a choice" state (FR-018): while the definition's `needs` has a dimension with no filter, show "Este reporte necesita un cliente / un vendedor" with the matching picker inline, send no request, and when the user picks, add the filter chip and clear the need. Needs T017 and T021.
- [X] T023 [US2] In `detail/detail_filter_sheet.dart`, when the `DetailQuery` has no `alert`, add a "Periodo" section (the presets and custom range of `PeriodChoice`, five-year limit, validation as Tablero) whose apply replaces `from` and `to` and resets `page`. An alert's drill-down is unchanged. Keys `detail_period_*`. Add the widget test to `test/widget/features/analytics/analytics_detail_screen_test.dart` (or the file 085 used): the section shows only without an alert, applying it changes the request's dates and page, an invalid range is refused.
- [X] T024 [US2] Add `test/widget/features/analytics/reports_screen_test.dart`: the three groups and their items for admin; profit reports hidden without cost measures; a group disappears when empty; search across groups and the no-match message; a choice report hidden without its picker right; tapping a report goes to the expected Explorar URL (measures, dimensions, `need`); the document-list reports go to the drill-down, with the dialog for orders; no Favoritos or Mis vistas; `qanoaccess` is redirected home. Add an Explorar test for the need-choice state (no request until chosen). Needs T021, T022 and T023.

**Checkpoint**: Reportes works. US1 and US2 together are the core of #89, #91 and #93.

---

## Phase 5: User Story 3 - See the documents behind a row (P1)

**Goal**: open the documents behind a result cell or row.

**Independent Test**: in "Ventas brutas by Cliente, Este mes", open a customer's row and confirm the sold lines' sum equals the row's value (quickstart step 5).

- [X] T025 [US3] Add the optional `bool Function(T item)? rowTappable` to `DataTableView` in `lib/core/widgets/data_table_view.dart` (rows returning false get no tap, no hover cursor and no chevron; null keeps today's behaviour). Add tests to `test/widget/core/widgets/data_table_view_test.dart`: default unchanged, a false row ignores taps and shows no chevron.
- [X] T026 [US3] In `explore_table.dart`, wire the targets of T007: each measure cell with a `cellTarget` is a tap target (`explore_cell_<row>_<measure>`), and the row is tappable through `rowTappable` and `onRowTap` only when `rowTarget` is non-null. Taps `push` `/analytics/detail` with `DetailQuery.toUri`. A cell tap is consumed by the cell and never also fires the row tap. Otros and Total never tap. In `explore_result_view.dart`, wire the coverage note's "Ver partidas sin costo" to `lines` with flag `without_cost` over the definition's period, facility and filters (shown only when `canOpenDetail(lines)` and the user holds cost).
- [X] T027 [US3] Add widget tests in `explore_screen_test.dart`: tapping a Ventas brutas cell pushes the detail URL with kind `lines`, the row's filters, the period, facility and VAT; a product-grouped orders cell becomes `lines`; a Devoluciones cell opens `refunds` and the Ventas netas cell opens orders (clarification Q3); a row whose mapped cells agree opens by tapping anywhere, and tapping one of its cells opens only once; an unmapped measure's cell, Otros and Total are inert and show no chevron; a user without SalesOrders READ gets no taps on sales cells; the coverage link opens the uncosted lines. Needs T026.

**Checkpoint**: the MVP (US1–US3) is complete.

---

## Phase 6: User Story 4 - Share, reopen and export a report (P2)

**Goal**: an address rebuilds the report, and the result exports.

**Independent Test**: build a report, copy the address, open it as the same user and as one with fewer rights, then export XLSX (quickstart steps 8 and 9).

- [X] T028 [US4] Generalise the export plumbing (research R15). In `domain/export_job.dart` add the sealed `ExportSource` (`DetailExportSource`, `QueryExportSource`) with equality, `toRequest(format)` and the query file name `explorar-<fecha>.<ext>`. Rename `createDetailExport` to `createExport(ExportSource, ExportFormat)` across the repository, its impl, the fake and the callers. Key `ExportTracker` by `ExportSource`. Make `showAnalyticsExportDialog` take an `ExportSource`, disabling PDF with the limit text when a query result has more than 2,000 rows. Migrate the drill-down's export action and every 085 test to the new signatures; 085's behaviour must not change. Run build_runner.
- [X] T029 [US4] Add "Exportar…" (`explore_export`) to the title row in `explore_screen.dart`, enabled when a result is shown, calling `showAnalyticsExportDialog` with a `QueryExportSource` of the resolved request and the scope line. Add widget tests: the dialog offers the three formats, PDF is disabled above 2,000 rows, a small export saves at once and a large one shows the background notice, and the request carries the definition. Needs T028 and T018.
- [X] T030 [US4] Add address tests in `explore_screen_test.dart` and `explore_definition_test.dart`: any panel change rewrites the URL, and opening that URL rebuilds the same definition and result; an address naming a measure or dimension the user can't see (a `qa085sales` catalog) drops it and shows the note while the rest loads; an unknown key is ignored silently; a period in the future or before 2025 is clamped with the note; the stored definition is used only when the URL has no measure; a scoped user's own branch is forced. Fix whatever these find in T005 or T017.

**Checkpoint**: reports are shareable and exportable.

---

## Phase 7: User Story 5 - Go from a Tablero figure to its report (P2)

**Goal**: tapping a KPI card opens Explorar with its definition.

**Independent Test**: tap each Tablero KPI as admin and confirm Explorar's total equals the card (quickstart step 10).

- [X] T031 [US5] Add `drill` (`ExploreDefinition?`) to `KpiFigure` in `domain/dashboard_figures.dart` and build it in `mapKpi` from `api.AnalyticsKpi.drill` (research R16: one measure, no dimensions, the drill's own dates as a custom period; null when the measure key is unknown). The mapper stays pure. In `dashboard/family_section.dart`, which has the `DashboardChoice`, swap the custom period for Tablero's preset when the drill's dates equal its resolved period, and set `KpiTile.onTap` when the tile has a drill, the user passes `kMeasureFamilyReadPairs` and the measure is in the catalog, going to the Explorar URL with `context.go`. Add tests: the mapper for each KPI shape (including `collected_today`), the preset kept when dates match and a custom range when they don't, tiles are tappable only under those conditions, a tap opens Explorar with the measure, period, facility and comparison, and going back leaves Tablero's choices unchanged. Update 085's tests that assert KPI cards are not tappable.

**Checkpoint**: Tablero and Explorar are linked.

---

## Phase 8: User Story 6 - Use all of it on a phone (P2)

**Goal**: both screens are fully usable at phone width and the largest text size.

**Independent Test**: run quickstart steps 2, 5 and 6 at phone width and the largest text size without zooming or sideways page scrolling (step 11).

- [X] T032 [US6] Build the Compact tier of `explore_screen.dart` (research R18): the result fills the screen, with a one-line summary button (`explore_summary`: measures, "por" dimensions, period and comparison, ellipsized, full text in the tooltip) above it that opens the definition panel in a sheet through `showCatalogFilterSheet`, with Aplicar and Limpiar; changes in the sheet apply together on Aplicar. The table keeps the frozen first column and scrolls sideways inside itself, and the page never does. Check `reports_screen.dart` at compact width (a single column of cards). Reuse the compact breakpoint from `core/`.
- [X] T033 [US6] Add compact and large-text widget tests for both screens at the harness's phone and desktop sizes, with text scale 2.0: the summary line shows, the sheet applies, the table scrolls inside itself with its first column fixed, no overflow or clipped text on Explorar (panel, result, notes) or Reportes. Needs T032.

**Checkpoint**: all six stories are done.

---

## Phase 9: Polish and cross-cutting

- [X] T034 [P] Live test `test/integration/explore_live_test.dart` (read-only; `--dart-define-from-file=.env.settings --dart-define-from-file=.env`), following `analytics_live_test.dart`: as admin, run every Explorar entry of `kReadyReports` (SC-002) and check the decoded table equals the response (cells, totals, Otros, share, change); check that a direct-sum measure's drill-down `sums` equals its row for a sales measure and for the stock measures T002 confirmed (SC-005); check the `qa085sales` catalog has no sensitive measure and its profit reports are not listed (SC-003); check `qanoaccess` gets an empty catalog or `auth.forbidden`. Skip, with a printed reason, anything the tenant has no data for.
  - **Result** (2026-12-17, with the `.env` defines): 1 test, 23 checks, all pass; it skips cleanly without the defines. SC-002: all 19 Explorar entries of `kReadyReports` decode exactly as the server sent them (last 180 days; `sales_by_month` keeps Este año; the two choice reports used the top customer and salesperson). SC-005: `gross_sales` by customer equals the `lines` detail `sums.amount`, and `on_hand` and `stock_value` by warehouse equal the `stock` detail, for the top 3 rows each. SC-003: `qa085sales` has 10 measures, none sensitive, no profit report listed. `qanoaccess` gets `auth.forbidden`. **Server finding:** the query ignores `grain` for the `date` dimension. Month, week and day all return the same 244 daily rows for 2026, while `definition.grain` echoes what was asked, so "Resumen de ventas por mes" shows days until mbe-api fixes it. The brand dimension also returns different capitalisations of one brand's label from one request to the next.
- [X] T035 [P] Add `test/golden/analytics_explore_golden_test.dart` with `expectGoldenMatrix`: Explorar (chart and table, table only, heatmap) and Reportes at Expanded and Compact. Generate the goldens on the machine CI will use if known; otherwise note the local drift (mbe-ui#209) and restore the failure directories after the run.
- [X] T036 Write `integration_test/explore_quickstart_test.dart` (macOS device test): sign in as admin, build a report, open a report from Reportes, tap a cell into the drill-down, copy the address and reopen it, and tap a Tablero KPI. Run it with `caffeinate -dims` and the `.env` defines. Record the result as a **Result** line (passed, failed, skipped and why).
  - **Result** (2026-12-17): passed on macOS as admin (`MBE_POS_*`): 1 test, 5 steps passed, 1 skipped, 40 s. Built Ventas brutas por Cliente for Este año. Opened `sales_by_salesperson` from Reportes. Tapped a Ventas netas cell into the orders drill-down, whose sum equals the cell, and came back to the same address. Reopened the copied address: all 52 cells are identical. Tapped the Tablero Ventas netas KPI into Explorar. Skipped on purpose: limited accounts, export, phone width and large text, which T034, the widget tests and T038 cover.
- [X] T037 Final checks: `flutter analyze` (only the one pre-existing info from T001); `dart format` on the changed Dart files only; guard greps (no `NumberFormat`, `DateFormat`, `toStringAsFixed`, literal spacing or hard-coded `Text('…')` under `lib/features/analytics` and the new widgets; `formatting_guard_test`); run the new and touched suites without the `.env` defines (`test/unit/features/analytics`, `test/widget/features/analytics`, `test/unit/core/navigation`, `test/unit/app/router`, `test/unit/core/errors`, `test/widget/core/widgets/data_table_view_test.dart`, l10n parity), then the whole suite outside `test/golden`; confirm `git status` has no stray files (goldens' failure directories, `.env`). Record the counts as a **Result** line.
  - **Result** (2026-12-17): `flutter analyze` shows only the pre-existing info from T001. `dart format` leaves all 75 changed Dart files unchanged. Guard greps find no `NumberFormat`, `DateFormat`, `toStringAsFixed` or hard-coded text in the changed files. The one `EdgeInsets` literal predates this branch, and `kExplorePanelWidth` (320) is a layout width, not spacing. The suite outside `test/golden`, without the `.env` defines, ran 9,288 tests: 9,285 passed, 92 skipped, 3 failed. All 3 came from this branch and are fixed. `measure_labels_test.dart` used the raw `standardSerializers` (serializers guard), so it now uses `appSerializers`. The router's two 086 reach tests timed out in `pumpAndSettle`, because the real screens now load the catalog, so they now override it with an empty catalog. The affected files pass again (313 tests). `git status` is clean apart from the commit.
- [X] T038 Manual walkthrough on desktop, web and a phone (quickstart steps 1–11), tracked in mbe-ui#486, like 085's mbe-ui#484. Compare each screen with the canvas artboards Explorer and Reports and record any deviation and its reason. When the issue closes, tick this task and write the Coverage notes at the end of this file. **Result (2026-12-24 to 2026-12-26, mbe-ui#486):** every check passes on Chrome and an Android phone, largest text size included. See Coverage notes below.

---

## Dependencies and execution order

- **Phase order:** Phase 1 → Phase 2 → stories → Phase 9.
- **Phase 2 order:** T003, T004, T005, T006 and T007 run in parallel. T008 needs T004 and T006. T009 needs T003. T010 needs T003 and T009. T011 needs T003 and T004.
- **Stories:**
  - US1 (T012–T019) needs Phase 2. T012 needs T008 and T005. T013, T014, T015 and T016 are independent of each other and need T005, T009 and T012. T017 needs T015 and T016. T018 needs T012, T013, T014 and T017. T019 needs T018.
  - US2 (T020–T024): T020 needs T004 and 085's `canOpenDetail` (`detail_query.dart`). T021 needs T011 and T020. T022 needs T017 and T021. T023 is independent of Explorar and needs only Phase 2. T024 needs T021, T022 and T023.
  - US3 (T025–T027) needs US1. T025 is independent. T026 needs T007, T016, T017 and T025. T027 needs T026.
  - US4 (T028–T030) needs US1. T028 is independent of Explorar. T029 needs T018 and T028. T030 needs T018.
  - US5 (T031) needs T008 and T011, and is independent of Explorar's internals.
  - US6 (T032–T033) needs T018 and T021. T033 needs T032.
- **Shared files** (see the cross-story notes): `explore_result_view.dart` T017 → T022 → T026; `explore_table.dart` T016 → T026; `explore_screen.dart` T011 → T018 → T029 → T032; `reports_screen.dart` T011 → T021 → T032.
- **Polish:** T034 and T035 need every story. T036 needs all of them. T037 and T038 come last.

### Parallel opportunities

- Phase 2: T003, T004, T005, T006 and T007 together; T009 once T003 is done, then T010.
- US1: T013, T014, T015 and T016 together.
- US2: T020 beside US1's panel work; T023 beside everything in US1.
- US3: T025 beside any earlier story.
- US4: T028 beside US1–US3.
- US5: T031 beside US2 and US3.
- Phase 9: T034 and T035 together.

### Requirement coverage

| Requirement | Task |
|---|---|
| FR-001 (menu and access) | T004, T011 |
| FR-002 (from the catalog, every family) | T004, T008, T013 |
| FR-003 (the definition panel) | T005, T012, T013, T019 |
| FR-004 (Spanish measure names, fallback) | T003, T009 |
| FR-005 (disabled dimensions with reasons) | T004, T013, T019 |
| FR-006 (grains) | T013, T019 |
| FR-007 (filters, chips) | T014, T019 |
| FR-008 (every change reloads) | T012, T018, T019 |
| FR-009 (the three views) | T005, T015, T017 |
| FR-010 (table: share, comparison, change, Otros, Total) | T006, T016, T019 |
| FR-011 (server sort) | T013, T019 |
| FR-012 (scope line) | T017 |
| FR-013 (overlap and coverage notes) | T017, T026, T027 |
| FR-014 (no cost without the privilege) | T008, T016, T019, T034 |
| FR-015, FR-016 (drill-down from a row, rights) | T007, T025, T026, T027 |
| FR-017 (the three report groups) | T020, T021 |
| FR-018 (report opens set up; asks for a choice; period) | T021, T022, T023 |
| FR-019 (listing rule) | T020, T024 |
| FR-020 (search) | T020, T021, T024 |
| FR-021 (the definition in the address) | T005, T030 |
| FR-021a (last definition remembered) | T005, T012 |
| FR-022 (export) | T028, T029 |
| FR-023 (Tablero KPI cards) | T031 |
| FR-024 (phone width and large text) | T032, T033 |
| FR-025 (follow the canvas; no later-spec controls) | T021, T024, T038 |
| SC-001 (two taps to a report) | T021, T036, T038 |
| SC-002 (every figure equals the server) | T019, T034 |
| SC-003 (no cost without the privilege) | T019, T024, T034 |
| SC-004 (address reopens identically) | T030, T036, T038 |
| SC-005 (documents list equals the cell) | T027, T034 |
| SC-006 (build a report in under a minute) | T038 |
| SC-007 (phone width) | T032, T033, T038 |

### Implementation strategy

1. **MVP:** Phase 1, Phase 2, US1, US2 and US3. That builds reports, finds them by name and opens the documents behind a cell. It's a mid-branch checkpoint, not a release: sharing and export (US4) and the Tablero link (US5) are what users rely on to take a report away, so they land before the branch merges.
2. **Then** US4, US5 and US6, in any order after US1. US6 comes after the screens it checks.
3. **Finally** Phase 9. T038 stays open until the manual-checks issue closes, as 085's T039 did. The PR says `Closes mictlanix/mbe-roadmap#89`, `#91` and `#93`, and closes mbe-ui#233.

## Coverage notes (T038, 2026-12-24 to 2026-12-26)

- **Ran:** building a report, limits, notes, drill-down, Reportes, rights (`qa085salesnocost`, `qa085salesdetail`), addresses, exports, the Tablero link and the phone steps. The test data was refreshed on 2026-12-26; later checks use November 2026.
- **Not run by hand:** `qanoaccess`, whose refusal the live test covers, and macOS.
- **Follow-ups:** #521–#538 and #541–#543. Every follow-up in mbe-ui is fixed and closed, as are mbe-api#386 and #409–#413.
- **Canvas:** no body title, sort in the panel, at most two line series, the page counter counts Total, no measure counts or tags, no destination label in Reportes, no Favoritos or Mis vistas tabs, no "Programar envío" in Explorar.
