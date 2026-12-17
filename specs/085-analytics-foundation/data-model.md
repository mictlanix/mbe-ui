# Data Model: Analytics Foundation (085)

Client-side shapes only; the server owns every figure. Decimal values stay `String` as the generated client gives them (`"0.2530"`, `"1204330.10"`), and are formatted, never parsed into arithmetic (FR-012). The one exception is `count`-unit values, which are read with `Decimal.tryParse` and truncated to `int` purely to format them, so `"1482"`, `"1482.0000"` and `"0"` all format; an unreadable string shows the placeholder.

## Families

```
enum AnalyticsFamily { sales, payments, inventory, receivables, payables, fiscal }   // tile families, in section order
const kFamilyObjects: Map<AnalyticsFamily, List<SystemObject>>   // research R3 table
const kCostObjects: [grossProfitsByCustomer(37), grossProfitsBySalesPerson(38), grossProfitsByProduct(39)]

heldFamilies(AccessControlService a) -> List<AnalyticsFamily>
  = a.isAdministrator ? all : families where any object a.can(o, read)
holdsCost(a) -> bool  (same rule over kCostObjects)
```

- The order of `AnalyticsFamily` is the section order (FR-009).
- Each maps to the generated `api.Family` for the request.
- **Test**: the map equals the server's `FAMILY_PRIVILEGES` for these families (a copied table in the test, with the mbe-api file and commit cited).

## DashboardChoice

```
enum PeriodPreset { today, thisWeek, thisMonth, lastMonth, thisYear }   // URL: hoy, semana, este-mes, mes-pasado, año
sealed PeriodChoice = PresetPeriod(PeriodPreset) | CustomPeriod(DateTime start, DateTime end)
enum DashboardComparison { previousPeriod, samePeriodLastYear }         // URL: (default) | vs=ly

@freezed DashboardChoice {
  PeriodChoice period = PresetPeriod(thisMonth)
  DashboardComparison comparison = previousPeriod
  int? facilityId          // null = every facility the user may see; ignored for scoped users
}
resolve(DateTime today) -> (start, end)   // research R5 table; week starts Monday
validate() -> PeriodProblem? { endBeforeStart, tooLong(maxDays: 1826) }
```

- **URL**: `fromQuery(ListQuery)` / `toQuery()` round-trip. Unparseable values fall back to the defaults, never throw. A custom period with a missing or invalid end drops to the default.
- **Prefs**: `toJson` / `fromJson` under the key `analytics.dashboard.<userId>`. An unreadable value is ignored.
- **State transitions**: chip tap, panel change, or reset → new choice → URL `go` + prefs write → every family provider re-keys.

## Family answer (per section)

```
FamilyDashboard {          // mapped from AnalyticsDashboardResponse for one family
  AnalyticsFamily family
  DateTime asOf
  DateTime start, end, comparisonStart, comparisonEnd
  List<KpiFigure> kpis
  List<SeriesFigure> series
  List<AlertFigure> alerts
  bool get hasSection => kpis.isNotEmpty || series.isNotEmpty   // false → no section; alerts still go to the alerts area (FR-009, FR-016)
  bool get isEmpty => !hasSection && alerts.isEmpty             // every held family isEmpty → the "no data" state
}

KpiFigure { String key; String? value, comparison, change, changePct; List<(DateTime, String?)> sparkline }
SeriesFigure { String key; ChartKind chart; SeriesData data }   // ChartKind { line, bar, donut, heatmap, unknown }
AlertFigure { String key; int? facilityId; int count; String? amount; AnalyticsDetailRequest? detail }
```

`SeriesData` is drawn straight from `AnalyticsQueryResponse`:
- **Measures**: `definition.measures` (`MeasureKey`s; their units come from the catalog).
- **Rows**: `rows[i]`, each with `keys` (dimension, value, label), `values`, `comparison` and `share`.
- **Others**: `others` (the "Otros" bar, or null).
- **Totals**: `totals`.

