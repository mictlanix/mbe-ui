# Research: Explorar and Reportes

**Spec**: [spec.md](spec.md) | **Date**: 2026-12-16

Sources:
- the mbe-api code at 3e8d2e7: `app/schemas/analytics.py`, `app/services/analytics/{catalog,engine,dashboard,exports}.py`, and `specs/037-business-analytics/contracts/api.md`;
- the generated client in `lib/generated/openapi`;
- spec 085's code in `lib/features/analytics/`.

Server line references are to that commit.

---

## R1. Routes and navigation

**Decision**:
- **Two new shell branches** after Tablero:
  - 47 `analyticsReports`, at `/analytics/reports`;
  - 48 `analyticsExplore`, at `/analytics/explore`.
- **Menu order in the Análisis group**: Tablero, Reportes, Explorar, the same order as the canvas menu.
- **Gate**: both routes use a new `AnyPrivilegeGate(kMeasureFamilyReadPairs)`. Its `_routeGate` clauses go before the `/analytics` prefix clause.
- **Tablero and the drill-down** keep their gate.

**Rationale**:
- The two screens are destinations, not records: the menu opens them, and so do links.
- The detail route stays outside the shell (085).

**Alternatives considered**:
- **Explorar as a pushed route outside the shell.** It would have no menu entry, but the canvas and FR-001 put it in the menu.
- **One branch with tabs.** The canvas draws two destinations.

**Tests to update**: the tests that hard-code 47 branches or "Tablero is the group's only entry":
- `nav_destinations_test.dart:1111-1125` and `:1670-1684`;
- `app_router_test.dart:3130`, `:3254` and `:3436-3458`.

## R2. Who sees Explorar and Reportes (FR-001)

**Decision**:
- **A new const list, `kMeasureFamilyReadPairs`.** It holds the READ pairs of every family that carries measures: sales, payments, inventory, receivables, payables, commissions, fiscal and purchases. The server's list is `MEASURE_FAMILIES`, catalog.py:112.
- **It is built from `kFamilyObjects` plus two new entries:**
  - commissions: `commissionsBySalesPerson` (112);
  - purchases: `purchasesOrders` (20) and `productsBySupplierReport` (75).
