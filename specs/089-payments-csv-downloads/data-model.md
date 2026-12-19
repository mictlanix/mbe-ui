# Data model: Payments analytics and CSV downloads (spec 089)

Client-side types only; the server owns every figure. Money stays a decimal string until it is formatted.

## Pagos summary

### SummaryBy

`method` (default) | `facility`. URL key `resumen`: `metodo` | `sucursal`; absent or unknown = `method`. `facility` is honoured only when the summary can span branches (all-facilities scope, admin or 101); otherwise the summary key reads it as `method` (the filter itself parses it as given).

### PaymentsFilter (054/055, extended)

Gains `summaryBy` (SummaryBy, default `method`), parsed by `fromQuery` as given and written by `toQuery`; the honouring rule is applied when the key is built.

### PaymentsSummaryKey

What one summary query needs; equality keys the provider.

| Field | From | Notes |
|---|---|---|
| `start`, `end` | `dateFrom`, `dateTo` | both required; no key without them |
| `facilityId` | facility scope → the user's facility; all-facilities → null when admin or 101, else the user's | |
| `customerId` | `customerId` | |
| `methodCode` | `methodCode` | null in the all-facilities scope (already) |
| `cashSessionId` | `cashSessionId` | idem |
| `by` | `summaryBy` | |

`keyOf(PaymentsFilter, session)` returns null without a period. `unapplied(PaymentsFilter)` lists the active filters the key can't carry: `verified`, `customerSearch`, `reference`.

### PaymentsSummary

| Field | Type | From |
|---|---|---|
| `payments` | int | `totals.values.payments` |
| `collected` | String (decimal) | `totals.values.collected` |
| `refundsPaidOut` | String (decimal) | `totals.values.refunds_paid_out` |
| `rows` | List\<SummaryRow\> | `rows`, in the server's order |
| `others` | SummaryRow? | `others` |
| `branchOnly` | bool | the key asked for every branch but the response's `definition` shows a forced facility |

### SummaryRow

`value` (String: method code or facility id; `""` = none), `label` (the server's), `payments` (int), `collected` (String). Display label: a method row uses `paymentMethodLabel(l10n, int.parse(value))`, a facility row the server's label; `""` → "Sin valor".

## Drill-down

### DetailQuery (085) for the `payments` kind

`kind: payments`, `flag: collected | paid_out`, `start`, `end`, `facility`, filters `customer`, `payment_method`, `cash_session` from the key, plus the tapped row's `payment_method` or `facility`.

### Payments detail link (`payments_detail_link.dart`)

`paymentsDetailQuery({required DateTime start, required DateTime end, int? facilityId, int? customerId, String? methodCode, String? cashSessionId, required api.DetailFlag flag, ({api.DimensionKey dimension, String value})? row})` and `paymentsDetailLocation(...)`. It takes primitives only: analytics never imports sales' `PaymentsSummaryKey` or `SummaryRow`; sales' strip unpacks its key into these arguments. A row with `value == ""` or a zero figure gives no link (the strip decides; the builder returns null for an empty row value).

`paymentsExportSource(...)` beside it takes the same primitives (no flag) and returns the `DetailExportSource` for Exportar….

### MeasureDetail (086, extended)

| Measure | Kind | Flag | Reconciles with |
|---|---|---|---|
| `collected` | payments | collected | `sums.amount` |
| `payments` | payments | collected | `total` |
| `refunds_paid_out` | payments | paid_out | `sums.amount` |
| `store_credit_issued` | payments | store_credit | `sums.amount` |

### canOpenDetail

`payments` → CustomerPayments (8) read.

## Descargas CSV

### CsvFile

`ventas` | `pagos` | `compras`.

| File | Detail kind | Needs | Name |
|---|---|---|---|
| ventas | `lines` | SalesOrders 7 read + any sales-family object | `ventas_<desde>_<hasta>.csv` |
| pagos | `payments`, no flag | CustomerPayments 8 read + any payments-family object | `pagos_<desde>_<hasta>.csv` |
| compras | `purchases` | PurchasesOrders 20 read + the purchases family | `compras_<desde>_<hasta>.csv` |

`source(range, facilityId)` → `DetailExportSource` with only the range and facility.

### DownloadsRange

`start`, `end` (default: the last complete month), `facilityId` (null = every branch, only for admin or 101; else the user's, fixed). Kept in the URL as `desde`, `hasta`, `sucursal`, so Back returns to the same range.

### ExportJob (085) display status

| Tracker state | Expiry | Shown |
|---|---|---|
| pending, running | — | Preparando |
| ready | in the future | Listo (Descargar) |
| ready | past | Vencido (Repetir) |
| failed | — | Falló (Repetir) |

### ExportTracker (085, extended)

`sourceOf(int jobId) → ExportSource?`: the reverse of `_sources`, so Repetir can start the same export again.

## Reportes (extension)

`ReportGroup` gains `pagos` and `descargas`, after `cobranza`:
- `pagos_recibidos`: ScreenTarget → Pagos with the last complete month; needs 8 read.
- `pagos_resumen`: the same plus `resumen=metodo`; needs 8 read and the payments family.
- `descargas_csv`: ScreenTarget → Descargas CSV; needs 113.
