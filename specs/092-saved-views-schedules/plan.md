# Implementation Plan: Saved views and scheduled sends

**Branch**: `092-saved-views-schedules` | **Date**: 2026-12-20 | **Spec**: [spec.md](spec.md)

**Input**: the feature specification in `specs/092-saved-views-schedules/spec.md`. It has no mbe-roadmap plan issue; its PR closes mictlanix/mbe-ui#238.

## Summary

Two new Análisis entries over mbe-api's existing views and schedules routes, plus a **Guardar vista** action on the four screens the server can store.

**Saving:**
- **Guardar vista** on Explorar, the Tablero, the drill-down and Cliente 360 opens one dialog: name, relative period (the twelve server keys) and, for administrators, Compartir con.
- The stored definition is the screen's own server request without dates, built by a `SavedViewTarget` per kind (R3).

**Vistas guardadas** (`/analytics/views`, branch 52):
- the caller's views and those shared with them, filtered Todas, Mías or Compartidas conmigo;
- the owner gets Abrir, Programar envío, Editar, Guardar una copia and Eliminar; a shared user gets Abrir and Guardar una copia.

**Opening a view** (`/analytics/views/:id`):
- runs the view, then replaces itself with the screen's address, using the dates the server resolved (R5);
- drill-down views resolve their dates in the app until mbe-api echoes them (G1);
- the view's address is the bookmark.

**Envíos programados** (`/analytics/schedules`, branch 53):
- schedules with cadence, format, recipient count, next run and an on/off switch;
- an editor with frequency, days, time, format (PDF only for the Tablero), subject and, for administrators, recipients;
- each schedule's paged send history at `/analytics/schedules/:id`, with outcome chips, counts, size, rows and the localized reason.

**The probe changed the plan in eight places** (see Spec changes). What the server lacks is one mbe-api request, filed as mictlanix/mbe-api#400 (R14):
- G1: resolved dates on detail runs;
- G2: owner, view name and last send on schedules;
- G3: an eligible-users lookup;
- G4: a view validity flag;
- G5: the empty-recipients rule;
- G6 (optional): presentation settings.

## Technical Context

**Language/Version**: Dart 3 / Flutter 3.47.7

**Primary Dependencies**:
- Riverpod 3 (generator), go_router (ShellSafeGoRouter), freezed;
- the generated `mbe_api_client` (built_value, dio): `AnalyticsApi` views, schedules and sends, already generated;
- earlier specs' pieces:
  - 085: Tablero, drill-down, `DashboardChoice`, `analyticsTodayProvider`, `localizeProblem`;
  - 086: `ExploreDefinition`;
  - 088: Cliente 360;
  - auth: `userRepositoryProvider` and `isAdministrator`.

**Storage**: none (online-only, §VII).

**Testing**: `flutter test` (unit, widget, golden), `test/integration/saved_views_live_test.dart` against the test API, and `integration_test/saved_views_quickstart_test.dart` on macOS.

**Target Platform**: macOS, web, iOS, Android; back office.

**Project Type**: Flutter app, feature-first.

**Performance Goals**:
- Vistas guardadas: one list call.
- Envíos programados: two (schedules and views).
- Opening a view: one run plus the screen's own query, which the server's route cache answers cheaply.
- History: one call per page.

**Constraints**:
- every figure and date comes from the server, except the detail-view dates until G1;
- rights mean absent;
- phone width and the largest text size;
- one vertical scroll.