- **A test checks** that it equals the list derived from the families map, as 085 did for `kTileFamilyReadPairs`.
- **`AnalyticsFamily` (Tablero's six families) is unchanged.** Commissions and purchases go in a separate `kExploreOnlyFamilyObjects` map, so Tablero doesn't start requesting dashboards for them.
- **Inside the screens, the catalog is the authority (FR-002).** An empty catalog shows the "no measures" state.

**Rationale**: a navigation gate must be synchronous. The privilege mirror is the pattern 085 already ships.

**Known gap**:
- The server also grants COMMISSIONS to a commission agent who holds no privilege (engine.py:110-122). Such a user won't see the menu entries.
- This needs an "is a commission agent" fact the app doesn't have.
- It is recorded for spec 6 (commissions), whose screens will need it anyway.

## R3. The report definition and its address (FR-021, FR-021a)

**Decision**:
- **`ExploreDefinition`**, an immutable domain value with a total URL codec, like `DashboardChoice`.
- **URL keys**:

| Key | Meaning | Default (left out) |
|---|---|---|
| `period`, `from`, `to`, `facility` | as Tablero (085) | `este-mes` |
| `vs` | `ly`, or `none` for no comparison | previous period |
| `m` (repeated) | measure wire key, in order | — |
| `d` (repeated) | dimension wire key, in order | — |
| `g` | grain | `month` (only written when `date` is a dimension) |
| `f` (repeated) | `dimension:value`, as in `DetailQuery` | — |
| `top` | 1–100 | none (all rows) |
| `otros` | `0` hides the "Otros" row | shown |
| `vat` | `1` = included | excluded |
| `sort` | the server's sort string (`-net_sales`) | the server's default |
| `vel`, `dead`, `slow`, `lead`, `cover` | stock options | server defaults |
| `vista` | `tabla`, `calor` | chart and table (not `view`: `ListQuery.fromUri` reserves it) |
| `need` | `customer`, `salesperson` or `customer\|salesperson`: a choice a ready-made report needs | — |

- **Decoding against the catalog** (FR-021, US4 AS2–3):
  - A wire key the generated enums don't know is dropped silently.
  - A known measure missing from the user's catalog is dropped, and the screen shows one note: "Se quitaron N medidas que no puedes ver".
  - A dimension that no remaining measure accepts is dropped the same way.
  - A period outside the history or in the future is clamped, with a note. This uses `DashboardChoice`'s existing validation.
- **Encoding the server request**: the definition converts to an `api.AnalyticsQueryRequest` through `toRequest(today, scope)`. The `facility` rules are Tablero's (`accountsScopeProvider`).

**Remembering the last definition (FR-021a)**:
- `ExploreDefinitionStore` keeps the definition in SharedPreferences under `analytics.explore.<userId>`, the same JSON as the URL keys. It is written on every change and read when the URL carries no `m`.
- With nothing saved, the default is `net_sales` by `date`/`month`, Este mes, previous period.
- When the catalog has no `net_sales`, the default is its first measure.

**Alternatives considered**:
- **Base64 JSON in one parameter.** It's shorter, but people can't read it, and spec 8 will want to diff saved views.
- **Labels in the URL.** Rejected: names come from the server's row labels and from the existing lookups (R11).

## R4. Catalog in the app

**Decision**:
- **A new repository method, `catalog()`**, maps the whole `AnalyticsCatalogResponse` to an `ExploreCatalog`:
  - measures, with key, unit, family, kind, sensitive, vat, additive and allowed dimensions;
  - dimensions, with key and grains.
- **`measureUnits()` reads from it**, through one keepAlive `exploreCatalogProvider` per session. Before, it made its own call.
- **The catalog's `label` and `definition`**:
  - `label` is kept only as the fallback name (FR-004);
  - `definition` (English) is not kept (spec Assumptions).

**Rationale**: one call per session serves Tablero's units, the Explorar panel, Reportes' listing rule and the address decoding.

## R5. Names for measures and dimensions (FR-004)

**Decision**:
- **`measureLabel(l10n, key, fallback)`** maps all 76 `MeasureKey` values to Spanish and English ARB strings (`analyticsMeasure*`).
- **`dimensionLabel(l10n, key, fallback)`** does the same for the 26 `DimensionKey` values (`analyticsDimension*`).
- **The fallback** is the catalog label, then the raw key.
- **A unit test** asserts that every generated enum value has a non-fallback string, so a regenerated client with a new key fails CI, not the screen.
- **Spanish names** follow the legacy reports' vocabulary:
  - Ventas netas, Ventas brutas, Descuentos, Devoluciones, Notas de crédito;
  - Utilidad bruta, Margen %, Costo de ventas, Cobertura de costo;
  - Unidades vendidas, Pedidos, Ticket promedio;
  - and so on.

## R6. The chart (FR-009): no server hint

**Finding**: the query response has no `chart` field. Only the dashboard's series carry one (analytics.py:629).

**Decision**: the app picks the chart from the definition's shape, using 085's shared chart widgets:

| Shape | Chart |
|---|---|
| dimensions = [date] | `AnalyticsLineChart`: every chosen measure with the first measure's unit, plus the comparison series of the first measure |
| exactly one non-date dimension | `AnalyticsBarChart` of the first measure, with the "Otros" bar |
| dimensions = {weekday, hour}, one measure | `HeatmapChart`; the "Mapa de calor" tab is offered only here |
| anything else (no dimension, 2+ dimensions not weekday×hour) | no chart: "Gráfica y tabla" is disabled with the reason, and the view opens on "Solo tabla" |

- **Heatmap values**: weekday arrives as "1"–"7" (Monday first) and hour as "0"–"23" (sql.py:28-39).
- **Spec change**: FR-009's wording "the chart the server suggests" is corrected in spec.md to "a chart chosen by the definition's shape".

**Alternatives considered**:
- **Asking mbe-api for a chart hint on query.** Not needed: the rule is deterministic and cheap.

## R7. The result table (FR-010–FR-014)

**Decision**: `DataTableView<ExploreTableRow>` with:
- **Leading columns**: one per dimension, showing the server's `label`, with the frozen first column at compact width.
- **Per measure**: value; share % when `share` holds the key; comparison and change when a comparison is requested.
- **Last rows**:
  - an "Otros" row when `others` is present and `otros` isn't `0`;
  - a "Total" row from `totals`, which is a full row: it shows share, comparison and change like the others.
  - A figure the server sends as null (for example an uncosted line's cost) shows as an empty cell, never zero.
  - Both are drawn in bold through `cellBuilder` and are never tappable.
- **Paging**: the server returns every row (no paging on query). With no top N, the rows can be thousands, so the table pages them on the client, 50 a page, with `CatalogPagination`. "Total" shows on every page and "Otros" only on the last.
- **Formatting by unit**: through 085's `formatValue`. `change_pct` is formatted as a percentage, and ratio changes as `percentPoints` (085 R10).
- **Cost and margin (FR-014)**: a measure absent from a row's `values` shows as an empty cell. A measure absent from every row and from `totals` gets no column. In practice the catalog never offers it, so this is defence in depth.
- **Sort (FR-011, reworded to "by a chosen measure or dimension")**:
  - It lives in the definition panel, as "Ordenar por", listing each chosen measure and dimension with ascending and descending. The same pattern is used for 083/084/085's server sort.
  - The server accepts only those keys (engine.py:185-195).
  - The table's own `comparator` sorting is not used.

**Shared widget change (additive)**: `DataTableView.rowTappable`, an optional `bool Function(T)`.
- Rows it returns false for get no tap, no hover cursor and no chevron (US3 AS3–4).
- Existing callers are unchanged.

**Alternatives considered**:
- **A server-sort callback on table headers.** It would be a larger shared change than the panel, and inconsistent with the three shipped server-sorted lists.
- **A footer row in `DataTableView`.** The comment at `:61` already rules out fitted footers. The bold last rows are enough.

## R8. Drill-down from a row (FR-015, FR-016)

**Finding**:
- The row's `drill` is the request's filters narrowed to the row's keys (engine.py:1360-1367). It doesn't say which documents.
- The server has no measure → detail-kind map in code. The only mapping is the reconciliation table in api.md (§ "Which detail figure equals which measure").

**Decision**: a client-side `kMeasureDetail` map, measure → (kind, flag?), limited to the kinds 085 builds:

| Measures | Documents | Reconciles with |
|---|---|---|
| gross_sales, discounts, units_sold | `lines` | `sums.amount`, `sums.discount`, `sums.quantity` |
| orders | `orders` (`lines` when a dimension is line-level) | `total` |
| net_sales, costed_net_sales, cost_of_sales, gross_margin, margin_pct, average_ticket | `orders`, or `lines` when a dimension is line-level (product, brand, model, label) | — (derived: net = lines − refunds − credit notes) |
| refunds, units_refunded | `refunds` | `sums.amount`, `sums.quantity` |
| on_hand, available, stock_value, suggested_quantity | `stock` | `sums.quantity`, `sums.value`, `sums.suggested` |
| uncosted_quantity | `stock`, flag `uncosted` | — |
| everything else (payments, receivables, payables, commissions, fiscal, purchases, movements, dead/slow stock) | none | the row or cell isn't tappable |

- **What the drill-down gets** (`DetailQuery`): kind and flag from the map, filters from the row's `drill`, and the definition's resolved period, facility and VAT.
- **Who can open it**: `canOpenDetail`, as 085 (FR-016).
- **Cell versus row tap** (clarification Q3):
  - Each measure cell with a mapping is a tap target.
  - The whole row is tappable when every mapped measure in it resolves to the same (kind, flag).
- **The cost-coverage link** (FR-013): `lines` with flag `without_cost`, over the definition's period, facility and filters.
- **The coverage figure** (FR-013): when a margin measure is chosen without `cost_coverage`, `toRequest` adds `cost_coverage` (if the catalog has it and fewer than 12 measures are chosen) and marks it hidden. The note reads it from `totals.values`. With 12 measures chosen and no coverage, there's no note: the 12-measure limit is the server's.

**Spec change**: the derived measures (Ventas netas, margin, cost) have no single document list whose sum equals them. So:
- SC-005 is narrowed to measures that reconcile (the table's third column);
- the US3 independent test is changed to use Ventas brutas.

## R9. Ready-made reports (FR-017–FR-020)

**Decision**: a const catalog, `kReadyReports`, in `domain/ready_reports.dart`. Each entry has:
- an id;
- a group: ventas, productos or utilidad;
- an l10n title;
- a target, either an `ExploreDefinition` template or a document list. A template normally carries no period, so the default period (Este mes) applies. A template may set one (only "Resumen de ventas por mes" does: Este año), and the user changes it like any other part;
- `needs`, the choice it asks for, if any.

**The entries**:

| Group | Report | Target |
|---|---|---|
| Ventas | Resumen de ventas por día | Explorar: net_sales, orders, average_ticket × date/day |
| Ventas | Resumen de ventas por mes | same × date/month, period Este año |
| Ventas | Ventas por cliente | net_sales, orders × customer, top 25 |
| Ventas | Ventas por vendedor | net_sales, orders × salesperson |
| Ventas | Ventas y devoluciones por vendedor | gross_sales, refunds, net_sales × salesperson |
| Ventas | Pedidos de un cliente o vendedor | document list: orders; needs customer or salesperson |
| Ventas | Partidas vendidas | document list: lines |
| Ventas por producto | Ventas por producto | net_sales, units_sold × product, top 50 |
| Ventas por producto | Ventas por marca / por modelo / por etiqueta | net_sales, units_sold × brand / model / label (three entries) |
| Ventas por producto | Productos por vendedor | net_sales, units_sold × salesperson, product |
| Ventas por producto | Etiquetas / marcas / modelos por vendedor | × salesperson, label / brand / model (three entries) |
| Ventas por producto | Unidades vendidas, devueltas y netas | units_sold, units_refunded, units × product |
| Utilidad y más vendidos | Utilidad por cliente / vendedor / producto | net_sales, cost_of_sales, gross_margin, margin_pct, cost_coverage × customer / salesperson / product |
| Utilidad y más vendidos | Más vendidos de un cliente | net_sales, units_sold × product, top 20, sort -units_sold; needs customer |
| Utilidad y más vendidos | Más vendidos de un vendedor | same; needs salesperson |

**Listing rule (FR-019, clarification Q2)**: a report is listed only when:
- every measure it uses is in the user's catalog (so the profit reports need cost);
- for a report that needs a choice, the user can use its picker: Customers READ for customer; Employees READ or administrator for salesperson (083's rule);
- for a document list, `canOpenDetail(kind)`.

**Opening a report**:
- An Explorar report goes to `/analytics/explore?<definition>&need=…`. While `need` names a dimension with no filter yet, the result area shows the picker in place of the result, and no query is sent (FR-018).
- A document list: "Partidas vendidas" opens `/analytics/detail?kind=lines` for Este mes.
  - "Pedidos de un cliente o vendedor" first opens a small dialog with the customer and salesperson pickers (at least one required), then the orders drill-down with that filter, for Este mes.
- **The drill-down gains a period control** (R10) so these lists aren't stuck on the current month.

**Search (FR-020)**: case- and accent-insensitive substring over the localized titles. The list is bounded (about 22 entries), so there is no pagination (§VI's bounded-list exception).

## R10. Period on the drill-down when it isn't an alert's

**Decision**: when the drill-down's URL has no `alert`, its filter panel gains the same period choice as Tablero: presets and a custom range, with the five-year limit.
- An alert's drill-down keeps its fixed period, as in 085, because the alert defines it.
- Rows opened from Explorar also get the control. The user may widen the period after landing.

**Rationale**:
- Without it, "Partidas vendidas" and "Pedidos de un cliente" would be fixed to the current month.
- It reuses `PeriodChoice` and the shared range picker. Changing the period resets the page to 1.

**Alternatives considered**:
- **Making the two document reports Explorar definitions grouped by date.** That takes an extra tap to reach the documents, and FR-018 names the drill-down.

## R11. Filters (FR-007, clarification Q1)

**Decision**: filters are offered for the dimensions that have an existing picker. `CatalogEntityPicker` is single-select, so each pick adds a value chip (FR-007's "one or more values"). The chips are `AppliedFilterField`s with `onRemove`.

| Dimension | Picker (existing) | Gate |
|---|---|---|
| customer | `CatalogEntityPicker` over `customerRepositoryProvider.list` (083) | Customers READ |
| salesperson | `CatalogEntityPicker` over `employeeRepositoryProvider.list(salesPerson: true)` (083) | Employees READ or admin |
| product | `CatalogEntityPicker<ProductListItem>` (as in commissions/purchases) | Products READ |
| supplier | `CatalogEntityPicker` (084) | Suppliers READ |
| warehouse | `inventoryFilterWarehouseOptions` | as inventory (071) |
| label | `LabelMultiPicker` over `allLabelsProvider` | Labels READ |
| paymentMethod | a dropdown over the `PaymentMethod` enum | none |

- **Grouping only**: brand and model (free text on the server), and every other dimension.
- **Facility is not a filter.** The panel's Sucursal choice already sets the request's `facility`. A facility filter arriving from an address or a row still shows as a removable chip.
- **Where the filter section lives**: the definition panel, listing only the dimensions that apply to the chosen measures (engine.py:179-184 refuses a filter that doesn't apply).

**Names on chips**: they come from where the filter was added.
- A picker or a row supplies its own label.
- A filter decoded from an address uses the existing display-name lookups: facility, employee and warehouse.
- Customer, product, supplier and label use a by-id read, with the `entityRef` fallback while it loads or fails.

**Rationale**: as the clarification says, no new picker screens and no value-lookup endpoint (the server has none, per the research).

## R12. Comparison "none", VAT and stock options (FR-003)

**Comparison**: `ExploreComparison` is `previous`, `lastYear` or `none`, mapped to the request's comparison or null. Tablero's `DashboardComparison` is unchanged.

**VAT**: a two-state control, shown only when a chosen measure has `vat: true`. The request field is the `vat` enum (excluded or included), not a bool.

**Stock options**: shown when a chosen measure's family is inventory. Each field is empty by default, meaning the server's default, and carries the server's bounds:

| Option | Bounds | Server default |
|---|---|---|
| velocity | 30–365 | 90 |
| dead | 90 / 180 / 365 | 180, a dropdown |
| slow cover | 30–730 | 180 |
| lead | 0–120 | — |
| cover | 1–365 | — |

The lead and cover defaults are tenant settings, so their hints say "predeterminado" without a number. A value out of bounds is refused client-side with the bound. `analytics.stock_options_invalid` maps too.

## R13. Commissions grain and balances (edge cases)

**Commissions grain**: the server raises day or week to month (engine.py:1047-1055). The only sign is `definition.grain` in the response. When `response.definition.grain` differs from the requested grain, the result shows the note "Agrupado por mes: las comisiones se calculan por mes". The definition keeps the user's choice.

**Balances**: the server reads each bucket at its end, and totals at the period end. The app shows them as received (FR-010). The scope line's "al <fecha>" uses `as_of`.

## R14. Loading, cancelling and stale results (edge cases)

**Decision**:
- `exploreResultProvider` is an autoDispose family keyed by the resolved request.
- A spinner stands for the result while the new one waits or loads, so old figures never appear under a new definition (mbe-ui#560; it kept the previous result with "Actualizando…" before).
- A newer definition supersedes older ones: only the provider for the current key is watched, and disposing the old family member cancels its request and drops its result. The server caches answers for a minute (endpoint :126), so a quick revert is cheap.
- **Debounce**: 400 ms on typed fields (top N, stock days). Chips, checkboxes and selections apply at once.
- **Request wait** (mbe-ui#560): 600 ms after the panel's last change, so quick clicks send one request. Opening an address, the phone's Aplicar and typed numbers (after their own 400 ms) send at once.

## R15. Export of a query (FR-022)

**Finding**:
- `AnalyticsExportRequest.query` exists (analytics.py:760-770).
- PDF is refused above 2,000 rows (`analytics.pdf_too_large`).
- XLSX and CSV above 10,000 rows run as a background job.
- The file holds the rows, then "(others)", then the totals.
- Query exports have no bulk (113) check.

**Decision**:
- **Generalise 085's export plumbing** with a sealed `ExportSource`: `DetailExportSource(DetailQuery)` or `QueryExportSource(ExploreDefinition resolved request)`.
- **Repository**: `createExport(ExportSource, ExportFormat)` replaces `createDetailExport`, whose callers are migrated.
- **Tracker**: `ExportTracker` keys jobs by `ExportSource`.
- **Dialog**: `showAnalyticsExportDialog` takes an `ExportSource`.
- **PDF**: disabled with the limit text when the result has more than 2,000 rows. The server's code covers the rest.
- **File name**: `exportFileName` gains a query form, `explorar-<fecha>.<ext>`.

## R16. Tablero KPI → Explorar (FR-023, US5)

**Decision**:
- **Keeping the KPI's link**: `KpiFigure` gains `drill`, an `ExploreDefinition?` that `mapKpi` builds from `api.AnalyticsKpi.drill`. That drill holds a single measure, its own start and end, facility, comparison and VAT, and no dimensions (dashboard.py:172-179).
- **Period**: the mapper keeps the drill's own dates. The Tablero section, which knows the `DashboardChoice`, decides the period when it builds the tap target: when the drill's dates equal Tablero's resolved period, the definition keeps Tablero's preset (`este-mes`…); otherwise it becomes a custom range. This covers collected_today, which uses today.
- **When a tile is tappable**:
  - the tile has a drill;
  - the user passes `kMeasureFamilyReadPairs`;
  - the drill's measure is in the catalog.
- **Navigation**: the tap goes to the Explorar branch with `context.go`. The stateful shell keeps Tablero's branch, and its URL keeps its choices, so Tablero is unchanged when the user returns (US5 AS3).

## R17. Error codes (§III)

These codes move to IN for `POST /analytics/query`, with Spanish and English messages:

| Code | Message (es) |
|---|---|
| `analytics.too_many_dimensions` | "Puedes agrupar por {max} dimensiones como máximo." |
| `analytics.dimension_not_applicable` | "«{measure}» no se puede agrupar ni filtrar por «{dimension}»." (names through R5) |
| `analytics.sort_invalid` | "No se puede ordenar por «{sort}»." |
| `analytics.period_not_month_end` | "Esta medida necesita un periodo que empiece el día 1 y termine a fin de mes o hoy." |
| `analytics.stock_options_invalid` | "Las opciones de inventario no son válidas." |

**Existing codes that gain the query route** (route column only):
- `analytics.period_invalid`;
- `analytics.before_history`;
- `analytics.pdf_too_large`;
- `auth.forbidden`;
- `facility.other_facility`.

**Code-scope file**: `period_not_month_end` and `stock_options_invalid` are missing from 058's `code-scope.tsv`, so they are added as rows.

## R18. Layout and the compact tier (FR-024, FR-025, US6)

**Explorar, Expanded and Medium**:
- The definition panel sits in a left column, about 320 logical px, using a token.
- The result fills the rest: tabs, scope line, notes, chart and table.
- The header actions sit at the right of the title row: "Exportar…" and the definition's panel toggle.
- This is a work screen, not a list screen, so §VI's list-surface rules (filter row + list + pagination) don't apply, and no exception is needed.
- The canvas's "Guardar vista" and "Programar envío" are not shown (FR-025).

**Explorar, Compact**:
- The result fills the screen.
- A one-line summary of the definition sits above it, for example "Ventas netas · Margen % por Sucursal · Este mes vs anterior". The summary is a button that opens the definition in a bottom sheet (`showCatalogFilterSheet`'s compact form) with Aplicar and Limpiar.
- The table keeps the frozen first column and scrolls sideways inside itself.

**Reportes**:
- A `CatalogFilterBar` with search only, then the groups as cards (a grid on Expanded, a single column on Compact).
- Each item is a tappable list tile with a chevron.
- Favoritos and Mis vistas are not shown.

**Largest text size**: covered by widget tests at 2.0× on phone and desktop sizes for both screens, as 085 did.

## R19. Tests

- **Unit tests**:
  - the definition codec: round-trip, drops and notes, clamping;
  - the store;
  - the catalog mapper;
  - `kMeasureDetail` against `canOpenDetail`;
  - row and cell tappability;
  - the chart-shape rule;
  - the ready-report listing rule;
  - the label coverage of all enum values;
  - `kMeasureFamilyReadPairs` equality;
  - the export source codec;
  - the KPI drill to definition (period preset kept or custom).
- **Widget tests**:
  - Explorar states: no measure, loading, updating, empty, error, notes, need-choice;
  - panel limits: the 13th measure, the 4th dimension, disabled dimensions with reasons;
  - VAT and stock visibility;
  - sort;
  - table rows: Otros, Total, cell taps;
  - compact summary and sheet;
  - large text;
  - Reportes: listing per account preset, search, empty search, the choice dialog;
  - the detail period control;
  - Tablero tile taps;
  - the export dialog with a query.
- **Goldens**: Explorar at Expanded and Compact, and Reportes at Expanded and Compact.
- **Live**: `test/integration/explore_live_test.dart`.
  - For every `kReadyReports` Explorar entry, it runs the query as admin and checks the decoded table equals the response: cells, totals, others (SC-002).
  - It checks a reconciling measure's drill-down `sums` equals the row (SC-005), and that a non-cost account's catalog has no sensitive measure (SC-003).
- **Device**: `integration_test/explore_quickstart_test.dart` for the macOS walkthrough.

**Test fakes**: the fake repository gains `catalogResult`, `queryResult` and `queryHandler`. The harness gains a `commissionsOnly` preset.
