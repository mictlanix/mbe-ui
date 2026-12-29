# Contract: screens (spec 087)

Spanish strings are the es_MX text; each has an English twin in `app_en.arb`. Keys are widget keys.

## Existencias (`/inventory/stock`, branch 34, gate 67)

**Order on the regular tier:**
1. **Filter row** (`CatalogFilterBar`):
   - a summary of the warehouse, day and product, as `FactStripRow` (`stock_selection`);
   - the tune button `stock_filter_button`, badged with the active facets.
2. **Filter panel** (`showCatalogFilterSheet`):
   - **Almacén** `stock_warehouse_filter` (`CatalogEntityPicker`, plus an option "Todos los almacenes" `stock_warehouse_all`);
   - **Al día** `stock_as_of` (a date picker from 2025-02-07 to today; "Hoy" clears it);
   - **Producto** `stock_product_filter` (`CatalogEntityPicker<ProductListItem>`);
   - **Ordenar por** `stock_sort` (Código, Existencia, Último movimiento; asc/desc);
   - with the cost privilege, the link **"Parámetros (velocidad, cobertura, entrega)…"** `stock_parameters`, which goes to Explorar with `on_hand`, `days_of_cover`, `suggested_quantity` and `dead_stock_quantity` by `warehouse`, and the stock options set to the server's defaults (velocity 90, dead 180, slow cover 180).
3. **Chip row** (`stock_views`): `ChoiceChip`s keyed `stock_view_<all|reorder|stockOut|dead|slow|uncosted>`, labelled "Todo 412", "Por reabastecer 47" and so on. A count loading shows the label without the number; a count that fails shows the label alone.
4. **KPI row** (`stock_kpis`, one row, cost only):
   - Valor al costo `stock_kpi_value`;
   - Cobertura de costo `stock_kpi_coverage` (a percentage);
   - Sin costo `stock_kpi_uncosted` ("{n} productos");
   - Rotación (anual) `stock_kpi_turnover`, labelled "Rotación (anual) · {sucursal}" for one warehouse.

   Under it, the scope line `stock_scope`: "Al {fecha} · valores al costo actual".
5. **Table** `stock_table` (`DataTableView<StockPair>`, `frozenColumns: 1`):
   - Código, Producto, then Almacén (only with "Todos los almacenes");
   - Existencia, Apartado, Disponible, Por recibir;
   - Valor (cost only), Cobertura, Sugerido.

   Number columns are right-aligned. The totals sit in a strip directly under the table (`stock_total`), not in a table row:
   - "Total · {n} productos";
   - sums of Existencia, Valor (cost) and Sugerido;
   - "{n} por pedir" under Sugerido, where n is the server's count of products below their reorder point (the Por reabastecer count).
6. **Pagination:** `CatalogPagination`, 50 per page.
7. **Exportar…** `stock_export`, a body button in the title row (§VI: empty app-bar actions).

**Cells:**
- **Apartado and Disponible:** "—" on a past day.
- **Valor:** "Sin costo" when null; no column without cost.
- **Cobertura:**
  - "{n} días";
  - "Agotado" in error colour;
  - "{n} días · lento";
  - highlighted (error colour) when below reorder.
- **Sugerido:** the quantity, or "—" when zero or null.

**Row tap:** opens the product stock view, as today. The product stock view keeps "Ver kardex" (32).

**States:**

| State | Shows |
|---|---|
| Day before 2025-02-07 | `ListMessageView`: "El historial de inventario empieza el {fecha}." (`stock_before_history`). No list, chips or KPIs. |
| Loading | 085's list loading state; chips without counts. |
| Empty view | "No hay productos en esta vista." (`stock_view_empty`) |
| Error | `ErrorBanner` from the code, with Reintentar. |

**Compact tier:**
- the filter row as above;
- the chips scroll sideways in one row;
- the KPIs wrap two by two;
- the table scrolls sideways inside itself with Código frozen;
- Apartado and Por recibir are hidden, as in 071;
- Exportar becomes an icon button.

## Kardex (`/inventory/kardex` and `/inventory/kardex/view`, gate 32)

**Filter row and panel:** as 071 (product, warehouse, range). The range picker's first date is 2025-02-07, and there is no maximum length.

**Cards** (`kardex_summary`, `KpiTileRow` on wide screens, wrapping two by two on compact):
- Saldo inicial `kardex_opening`;
- Entradas `kardex_in`;
- Salidas `kardex_out`;
- Saldo final `kardex_closing`;
- with cost: Costo unitario actual `kardex_unit_cost` ("Sin costo" when null).

**Table** `kardex_table`:
- Fecha (mono), Origen, Documento (the folio, else "#{id}", #585; linked as in 071);
- Entrada, Salida, Saldo;
- Saldo valor (cost only; empty when null).

**Pagination:** server pagination, 50 per page.

**Exportar…:** `kardex_export`.

**States:**
- `incomplete`: 071's prompt.
- `reversed`: 071's message.
- `beforeHistory`: the history message.
- Loading, empty ("Sin movimientos en este rango", with the cards still shown) and error: as 071.

## Reportes (086), Inventario group

Group title "Inventario" (`reports_group_inventario`). Items are keyed `reports_item_<id>`, with the ids of research R8 and these titles:
- Existencias valorizadas;
- Por reabastecer;
- Agotados;
- Sin movimiento;
- Lentos;
- Rotación de inventario;
- Kardex;
- Resumen de movimientos.

## Explorar (086)

- Cells for `units_in`, `units_out`, `movement_documents`, `dead_stock_*` and `slow_stock_*` become taps (research R7).
- Rows keyed by `movement_type` show `kardexSourceLabel`.
- The detail screen gains the `movements` columns.
