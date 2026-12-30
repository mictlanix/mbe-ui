# Contract: UI (spec 090)

## Comisiones del mes (`/commissions/:year/:month`, gate 112 read)

Top to bottom, one vertical scroll at every width (the strip stays above):

1. **Strip** (spec 078's `FactStripRow`): ‹ month ›, the status chip, **Provisional** (`StatusChip`, warning tone, key `commission_provisional`) when the month is open, the agent chip; trailing: **Exportar…** (`commission_export`; icon form at compact width or scaled text) and the filters button.
2. **Audit line** and the live-calculation banner (spec 078, unchanged).
3. **KPI row** (`KpiTileRow`, key `commission_kpis`): Comisión (tap → drill-down, inert at zero), Base, Partidas. Caption under it when `branchOnly`, except in Mis comisiones (#628): "Solo agentes de tu sucursal."
4. **Agrupar por** (`SegmentedButton`, key `commission_group_by`): Agente (absent with an agent chosen), Etiqueta, Participación; URL `agrupar`.
5. **Table** (`DataTableView`, shrink-wrapped; compact: name + commission rows in a `Card`), key `commission_groups_table`:
   - Agente: Agente, Esquema, Base, Partidas, Comisión; row tap chooses the agent.
   - Etiqueta / Participación: Etiqueta or Participación, Base, Partidas, Comisión; a non-zero Comisión opens the drill-down; `(none)` reads "Sin etiqueta".
   - A last row "Total del mes" with the KPI totals; empty state "No hay comisiones en este mes."
6. **Últimos 6 meses** (card, key `commission_series`): `AnalyticsBarChart` with `faded` for provisional months, "Claro = provisional.", **Abrir en Explorar** (`commission_series_explore`).
7. **Chosen agent's lines** (spec 078, unchanged) when an agent is chosen.
8. **Actions** (spec 078, unchanged).

A failed summary or series shows its own `ErrorBanner` with Reintentar inside its area; the rest of the screen keeps working.

## Mis comisiones (`/my-commissions/:year/:month`, `CommissionAgentGate`)

Finanzas entry "Mis comisiones" after Comisiones (`my-commissions`). Same section as above (3–6) with:
- strip: ‹ month ›, Provisional from the series slot of the month, Exportar…;
- Agrupar por: Etiqueta (default), Participación;
- no audit line, banner, agent chip or filter, lines table, actions or Abrir en Explorar (an agent without 112 can't open Explorar).

`/my-commissions` redirects to the current month.

## Drill-down (`/analytics/detail`, kind `commission_lines`)

Title "Partidas de comisión". Columns: Pedido, Pagado, Cliente, Producto, Etiqueta, Participación, Base, Tasa, Comisión, plus Agente for holders of 112. Sums: Comisión, Base. Row → the sales order with 7 read. Compact: 085's fact rows.

## Explorar

Cells of `commission`, `commission_base`, `commission_lines` open the drill-down (`(none)` rows inert, as 085).

## Descargas CSV

A fourth card **Comisiones** ("Partidas de comisión del periodo: pedido, producto, etiqueta, participación, base y comisión"), with 112 read.

## Reportes › Comisiones

Comisiones del mes por agente · Comisiones por etiqueta · Comisiones por participación · Comisiones de los últimos 6 meses (research R11). Absent without 112.

## Strings (es; en mirrors)

Provisional · Exportar… · Agrupar por · Agente · Etiqueta · Participación · Base · Partidas · Comisión · Sin etiqueta · Solo agentes de tu sucursal. · Últimos 6 meses · Claro = provisional. · Sin partidas · Abrir en Explorar · Mis comisiones · Partidas de comisión · Comisiones (Reportes group and CSV card) and the four report titles.
