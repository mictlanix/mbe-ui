---
description: "Task list for 088-receivables-customer-360"
---

# Tasks: Receivables analytics and Cliente 360

**Input**: Design documents from `specs/088-receivables-customer-360/`

**Prerequisites**:
- plan.md and spec.md (with its Clarifications);
- research.md (R1–R15) and data-model.md;
- contracts/ui-contract.md and contracts/repository.md;
- quickstart.md.

The canvas artboards "Cuentas por cobrar con antigüedad y cobranza" (`artifacts/analytics-canvas/Receivables.dc.html`) and "Cliente 360" (`artifacts/analytics-canvas/Customer.dc.html`) stand in for wireframes. Where the plan departs from them (one KPI row, the period as a facet), the plan wins. The precedents are spec 083's `lib/features/accounts/presentation/receivables/`, spec 085's drill-down and export, spec 086's Reportes and Explorar, and spec 087's `ScreenTarget`.

**Tests**: The constitution's quality gates require tests, so test tasks sit inside each story, after the code they cover.

**Organization**: Grouped by user story (US1–US7, spec.md).
- **P1 (the MVP):** US1 collection figures, US2 orders behind an aging figure, US3 Cliente 360.
- **P2:**
  - US4 past month-end;
  - US5 Reportes group;
  - US6 Explorar taps;
  - US7 phone width.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallelizable (different files, no dependency on an incomplete task)
- **[Story]**: US1–US7 as above

## Cross-story notes

### Shared files

Do these sequentially, not in parallel:
- **`lib/features/accounts/presentation/receivables/receivables_summary_screen.dart`:** T013 (US1) wires the collection provider, T018 (US2) adds the cell links and Exportar…, T024 (US3) adds the 360 column, and T035 (US7) builds the compact tier.
- **`lib/features/accounts/presentation/receivables/receivables_totals_strip.dart`:** T012 (US1) adds the DSO and CEI tiles and the group entries; T019 (US2) adds the tile taps; T035 (US7) adds the compact strip.
- **`lib/features/accounts/domain/accounts_filter.dart` and `receivables_filter_sheet.dart`:** only T010 (US1).
- **`lib/features/analytics/domain/measure_detail.dart`, `detail_query.dart` and `presentation/detail/detail_columns.dart`:** T015 and T016 (US2) add the `receivables` kind and its columns; T032 (US6) adds the optional filter and the measure mappings.
- **`lib/features/analytics/domain/ready_reports.dart`, `presentation/reports/reports_screen.dart` and `report_choice_dialog.dart`:** T029–T031 (US5) only.
- **`lib/features/analytics/data/analytics_mapper.dart` and `presentation/explore/explore_table.dart`:** T028 (US4) adds range order and labels; T033 (US6) adds the customer link and "Sin agente".
- **`lib/app/router/app_router.dart`:** only T022 (US3).
- **`lib/features/analytics/domain/analytics_family.dart`:** only T004.
- **`lib/features/analytics/domain/export_job.dart`:** only T008.
- **`lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`:** T003 adds every key once, appended in the compact one-line style. Never `json.dump` the whole file. If a later task needs another key, add it the same way and run `flutter gen-l10n`. Never hand-edit `lib/l10n/app_localizations*.dart`.
- **`specs/058-localized-api-errors/contracts/code-scope.tsv`:** only T007.
- **Fixtures and fakes:** `test/unit/features/analytics/fake_analytics_repository.dart` is extended by T005 and T016; later tasks may add fixtures at the end of each file.

### Generated code

- After editing a freezed or `@riverpod` file, run `dart run build_runner build --delete-conflicting-outputs` at the repo root.
- Never run two build_runner processes at once, so tasks that both need it are not marked [P] against each other.
- Never pass `--build-filter`.
- If the run drifts unrelated freezed files (doc-only changes), revert them.
- No client regeneration is needed: `AnalyticsApi` already has `query`, `detail`, the customer route and exports with the `customer` source.

### Formatting

Format only the files you changed (`dart format <files>`). Never `dart format .`, and never format `lib/generated/`.

### Figures

- **Every figure goes through `formattersProvider`** (constitution §V). No `NumberFormat`, no `DateFormat`, no `toStringAsFixed`, and no `double` for server figures.
- **The client never adds, subtracts or derives a figure** (FR-019). Range rows are reordered for display only, never summed.
- Ids and standalone dates in tables and tiles are mono.
- The ranges are the wire values `current`, `1-30`, `31-60`, `61-90`, `90+` (and `overdue`, `1-7`, `8-30`, `31-60`, `60+` for due ranges). Labels come from the app's strings, never from the server's `label`.

### Rights

A missing right means the control or section is absent, never disabled (§IV). Cite the system-object number where a gate is written:
- Sales orders 7;
- Customers 2;
- Customer refunds 22;
- Accounts receivable 18, and 46;
- Cost 37/38/39 (Margen follows what the server sends).

Cliente 360's "can open" check is one helper in analytics' public files (any read pair of the sales or receivables family). The accounts and catalog features import it; nobody copies the rule.

### Simplifications

Any shortcut carries a comment `// simplified: <ceiling>, <what to do when it binds>`. The ones this plan records, each naming mbe-api#388:
- range rows reordered on the client (R6);
- Explorar's customer link in the label cell (R6).

