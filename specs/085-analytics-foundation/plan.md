# Implementation Plan: Analytics Foundation (Análisis: Tablero, drill-down, exports)

**Branch**: `085-analytics-foundation` | **Date**: 2026-12-16 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/085-analytics-foundation/spec.md` (core of mictlanix/mbe-ui#233; part of mictlanix/mbe-roadmap#89)

## Summary

This adds a new menu group, Análisis, with one screen, Tablero. Tablero shows the server's analytics dashboard for the chosen period, branch and comparison, one section per family the user holds. Its alerts open a paged list of the documents behind them, and that list exports to XLSX, PDF or CSV.

- **Tablero**:
  - **Loading**: one dashboard request per held family (the API's `families` parameter), each section loading, failing and retrying on its own. The families are worked out from the user's privileges by mirroring the server's map.
  - **Choices**: inline period chips (a recorded §VI exception); comparison and branch in the filter panel. The choice is in the URL and remembered per user on the device.
  - **Figures**: KPI tiles with change and sparkline, and charts by the server's `chart` hint. Every figure is formatted exactly as received.
- **Drill-down**: `/analytics/detail` with the detail definition in its URL. It shows the server's sums, columns per kind, sort in the filter panel and pagination. Rows open the existing document screens.
- **Exports**: always a job (mbe-api#364). A small one downloads at once. A large one is polled by a session-scoped tracker, which raises an app-wide "Descargar" notice when it is ready.

Planning found one existing bug it has to fix: the shared file saver can't save on web, because file_picker 8.3.7 has no web `saveFile`. This breaks 066's "Descargar XML" on web today. A small web branch fixes both (research R15).

New dependencies:
- **`fl_chart`** (MIT) for line, bar, donut and sparkline charts. The heatmap is a small `CustomPainter`.
- **`web`**, already locked, made direct.

## Technical Context

**Language/Version**: Dart 3 / Flutter 3.47 (the stable channel pinned by the repo)

**Primary Dependencies**:
- **Existing**: flutter_riverpod + riverpod_generator, go_router, freezed, dio, the generated `mbe_api_client` (built_value), shared_preferences, file_picker, intl / flutter_localizations.
- **New**: `fl_chart ^1.3.2`, and `web` (direct; already transitive).

**Storage**:
- `SharedPreferences` holds the remembered dashboard choice per user (`analytics.dashboard.<userId>`).
- Nothing else is persisted (§VII).

**Testing**:
- `flutter test` for unit, widget and golden tests: mocktail fakes, and fake timers for the export tracker.
- A live read-only repository test in `test/integration/`, run with the `.env` defines. It also makes one small export.
- A macOS device walkthrough in `integration_test/`.

**Target Platform**: web, macOS, iOS and Android. Every screen in this spec must be fully usable at the Compact tier (FR-026, clarified in mbe-ui#458).

**Project Type**: Flutter client app (one project)

**Performance Goals**:
- **Tablero**: up to 6 parallel requests (one per held family) plus one catalog call per session. The first section shows as soon as its own answer arrives (SC-003).
- **Drill-down**: one request per page.
- **Export**: one create call. Polling every 2 s for 20 s, then every 5 s, for up to 10 minutes.

**Constraints**:
- Figures are shown as received, never recomputed (FR-012). Decimal strings are only formatted.
- Cost is shown only when the server sent it (FR-014). In detail, `sums` key presence is the signal, because the generated items can't tell absent from null.
- UI text in Spanish, with errors from codes (§III).
- Rights mirrored for families, alert drill-downs (SalesOrders 7, CustomerRefunds 22) and record links (§IV).

**Scale/Scope**:
- 2 screens, 1 dialog, 2 filter panels, and 1 repository with 6 methods.
- 1 nav group and destination (branch 46), and 1 tracker.
- 5 shared chart widgets, and 1 extended shared tile.
- About 90 strings, 6 error codes and 2 test accounts.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result | How |
|---|---|---|
| **I. Feature-first layers** | Pass (one coupling recorded) | **Feature**: `lib/features/analytics/{domain,data,presentation}`. **Shared code**: charts go to `core/widgets/charts/`, because later specs draw them on Existencias, CxC and Comisiones. **Cross-feature imports**, all shipped and tested: analytics → accounts (`accountsScopeProvider`), analytics → catalog (`facilityDisplayNameProvider`, `warehouseDisplayNameProvider`, `employeeDisplayNameProvider`), analytics → sales (`orderLinkTargetProvider`, refund and payment paths). Recorded in Complexity Tracking. |
| **II. Riverpod** | Pass | **Sections**: one autoDispose family provider per (resolved request, family). **Drill-down**: an autoDispose family per `DetailQuery`. **Session-scoped**: the catalog units provider (keepAlive) and the export tracker (keepAlive), both reset on session change. **Memory**: the choice store is a plain provider over `sharedPreferencesProvider`. |
| **III. Contract-driven API** | Pass | **Calls**: only the generated `AnalyticsApi` (dashboard, catalog, detail, create, status, file); no raw Dio. **Errors**: six analytics codes join `localizeProblem`, flipped to IN in 058's `code-scope.tsv` ([contracts/error-messages.md](contracts/error-messages.md)). **Client checks**: the period limits mirror the server's `MAX_DAYS`, and the PDF limit mirrors `max_rows`. |
| **IV. Deny-by-default RBAC** | Pass | **Nav and route**: an `AnyPrivilegeGate` over the tile families' READ pairs. **Sections**: only held families are requested. **Branch picker**: only for wide scope (admin or 101). **Row links**: only with the target's READ (`orderLinkTargetProvider`, CustomerRefunds 22). **Cost**: never shown unless the server sent it. **Bulk export without 113**: the server refuses it, and the app shows the code's text. |
| **V. Material 3 / formatting** | Pass | **Components**: `KpiTile`/`KpiTileRow` (extended, additively), `CatalogFilterBar`, `showCatalogFilterSheet`, `DataTableView`, `CatalogPagination`, `CatalogListStateView`, `ErrorBanner`, `ResponsiveDialog`, `AppliedFilterField`, `RecordBackButton`. **Charts**: colours from `ColorScheme`, sizes from tokens. **Formatting**: every value goes through `formattersProvider` by unit; ids and dates are mono in tables. **Largest text size**: quickstart step 10 and a widget test. |
| **VI. List and record surface** | **Exception recorded** | **Exception**: Tablero's inline period chips break "facet controls MUST NOT be placed inline in the filter row" (clarification Q1). See Complexity Tracking. **Otherwise**: the drill-down is a filter row (filters button only, no search, since the endpoint has none), a list and pagination. Server sort is in the panel, as in 083/084. No row icons. **Compact tier**: built and tested (research R18). |
| **VII. Online-only** | Pass | Exports are server-rendered files. Nothing is cached past the session, except the remembered choice, which is a display preference. |

**Post-design re-check (after Phase 1)**: Pass, with the one §VI exception.
- **Shared code changes are additive.** `KpiTile` gains three optional fields, with existing callers and goldens unchanged. `FileSaverImpl` gains a web branch. `MaterialApp` gains a messenger key. `DisplayFormatters` gains `percentPoints`. The nav and router gain one branch.
- **One existing defect is fixed**, and it is user-visible: web file saving (research R15). It is called out in the PR.

## Project Structure

### Documentation (this feature)

```text
specs/085-analytics-foundation/
├── plan.md              # This file
├── research.md          # Phase 0: decisions R1–R19
├── data-model.md        # Phase 1: families, choice, family answer, units, detail, export job
├── quickstart.md        # Phase 1: test accounts, step 0 data check, commands, 10 steps
├── wireframes.md        # pre-plan low-fi wireframes (questions 1, 5, 9 resolved; others answered in research)
├── contracts/
│   ├── ui-contract.md       # routes, nav, screens, dialog, notice, keys, changed shared code
│   ├── repository.md        # AnalyticsRepository ↔ endpoints, providers, reuse
│   └── error-messages.md    # six codes → IN; ~90 screen strings
└── tasks.md             # Phase 2 (/speckit-tasks)
```

### Source Code (repository root)

```text
lib/features/analytics/
├── domain/
│   ├── analytics_family.dart                 # AnalyticsFamily, kFamilyObjects, heldFamilies, holdsCost
│   ├── dashboard_choice.dart                 # PeriodPreset, PeriodChoice, DashboardChoice, resolve, validate, URL codec
│   ├── dashboard_figures.dart                # FamilyDashboard, KpiFigure, SeriesFigure, AlertFigure, MeasureUnit
│   ├── detail_query.dart                     # DetailQuery, DetailSort, URL codec, toRequest
│   ├── export_job.dart                       # ExportJob, filename rule
│   └── repositories/analytics_repository.dart
├── data/
│   ├── analytics_repository_impl.dart        # analyticsRepositoryProvider
│   ├── analytics_mapper.dart
│   └── dashboard_choice_store.dart           # prefs, per user
└── presentation/
    ├── analytics_paths.dart
    ├── analytics_labels.dart                 # key → l10n, unknown → key; KPI icons
    ├── analytics_value_format.dart           # by unit; change text and direction
    ├── dashboard/
    │   ├── analytics_dashboard_screen.dart
    │   ├── dashboard_providers.dart           # held families, measure units, familyDashboardProvider
    │   ├── analytics_period_chips.dart
    │   ├── analytics_filter_sheet.dart        # comparison + branch
    │   ├── family_section.dart                # tiles, charts, loading/error
    │   ├── alerts_area.dart
    │   └── series_chart_card.dart             # chart hint → core chart, unknown → table
    ├── detail/
    │   ├── analytics_detail_screen.dart
    │   ├── detail_providers.dart
    │   ├── detail_columns.dart                # per kind, cost by sums
    │   └── detail_filter_sheet.dart           # sort
    └── export/
        ├── export_dialog.dart
        └── export_tracker.dart                # keepAlive per session; polling; notices

