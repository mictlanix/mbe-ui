# Data model: Stock and kardex analytics (spec 087)

Every figure is a decimal string from the server (`String?`). Absent and null stay apart:
- **absent** means the user may not see it;
- **null** means the server has no value for it, such as a past day's available quantity or an uncosted product's value.

## Existencias

### StockView (enum)

The chip, and the URL key `vista`.

| Value | URL | Server flag | Shown when |
|---|---|---|---|
| `all` (Todo) | (none) | none | always |
| `reorder` (Por reabastecer) | `reabastecer` | `below_reorder` | always |
| `stockOut` (Agotados) | `agotados` | `stock_out` | always |
| `dead` (Sin movimiento) | `sin_movimiento` | `dead` | always |
| `slow` (Lentos) | `lentos` | `slow` | always |
| `uncosted` (Sin costo) | `sin_costo` | `uncosted` | only with `holdsCost` |

### StockAnalyticsQuery (freezed)

Replaces 071's `StockQuery`.

| Field | Type | URL | Default |
|---|---|---|---|
| `warehouseId` | `int?` | `almacen` (`todos` → null; also reads 071's `warehouse`) | the POS warehouse (071's `stockStartingWarehouse`) |
| `allWarehouses` | `bool` | `almacen=todos` | false |
| `asOf` | `DateTime?` | `al` (`yyyy-MM-dd`) | null = today |
| `productId` | `int?` | `producto` | null |
| `view` | `StockView` | `vista` | `all` |
| `sort` | `StockSort` (code, onHand, lastMovement; asc/desc) | `sort` (`document`, `amount`, `date`, with `-`) | code ascending |
| `pageIndex` | `int` | `page` | 0 |

**Methods:**
- `fromQuery(ListQuery, today)`: a total function. A day before 2025-02-07 is kept, so the screen can show the history message. A future day is clamped to today.
- `toQuery()`: leaves out defaults.
- `toDetailRequest(today)`:
  - kind `stock`, with `start = end = asOf ?? today`;
  - `filters`: `warehouse` when one is chosen, and `product` when set;
  - the view's flag, sort, `skip = pageIndex * 50` and `limit = 50`.
- `countRequest(view)`: the same request with that view's flag and `limit = 1`.
- `kpiRequests(today, {int? facilityId})`: one or two requests; see StockKpis.
- `isBeforeHistory`.

**Invariants:**
- `pageIndex` resets when anything else changes.
- `productId` survives a change of warehouse.

### StockPair

Mapped from `AnalyticsDetailItem`.

| Field | From | Notes |
|---|---|---|
| `productId`, `productCode`, `productName` | `product`, `product_code`, `product_name` | |
| `warehouseId`, `facilityId` | `warehouse`, `facility` | the warehouse name comes from the existing display-name provider |
| `onHand` | `figures.on_hand` | |
| `reserved`, `available` | `figures.reserved`, `figures.available` | null on a past day, shown as "—" |
| `inTransit` | `figures.in_transit` | the Por recibir column |
| `velocity`, `cover`, `reorderPoint`, `suggested` | figures | `cover` is in days |
| `lastMovement` | `figures.last_movement` | |
| `value` | `figures.value` | **absent** without cost; null when uncosted ("Sin costo") |
| `unitCost` | `cost` | absent without cost |
| `labels` | derived (research R3) | `stockOut`, `belowReorder`, `slow`; the chosen view's label wins |

### StockPage

- `CatalogPage<StockPair>`, with `total` (the pair count) and `sums`.
- `sums` holds `quantity`, `suggested`, and `value`. `value` is absent without cost.

### StockKpis

A request has one filter set, so the KPIs come from one or two `AnalyticsQueryRequest`s:
- **"Todos los almacenes":** one request with `stock_value`, `stock_cost_coverage`, `on_hand`, `suggested_quantity` and `turnover`, and no warehouse filter.
- **One warehouse:** two requests.
  - The stock request: the four stock measures, with `warehouse = id`.
  - The turnover request: `turnover`, with `facility = the warehouse's facility`. The KPI's label names the branch.
- **Period (both):** `start` is the day − 365 and `end` is the day.

**Fields:**
- `stockValue`, `costCoverage` (a ratio) and `turnover`. All three are absent without cost.
- `uncostedCount`: the `uncosted` count from StockViewCounts.

**When to ask:** the KPIs describe the warehouse and day, not the chosen view, so they're asked only when the warehouse or day changes. With no cost privilege, no KPI request is sent, and the KPI row isn't shown.

### StockViewCounts

- `Map<StockView, int>`, one count per visible view: the `total` of `countRequest(view)`.
- Asked only when the warehouse, day or product changes.

## Kardex

### KardexAnalyticsSelection

Replaces 071's `KardexSelection`.

**Fields and URL keys:** as 071 (`product`, `warehouse`, `from`, `to`), plus `page`.

**States:**
- `incomplete`;
- `reversed`;
- `beforeHistory` (from earlier than 2025-02-07);
- `ready`.

071's `tooLong` and `kardexMaxRangeDays` are removed.

**Default range:** the last 30 days, as in 071.

### KardexPage

Mapped from `AnalyticsKardexResponse`.

| Field | From | Notes |
|---|---|---|
| `asOf`, `warehouseName` | response | |
| `opening`, `closing` | `opening`, `closing` | quantities |
| `unitCost` | `unit_cost` | absent without cost; null when uncosted |
| `total` | `total` | the row count, for pagination |
| `rows` | `rows` | see KardexEntry |

### KardexEntry

| Field | From | Notes |
|---|---|---|
| `date` | `date` | |
| `movementType` | `movement_type` | labelled by 071's `kardexSourceLabel` |
| `documentId` | `document_id` | null means there is no link |
| `reference` | `reference` | |
| `quantity` | `quantity` | signed: Entrada when positive, Salida when negative, shown unsigned in its column |
| `balance` | `balance` | |
| `balanceValue` | `value` | absent without cost, null when uncosted |

### KardexTotals

From the `movements` detail's `sums`, over the same product, warehouse and range, with `limit 1`:
- `unitsIn` (`units_in`);
- `unitsOut` (`units_out`).

## Explorar and Reportes (extensions)

### MeasureDetail (086)

Adds the rows in research R7.

### canOpenDetail (085)

`movements` needs 32 or 99 read.

### ReportGroup (086)

Adds `inventario`.

### ReportTarget (086)

Adds `ScreenTarget({required String location, required bool Function(AccessControlService) gate})`, with empty `needs`.

### kReadyReports (086)

Adds the eight entries of research R8.

### Explorar labels

When a row key's dimension is `movement_type`, the label is `kardexSourceLabel(l10n, int.parse(value))`, not the server's bare number.
