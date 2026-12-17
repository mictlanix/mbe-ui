# Implementation Plan: Explorar and Reportes (report builder and index of ready-made reports)

**Branch**: `086-explorar-reportes` | **Date**: 2026-12-16 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/086-explorar-reportes/spec.md` (closes mictlanix/mbe-roadmap#89, #91 and #93, and mictlanix/mbe-ui#233)

## Summary

This adds two destinations to the Análisis group, Reportes and Explorar, on top of 085's analytics feature.

**Explorar**: a definition panel built from the server's catalog, a result from `POST /analytics/query`, and the full definition in the address.
- **Measures and dimensions**: measures with Spanish names, dimensions disabled when they don't apply, grain, filters through existing pickers, server sort, top N with "Otros", VAT, and inventory options.
- **Result**: a chart picked from the definition's shape (the query response has no chart hint), then a table with share, comparison, change, Otros and Total.
- **Cells and rows**: they open 085's drill-down by a client-side measure → documents map.
- **Export**: the result exports through 085's export flow, generalised to a query source.

**Reportes**: about 22 ready-made definitions in three groups, listed by catalog and rights, with search.
- Two document-list reports open the drill-down. The drill-down gains a period control when it isn't an alert's.

**Tablero**: KPI cards become tappable and open Explorar with the KPI's server definition.

**Three research findings change the spec**, and are corrected in it:
- The server sends no chart hint for a query (FR-009).
- Ventas netas and the other derived measures have no single document list that sums to them (SC-005 and US3's independent test).
- "Otros" has no request flag: the toggle hides the row the server sends.

## Technical Context

**Language/Version**: Dart 3 / Flutter 3.47 (the stable channel pinned by the repo)

**Primary Dependencies**: all existing. They are flutter_riverpod with riverpod_generator, go_router (`ShellSafeGoRouter`), freezed, dio, the generated `mbe_api_client`, shared_preferences, fl_chart, and intl. There are no new packages.

**Storage**: `SharedPreferences` holds the last definition per user (`analytics.explore.<userId>`). Nothing else is persisted (§VII).

**Testing**:
- `flutter test` for unit, widget and golden tests, with 085's `FakeAnalyticsRepository` and `AnalyticsHarness` extended.
- A live read-only test (`test/integration/explore_live_test.dart`).
- A macOS walkthrough (`integration_test/explore_quickstart_test.dart`).

**Target Platform**: web, macOS, iOS and Android. Both screens are fully usable at the Compact tier (FR-024).

**Project Type**: a Flutter client app (one project).

**Performance Goals**:
- One catalog call per session, shared with Tablero.
- One query per settled definition change, with typed fields debounced by 400 ms. The previous result stays visible while the next one loads.
- The server caches answers for 60 s.

**Constraints**:
- Figures are shown as received and never recomputed. Client-side paging of a received result is display only.
- Cost and margin are shown only when present.
- Server sort only.
- The PDF export is limited to 2,000 rows.
- UI text is in Spanish (with English), and errors come from codes.

**Scale/Scope**:
- **Screens and dialogs**: 2 screens, 1 dialog, and 1 definition panel (inline on Expanded, a sheet on Compact).
- **Domain values**: about 8, with 1 store and 2 new repository methods.
- **Navigation**: 2 shell branches (47 and 48).
- **Strings**: about 190, including 76 measure names and 26 dimension names.
- **Error codes**: 5 new, and 5 that gain a route.
- **Shared widget**: 1 additive change (`DataTableView.rowTappable`).

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result | How |
|---|---|---|
| **I. Feature-first layers** | Pass | New code stays in `lib/features/analytics/{domain,data,presentation}` under `explore/` and `reports/`. The cross-feature imports are 085's (accounts scope, catalog name lookups, sales paths) plus the 083/084 pickers (customer, employee, supplier) and catalog's label provider. All are shipped and tested, and recorded in Complexity Tracking. |
| **II. Riverpod** | Pass | **Session-scoped**: the catalog (keepAlive, reset on session change). **Result**: an autoDispose family per resolved request. **Memory**: a plain store provider. **Reports**: listed reports are a computed provider. |
| **III. Contract-driven API** | Pass | **Calls**: only the generated `AnalyticsApi` (catalog, query, exports). **Errors**: five new codes are localized, and the TSV is updated ([contracts/error-messages.md](contracts/error-messages.md)). **Client checks**: they mirror the server's limits (12 measures, 3 dimensions, top 1–100, stock option bounds, PDF 2,000). |
| **IV. Deny-by-default RBAC** | Pass | **Menu and route**: a gate over every measure family's READ pairs. **Panel**: the catalog is the authority. **Reports**: listed by measures, picker rights and `canOpenDetail`. **Cells and rows**: tappable only with `canOpenDetail`. **Address**: invisible keys are dropped with a note. **Pickers**: shown only with their list rights. |
| **V. Material 3 / formatting** | Pass | **Components**: `DataTableView`, `CatalogPagination`, `CatalogFilterBar`, `showCatalogFilterSheet`, `AppliedFilterField`, `CatalogEntityPicker`, `LabelMultiPicker`, `InfoBanner`, `ErrorBanner`, `ResponsiveDialog`, `CatalogListStateView`, and 085's charts and chips. **Formatting**: every figure goes through `formatValue` / `formattersProvider`, with tokens only. **Largest text size**: widget tests on both screens. |
| **VI. List and record surface** | Pass | **Reportes** is a list screen: a filter row with search, then a bounded list (about 22 fixed entries, so no pagination). **Explorar** is a work screen, not a list: its panel holds the definition, which is not a facet filter of a list, so §VI's inline-facet rule doesn't apply. **The drill-down's new period section** sits in its existing filter panel. **Compact tier**: built and tested. |
| **VII. Online-only** | Pass | Nothing is cached past the session except the last definition, which is a display preference. |

**Post-design re-check (after Phase 1)**: Pass.
- **Shared changes are additive.** `DataTableView.rowTappable` is optional. The export dialog and tracker take an `ExportSource`, with the 085 callers migrated in the same change. `KpiFigure` gains `drill`.
- **No existing behaviour changes**, except the drill-down's new period section, which appears only when there is no alert.

## Project Structure

### Documentation (this feature)

```text
specs/086-explorar-reportes/
├── plan.md              # This file
├── research.md          # Phase 0: decisions R1–R19
├── data-model.md        # Phase 1: catalog, definition, result, drill map, ready reports, export source
├── quickstart.md        # Phase 1: accounts, step 0, commands, 11 steps
├── contracts/
│   ├── ui-contract.md       # routes, nav, screens, states, keys, changed shared code
│   ├── repository.md        # catalog(), query(), createExport(); providers; fakes
│   └── error-messages.md    # 5 codes → IN; ~190 strings
└── tasks.md             # Phase 2 (/speckit-tasks)
```

The canvas artboards Explorer and Reports stand in for wireframes.md.

### Source Code (repository root)

```text
lib/features/analytics/
├── domain/
│   ├── analytics_family.dart          # + kExploreOnlyFamilyObjects, kMeasureFamilyReadPairs
│   ├── explore_catalog.dart           # ExploreCatalog, CatalogMeasure, CatalogDimension
│   ├── explore_definition.dart        # ExploreDefinition, ExploreComparison, ExploreFilter, ExploreSort, StockOptionsChoice, ExploreView, NeedChoice, URL/JSON codec, chartShape
│   ├── explore_result.dart            # ExploreResult, ExploreRow, RowKey
│   ├── measure_detail.dart            # kMeasureDetail, cellTarget, rowTarget
│   ├── ready_reports.dart             # ReadyReport, ReportGroup, kReadyReports, listed, matches
│   ├── export_job.dart                # + ExportSource (sealed), query filename
│   ├── dashboard_figures.dart         # KpiFigure + drill
│   └── repositories/analytics_repository.dart   # + catalog, query, createExport
├── data/
│   ├── analytics_mapper.dart          # + mapExploreCatalog, mapExploreResult, KPI drill
│   ├── analytics_repository_impl.dart
│   └── explore_definition_store.dart
└── presentation/
    ├── analytics_paths.dart           # + analyticsReportsPath, analyticsExplorePath
    ├── analytics_labels.dart          # + measureLabel, dimensionLabel, grainLabel
    ├── explore/
    │   ├── explore_screen.dart
    │   ├── explore_providers.dart     # catalog, result, definition-from-route
    │   ├── explore_definition_panel.dart
    │   ├── explore_filter_section.dart  # per-dimension pickers → chips
    │   ├── explore_result_view.dart     # tabs, scope line, notes, states
    │   ├── explore_chart.dart           # shape → core chart
    │   └── explore_table.dart           # columns, Otros/Total, cell taps, paging
    ├── reports/
    │   ├── reports_screen.dart
    │   └── report_choice_dialog.dart
    ├── dashboard/family_section.dart  # KPI onTap
    ├── detail/detail_filter_sheet.dart  # + period section when no alert
    └── export/{export_dialog,export_tracker}.dart  # ExportSource