### Precedents to mirror

Read each file's API before copying:
- **083's code:** `receivables_summary_screen.dart`, `receivables_totals_strip.dart`, `receivables_filter_sheet.dart`, `receivable_account_screen.dart`, `accounts_filter.dart`.
- **085's code:** `holdsCost` and `kFamilyObjects` (`analytics_family.dart`), `showAnalyticsExportDialog` and `ExportSource` (`domain/export_job.dart`), `DetailQuery`/`mapDetailPage`, the period chips.
- **086/087's code:** `ready_reports.dart` (`ScreenTarget`, `ExploreTarget`), `reports_screen.dart`, `explore_table.dart`, `measure_detail.dart`; 087's `KpiTileRow.twoUpWidth` and compact one-page scroll.
- **Tests:** `test/widget/features/analytics/analytics_harness.dart`, `test/widget/features/accounts/` harnesses, and `test/golden/golden_harness.dart` (`expectGoldenMatrix`).

### Test-run traps

- Never run the whole suite with the `.env` defines (they flip tests that expect no credentials). Run live and device tests on their own with `--dart-define-from-file=.env.settings --dart-define-from-file=.env`.
- Device tests need `caffeinate -dims`.
- Riverpod 3 retries failed providers, so test containers need `retry: (_, _) => null`.
- Restore `test/golden/failures` and `test/screenshots/failures` after a local golden run (`git checkout -- <dir> && git clean -fdq <dir>`). Never `git stash` around golden runs.
- Timers: use `fakeAsync` or `tester.pump(duration)`, never real waits.

---

## Phase 1: Setup

**Purpose**: a known-good baseline and the data to check against.

- [X] T001 Establish the baseline.
  - **Result** (2026-12-18): `flutter analyze` is clean. The listed suites pass: 1,864 tests, no failures.
  - Run `flutter analyze` and these tests:
    - `test/unit/features/accounts/`, `test/widget/features/accounts/`;
    - `test/unit/features/analytics/`, `test/widget/features/analytics/`;
    - `test/widget/features/catalog/` (the customer screens);
    - `test/unit/app/router/app_router_test.dart`, `test/unit/core/errors/catalog_coverage_test.dart`;
    - `test/unit/core/formatting_guard_test.dart`, `test/unit/core/l10n_parity_test.dart`.
  - Record any failure that predates this feature, so it isn't blamed on the new code.
  - Write the result (date, counts) as a **Result** line under this task.
- [X] T002 Quickstart step 0, as admin (`MBE_POS_*`), with a `python3 -I` probe from the repo root that reuses `tool/seed_test_accounts.py`'s `Api`/`read_env`. Never print a password.
  - **Result** (2026-12-18, admin `MBE_POS_*`): last complete month (Nov 2026): dso null, cei 0.0000, due_in_period 108525.40, due_collected 1.00, credit_sales 0.00 (changes: -2106012.92, 1.00, -32952.00). Sep 1–Nov 30: dso 66.5 (change 49.9), cei 0.6152 (-0.3085), due 4106341.38, due collected 3231137.78, credit sales 9393976.23. Customer 10135 today: detail total 17, `sums.amount` 635339.00 (overdue flag: the same; `90+` filter: total 9, 443585.00). The by-customer query gives `receivable` 635339.00 for 10135, so they reconcile. The 360 route answers 200 for 10135 over 2025-12-18..2026-12-18 (net_sales 10920119.64, refunds 1465905.16, collected 11809321.89, margin -48382.80). `top: 100` with customer × aging_bucket is accepted: 100 rows and an `others` row. mbe-api#386 is still OPEN, so T030's monthly report uses the fallback.
  - Record as a **Result** line:
    - the collection query's five figures for the last complete month and for Sep 1–Nov 30 2026 (earlier: DSO 66.5, CEI 0.6152, due 4,106,341.38, due collected 3,231,137.78, credit sales 9,393,976.23);
    - the receivables detail for customer 10135 today: `total` and `sums.amount`, unflagged and with `overdue`, and for the `90+` filter;
    - the same customer's `GET /analytics/customers/{id}` for the last 12 months;
    - `receivable` by `customer` × `aging_bucket` at the last month-end.
  - Check, and stop and report if they differ: the detail's `sums.amount` for the customer equals the customer's `receivable` in the by-customer query. The plan's reconciliation (R3, SC-002) depends on it.
  - Also confirm mbe-api#386 (date grain) is still open or fixed, and note which: it decides T030's monthly report (research R9).
  - Probe `receivable` by `customer` × `aging_bucket` with `top: 100`: record whether the server accepts 100 and returns an `others` row. If it caps lower, T030 uses the cap.

---

## Phase 2: Foundational (blocks all user stories)

**Purpose**: strings, domain types, repositories, error texts, the export source and the shared rights helper.

