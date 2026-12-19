# Implementation Plan: Commissions analytics

**Branch**: `090-commissions-analytics` | **Date**: 2026-12-19 | **Spec**: [spec.md](spec.md)

**Input**: the feature specification in `specs/090-commissions-analytics/spec.md`. It closes mictlanix/mbe-roadmap#101 and is part of mictlanix/mbe-ui#238.

## Summary

Spec 078's Comisiones del mes gains the analytics: Provisional, a KPI row, "Agrupar por", a 6-month chart, drill-down and Exportar…. Commission agents without 112 get Mis comisiones, built on the analytics alone. The drill-down gains the `commission_lines` kind, Explorar's commission cells open it, Descargas CSV gains a Comisiones file and Reportes a Comisiones group.

- **Comisiones del mes** (`/commissions/:year/:month`):
  - **Provisional:** a chip in the strip when spec 078's month is open (reopened included).
  - **KPI row:** Comisión, Base, Partidas from one analytics query (research R4), with a "Solo agentes de tu sucursal" caption when the server limits a branch user (R5).
  - **Agrupar por:** Agente, Etiqueta, Participación (URL `agrupar`), replacing spec 078's agents table; Agente keeps the scheme column and still chooses the agent (R6).
  - **Últimos 6 meses:** the core bar chart with provisional months faded, and Abrir en Explorar (R7).
  - **Drill-down:** Comisión and each label or participation row open `commission_lines` (R8).
  - **Exportar…:** the month's commission lines (R9).
  - Spec 078's audit line, banner, agent lines and actions stay.
- **Mis comisiones** (`/my-commissions/:year/:month`, new, Finanzas): for commission agents without 112; the same analytics section with no agent choice, audit line or actions (R10).
- **Session:** `User.readsOwnCommissionsOnly`, set at sign-in from the catalog (R2), and `CommissionAgentGate` (R3).
- **Drill-down** (085): `commission_lines` columns, read check and title; its route opens to every measure family and to agents (R3).
- **Explorar** (086): three commission measures open the drill-down.
- **Descargas CSV** (089): a Comisiones card (112).
- **Reportes:** a Comisiones group, four entries (R11).

**The probe changed the plan in three places** (see Spec changes; the branch-scope approach of R5 was confirmed by the user, 2026-12-19): the agent flag has to be loaded at sign-in, the drill-down route needs a wider gate, and a branch-scoped holder of 112 sees a narrower scope in the analytics than in spec 078's month.

## Technical Context

**Language/Version**: Dart 3 / Flutter 3.47.7

**Primary Dependencies**: Riverpod 3 (generator), go_router (ShellSafeGoRouter), freezed, the generated `mbe_api_client` (built_value, dio), spec 078's commissions feature, 085's drill-down and export, 086's Explorar and Reportes, 088's `ScreenTarget`, 089's Descargas CSV, the core charts.

**Storage**: none (online-only, §VII).

**Testing**: `flutter test` (unit, widget, golden), `test/integration/*_live_test.dart` against the test API, `integration_test/` on macOS.

**Target Platform**: macOS, web, iOS, Android; back office.

**Project Type**: Flutter app, feature-first.

**Performance Goals**: two analytics queries per month or filter change (summary, series), plus spec 078's month; one catalog call at sign-in, only for non-administrators without 112.

**Constraints**: every figure from the server; rights mean absent; phone width and the largest text size; one vertical scroll per screen.

**Scale/Scope**: one screen extended, one added, one drill-down kind, one CSV file, four Reportes entries, one session flag.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result | How |
|---|---|---|
| **I. Feature-first layers** | Pass | **Commissions:** the analytics repository, providers, the shared analytics section and Mis comisiones live in `lib/features/commissions`; they import analytics' public pieces (drill-down link and path, export dialog), as 088 and 089 did. **Analytics:** the `commission_lines` kind, the measure map, the CSV card and Reportes. **Auth:** the flag in `me()` calls the generated `AnalyticsApi`, not the analytics feature. **Core:** `User`, `AccessControlService`, `NavGate`, the bar chart's `faded`. |
| **II. Riverpod** | Pass | Summary and series providers are autoDispose, keyed by freezed keys; invalidated with spec 078's month after its actions. |
| **III. Contract-driven API** | Pass | Only generated clients; DTOs mapped to freezed entities; existing error codes (R13); server gaps in one mbe-api issue (R12). |
| **IV. Deny-by-default RBAC** | Pass, with one justified gate | Every piece is absent without its right. **Mis comisiones** has no SystemObject: the server opens it to commission agents, a user property, so it gets `CommissionAgentGate`, the same kind of exception as `AdministratorGate`, evaluated from session data loaded at sign-in (R2, R3). See Complexity Tracking. |
| **V. Material 3 / formatting** | Pass | **Components:** `FactStripRow`, `StatusChip`, `KpiTileRow`, `SegmentedButton`, `DataTableView`, `AnalyticsBarChart`, `ErrorBanner`, `InfoBanner`, 085's export pieces. **Formatting:** money via `formattersProvider`, months via `monthName`/`monthYear`, rates via `display.percent`. |
| **VI. List and record surface** | Pass | No app-bar actions; Exportar… and the filters sit in the strip's trailing area; one KPI row; one vertical scroll at every width. |
| **VII. Online-only** | Pass | Nothing cached; the flag lives in the session. |