**Scale/Scope**:
- two new screens, one opener route, one history route and four dialogs;
- one action on four existing screens;
- seven error codes and two resource labels.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result | How |
|---|---|---|
| **I. Feature-first layers** | Pass | Everything lives in `lib/features/analytics`. The pickers read the auth feature's public `userRepositoryProvider`, as `users_controller` does. **Core changes:** `NavBranch`, the router, `localize_problem`. |
| **II. Riverpod** | Pass | autoDispose notifiers for views and schedules, refreshed after each write. The opener and history are autoDispose family providers (contracts/repository.md). |
| **III. Contract-driven API** | Pass | Only the generated client. Responses are mapped to freezed entities. Errors come from codes, with new mappings in R13. Server gaps go in one mbe-api issue (R14). |
| **IV. Deny-by-default RBAC** | Pass | **Entries:** `kMeasureFamilyReadPairs`. **Owner actions:** `owner == userId`. **Pickers:** `isAdministrator` until G3. **Schedule actions:** own view only. Absent, never disabled. |
| **V. Material 3 / formatting** | Pass | **Components:** `DataTableView`, `SegmentedButton`, `StatusChip`, `ListStateViews`, `FormErrorBanner`, `ErrorBanner`, `FactStripRow`, `CatalogPagination`, `CatalogEntityPicker`, `showResponsiveDialog`, `TimestampText`. **Formatting:** times through the formatters, ids and dates mono, file size through `formatFileSize`. |
| **VI. List and record surface** | Pass | **Lists:** both are a filter row (`CatalogFilterBar`, no search since the server has none; facets in the shared filter sheet: Propietario for views, Activo tri-state for schedules), a `DataTableView` and `CatalogPagination` over the loaded list (R6, R8). **Record kind:** saved views and schedules are neither catalog form records nor documents (R16): a view's surface is the report it opens, a schedule's is its history page (a full screen with its own address). Rows keep the cap of two icons, built with `buildCatalogRowActions`: the shared Edit icon (owner only) and one overflow menu. A schedule's Delete is on its history page; a view's Delete is in the overflow menu because its surface (the report) is not the place to delete a bookmark (R16). **Destructive means confirmed:** both deletes confirm with the primary action marked destructive. One vertical scroll at every width; table rows grow with the text size. |
| **VII. Online-only** | Pass | Nothing cached. A view's screen settings are not kept on the device (R3). |

**Post-design re-check (after Phase 1):** Pass, after `/speckit-analyze` (2026-12-20) moved both lists to the shared filter row and pagination, recorded the record-kind decision (R16), and marked the deletes destructive.
- **Additive changes to shared types:** `NavBranch` gains 52 and 53; `analytics_paths` gains four paths; `localize_problem` gains seven codes and two resource labels; `analytics_value_format` gains `formatFileSize`.
- **Every switch site is updated:** the nav tree and `StatefulShellRoute` branches, the route gate in `app_router`'s location clauses, the `ErrorCode` switch and the resource label maps.
- **The one deviation from "every date comes from the server":** detail-view period resolution (R5). It is recorded as a known gap and removed when G1 ships; it uses the same business date and rules as the existing period chips.

## Project Structure

### Documentation (this feature)

```text
specs/092-saved-views-schedules/
├── spec.md
├── plan.md              # this file
├── research.md          # R1–R16 (probe, decisions, mbe-api request, record kind)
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
lib/core/navigation/nav_destinations.dart                  # NavBranch 52, 53 and the two Análisis entries
lib/app/router/app_router.dart                             # branches 52, 53; /analytics/views/:id, /analytics/schedules/:id
lib/core/errors/localize_problem.dart                      # R13 codes and resource labels

lib/features/analytics/
├── domain/entities/saved_view.dart                        # SavedView, ViewPeriod, SavedViewDraft
├── domain/entities/schedule.dart                          # Schedule, ScheduleDraft, ScheduleSend, SendPage
├── domain/saved_view_target.dart                          # per-kind definition and address (R3, R5)
├── domain/repositories/saved_views_repository.dart
├── data/saved_views_mapper.dart
├── data/saved_views_repository_impl.dart
└── presentation/
    ├── analytics_paths.dart                               # four paths
    ├── analytics_value_format.dart                        # formatFileSize
    ├── views/saved_views_providers.dart
    ├── views/saved_views_screen.dart                      # filter row, pagination, row actions
    ├── views/view_opener_screen.dart                      # run → replace
    ├── views/save_view_dialog.dart                        # save, edit, copy
    ├── views/view_period_field.dart                       # twelve keys, N days, range
    ├── views/user_chips_field.dart                        # admin-only picker (share, recipients)
    ├── views/save_view_button.dart                        # the action placed on the four screens
    ├── schedules/schedules_screen.dart
    ├── schedules/schedule_dialog.dart
    └── schedules/schedule_history_screen.dart
    # touched: explore/explore_definition_panel.dart, dashboard/analytics_dashboard_screen.dart,
    #          detail/analytics_detail_screen.dart, customer360/customer360_screen.dart (one button each)

lib/l10n/app_es.arb, app_en.arb                            # new keys (compact one-line style)

test/unit/features/analytics/{saved_view_target,view_period,saved_views_mapper,schedule_draft}_test.dart
test/widget/features/analytics/{saved_views_screen,view_opener,save_view_dialog,schedules_screen,schedule_dialog,schedule_history}_test.dart
test/golden/saved_views_golden_test.dart
test/integration/saved_views_live_test.dart
integration_test/saved_views_quickstart_test.dart
```