- [X] T003 [P] Add every string of [contracts/ui-contract.md](contracts/ui-contract.md) to `lib/l10n/app_es.arb` and `lib/l10n/app_en.arb`, reusing existing `receivables*`, `analyticsMeasure*` and `analyticsDimension*` keys where the text matches. Run `flutter gen-l10n` and keep `test/unit/core/l10n_parity_test.dart` green. Check for existing keys before adding, to avoid duplicates.
  - **Cuentas por cobrar:** Periodo de cobranza and its options ("Mes pasado ({mes})", "Este mes (al {fecha})", "Últimos 3/6/12 meses"), the tile labels (DSO, CEI, Vencía en el periodo, Cobrado de lo que vencía, Ventas a crédito, with the period in "DSO · {periodo}"), their tooltips ("Sin ventas a crédito en el periodo", the change texts "{n} días vs periodo anterior"), "Cliente 360", Exportar….
  - **Cliente 360:** the title parts, "Ver análisis", "Ver cartera del cliente", the KPI labels (Ventas netas, Devoluciones, Pagos recibidos, Margen, Última compra, Pedidos por mes, "Sin compras"), the section titles (Antigüedad del saldo (hoy), Productos más comprados, Devoluciones, Crédito), "Saldo a hoy", Saldo, Límite de crédito, Uso del crédito, Vencido, "Límite y uso de toda la empresa", "Cliente no encontrado", "Sin compras en el periodo", the period chip labels.
  - **Ranges:** Al corriente, "1–30 días", "31–60 días", "61–90 días", "Más de 90 días"; Vencido, "Vence en 1–7 días", "8–30 días", "31–60 días", "Más de 60 días"; "Sin agente".
  - **Drill-down:** "Cartera abierta al {fecha}", the column titles (Vencimiento, Días vencido, Rango), the sum tile "Saldo", "Solo vencidos".
  - **Reportes:** the group title "Clientes y cobranza" and the five report titles.
  - **Explorar:** the 2025 note.