lib/core/widgets/data_table_view.dart    # + rowTappable
lib/core/errors/localize_problem.dart
lib/app/router/app_router.dart, lib/core/navigation/nav_destinations.dart
lib/l10n/app_es.arb, app_en.arb
specs/058-localized-api-errors/contracts/code-scope.tsv

test/unit/features/analytics/      # catalog mapper, definition codec/store/invariants, result mapper, measure detail, ready reports, labels coverage, family pairs, export source, KPI drill
test/widget/features/analytics/    # explore states/panel/table/notes/compact/large text, reports listing/search/dialog, detail period, tablero tile tap, export dialog source
test/widget/core/widgets/data_table_view_test.dart
test/golden/analytics_explore_golden_test.dart
test/unit/core/navigation, test/unit/app/router, test/unit/core/errors/catalog_coverage_test.dart
test/integration/explore_live_test.dart
integration_test/explore_quickstart_test.dart
```

**Structure Decision**: both screens stay inside the `analytics` feature, because they share its repository, labels, formatting, drill-down and export. Branches 47 and 48 are appended after 085's 46.

## Phase 0 and Phase 1 outputs

- [research.md](research.md): decisions R1–R19 cover:
  - routes and gates;
  - the definition and its address and memory;
  - the catalog and labels;
  - the chart rule;
  - the table, the drill map, ready reports and the drill-down period;
  - filters;
  - comparison, VAT and stock;
  - the commissions grain;
  - loading, export, the KPI link, error codes, layout and tests.
- [data-model.md](data-model.md)
- [contracts/ui-contract.md](contracts/ui-contract.md), [contracts/repository.md](contracts/repository.md), [contracts/error-messages.md](contracts/error-messages.md)
- [quickstart.md](quickstart.md)

## Spec changes made by planning

| Spec item | Change | Why |
|---|---|---|
| FR-009 | "the chart the server suggests" becomes "a chart chosen by the definition's shape" | The query response has no chart hint (R6) |
| SC-005, US3 independent test | Limited to measures whose documents sum to them; the test uses Ventas brutas | Net sales, cost and margin are derived (R8) |
| FR-018 / US2 | Document-list reports may ask their choice in a dialog, and the drill-down gains a period control when it isn't an alert's | Otherwise those lists would be stuck on the current month (R9, R10) |

## Known gaps (recorded, not built)

- **Commission agents**: a commission agent with no privileges gets the COMMISSIONS family from the server, but won't see the menu entries (R2). This goes to spec 6.
- **Brand and model filters**: they can only be grouped, not filtered (clarification Q1; the server has no value list).

Found during implementation:

- **The date grain is ignored by the server** (T034): month, week and day all return daily rows, while `definition.grain` echoes the grain asked for. Until mbe-api fixes it, "Resumen de ventas por mes" and any month or week grouping show days. The UI sends the grain correctly.
- **An unknown key fails the whole response**: the generated client throws on a measure, dimension or grain key it doesn't know, so the catalog (or Tablero) fails instead of skipping the key. The mapper can only skip an unknown family. Regenerating the client fixes it for each new key.
- **Comparison dates are worked out on the client** (T017): the response doesn't carry the comparison period, so the scope line computes it the way mbe-api's `comparison_period` does. These are dates, not figures.
- **Before-history text only for inventory** (T017): the app has no history-start date for receivables.
- **The phone sheet applies on close** (T032): closing the definition sheet with X or the barrier applies the draft too, because the shared `showCatalogFilterSheet` can't tell Aplicar from a close.
- **The URL key is `vista`, not `view`**: `ListQuery.fromUri` reserves `view` (R3 updated).
- **An address filter on a dimension the user can't see is dropped with no note**: the spec asks for notes only on measures and dimensions.
- **The paginator's count includes the Total row** (T016): each page carries Total, so "x–y de N" counts it.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|---|---|---|
| Cross-feature imports analytics → accounts, catalog, sales, purchases (085's set) plus the customer, employee and supplier pickers and the labels provider | Filters reuse the shipped pickers (clarification Q1); rows and reports open existing document screens | New picker copies would duplicate list and search logic. Moving the pickers to `core/` touches shipped 083/084 screens for no behaviour change |
| A client-side measure → documents map | The server has none in code (R8); drill-downs need a kind | Asking mbe-api to add a kind to each row's drill would block this spec. If the server adds one later, the map becomes its fallback |
| Client-side paging of a received query result | The query endpoint has no paging, and without top N the rows can be thousands (§VI) | Forcing a top N would break reports like "Resumen de ventas por día" over a long period, which need every row |