**Post-design re-check (after Phase 1):** Pass.
- **Additive changes to shared types:** `User` and `AccessControlService` gain `readsOwnCommissionsOnly`; `NavGate` gains `CommissionAgentGate`; `AnyPrivilegeGate` gains `allowOwnCommissions`; `AnalyticsBarChart` gains `faded`; `kMeasureDetail` gains three entries; `CsvFile` gains `comisiones`; `ReportGroup` gains `comisiones`; `NavBranch` gains index 50.
- **Every switch site is updated:** `_isVisible`, the router redirect, `canOpenDetail`, `detail_columns`, the detail titles, `reportGroupTitle`, `CsvFile` switches, the nav tree and `StatefulShellRoute` branches.

## Project Structure

### Documentation (this feature)

```text
specs/090-commissions-analytics/
├── spec.md
├── plan.md              # this file
├── research.md          # R1–R14 (probe, decisions, mbe-api request)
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
lib/core/access/user.dart                                  # + readsOwnCommissionsOnly
lib/core/access/access_control.dart                        # + readsOwnCommissionsOnly
lib/core/navigation/nav_destination.dart                   # + CommissionAgentGate, AnyPrivilegeGate.allowOwnCommissions
lib/core/navigation/nav_destinations.dart                  # NavBranch.myCommissions = 50, Finanzas entry, _isVisible
lib/core/widgets/charts/analytics_bar_chart.dart           # + faded
lib/app/router/app_router.dart                             # branch 50, redirect case, detail-route clause

lib/features/auth/data/auth_repository_impl.dart           # me(): the catalog check
lib/features/auth/…                                        # the AuthRepositoryImpl provider: give it AnalyticsApi from the same Dio

lib/features/commissions/
├── domain/entities/commission_analytics.dart              # GroupBy, keys, summary, rows, series
├── domain/repositories/commission_analytics_repository.dart
├── data/commission_analytics_repository_impl.dart          # POST /analytics/query ×2
└── presentation/
    ├── periods/commission_analytics_providers.dart
    ├── periods/commission_analytics_section.dart           # KPI row, Agrupar por, table, chart
    ├── periods/commission_month_screen.dart                # Provisional, section, Exportar…
    └── mine/my_commissions_screen.dart                     # Mis comisiones

lib/features/analytics/
├── domain/detail_query.dart                               # canOpenDetail(commission_lines)
├── domain/measure_detail.dart                             # three commission measures
├── domain/commission_detail_link.dart                     # query, location, export source
├── domain/csv_download.dart                               # CsvFile.comisiones
├── domain/ready_reports.dart                              # ReportGroup.comisiones, entries
└── presentation/detail/detail_columns.dart (+ titles)     # commission_lines

lib/l10n/app_es.arb, app_en.arb                            # new keys (compact one-line style)

test/unit/core/…, test/unit/features/{auth,commissions,analytics}/…
test/widget/features/commissions/{commission_month_screen,my_commissions_screen,commission_analytics_section}_test.dart
test/widget/features/analytics/{detail (commission_lines), downloads, reports}…
test/golden/commissions_analytics_golden_test.dart
test/integration/commissions_analytics_live_test.dart
integration_test/commissions_analytics_quickstart_test.dart
```

**Structure Decision**: the analytics section belongs to the screens it extends (commissions), as 088's collection figures belonged to accounts and 089's summary to sales. The drill-down kind, CSV card and Reportes entries stay in analytics.

## Phase 0 and Phase 1 outputs

- [research.md](research.md): R1 probe; R2 agents and the session flag; R3 gates; R4 month data; R5 branch scope; R6 Agrupar por; R7 chart; R8 drill-down; R9 export and CSV; R10 Mis comisiones; R11 Reportes; R12 mbe-api request; R13 errors; R14 accounts and data.
- [data-model.md](data-model.md): the session flag and gates, the summary and series entities, the analytics additions, routes.
- [contracts/ui-contract.md](contracts/ui-contract.md): the month screen, Mis comisiones, the drill-down, Explorar, Descargas, Reportes, strings.
- [contracts/repository.md](contracts/repository.md): the commissions analytics repository, `me()`, fakes.
- [quickstart.md](quickstart.md): accounts, the server's figures, automated runs, manual walkthrough.

## Spec changes made by planning

1. **Mis comisiones sits in Finanzas**, where Comisiones actually is; the canvas breadcrumb and the clarification said Operación. The clarified intent (the same group as Comisiones) holds.
2. **Agrupar por: Agente is not offered while an agent is chosen** (one row says nothing); the default is then Etiqueta (R6).
3. **A branch-scoped holder of 112 sees their branch's agents** in the KPI row, grouping and chart, with a caption, while spec 078's agent lines and prompts keep the whole month (R5). Recorded as an edge case; the inconsistency goes to mbe-api (R12).
4. **Mis comisiones' Provisional comes from the analytics series**; a month without lines shows no badge (R10).
5. **The drill-down route opens to every measure family and to agents** (R3), so Explorar's commission cells and Mis comisiones can reach it.

## Known gaps (recorded, not built)

- The sign-in makes one catalog call for non-administrators without 112, until `UserResponse` carries the agent flag (R12).
- Agent names in the commission drill-down come from the employee lookup, until the detail carries them (R12).

## Complexity Tracking

| Violation | Why needed | Simpler alternative rejected because |
|---|---|---|
| §IV: a route gated by `CommissionAgentGate`, not `can(SystemObject, Read)` | The server opens an agent's own commissions to a user property (being a commission agent), with no SystemObject (spec 038 R11). | A 112 gate would shut out the users Story 6 is for; leaving the route ungated breaks deny-by-default. The gate reads session data loaded at sign-in, as `AdministratorGate` does. |
