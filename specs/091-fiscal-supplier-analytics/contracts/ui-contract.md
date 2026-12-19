# UI contract: Fiscal y proveedores

**Research**: [../research.md](../research.md) | **Data model**: [../data-model.md](../data-model.md)

Keys are stable for tests.

## Page `/analytics/fiscal` (`fiscal_page`)

**Strip** (`CatalogFilterBar`):
- `AnalyticsPeriodChips` (`fiscal_period_*`);
- the filters button (`fiscal_filters`), badged, holding Sucursal (wide scope only), Emisor and the Compras filters;
- Exportar… (`fiscal_export`), an icon on compact.

**Captions:**
- the scope line (`fiscal_scope`): the period, branch and "sin IVA";
- `fiscal_branch_caption` "Solo tu sucursal" when the server forced the branch (R3).

## Facturación (`fiscal_invoicing`), with the fiscal family

**KPI row** (`KpiTileRow` with a group):

| Tile | Key | Tap |
|---|---|---|
| Facturado | `fiscal_kpi_invoiced` | invoices |
| Facturas | `fiscal_kpi_invoices` | invoices |
| IVA trasladado | `fiscal_kpi_output_vat` | invoices |
| Ventas sin facturar | `fiscal_kpi_uninvoiced` | uninvoiced lines |
| Group `fiscal_kpi_more`: Cobertura de facturación, Retraso promedio | `fiscal_kpi_coverage`, `fiscal_kpi_lag` | none |

**With an issuer chosen:**
- Ventas sin facturar and the group are absent;
- `fiscal_issuer_caption` reads "Ventas sin facturar, cobertura y retraso cubren todos los emisores; no se separan por emisor." (R4).

**Type table** (`fiscal_types`, `DataTableView`):
- **Columns:** Tipo, Timbrados, Cancelados, Pendientes, Total.
- **Rows** `fiscal_type_<wire>`, cells `fiscal_type_<wire>_<status>` and `fiscal_type_<wire>_total`;
- **No total row** (R5; the KPI row carries the period's totals);
- **Taps:** a tappable cell opens `invoices` with its type and status (R6); Pendientes cells never open one (the server's pending filter fails, mbe-api#399);
- **Nota de crédito and Recibo de pago Pendientes:** "—" until the server is fixed;
- **Nota de crédito Total:** "—" with a tooltip "El servidor aún no envía el importe de las notas de crédito".

**Empty period:** zeros in the row; the table shows its zero counts, with no empty state, since the three types always list.

## Compras por proveedor (`fiscal_purchases`), with the purchases family

**Agrupar por:** a `SegmentedButton` (`fiscal_group_proveedor`, `_producto`, `_mes`).

**Table** (`fiscal_purchases_table`):

| Column | Shown | Format |
|---|---|---|
| Proveedor / Producto / Mes | always | name; mono for the month |
| Compras | always | currency |
| Órdenes | always | count |
| Pedido | always | quantity |
| Recibido | always | quantity |
| P. compra prom. | always | currency |
| P. venta prom. | product or month grouping | currency |
| Diferencia | product or month grouping, with cost | percent |

**Rows and total:**
- rows are `fiscal_purchases_row_<value>`; a row's Compras (`fiscal_purchases_<value>_amount`) opens `purchases`;
- the total row is `fiscal_purchases_total`;
- under supplier grouping, a caption `fiscal_supplier_caption` says the sale price and the difference only exist by product or month (R7).

**Note** (`fiscal_purchases_note`): "Precios antes de impuestos. Las partidas a precio cero no cuentan en el precio promedio."

**Abrir en Explorar:** `fiscal_purchases_explore` (R8).

## Drill-down (085), new kinds

| Kind | Title | Columns | Sum tiles | Row opens |
|---|---|---|---|---|
| `invoices` | Documentos fiscales | Folio, Fecha, Tipo, Estado, Emisor, Cliente, UUID, Subtotal, IVA, Total | Documentos, Facturado, IVA trasladado, Recibos de pago | the fiscal document (23) |
| `uninvoiced_lines` | Ventas sin facturar | Folio, Fecha, Cliente, Producto, Vendido, Facturado, Importe, Días | Importe, Cantidad | the sales order (7) |
| `purchases` | Partidas de compra | Fecha, Proveedor, Producto, Cantidad, Recibido, P. unitario, P. anterior, Cambio, Importe | Importe, Cantidad, Recibido | the purchase order (20) |

## Elsewhere

- **Descargas CSV:** a Facturas card (`downloads_facturas`) after Compras.
- **Reportes:** the group `reports_group_fiscal` with the six entries of R11 (`report_<id>`).
- **The choice dialog:** a supplier picker (`report_choice_supplier`) for `NeedChoice.supplier`.
- **Explorar:** the R9 measures' cells are tappable.

## Strings (es / en, new arb keys, compact one-line style)

| Group | Strings |
|---|---|
| Navigation and page | Fiscal y proveedores / Fiscal and suppliers |
| Section titles | Facturación / Invoicing; Compras por proveedor / Purchases by supplier |
| KPI tiles | Facturado, Facturas, IVA trasladado, Ventas sin facturar, Cobertura de facturación, Retraso promedio ({n} días) |
| Type table | Tipo, Timbrados, Cancelados, Pendientes, Total; Factura, Nota de crédito, Recibo de pago |
| Compras | Agrupar por, Proveedor, Producto, Mes, Compras, Órdenes, Pedido, Recibido, P. compra prom., P. venta prom., Diferencia |
| Captions and notes | the issuer caption, the supplier caption, the note, the credit-note tooltip, Solo tu sucursal |
| Drill-down | the titles, columns and sum labels |
| Reportes | the group and its six entries |
| Descargas | the Facturas card |

Existing keys are reused where they exist; implement checks each one first.