- [X] T004 Create the domain types, following [data-model.md](data-model.md), with freezed where the repo does:
  - **`lib/features/accounts/domain/entities/collection_performance.dart`:** `CollectionPeriod` (`lastMonth`, `month(y, m)`, `thisMonth`, `lastMonths(n)`) with `fromUrl`/`toUrl`, `range(today)` and the valid-month rule (a month outside the last 12 falls back to the default); `CollectionPerformance`.
  - **`lib/features/analytics/domain/entities/customer360.dart`:** `AgingBucket` and `DueBucket` (declaration order is display order, with wire values), `Customer360Query` (`fromQuery`/`toQuery`, the default last-12-months range, `toRequest()` to `AnalyticsCustomerRequest`), `Customer360`, `CustomerTopProduct`.
  - **`CollectionKey`** (in `collection_performance.dart`): the period, facility id and sales agent id, with value equality, used as the provider key in T009.
  - **Rights helper:** `canOpenCustomer360` in `lib/features/analytics/domain/analytics_family.dart` (any read pair of the sales or receivables family, via `heldFamilies`).

  Run build_runner. Add these tests:
  - **`test/unit/features/accounts/collection_period_test.dart`:** every URL form round trips, the default is omitted, `range` for each variant on a fixed `today` (including January, where "last month" is the previous year's December), an out-of-window month falls back.
  - **`test/unit/features/analytics/customer360_query_test.dart`:** the round trip, defaults left out, `toRequest`.
  - **`test/unit/features/analytics/customer_rights_test.dart`:** the helper for admin, sales only, receivables only, neither.
- [X] T005 Customer route in the analytics repository, following [contracts/repository.md](contracts/repository.md):
  - add `customer(Customer360Query)` to `lib/features/analytics/domain/repositories/analytics_repository.dart` and its implementation in `data/analytics_repository_impl.dart`, through `readCustomerApiV1AnalyticsCustomersCustomerIdGet`;
  - `lib/features/analytics/data/customer360_mapper.dart`, which keeps an absent section apart from zero, takes the `receivable` rows into `AgingBucket` order (a missing range is absent, never zero), and maps `top_products` with `others`;
  - extend `fake_analytics_repository.dart` with `customer()`, and add `test/unit/features/analytics/customer360_fixtures.dart` (full; without sales; without margin; without collected; a null `last_purchase`; unordered aging rows with a missing range; branch-scoped);
  - tests in `customer360_mapper_test.dart` and the repository test: the request sent, absent versus null, `resource.not_found` mapped to `AppError`.

  Run build_runner (also covered by T021).
- [X] T006 Collection repository, following [contracts/repository.md](contracts/repository.md):
  - `lib/features/accounts/domain/repositories/receivables_analytics_repository.dart` with `collection(...)`;
  - `lib/features/accounts/data/receivables_analytics_repository_impl.dart`, which builds the query (the five measures, no dimensions, `comparison: previous_period`, the branch and agent filters) and maps `totals.values`, `change` and the range used in `definition`;
  - `fake_receivables_analytics_repository.dart` and fixtures (a full period; a null DSO) under `test/unit/features/accounts/`;
  - `receivables_analytics_repository_impl_test.dart`: the request, the mapping, null DSO, an error mapped to `AppError`.
- [X] T007 Errors (research R11).
  - In `specs/058-localized-api-errors/contracts/code-scope.tsv`, in the file's route format (`GET /analytics/customers/{}`), add the customer route to the route column of `analytics.before_history`, `analytics.period_invalid`, `facility.other_facility` and `resource.not_found`, and to the `resource customer` row (`resource.not_found`). `auth.forbidden` already covers every route, and `analytics.period_not_month_end` already lists `POST /analytics/query`, so leave both.
  - Confirm `lib/core/errors/localize_problem.dart` already localizes all of them; add any that's missing.
  - Keep `test/unit/core/errors/catalog_coverage_test.dart` green.
- [X] T008 [P] Add `CustomerExportSource` to `lib/features/analytics/domain/export_job.dart`, following [contracts/repository.md](contracts/repository.md): it sets `..customer`, and its file name is `cliente-<code or id>-<start>-<end>`. Add a case to the existing export source test. US3 (T023) uses it.

**Checkpoint**: strings, entities, repositories, errors and the export source are done. The stories can start.

---

## Phase 3: User Story 1 — See how well the business collects (Priority: P1) 🎯 MVP

**Goal**: Cuentas por cobrar's single KPI row shows DSO and CEI as tiles and the collection amounts in its paged group, for a period chosen in the filter panel.

**Independent Test**: as admin, choose the last three complete months, and compare the five figures and their changes with the server's response for the same period and branch (quickstart step 1).

- [X] T009 [US1] `collectionPerformanceProvider(CollectionKey)` in `lib/features/accounts/presentation/receivables/collection_performance_provider.dart`: autoDispose, keyed on the period, branch and agent only, so paging, sorting and "Solo vencidos" don't ask again. Not built without a receivables right (18 or 46). Run build_runner. Test with the fake: one request per key change, none on a page change.
- [X] T010 [US1] The `cobranza` facet. In `lib/features/accounts/domain/accounts_filter.dart` add `collectionPeriod` (URL key `cobranza`, default omitted); extend `fromQuery`, `toQuery`, `activeFilterCount` and `isNarrowed` (it counts when not the default, and changing it keeps the page). In `receivables_filter_sheet.dart` add the "Periodo de cobranza" dropdown `receivables_collection_period` with the options of the contract. Run build_runner. Extend `accounts_filter_test.dart` and the filter sheet widget test.
- [X] T011 [US1] The tiles' formatting: DSO as "{n} días", CEI as a percentage with the change in points, amounts through `formattersProvider`, null as "—" with the tooltip "Sin ventas a crédito en el periodo", and the period named in the label ("DSO · nov 2026", the month through `formattersProvider`). Put the mapping from `CollectionPerformance` to tile data in a small pure function in `receivables_totals_strip.dart` so it can be unit-tested.
- [X] T012 [US1] Extend `lib/features/accounts/presentation/receivables/receivables_totals_strip.dart`:
  - add the DSO and CEI tiles (`receivables_kpi_dso`, `receivables_kpi_cei`) after Adeudo and Vencido, each with the server's change;
  - move Al corriente (`receivables_totals_current`) into the paged `KpiTileGroup` and add Vencía en el periodo, Cobrado de lo que vencía and Ventas a crédito after the four ranges;
  - the loading state is `KpiTile`'s placeholder; on failure the collection tiles show "—" and the rest of the row is unaffected;
  - the whole collection set is absent without a receivables right.
- [X] T013 [US1] Wire the provider into `receivables_summary_screen.dart` (read the period, branch and agent from the filter and pass the result to the strip).
- [X] T014 [US1] Tests:
  - **`test/widget/features/accounts/receivables_collection_test.dart`:** the five figures and changes render for the default period; changing the facet shows the new period in the labels and asks once; DSO null reads "—"; a failed collection query leaves the list and the other tiles working; a branch-scoped user's figures are what the fake returns; the collection set is absent without 18 or 46; the group pages across all eight entries.
  - Update the 083 strip tests for the moved Al corriente tile.

**Checkpoint**: US1 is demoable on its own (quickstart step 1).

---

## Phase 4: User Story 2 — Open the orders behind an aging figure (Priority: P1)

**Goal**: with SalesOrders (7), a customer's range, Al corriente and Vencido cells, and the row's KPI tiles, open the open credit orders behind them; Exportar… exports them.

**Independent Test**: in Cuentas por cobrar, tap customer 10135's 90+ cell; the list's Saldo equals the cell. Without 7, nothing is tappable (quickstart steps 2–4).

- [X] T015 [US2] The `receivables` detail kind, in the analytics domain:
  - add it to `canOpenDetail` in `lib/features/analytics/domain/detail_query.dart` (7 read and a receivables right, 18 or 46);
  - add `ReceivableOrderRow` beside the other detail entities in `lib/features/analytics/domain/` (next to `DetailQuery`'s row types), and its mapping in `analytics_mapper.dart` (`mapDetailPage`), reading `figures` (balance, due_date, days_past_due, bucket, due_bucket) and `sums.amount`;
  - extend the fake with a receivables page and add fixtures (overdue and current orders, a past due date);
  - tests in the detail mapper test and `detail_query_test.dart`: the request (customer, `aging_bucket` and `overdue` filters, `from` = `to` = the balance date), and the right check for admin, 18 without 7, 7 without a receivables right.
- [X] T016 [US2] Detail screen: add `receivables` to `kBuiltDetailKinds` and its columns in `presentation/detail/detail_columns.dart` (Folio frozen, mono, linking to the order; Fecha mono; Sucursal; Cliente; Vendedor; Saldo; Vencimiento mono; Días vencido; Rango with its Spanish label), the "Saldo" sum from `sums.amount` in `analytics_detail_screen.dart`, the title "Cartera abierta al {fecha}" and the "Solo vencidos" chip. Widget test: columns, sum, flag chip, the row opening its order, compact reflow.
- [X] T017 [US2] The detail link: in the analytics domain (`lib/features/analytics/domain/receivables_detail_link.dart`), a small builder from (customer, range or overdue, facility, agent) to `analyticsDetailPath` with a `DetailQuery`. The accounts cell and tile taps (T018, T019) and Cliente 360's aging rows (T023) import it; analytics never imports accounts. Unit-test the filters it builds for each range, Al corriente (`aging_bucket=current`) and Vencido (the flag).
- [X] T018 [US2] In `receivables_summary_screen.dart`, with 7 and a receivables right: the Al corriente, Vencido and range cells become links (`receivables_cell_<bucket>_<id>`); without, they stay plain text. The row tap still opens the account. Add **Exportar…** `receivables_export` to the `CatalogFilterBar` actions (7 read), through `showAnalyticsExportDialog` with a `DetailExportSource` of kind `receivables` and the screen's branch, agent, customer and overdue filters.
- [X] T019 [US2] In `receivables_totals_strip.dart`, with 7: the Vencido, Al corriente and range tiles tap into the detail (branch and agent filters from the screen, no customer). Without 7 they have no tap.
- [X] T020 [US2] Tests in `test/widget/features/accounts/receivables_drilldown_test.dart`: a range cell tap navigates with the right filters; the Vencido tile uses the flag; with `qa083`-like rights (18, no 7) nothing is a link, no tile taps and no Exportar…; the export dialog opens with the receivables source; the row still opens the account.

**Checkpoint**: US1 and US2 are demoable together (quickstart steps 1–4).

---

## Phase 5: User Story 3 — See one customer's whole picture (Priority: P1)

**Goal**: Cliente 360 is its own screen, reachable from the receivables rows, the account, the customer record, Explorar and Reportes, showing the server's sections the user's rights allow.

**Independent Test**: open Cliente 360 for a customer with sales and debt, and compare each section with the server's customer response for the same period (quickstart steps 5–6).

- [X] T021 [US3] Providers: `customer360Provider(Customer360Query)` and `customer360HeaderProvider(customerId)` in `lib/features/analytics/presentation/customer360/customer360_providers.dart`. The header isn't built without Customers (2) read. Run build_runner (also for T005's mapper if not yet run). Unit-test with fakes: one request per query change, the header not requested without the right.
- [X] T022 [US3] Route and gate in `lib/app/router/app_router.dart`: the pushed route `/analytics/customers/:customerId` (keys `desde`, `hasta`, `sucursal`), with its own `_routeGate` clause before the `/analytics` prefix clause, using `canOpenCustomer360`. Add `customer360Path(id, {query})` beside `analyticsDetailPath`. Tests in `app_router_test.dart`: reachable for admin, sales-only and receivables-only users, redirected for a user with neither; a pushed route (back works).
- [X] T023 [US3] `lib/features/analytics/presentation/customer360/customer360_screen.dart` and its section widgets, following [contracts/ui-contract.md](contracts/ui-contract.md):
  - app bar with `RecordBackButton` and the name, no actions; subline `customer360_subline` (code mono and credit days, only with Customers 2);
  - `CatalogFilterBar` with the period chips (085's, keys `customer360_period_*`), Sucursal when the user sees more than one branch, and Exportar… `customer360_export` through `CustomerExportSource`;
  - the scope line (dates mono, "saldo a hoy");
  - the KPI row: Ventas netas (change, taps to orders), Devoluciones (taps to refunds), Pagos recibidos, Margen (each only when sent), and the paged group Última compra (mono date or "Sin compras") and Pedidos por mes. Taps go through `kMeasureDetail` and `canOpenDetail`, filtered by customer and period;
  - Antigüedad del saldo (hoy): five rows in fixed order, the server's share where sent, each linking to the receivables detail with 7 through T017's builder;
  - Productos más comprados: `DataTableView` with Código (frozen, mono), Producto, Ventas netas, and Otros;
  - Devoluciones (22): the refunds detail for the customer and period, 10 per page, each row opening its refund;
  - Crédito: Saldo, Límite de crédito, Uso del crédito, Vencido, "Ver cartera del cliente" (18), and the company-wide note for a branch-scoped user;
  - states: loading, `ErrorBanner` with retry, `resource.not_found` as "Cliente no encontrado" with the back button, "Sin compras en el periodo", and absent sections as the server leaves them out.
  - Regular tier: two columns, Crédito on the right. The compact tier is T036.
- [X] T024 [US3] Entry points:
  - `receivables_summary_screen.dart`: a trailing "360" `IconButton` column `receivables_360_<id>`, shown with `canOpenCustomer360`;
  - `receivable_account_screen.dart`: **Cliente 360** `receivable_account_360` in `_StatementActions`' `Wrap`;
  - `lib/features/catalog/presentation/customer_form.dart`: **Ver análisis** `customer_view_analytics` at the top of the body, for an existing customer only. The app bar stays empty.
- [X] T025 [US3] Tests:
  - **`test/widget/features/analytics/customer360_screen_test.dart`:** every section from the full fixture; the sales sections absent without a sales section; margin absent when not sent; aging rows in order with a missing range absent, not zero; top products with Otros; the refunds table absent without 22; the subline absent without Customers 2; not-found message; a branch-scoped user sees the company-wide note; the period chips and branch choice change the request; Exportar… opens the dialog with the customer source; the aging rows link only with 7; a custom period before 2025-01-31 shows the history message (`analytics.before_history`) and a refused period shows the localized `analytics.period_invalid` text, never the server's.
  - **Entry-point tests** in `test/widget/features/accounts/` and `test/widget/features/catalog/`: the 360 column, the account button and "Ver análisis" appear for a user who can open it and are absent for one who can't; each navigates to the right path.

**Checkpoint**: the P1 stories are done (quickstart steps 1–6). This is the MVP.

---

## Phase 6: User Story 4 — See the receivables at a past month-end (Priority: P2)

**Goal**: the balance by customer and aging range at a past month-end is readable in Explorar, in order and named, with the date actually used and the 2025 note.

**Independent Test**: open Reportes › Cartera al cierre de mes, choose a past month-end, and compare each customer's ranges with the server's figures (quickstart steps 7–8).

- [X] T026 [US4] Past dates in Explorar. The Cartera al cierre de mes preset opens with its end at the last month-end; the user changes it with Explorar's existing period control (085's custom period). Make sure, adding what's missing:
  - a past end date is sent as chosen for receivables balance measures;
  - the scope line shows the server's date used (`definition.end`), so a non-month-end such as 2026-11-15 reads 2026-10-31;
  - a date before 2025-01-31 shows the history message with the earliest month-end (`analytics.before_history`).

  Widget tests for each of the three, with the fake returning a `definition` that differs from the request.
- [X] T027 [US4] The 2025 note `explore_receivables_2025_note`: shown in Explorar when a receivables balance measure is chosen and the end date is in 2025. The text is from the app's strings, never the server's definition. Widget test: shown for 2025-06-30, absent for 2026-01-31 and for non-balance measures.
- [X] T028 [US4] Range order and labels in `analytics_mapper.dart` (`mapExploreResult`) and `explore_table.dart`: rows keyed by `aging_bucket` or `due_bucket` are shown in enum order (a stable sort; other rows keep the server's order), labelled from the app's strings, with the `// simplified:` comment naming mbe-api#388. Extend `rowKeyLabel`. Tests: unordered rows come out in order, a missing range isn't added, labels are Spanish, other dimensions are untouched, and a two-dimension query (customer × aging) keeps the customer order.

**Checkpoint**: US4 is demoable once T031 adds its Reportes entry; until then reach it by building the query in Explorar.

---

## Phase 7: User Story 5 — Find receivables reports in Reportes (Priority: P2)

**Goal**: Reportes › Clientes y cobranza lists five entries, each opening its target set up.

**Independent Test**: as admin, open each entry and check it lands on its target (quickstart step 7).

- [X] T029 [US5] `ScreenTarget` gains optional `needs` and a `location` builder from `ReportChoice` (default: the existing literal, so 087's entries are unchanged); `showReportChoiceDialog` takes the needs to show, so Cliente 360 asks for the customer only (customer picker, needs Customers 2 read). Update both switch sites. Tests: 087's entries still work; a needs-bearing target shows only its pickers.
- [X] T030 [US5] `ReportGroup.cobranza` ("Clientes y cobranza") after `inventario`, in `lib/features/analytics/domain/ready_reports.dart`, with the five entries of research R9 and their listing rules: Cartera por antigüedad and Desempeño de cobranza (`ScreenTarget('/sales/receivables')`, 18 read), Cartera al cierre de mes (`ExploreTarget`: `receivable`, `receivable_current`, `receivable_overdue` by `customer` × `aging_bucket`, ending at the last month-end, top 100 with Otros), Ventas a crédito y cobranza por mes (`ExploreTarget`: `credit_sales`, `collected_on_credit`, `dso`, `cei` by `date` month, the last 12 complete months), and Cliente 360 (`ScreenTarget` with the customer need; needs `canOpenCustomer360` and Customers 2). Each is listed only when its target is openable. If T002 found mbe-api#386 still open, the monthly report falls back to the period's totals and its row says so in a `// simplified:` comment.
- [X] T031 [US5] `reports_screen.dart`: render the group and navigate (`go` for the Cuentas por cobrar entries, a push for Cliente 360 with the chosen customer). Tests in `ready_reports_test.dart` and `reports_group_test.dart`: the group's entries for admin, a receivables-only user (no Cliente 360 unless they also have the rights), a sales-only user (Cliente 360 only, if they can pick a customer), and none; each navigates with the right location; the two Explorar presets carry their measures, dimensions and period.

**Checkpoint**: US4 and US5 are demoable together (quickstart steps 7–8).

---

## Phase 8: User Story 6 — Open the documents behind receivables figures in Explorar (Priority: P2)

**Goal**: balance, current and overdue cells in Explorar open the open credit orders; customer labels open Cliente 360.

**Independent Test**: in Explorar, build "Cartera vencida por agente", tap a cell, and compare the list's total with the cell (quickstart step 8).

- [X] T032 [US6] `MeasureDetail` gains the optional fixed filter (`lib/features/analytics/domain/measure_detail.dart`); map `receivable` to `receivables`, `receivable_overdue` to `receivables` with the `overdue` flag, `receivable_current` to `receivables` with `aging_bucket=current` (all reconciling), and `open_orders` to `receivables` (not reconciling). Flow measures stay unmapped. `cellTarget` merges the fixed filter with the row's drill; the "(none)" agent row (drill `[""]`) isn't tappable. Tests: each measure's target, the merged filters, flow measures inert, the empty-agent cell inert, and `canOpenDetail` gating (no 7, no tap).
- [X] T033 [US6] In `explore_table.dart`: a row keyed by `customer` links its label to Cliente 360 (`explore_customer_360_<id>`) when `canOpenCustomer360`, with the `// simplified:` comment naming mbe-api#388; the empty `sales_agent` or `salesperson` value reads "Sin agente". Widget tests: the link appears and navigates; absent without the right; "Sin agente" shows.
- [X] T034 [US6] Widget test for the whole tap: Explorar with a receivables fake, tapping `receivable_overdue` for an agent opens the detail with the agent filter and the flag.

**Checkpoint**: all functional stories are done.

---

## Phase 9: User Story 7 — Use all of it on a phone (Priority: P2)

**Goal**: Cuentas por cobrar and Cliente 360 are fully usable at phone width and the largest text size.

**Independent Test**: repeat quickstart steps 1, 2 and 5 at phone width and the largest text size, with no zooming and no sideways page scrolling.

- [X] T035 [US7] Compact tier of Cuentas por cobrar: 083's compact `FactStripRow` (which already lists every figure as wrapping facts) gains all five collection figures after the aging ones: DSO, CEI, Vencía en el periodo, Cobrado de lo que vencía and Ventas a crédito, with the same keys as the regular tiles; with 7 the range, Al corriente and Vencido facts tap as on the regular tier; Exportar… sits in the bar's overflow; the 360 column stays last. Widget tests at compact width.
- [X] T036 [US7] Compact tier of Cliente 360: one column; the KPI row wraps two by two (`KpiTileRow.twoUpWidth`); then Crédito, Antigüedad, Productos and Devoluciones; tables scroll sideways inside themselves; the whole page scrolls as one (one vertical scroll, §VI).
- [X] T037 [US7] Largest-text tests for both screens in `test/widget/features/accounts/receivables_large_text_test.dart` and `test/widget/features/analytics/customer360_large_text_test.dart` (no overflow, nothing clipped), and for the new detail kind at compact width.
- [X] T038 [US7] Goldens in `test/golden/receivables_customer360_golden_test.dart` with `expectGoldenMatrix`: Cuentas por cobrar with the collection tiles, Cliente 360 full, and Cliente 360 with only the receivables sections, at regular and compact. Run them locally, restore `test/golden/failures` and `test/screenshots/failures` afterwards, and note that goldens are checked on the CI machine (mbe-ui#209), not locally.

**Checkpoint**: every story passes its independent test at both tiers.

---

## Phase 10: Polish & cross-cutting

- [X] T039 [P] `test/integration/receivables_customer360_live_test.dart` (live, on its own). Fixtures are found at run time. Cover:
  - **Result** (2026-12-18): `receivables_customer360_live_test` 11/11 pass. Admin, customer 10135: the detail's `sums.amount` 635339.00 equals its `receivable` and Cliente 360's aging; the collection query for 2026-11 sends all five keys (DSO null with zero credit sales); a receivable before 2025-01-31 gives `analytics.before_history` (the customer route itself never refuses an early range: its aging is always today's); an unknown customer gives `resource.not_found`. `qa083` (branch 51): aging and credit, no sales; the receivables detail gives `auth.forbidden`; branch 52 on the customer route gives `facility.other_facility`. `qa085sales`: sales and top products, no aging. `explore_live_test` found that "Ventas a crédito y cobranza por mes" was refused (`analytics.before_history`) because of its previous-period comparison; fixed with `comparison: none`, after which the whole test passes. The live test now matches Explorar rows by keys, since range rows are reordered for display.
  - admin: the collection query's amounts for a period equal the detail's and customer route's figures where they overlap; the receivables detail's `sums.amount` for a customer equals that customer's `receivable` (SC-002);
  - the customer route returns the sections the account's rights allow: `qa083` (`MBE_QA083_*`) gets aging and credit and no sales; `qa085sales` (`MBE_QA085SALES_*`) gets sales and top products and no aging;
  - `qa083` gets `auth.forbidden` from the receivables detail;
  - a before-history refusal is `analytics.before_history`;
  - an unknown customer is `resource.not_found`;
  - another facility's customer route is `facility.other_facility` for a scoped user.
- [X] T040 [P] `integration_test/receivables_customer360_quickstart_test.dart` (macOS, `caffeinate -dims`). It should:
  - **Result** (2026-12-18): macOS device run against the dev API as admin (`MBE_POS_*`), 5/5 steps pass in 35 s (64 s with the build). The period changes to Últimos 3 meses and the DSO tile reads "DSO · Últimos 3 meses" = 66.5 días, equal to the server; customer 3218's 31–60 cell opens the drill-down with Saldo $172,062.00, equal to the cell; back; Cliente 360 from the 360 column shows its KPIs and Antigüedad; Reportes › Clientes y cobranza › Cliente 360 with a picked customer lands on `/analytics/customers/3218`. The default period's "—" is November's null DSO (no credit sales, T002).
  - open Cuentas por cobrar and change the period;
  - tap a range cell and see the detail;
  - open Cliente 360 from the 360 column;
  - open Reportes › Clientes y cobranza › Cliente 360 and pick a customer.
- [X] T041 Run the final checks and write a **Result** line under this task:
  - **Result** (2026-12-18): `flutter analyze` clean. Unit, widget, contract and helper suites without the `.env` defines: 9,618 pass (the one failure in that run was a test edited mid-run; it passes on its own). Goldens: the 12 new goldens pass; the Explorar goldens were regenerated for "Sin agente" (the only change); the other 38 failures are the known local drift (mbe-ui#209: core_widgets 29, casa_maestra 6, pos_capture 3), all predating this branch. `dart format` reports no changes on the 40 changed lib files. The grep for `NumberFormat`, `DateFormat`, `toStringAsFixed`, `double.parse` and spacing literals finds nothing new (one pre-existing literal in `customer_form.dart`). No Guardar vista or scheduled sends, and no client stand-in for anything mbe-api#388 requests (FR-022, FR-023). Live (T039) and device (T040) tests pass on their own.
  - `flutter analyze`;
  - `dart format` on the changed files;
  - the guard tests (formatting, l10n parity, catalog coverage, serializers guard);
  - the unit, widget and golden suites without the `.env` defines;
  - the live and device tests on their own.

  Grep the changed files for `NumberFormat`, `DateFormat`, `toStringAsFixed`, `double.parse` on server figures, and spacing literals. Confirm FR-022 and FR-023: no Guardar vista or scheduled-send control on any new screen, and no client-derived stand-in for a figure mbe-api#388 requests (no units, no frequency in days, no past-date 360 balance, no list "Saldo al"). Update plan.md's "Found during implementation" if anything new turns up.
- [X] T042 Manual walkthrough (quickstart steps 1–9) on desktop, web and phone, tracked in mbe-ui#491 (label `test`). Tick this task when the issue closes, with a **Coverage** note. **Result (2026-12-28, mbe-ui#491):** every step passes on Chrome and an Android phone, largest text size included. See Coverage notes below.

---

## Dependencies & execution order

- **Setup (T001–T002)** → **Foundational (T003–T008)** → the stories.
- **US1 (T009–T014)** needs T004 and T006.
- **US2 (T015–T020)** needs T004 for types; it extends US1's strip and the summary screen, so do it after US1.
- **US3 (T021–T025)** needs T004, T005, T007 and T008. Its entry-point task T024 touches the summary screen, so do it after T018.
- **US4 (T026–T028)** needs only the foundation. T028 comes before T033.
- **US5 (T029–T031)** needs the foundation. Cliente 360's entry (T030) needs US3's route (T022).
- **US6 (T032–T034)** needs US2's detail kind (T015, T016) and US3's route (T022). T033 comes after T028.
- **US7 (T035–T038)** comes after US1–US3.
- **Polish (T039–T042)** comes last.

## Parallel examples

- **After T003 and T004:** T005 (customer repository), T006 (collection repository), T007 (errors) and T008 (export source) run together, apart from build_runner.
- **After the foundation, three lanes:**
  - Accounts: T009 → T010 → T011 → T012 → T013 → T014 → T015 … T020;
  - Cliente 360: T021 → T022 → T023, then T024 after T018;
  - Analytics: T026 → T027 → T028, then T029 → T030 → T031.

  Different files, no build_runner except where noted.
- **Polish:** T039 and T040 together.

## Implementation strategy

- **MVP:** US1–US3. The collection figures, the orders behind an aging figure, and Cliente 360 with its entry points.
- **Then:**
  - US4 and US5 (the past month-end and Reportes);
  - US6 (Explorar taps);
  - US7 (phone tier and goldens).
- **Each checkpoint is demoable** against quickstart.md.

## Coverage notes (T042, 2026-12-28)

- **Ran:** collection figures and their taps, export, the steps without right 7, Cliente 360 (also as `qa083receivables` and `qa085salesnocost`), Reportes, Explorar, English, reload and the phone steps. Figures were compared with the server the same day.
- **Not checked:** "Sin agente", since no balance on the test tenant lacks an agent; macOS by hand.
- **Follow-ups:** #591–#603. Every follow-up in mbe-ui is fixed and closed, as is mbe-api#427.
- **Canvas:** the collection figures share the one KPI row, the choices are in the filter panel, "Este trimestre" became "Últimos 3 meses" (the server needs complete months), Vencido and Neto stay from spec 083, and the link to Cliente 360 is an icon. Cliente 360 adds Mes pasado, Pedidos por mes, the margin amount and the company-wide balance.
