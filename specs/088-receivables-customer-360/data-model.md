# Data model: Receivables analytics and Cliente 360 (spec 088)

Every figure is the server's decimal string (`String?`). Absent and null stay apart:
- **absent** means the user may not see it, or the server left the section out;
- **null** means the server has no value for it, such as DSO without credit sales.

## Cuentas por cobrar

### CollectionPeriod

The value of the `cobranza` URL key.

| Variant | URL | Start | End |
|---|---|---|---|
| `lastMonth` (default) | (none) | 1st of the previous month | its last day |
| `month(y, m)` | `AAAA-MM` | 1st of that month | its last day |
| `thisMonth` | `mes` | 1st of this month | today |
| `lastMonths(n)`, n = 3, 6, 12 | `3m`, `6m`, `12m` | 1st of the month n months back | the last day of the previous month |

**Rules:**
- `month(y, m)` is valid only for the last 12 complete months. Anything else falls back to the default.
- Every variant produces a range the server accepts: from a 1st to a month-end or today.

### AccountsFilter (083, extended)

It gains `collectionPeriod: CollectionPeriod`, with the URL key `cobranza`.
- `activeFilterCount` counts it when it isn't the default.
- Changing it doesn't reset the page, because it doesn't change the list.

### CollectionKey

The collection provider's key: `collectionPeriod`, `facilityId` and `salesAgentId`, with value equality. Paging, sorting and "Solo vencidos" aren't part of it.

### CollectionPerformance

Mapped from one `AnalyticsQueryResponse`. The request has:
- the measures `dso`, `cei`, `due_in_period`, `due_collected` and `credit_sales`;
- no dimensions;
- `comparison: previous_period`;
- `facility` and the `sales_agent` filter from the screen.

| Field | From | Notes |
|---|---|---|
| `dso` | `totals.values.dso` | days; null without credit sales, shown as "—" |
| `dsoChange` | `totals.change.dso` | in days |
| `cei` | `totals.values.cei` | a ratio, shown as a percentage |
| `ceiChange` | `totals.change.cei` | shown in percentage points |
| `dueInPeriod`, `dueCollected`, `creditSales` | `totals.values` | money |
| `start`, `end` | `definition` | the range used, shown in the tooltip |

## Receivables drill-down

### DetailQuery (085) for the `receivables` kind

- **Period:** `from` = `to` = the balance date (today, or the Explorar row's date).
- **Filters:** `customer`, `facility`, `sales_agent`, `salesperson`, and `aging_bucket`, all from the row or the screen.
- **Flag:** `overdue`.

### ReceivableOrderRow

The receivables detail item. It lives beside the other detail row types in the analytics domain.

### Receivables detail link

A builder in the analytics domain from (customer?, range or overdue, facility?, agent?) to a `DetailQuery` of kind `receivables` at today. Cuentas por cobrar's cells and tiles and Cliente 360's aging rows all use it, so accounts imports analytics and never the reverse.

| Field | From |
|---|---|
| `id`, `documentId`, `folio`, `date` | item |
| `facility`, `customer`, `customerName`, `salesperson` | item |
| `balance` | `amount` |
| `dueDate`, `daysPastDue`, `bucket`, `dueBucket` | `figures.values` |

The page's `sums.amount` is shown as "Saldo".

### MeasureDetail (086, extended)

It gains `filter: ({DimensionKey dimension, String value})?`, an extra fixed filter, used by `receivable_current` with `aging_bucket=current`.

| Measure | Kind | Flag or filter | Reconciles |
|---|---|---|---|
| `receivable` | receivables | none | yes |
| `receivable_overdue` | receivables | flag `overdue` | yes |
| `receivable_current` | receivables | filter `aging_bucket=current` | yes |
| `open_orders` | receivables | none | no (a count) |

### AgingBucket

- `current`, `b1_30`, `b31_60`, `b61_90`, `b90Plus`, with the wire values `current`, `1-30`, `31-60`, `61-90` and `90+`.
- Its declaration order is the display order. 083's `AgingBuckets` keeps its own type; this enum serves analytics rows and filters.

### DueBucket

- `overdue`, `d1_7`, `d8_30`, `d31_60`, `d60Plus`, in this display order.

## Cliente 360

### Customer360Query

| Field | URL | Default |
|---|---|---|
| `customerId` | path | |
| `start`, `end` | `desde`, `hasta` | the last 12 months: 1st of the month 11 months back, to today |
| `facilityId` | `sucursal` | none (the server scopes) |

- `toRequest()` builds an `AnalyticsCustomerRequest`, which serves both the read and the export.
- A range the server refuses shows its localized message.

### Customer360

Mapped from `AnalyticsCustomerResponse`.

| Field | From | Notes |
|---|---|---|
| `asOf`, `customerId`, `customerName`, `start`, `end` | top level | |
| `sales` | `sales.totals` | `netSales` and its change, `refunds`, `collected`, `grossMargin`, `marginPct`. **Absent** when the section is null; each key absent when not sent. |
| `aging` | `receivable` rows by `aging_bucket` | a `Map<AgingBucket, String?>` in display order, plus the totals (receivable, current, overdue) and each range's `share` when sent. Absent when the section is null. Labelled as today's. |
| `topProducts` | `top_products` rows | a list of `(productId, code?, name, netSales)`, plus `others` |
| `lastPurchase` | `last_purchase` | a date, or null |
| `ordersPerMonth` | `orders_per_month` | a decimal string |
| `creditLimit`, `creditUtilization` | top level | the server's values, company-wide |

### CustomerHeader

Read with the existing customer repository, only with Customers (2) read: `code` and `creditDays`.

### Customer360Refunds

The `refunds` detail filtered by customer, for the period, 10 per page, read with 22. Each row has its folio, date and amount.

## Reportes and Explorar (extensions)

- **ReportGroup:** adds `cobranza` ("Clientes y cobranza") after `inventario`.
- **ScreenTarget:** gains `needs: Set<NeedChoice>` (empty by default) and `location: String Function(ReportChoice)`. A const-friendly constructor keeps the 087 entries as they are.
- **showReportChoiceDialog:** gains `needs`, the choices to show.
- **kReadyReports:** adds the five entries of research R9.
- **Explorar row order:** `aging_bucket` and `due_bucket` rows are sorted by their enum order in `mapExploreResult`. Rows with other keys keep the server's order.
- **Labels:** `rowKeyLabel` adds the range values and "Sin agente" for an empty `sales_agent` or `salesperson` key.