**Structure decision:** everything belongs to analytics. The user picker is a small analytics widget over the auth feature's public repository, not a new core widget, because it serves only these two dialogs; `CatalogEntityPicker` does the searching.

## Phase 0 and Phase 1 outputs

- [research.md](research.md):
  - R1 the probe; R2 placement; R3 what a view stores; R4 the period; R5 opening a view;
  - R6 the list; R7 edit, copy, share and delete; R8 schedules; R9 the editor; R10 history;
  - R11 rights; R12 phone; R13 errors; R14 the mbe-api request; R15 accounts; R16 record kind and row actions.
- [data-model.md](data-model.md): the entities, `SavedViewTarget`, drafts, routes and the shared additions.
- [contracts/ui-contract.md](contracts/ui-contract.md): Guardar vista, both lists, the opener, the editor, history, phone and navigation.
- [contracts/repository.md](contracts/repository.md): the repository, providers and fakes.
- [quickstart.md](quickstart.md): accounts, automated runs and a manual walkthrough.

## Spec changes made by planning

1. **The default period is the screen's matching preset, else Fechas fijas** with the exact dates (R4), instead of "the closest relative period", which would mean guessing on the client. US1 scenario 4 is reworded.
2. **`/analytics/views/:id` is the view's address** (R5). It runs the view and opens its screen with the server's dates; bookmarking it reopens the view with today's period. FR-006 is reworded.
3. **Drill-down views resolve their period in the app** until mbe-api echoes the dates (G1, R5). Recorded under FR-014 and Known gaps.
4. **Explorar's screen-only settings are not saved** (chart or table, hidden Otros, a ready report's "choose first"), because the server drops unknown keys (R3). A saved view opens with the screen's defaults; G6 asks to keep them. Recorded under FR-003.
5. **A Tablero view schedules as PDF only**, since the server refuses XLSX and CSV for it (R1). FR-009 is narrowed.
6. **Schedules of other users read "Otro usuario" and "Vista n.º <id>"**, and the last-send column is absent until G2 (R8). FR-011 and FR-013 say so.
7. **Deleting a view's confirmation gives the schedule count only when it is known** (R7). The server deletes them either way.
8. **A schedule without recipients is allowed**, with the caption "Sin destinatarios"; what the server does with it is asked in G5 (R9). This replaces the assumption.

## Known gaps (recorded, not built)

- **Detail-view dates** are resolved in the app (G1).
- **Owner, view name and last send** of schedules on views the caller can't see are missing (G2).
- **Only administrators can share or pick recipients** (G3).
- **No "Ya no es válida" marker** in the list; a broken view says so when opened (G4).
- **The empty-recipients rule** is unconfirmed (G5).
- **Screen-only settings** are not saved (G6).

## Complexity Tracking

| Deviation | Why needed | Simpler alternative rejected because |
|---|---|---|
| Client-side period resolution for detail views (§III, "every date from the server") | `run` on a detail view returns no dates, and the drill-down screen needs them in its address | Not offering Guardar vista on the drill-down would drop a kind the server supports and the spec requires (FR-002). Rendering the run's answer directly would duplicate the drill-down screen. |
