# Research: Fiscal and purchases-by-supplier analytics

**Spec**: [spec.md](spec.md) | **Plan**: [plan.md](plan.md)

Sources:
- a read-only probe of test.api on 2026-12-19, scripts `p091a.py` to `p091g.py` (the last two after `/speckit-analyze`);
- the accounts: admin (`MBE_POS_*`) and three scratch accounts made for this probe, all tied to facility 51:
  - `qa091fiscal`: FiscalDocumentsReport (48) read only;
  - `qa091purch`: ProductsBySupplierReport (75) read only, no cost;
  - `qa091fdocs`: FiscalDocuments (23) read only.

## R1. What the server answers

**Catalog (`GET /analytics/catalog`)**

- **Fiscal family:**
  - `invoiced`, `invoices`, `standalone_invoiced`, `payment_receipts` and `output_vat` group and filter by date, facility, customer, product, brand, model, label, issuer, document status and document type;
  - `invoiced_sales`, `uninvoiced_sales`, `invoice_coverage` and `invoicing_lag` group and filter by date, facility, salesperson, customer, product, brand, model and label. They take **no issuer**.
- **Purchases family:**
  - `purchases`, `purchase_quantity`, `received_quantity`, `purchase_orders` and `average_purchase_price` group and filter by date, facility, product, brand, model, label, warehouse and supplier;
  - `average_sale_price`, `purchase_sale_spread` and `purchase_sale_spread_pct` take **no supplier**;
  - the two spread measures are `sensitive`: they need the cost privilege.

**Queries, November 2026, admin**

| Query | Result |
|---|---|
| KPI row | invoiced 469.03, invoices 17, output VAT 74.97, uninvoiced 172.43, coverage 0.4898, lag 1.0 |
| `invoices`, `invoiced`, `payment_receipts` by type × status | invoice: stamped 17 / 469.03, cancelled 19 / 524.21, pending 10 / 406.06; payment receipt, cancelled: 0 invoices, 2.00 in receipts; credit note: zeros |
| The same, since 2025 | credit notes count 0 under `invoices` in every status, with output VAT −18,362.76 when stamped; payment receipts 16,338,647.66 stamped |
| By issuer | rows labelled with the bare RFC (five issuers since 2025) |
| Issuer filter with `uninvoiced_sales` | 422 `analytics.dimension_not_applicable` |
| Purchases by supplier with `average_sale_price` | 422 `analytics.dimension_not_applicable` |
| Purchases by supplier without it | answers, but labels are **ids** (`"86"`) |
| Purchases by product, every measure | answers; products sold but not bought come back with zero purchases, an average sale price and no spread |
| Purchases by month | answers, at the month grain |

**Drill-downs**

- **`invoices`:**
  - an item carries `folio`, `date`, `facility` and `customer_name`, and its `figures.values` hold `type`, `status`, `issuer`, `uuid`, `issued`, `stamped`, `cancelled`, `subtotal`, `vat` and `total`;
  - the sums are `invoiced`, `output_vat` and `payment_receipts`, and `total` is the count;
  - stamped is the default: with no status filter it lists the 17 stamped invoices, which reconcile with the query, as do the 19 cancelled ones (524.21);
  - every type is listed: credit notes 2 stamped and 3 cancelled, payment receipts 28 and 4;
  - the sums hold **no credit-note amount**.
- **`uninvoiced_lines`:** the sale line, plus `figures.values` of `sold`, `invoiced`, `invoiced_amount`, `first_invoiced` and `lag_days`. The sums are `amount` and `quantity`; 5 lines total 172.43, which equals `uninvoiced_sales`.
- **`purchases`:** the line, plus `figures.values` of `supplier`, `supplier_name`, `unit_price`, `previous_price`, `change`, `change_pct` and `received`. The sums are `amount`, `quantity` and `received`, and reconcile with the query (1,050.60). `folio` is null. The `price_change` flag works.

**Rights**

| Request | 48 only (`qa091fiscal`) | 75 only (`qa091purch`) |
|---|---|---|
| Fiscal query | 200, forced to facility 51 | 403 (23 or 48) |
| Purchases query with the spread | 403 | 403 (cost: 37, 38 or 39) |
| Purchases query by supplier | 403 (20 or 75) | 200, forced to facility 51 |
| `invoices` detail and export | 403: needs **23** | 403 |
| `uninvoiced_lines` detail | 403: needs **7** | 403 |
| `purchases` detail | 403 | 403: needs **20** |

