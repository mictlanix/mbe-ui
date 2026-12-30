---
description: "Task list for 089-payments-csv-downloads"
---

# Tasks: Payments analytics and CSV downloads

**Input**: Design documents from `specs/089-payments-csv-downloads/`

**Prerequisites**:
- plan.md and spec.md (with its Clarifications);
- research.md (R1–R14) and data-model.md;
- contracts/ui-contract.md and contracts/repository.md;
- quickstart.md.

The canvas artboards "Pagos, extendida con resumen" (`artifacts/analytics-canvas/Payments.dc.html`) and "Descargas CSV" (`artifacts/analytics-canvas/Downloads.dc.html`) stand in for wireframes. Where the plan departs from them (one KPI row, "Resumen por" as a panel facet, no Vendedor, files as the server produces them), the plan wins. The precedents are spec 088's `lib/features/accounts/presentation/receivables/` (summary strip, filter sheet, Exportar…), spec 085's drill-down and export pieces, and spec 086's Reportes.

**Tests**: The constitution's quality gates require tests, so test tasks sit inside each story, after the code they cover.

**Organization**: Grouped by user story (US1–US7, spec.md).
- **P1 (the MVP):** US1 summary, US2 drill-down, US5 Descargas CSV. US3 (Vendedor) is deferred (see its phase).
- **P2:** US4 Exportar…, US6 Reportes, US7 phone width.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallelizable (different files, no dependency on an incomplete task)
- **[Story]**: US1–US7 as above

## Cross-story notes

### Shared files

Do these sequentially, not in parallel:
- **`lib/features/sales/presentation/payments/payments_list_screen.dart`:** T011 (US1) wires the strip, T020 (US4) adds Exportar…, and T031 (US7) builds the compact tier.
- **The Pagos filter sheet:** only T008 (US1) adds the "Resumen por" facet.
- **`lib/features/sales/presentation/payments/payments_summary_strip.dart`:** T010 (US1) builds it, T016 (US2) adds the taps, T031 (US7) adds the compact layout.
- **`lib/features/analytics/domain/payments_detail_link.dart`:** T014 (US2) creates it, T019 (US4) adds the export source beside it. Analytics files take primitives only and never import sales types (plan, Constitution Check I).
- **`lib/features/sales/presentation/payments/payments_filter.dart`:** only T008 (US1).
- **`lib/features/analytics/domain/detail_query.dart`, `measure_detail.dart` and `presentation/detail/detail_columns.dart`:** T014 and T015 (US2) add the `payments` kind, its columns and the four measure mappings.
- **`lib/features/analytics/presentation/export/export_tracker.dart`:** only T021 (US5).
- **`lib/features/analytics/domain/ready_reports.dart`, `presentation/reports/reports_screen.dart`:** T030–T031 (US6) only.
- **`lib/app/router/app_router.dart` and `lib/core/navigation/nav_destinations.dart`:** only T023 (US5).
- **`lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`:** T003 adds every key once, appended in the compact one-line style. Never `json.dump` the whole file. If a later task needs another key, add it the same way and run `flutter gen-l10n`. Never hand-edit `lib/l10n/app_localizations*.dart`.
- **Fixtures and fakes:** `test/unit/features/analytics/fake_analytics_repository.dart` is extended by T014 only; later tasks may add fixtures at the end of each file.

### Generated code

- After editing a freezed or `@riverpod` file, run `dart run build_runner build --delete-conflicting-outputs` at the repo root.
- Never run two build_runner processes at once, so tasks that both need it are not marked [P] against each other.
- Never pass `--build-filter`.
- If the run drifts unrelated freezed files (doc-only changes), revert them.
- No client regeneration is needed: `AnalyticsApi` already has `query`, `detail` and exports with the `payments` and `lines` and `purchases` detail kinds.

### Formatting

Format only the files you changed (`dart format <files>`). Never `dart format .`, and never format `lib/generated/`.

### Figures

- **Every figure goes through `formattersProvider`** (constitution §V). No `NumberFormat`, no `DateFormat`, no `toStringAsFixed`, and no `double` for server figures.
- **The client never adds, subtracts or derives a figure** (FR-017). Totals, counts and rows are shown as the server sends them.
- Ids and standalone dates in tables and tiles are mono.
- Payment method names come from `paymentMethodLabel(l10n, code)`, never from the server's label.

### Rights

A missing right means the control or section is absent, never disabled (§IV). Cite the system-object number where a gate is written:
- Customer payments 8; payments summary 109 and received payments 33 (the payments family);
- CSV downloads 113; Sales orders 7; Purchase orders 20;
- Facility-wide reads 101.

### Simplifications

Any shortcut carries a comment `// simplified: <ceiling>, <what to do when it binds>`. This plan records:
- Exportaciones recientes holds this session's jobs (tracker) until mbe-api lists the caller's exports (R7).

Each comment names the mbe-api issue number recorded in T002 (the R14 request), as 088's named mbe-api#388.

### Test-run traps

