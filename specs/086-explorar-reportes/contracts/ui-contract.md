# UI Contract: Explorar and Reportes

**Spec**: [../spec.md](../spec.md) | **Research**: [../research.md](../research.md)

## Routes

| Route | Kind | Builds | Gate |
|---|---|---|---|
| `/analytics/reports` | shell branch 47 `NavBranch.analyticsReports` | `ReportsScreen(query: ListQuery.fromUri)` | `AnyPrivilegeGate(kMeasureFamilyReadPairs)` |
| `/analytics/explore` | shell branch 48 `NavBranch.analyticsExplore` | `ExploreScreen(query: ListQuery.fromUri)` | same |
| `/analytics` (085) | branch 46 | unchanged | unchanged (`kTileFamilyReadPairs`) |
| `/analytics/detail` (085) | outside the shell | gains the period control when there is no `alert` (R10) | unchanged |

- **Gate order**: the `_routeGate` clauses for the two new paths go before the `/analytics` prefix clause.
- **Without the gate**: the user is redirected home, as in 085.

## Navigation

The Análisis group lists:

| Id | Label | Icon |
|---|---|---|
| `analytics-dashboard` | Tablero | — |
| `analytics-reports` | Reportes | `Icons.summarize_outlined` |
| `analytics-explore` | Explorar | `Icons.query_stats` |

Each entry has its own gate. The group shows when any entry does.

## ExploreScreen

**Layout** (R18):
- **Expanded and Medium**: the title row (`Explorar`, plus actions), then a `Row` of the definition panel (left column) and the result.
- **Compact**: the title row, the summary button, then the result. The definition opens in a sheet.

**Title row actions**: `Exportar…` (`explore_export`), enabled when a result is shown.

**Definition panel** (`ExploreDefinitionPanel`), in this order:

1. **Período**: 085's `AnalyticsPeriodChips` plus the custom range (`explore_period_*`).
2. **Sucursal**: the branch picker, shown only for wide scope (`explore_facility`).
3. **Comparar con**: Periodo anterior, Mismo periodo del año pasado, Sin comparación (`explore_comparison`).
4. **Medidas**:
   - a search field (`explore_measure_search`), then the measures grouped by family, as checkboxes (`explore_measure_<wire>`);
   - at 12 chosen, unchosen boxes are disabled, with the helper "Máximo 12 medidas".
5. **Agrupar por**:
   - the dimensions as checkboxes (`explore_dimension_<wire>`);
   - a disabled one carries the reason as subtitle and tooltip, for example "«Pedidos» no se agrupa por «Almacén»";
   - at 3 chosen, the rest are disabled with "Máximo 3 dimensiones";
   - when `date` is chosen, a segmented grain control (`explore_grain`) offers only the catalog's grains.
6. **Filtros**: one row per filterable dimension that applies (R11). "Agregar" opens its picker. Chosen values show as `AppliedFilterField` chips with `onRemove` (`explore_filter_<dim>_<value>`).
7. **Ordenar por**: a dropdown over the chosen measures and dimensions × Ascendente/Descendente, with "Predeterminado" first (`explore_sort`).
8. **Mostrar**:
   - top N, a number field 1–100 that is empty for all rows (`explore_top`);
   - "Agrupar el resto en «Otros»" (`explore_others`).
9. **Montos**: Sin IVA / Con IVA, shown only when a chosen measure is VAT-affected (`explore_vat`).
10. **Opciones de inventario**: an expansion tile, shown only when an inventory measure is chosen. It holds five fields with bounds and hints (`explore_stock_<name>`).

**Result area** (`ExploreResultView`), in order:

1. **View tabs**: Gráfica y tabla / Solo tabla / Mapa de calor (`explore_view_*`). The heatmap tab appears only for the weekday×hour shape. "Gráfica y tabla" is disabled with the reason when no chart fits.
2. **Scope line** (`explore_scope`), for example: "1–16 dic 2026 · vs 1–16 nov 2026 · Todas las sucursales · Sin IVA · Calculado 16 dic 2026 10:42".
3. **Notes**, each an `InfoBanner`:
   - dropped by address (`explore_note_dropped`);
   - period clamped (`explore_note_clamped`);
   - overlapping (`explore_note_overlap`);
   - cost coverage, with "Ver partidas sin costo" (`explore_note_coverage`, which opens `lines`+`without_cost`);
   - commissions grain raised (`explore_note_grain`).
4. **Chart** (R6).
5. **Table** (R7): `DataTableView` with `rowTappable`, then `CatalogPagination` when there are more than 50 rows. Cell targets are `explore_cell_<row>_<measure>`.

**States**:

| State | Shows |
|---|---|
| No measure | "Elige al menos una medida" (`explore_empty_definition`); no request |
| Needs a choice | "Este reporte necesita un cliente / un vendedor", with the picker inline (`explore_need_<dim>`); no request |
| Loading (first) | `CatalogListStateView.loading` |
| Updating | the previous result plus `LinearProgressIndicator`, and "Actualizando…" |
| Empty | "Sin datos en el periodo" (or the before-history text) |
| Error | `ErrorBanner` with the localized code, a Reintentar action, and the definition left unchanged |
| No catalog measures | "No tienes medidas disponibles" |

**Compact**:
- **Summary button** (`explore_summary`): the measures, then "por" and the dimensions, then the period and comparison, ellipsized to one line, with the full text in the tooltip.
- **The sheet** has Aplicar and Limpiar. Changes in the sheet are batched and applied on Aplicar.

## ReportsScreen

- **Filter row**: `CatalogFilterBar(search: …)`, with no filters button and no actions (`reports_search`).
- **Groups**: a card per listed group, titled "Ventas", "Ventas por producto" or "Utilidad y más vendidos". Each item is a `ListTile` with a chevron (`reports_item_<id>`).
- **States**:
  - a search with no match: "Ningún reporte coincide con «…»" (`reports_no_match`);
  - no listed group: "No tienes reportes disponibles".
- **Choice dialog** for "Pedidos de un cliente o vendedor" (`ResponsiveDialog`, `reports_choice_dialog`):
  - the customer and salesperson pickers, each shown when its gate passes;
  - "Ver pedidos" is enabled when at least one is set.

## Tablero (085), changed

- **`KpiTile.onTap`**: set when the R16 conditions hold. The tap goes to the Explorar URL of `KpiFigure.drill`.

## Drill-down (085), changed

- **Period control**: when `alert` is null, the filter panel shows a "Periodo" section (presets plus range, `detail_period_*`). Applying it replaces `from`/`to` and resets `page`.

## Shared code changes

All of them are additive:
- **`DataTableView.rowTappable`** (`bool Function(T)?`): rows returning false have no tap, no hover cursor and no chevron.
- **Export plumbing**: `showAnalyticsExportDialog(context, {required ExportSource source, …})`. `ExportTracker` is keyed by `ExportSource`, and the 085 callers are migrated.