What each chart kind reads:
- **line**: the first dimension (date) is the x axis. It draws up to the first two measures, plus the comparison of the first.
- **bar**: one bar per row (its keys' labels joined " / "), then `others`, on the first measure.
- **donut**: one slice per row by `share[firstMeasure]`, plus `others`.
- **heatmap**: rows keyed by weekday × hour, the first measure. A missing cell is empty.
- **unknown**: a `DataTableView` with the dimension labels and every measure.

## Measure units

```
enum MeasureUnit { money, count, quantity, ratio, days, unknown }
measureUnitsProvider (keepAlive per session) : Map<String, MeasureUnit>   // from GET /analytics/catalog, by measure key
unitForKpi(key) = catalog[key] ?? {collected_today: money, stock_value: money, dso: days}[key] ?? unknown
```

Formatting is in research R10; `unknown` uses `quantity`. Ratio changes use the new `DisplayFormatters.percentPoints(String? fraction)` (the fraction × 100 with the percent decimals, no `%` sign), wrapped in `analyticsChangePoints`.

## Today

```
analyticsTodayProvider : Provider<DateTime>   // DateUtils.dateOnly(DateTime.now()); overridden in tests
```

The device's wall clock is business time (spec 043), so "today" is the device's local date. Every preset resolves against this provider, never against `DateTime.now()` directly.

## Detail (drill-down)

```
DetailQuery {             // the route's query (research R11)
  String? alertKey
  DetailKind kind; DetailFlag? flag
  DateTime start, end; int? facilityId; VatTreatment vat
  List<(DimensionKey, String)> filters
  DetailSort sort = dateDesc     // { dateDesc, dateAsc, amountDesc, amountAsc, documentDesc, documentAsc } ↔ "-date" …
  int pageIndex = 0
}
toRequest() -> AnalyticsDetailRequest(skip: pageIndex*20, limit: 20, …)

canOpenDetail(AccessControlService a, DetailKind kind) -> bool   // research R13 alert gate
  orders, lines -> a.can(salesOrders(7), read); refunds -> a.can(customerRefunds(22), read); stock -> true
  (administrators pass, as with every can)

DetailPage {
  DateTime asOf
  CatalogPage<AnalyticsDetailItem> page        // total = response.total
  Map<String, String> sums                     // as received; keys present only when visible
  bool get showsCost => sums.containsKey('cost')
  bool get showsMargin => sums.containsKey('margin')
}
```

- **The sums row** (`KpiTileRow`): "Documentos" = `total`, then, if present:
  - `amount`, labelled "Saldo" with flag `overdue` and "Importe" otherwise;
  - `quantity`;
  - `discount`;
  - `cost`;
  - `margin`.
- **Not built in 085**: kinds other than orders, lines, refunds and stock (research R13). An unknown kind in the URL shows the not-found state.

## Exports

```
enum ExportFormat { xlsx, pdf, csv }
ExportJob {
  int id; ExportFormat format; ExportStatus status (pending|running|ready|failed)
  int? rowCount; DateTime? expiryTime
  String title              // client-side: the alert label, for notices and the file name
  String filename           // research R14 slug rule
  bool downloaded = false
}
ExportTracker (keepAlive, keyed by session) : Map<int, ExportJob>
```

**Job states**:
- `pending`/`running`: polling every 2 s for 20 s, then every 5 s, for up to 10 minutes.
- Then one of:
  - **`ready`**: the "Descargar" notice if the dialog is closed, or the dialog's ready state if it is open.
  - **`failed`**: a failure notice.
  - **404/410**: expired. The job is removed, and the dialog offers "Exportar de nuevo".
- **After a download**: `downloaded = true`, and no more notices.
- **Session change**: the tracker is cleared and every timer cancelled.

**Rules**:
- **PDF row limit**: PDF is disabled when the drill-down's `total` is over 2,000, with a note (story 4 scenario 3).
- **Expiry**: an expired job (`expiryTime` past) can't be downloaded; the dialog offers a new export (FR-024).
