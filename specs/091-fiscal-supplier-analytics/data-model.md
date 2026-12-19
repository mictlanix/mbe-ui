# Data model: Fiscal and purchases-by-supplier analytics

**Spec**: [spec.md](spec.md) | **Research**: [research.md](research.md)

Every figure is a decimal string or a count as the server sends it. Nothing is summed, divided or derived on the client (FR-016).

## Page state

### `FiscalSuppliersQuery` (freezed, `lib/features/analytics/domain/fiscal_suppliers_query.dart`)

The page's address (R3).

| Field | Type | URL key | Default (left out) |
|---|---|---|---|
| `start`, `end` | `DateTime` | `desde`, `hasta` | the last complete month on `today` |
| `facilityId` | `int?` | `sucursal` | null (the server scopes) |
| `issuer` | `String?` (RFC) | `emisor` | null (every issuer) |
| `groupBy` | `PurchasesGroupBy` | `agrupar` | `supplier` |
| `productId` | `int?` | `producto` | null |
| `supplierId` | `int?` | `proveedor` | null |

**Reading the address (`fromQuery(ListQuery, today)`):**
- it is total: an unreadable value falls back to its default;
- an end before the start takes the default for both.

**Changes** return a copy, and `toQuery(today)` writes the canonical order.

**Requests built from it:**
- `invoicingKpiRequest()`: R4; it drops the three sales-side measures when `issuer` is set;
- `documentTypeRequest()`: R5;
- `documentCountQuery(type, status)`: a `DetailQuery`, `limit` 1;
- `purchasesRequest({required bool cost})`: R7, its measures depending on `groupBy` and `cost`;
- the drill-down targets of R6 and R7, as `DetailQuery` values.

### `PurchasesGroupBy`

`supplier('proveedor')`, `product('producto')`, `month('mes')`. The field is the URL value.

## Facturación

### `InvoicingSummary`

All `String?`:
- `invoiced`, `invoices`, `outputVat`;
- `uninvoicedSales`, `coverage`, `lagDays`.

`issuerScoped`, a `bool`, is true when the query had an issuer, so the three sales-side figures were not asked for.

A figure the server left out is absent, never zero.

### `DocumentTypeRow`

One row of the type table.

| Field | Type | Source |
|---|---|---|
| `type` | `FiscalDocumentType` (`invoice`, `creditNote`, `paymentReceipt`; wire `invoice`, `credit_note`, `payment_receipt`) | fixed rows, in this order |
| `stamped`, `cancelled`, `pending` | `AsyncValue<int>`, or a sent count | Factura: the query's `invoices` per status; the others: the detail `total` (R5), except pending, which is not fetched (the detail's pending filter returns 500) and reads "—" |
| `total` | `String?` | Factura: `invoiced` stamped; Recibo: `payment_receipts` stamped; Nota de crédito: null ("—") |

A count that fails to load shows "—" with a retry on the row. The other rows stay.

### `FiscalDocumentStatus`

`stamped`, `cancelled`, `pending`, with the server's wire values. A status the app doesn't know shows the server's label.

## Compras por proveedor

### `PurchasesRow`

| Field | Type | Notes |
|---|---|---|
| `key` | `RowKey` | supplier id, product id, or month (`date`) |
| `label` | `String` | the server's label; for a supplier, the name from the lookup (R7) |
| `purchases`, `orders`, `ordered`, `received`, `avgPurchasePrice` | `String?` | |
| `avgSalePrice`, `spreadPct` | `String?` | absent when not asked for (supplier grouping, or no cost) |
| `drill` | `List<AnalyticsFilter>` | the server's drill, for the `purchases` target |

### `PurchasesTable`

- `rows`, `others` (a `PurchasesRow?`) and `totals` (a `PurchasesRow` without a key);
- `columns`, the set of measures asked for, which decides the visible columns.

## Shared analytics additions

| Piece | Change |
|---|---|
| `kBuiltDetailKinds` | + `invoices`, `uninvoicedLines`, `purchases` |
| `canOpenDetail` | `invoices`: 23 read; `uninvoicedLines`: 7 read; `purchases`: 20 read |
| `detail_columns.dart`, detail titles, sum tiles | the three kinds (R6, R8) |
| `kMeasureDetail` | the R9 entries; `payment_receipts` with the fixed filter `document_type=payment_receipt` |
| `CsvFile` | + `facturas(invoices)` after `compras`; `canDownload`: 113 at the screen, 23 read and the fiscal family |
| `NeedChoice` | + `supplier('supplier', DimensionKey.supplier)` |
| `ReportChoice` | + `supplierId` |
| `ReportGroup` | + `fiscal`, after `comisiones` |
| `AnalyticsPeriodChips` | moved from Cliente 360, takes its default and keys |
| `NavBranch` | + `analyticsFiscal = 51`; an Análisis entry after Descargas; the router branch |

## Routes

| Route | Screen | Gate |
|---|---|---|
| `/analytics/fiscal` (branch 51) | `FiscalSuppliersScreen` | `AnyPrivilegeGate` over (23, 48, 20, 75) at read |
| `/analytics/detail` | 085's drill-down | unchanged; the new kinds use their own read checks |
| `/products?supplier=<id>` | spec's Products list | unchanged |

## Validation and rules

- **Sections:** Facturación exists when the user holds the fiscal family; Compras when they hold the purchases family. The page is unreachable when the user holds neither family.
- **Rights for the figures:**
  - Diferencia, and the spread measure in the request, need the cost privilege (`kCostObjects`);
  - without it the measure is never sent, since the server refuses the whole query.
- **Tappable figures:** non-zero, a count or an amount (never a ratio, average or days), and the user passes `canOpenDetail` for the kind.
- **The issuer filter** is offered when the period's issuer query returns more than one issuer.