- Never run the whole suite with the `.env` defines (they flip tests that expect no credentials). Run live and device tests on their own with `--dart-define-from-file=.env.settings --dart-define-from-file=.env`.
- Device tests need `caffeinate -dims`.
- Riverpod 3 retries failed providers, so test containers need `retry: (_, _) => null`.
- Restore `test/golden/failures` and `test/screenshots/failures` after a local golden run (`git checkout -- <dir> && git clean -fdq <dir>`). Never `git stash` around golden runs.
- Timers: use `fakeAsync` or `tester.pump(duration)`, never real waits.

---

## Phase 1: Setup

**Purpose**: a known-good baseline, the data to check against, and the Vendedor decision.

- [X] T001 Establish the baseline.
  - **Result** (2026-12-18): `flutter analyze` clean. The listed suites pass: 3,660 tests, no failures. Run `flutter analyze` and these tests:
  - `test/unit/features/sales/`, `test/widget/features/sales/` (Pagos);
  - `test/unit/features/analytics/`, `test/widget/features/analytics/`;
  - `test/unit/app/router/app_router_test.dart`, `test/unit/core/errors/catalog_coverage_test.dart`;
  - `test/unit/core/formatting_guard_test.dart`, `test/unit/core/l10n_parity_test.dart`.

  Record any failure that predates this feature, so it isn't blamed on the new code. Write the result (date, counts) as a **Result** line under this task.
- [X] T002 Quickstart step 0, as admin (`MBE_POS_*`), with a `python3 -I` probe from the repo root that reuses `tool/seed_test_accounts.py`'s `Api`/`read_env`. Never print a password. Record as a **Result** line:
  - the figures of quickstart step 0 (March 2025 branch 51 by method; November 2026: 13 payments, 13.00 collected, 96.00 refunds paid out, list 17), re-run to confirm the dev data hasn't moved;
  - **the Vendedor decision (research R6):** does `GET /customer-payments` in the live `openapi.json` now take a `salesperson` filter? Is a mbe-api issue for it filed (the draft is `api089-body.md`, not filed until the user says so)? Write "Vendedor: deferred" or "Vendedor: server ships it, stop and report so the spec is amended";
  - whether `GET /analytics/exports` (a list) exists now;
  - **`branchOnly` (research R2):** as a branch-scoped account with the payments family and without 101 (`qa089downloads`, seeded below), send the summary query with no `facility` and record how the response shows the forced branch (`definition.facility`, a filter echo, or nothing). If nothing shows it, write that down: T005 then sets `branchOnly` from the caller's rights (all-facilities scope asked, user neither admin nor 101) instead of the response;
  - **the mbe-api issue (research R14, FR-020):** filed 2026-12-18 as mictlanix/mbe-api#394 (user approved). Originally: file it in mictlanix/mbe-api from the drafted body **only after the user approves**, and record its number here. Every `// simplified:` comment and T037's gap check cite that number. If it isn't approved yet, stop before T027 and ask;
  - seed `qa089payments` (CustomerPayments 8 read only) and `qa089downloads` (113, 8, 33, no 7 or 20) with a scratch `seed()` call (standing OK, not the repo seed list). Record that they log in.
  - **Result** (2026-12-18, admin `MBE_POS_*`, probe `t089.py`): figures unchanged. November 2026 by method: totals 13 payments (sent as the string "13"), 13.00 collected, 96.00 refunds paid out; rows `0` (NA) 0/0.00, `1` 1/1.00, `3` 8/8.00, `4` 4/4.00; the list shows 17. March 2025, facility 51: `1` 305/1,969,580.62, `3` 99/3,394,472.85, `4` 10/536,656.00, `12` 12/321,227.25, `28` 6/41,873.80 (`definition.facility` 51). **Vendedor: deferred**: `GET /customer-payments` still takes no `salesperson`. **No `GET /analytics/exports`** (only POST). **`branchOnly`**: as `qa089downloads` (facility 51, no 101) a query with no `facility` answers with `definition.facility` = 51 and one row (CASA MAESTRA ZUMPANGO), so T005 sets `branchOnly` when the request had no facility and `definition.facility` is non-null. mbe-api issue: filed as mictlanix/mbe-api#394. Seeded `qa089payments` (8) and `qa089downloads` (113, 8, 33), both facility 51, verified by login; credentials in `.env` as `MBE_QA089PAY_*` and `MBE_QA089DL_*`.

---

## Phase 2: Foundational (blocks all user stories)

**Purpose**: strings, summary types and repository, errors check.

