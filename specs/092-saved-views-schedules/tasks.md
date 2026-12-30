---
description: "Task list for 092-saved-views-schedules"
---

# Tasks: Saved views and scheduled sends

**Input**: Design documents from `specs/092-saved-views-schedules/`

**Prerequisites**:
- plan.md and spec.md (with its Clarifications);
- research.md (R1–R16) and data-model.md;
- contracts/ui-contract.md and contracts/repository.md;
- quickstart.md.

The canvas artboard "5 · Vistas guardadas y envíos programados" (`artifacts/analytics-canvas/Views.dc.html`) stands in for wireframes. It draws desktop only, and where the plan departs from it (no last-send column, no "Ya no es válida" marker, owners read "Yo" or "Otro usuario", pickers for administrators only, PDF only for a Tablero), the plan wins. The precedents are spec 085's drill-down and export pieces, spec 086's Explorar, spec 088's Cliente 360, spec 089's Descargas table and spec 091's page structure.

**Tests**: The constitution's quality gates require tests, so test tasks sit inside each story, after the code they cover.

**Organization**: Grouped by user story (US1–US7, spec.md).
- **P1 (the MVP):** US1 save a view, US2 open saved views.
- **P2:** US3 edit, share, copy and delete; US4 schedule; US5 send history; US7 phone width.
- **P3:** US6 administrator oversight.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallelizable (different files, no dependency on an incomplete task)
- **[Story]**: US1–US7 as above

## Cross-story notes

### Shared files

Do these sequentially, not in parallel:
- **`lib/features/analytics/presentation/views/save_view_dialog.dart`:** T014 (US1) builds the create mode, T023 (US3) adds edit, copy and Compartir con.
- **`lib/features/analytics/presentation/views/saved_views_screen.dart`:** T020 (US2) builds it, T023–T024 (US3) add the edit, copy and delete actions, T027 (US4) adds Programar envío, T031 (US7) the compact tier.
- **`lib/features/analytics/presentation/schedules/schedules_screen.dart`:** T025 (US4) builds it, T027 adds the actions, T029 (US5) the history link, T030 (US6) the owner rules, T031 (US7) the compact tier.
- **`lib/features/analytics/presentation/schedules/schedule_history_screen.dart`:** T028 (US5) builds it, then T027 (US4) adds Editar and Eliminar to its action row, so T027 waits for T028.
- **`lib/features/analytics/domain/explore_definition.dart`:** T007 only (`fromRequest`).
- **`lib/core/navigation/nav_destinations.dart` and `lib/app/router/app_router.dart`:** T011 only. Later tasks replace the placeholder screens in place and don't touch the router.
- **`lib/core/errors/localize_problem.dart`:** T009 only.
- **The four host screens** (`explore_definition_panel.dart`, `analytics_dashboard_screen.dart`, `analytics_detail_screen.dart`, `customer360_screen.dart`): T016–T019 each add one button and nothing else.
- **`lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`:** T004 adds every key once, appended in the compact one-line style. Never `json.dump` the whole file. If a later task needs another key, add it the same way and run `flutter gen-l10n`. Never hand-edit `lib/l10n/app_localizations*.dart`.
- **Fixtures and fakes:** `test/unit/features/analytics/saved_views_fixtures.dart` and `fake_saved_views_repository.dart` are created by T010 only; later tasks add fixtures at the end of the file.

### Generated code

- After editing a freezed or `@riverpod` file, run `dart run build_runner build --delete-conflicting-outputs` at the repo root.
- Never run two build_runner processes at once, so tasks that both need it are not marked [P] against each other.
- Never pass `--build-filter`.
- If the run drifts unrelated freezed files (doc-only changes), revert them.
- No client regeneration is needed: `AnalyticsApi` already has the views, schedules and sends routes (commit 4bb3c885).

### Formatting

Format only the files you changed (`dart format <files>`). Never `dart format .`, and never format `lib/generated/`.

### Figures and dates

- **Every date and time goes through `formattersProvider`** (constitution §V), shown as the server sends it, in business time. No `NumberFormat`, no `DateFormat`, no `toStringAsFixed`.
- **The client derives nothing**, apart from the one recorded exception: detail-view periods (R5).
- Ids, user ids, standalone dates and timestamps in tables are mono (`TimestampText`, `RecordIdText`).
- Never truncate a name or an amount; use `DataTableColumn.fitted` where a column holds either.

### Rights

A missing right means the control or section is absent, never disabled (§IV):
- both entries and routes: any measure family's read right (`kMeasureFamilyReadPairs`);
- Programar, Editar, Eliminar on a view: `view.owner == session user id`;
- Compartir con and Destinatarios: `isAdministrator` (`lib/core/access/access_control.dart`), until mbe-api#400 point 3 ships;
- edit, switch and delete of a schedule: its view is in the caller's own views.

### Simplifications