lib/core/widgets/kpi_tiles.dart                # + KpiChange, change, sparkline, onTap
lib/core/widgets/charts/                       # analytics_line_chart, analytics_bar_chart, analytics_donut_chart, heatmap_chart, kpi_sparkline, chart_theme
lib/core/files/file_saver_impl.dart (+ file_saver_web.dart, file_saver_stub.dart)
lib/core/notifications/app_messenger.dart
lib/core/errors/localize_problem.dart
lib/core/formatting/app_formatters.dart          # + percentPoints (research R10)
lib/app/app.dart, lib/app/router/app_router.dart, lib/core/navigation/nav_destinations.dart
lib/l10n/app_es.arb, app_en.arb
pubspec.yaml                                   # fl_chart, web
specs/058-localized-api-errors/contracts/code-scope.tsv   # six codes → IN (+ before_history row)
tool/seed_test_accounts.py                     # qa085payments, qa085salesnocost

test/unit/features/analytics/      # family map, choice resolve/codec/store, detail codec, mapper, value format, repository, tracker (fake timers)
test/widget/features/analytics/    # dashboard states, chips + panel, compact, large text, detail states/columns/targets/sort, export dialog, notice
test/widget/core/kpi_tiles_test.dart, test/unit/core/files/file_saver_test.dart
test/golden/analytics_charts_golden_test.dart   # one per chart kind + KPI tile with change/sparkline
test/unit/core/navigation, test/unit/app/router, test/unit/core/errors/catalog_coverage_test.dart
test/integration/analytics_live_test.dart
integration_test/analytics_quickstart_test.dart
```

**Structure Decision**: a new `analytics` feature, with the charts in `core/widgets/charts/` for reuse. Branch 46 is appended after 084's 45. The detail route sits outside the shell, as account screens do.

## Phase 0 and Phase 1 outputs

- [research.md](research.md): decisions R1–R19 cover:
  - the folder, nav and routes;
  - the family mirror and per-family loading;
  - the choice's URL and memory, and branch scope;
  - the inline chips, fl_chart and the heatmap, the tile extension;
  - labels and units;
  - the detail URL, sort and columns;
  - export tracking and notices, the web file-saving fix;
  - error codes, enum robustness, the compact tier, and tests.
- [data-model.md](data-model.md)
- [contracts/ui-contract.md](contracts/ui-contract.md), [contracts/repository.md](contracts/repository.md), [contracts/error-messages.md](contracts/error-messages.md)
- [quickstart.md](quickstart.md)

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|---|---|---|
| §VI: period chips inline in Tablero's filter row | The period is the choice changed on almost every visit to a dashboard; the user chose it in clarification Q1 to match the canvas | Putting the period in the filter panel (§VI as written) costs two taps for the most common action. Comparison and branch, which change rarely, stay in the panel |
| Cross-feature import analytics → accounts (`accountsScopeProvider`) | The branch-scope rule is the same server rule 083 already implemented and tested | Moving it to `core/access/` touches shipped 083/084 code for no behaviour change; copying it would let two copies of a security rule drift |
| Cross-feature imports analytics → catalog and sales (name lookups, `orderLinkTargetProvider`, document paths) | Drill-down rows show names and open existing document screens | Re-implementing lookups or routes per feature is what §I's shared-code rule forbids |
| Fixing 066's web file saving inside this spec | Exports must save on web (FR-022, FR-026), and the shared saver can't | A separate fix first would block this spec on a two-line web branch. It is called out in the PR, and the XML download is re-checked in quickstart step 7 |
