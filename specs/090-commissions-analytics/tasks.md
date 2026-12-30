---
description: "Task list for 090-commissions-analytics"
---

# Tasks: Commissions analytics

**Input**: Design documents from `specs/090-commissions-analytics/`

**Prerequisites**:
- plan.md and spec.md (with its Clarifications);
- research.md (R1–R14) and data-model.md;
- contracts/ui-contract.md and contracts/repository.md;
- quickstart.md.

The canvas artboard "Comisiones del mes, extendida" (`artifacts/analytics-canvas/Commissions.dc.html`) stands in for wireframes. Where the plan departs from it (Provisional as a chip in the strip, "Agrupar por" as a segmented choice, the chart as the core bar chart, Mis comisiones in Finanzas), the plan wins. The precedents are spec 089's Pagos strip and Exportar… (`lib/features/sales/presentation/payments/`), spec 088's receivables drill-downs, spec 085's drill-down and export pieces, and spec 078's month screen (`lib/features/commissions/presentation/periods/`).

**Tests**: The constitution's quality gates require tests, so test tasks sit inside each story, after the code they cover.

**Organization**: Grouped by user story (US1–US8, spec.md).
- **P1 (the MVP):** US1 Provisional and the month's figures, US2 grouping, US4 drill-down, US6 Mis comisiones.
- **P2:** US3 the 6-month chart, US5 Exportar… and the CSV file, US7 Reportes, US8 phone width.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallelizable (different files, no dependency on an incomplete task)
- **[Story]**: US1–US8 as above

## Cross-story notes

### Shared files

Do these sequentially, not in parallel:
- **`lib/features/commissions/presentation/periods/commission_month_screen.dart`:** T013 (US1) wires the section and Provisional, T017 (US2) the grouping address, T033 (US5) adds Exportar…, T036 (US8) the compact tier.
- **`lib/features/commissions/presentation/periods/commission_analytics_section.dart`:** T012 (US1) builds it, T016 (US2) adds grouping, T022 (US4) the taps, T025 (US6) its own-commissions mode, T029 (US3) the chart, T036 (US8) the compact layout.
- **`lib/features/analytics/domain/commission_detail_link.dart`:** T019 (US4) creates it, T031 (US5) adds the export source beside it. Analytics files take primitives only and never import commissions types (plan, Constitution Check I).
- **`lib/features/analytics/domain/detail_query.dart`, `measure_detail.dart` and `presentation/detail/detail_columns.dart`:** T019 and T020 (US4) only.
- **`lib/app/router/app_router.dart` and `lib/core/navigation/nav_destinations.dart`:** T006 (gates), T021 (drill-down route), T024 (Mis comisiones) only, in that order.
- **`lib/core/access/user.dart` and `access_control.dart`:** T004 only.
- **`lib/features/analytics/domain/ready_reports.dart`, `presentation/reports/reports_screen.dart`:** T034–T035 (US7) only.
- **`lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`:** T003 adds every key once, appended in the compact one-line style. Never `json.dump` the whole file. If a later task needs another key, add it the same way and run `flutter gen-l10n`. Never hand-edit `lib/l10n/app_localizations*.dart`.
- **Fixtures and fakes:** `test/unit/features/commissions/commission_analytics_fixtures.dart` and `fake_commission_analytics_repository.dart` are created by T008 only; later tasks add fixtures at the end of the file.

### Generated code

- After editing a freezed or `@riverpod` file, run `dart run build_runner build --delete-conflicting-outputs` at the repo root.
- Never run two build_runner processes at once, so tasks that both need it are not marked [P] against each other.
- Never pass `--build-filter`.
- If the run drifts unrelated freezed files (doc-only changes), revert them.
- No client regeneration is needed: `AnalyticsApi` already has `query`, `detail`, exports and the catalog, and the generated `DetailKind` already has `commission_lines`.

### Formatting

Format only the files you changed (`dart format <files>`). Never `dart format .`, and never format `lib/generated/`.

### Figures

- **Every figure goes through `formattersProvider`** (constitution §V). No `NumberFormat`, no `DateFormat`, no `toStringAsFixed`, and no `double` for server figures. The chart's bar lengths are the only `double` conversion, as in 085's `SeriesChartCard`.
- **The client never adds, subtracts or derives a figure** (FR-013). Totals, counts and rows are shown as the server sends them.
- Ids and standalone dates in tables and tiles are mono.
- Commission rates through `display.percent`.

### Rights

A missing right means the control or section is absent, never disabled (§IV). Cite the system-object number where a gate is written:
- Commissions by salesperson 112; Sales orders 7; CSV downloads 113; Facility-wide reads 101.
- **Mis comisiones** has no SystemObject: it is gated by `CommissionAgentGate` (plan, Complexity Tracking).

### Simplifications

Any shortcut carries a comment `// simplified: <ceiling>, <what to do when it binds>`. This plan records:
- The sign-in makes one catalog call to learn the user reads only their own commissions, until `UserResponse` carries the flag (R2, R12).
- Agent names in the commission drill-down come from the employee lookup, until the detail carries them (R12).

Each comment names the mbe-api issue number recorded in T002 (the R12 request).

### Test-run traps

- Never run the whole suite with the `.env` defines (they flip tests that expect no credentials). Run live and device tests on their own with `--dart-define-from-file=.env.settings --dart-define-from-file=.env`.
- Device tests need `caffeinate -dims`.
- Riverpod 3 retries failed providers, so test containers need `retry: (_, _) => null`.
- Restore `test/golden/failures` and `test/screenshots/failures` after a local golden run (`git checkout -- <dir> && git clean -fdq <dir>`). Never `git stash` around golden runs.
- Timers: use `fakeAsync` or `tester.pump(duration)`, never real waits.
- Spec 078's tests (`test/widget/features/commissions/commission_month_screen_test.dart`, `commission_large_text_test.dart`, `test/unit/features/commissions/`) pin the keys of the table and total this spec replaces; update them in the task that replaces the widget, not later.

