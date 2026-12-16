# Contract: UI (085)

The layout follows [../wireframes.md](../wireframes.md), as amended by the clarifications, and the analytics canvas (artboards Main, Detail and Export). This file fixes the routes, structure, keys and changed shared code.

## Routes and navigation

| Item | Value |
|---|---|
| Nav group | `NavGroup(id: 'analytics', label: navAnalyticsGroup)`, between `finance` and `system` |
| Nav destination | id `analytics-dashboard`, "Tablero", `Icons.insights_outlined` / `Icons.insights`, gate `AnyPrivilegeGate(kTileFamilyReadPairs)` (research R3). The group drops when it's not visible, by `_filterTree`'s existing rule |
| Branch | `NavBranch.analyticsDashboard = 46`, appended last in `StatefulShellRoute` |
| Tablero | `/analytics` (`analyticsPath`) → `AnalyticsDashboardScreen(query: ListQuery.fromUri(state.uri))`. With no query, it redirects once to the remembered choice's URL (research R5) |
| Drill-down | `/analytics/detail` (`analyticsDetailPath`), a top-level `GoRoute`, opened with `context.push` → `AnalyticsDetailScreen(query: DetailQuery.fromUri(state.uri))`. An unparseable query shows the not-found state |
| Route gate | a `_routeGate` clause on `startsWith(analyticsPath)` → `AnyPrivilegeGate(kTileFamilyReadPairs)` |

## Screen: Tablero (`AnalyticsDashboardScreen`)

**App bar**: the title "Tablero" and a reload `IconButton` (`analytics_reload`).

**Body**, from top to bottom (a `CustomScrollView`):

1. **Filter row**: `CatalogFilterBar(filters: [AnalyticsPeriodChips, AnalyticsFiltersButton])`.
   - Chips are keyed `analytics_period_<preset>` and `analytics_period_custom`. "Personalizado" opens `showDateRangePicker`. An invalid range shows `analyticsPeriodEndBeforeStart` / `analyticsPeriodTooLong` in a `SnackBar`, and the choice is not changed.
   - The filters button (`analytics_filters`) is badged with the count of non-default comparison or branch choices. Its panel (`showCatalogFilterSheet`) holds Comparar con (two `ChoiceChip`s) and Sucursal.
   - Sucursal is the facility picker for wide scope and `AppliedFilterField` read-only for scoped users.
2. **Scope line** (`analytics_scope_line`): `analyticsScopeLine`, in body face.
3. **Alertas** (`analytics_alerts`): a `KpiTileRow` of alert tiles keyed `analytics_alert_<key>[_<facility>]`, or `analyticsNoAlerts`. A tile with `detail` whose documents the user may read (`canOpenDetail`, research R13) pushes the drill-down URL built from it plus `alert=<key>`; any other alert tile has no `onTap` and no chevron.
4. **One section per held family**, keyed `analytics_section_<family>`:
   - a heading;
   - `KpiTileRow` of KPI tiles keyed `analytics_kpi_<key>`, not tappable (FR-015);
   - chart cards keyed `analytics_series_<key>`, laid out by `ResponsiveFormGrid`-style columns: 2 at expanded and up, 1 below;
   - loading: a per-section progress placeholder;
   - error: `ErrorBanner` with `analyticsSectionFailed` and retry (`analytics_section_retry_<family>`);
   - a family that answers with no KPIs and no series gets no section (its alerts still appear under Alertas); Cuentas por pagar never has one.
5. **No data** (`analytics_no_data`): shown when every held family answered empty.

**Other states**:
- **No facility** (scoped user without one): 083's no-facility message, and no requests.
- **No access** by direct link: the router gate redirects.

## Screen: Drill-down (`AnalyticsDetailScreen`)

**App bar**:
- `RecordBackButton`.
- The title is the alert's label from `alert`. Without `alert`, it is the kind's label.
- The Export action is `analytics_export`, a `FilledButton.tonalIcon` at expanded and up and an `IconButton` in compact. It is disabled while loading or when `total` is 0.

**Body**:
1. **Filter row**: `CatalogFilterBar(filters: [AnalyticsDetailFiltersButton])`. Its panel holds only "Ordenar por" (research R12), and there is no search.
2. **Scope line**: `analyticsDetailScope`, or `analyticsDetailAsOf` for flag `overdue`.
3. **Sums row**: `KpiTileRow`, keyed `analytics_detail_sum_<key>`.
4. **Table**: `DataTableView` with the columns per kind (research R13); rows are keyed `analytics_detail_row_<id>`, and `frozenColumns: 1`.
5. **Pagination**: `CatalogPagination`, 20 per page.

States come from `CatalogListStateView`, with `analyticsDetailEmpty` for an empty list.

## Dialog: Exportar (`showAnalyticsExportDialog`, `ResponsiveDialog`)

The states follow wireframes "Dialog: Exportar":
- **choose**: format chips `analytics_export_format_<f>`, the PDF limit note `analytics_export_pdf_limit`, and the confirm button `analytics_export_confirm`;
- **preparing**: `analytics_export_preparing`;
- **ready**: `analytics_export_ready`, with `analytics_export_download`;
- **failed / expired**: `analytics_export_failed`, with `analytics_export_again`.

**Behaviour**:
- **Dialog state**: the dialog watches `exportTrackerProvider` for its job, so closing and reopening it from the same drill-down shows the current state.
- **Ready at once**: a job that comes back ready from the create call downloads immediately and closes the dialog with the existing "saved" `SnackBar` pattern.

## Global notice

`exportTrackerProvider` shows a `SnackBar` through `appMessengerKeyProvider`:
- `analyticsExportNoticeReady(title)` with the action `analyticsExportDownload`, for 10 s;
- `analyticsExportNoticeFailed(title)`.

A notice is shown only when no export dialog for that job is open (FR-025a).

## Changed shared code

| File | Change | Existing callers |
|---|---|---|
| `lib/core/widgets/kpi_tiles.dart` | `KpiTile` gains optional `change` (`KpiChange`), `sparkline` (`Widget?`) and `onTap` (`VoidCallback?`); the card becomes an `InkWell` with a chevron when `onTap` is set | Unchanged: they pass none, and their goldens don't move |
| `lib/core/widgets/charts/` (new) | `AnalyticsLineChart`, `AnalyticsBarChart`, `AnalyticsDonutChart`, `HeatmapChart`, `KpiSparkline` — data-in widgets, themed from `ColorScheme` and spacing tokens, `animate` flag | — |
| `lib/core/files/file_saver_impl.dart` | web branch via a conditional import (`file_saver_web.dart`: Blob + anchor), MIME by extension | 066's XML download starts working on web |
| `lib/core/notifications/app_messenger.dart` (new) | `appMessengerKeyProvider` | — |
| `lib/app/app.dart` | `MaterialApp.router(scaffoldMessengerKey: ref.watch(appMessengerKeyProvider))` | Screens' `ScaffoldMessenger.of(context)` is unaffected |
| `lib/core/navigation/nav_destinations.dart` | `NavBranch.analyticsDashboard = 46`, the `analytics` group | — |
| `lib/app/router/app_router.dart` | branch 46, the detail route, a `_routeGate` clause | — |
| `lib/core/errors/localize_problem.dart` | six codes (contracts/error-messages.md) | — |
| `lib/core/formatting/app_formatters.dart` | `DisplayFormatters.percentPoints(String? fraction)`: `percent`'s scaling and decimals, unsigned, no `%` (research R10) | — |
| `pubspec.yaml` | + `fl_chart: ^1.3.2`, + `web` (already locked; made direct) | — |