- [X] T003 [P] Add every string of [contracts/ui-contract.md](contracts/ui-contract.md) to `lib/l10n/app_es.arb` and `lib/l10n/app_en.arb`, reusing existing `payments*`, `analyticsMeasure*` and `paymentMethod*` keys where the text matches. Run `flutter gen-l10n` and keep `test/unit/core/l10n_parity_test.dart` green. Check for existing keys before adding, to avoid duplicates.
  - **Pagos:** "Resumen por" (Forma de pago, Sucursal), chip "Resumen: Sucursal", the tiles (Pagos, Cobrado, Reembolsos pagados), "Por forma de pago" / "Por sucursal", "N pagos" tooltip, "Otros", "Sin valor", "Elige un periodo para ver el resumen", the caption parts ("Cuenta el dinero recibido, como el corte de caja.", "No aplica: {filtros}.", "Solo tu sucursal."), the filter names for the caption (Verificación, búsqueda), Exportar… title "Pagos".
  - **Drill-down:** titles "Pagos cobrados", "Reembolsos pagados", "Saldo a favor emitido", the column titles (Folio, Fecha, Cliente, Forma de pago, Sucursal, Importe).
  - **Descargas CSV:** the menu entry and title, the subtitle, Desde, Hasta, Sucursal, "Todas", the three card titles and descriptions (as the server's files are today, R7), "Descargar CSV", "Descargado", "Se está preparando; aparecerá en Exportaciones recientes.", the 10,000-row note, Exportaciones recientes (columns Archivo, Filas, Estado, Disponible hasta), the statuses (Preparando, Listo, Vencido, Falló), Descargar, Repetir, the 24-hour caption, the empty text, "No tienes acceso a ningún archivo."
  - **Reportes:** group titles "Pagos recibidos" and "Descargas", the three entry titles and subtitles.
- [X] T004 Summary domain types, following [data-model.md](data-model.md), with freezed where the repo does, in `lib/features/sales/domain/entities/payments_summary.dart`: `SummaryBy` (`method`, `facility`, with URL values `metodo`/`sucursal`), `PaymentsSummaryKey` with value equality, `SummaryRow`, `PaymentsSummary` (`branchOnly` included). Add to `payments_filter.dart`'s neighbours a pure function `paymentsSummaryKey(PaymentsFilter, {required bool spansBranches, required int? userFacilityId})` returning null without a period, and `unappliedFilters(PaymentsFilter)` returning the active filters the key can't carry (`verified`, search text, reference). Run build_runner. Tests in `test/unit/features/sales/payments_summary_key_test.dart`:
  - no period → null;
  - facility scope uses the user's facility; all-facilities uses null for admin or 101, the user's otherwise;
  - customer, method and cash session carried in the facility scope and dropped in the all-facilities scope (spec 055 FR-012);
  - `unappliedFilters` for each of verified, search, reference and none;
  - `summaryBy: facility` with `spansBranches` false gives a key with `by: method` (T008's downgrade).
- [X] T005 Summary repository, following [contracts/repository.md](contracts/repository.md):
  - `lib/features/sales/domain/repositories/payments_summary_repository.dart` with `summary(PaymentsSummaryKey)`;
  - `lib/features/sales/data/payments_summary_repository_impl.dart`, which builds `POST /analytics/query` (measures `payments`, `collected`, `refunds_paid_out`; one dimension by `by`; `start`, `end`; **no `comparison`**; `facility`; the filters `customer`, `payment_method`, `cash_session`) and maps `totals.values`, `rows` in the server's order, `others`, and `branchOnly` as T002's **Result** decided (from the response, or from the caller's rights when the response doesn't show the forced branch);
  - errors through the shared `ApiError` mapping to `AppError`;
  - `FakePaymentsSummaryRepository` and fixtures under `test/unit/features/sales/` (four methods with one zero row and `others` null; by branch; an error);
  - `payments_summary_repository_impl_test.dart`: the request sent (no `comparison`), the mapping, a zero row kept, `branchOnly`, an error mapped.
- [X] T006 [P] Errors (research R10): confirm `analytics.period_invalid`, `facility.other_facility`, `auth.forbidden` and `resource.not_found` are localized in `lib/core/errors/localize_problem.dart` and that `specs/058-localized-api-errors/contracts/code-scope.tsv` already lists the analytics query, detail and export routes. Add nothing unless a check fails; keep `test/unit/core/errors/catalog_coverage_test.dart` green. Write the finding as a **Result** line.
  - **Result**: all four codes are localized (`apiErrorAnalyticsPeriodInvalid`, `apiErrorFacilityOtherFacility`, the shared `auth.forbidden` and `resource.not_found` texts); code-scope.tsv lists `analytics.period_invalid` on the query and detail routes, `facility.other_facility` and `auth.forbidden` on the query route. Nothing added; catalog_coverage_test green.

**Checkpoint**: strings, summary types, repository and errors are done. The stories can start.

---

## Phase 3: User Story 1 — See what was received, by payment method (Priority: P1) 🎯 MVP

**Goal**: Pagos shows one KPI row (Pagos, Cobrado, Reembolsos pagados), a paged group by payment method or branch, and a caption, following the list's filters and period.

**Independent Test**: as admin, choose 2025-03-01–2025-03-31 for branch 51; the figures equal quickstart step 0 (quickstart steps 1–5).

- [X] T007 [US1] `canSeePaymentsSummary(access)` (any payments-family object at read) and `paymentsSummaryProvider(PaymentsSummaryKey)` in `lib/features/sales/presentation/payments/payments_summary_provider.dart`: autoDispose, keyed on the key only, so paging, sorting, search and Verificación don't ask again. Not built without the family right. Run build_runner. Test with the fake: one request per key change, none on a page change or a search edit.
- [X] T008 [US1] The `resumen` facet in `lib/features/sales/presentation/payments/payments_filter.dart`: `summaryBy` (default `method`, URL key `resumen`, default omitted); `fromQuery`, `toQuery`, `activeFilterCount` and `isNarrowed` extended (it counts when not the default; changing it keeps the page). `fromQuery` stays rights-free and parses `sucursal` as given. The downgrade lives in `paymentsSummaryKey` (T004): when `spansBranches` is false, the key's `by` is `method` whatever the filter says, so an address naming `sucursal` where it isn't offered reads as método. Add that case to T004's tests. Add the "Resumen por" dropdown to the Pagos filter sheet, shown only for users who see the summary and only when the summary can span branches. Run build_runner. Tests in `test/unit/features/sales/payments_filter_test.dart` (extend): round trip, default omitted, `sucursal` falls back where not offered, chip text.
- [X] T009 [US1] Display mapping, as a small pure function in `payments_summary_strip.dart`'s file or beside it: from `PaymentsSummary` to tile data. Money through `formattersProvider`, counts as sent; a method row labelled by `paymentMethodLabel(l10n, int.parse(value))` (NA reads "No aplica"), a branch row by the server's label, `value == ""` as "Sin valor", `others` last as "Otros". Zero rows stay as sent. Unit-test each label rule.
- [X] T010 [US1] `lib/features/sales/presentation/payments/payments_summary_strip.dart`, following [contracts/ui-contract.md](contracts/ui-contract.md): a `KpiTileRow` with Pagos, Cobrado and Reembolsos pagados, then a `KpiTileGroup` ("Por forma de pago" or "Por sucursal") with one tile per row (figure: collected; tooltip: "N pagos"), paged by the group. States: no key → one line "Elige un periodo para ver el resumen" (`ListMessageView` compact style, no request); loading → the tiles' placeholder; error → `ErrorBanner` with the localized message and Reintentar in place of the row (the list below still shows). Caption under the row (one line, wraps): the money-received sentence, plus "No aplica: …" from `unappliedFilters`, plus "Solo tu sucursal." when `branchOnly`. The strip is absent without the family right.
- [X] T011 [US1] Wire the strip into `payments_list_screen.dart`: read the filter and the user's access, build the key (T004), render the strip between the filter bar and the table. Keep the regular-tier layout (table fills the remaining height).
- [X] T012 [US1] Tests in `test/widget/features/sales/payments_summary_strip_test.dart` and `payments_list_screen_test.dart` (extended):
  - the three tiles and the method group render from the fake, in the server's order, a zero row as sent;
  - switching "Resumen por" to Sucursal asks once and shows branches; the chip shows; the URL carries `resumen=sucursal`;
  - no period → the message and no request; a failed summary leaves the list working and offers Reintentar;
  - the caption names Verificación and the search box when active; "Solo tu sucursal." when `branchOnly`; the money-received sentence always;
  - a user without the payments family sees no strip and no facet, and the list works as today;
  - the group pages across more rows than one page.

**Checkpoint**: US1 is demoable on its own (quickstart steps 1–5).

---

## Phase 4: User Story 2 — Open the payments behind a figure (Priority: P1)

**Goal**: Cobrado, Pagos, Reembolsos pagados and each group tile open the drill-down with the payments behind them; Explorar's payments cells do the same.

**Independent Test**: tap EFT for March 2025, branch 51; the drill-down totals 3,394,472.85 (quickstart steps 1 and 10).

- [X] T013 [US2] `canOpenDetail` gains `payments` in `lib/features/analytics/domain/detail_query.dart`: CustomerPayments (8) read plus a payments-family object. Add `PaymentDetailRow` beside the other detail entities in `lib/features/analytics/domain/entities/` and its mapping in `analytics_mapper.dart` (`mapDetailPage`), reading `id`, `document_id`, `folio`, `date`, `facility`, `customer_name`, `payment_method`, `amount` and `sums.amount`. Tests in `analytics_mapper_test.dart` and `detail_query_test.dart`: the request (kind `payments`, flag `collected` or `paid_out`, filters), the right check for admin, 33 without 8, 8 without a payments family.
- [X] T014 [US2] Extend `fake_analytics_repository.dart` with a canned `payments` detail page and add fixtures (a collected page with `sums.amount`, a paid-out page, an empty page). Then `lib/features/analytics/domain/payments_detail_link.dart` (pure, in analytics' public files): `paymentsDetailQuery(...)` and `paymentsDetailLocation(...)` to `analyticsDetailPath`, taking **primitives only** (start, end, facilityId, customerId, methodCode, cashSessionId, flag, and an optional `(dimension, value)` for a tapped row), per [data-model.md](data-model.md); it never imports sales' `PaymentsSummaryKey` or `SummaryRow`. An empty row value gives null. Unit test in `test/unit/features/analytics/payments_detail_link_test.dart`: the filters for the KPI taps, a method row (`payment_method` from the code), a branch row (`facility`), the empty value, zero.
- [X] T015 [US2] Detail screen: add `payments` to `kBuiltDetailKinds` and its columns in `presentation/detail/detail_columns.dart` (Folio frozen, mono, linking to the payment through the existing `payment_link_providers` route (`/sales/payments/:paymentId`, from `document_id`); Fecha mono; Cliente; Forma de pago via `paymentMethodLabel`; Sucursal; Importe right-aligned with the sum from `sums.amount` in the footer), the titles from the flag in `analytics_detail_screen.dart` ("Pagos cobrados", "Reembolsos pagados", "Saldo a favor emitido"). Add the four entries to `kMeasureDetail` in `lib/features/analytics/domain/measure_detail.dart` (`collected` and `payments` → collected, `refunds_paid_out` → paid_out, `store_credit_issued` → store_credit). Extend `measure_detail_test.dart` and `detail_columns_test.dart`.
- [X] T016 [US2] In `payments_summary_strip.dart`: with CustomerPayments read and a non-zero figure, Pagos and Cobrado tap into the collected detail, Reembolsos pagados into the paid-out detail, and each group tile into the collected detail of its row, all under the key's period, branch and filters: the strip unpacks its `PaymentsSummaryKey` into T014's primitive arguments. Zero or missing right: no tap, no hover.
- [X] T017 [US2] Tests in `test/widget/features/sales/payments_summary_drilldown_test.dart`: each tile navigates with the right `DetailQuery`; a zero tile is inert; a user with the family but not 8 sees untappable figures; the drill-down screen for `payments` renders the columns, the footer sum from the server and the title; a row tap opens the payment. Add `test/widget/features/analytics/explore_payments_taps_test.dart`: Explorar with a payments fake, a `collected` cell opens the detail with the cell's keys; a user without 8 sees no link.

**Checkpoint**: US2 is demoable (quickstart steps 1 and 10).

---

## Phase 5: User Story 3 — Filter payments by salesperson (Priority: P1, deferred)

**Goal**: not built unless the server ships a `salesperson` filter on `GET /customer-payments` (clarification Q2, research R6).

- [X] T018 [US3] Close the question. Read T002's **Result**.
  - **Server lacks the filter (expected):** write "Deferred to a follow-up; #99 closes without Vendedor" as a **Result** line under this task, confirm no Vendedor control exists on Pagos, and tick it. FR-005's deferral wording is already in the spec.
  - **Server ships it before this runs:** stop and report to the user so the spec and plan are amended and tasks are added (a `CatalogEntityPicker<EmployeeListItem>` over every employee, URL key `vendedor`, the list's `salesperson` and the summary's filter). Do not build it unasked.
  - **Result**: Deferred to a follow-up; #99 closes without Vendedor (T002: the server has no salesperson filter on payments, asked in mbe-api#394). No Vendedor control exists on Pagos.

---

## Phase 6: User Story 4 — Export the payments as shown (Priority: P2)

**Goal**: Pagos offers Exportar… when a period is set and every active filter can be applied to the file.

**Independent Test**: export March 2025, branch 51 as CSV; the file's rows equal the list's count (quickstart steps 3 and 6).

- [X] T019 [US4] The payments export source: a function `paymentsExportSource(...)` in `lib/features/analytics/domain/payments_detail_link.dart`, taking the same primitives as T014 without a flag (sales unpacks its key), returning a `DetailExportSource` of kind `payments` **with no flag**, with the key's period, branch and filters; title "Pagos". Unit test: the source's request and file name for a branch-scoped and an all-branches key.
- [X] T020 [US4] In `payments_list_screen.dart`'s filter row, add **Exportar…** (085's `showAnalyticsExportDialog`) shown only when a key exists (period set), the user has the payments family and CustomerPayments read, and `unappliedFilters` is empty. A refused export (`auth.forbidden` with 113 required) shows its localized message through the dialog's existing error handling.
- [X] T021 [US4] Tests in `test/widget/features/sales/payments_export_test.dart`: Exportar… present with a period and no unapplied filter; absent without a period, with Verificación, with a search, without the family, without 8; the dialog opens with the payments source; a refusal shows the localized message. A large export starts a tracker job that appears in the tracker's state.

**Checkpoint**: US4 is demoable (quickstart step 6).

---

## Phase 7: User Story 5 — Download sales, payments and purchases as CSV (Priority: P1)

**Goal**: Análisis › Descargas CSV, gated by 113, with one range and branch, three file cards and Exportaciones recientes.

**Independent Test**: as admin, download each file for November 2026; row counts match the matching drill-down (quickstart steps 7–8).

- [X] T022 [US5] `lib/features/analytics/domain/csv_download.dart`, following [data-model.md](data-model.md): `CsvFile` (`ventas` → `lines`, `pagos` → `payments`, `compras` → `purchases`) with `needs` (the system object at read plus the family), `source(range, facilityId)` returning a CSV `DetailExportSource` with only the range and facility, and the file name `ventas_<desde>_<hasta>.csv` etc. Add `DownloadsRange` (start, end, facilityId; default last complete month; `fromQuery`/`toQuery` with `desde`, `hasta`, `sucursal`; the fixed own branch for a user without 101 or admin). Add `canOpenDownloads(access)` (113 read) and `availableFiles(access)`. Tests in `test/unit/features/analytics/csv_download_test.dart`: sources and names per file, the default range in January, the round trip, the fixed branch, files for admin, for `qa089downloads` (only pagos), for 113 with none.
- [X] T023 [US5] Route, navigation and gate:
  - `NavBranch.analyticsDownloads = 49` and the Análisis entry "Descargas CSV" (icon `download`) after Explorar in `lib/core/navigation/nav_destinations.dart`, shown with 113;
  - `analyticsDownloadsPath` (`/analytics/downloads`) in `presentation/analytics_paths.dart`;
  - branch 49 in `lib/app/router/app_router.dart`, with its own `_routeGate` clause (`PrivilegeGate(downloadCSVFiles, read)`) **before** the `analyticsPath` prefix clause; an address without the right shows the no-access state.

  Tests in `app_router_test.dart` (extend): the gate for admin, `qa089downloads`, and a user without 113; and a nav test that the entry is absent without 113.
- [X] T024 [US5] `ExportTracker.sourceOf(int jobId) → ExportSource?` in `presentation/export/export_tracker.dart` (the reverse of its `_sources` map), plus a display-status helper `exportDisplayStatus(job, now)` returning Preparando, Listo, Vencido or Falló per the table in [data-model.md](data-model.md) (pending/running; ready with a future `expiry_time`; ready past it; failed). Run build_runner. Tests in `export_tracker_test.dart` (extend): `sourceOf` for a started job and an unknown id; the four statuses with a fixed `now`.
- [X] T025 [US5] `lib/features/analytics/presentation/downloads/downloads_range_bar.dart`: Desde and Hasta with 085's date-range field (default the last complete month), Sucursal (a picker "Todas" + branches for admin or 101; read-only own branch otherwise), all kept in the URL through `DownloadsRange`. A range the server would refuse (end before start) is never offered.
- [X] T026 [US5] `lib/features/analytics/presentation/downloads/csv_file_card.dart` and `downloads_screen.dart`: a `Card` per available file with its title, the description of what the server's file holds today (R7), and "Descargar CSV" (busy while starting). It calls `AnalyticsRepository.createExport(source, csv)` and registers the job with `ExportTracker.start(job, source: source)`; a `ready` answer saves the file at once through 085's file saver with a SnackBar "Descargado"; a pending one shows "Se está preparando; aparecerá en Exportaciones recientes." A refusal shows the localized message. The 10,000-row note under the cards. If the user has 113 but no card is available: "No tienes acceso a ningún archivo." in place of the cards. The screen is one vertical scroll; the cards wrap at regular width and stack at compact.
- [X] T027 [US5] `recent_exports_table.dart`: Exportaciones recientes as a `DataTableView` of the tracker's jobs (newest first, from any screen): Archivo, Filas (right), Estado (`StatusChip` from `exportDisplayStatus`), Disponible hasta (mono), and the action (Descargar when Listo through the file saver; Repetir when Vencido or Falló, starting `sourceOf(id)` again). The caption "Se conservan 24 horas, solo para ti. Se muestran las de esta sesión." and the empty text. Compact: rows as facts (`DataTableView`'s compact mode). Mark the session-only list with `// simplified: this session's jobs only, switch to GET /analytics/exports when mbe-api lists the caller's exports (mbe-api#<number from T002>)`.
- [X] T028 [US5] Tests:
  - **`test/widget/features/analytics/downloads_screen_test.dart`:** admin sees three cards; `qa089downloads`-like access sees Pagos only; 113 with no file rights sees the message; a small file downloads at once (the saver is called, SnackBar shown); a large one shows the preparing message and a Preparando row; Descargar saves; Repetir restarts the same source; Vencido and Falló statuses; a branch-scoped user's Sucursal is fixed; the range is in the URL and Back keeps it; a refusal shows the localized message.
  - **`recent_exports_table_test.dart`** if the table has logic worth isolating (status mapping, action per status, empty state).

**Checkpoint**: US5 is demoable (quickstart steps 7–8).

---

## Phase 8: User Story 6 — Find the payments reports in Reportes (Priority: P2)

**Goal**: Reportes gains Pagos recibidos and Descargas groups opening their targets set up.

**Independent Test**: as admin, open each entry from Reportes and land on its target (quickstart step 9).

- [X] T029 [US6] `ReportGroup.pagos` ("Pagos recibidos") and `ReportGroup.descargas` ("Descargas") after `cobranza` in `lib/features/analytics/domain/ready_reports.dart` (and `reportGroupTitle`), with the three entries of research R8 as `ScreenTarget`s through 088's `needs`: Pagos recibidos → Pagos for the last complete month (needs 8 read); Resumen por forma de pago y sucursal → the same with `resumen=metodo` (8 read + the payments family); Ventas, pagos y compras en CSV → Descargas CSV (113). The second entry opens the same view as the first, since `resumen=metodo` is the default and omitted from the URL; it stays a separate entry because the canvas and legacy §36 list it, and it differs in its needs. Pagos' route is `/sales/payments` with `date-from` and `date-to` set from the last complete month. Unit tests in `ready_reports_test.dart` (extend): each entry's location for a fixed `today` (including January), the listing rules for admin, 8 only, 113 only, none, and that an empty group is absent.
- [X] T030 [US6] `reports_screen.dart`: render the two groups and navigate (`go` to the targets). Tests in `reports_group_test.dart` (extend): the entries for admin; with 8 and no family only the first; with 113 only the Descargas group; Reportes itself staying gated on any measure family (086 R2).

**Checkpoint**: US6 is demoable (quickstart step 9).

---

## Phase 9: User Story 7 — Use all of it on a phone (Priority: P2)

**Goal**: Pagos and Descargas CSV are fully usable at phone width and the largest text size, each in one vertical scroll.

**Independent Test**: repeat quickstart steps 1, 4 and 7 at phone width and the largest text with no sideways page scroll (quickstart step 11).

- [X] T031 [US7] Compact tier of Pagos in `payments_list_screen.dart` and `payments_summary_strip.dart`: one `CustomScrollView` (filter bar, the summary, then the table shrink-wrapped), the KPI row wrapping two by two (`KpiTileRow.twoUpWidth`), the group paged below it, the caption wrapping. Follow 087's and 088's compact pattern; read their screens first.
- [X] T032 [US7] Compact tier of Descargas CSV: the range bar stacking, the cards in one column, the recent exports as facts, all in one `CustomScrollView`. Check every action stays reachable at the largest text.
  - **Result**: built as one `SingleChildScrollView` (the screen has no paged list, so no sliver is needed): range bar stacks, cards in one column, the recent exports table below. Every action stays reachable at the largest text (downloads_large_text_test).
- [X] T033 [US7] Largest-text and compact tests: `test/widget/features/sales/payments_summary_large_text_test.dart` and `test/widget/features/analytics/downloads_large_text_test.dart` (no overflow, nothing clipped, one vertical scroll), and the `payments` drill-down at compact in `analytics_detail_compact_test.dart` (extend).
- [X] T034 [US7] Goldens in `test/golden/payments_downloads_golden_test.dart` with `expectGoldenMatrix`: Pagos with the strip (data, no period, error), Descargas CSV (three cards with one job of each status, Pagos-only access), at regular and compact. Run them locally, check them by eye, then restore `test/golden/failures` and `test/screenshots/failures` (see Test-run traps). Local drift in other golden files is known (mbe-ui#209); only the new files must pass.
  - **Result**: 5 matrices (20 images) in test/golden/goldens: payments_summary, _no_period, _error, downloads_admin (one job per status), downloads_payments_only. Checked by eye; that review found and fixed the summary strip and Descargas text sitting outside the cards' inset (#446 leading edge) and the doubled gap between phone cards. Failure folders restored.

**Checkpoint**: US7 is done; the stories are complete.

---

## Phase 10: Polish & cross-cutting

- [X] T035 [P] `test/integration/payments_downloads_live_test.dart` (live, on its own). Fixtures are found at run time. Cover:
  - the summary's `totals` equal a plain `payments`/`collected` query for the same period and branch;
  - each method row's detail `sums.amount` equals its figure, and the detail `total` equals the row's `payments`;
  - `paid_out` detail equals Reembolsos pagados;
  - a CSV export of the payments detail is ready with `row_count` equal to the unflagged detail's `total`;
  - an all-branches summary for `qa089downloads` (branch-scoped, 33 without 101; check it lacks 101) is limited to its branch (`branchOnly`);
  - an unfiltered multi-day export by an account without 113 is `auth.forbidden`.
  - **Result**: 6/6 pass on test.api 2026-12-18: March 2025 F51 432 payments / $6,263,810.52 equal a plain query; 5 method rows reconcile with their collected drill-down (sum and count); paid_out = $0.00 = Reembolsos pagados; last month's Pagos CSV ready with 17 rows = detail total; qa089downloads asking for every branch gets F51 only (branchOnly); qa085sales lines export refused `auth.forbidden`.
- [X] T036 [P] `integration_test/payments_downloads_quickstart_test.dart` (macOS, `caffeinate -dims`). It should:
  - open Pagos, set March 2025 and see the method group;
  - tap a method and see the drill-down total;
  - open Análisis › Descargas CSV and download the Pagos file for November 2026;
  - open Reportes › Pagos recibidos and land on Pagos with the month set.
  - **Result**: steps 1–3 pass (KPI row = server, EFT drill-down = $3,394,472.85, Pagos CSV saved). Step 4 fails: Reportes shows "No se pudo cargar la lista" because GET /analytics/catalog now carries measure `units_in_value` (mbe-api #387, merged) that the generated client cannot deserialize. Not caused by this spec; it breaks Explorar and Reportes on main too. Needs a client regeneration (fix branch).
  - **Re-run 2026-12-19** after the regenerated client (PR #494) was merged into this branch: 4/4 pass, including Reportes › Pagos recibidos landing on Pagos for last month.
- [X] T037 Run the final checks and write a **Result** line under this task:
  - `flutter analyze`;
  - `dart format` on the changed files;
  - the guard tests (formatting, l10n parity, catalog coverage, serializers guard);
  - the unit, widget and golden suites without the `.env` defines;
  - the live and device tests on their own.

  Grep the changed files for `NumberFormat`, `DateFormat`, `toStringAsFixed`, `double.parse` on server figures, and spacing literals. Confirm FR-017 and FR-020: no figure computed on the client, no file built or reshaped, no Vendedor control, and every server gap listed in research R14 and filed as the issue recorded in T002. Update plan.md's "Known gaps" if anything new turns up.
  - **Result**: flutter analyze clean; dart format clean on the 54 changed files; unit + widget 9,801 pass (guard tests included); new goldens pass; live 6/6, device 3/4 (step 4 blocked by the client/catalog mismatch, see T036; 4/4 after PR #494). No NumberFormat/DateFormat/toStringAsFixed/double.parse or spacing literals in changed lib files. No figure computed on the client, no CSV built or reshaped, no Vendedor control; gaps in R14/mbe-api#394. Lane-test fixes: Exportar… takes its icon form with scaled text (action bar overflow), unused group-title strings removed. New known gaps added to plan.md.
- [X] T038 Update `docs/reports-roadmap.md`: row 4 to "Merged (#490)" and row 5 to this spec's status (PR number once known, manual-checks issue), and note the gaps still open in mbe-api (R14).
  - **Result**: row 4 → "Merged, #490"; row 5 → implemented, PR not yet opened; later updated to PR #492 and manual checks #493.
- [X] T039 Manual walkthrough (quickstart steps 1–11) on desktop, web and phone, tracked in the manual-checks issue opened with the PR (label `test`). Tick this task when the issue closes, with a **Coverage** note. **Result (2026-12-29, mbe-ui#493):** the ten desktop and web steps and the phone checks pass on Chrome and a Pixel 7, largest text size included. See Coverage notes below.

---

## Dependencies & execution order

- **Setup (T001–T002)** → **Foundational (T003–T006)** → the stories.
- **US1 (T007–T012)** needs T004, T005.
- **US2 (T013–T017)** needs US1's strip (T010) for the taps (T016); T013–T015 only need the foundation and can start earlier.
- **US3 (T018)** needs T002.
- **US4 (T019–T021)** needs T004 and US1's screen wiring (T011); T019 reuses `payments_detail_link.dart`'s neighbours.
- **US5 (T022–T028)** needs only the foundation (T003, T006); T027 needs T024 and T026.
- **US6 (T029–T030)** needs US5's route (T023) and US1's period parameters.
- **US7 (T031–T034)** comes after US1, US2 and US5.
- **Polish (T035–T039)** comes last.

## Parallel examples

- **After T003 and T004:** T005 (summary repository) and T006 (errors) run together, apart from build_runner.
- **After the foundation, three lanes:**
  - Pagos: T007 → T008 → T009 → T010 → T011 → T012, then T016/T017 and T019 → T021;
  - Drill-down: T013 → T014 → T015 (analytics files, no screens shared with Pagos until T016);
  - Descargas: T022 → T023 → T024 → T025 → T026 → T027 → T028.

  Different files, no build_runner except where noted.
- **Polish:** T035 and T036 together.

## Implementation strategy

- **MVP:** US1, US2 and US5. The payments summary with its drill-down, and Descargas CSV with its three files.
- **Then:**
  - US4 (Exportar… on Pagos);
  - US6 (Reportes);
  - US7 (phone tier and goldens).
- **US3 (Vendedor)** stays deferred until mbe-api ships the filter; T018 only records the decision.
- **Each checkpoint is demoable** against quickstart.md.

## Coverage notes (T039, 2026-12-29)

- **Ran:** summary cards, filters, the summary by branch, export, Descargas CSV (a year of 70,683 sales rows too), the accounts with fewer rights, Reportes, the drill-down, English and the phone steps.
- **Not checked:** Repetir, which appears only after an export fails or expires (24 h); macOS by hand.
- **Follow-ups:** #617–#621. Every follow-up in mbe-ui is fixed and closed. mbe-api#439 (CSV columns that are always empty) is still open.
- **Canvas:** no Vendedor filter in Pagos, Recientes lists only this session's exports, the summary is a row of figures with a "Resumen por" filter, and Descargas CSV also has Comisiones and Facturas, with fewer columns listed.