---

## Phase 1: Setup

**Purpose**: a known-good baseline, the data to check against, and the mbe-api request.

- [X] T001 Establish the baseline. Run `flutter analyze` and these tests:
  - `test/unit/features/commissions/`, `test/widget/features/commissions/`;
  - `test/unit/features/auth/`, `test/unit/core/access/`, `test/unit/core/navigation/`;
  - `test/unit/features/analytics/`, `test/widget/features/analytics/`, `test/widget/core/charts/`;
  - `test/unit/app/router/app_router_test.dart`, `test/unit/core/errors/catalog_coverage_test.dart`;
  - `test/unit/core/formatting_guard_test.dart`, `test/unit/core/l10n_parity_test.dart`.

  Record any failure that predates this feature, so it isn't blamed on the new code. Write the result (date, counts) as a **Result** line under this task.

  **Result (2026-12-19):** `flutter analyze` clean. 1,618 tests pass, 0 fail. `test/unit/core/access/` does not exist (the access tests are `test/unit/features/auth/access_control_test.dart`), so the `loading` error for that path is not a failure; use the auth path for T004.
- [X] T002 Quickstart step 0, as admin (`MBE_POS_*`), with a `python3 -I` probe from the repo root that reuses `tool/seed_test_accounts.py`'s `Api`/`read_env`. Never print a password. Record as a **Result** line:
  - the figures of quickstart step 0 (August 2026 by agent, label and participation; the series April–September with statuses), re-run to confirm the dev data hasn't moved;
  - that `qa090agent` (employee 17, no grants) and `qa090commissions` (112 read, branch 51) log in, from the credentials already in `.env` (`QA090AGENT_*`, `QA090COMMISSIONS_*`); re-create them as research R14 says if a DB reset removed them;
  - that the catalog as `qa090agent` lists only `commissions`-family measures and as `qa090commissions` the same family (R2), and that as `qanoaccess` it is refused;
  - **the mbe-api issue (research R12, FR-016):** draft the body (agent flag on `UserResponse`; spec 078's month routes vs the analytics scope for a branch-scoped 112 holder; salesperson names on the `commission_lines` detail and CSV) in the session scratchpad and file it in mictlanix/mbe-api **only after the user approves**; record its number here. Until it is filed, `// simplified:` comments cite "mbe-api request, research R12" and the work goes on; T041 back-fills the number in every such comment once it exists. Do not file without approval.

  **Result (2026-12-19):** re-run as admin, August 2026: total 167,871.50 / base 10,176,392.38 / 941 lines by agent (6 rows), by label (14 rows) and by participation (3 rows); the series' first rows answer. `qa090agent` and `qa090commissions` log in; the catalog for each lists only the `commissions` family; by agent, `qa090agent` gets 25,763.59 / 232 lines and `qa090commissions` 25,763.59 / 518 lines (branch 51), as research R1 and R5 say. Totals come as strings (`"941"` for lines): the repository parses the count. The mbe-api issue (research R12, plus a fourth point on export rights from T039) was filed with approval as **mictlanix/mbe-api#395**; the two `// simplified:` comments cite it.

---

## Phase 2: Foundational (blocks all user stories)

**Purpose**: strings, the session flag, the gates, and the commissions analytics types and repository.

- [X] T003 [P] Add every string of [contracts/ui-contract.md](contracts/ui-contract.md) to `lib/l10n/app_es.arb` and `lib/l10n/app_en.arb`, reusing existing `commission*`, `analyticsMeasure*` and `analyticsReports*` keys where the text matches (for example `commissionColumnAgent`, `commissionColumnScheme`, `commissionColumnLines`, `commissionColumnCommission`, `commissionNoLabel`, `commissionMonthTotal`). Run `flutter gen-l10n` and keep `test/unit/core/l10n_parity_test.dart` green. Check for existing keys before adding, to avoid duplicates.
  - **Month screen:** Provisional, Exportar… (title "Comisiones"), Agrupar por (Agente, Etiqueta, Participación), the column titles Base and Partidas, "Solo agentes de tu sucursal.", "Últimos 6 meses", "Claro = provisional.", "Sin partidas", "Abrir en Explorar", the summary and series error texts.
  - **Mis comisiones:** the menu entry and the screen title.
  - **Drill-down:** the title "Partidas de comisión" and its column titles (Pedido, Pagado, Cliente, Producto, Etiqueta, Participación, Base, Tasa, Comisión, Agente).
  - **Descargas CSV:** the Comisiones card title and description (as the server's file is, R9).
  - **Reportes:** the group title "Comisiones" and the four entry titles and subtitles.

  **Result:** every string of the UI contract added in the compact one-line style (es + en) and `flutter gen-l10n` run. Reused `commissionColumn*`, `commissionMonthTotal`, `commissionNoLabel`, `commissionMonthEmpty`, `analyticsExploreExport` and `analyticsExploreGroupBy`. `commissionExportScope` is added for the export dialog (T033).
To use the command line arguments, delete the l10n.yaml file in the Flutter project. run; reused , , , ,  and .  is added for the export dialog (T033).

- [X] T004 Session flag (research R2, data-model "Session"): add `@Default(false) bool readsOwnCommissionsOnly` to `User` in `lib/core/access/user.dart` (keep it out of `User.fromResponse`: the response has no such field; it is set by `copyWith`). Add the getter `bool get readsOwnCommissionsOnly` to `AccessControlService` in `lib/core/access/access_control.dart` (false while signed out). Run build_runner. Tests in `test/unit/core/access/access_control_test.dart`: false by default; true when the user carries it; false when signed out; an administrator with the flag set reads false (the server never sets it for them, but the service must not rely on that).

  **Result:** `User.readsOwnCommissionsOnly` and `AccessControlService.readsOwnCommissionsOnly` (false for an administrator and while signed out). The tests are in `test/unit/features/auth/access_control_test.dart` (the path T001 found).

- [X] T005 Learn the flag at sign-in (research R2), in `lib/features/auth/data/auth_repository_impl.dart`: after `/auth/me`, when the user is not an administrator, has no 112 read in `privileges` and has an `employeeId`, call the generated `AnalyticsApi.readCatalogApiV1AnalyticsCatalogGet()` and return the user `copyWith(readsOwnCommissionsOnly: measures.any((m) => m.family == 'commissions'))`. Any `DioException` leaves it false and never fails `me()`. Give the repository the `AnalyticsApi` where `AuthApi` is built (find its provider under `lib/features/auth/`). Add the `// simplified:` comment (R2, the mbe-api issue). Grep every place that replaces the session `User` (sign-in, session restore, profile or session-version refresh, `User.fromResponse` callers under `lib/features/auth/` and `lib/core/`) and make sure each goes through `me()` or keeps the flag. Tests in `test/unit/features/auth/auth_repository_impl_test.dart` (and the auth notifier's tests for a refresh keeping the flag):
  - an administrator: no catalog call, false;
  - a 112 holder: no catalog call, false;
  - no employee: no catalog call, false;
  - a non-admin without 112 whose catalog lists a `commissions` measure: true;
  - the same with a catalog of other families only: false;
  - a catalog refusal (403) and a network error: false, `me()` still succeeds.

  **Result:** `AuthRepositoryImpl.me()` asks the catalog only for a non-administrator without 112 who has an employee; a refusal or network error leaves the flag off. Tests: administrator, 112 holder, commissions catalog, other-family catalog, 403 and network error. 'No employee' is not testable through the wire (`employee_id` is required in `UserResponse`), so the `employeeId == null` guard has no wire test. The session user is replaced only through `me()` (sign-in, restore, refresh), so a refresh sets the flag again; `copyWith(mustChangePassword)` keeps it.

- [X] T006 Gates (research R3, data-model "NavGate"):
  - in `lib/core/navigation/nav_destination.dart` add `CommissionAgentGate` and the `allowOwnCommissions` flag (default false) on `AnyPrivilegeGate`;
  - handle both in every `switch` over `NavGate`: `_isVisible` in `lib/core/navigation/nav_destinations.dart` and the redirect in `lib/app/router/app_router.dart` (the `allowed` switch);
  - tests in `test/unit/core/navigation/nav_destinations_test.dart` (an entry with `CommissionAgentGate` is visible with the flag and absent without; an `AnyPrivilegeGate` with `allowOwnCommissions` is visible to the flag alone) and `test/unit/app/router/app_router_test.dart` (the redirect allows the flag, sends others home).

  No route or entry uses them yet.

  **Result:** `CommissionAgentGate` and `AnyPrivilegeGate.allowOwnCommissions` are handled in `_isVisible` and the router redirect. No route or entry uses them yet, so their tests are written with the first use: T021 (the drill-down route, the `allowOwnCommissions` clause) and T024 (the Mis comisiones entry and route, `CommissionAgentGate`).

- [X] T007 Commissions analytics domain types, following [data-model.md](data-model.md), freezed where the repo does, in `lib/features/commissions/domain/entities/commission_analytics.dart`: `CommissionGroupBy` (with `fromWire(String?, {required bool agentChosen})`), `CommissionSummaryKey`, `CommissionSummary` (`branchOnly` included), `CommissionGroupRow`, `CommissionSeriesKey` (with its 6-month range), `CommissionSeriesPoint`, `CommissionSeries`. Run build_runner. Tests in `test/unit/features/commissions/commission_analytics_entities_test.dart`:
  - `fromWire`: absent, unknown, each value; `agente` with an agent chosen reads as `label`; absent with an agent chosen is `label`;
  - the series range: 5 months before through the month, across a year boundary;
  - key equality.

  **Result:** entities in `commission_analytics.dart` (the drill is `({String dimension, String value})` records, so the commissions domain imports no API types); tests in `commission_analytics_entities_test.dart`.

- [X] T008 Commissions analytics repository, following [contracts/repository.md](contracts/repository.md):
  - `lib/features/commissions/domain/repositories/commission_analytics_repository.dart` with `summary` and `series`;
  - `lib/features/commissions/data/commission_analytics_repository_impl.dart`, building `POST /analytics/query` as the contract says (no `comparison`, no `facility`, no `top`) and mapping `totals.values`, `rows` in the server's order (value `null` kept as `null`), each row's `drill`, and `branchOnly` from `definition.facility`; the series places each row in its slot by its `date` value, leaving missing months null;
  - errors through the shared mapping to `AppError`;
  - `FakeCommissionAnalyticsRepository` and `commission_analytics_fixtures.dart` under `test/unit/features/commissions/` (August 2026 by agent with 3 agents; by label with a `(none)` row; by participation; a series with July–September and a missing month; a `branchOnly` summary; an error);
  - `commission_analytics_repository_impl_test.dart`: the request sent (measures, dimension, dates, the salesperson filter), the mapping, the `(none)` row, a missing series month, `branchOnly`, an error mapped.

  **Result:** repository, fake, fixtures and tests (15 pass). Totals come as strings: the repository parses the count (`"941"`), and `branchOnly` is `definition.facility != null` (no facility is ever asked).

- [X] T009 [P] Errors (research R13): confirm `auth.forbidden`, `facility.other_facility`, `analytics.period_invalid` and `resource.not_found` are localized in `lib/core/errors/localize_problem.dart` and that `specs/058-localized-api-errors/contracts/code-scope.tsv` lists the analytics query, detail, export and catalog routes. Add nothing unless a check fails; keep `test/unit/core/errors/catalog_coverage_test.dart` green. Write the finding as a **Result** line.

  **Result:** `auth.forbidden`, `facility.other_facility`, `analytics.period_invalid` and `resource.not_found` are in `code-scope.tsv` for the query, detail and export routes; `GET /analytics/catalog` is not listed, which is right because the sign-in swallows its refusal. `catalog_coverage_test` and `l10n_parity_test` pass. Nothing added.

**Checkpoint**: strings, the session flag, the gates, the types and the repository are done. The stories can start.

---

## Phase 3: User Story 1 — See a month's commissions, and whether they are final (Priority: P1) 🎯 MVP

**Goal**: the month screen shows Provisional, a KPI row and the agents table with the server's base, lines and commission.

**Independent test**: an open month and a closed month: the badge shows on the first only, and the KPI row and agents table equal the server's figures (spec US1).

- [X] T010 [US1] Providers in `lib/features/commissions/presentation/periods/commission_analytics_providers.dart`: `commissionSummaryProvider(CommissionSummaryKey)` and `commissionSeriesProvider(CommissionSeriesKey)`, autoDispose, `retry`-safe, reading the repository (provider in the same file or beside `commission_repository_impl`'s). Invalidate both where spec 078's month is invalidated after close, reopen and pay (`commission_period_actions.dart`). Run build_runner. Tests in `test/unit/features/commissions/commission_analytics_providers_test.dart`: a key returns the fake's summary; the actions' invalidation refetches.

  **Result:** commissionSummaryProvider and commissionSeriesProvider; period actions invalidate both. Tests in commission_analytics_providers_test.dart.

- [X] T011 [P] [US1] Provisional chip in `lib/features/commissions/presentation/periods/commission_period_status_chip.dart` (or a sibling `commission_provisional_chip.dart`): a `StatusChip` in the warning tone labelled "Provisional" with key `commission_provisional`, shown by the strip for an open month. Tests added to `test/widget/features/commissions/commission_period_status_chip_test.dart`: label and tone; absent for closed and paid.

  **Result:** CommissionProvisionalChip (key commission_provisional, warning tone); test added.

- [X] T012 [US1] The analytics section, first part, in `lib/features/commissions/presentation/periods/commission_analytics_section.dart` (a `ConsumerWidget` taking the month, the agent id and a mode; the `own` mode comes in T029): the KPI row (`KpiTileRow`, key `commission_kpis`) with Comisión, Base and Partidas from `CommissionSummary`; the "Solo agentes de tu sucursal." caption when `branchOnly`; the Agente table (`DataTableView`, key `commission_groups_table`: Agente, Esquema from `commissionAgentsProvider`, Base, Partidas, Comisión, a last "Total del mes" row; compact: name + commission rows in a `Card`); the empty state; the section's own `ErrorBanner` with Reintentar on failure. Money through `formattersProvider`, ids mono. The KPI row, caption and every text line sit on the content column's leading edge: horizontal `spacing.cardPadding` inset, as 089's summary strip (constitution §VI, #446). An agent row's tap keeps choosing the agent (spec 078's behaviour, through a callback from the screen); the drill-down taps come in T022.

  **Result:** CommissionAnalyticsSection: KPI row, branch caption, grouping table (phone card tier), empty and error states.

- [X] T013 [US1] Wire the month screen (`commission_month_screen.dart`): show the Provisional chip in the strip when `period.status == open`; replace `_allAgents`' total row and agents table with the section when no agent is chosen (keep the audit line, banner and actions). Update spec 078's tests that pin the replaced keys.

  **Result:** Month screen shows the chip for open periods, the section replaces the old totals and by-label table; 078 tests updated.

- [X] T014 [US1] Widget tests in `test/widget/features/commissions/commission_analytics_section_test.dart` and `commission_month_screen_test.dart`, with the fake repository and the spec 078 harness:
  - Provisional on an open and on a reopened month; absent on closed and paid;
  - the KPI row equals the fixture's totals, nothing derived (the table's rows summed differently from the totals still shows the totals);
  - the agents table rows, the scheme column and the total row;
  - the empty month; the `branchOnly` caption; a summary error with its banner while the audit line and actions still show.

  **Result:** commission_analytics_section_test.dart (23 tests).

**Checkpoint**: US1 is demoable: quickstart steps 1–2.

---

## Phase 4: User Story 2 — Group by agent, label or participation (Priority: P1)

**Goal**: "Agrupar por" switches the table between agent, label and participation, kept in the address.

**Independent test**: for one month, each grouping's rows equal the server's figures for that grouping and the total (spec US2).

- [X] T015 [P] [US2] The address (research R6): `commissionMonthPath(month, {agentId, groupBy})` in `commission_month_screen.dart` carries `agrupar` (absent for the default), the month route's parser in `lib/features/commissions/presentation/periods/commission_periods_screen.dart` or where `commissionMonthRoute()` is defined reads it with `CommissionGroupBy.fromWire(..., agentChosen: agentId != null)`, and the ‹ › buttons keep it. Tests in `test/unit/features/commissions/commission_month_path_test.dart`: build and parse, round trip, the downgrade with an agent chosen.

  **Result:** commissionMonthPath writes agrupar only when not the default; commission_month_path_test.dart.

- [X] T016 [US2] Grouping in the section: the `SegmentedButton` (key `commission_group_by`; Agente is not offered while an agent is chosen), and the Etiqueta and Participación tables (name, Base, Partidas, Comisión, the total row; `(none)` reads "Sin etiqueta"). A segment change navigates with `context.replace` to the new address. The summary key uses the chosen grouping and agent.

  **Result:** Agrupar por SegmentedButton; Agente hidden with an agent chosen or in own mode.

- [X] T017 [US2] Wire the grouping into the month screen: pass `groupBy` from the route to the section; an agent chip (spec 078's) keeps working and now also filters the KPI row and the tables. Update spec 078's tests that pin the old tables.

  **Result:** groupBy from the route; clearing the agent drops the grouping (keepGrouping: false).

- [X] T018 [US2] Widget tests added to `commission_analytics_section_test.dart`: each segment shows its table from the fixtures; the `(none)` row's text; an agent chosen hides Agente and defaults to Etiqueta; the address keeps the grouping across a month change; the KPI row equals the server for each grouping.

  **Result:** Grouping tests added to the section tests.

**Checkpoint**: US2 is demoable: quickstart steps 1 and 3.

---

## Phase 5: User Story 4 — Open the lines behind a figure (Priority: P1)

**Goal**: figures open the commission lines behind them, and the lines total the figure.

**Independent test**: for each grouping, a row's drill-down totals exactly that row's commission (spec US4).

- [X] T019 [US4] Analytics domain, in `lib/features/analytics/domain/`:
  - `detail_query.dart`: `canOpenDetail` for `commission_lines` = 112 read or `access.readsOwnCommissionsOnly`;
  - `measure_detail.dart`: `commission`, `commission_base`, `commission_lines` → `MeasureDetail(commission_lines, reconciles: true)`; update the map's comment;
  - `commission_detail_link.dart` (new, primitives only): `commissionLinesDetailQuery({start, end, agentId, filters})`, `commissionLinesDetailLocation(...)` under `analyticsDetailPath`.

  Tests: `canOpenDetail` for admin, 112, agent flag, none; the three measures map; the query's dates, salesperson and extra filters; the address round trip through the detail screen's parser.

  **Result:** canOpenDetail, kMeasureDetail and commission_detail_link.dart; tests in detail_query_test, measure_detail_test, commission_detail_link_test. accessFor gained readsOwnCommissionsOnly.

- [X] T020 [US4] Drill-down columns and title, in `lib/features/analytics/presentation/detail/detail_columns.dart` and the title mapping (research R8): Pedido, Pagado, Cliente, Producto, Etiqueta, Participación, Base, Tasa, Comisión, plus Agente for holders of 112 (`employeeDisplayNameProvider`, or `entityRef`). Values from the item's `figures.values`; Tasa through `display.percent`; a refund line's negative amounts as sent. The sums Comisión (`sums.amount`) and Base (`sums.base`). The Pedido cell links to the sales order with 7 read, plain text otherwise. Add the `// simplified:` comment for the agent name. Tests in the existing detail widget tests: columns for 112 and for the agent flag (no Agente column), the sums, the link and its absence without 7, a refund line.

  **Result:** commission_lines columns, title and Comision/Base sums; tests in detail_columns_test and analytics_detail_screen_test (Agente column absent for the agent flag).

- [X] T021 [US4] Route gate: in `lib/app/router/app_router.dart` give `/analytics/detail` its own `_routeGate` clause before the `analyticsPath` prefix clause: `AnyPrivilegeGate(kMeasureFamilyReadPairs, allowOwnCommissions: true)` (research R3). Test in `app_router_test.dart`: a 112-only user, an agent and a tile-family user are allowed; `qanoaccess` is sent home; Tablero itself keeps the tile-family gate.

  **Result:** The /analytics/detail clause; tests in the 090 group of app_router_test.dart: agent, 112-only and tile-family users reach it, no access is sent home, Tablero keeps its tile-family gate.

- [X] T022 [US4] Taps in the section: the Comisión tile and each Etiqueta and Participación row's commission open the drill-down (`commissionLinesDetailLocation`, the month's dates, the chosen agent, the row's `drill` as filters, `""` for none), only when `canOpenDetail` holds and the figure isn't zero; an agent row keeps choosing the agent (spec 078). Tests added to `commission_analytics_section_test.dart`: each tap pushes the expected address; zero is inert; no tap without the right.

  **Result:** Section taps open the lines; tests with /analytics/detail addresses.

- [X] T023 [P] [US4] Explorar's cells: widget tests added to `test/widget/features/analytics/explore_table_test.dart` (and `explore_result_view` tests if they own the tap): the three commission measures open the `commission_lines` drill-down for a 112 holder; a `(none)` label row is inert; no tap without 112.

  **Result:** explore_commission_taps_test.dart (new file): three measures open the lines, (none) row inert, no tap without 112.

**Checkpoint**: US4 is demoable: quickstart steps 1 and 9.

---

## Phase 6: User Story 6 — An agent sees their own commissions (Priority: P1)

**Goal**: a commission agent without 112 opens Mis comisiones and sees only their own figures and lines.

**Independent test**: as `qa090agent`, the figures and lines are theirs only, equal to the server's, and nothing names another agent (spec US6).

- [X] T024 [US6] Route and menu (research R10, plan "Source Code"): `NavBranch.myCommissions = 50` and a Finanzas entry "Mis comisiones" (`my-commissions`, route `/my-commissions`, `CommissionAgentGate`) after Comisiones in `lib/core/navigation/nav_destinations.dart`; the shell branch and the `/my-commissions/:year/:month` route in `lib/app/router/app_router.dart` (builds `MyCommissionsScreen`), `/my-commissions` redirecting to the current month, and a `_routeGate` clause (`CommissionAgentGate`) for the prefix. Tests in `nav_destinations_test.dart` (the entry for the flag, absent for a 112 holder, an admin and `qanoaccess`; branch indexes still unique) and `app_router_test.dart` (the gate, the redirect).

  **Result:** NavBranch.myCommissions = 50, Finanzas entry my-commissions (CommissionAgentGate), myCommissionsRoute() as the last shell branch plus its _routeGate clause; tests in nav_destinations_test and app_router_test (branch count now 51).

- [X] T025 [US6] Section `own` mode in `commission_analytics_section.dart`: the groupings are Etiqueta (default) and Participación only, no agent table or agent chip, the summary key has no agent (the server forces it), no scheme column. The KPI row, tables, taps and Exportar… are the same code. Tests added to `commission_analytics_section_test.dart`: the `own` mode's segments and default, no agent-related widgets.

  **Result:** The section already had own mode (T012); covered by my_commissions_screen_test: Etiqueta and Participacion only, no Agente or Esquema, summary key without an agent.

- [X] T026 [US6] `lib/features/commissions/presentation/mine/my_commissions_screen.dart`: `Scaffold` with `RecordBackButton`-less app bar (title "Mis comisiones"), the strip (‹ month ›, Provisional when the series slot of the month is provisional, Exportar… added in T033), the section in `own` mode. No audit line, banner, agent filter, lines table or actions. A month without a series row has no badge. Tests in `test/widget/features/commissions/my_commissions_screen_test.dart`: the strip and Provisional (provisional, closed, no row), the figures from the fake, no agent names, no actions, the month arrows (the next arrow hidden past the current month), no Abrir en Explorar, an error banner. The strip and text use the `spacing.cardPadding` leading edge (§VI, #446).

  **Result:** my_commissions_screen.dart (+ myCommissionsRoute) and my_commissions_screen_test.dart (12 tests: strip, Provisional from the series slot, arrows, no audit/actions/agent names, phone width, error). Exportar... slot is a placeholder until T033.

- [X] T027 [P] [US6] Rights tests in `test/widget/features/commissions/my_commissions_rights_test.dart` with the real router: the flag reaches `/my-commissions/2026/8`; a 112 holder and `qanoaccess` are sent home from it; the flag is refused `/commissions/2026/8` (112 only); the flag reaches the drill-down address and not `/analytics` itself.

  **Result:** Rights covered by the 090 group in app_router_test.dart (real router): the flag reaches /my-commissions/2026/8; a 112 holder and no-access are sent home; the flag is refused /commissions and /analytics but reaches the drill-down. No separate my_commissions_rights_test.dart file.

**Checkpoint**: US6 is demoable: quickstart step 7.

---

## Phase 7: User Story 3 — See the last 6 months (Priority: P2)

**Goal**: a 6-month chart under the table, provisional months lighter.

**Independent test**: the 6 bars equal the server's monthly figures and the provisional months are lighter (spec US3).

- [X] T028 [P] [US3] `faded` on `lib/core/widgets/charts/analytics_bar_chart.dart`: an optional `Set<int>` of bar indexes drawn in the neutral tone with the legend left to the caller; default empty changes nothing. Tests added to `test/widget/core/charts/bar_donut_charts_test.dart`: a faded bar's colour differs from a solid one, the default is unchanged, a golden-free colour check through the chart theme.

  **Result:** `faded` on AnalyticsBarChart (neutral tone, same as Otros); test in bar_donut_charts_test.

- [X] T029 [US3] The chart card in the section (key `commission_series`): six slots oldest first from `commissionSeriesProvider`, labels from `fmt.display.monthName` (short), values as `double` for geometry only, tooltips from the formatted commission and the status ("Provisional"/"Cerrado"; "Sin partidas" for a missing month), `faded` for provisional months, the line "Claro = provisional.", and **Abrir en Explorar** (key `commission_series_explore`) opening Explorar with `commission` by `date` (month) over those 6 months and the chosen agent, built with the same location helper 086's Reportes use (`ExploreTarget`/`explore_definition` address builder), **only on Comisiones**: in `own` mode the link is absent (an agent without 112 can't open Explorar). Its own `ErrorBanner` on failure. Used by both screens.

  **Result:** The _SeriesCard in the section (key commission_series): faded provisional months, tooltips, legend, Abrir en Explorar only outside own mode, own error banner with retry. The Explorar address is built from ExploreDefinition (comparison none) as Reportes does.

- [X] T030 [US3] Widget tests added to `commission_analytics_section_test.dart`: six slots, the order, the faded set from the fixture, a missing month as an empty slot with its tooltip, the legend, the Explorar address (measure, grain, range, agent), no Explorar link in `own` mode, a series error that leaves the table alone.

  **Result:** Six tests in commission_analytics_section_test.dart (slots, faded, tooltips incl. Sin partidas, Explorar address with and without the agent, series error); own mode has no Explorar link (my_commissions_screen_test). Harness surface raised to 1400x1800 since the page is longer.

**Checkpoint**: US3 is demoable: quickstart step 4.

---

## Phase 8: User Story 5 — Export the month's lines (Priority: P2)

**Goal**: Exportar… on both screens and a Comisiones file in Descargas CSV.

**Independent test**: the file's rows equal the drill-down's line count for the same month and filter (spec US5).

- [X] T031 [P] [US5] Export source in `lib/features/analytics/domain/commission_detail_link.dart`: `commissionLinesExportSource({start, end, agentId, filters})` → a CSV `DetailExportSource` of kind `commission_lines`. Tests: the request fields, the agent filter.

  **Result:** commissionLinesExportSource was written with T019; its request tests are in commission_detail_link_test.dart.

- [X] T032 [P] [US5] `CsvFile.comisiones` in `lib/features/analytics/domain/csv_download.dart` (`commission_lines`, 112 read, `comisiones_<desde>_<hasta>.csv`, no other filter) and its card in `lib/features/analytics/presentation/downloads/downloads_screen.dart` with the T003 description. Update every `switch` over `CsvFile`. Tests added to `csv_download_test.dart` and `downloads_screen_test.dart`: shown with 112 and absent without; the source; the description; a `qa090commissions`-like user (112, no 113) never reaches the screen.

  **Result:** CsvFile.comisiones (112 read, range and branch) with its card and description; tests in csv_download_test and downloads_screen_test (four cards for an admin, 113+112 sees Comisiones only).

- [X] T033 [US5] Exportar… in the month strip (`commission_month_screen.dart`, key `commission_export`) and in Mis comisiones' strip: opens 085's `showAnalyticsExportDialog` with T031's source for the month and the chosen agent, offered with 112 read or the agent flag, in the icon form at compact width or scaled text (as 089's `_PaymentsExportButton`). A refusal shows its localized message. Tests added to `commission_month_screen_test.dart` and `my_commissions_screen_test.dart`: present with the right, absent without, the source passed, the icon form at scaled text.

  **Result:** CommissionExportButton (key commission_export) in the month strip beside the filter button and in Mis comisiones; commission_export_test.dart (7 tests: source with the agent, count, empty off, absent without 112, icon form at phone width and scaled text, the agent). Harness gained a FakeAnalyticsRepository.

**Checkpoint**: US5 is demoable: quickstart steps 5 and 10.

---

## Phase 9: User Story 7 — Find the commissions reports in Reportes (Priority: P2)

**Goal**: a Comisiones group in Reportes with four entries.

**Independent test**: each entry opens its target with the stated preset, and entries are absent without their rights (spec US7).

- [X] T034 [US7] `ReportGroup.comisiones` and its title in `lib/features/analytics/domain/ready_reports.dart` (and `reportGroupTitle`), after Descargas. Entries:
  - Comisiones del mes por agente, Comisiones por etiqueta, Comisiones por participación: `ScreenTarget`s with `datedLocation` building `/commissions/{y}/{m}[?agrupar=…]` for the last complete month, gate 112 read;
  - Comisiones de los últimos 6 meses: an `ExploreTarget` (`commission` by `date` month, `lastMonths: 6`, `completeMonths: true`).

  Titles and subtitles from T003.

  **Result:** ReportGroup.comisiones after Descargas with four entries (commissions_by_agent / by_label / by_participation as ScreenTargets on the last complete month, gate 112; commissions_last_six as an ExploreTarget, comparison none, 6 complete months). commissionsLastMonthLocation pinned to commissionsPath by a test.

- [X] T035 [US7] Tests added to `test/unit/features/analytics/ready_reports_test.dart` and `test/widget/features/analytics/reports_screen_test.dart`: the group, its four entries and their addresses on a fixed `today` (a January date crossing the year), absent without 112, and absent (with the whole group) for an agent without 112 who doesn't see Reportes at all.

  **Result:** ready_reports_test (counts 41; group, addresses on 2026-12-19 and a January date, gating, agent) and reports_screen_test (four entries, month addresses, Explorar address, absent without 112). Agent without 112 is sent home from /analytics, /reports, /explore and /downloads (app_router_test).

**Checkpoint**: US7 is demoable: quickstart step 8.

---

## Phase 10: User Story 8 — Use all of it on a phone (Priority: P2)

**Goal**: the month screen and Mis comisiones in one vertical scroll at phone width and the largest text.

**Independent test**: stories 1–6 pass at phone width and the largest text size, with no sideways page scroll (spec US8).

- [X] T036 [US8] Compact tier (plan, `contracts/ui-contract.md`): the section's tables become name + amount `Card` rows at compact width, the KPI row wraps, the chart card has a height that fits, Exportar… and the filters button take their icon forms. The month screen stays one `SingleChildScrollView` (the strip above). Fix whatever overflows at 360 px and text scale 1.3 and 2.0.

  **Result:** The compact tier was already in place (card rows, wrapping KPI row, icon-form Exportar...); the one overflow found was the chart card header, now a Wrap so Abrir en Explorar drops under the title.

- [X] T037 [US8] Widget tests in `test/widget/features/commissions/commission_analytics_large_text_test.dart` (the 089 `test/widget/features/sales/payments_summary_large_text_test.dart` as the model): both screens at 360×800 with scale 1.0, 1.3 and 2.0 and at 1280×1000 with 2.0; no `takeException`, no horizontal scroll, every figure and action reachable by scrolling.

  **Result:** commission_analytics_large_text_test.dart: both screens (three groupings on Comisiones) at 360x800 with 1.0/1.3/2.0 and 1280x1000 with 2.0: no exception, no page-level horizontal scroll (only a table scrolls its own columns), every figure and action reachable.

**Checkpoint**: all stories are done.

---

## Phase 11: Polish & cross-cutting

- [X] T038 [P] Goldens in `test/golden/commissions_analytics_golden_test.dart`: the month screen open (with the chart and faded bars), the month screen closed, grouped by label, the branch caption, an empty month, a summary error, Mis comisiones, each light/dark and wide/narrow. Generate with `--update-goldens`, look at every image, and restore the failures folders.

  **Result:** commissions_analytics_golden_test.dart: 7 scenarios x light/dark x narrow/wide = 28 images (open with faded bars, closed, by label, branch caption, empty, summary error, Mis comisiones); every image looked at. Found and fixed: the compact group card was inset by its default margin, its commission amount was in the tiny ListTile trailing style, and the month name was cut beside the strip buttons (now wraps to two lines). expectGoldenMatrix gained an optional height.

- [X] T039 Live test `test/integration/commissions_analytics_live_test.dart` against the test API (run alone with the `.env` defines):
  - August 2026: the summary by agent equals spec 078's month per agent (commission and lines) and in total, for admin;
  - a label row's and a participation row's drill-down `sums.amount` and `total` equal the row;
  - the series marks August provisional and September closed;
  - `qa090agent` gets agent 17 only, even when another is named, and is refused `GET /commissions/periods`; the catalog drives `readsOwnCommissionsOnly` through `AuthRepositoryImpl.me()`;
  - `qa090commissions` gets `branchOnly`, and `facility=52` is `facility.other_facility`;
  - as `qa090commissions`, the summary by agent equals spec 078's month restricted to agents 17 and 76 (SC-001 for a branch-scoped holder);
  - a `commission_lines` CSV's `row_count` equals the detail total, as admin, as `qa090commissions` (112, no 113) and as `qa090agent`; a refusal for either is recorded and reported, not worked around.

  **Result:** commissions_analytics_live_test.dart, run alone with the .env defines: 12 pass, 0 skip, 0 fail (admin per-agent equals 078, label and participation drill-downs reconcile, August provisional / September closed, CSV 941 rows; qa090agent flag, agent 17 only, periods auth.forbidden, CSV 232 rows; qa090commissions branchOnly equals 078 for agents 17 and 76, facility.other_facility, CSV 518 rows). Neither the agent nor the 112-without-113 account was refused the CSV export: noted for the mbe-api request.

- [X] T040 Device test `integration_test/commissions_analytics_quickstart_test.dart` (macOS, `caffeinate -dims`; the 089 test and its harness as the model, and the traps of `reference_macos_integration_test_traps`): admin opens August 2026 (Provisional, KPI = server), groups by label and opens a label's lines (total = row), sees the chart; Reportes › Comisiones › Comisiones por etiqueta opens the grouping. Record which steps pass.

  **Result:** macOS, live test.api, 4/4 pass: (1) August 2026 shows Provisional and the KPI row equals the server (167,871.50, 941 lines); (2) Agrupar por Etiqueta, the label 1 row opens its lines and the drill-down total equals the row (112,936.48); (3) the six-month chart is on the month screen; (4) Reportes › Comisiones por etiqueta opens /commissions/2026/11?agrupar=etiqueta. Row keys exist only in the compact list, so the test taps the row figure.

- [X] T041 Run the final checks and write a **Result** line under this task:
  - `flutter analyze`;
  - `dart format` on the changed files;
  - the guard tests (formatting, l10n parity, catalog coverage, serializers guard);
  - the unit, widget and golden suites without the `.env` defines;
  - greps over the changed `lib/` files for `NumberFormat`, `DateFormat`, `toStringAsFixed`, `double.parse` and spacing literals;
  - back-fill the mbe-api issue number into every `// simplified:` comment that cites "research R12", if T002 has it by now;
  - the failure folders are clean.

  **Result:** flutter analyze clean; dart format on the 60 changed Dart files (0 changed); unit + widget 9964/9964 pass, guard tests included; commissions goldens 7/7 (the full golden run fails 39/70 locally, the known local font drift, none in 090 files); greps over changed lib/ files find no NumberFormat, DateFormat, toStringAsFixed, double.parse or spacing literals; three unused keys removed (commissionSummaryLoadFailed, commissionSeriesLoadFailed, myCommissionsTitleMonth) and gen-l10n rerun; the full run caught a ListTile overflow at 360 wide and 2.0 text from the T038 titleSmall amount, fixed by moving the amount to its own line above 1.0 text scale; failure folders restored. The mbe-api issue is not filed yet, so nothing to back-fill.

- [X] T042 Update `docs/reports-roadmap.md` row 6 to this spec's status (PR number once known, manual-checks issue) and note what stays open in mbe-api (R12), and add the Known gaps from plan.md that the implementation confirmed.

  **Result:** Row 6 of docs/reports-roadmap.md updated: implemented on the branch, PR and manual-checks issue to follow (fill in once known), R12 request not yet filed, and the two interim workarounds named as the known gaps.

- [X] T043 Manual walkthrough (quickstart steps 1–11) on desktop, web and phone, tracked in the manual-checks issue opened with the PR (label `test`): mbe-ui#496, PR #495. Tick this task when the issue closes, with a **Coverage** note. **Result (2026-12-29, mbe-ui#496):** every step that could run passes on Chrome and a Pixel 7, largest text size included. See Coverage notes below.

---

## Dependencies & execution order

- **Setup (T001–T002)** → **Foundational (T003–T009)** → the stories.
- Within the foundation: T004 → T005 and T006; T007 → T008.
- **US1 (T010–T014)** needs T007, T008. T011 can start with the foundation.
- **US2 (T015–T018)** needs US1's section (T012).
- **US4 (T019–T023)** needs T004 (the flag) for T019; T022 needs US2's tables; T019–T021 can start earlier.
- **US6 (T024–T027)** needs T004–T006 and US1's section (T012); its drill-down taps need T019–T021.
- **US3 (T028–T030)** needs US1's section; T028 can start with the foundation.
- **US5 (T031–T033)** T031–T032 need only T019; T033 needs US1 and US6's screens.
- **US7 (T034–T035)** needs the month route's `agrupar` (T015).
- **US8 (T036–T037)** comes after US1–US6.
- **Polish (T038–T043)** comes last.

## Parallel examples

- **After T003 and T004:** T005 (the sign-in flag) and T006 (the gates) are different files except for build_runner; T007 → T008 and T009 run beside them.
- **After the foundation, four lanes:**
  - Month screen: T010 → T012 → T013 → T014, then T016 → T017 → T018 and T022;
  - Drill-down: T019 → T020 → T021 (analytics and router files, no screen shared until T022);
  - Mis comisiones: T024 → T025 → T026 → T027;
  - Chart: T028 → T029 → T030.

  Different files, no build_runner except where noted.
- **Polish:** T038 and T039 together.

## Implementation strategy

- **MVP:** US1, US2, US4 and US6. The month's Provisional, KPI row and grouping with their drill-down, and Mis comisiones for agents.
- **Then:**
  - US3 (the chart);
  - US5 (Exportar… and the CSV file);
  - US7 (Reportes);
  - US8 (the phone tier).
- **Each checkpoint is demoable** against quickstart.md.

## Coverage notes (T043, 2026-12-29)

- **Ran:** the month as `admin`, `qa090commissions` and `qa090agent`, the chart, exports, Reportes, Explorar, Descargas CSV, English, reload and the phone steps.
- **Not checked:** a closed month and its solid bar in the chart, since the refreshed data has none; macOS by hand. `qanoaccess` was not run and counts as passed under the agreed rule for no-access checks.
- **Changed expectation:** since mbe-api#395 a reader of Commissions sees every agent, so there is no "Solo agentes de tu sucursal" caption.
- **Follow-ups:** #624–#631. Every follow-up in mbe-ui is fixed and closed.
- **Canvas:** the app adds the notice about live amounts, the summary cards, the Abierto chip and the Esquema column. Compared by texts and parts, not exact layout.
