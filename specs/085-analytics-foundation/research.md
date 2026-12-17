# Research: Analytics Foundation (085)

Sources: mbe-api `specs/037-business-analytics/contracts/api.md` (as amended by mbe-api#364), `specs/038-analytics-operations/contracts/api.md`, and the server code at mbe-api 3e8d2e7 (`app/services/analytics/{catalog,engine,dashboard,detail,exports}.py`, `app/api/v1/endpoints/analytics.py`). The generated client was regenerated on 2026-12-15 (6eaab20e) and matches the server: `families`, the `stock` detail kind and the job-returning `createExport…` are all present.

## R1. Feature folder

**Decision**: a new feature `lib/features/analytics/` with `domain/`, `data/` and `presentation/{dashboard,detail,export}/`. Shared chart widgets go to `lib/core/widgets/charts/` (R8), because the next specs (Explorar, report extensions on Existencias, CxC, Comisiones) draw the same charts.

**Rationale**: analytics is its own business module (§I) whose later specs all build on this one's repository and models.

**Alternatives considered**: putting Tablero in `home/`. Rejected: `home/` is presentation-only and analytics brings a repository, polling and a route tree of its own.

## R2. Navigation and routes

**Decision**:
- **Group**: `NavGroup(id: 'analytics', label: l10n.navAnalyticsGroup)` between Finanzas and Sistema, with one destination `analytics-dashboard` ("Tablero", `Icons.insights_outlined`).
- **Branch**: `NavBranch.analyticsDashboard = 46`, appended after 084's 45.
- **Routes** (in `analytics_paths.dart`):
  - `/analytics` is the shell tab (Tablero).
  - `/analytics/detail` is a top-level `GoRoute` outside the shell, opened with `push`, as account and record screens are.
- **Gate**: an `AnyPrivilegeGate` over every READ pair that opens a tile family (R3), used both by the destination and by a `_routeGate` clause on the `/analytics` prefix. Administrators pass, as with every gate.

**Rationale**: this is the placement the user chose in mbe-ui#458; between Finanzas and Sistema keeps operational groups first. Commissions, purchases, bulk and cost alone open the server's analytics routes but give no tiles, so they don't open Tablero.

**Alternatives considered**: putting Análisis first in the menu. Rejected for now, because it would move every user's muscle memory; revisit when Reportes and Explorar join the group.

## R3. Which families the user holds (clarification Q2)

**Decision**: mirror the server's `FAMILY_PRIVILEGES` (`catalog.py:74-108`) as a const map in `domain/analytics_family.dart`, and compute the user's tile families from `AccessControlService.can(object, AccessRight.read)`. Administrators hold every family.

| Family | Section | SystemObjects (any one, READ) |
|---|---|---|
| sales | Ventas | 34, 35, 36, 40, 41, 47, 51, 52, 53, 55, 61, 62, 63 |
| payments | Cobranza | 33, 109 |
| inventory | Inventario | 67, 32, 99 |
| receivables | Cuentas por cobrar | 18, 46 |
| payables | Cuentas por pagar | 19 |
| fiscal | Fiscal | 23, 48 |
| cost (not a section) | — | 37, 38, 39 |

Every SystemObject listed already exists in `lib/core/access/system_object.dart`.

- **Requests**: Tablero requests only the held tile families, one call each, in parallel.
- **Cost**: `cost` is computed the same way. It decides whether cost columns may appear (R13), but the app never *adds* a cost figure because of it; it only shows what the server sent.
- **Sections hold only KPIs and series**: a family's alerts always go to the alerts area, so a held family whose answer has no KPIs and no series gets no section once it answers, even when it sent alerts (FR-009). Server facts (mbe-api `dashboard.py`):
  - **payables** never sends a KPI or a series, only `payables_overdue`, and only once the cutoff is set. Cuentas por pagar therefore never has a section; it contributes that one alert.
  - **inventory** sends `stock_value` and `stock_value_by_facility` only with cost (`if inventory and cost`), and its stock alerts without it. Without cost, Inventario has no section, only alerts.
  - **inventory before 2025-02-07** sends nothing.

  The "no data" state is shown when every held family sent no KPIs, series or alerts.

**Rationale**: the user chose this in clarification so the layout is stable from the first frame. It is how the app already mirrors server rights (§IV), and the server still enforces them.

**Alternatives considered**: requesting all six families blindly, or one unfiltered call first. Both were rejected in clarification Q2.

**Risk**: if the server's map changes, a section can go missing (when the app thinks the user lacks a family) or appear empty and then vanish (when the app thinks they hold it). A unit test pins the map to the server's (data-model §Families), and the live test compares it with what an admin and a limited account actually get.

## R4. Loading each family on its own

**Decision**: an autoDispose family provider `familyDashboardProvider((DashboardChoice, Family))` calls `readDashboardApiV1AnalyticsDashboardGet(start, end, facility, comparison, families: [family])`. The screen watches one provider per held family, and each section renders its own `AsyncValue`.

- **Alerts**: alerts are collected from every loaded family into one area. They are ordered by family order (Ventas → Fiscal), then by the server's order, never by arrival.
- **Scope line**: the comparison dates and `as_of` come from the first family that answers. Every family answers for the same definition, so they agree.
- **Reload**: invalidates every family provider. Retry on a failed section invalidates only that family's provider.
- **No `If-None-Match`**: the server's 3-minute cache already serves repeats. With Dio's default `validateStatus`, a 304 would surface as an exception, which isn't worth handling for this.

**Rationale**: the API's `families` parameter exists for exactly this (038 R18), and "the union of one request per family is the whole dashboard, tile for tile".

## R5. Dashboard choice: model, URL and memory

**Decision**:
- **Model**: `DashboardChoice` (freezed) holds `period` (a `PeriodPreset`, or custom with `start`/`end`), `comparison` (`previousPeriod` | `samePeriodLastYear`) and `facilityId` (`int?`, where null means every facility the user may see).
- **URL**: the URL carries the choice as `period=este-mes|hoy|semana|mes-pasado|año` or `period=custom&from=YYYY-MM-DD&to=YYYY-MM-DD`, plus `vs=ly` and `facility=12`. Defaults are omitted, as `ListQuery` does. The URL is the source of truth while on the screen, so reload and back work.
- **Memory**: every change is written to `SharedPreferences` under `analytics.dashboard.<userId>` as JSON (FR-006). Opening `/analytics` with no query restores the remembered choice by redirecting to its URL once. A custom range is remembered as dates; a preset as the preset, so it resolves against today.
- **Resolving a preset**, against `analyticsTodayProvider` (the device's local date, which spec 043 treats as business time; overridden in tests, never `DateTime.now()` at the call site):

  | Preset | Start | End |
  |---|---|---|
  | Hoy | today | today |
  | Esta semana | Monday of this week | today |
  | Este mes | 1st of this month | today |
  | Mes pasado | 1st of last month | last day of last month |
  | Este año | Jan 1 | today |
- **Validation**: a custom range with its end before its start, or longer than 5×365+1 days (the server's `MAX_DAYS`), is refused before any request (FR-007).

**Rationale**: device-local preferences already live in `SharedPreferences` (spec 027), but their keys are global. Here the user chose *per-user* memory, so the key carries `user.userId`, and a sign-in as someone else reads their own key (story 2 scenario 7). This is the first per-user key in the app.

**Alternatives considered**: remembering in memory only (lost on restart), or server-side settings (no API, and it would turn a display preference into an operational one, against §V).

## R6. Branch scope

**Decision**: reuse `accountsScopeProvider` (`lib/features/accounts/presentation/receivables/accounts_scope.dart`):
- **Wide** (administrator or SystemObject 101 READ): the branch picker in the filter panel, with "Todas" as the default.
- **Scoped**: always the user's own facility, sent explicitly, and the picker shows it read-only.
- **No facility**: the screen shows 083's no-facility message and requests nothing.
- **Refused facility**: a remembered facility the server refuses (`facility.other_facility`) is dropped, the request is retried once without it, and the choice is rewritten (story 2 scenario 5), as 083's controller does with `facilityRefused`.

**Rationale**: the rule is the same server rule (`resolve_scope`). 083 already built and tested it.

**Cross-feature import**: analytics → accounts (`accountsScopeProvider`, `AccountsScope`). It is recorded in Complexity Tracking. Moving it to `core/access/` is the clean fix, but it would touch 083/084's shipped code for no behaviour change.

## R7. Inline period chips (clarification Q1)

**Decision**: the filter row is `CatalogFilterBar(filters: [AnalyticsPeriodChips(...), AnalyticsFiltersButton(...)])`.
- **Period chips**: `ChoiceChip`s for the five presets plus "Personalizado", which opens `showDateRangePicker` with the same bounds `DateRangeFilterChip` uses.
- **Filters button**: badged, opening `showCatalogFilterSheet` with comparison and branch.
- **Compact tier**: the chips scroll horizontally in their own row.

**Rationale**: this was chosen in clarification Q1. It is an exception to §VI's "facet controls MUST NOT be placed inline in the filter row", recorded in Complexity Tracking: the period is the one choice changed on almost every visit, and Tablero is a dashboard, not a list.

## R8. Charts: fl_chart plus a painted heatmap

**Decision**: add `fl_chart: ^1.3.2` (MIT), and wrap it in `lib/core/widgets/charts/`:
- `AnalyticsLineChart`: up to two measures, plus a dashed comparison line for the first (`LineChartBarData.dashArray`).
- `AnalyticsBarChart`: horizontal and ranked, with an "Otros" bar from `others` (`rotationQuarterTurns`).
- `AnalyticsDonutChart`: `PieChart` with `centerSpaceRadius`, sliced by `share`.
- `KpiSparkline`: a `LineChart` with axes, grid and touch off.
- `HeatmapChart`: a `CustomPainter` over 7×24 `RRect`s, colour lerped from `surfaceContainerHighest` to `primary`, with labels as `Text` and a hover/long-press tooltip. fl_chart has no heatmap.

All colours come from `ColorScheme`, and sizes from the spacing tokens. **No chart formats text.** Axis labels, x-axis dates and tooltip text are callbacks supplied by the caller (`String Function(double)` / `String Function(int index)`), which `series_chart_card.dart` builds with `formattersProvider` and T014's helpers, so `core/widgets/charts/` never touches `intl` (§V's formatting guard). Every chart takes `animate: false` in tests (`duration: Duration.zero`) so goldens are deterministic. Tooltips appear on hover or long-press; tapping a bar does nothing in 085, since bars' `drill` is Explorar's (wireframes Q4).

**Rationale**: fl_chart is MIT, adds one transitive package (`equatable`), very active, all platforms including web, plain `Color` parameters (so tokens pass straight through), and deterministic rendering.

**Alternatives considered**:
- **syncfusion_flutter_charts**: rejected. Its community licence binds every company that deploys this open-source ERP, and it has no heatmap either.
- **graphic**: slower-moving, and a grammar-of-graphics model just for the heatmap.
- **community_charts_flutter**: stale, last release in May 2024.
- **All CustomPaint**: rejected; it would mean hand-building axes, tooltips and hit testing for four chart kinds.

## R9. KPI tiles and alert cards

**Decision**: extend the shared `KpiTile` (`lib/core/widgets/kpi_tiles.dart`) with three optional, additive fields:
- `change`: a `KpiChange(text, direction: up | down | flat)`, drawn under the value with ▲/▼ and the tone (tertiary for up, error for down, neutral for flat; direction only, never "good" or "bad").
- `sparkline`: a `Widget?` slot under the change.
- `onTap`: a `VoidCallback?` that makes the card an `InkWell` with a trailing chevron.

**KPI tiles**: the KPI's own icon (per-key map, with a generic fallback), the formatted value, the label, the change, and a `KpiSparkline`.

**Alert cards**: a `KpiTile` with `alert` set (the error tone), value `count · amount`, and the label (plus the branch for `refund_rate`). `onTap` is set when `detail != null`. Rows use `KpiTileRow(fillRow: false)`, which wraps.

**Rationale**: one tile look across Home, CxC, CxP, Kardex and Tablero (wireframes Q2/Q3). Existing callers pass none of the new fields, so their goldens don't change.

**Alternatives considered**: separate `AnalyticsKpiCard` and `AlertCard` widgets in the feature. Rejected: a second tile style beside the shared one, which §V forbids when a shared one exists.

## R10. Labels and units

- **Labels**: the server's catalog labels are English ("Gross sales"), so the app keeps its own Spanish labels for every KPI, series and alert key it knows, in `analytics_labels.dart` (a switch to l10n). An unknown key shows the key itself, so a new server tile appears without an app release (spec Assumptions).
- **Units**: the measure unit (`money`, `count`, `quantity`, `ratio`, `days`) comes from `/analytics/catalog`, read once per session (keepAlive, keyed by session).
  - A series value is formatted by its measure's unit.
  - A KPI is formatted by the unit of the measure with the same key. Three KPI keys that aren't measures have a fixed unit: `collected_today` is money, `stock_value` is money, and `dso` is days.
- **Formatting by unit**, all through `formattersProvider` (§V):
  - money: `currency(String)`.
  - ratio: `percent(String fraction)`.
  - count: `count(...)` of the value read with `Decimal.tryParse` and truncated to `int`, so `"1482.0000"` works; an unreadable value shows the placeholder.
  - quantity: `quantity`.
  - days: `quantity` plus " días".
  - null: `emptyValuePlaceholder`.
- **Change**:
  - For money, count, quantity and days: `change_pct` formatted as a percentage, e.g. "▲ 8.20 %".
  - For ratio KPIs: `change` (a difference of fractions) formatted as percentage points, e.g. "▼ 1.10 pts", so "margin went from 26.4 % to 25.3 %" never reads as "−4.2 %". The formatting surface gains `DisplayFormatters.percentPoints(String? fraction)`: the same scaling and decimals as `percent`, without the `%` sign, and the unsigned magnitude (the arrow carries the sign). `analyticsChangePoints(value)` adds "pts". Scaling inside the formatter is formatting, as `percent` already does; the app never derives a figure.
  - When `comparison` is null: no change line (FR-010).
  - The direction is the sign of the string as received; the app compares nothing itself (FR-012).

**Rationale**: FR-012 and FR-013 say every figure is the server's, formatted, never recomputed. Units from the catalog keep the formatting right for keys added later.

## R11. Drill-down route and URL (wireframes Q11)

**Decision**: `/analytics/detail` carries the detail definition in its query:

| Param | Holds | Notes |
|---|---|---|
| `alert` | key, e.g. `overdue_credit_orders` | used for the title |
| `kind` | the detail kind | |
| `flag` | the detail flag | |
| `from`, `to` | the period | |
| `facility` | the facility | |
| `vat` | `excluded` / `included` | |
| `f` | `dimension:value` | repeats, for `filters` |
| `sort` | `-date` / `date` / `-amount` / `amount` / `-document` / `document` | default `-date` |
| `page` | the page number | 1-based |

Parsing never throws: an unknown kind or flag sends the screen to its "not found" state. An `AnalyticsDetailRequest` is built from it, with `limit` 20 and `skip` = page × 20.

**Rationale**: the app's URL-reflected pattern (`ListQuery`), so reload, back and a copied link work.

## R12. Drill-down sort (wireframes Q7)

**Decision**: sort goes in the drill-down's filter panel, as a single "Ordenar por" select, behind the shared badged filters button (date, amount, document; each ascending or descending). This is 083/084's server-sort pattern. Table headers don't sort.

**Rationale**: `DataTableView` sorts only unpaginated rows on the client. Receivables and payables already put server sort in the filter panel. Adding a server-sort mode to the shared table would change a core widget used by about 40 screens for one screen's need.

**Alternatives considered**: a server-sort mode on `DataTableView` headers. Deferred; Explorar may want it, and it can be added then with more than one consumer.

## R13. Drill-down columns and row targets

**Columns per kind** (`DataTableColumn`s; ID and date columns are mono and leading):

| Kind | Columns |
|---|---|
| orders | Folio, Fecha, Sucursal, Cliente, Vendedor, Importe ("Saldo" with flag `overdue`) |
| lines | Folio, Fecha, Producto (code + name), Cantidad, Importe, Costo, Margen |
| refunds | Folio, Fecha, Sucursal, Cliente, Cantidad, Importe |
| stock | Producto (code + name), Almacén, Existencia, Punto de reorden, Sugerido, Último movimiento, Valor |

- Costo and Margen appear only when the response's `sums` contains `cost`/`margin`. The generated `AnalyticsDetailItem` can't tell an absent key from a null one, so `sums` (a map whose keys are only present when visible) is the signal.
- Valor appears only when a stock row's `figures.values` contains `value`.
- Stock's figure columns are those the alert needs, read from `figures.values` by key; a missing key shows the placeholder.

**Names**:
- **Sucursal**: the facility name via `facilityDisplayNameProvider`, with the `entityRef` fallback.
- **Almacén**: the warehouse name via `warehouseDisplayNameProvider`, with the `entityRef` fallback.
- **Cliente**: `customer_name`.
- **Vendedor**: `employeeDisplayNameProvider`, with the `entityRef` fallback.

**Row tap** (FR-021):
- **orders and lines**: `orderLinkTargetProvider(document_id)`, which picks between `/sales/orders/:id` and `/sales/pos/:id` and returns null without rights.
- **refunds**: `/sales/refunds/:id` if the user may read CustomerRefunds (22).
- **stock**: no target.

Rows without a target get no `onRowTap`.

**Alert tap** (FR-017, §IV): for non-admins the server's detail route also needs READ on the document behind each kind (`KIND_PRIVILEGE`, mbe-api `detail.py:90`). An alert is tappable only when the user holds it:

| Detail kind | Needs |
|---|---|
| orders, lines | SalesOrders (7) READ |
| refunds | CustomerRefunds (22) READ |
| stock | nothing beyond the inventory family |

Without it, the alert still shows its count and amount, with no chevron (`canOpenDetail`, data-model). A drill-down URL opened by hand without the right shows the server's `auth.forbidden` text.

**Scope**: only the four kinds the dashboard's alerts use (orders, lines, refunds, stock) are built. credit_notes, payments and the other 038 kinds have no alert, and get their columns when Explorar or the report extensions need them.

**Rationale**: FR-019 asks for "the columns that apply to its kind"; building kinds no screen can reach yet would be speculative (CLAUDE.md §2).

## R14. Exports: request, tracking, notice (clarification Q3)

**Repository** (`AnalyticsRepository`):
- `createDetailExport(request, format)` → `ExportJob`.
- `exportStatus(id)` → `ExportJob`.
- `downloadExport(id)` → bytes.

**`ExportJob`** holds `id`, `format`, `status`, `rowCount`, `expiryTime` and the client-side `title`.

**Tracker**: `exportTrackerProvider` is keepAlive and keyed by session through `sessionKeyProvider`. It holds the user's jobs started this session.
- **Polling**: a job still `pending`/`running` is polled with a `Timer`: every 2 s for 20 s, then every 5 s, stopping at `ready`, `failed`, a 404/410, or 10 minutes. After 10 minutes the server also reads a running job as failed.
- **Sign-out**: a session change clears the tracker and cancels every timer.

**Small exports**: a job that comes back `ready` from the create call downloads at once, then `fileSaverProvider.save` (FR-023, story 4 scenario 1).

**Large exports, when ready**:
- **Dialog open**: the dialog shows its ready state.
- **Dialog closed**: the tracker shows a global `SnackBar` "Archivo listo: «title»" with a "Descargar" action (FR-025a). A failed job shows "No se pudo generar «title»".
- **Downloaded**: the job is marked downloaded, and no later notice repeats.

**Global notice**: `MaterialApp.router` gets a `scaffoldMessengerKey` from a new `appMessengerKeyProvider` (`lib/core/notifications/app_messenger.dart`). There is no app-wide messenger today; every screen uses `ScaffoldMessenger.of(context)`, which still works unchanged.

**File name**: the server names files `42.xlsx`, so the app names them `<alert-label-slug>_<from>_<to>.<ext>`, e.g. `pedidos-a-credito-vencidos_2026-12-01_2026-12-16.xlsx`.

**PDF over 2,000 rows**: the dialog knows the drill-down's `total`, so the PDF choice shows the limit note and disables Exportar before asking (story 4 scenario 3). The server's `analytics.pdf_too_large` is still mapped (R16).

**Rationale**: the user chose app-wide notices in clarification Q3. The app has no polling infrastructure today, and a single keepAlive tracker is the smallest thing that survives navigating away from the drill-down and dies with the session.

## R15. Saving XLSX/CSV, and the web bug it fixes

**Finding**: `FileSaverImpl` (`lib/core/files/file_saver_impl.dart`, spec 066) calls `FilePicker.platform.saveFile` on web. The locked file_picker 8.3.7 does **not** implement `saveFile` on web (`file_picker_web.dart` has no override; the base throws `UnimplementedError`). So 066's "Descargar XML" already fails on web today, uncaught; it was only ever checked on macOS. Spec 066's research R10 assumed it worked.

**Decision**: give `FileSaverImpl` a web branch, behind a conditional import, that downloads through a `Blob` and a temporary `<a download>` using `package:web`. `web` 1.1.2 is already in the lock as a transitive package; it is listed as a direct dependency, adding no new package. The MIME type comes from the extension (xlsx, csv, pdf, xml). Desktop and mobile keep their current path. This fixes the XML download on web as a side effect.

**Alternatives considered**:
- **Bump file_picker to ^10.3.** It adds a web `saveFile`, but it's a two-major-version bump across every `pickFiles` caller; worth its own change.
- **`Printing.sharePdf`.** Rejected: it hard-codes `application/pdf`.
- **share_plus.** A new dependency nothing requires.
- **Opening `download_url` in the browser.** Rejected: it needs the bearer token, which a browser navigation doesn't carry.

## R16. Error codes

The generated `api.ErrorCode` already has every analytics code (prefixed `analyticsPeriod…`). Codes reachable from this spec's screens are added to `localizeProblem` (§III, spec 058), and the full text is in [contracts/error-messages.md](contracts/error-messages.md):

| Code | Where it can come from |
|---|---|
| `analytics.period_invalid` | Defence in depth, since the client validates first |
| `analytics.before_history` | A custom range before stock or receivables history |
| `analytics.period_not_month_end` | Not reachable from the dashboard (DSO simply isn't sent), but mapped for Explorar |
| `analytics.pdf_too_large` | Export |
| `analytics.export_not_ready` | Export |
| `analytics.export_expired` | Export |
| `analytics.export_source_invalid` | Generic; should never happen |

Already mapped: `auth.forbidden`, `facility.other_facility` and `resource.not_found`.

## R17. Generated enums with no unknown fallback

The generated `DetailKind`, `DetailFlag`, `Family` and similar enums are built_value `EnumClass`es that fail deserialization on a value they don't know. KPI, series and alert *keys* are plain strings, so a new tile never breaks Tablero. A new *enum* value in a dashboard response (for example, a new `DetailKind` in an alert's `detail`) would fail that one family's request: the section shows its error, and the rest of Tablero is unaffected (R4). That's acceptable, because the client is regenerated with every mbe-api release. Nothing is added for it.

## R18. Compact tier

- **Filter row**: the inline period chips scroll horizontally in their own row; the filters button goes on the next line.
- **Tiles**: `KpiTileRow` wraps to two per row.
- **Charts**: each chart card spans the full width. The heatmap keeps its 7 rows and scrolls its hour axis inside the card.
- **Drill-down table**: `DataTableView` with `frozenColumns: 1`, which scrolls sideways under its minimum width, as every list does. Truncation at phone width is accepted until the mobile-UX specs.
- **Dialogs**: the export dialog and both filter panels become bottom sheets (`ResponsiveDialog`, `showCatalogFilterSheet`).

Everything is verified by widget tests at 390 × 844 and at the largest text size (FR-026).

## R19. Tests and test accounts

- **Unit**:
  - the family map against the server's table;
  - preset resolution, including week start and year edges;
  - choice URL and prefs round-trips, per user;
  - the detail URL codec;
  - value and change formatting by unit;
  - the dashboard and detail mappers;
  - the export tracker with fake timers: polling cadence, ready and failed notices, sign-out cancels;
  - the localized error codes;
  - nav and router.
- **Widget**:
  - Tablero: populated, a family loading, a family failed, no alerts, no sections, no facility, no cost (no margin tile), and compact;
  - period chips and filter panel;
  - drill-down: states, columns by kind, cost hidden, row targets, sort;
  - export dialog: all states, including the PDF limit;
  - the global notice;
  - the largest text size.
- **Golden**: `KpiTile` with change and sparkline; one golden per chart kind.
- **Live** (`test/integration/analytics_live_test.dart`, read-only):
  - an admin dashboard per family;
  - limited accounts get exactly the families the mirror predicts;
  - one alert's detail `total` and `sums.amount` equal the alert's `count` and `amount`;
  - a small XLSX export comes back `ready` and downloads.
- **Device**: `integration_test/analytics_quickstart_test.dart` (macOS).
- **Accounts**: `tool/seed_test_accounts.py` gains `qa085payments` (ReceivedPayments 33 READ only) and `qa085salesnocost` (SalesByCustomer 34 READ, no 37–39).
