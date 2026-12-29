# Contract: screens (spec 088)

Spanish strings are the es_MX text; each has an English twin in `app_en.arb`. Keys are widget keys.

## Cuentas por cobrar (`/sales/receivables`, gate 18), extended

**Order on the regular tier:**
1. **Filter row** (`CatalogFilterBar`):
   - 083's `ReceivablesFiltersButton`;
   - in actions, **Exportar…** `receivables_export` (7 read).
2. **Filter panel** (083's `ReceivablesFiltersPanel`) gains **Periodo de cobranza** `receivables_collection_period`, a dropdown:
   - "Mes pasado (nov 2026)" (default);
   - "Este mes (al {hoy})";
   - "Últimos 3 meses", "Últimos 6 meses", "Últimos 12 meses";
   - each of the last 12 complete months by name.
3. **083's scope banner**, unchanged.
4. **KPI row** (`KpiTileRow`, `fillRow: true`, one row):
   - Adeudo `receivables_totals_owed`;
   - Vencido `receivables_totals_overdue`;
   - DSO `receivables_kpi_dso`: "{n} días", with the change "{±n} días vs periodo anterior";
   - CEI `receivables_kpi_cei`: a percentage, with the change in points;
   - the group (`KpiTileGroup`, paged):
     - Al corriente `receivables_totals_current`;
     - 1–30, 31–60, 61–90 and 90+ days (083's keys);
     - Vencía en el periodo `receivables_kpi_due`;
     - Cobrado de lo que vencía `receivables_kpi_due_collected`;
     - Ventas a crédito `receivables_kpi_credit_sales`.

   The DSO and CEI labels carry the period: "DSO · nov 2026". The tooltip gives the dates and the definition.
5. **Table** (083), plus:
   - a trailing column "360" with an `IconButton` `receivables_360_<id>` (tooltip "Cliente 360"), shown when the user can open Cliente 360;
   - with 7, the Al corriente, Vencido and range cells are links (`receivables_cell_<bucket>_<id>`) that open the detail.
6. **Pagination:** unchanged.

**States:**
- **The collection query loading:** the DSO and CEI tiles show the loading placeholder of `KpiTile`.
- **It fails:** they show "—" with a retry tooltip. The list is unaffected.
- **DSO null:** "—", with the tooltip "Sin ventas a crédito en el periodo".

**Compact tier:** 083's `FactStripRow`, which already lists every figure as wrapping facts, gains the five collection figures after the aging ones (DSO, CEI, Vencía en el periodo, Cobrado de lo que vencía, Ventas a crédito). Exportar… moves into the bar's overflow, as `CatalogFilterBar` does on compact. The 360 column stays last.

## The customer's account (`receivable_account_screen.dart`)

`_StatementActions` gains **Cliente 360** `receivable_account_360` (an `OutlinedButton` with an icon), shown when the user can open Cliente 360.

## The customer record (`/customers/:customerId`)

`CustomerForm` gains, above its first section and only for an existing customer, a `TextButton` **Ver análisis** `customer_view_analytics`, shown when the user can open Cliente 360.

## Cliente 360 (`/analytics/customers/:customerId`, pushed)

**Regular tier:**
1. **App bar:** `RecordBackButton`; the title is the customer's name; no actions.
2. **Subline** `customer360_subline` (with 2): "{código} · Crédito {n} días". The code is mono.
3. **Filter row** (`CatalogFilterBar`):
   - the period chips (085), keyed `customer360_period_<last12|year|lastMonth|custom>`;
   - Sucursal `customer360_facility`, when the user sees more than one branch;
   - in actions, Exportar… `customer360_export`.
4. **Scope line:** "{desde} – {hasta} · saldo a hoy" (dates mono).
5. **KPI row** `customer360_kpis`:
   - Ventas netas `customer360_kpi_net_sales` (change), which opens orders;
   - Devoluciones `customer360_kpi_refunds`, which opens refunds;
   - Pagos recibidos `customer360_kpi_collected`, when sent;
   - Margen `customer360_kpi_margin`, when sent: amount, with "{pct}" under it and, when the cost coverage is below
     100 %, "Sobre el {pct} de las ventas" (#577);
   - the group: Última compra `customer360_kpi_last_purchase` (a mono date, or "Sin compras") and Pedidos por mes `customer360_kpi_orders_per_month`.
6. **Two columns.**
   - **Left:**
     - **Antigüedad del saldo (hoy)** `customer360_aging`: five rows in fixed order (Al corriente, 1–30, 31–60, 61–90, 90+), each with its amount and the server's share. With 7, each row links to the receivables detail.
     - **Productos más comprados** `customer360_top_products`: `DataTableView` with Producto (the server's label, which carries the code) and Ventas netas, and an Otros row. The route sends no separate code.
     - **Devoluciones** `customer360_refunds` (22): `DataTableView` with Folio, Fecha and Monto, paged by 10.
   - **Right:** **Crédito** `customer360_credit`, a card with Saldo, Límite de crédito, Uso del crédito and Vencido.
     - The link "Ver cartera del cliente" `customer360_open_account` (18).
     - For a branch-scoped user: "Límite y uso de toda la empresa".

**Compact tier:** one column. The KPI row wraps two by two (`twoUpWidth`); then Crédito, Antigüedad, Productos and Devoluciones. Tables scroll sideways inside themselves. The whole page scrolls as one.

**States:**
- **Loading:** `ListLoadingView` under the filter row.
- **Error:** `ErrorBanner` with retry; `resource.not_found` reads "Cliente no encontrado".
- **No sales section:** no sales tiles and no top products.
- **No receivable section:** no aging and no credit card.
- **Empty top products:** "Sin compras en el periodo".

## Reportes › Clientes y cobranza

The group title is "Clientes y cobranza" (`reports_group_cobranza`).

| Entry | Key |
|---|---|
| Cartera por antigüedad | `report_receivables_aging` |
| Desempeño de cobranza | `report_collection_performance` |
| Cartera al cierre de mes | `report_receivables_month_end` |
| Ventas a crédito y cobranza por mes | `report_credit_collection_by_month` |
| Cliente 360 | `report_customer_360`: the choice dialog with the customer picker only, then push |

## Explorar

- **Range values** read "Al corriente", "1–30 días", "31–60 días", "61–90 días" and "Más de 90 días", in that order.
- **Due-range values** read "Vencido", "Vence en 1–7 días" and so on.
- **The empty agent or salesperson value** reads "Sin agente".
- **Customer labels** link to Cliente 360 (`explore_customer_360_<id>`).
- **The 2025 note** `explore_receivables_2025_note`: "Los cierres de 2025 pueden subestimar el saldo".

## Drill-down: kind `receivables`

- **Title:** "Cartera abierta al {fecha}".
- **Columns:** Folio (frozen, mono, a link to the order), Fecha (mono), Sucursal, Cliente, Vendedor, Saldo, Vencimiento (mono), Días vencido, Rango.
- **Sum tile:** "Saldo".
- **Flag chip:** "Solo vencidos" when `overdue` is set.