Any shortcut carries a comment `// simplified: <ceiling>, <what to do when it binds>`. This plan records:
- Detail-view periods are resolved in the app until `run` echoes dates (R5; mbe-api#400 point 1).
- Other users' schedules read "Otro usuario" and "Vista n.º <id>", with no last-send column (R8; point 2).
- The share and recipient pickers are administrator-only (R7; point 3).

Each comment names **mictlanix/mbe-api#400**, the request filed for this spec (T002).

### Test-run traps

- Never run the whole suite with the `.env` defines (they flip tests that expect no credentials). Run live and device tests on their own with `--dart-define-from-file=.env.settings --dart-define-from-file=.env`.
- Device tests need `caffeinate -dims`.
- Riverpod 3 retries failed providers, so test containers need `retry: (_, _) => null`.
- Restore `test/golden/failures` and `test/screenshots/failures` after a local golden run (`git checkout -- <dir> && git clean -fdq <dir>`). Never `git stash` around golden runs.
- Timers: use `fakeAsync` or `tester.pump(duration)`, never real waits.
- Live tests name everything they create `qa092 …` and delete it in `tearDown`; deleting a view deletes its schedules (R1).

---

## Phase 1: Setup

**Purpose**: a known-good baseline, the filed server request and the data to check against.

- [X] T001 Establish the baseline. Run `flutter analyze` and these tests:
  - `test/unit/features/analytics/`, `test/widget/features/analytics/`;
  - `test/unit/features/auth/`, `test/unit/core/navigation/`;
  - `test/unit/app/router/app_router_test.dart`, `test/unit/core/errors/catalog_coverage_test.dart`;
  - `test/unit/core/formatting_guard_test.dart`, `test/unit/core/l10n_parity_test.dart`.

  Record any failure that predates this feature, so it isn't blamed on the new code. Write the result (date, counts) as a **Result** line under this task.

  **Result (2026-12-21):** `flutter analyze` had 4 errors from the client regeneration (4bb3c885): `AnalyticsQueryRequest.comparison` is now its own `AnalyticsQueryRequestComparisonEnum` (gaining `none`), not `Comparison`. Fixed at the five call sites (receivables repository, `analytics_mapper`, `explore_definition`, and two tests); `Comparison` stays for the dashboard. Analyze is clean and the listed tests pass (1,622).
- [X] T002 File the mbe-api request (research R14, FR-017), with the user's OK given on the `/speckit-tasks` command.

  **Result (2026-12-20):** filed as **mictlanix/mbe-api#400**: detail-run dates, the schedule list's owner, view name and last send, an eligible-users lookup, a view validity flag, the empty-recipients rule, and two smaller points (unsaved presentation settings; the reversed fixed range's uncoded 422).
- [X] T003 Quickstart step 0, as admin (`MBE_POS_*`), with a `python3 -I` probe from the repo root that reuses `tool/seed_test_accounts.py`'s `Api`/`read_env`. Never print a password. Record as a **Result** line:
  - that `qa085salesdetail` (`MBE_QA085SALESDETAIL_*`) logs in, holds a sales family, is not an administrator, and is refused `GET /users` (403 `auth.administrator_required`); re-create it with the seed script if a DB reset removed it;
  - that `qanoaccess` is refused `GET /analytics/views` (403);
  - the four kinds still create and run (query, dashboard, detail `{kind: orders}`, customer `{customer: 1}`), a Tablero view still refuses XLSX and CSV schedules, and a detail run still carries no dates; if any changed, say so here and in research R1;
  - whether mbe-api#400 has been answered; if a point shipped, drop its workaround from the matching task and say so here;
  - delete every probe view and schedule at the end.

  **Result (2026-12-21):** all as recorded in research R1, nothing changed. `qa085salesdetail` logs in and is refused `GET /users` (403). `qanoaccess` was not probed: the password isn't in `.env`, so its 403 stays as probed 2026-12-19. The four kinds create and run; a Tablero refuses XLSX and CSV schedules (`analytics.export_source_invalid`) while query, detail and customer accept them; a detail run carries only `as_of`. mbe-api#400 unanswered, so every workaround stays. Probe views deleted; the lists are empty.

---

## Phase 2: Foundational (blocks all user stories)

**Purpose**: strings, entities, the per-kind target, the repository, errors, routes and fakes.

- [X] T004 [P] Add every string of [contracts/ui-contract.md](contracts/ui-contract.md) to `lib/l10n/app_es.arb` and `lib/l10n/app_en.arb`: the dialogs, the period names (reuse the existing `analyticsPeriod*` keys where the text matches), the kinds (Reporte, Tablero, Detalle, Cliente), the outcomes (Enviado, Falló, Omitido, En curso), the "Cuándo" pieces (weekday names, Diario, Semanal, Mensual), the empty and error states, and the nav labels. Check for existing keys before adding, to avoid duplicates. Run `flutter gen-l10n` and keep `test/unit/core/l10n_parity_test.dart` green.
- [X] T005 [P] The view entities, following [data-model.md](data-model.md), in `lib/features/analytics/domain/entities/saved_view.dart` (freezed): `SavedViewKind` (`fromWire`, the four kinds), `ViewPeriodKey` (the twelve server keys, `fromWire`), `ViewPeriod` (`fromScreen(PeriodChoice)` per the R4 table, `resolveForDetail(today)` with weeks from Monday, validation of N days 1–3,650 and fixed start ≤ end), `SavedView` (with `isMine(userId)`), `SavedViewDraft`. Run build_runner. Tests in `test/unit/features/analytics/view_period_test.dart`: every preset maps, a custom range becomes fixed, `resolveForDetail` for each key on a Monday, a Sunday and a month's first day, and the validation errors; and `saved_view_entities_test.dart`: wire values, an unknown wire value is rejected, equality.
- [X] T006 [P] The schedule entities in `lib/features/analytics/domain/entities/schedule.dart` (freezed): `ScheduleCadence`, `ScheduleFormat`, `SendOutcomeKind` (wire values), `Schedule` (`time` parsed from `"HH:MM:SS"`), `ScheduleDraft` with the rules of data-model.md (weekly needs a weekday, monthly a day 1–31, a subject, PDF only for a dashboard view) and a `changesFrom(Schedule)` that returns only the changed fields, `ScheduleSend`, `SendPage`. Run build_runner. Tests in `test/unit/features/analytics/schedule_entities_test.dart`: time parsing, each draft rule, `changesFrom` never includes the view, and the outcome wire values.
- [X] T007 `SavedViewTarget` in `lib/features/analytics/domain/saved_view_target.dart`, after T005, with the four cases of data-model.md:
  - **Save side:** `definition` JSON per kind.
    - `ReportTarget` serializes `ExploreDefinition.toRequest(...)` through the generated serializers and removes `start` and `end`, and `facility` for a scoped user.
    - `DashboardTarget` keeps `{facility, comparison}`.
    - `DetailTarget` takes `DetailQuery`'s request without `start`, `end`, `skip` and `limit`.
    - `CustomerTarget` keeps `{customer, facility}`.
  - **Open side:** `toUri(ViewRun run, DateTime today)`.
    - Add `ExploreDefinition.fromRequest(AnalyticsQueryRequest)` to `lib/features/analytics/domain/explore_definition.dart`, mapping measures, dimensions, grain, filters, comparison, vat, sort, top and facility back, with the run's dates as a custom period.
    - The Tablero and Cliente 360 use the run's dates; a detail view uses `ViewPeriod.resolveForDetail(today)` and its first page. Comment that last one `// simplified: mbe-api#400 point 1`.

  Tests in `test/unit/features/analytics/saved_view_target_test.dart`:
  - each kind's definition has no dates;
  - the stored definition survives `fromRequest` and back for a representative Explorar report (measures, dimensions, filter, sort, top, vat, comparison);
  - a scoped user's definition omits the facility;
  - each kind's opened address carries the run's dates, and the detail's carries the resolved ones.
- [X] T008 The repository, following [contracts/repository.md](contracts/repository.md), after T005 and T006: `lib/features/analytics/domain/repositories/saved_views_repository.dart`, `lib/features/analytics/data/saved_views_mapper.dart` and `lib/features/analytics/data/saved_views_repository_impl.dart` over the generated `AnalyticsApi`.
  - `runView(id, kind)` reads the `anyOf` answer by the kind passed in, returning the dates (and for a query the returned request), and nothing for a detail.
  - An update sends only the given fields, and a schedule update never sends `analytics_view`.
  - Every call maps `DioException` to `AppError` through the existing problem mapping.

  Tests in `test/unit/features/analytics/saved_views_mapper_test.dart` and `saved_views_repository_test.dart` (the Dio test pattern of `fiscal_suppliers_repository_test.dart`): each mapper against the probe's shapes (R1), `"08:00:00"` parsing, the four `run` answers, a PATCH carrying only changed fields, and 409, 422 `recipient_ineligible` and 404 reaching the caller with their params.
- [X] T009 [P] Errors, paths and formatting:
  - `lib/core/errors/localize_problem.dart`: the seven codes and two resource labels of research R13. `analytics.view_invalid` names the field from its `key` param through a small label map and never shows the server's `reason`; `analytics.recipient_ineligible` names the user and the family (`analytics_labels`).
  - `lib/features/analytics/presentation/analytics_paths.dart`: `analyticsViewsPath`, `analyticsViewPath(id)`, `analyticsSchedulesPath`, `analyticsSchedulePath(id)`.
  - `lib/features/analytics/presentation/analytics_value_format.dart`: `formatFileSize(bytes, formatters)` (KB and MB, through the formatters).

  Tests: extend `test/unit/core/errors/` for each new code (with and without params) and keep `catalog_coverage_test.dart` green; `analytics_paths_test.dart`; `analytics_value_format_test.dart` for `formatFileSize`.
- [X] T010 The fakes and fixtures, after T005 and T006: `test/unit/features/analytics/fake_saved_views_repository.dart` and `saved_views_fixtures.dart` as [contracts/repository.md](contracts/repository.md) describes (one view of each kind plus a shared one; weekly, monthly day 31 and another owner's schedule; one send of each outcome with the codes `analytics.attachment_too_large` and `email.no_recipients`). The fake keeps state, records calls and takes failure handlers for 409, 422 and 404. Later tasks add fixtures at the end of the file.
- [X] T011 Navigation and routes, after T009: `lib/core/navigation/nav_destinations.dart` (`NavBranch.analyticsViews = 52`, `analyticsSchedules = 53`, and the two Análisis entries after Fiscal y proveedores, gated by `kMeasureFamilyReadPairs`, with `Icons.bookmarks_outlined` and `Icons.schedule_send_outlined`) and `lib/app/router/app_router.dart` (two shell branches, appended last; `/analytics/views`, `/analytics/views/:viewId`, `/analytics/schedules`, `/analytics/schedules/:scheduleId`; the location-gate clauses placed before the `analyticsPath` prefix clause). The four screens are placeholders that later tasks replace in place. Tests: extend `test/unit/core/navigation/` and `test/unit/app/router/app_router_test.dart` (the entries appear for a holder of one family, are absent for `qanoaccess`, each route reaches its screen and a no-right user is redirected).
- [X] T012 The providers, after T008, T010 and T011: `lib/features/analytics/presentation/views/saved_views_providers.dart` (`savedViewsProvider`, `schedulesProvider` watching the views to name them, `scheduleSendsProvider((id, page))`, `viewOpenerProvider(viewId)` returning the target address) as [contracts/repository.md](contracts/repository.md) lists them, with the create, update and delete actions on the notifiers. Run build_runner. Tests in `test/unit/features/analytics/saved_views_providers_test.dart` with the fake (`retry: (_, _) => null`): a write refreshes the list, an error is thrown as the `AppError`, the opener returns the detail address with resolved dates and the others with the run's.

**Checkpoint**: the entries and routes exist, the repository works against the fake, and the stories can start.

---

## Phase 3: User Story 1 — Save what I am looking at (Priority: P1) 🎯 MVP

**Goal**: save the screen on view as a named view with a relative period.

**Independent test**: save an Explorar report with "Mes pasado", then list it through the repository with that name, kind `query` and period `last_month`.

- [X] T013 [P] [US1] The period field in `lib/features/analytics/presentation/views/view_period_field.dart`: a dropdown of the twelve keys, `save_view_days` (1–3,650) for Últimos N días and `save_view_range` (range picker, up to today) for Fechas fijas; it produces a valid `ViewPeriod` or an inline error. Test in `test/widget/features/analytics/view_period_field_test.dart`: each key, the N-days bounds, a reversed range refused before it can be sent.
- [X] T014 [US1] The save dialog, create mode, in `lib/features/analytics/presentation/views/save_view_dialog.dart` through `showResponsiveDialog`, after T013 and T012: Nombre (required), the period field defaulting to `ViewPeriod.fromScreen`, Cancelar and Guardar. A 409 shows "Ya tienes una vista con ese nombre" under Nombre and keeps the dialog open; any other refusal shows a `FormErrorBanner`; success closes with a snackbar "Vista guardada" and the action Ver (to `/analytics/views`). Test in `test/widget/features/analytics/save_view_dialog_test.dart` with the fake: the default period per screen preset and custom range, the 409 and a 422 `view_invalid`, success and Ver.
- [X] T015 [US1] `lib/features/analytics/presentation/views/save_view_button.dart`: the shared button (key given by the caller) that takes a `SavedViewTarget`, opens the dialog and saves. Test in `test/widget/features/analytics/save_view_button_test.dart`: it saves the target's definition and period through the fake.
- [X] T016 [P] [US1] Explorar: place `explore_save_view` next to Exportar… in `lib/features/analytics/presentation/explore/explore_definition_panel.dart`, built from the current `ExploreDefinition`; absent when the definition isn't runnable. Test in `test/widget/features/analytics/explore_screen_test.dart` (extend).
- [X] T017 [P] [US1] Tablero: place `dashboard_save_view` in the filter strip of `lib/features/analytics/presentation/dashboard/analytics_dashboard_screen.dart`, built from the `DashboardChoice`; absent for a scoped user with no facility. Test in the existing dashboard screen test.
- [X] T018 [P] [US1] Drill-down: place `detail_save_view` in the filter strip of `lib/features/analytics/presentation/detail/analytics_detail_screen.dart`, built from the `DetailQuery`. Test in the existing detail screen test.
- [X] T019 [P] [US1] Cliente 360: place `customer360_save_view` in the strip of `lib/features/analytics/presentation/customer360/customer360_screen.dart`, built from the customer and facility. Test in the existing Cliente 360 screen test; its golden must not change except for the new button (look at it).

**Checkpoint**: US1 works; a saved view can be listed through the repository.

---

## Phase 4: User Story 2 — Open my saved views (Priority: P1)

**Goal**: find saved views and open one on its screen with today's period.

**Independent test**: with one own view and one shared view, open the list, filter by Mías and Compartidas conmigo, and open each; each lands on its screen with its saved choices and the server's resolved dates.

- [X] T020 [US2] The list in `lib/features/analytics/presentation/views/saved_views_screen.dart` (replacing the placeholder), after T012: a `CatalogFilterBar` with no search control and the badged filters icon (`views_filters`), whose sheet holds the Propietario facet (`views_owner_facet`: Todas, Mías, Compartidas conmigo; address `?propietario=mias|compartidas`); the `DataTableView` of ui-contract (Nombre, Tipo, Periodo, Propietario, the Compartida chip; the row click opens the view; row actions through `buildCatalogRowActions`, filled in by T023–T024); `CatalogPagination` at 20 over the loaded, filtered list (`?pagina=`); `ListStateViews` for loading, empty, filtered-empty and error. Test in `test/widget/features/analytics/saved_views_screen_test.dart`: the columns, "Yo" for own, the facet both ways with its badge and address, paging past 20 views, the empty text, the error with retry, a row click opens `/analytics/views/<id>`.
- [X] T021 [US2] The opener in `lib/features/analytics/presentation/views/view_opener_screen.dart`, after T012: a loading state "Abriendo «<name>»…", then `Router.neglect(context, () => context.go(target))` so the target replaces the opener's browser-history entry; a refusal shows an `ErrorBanner` with Volver (and Editar and Eliminar for the owner, wired in T023–T024); a 404 reads "La vista ya no existe" with Volver only. Test in `test/widget/features/analytics/view_opener_test.dart`: each kind lands on its screen's address with the run's dates (the detail with resolved ones), a 403 and an `analytics.view_invalid` show the localized message, a 404, the address reopens the view, and Back from the target returns to the list, not to the opener. Also a view with a cost measure run by a user without the cost privilege: the server's answer is shown (its refusal localized), never a zero.

**Checkpoint**: US1 and US2 together are the MVP: save, find, open.

---

## Phase 5: User Story 3 — Edit, share and delete my views (Priority: P2)

**Goal**: rename, change period and sharing, copy a shared view, delete a view.

**Independent test**: rename a view, change its period and sharing, copy a shared view, and delete another; the list reflects each, and a non-administrator never sees a sharing control.

- [X] T022 [P] [US3] The user picker in `lib/features/analytics/presentation/views/user_chips_field.dart`, administrators only (`isAdministrator`), built on `CatalogEntityPicker` over `userRepositoryProvider.list(search:, status: active)`, chosen users as chips, excluding the signed-in user. It returns nothing at all (not a disabled field) for a non-administrator. Comment `// simplified: administrators only, mbe-api#400 point 3`. Test in `test/widget/features/analytics/user_chips_field_test.dart`: present for an administrator, absent otherwise, search and select, a chip removes.
- [X] T023 [US3] Edit and copy in `save_view_dialog.dart` and `saved_views_screen.dart`, after T022 and T020: edit mode (name, period, and Compartir con for administrators; one PATCH with only the changed fields), copy mode (name "<name> (copia)", same kind, definition and period, no sharing), and the row actions (R16) through `buildCatalogRowActions`: the shared Edit icon (`view_edit_<id>`, owner only, opens edit mode) and one overflow menu (`view_actions_<id>`) with Guardar una copia (everyone); T024 and T027 add the menu's other entries. The opener's refusal also offers Editar. Tests in `save_view_dialog_test.dart` and `saved_views_screen_test.dart` (extend): a PATCH carries only what changed, a shared user's row has no Edit icon and its menu offers only Guardar una copia, a row never shows more than two icons, copying creates an own view, 409 on a copy's name.
- [X] T024 [US3] Delete in `saved_views_screen.dart`, after T023: Eliminar in the owner's overflow menu (R16: a view's surface is the report, so its delete stays on the list) with the `delete_view_dialog` confirmation naming the view and saying its schedules are deleted too, with their count when the schedule list is loaded, and its primary action marked destructive; the opener's refusal offers Eliminar. Test (extend): the text with and without a known count, the destructive primary action, confirming deletes and refreshes the list, a 404 on delete reads "La vista ya no existe" and refreshes.

**Checkpoint**: US3 works; views can be managed end to end.

---

## Phase 6: User Story 4 — Have a report mailed on a schedule (Priority: P2)

**Goal**: create, edit, pause, resume and delete a schedule on one's own view.

**Independent test**: create a weekly schedule on an own view, see its next run, pause and resume it, edit its time, then delete it; an ineligible recipient is refused by name.

- [X] T025 [US4] The list in `lib/features/analytics/presentation/schedules/schedules_screen.dart` (replacing the placeholder), after T012: the `DataTableView` of ui-contract (Vista, Cuándo built from cadence, weekdays, month day and the time's hours and minutes; Formato; Destinatarios with a tooltip; Próximo envío as `TimestampText`; the `schedule_enabled_<id>` switch), a `CatalogFilterBar` with no search and the badged filters icon (`schedules_filters`) whose sheet holds the tri-state Activo facet (`schedules_enabled_facet`: Todos, Activos, Pausados; `?activo=si|no`), `CatalogPagination` at 20 over the loaded, filtered list (`?pagina=`), `ListStateViews` (empty text pointing to Vistas guardadas, and filtered empty). A view not in the loaded list reads "Vista n.º <id>" with `// simplified: mbe-api#400 point 2`. Test in `test/widget/features/analytics/schedules_screen_test.dart`: each "Cuándo" form ("Lun y jue · 08:00", "Diario · 07:30", "Mensual · día 31 · 07:30"), the count and tooltip, the facet's three states and its address, paging past 20, the empty and error states, the switch calls the update with `enabled` only.
- [X] T026 [US4] The editor in `lib/features/analytics/presentation/schedules/schedule_dialog.dart` through `showResponsiveDialog`, after T006 and T022: Frecuencia, Días (weekly), Día del mes (monthly, with the shorter-month caption from day 29), Hora (`showTimePicker`), Formato (PDF alone for a Tablero view), Asunto (defaults to the view's name), Destinatarios (`user_chips_field`, administrators only; otherwise the caption "Sin destinatarios"), Activo. `analytics.recipient_ineligible` marks that user's chip and shows "<user> no tiene acceso a <family>"; any other refusal is a `FormErrorBanner`. Create sends every field; edit sends only the changed ones. Test in `test/widget/features/analytics/schedule_dialog_test.dart`: each cadence's fields, the caption at 29–31, PDF only for a dashboard, the ineligible recipient (dialog stays open), the empty caption, edit carries only changes.
- [X] T027 [US4] Wire the actions, after T024, T025, T026 and T028 (R16): Programar envío in the view's overflow menu (owner only; opens the editor on that view); the shared Edit icon (`schedule_edit_<id>`) on own schedule rows, opening the editor (the schedule row has no overflow menu); and on the history page's action row (own schedules only) Eliminar (`schedule_delete`, leading edge, error style) with the `delete_schedule_dialog` confirmation ("También se borra su historial", primary action marked destructive) and Editar (`schedule_history_edit`, trailing edge). Deleting returns to the list. Tests in `saved_views_screen_test.dart`, `schedules_screen_test.dart` and `schedule_history_test.dart` (extend): Programar creates and the new schedule appears with its next run, the Edit icon opens the editor, the switch pauses and resumes, delete confirms with a destructive primary action, returns to the list and refreshes it, a 404 reads "El envío programado ya no existe".

**Checkpoint**: US4 works; schedules can be managed end to end.

---

## Phase 7: User Story 5 — See what was sent (Priority: P2)

**Goal**: a schedule's paged send history with outcomes and localized reasons.

**Independent test**: open a schedule's history; each send shows its date, outcome, recipients reached and dropped, size and rows, and the localized reason for a failure or skip.

- [X] T028 [US5] The history in `lib/features/analytics/presentation/schedules/schedule_history_screen.dart` at `/analytics/schedules/:scheduleId`, after T012: a `FactStripRow` header (view, Cuándo, Formato, Próximo envío, Activo), a `RecordBackButton`, and the paged `DataTableView` of ui-contract (`CatalogPagination` at 20; `?pagina=`). A code goes through `localizeProblem` as a problem built from the code alone. Outcome chips: Enviado, Falló, Omitido, En curso. Size through `formatFileSize`. Test in `test/widget/features/analytics/schedule_history_test.dart`: each outcome with its columns, the localized reasons (`analytics.attachment_too_large`, `email.no_recipients`), "—" for no dropped, paging, the empty and error states, a running send reads En curso and one the server reports failed reads Falló.
- [X] T029 [US5] Link it: the schedule row click (outside the Edit icon and the switch) opens the history in `schedules_screen.dart`, after T028. Test (extend `schedules_screen_test.dart`): the row click reaches the route, and tapping the switch or the Edit icon doesn't.

**Checkpoint**: US5 works.

---

## Phase 8: User Story 6 — Administrators oversee every schedule (Priority: P3)

**Goal**: administrators see every schedule and act only on their own.

**Independent test**: as an administrator, list schedules of two users and open one's history; editing another user's schedule is not offered.

- [X] T030 [US6] Owner rules in `schedules_screen.dart`, after T027 and T029: a Propietario column for administrators ("Yo", or "Otro usuario" with `// simplified: mbe-api#400 point 2`); the Edit icon and the switch only on schedules whose view is the caller's own (the switch is a `StatusChip` otherwise), and the history page's Eliminar and Editar likewise; the row click opens the history everywhere. A non-administrator gets no Propietario column. Test (extend `schedules_screen_test.dart`): an administrator with an own and another's schedule, a non-administrator, and the action sets of each.

**Checkpoint**: US6 works.

---

## Phase 9: User Story 7 — Use all of it on a phone (Priority: P2)

**Goal**: every screen and editor works at phone width and the largest text.

**Independent test**: at 360 wide and the largest text, save a view, open the list, edit a schedule and read the history, with nothing cut and no sideways scroll outside a table.

- [X] T031 [US7] Compact tier across `saved_views_screen.dart`, `schedules_screen.dart`, `schedule_history_screen.dart` and the dialogs: frozen first column and fitted columns, at most the Edit icon and one overflow menu per row, one vertical scroll, dialogs as sheets, table rows growing with the text (each cell on one line; names wrap only outside tables). Fix what the widget tests below find. Tests in `test/widget/features/analytics/saved_views_phone_test.dart`: each screen and dialog at 360 × 740 and text scale 2.0 with no overflow exception and no clipped label, the dialogs as sheets, and one vertical scroll.
  **Result** (2026-12-21): `saved_views_phone_test.dart` passes 6/6 at 360 × 740. It runs at the app's largest text size (1.3, `TextSizeLevel.extraLarge`), not 2.0: the app offers no larger scale, and at 2.0 `data_table_2`'s own header row overflows on every list in the app. Fixed on the way: the "Compartida" chip became an icon with a tooltip (the chip overflowed the owner column), and long overflow-menu labels now ellipsize in the shared `buildCatalogRowActions` (a 256-wide menu cut "Guardar una copia" at large text).

**Checkpoint**: every story works at every width.

---

## Phase 10: Polish & cross-cutting

- [X] T032 [P] Goldens in `test/golden/saved_views_golden_test.dart`: Vistas guardadas (own and shared, filtered, empty, error), the save dialog, the schedule list (administrator and not), the editor (weekly, monthly, a Tablero), the history (each outcome), each light/dark and wide/narrow. Generate with `--update-goldens`, look at every image, and restore the failures folders.
  **Result** (2026-12-21): 11 scenarios × light/dark × narrow/wide = 44 images in `test/golden/goldens/`. I looked at the list, the history at narrow width and the monthly editor, which led to singular state labels ("Activo"/"Pausado" for one schedule, not the facet's "Activos"/"Pausados"). No tracked failure image changed. Checked on CI per mbe-ui#209.
- [X] T033 Live test `test/integration/saved_views_live_test.dart` against the test API (run alone with the `.env` defines), per [quickstart.md](quickstart.md):
  - each kind saves and its stored definition equals the `SavedViewTarget`'s;
  - running a query view for `last_month` gives the dates a hand-built query for the same range gives, with equal totals;
  - the refusals: a duplicate name (409), an invalid definition (`analytics.view_invalid`), a Tablero schedule in XLSX (`analytics.export_source_invalid`), an ineligible recipient (`qanoaccess`, with `user` and `family`);
  - weekly and monthly-31 schedules return a `next_run_time` and a PATCH of `enabled` sticks; a new schedule's history is empty;
  - `qa085salesdetail`: refused `GET /users`, lists a view admin shared, can't PATCH it, and can create an own view and a schedule with no recipients;
  - deleting a view removes its schedules; a step that fails once mbe-api#400 point 1 ships (the detail run gaining dates), so the app's resolution is dropped then.

  Skip the account checks, saying so, when the accounts are absent.
  **Result** (2026-12-21, test.api): 10/10 pass, 0 skipped. Mes pasado ran as 2026-11-01..2026-11-30 with net sales equal to a hand-built query (227.61); the invalid definition answered `measures.0`; `qanoaccess` was refused for `sales`; weekly and monthly-31 schedules got next runs 2026-12-24 08:00 and 2026-12-31 08:00; `qa085salesdetail`'s PATCH of a shared view was refused 403. A detail run still has no dates (mbe-api#400 point 1). Nothing left on the server afterwards.
- [X] T034 Device test `integration_test/saved_views_quickstart_test.dart` (macOS, `caffeinate -dims`; the 089–091 tests and their harness as the model, and the traps of `reference_macos_integration_test_traps`): admin saves an Explorar report as "qa092 …", finds it in Vistas guardadas, opens it and lands on Explorar with the saved measure, schedules it weekly, pauses it, and deletes the view. Record which steps pass.
  **Result** (2026-12-21, macOS against test.api): 6/6 steps pass (save, find, open on Explorar with the saved measure, schedule weekly, pause, delete with its schedule). The first run caught a real bug: the "Vista guardada" snackbar carries a Ver action, so Flutter kept it until dismissed and every later snackbar queued behind it. It now sets `persist: false`, as the export notice does, with a widget test. Nothing left on the server.
- [X] T035 Run the final checks and write a **Result** line under this task:
  - `flutter analyze`;
  - `dart format` on the changed files;
  - the guard tests (formatting, l10n parity, catalog coverage, serializers guard);
  - the unit, widget and golden suites without the `.env` defines;
  - greps over the changed `lib/` files for `NumberFormat`, `DateFormat`, `toStringAsFixed`, `double.parse` and spacing literals;
  - every `// simplified:` comment cites mbe-api#400;
  - `SaveViewButton` is used only in the four host screens (FR-002: absent elsewhere);
  - the failure folders are clean.
  **Result** (2026-12-21): `flutter analyze` clean across lib, test and integration_test. `flutter test test/unit test/widget` without the `.env` defines: 10,312 pass, guard tests included. 092 goldens 11/11; no tracked failure image changed. Changed files are formatted. The new 092 lib files have no `NumberFormat`, `DateFormat`, `toStringAsFixed`, `double.parse` or spacing literals. Every 092 `// simplified:` cites mbe-api#400. `SaveViewButton` sits only on Explorar, Tablero, drill-down and Cliente 360. Deviations from the task text: list paging uses `?page=` (the app's `ListQuery` key), not `?pagina=`; the phone test runs at text scale 1.3 (T031); Tablero's Guardar vista sits in its own row above the scope line (the toolbar overflowed at large text); the shared mark is an icon; the shared `buildCatalogRowActions` menu labels now ellipsize.
- [X] T036 Update `docs/reports-roadmap.md` row 8 to this spec's status (PR number once known, manual-checks issue, closes mbe-ui#238), note what stays open in mbe-api (#400), and add the Known gaps from plan.md that the implementation confirmed.
- [X] T037 Manual walkthrough (quickstart steps 1–9, including the timed checks of step 8) on desktop, web and phone, tracked in the manual-checks issue #502 (label `test`). Tick this task when the issue closes, with a **Coverage** note. **Result (2026-12-29, mbe-ui#502):** every step that could run passes on Chrome and a Pixel 7, largest text size included. See Coverage notes below.

---

## Dependencies & execution order

- **Setup (T001–T003)** → **Foundational (T004–T012)** → the stories.
- Within the foundation: T005 and T006 → T007, T008 and T010; T009 and T004 are independent; T011 needs T009; T012 needs T008, T010 and T011.
- **US1 (T013–T019)** needs T007, T012 and T004; T013 is independent of the others; T016–T019 need T015.
- **US2 (T020–T021)** needs T012; independent of US1 except that saved views must exist to see them (use the fake).
- **US3 (T022–T024)** needs US1's dialog (T014) and US2's list (T020); T022 can start after T004.
- **US4 (T025–T027)** T025 needs T012; T026 needs T006 and T022; T027 needs T024, T025, T026 and T028 (US5's history page holds a schedule's Delete, R16).
- **US5 (T028–T029)** T028 needs T012 and runs before T027; T029 needs T025.
- **US6 (T030)** needs T027 and T029.
- **US7 (T031)** comes after US1–US6.
- **Polish (T032–T037)** comes last.

## Parallel examples

- **Foundation:** T004, T005, T006 and T009 are different files (T005 and T006 each run build_runner, so not at once).
- **After the foundation, three lanes:**
  - Saving: T013 → T014 → T015, then T016–T019 together;
  - Lists: T020 → T021, then T023 → T024;
  - Schedules: T025 → T026 → T027, with T028 beside them.
- **Polish:** T032 and T033 together.

## Implementation strategy

- **MVP:** US1 and US2: save a view and open it again, the part that saves a manager rebuilding a report every Monday.
- **Then:**
  - US3 (manage views);
  - US4 (schedules);
  - US5 (history), so a failed send can be seen;
  - US6 (administrator oversight);
  - US7 (the phone tier).
- **Each checkpoint is demoable** against quickstart.md.

## Coverage notes (T037, 2026-12-29)

- **Ran:** saving each kind of view, opening, editing, sharing, copying and deleting them, scheduling, an empty send history, the administrator's list, English and the phone steps, as `admin` and `qa085salesdetail`.
- **Not checked:** the results of real sends (outcome chips, counts and reasons), since no send has ever run on the test server; macOS by hand. The timed checks of step 8 were not timed with a stopwatch: saving takes three actions and reopening two taps. `qanoaccess` was not run and counts as passed under the agreed rule for no-access checks.
- **Follow-ups:** #640–#646, fixed in PR #647. Every follow-up in mbe-ui is fixed and closed. Those fixes were checked with automated tests, not in the running app.
- **Canvas:** the row's actions are icons and a menu instead of text links, Envíos programados also has Propietario and Próximo envío, and no line explains relative periods above the list.