## R2. Placement and route

**Decision:** a new screen, `FiscalSuppliersScreen`, at `/analytics/fiscal`.
- It is shell branch 51 (`NavBranch.analyticsFiscal`), an entry in the Análisis group after Descargas CSV.
- Its gate is `AnyPrivilegeGate` over the fiscal and purchases read pairs (23, 48, 20, 75).
- It shows the Facturación section above Compras por proveedor, each absent without its family.

**Rationale:** the clarification asks for one page reached from Reportes and the Análisis menu (FR-001). A shell branch keeps the page's address when the user moves between Análisis entries, as Explorar and Descargas do.

**Alternatives:** a pushed route like Cliente 360 has no menu entry. Two pages contradict the clarification.

## R3. Page filters and address

**URL keys:**
- `desde`, `hasta`: the period; the default, the last complete month, is left out;
- `sucursal`: wide-scope users only, as Cliente 360 does it;
- `emisor`: an RFC;
- `agrupar`: `proveedor` (default), `producto` or `mes`;
- `producto`, `proveedor`: Compras filters.

**Period control:** Cliente 360's period chips (Últimos 12 meses, Este año, Mes pasado, Personalizado), with Mes pasado as this page's default.
- They move from `customer360_period_chips.dart` into a shared analytics widget, `AnalyticsPeriodChips`, whose callers pass their own keys and default.
- Cliente 360 keeps its own default (12 months) by passing it.

**Branch caption:** when the server's `definition.facility` is set although the address names none, a caption reads "Solo tu sucursal", as in 090 R5.

## R4. Facturación: KPI row

**Decision:** one query per period, branch and issuer change, with the measures `invoiced`, `invoices`, `output_vat`, `uninvoiced_sales`, `invoice_coverage` and `invoicing_lag`, VAT excluded.

**One KPI row:**
- the row: Facturado, Facturas, IVA trasladado and Ventas sin facturar;
- the paged group: Cobertura de facturación and Retraso promedio (days).

**With an issuer chosen:**
- the three sales-side measures take no issuer (R1), so the query drops them;
- Ventas sin facturar, Cobertura and Retraso are left out of the row;
- a caption says they don't separate by issuer.

This is a spec change, and the gap goes to mbe-api (R14).

## R5. Facturación: the table by document type

**Decision:**
- One query of `invoices`, `invoiced` and `payment_receipts` by `document_type` × `document_status` gives the Factura counts and the per-type amounts.
- The Nota de crédito and Recibo de pago counts come from the `invoices` drill-down's `total` with that type and status, `limit` 1: four small calls (pending is guarded, below). This follows 087's chip counts, and the server sends each count.
- The Total column is the stamped amount: Factura is `invoiced`, Recibo de pago is `payment_receipts`, and Nota de crédito shows "—" (no measure, R14).
- **No total row.** The query's grand totals over type × status would mix invoice lines and receipts, and the client may not sum (FR-016). The KPI row already carries Facturado and Facturas. An empty period shows the three rows at zero. This is a spec change (plan, item 8).
- **Pendientes is guarded.** The `invoices` drill-down with `document_status=pending` alone returns 500 `server.error`, with or without a type filter; a multi-status filter that includes pending answers (50 documents in November). So:
  - Factura's pending count comes from the query (10) and shows;
  - the credit-note and receipt pending counts can't be fetched and show "—";
  - no Pendientes cell opens a drill-down;
  - each guard carries `// simplified:` citing mbe-api#399. This is a spec change (plan, item 9).

**Rationale:** the `invoices` measure counts invoices only (credit notes read 0). Counting per type through the drill-down is exact (SC-002), since each cell opens the same request it counts.

**Alternatives:** waiting for a document-count measure leaves two rows blank. Counting items on the client breaks FR-016.

## R6. Facturación: drill-down

**`invoices` joins `kBuiltDetailKinds`:**
- **Columns:** Folio (frozen, mono), Fecha (mono), Tipo, Estado (chip), Emisor (RFC, mono), Cliente, UUID (mono, truncated with a tooltip), Subtotal, IVA, Total.
- **Sum tiles:** Documentos (count), Facturado, IVA trasladado and Recibos de pago, each only when sent.
- **Rows:** a row opens the fiscal document (spec 066's editor route) with FiscalDocuments (23) read.

**`uninvoiced_lines` joins too:**
- **Columns:** Folio, Fecha, Cliente, Producto, Vendido, Facturado (quantity), Importe, Días.
- **Sum tiles:** Importe and Cantidad.
- **Rows:** a row opens its sales order with 7 read. A cancelled register sale, or one from a register other than the user's own, is not a link (#635).

**Read checks** (`canOpenDetail`):
- `invoices`: FiscalDocuments (23) read;
- `uninvoiced_lines`: SalesOrders (7) read;
- `purchases`: PurchasesOrders (20) read.

A figure is tappable only when the user may open its kind, it is not zero, and it is not a ratio or an average.

**What each figure opens:**
- Facturado, Facturas and IVA trasladado: `invoices` for the period, branch and issuer (stamped by default; IVA reconciles through `sums.output_vat`);
- Ventas sin facturar: `uninvoiced_lines`;
- each table cell: `invoices` with `document_type` and `document_status`, and the issuer.

## R7. Compras por proveedor

**Decision:** one query per grouping and filter change.

**Measures:** `purchases`, `purchase_orders`, `purchase_quantity`, `received_quantity` and `average_purchase_price`, plus:
- `average_sale_price`, but only when grouped by product or month, since it takes no supplier (R1);
- `purchase_sale_spread_pct` (Diferencia, a percent, as the canvas draws it), only with the cost privilege, by product or month.

**Grouping:**
- by supplier: the dimension `supplier`, listed by purchases, largest first, with "Sin valor" last (#637; the server lists them by number);
- by product: `product`, top 100 by purchases;
- by month: `date` at the month grain.

**Supplier names:** the server labels the rows with ids. A row reads its name through `supplierDisplayNameProvider` with Suppliers read, else `entityRef(supplier, id)`. This is marked simplified, and the gap goes to R14.

**Products sold but not bought:** they come back in product grouping with zero purchases. They stay, as the server sends them; their purchase price and difference read "—".

**Rows:**
- a row's Compras opens `purchases` filtered by the row's key (supplier, product, or that month's range);
- the note under the table says prices are before tax and zero-price lines don't count in the average.

**Total row:** the query's totals for the additive columns, plus its average purchase price, which the server computes over all rows.

## R8. Price history and Abrir en Explorar

**Price history:**
- `producto` filters Compras; grouped by month, the table is that product's monthly average purchase price;
- a product row's Compras opens its purchase lines, with supplier, unit price, previous price, change and received.

**Abrir en Explorar:** Explorar with the section's measures, grouping, period, branch and filters (product, supplier), table view.

## R9. Export, Descargas CSV and Explorar cells

**Exportar…:** a single button in the page's strip. It offers the visible sections' sources:
- Facturación: `invoices` under the period, branch and issuer, all statuses;
- Compras: `purchases` under the period, branch and the section's filters.

With one section only, it exports that one directly.

**Descargas CSV:**
- **Spec change:** Compras already exists (spec 089).
- 091 adds **Facturas** (`CsvFile.facturas`, `invoices`) after Compras. It needs 113, FiscalDocuments (23) read and the fiscal family; 23 opens the family.

**Explorar cells** (`kMeasureDetail`):
- `invoiced`, `invoices` and `output_vat` open `invoices` and reconcile;
- `payment_receipts` opens `invoices` with the fixed filter `document_type=payment_receipt` and reconciles;
- `uninvoiced_sales` opens `uninvoiced_lines` and reconciles;
- `purchases`, `purchase_quantity` and `received_quantity` open `purchases` and reconcile;
- `purchase_orders` opens `purchases` and does not reconcile (a count of orders over lines);
- ratios, averages and `standalone_invoiced` stay unmapped (no flag lists standalone lines).

## R10. Productos por proveedor (legacy §30)

**Decision:** a Reportes entry, `ScreenTarget('/products')`:
- it needs a new `NeedChoice.supplier`, with the choice dialog gaining a supplier picker;
- `chosenLocation` builds `/products?supplier=<id>`;
- its gate is Products (0) read and either 20 or 75 read.

The Products list is unchanged.

**Rationale:** the list already filters by `supplier`. Choosing first is the existing Reportes pattern (088's Cliente 360 entry), so nothing needs an "open the filter sheet" flag.

## R11. Reportes

A new `ReportGroup.fiscal`, "Fiscal y proveedores", after Comisiones.

| id | Target | Gate |
|---|---|---|
| `fiscal_month` Facturación del mes | `ScreenTarget('/analytics/fiscal')`, last month | fiscal family |
| `fiscal_documents` Documentos fiscales | `DocumentTarget(invoices)`, last month | `canOpenDetail(invoices)` |
| `uninvoiced_sales` Ventas sin facturar | `DocumentTarget(uninvoiced_lines)`, last month | `canOpenDetail(uninvoiced_lines)` |
| `purchases_by_supplier` Compras por proveedor | `ScreenTarget('/analytics/fiscal?agrupar=proveedor')` | purchases family |
| `purchase_price_history` Historial de precio de compra | Explorar: `average_purchase_price` by product × month, last 12 complete months, top 50 | purchases family |
| `products_by_supplier` Productos por proveedor | R10 | R10 |

## R12. Phone and large text

- **Strip:** the period chips scroll sideways in their row; Exportar… becomes an icon.
- **KPIs:** two by two, with the paged group spanning two.
- **Type table:** four numeric columns and Tipo frozen, scrolling inside the table, as 088's tables do.
- **Compras table:** the first column is frozen and capped at 40% of the width; amounts are fitted and never cut.
- **Scrolling:** the whole screen scrolls as one; both tables shrink-wrap (087/088 pattern).

## R13. Errors

Existing codes, localized:
- `analytics.dimension_not_applicable`: guarded, never expected;
- `auth.forbidden`: the user's rights changed;
- `facility.other_facility`: a wide user's refused branch, retried without it as 088 does;
- `analytics.period_invalid`.

Nothing new.

## R14. mbe-api request (one issue, drafted here, filed in tasks with the user's OK)

1. **`uninvoiced_sales`, `invoice_coverage` and `invoicing_lag` by issuer:** filterable and groupable by `issuer`, through the issuer of the invoice that covers the line; uninvoiced lines have none, so define the measure as "uninvoiced across every issuer" or document it. Today the UI hides the three KPIs when an issuer is chosen.
2. **`average_sale_price` and the spread by supplier:** the sale price of the products bought from that supplier in the period. Today the supplier grouping omits P. venta prom. and Diferencia.
3. **Supplier labels:** the `supplier` dimension's labels are ids; send the supplier's name, as #387 did for facilities. Today the UI looks names up.
4. **Every document type in the type table:**
   - a count measure over every fiscal document type, groupable by type and status (`invoices` counts invoices only);
   - a credit-note amount measure (the credit notes' total or subtotal), with the `invoices` detail summing it.

   Today the UI counts credit notes and receipts through six detail totals and shows "—" for the credit-note amount.
5. **The purchases detail's `folio`** is null; send the purchase order's folio.
6. **Found after filing:** `POST /analytics/detail` kind `invoices` with the filter `document_status: ["pending"]` returns 500 `server.error` (November 2026, admin, with or without a `document_type` filter). `["stamped","cancelled","pending"]` answers. Added to #399 as a comment on 2026-12-19.

**Filed** as mictlanix/mbe-api#399 on 2026-12-19 (points 1–5).

## R15. Accounts and data

- **Test data:** the test tenant's November 2026 has few fiscal documents (17 stamped invoices) and few purchases (24 lines). The live test reconciles there and also over 2026 to date, where every type appears.
- **Accounts:** `qa091fiscal`, `qa091purch` and `qa091fdocs` exist on test.api (credentials in `.env`, `MBE_QA091FISCAL_*`, `MBE_QA091PURCH_*` and `MBE_QA091FDOCS_*`).
  - They join `tool/seed_test_accounts.py` in T036, since the live test uses them.
  - The live test skips them when absent.
- **23 alone:** `qa091fdocs` gets the fiscal queries scoped to facility 51 (469.03 / 17 / 172.43, the same as admin in November) and the `invoices` detail (17). So 23 opens both the family and the drill-down.
- **Quickstart figures, re-checked:** the one November supplier is id 86, DEACERO, S.A. DE C.V. (1,050.60, 10 orders, ordered 24.938, received 3). November has a single issuer (DRA2110148A1), so the issuer filter is not offered there; 2026 to date has five (CAG190523ES5, CMR1801136L6, DRA2110148A1, RAGA840915R90, RAGM600610LJ2).
