# Error Messages and Strings: Explorar and Reportes

**Spec**: [../spec.md](../spec.md) | **Research**: [../research.md](../research.md) R17, R5

## API codes → IN (058 `code-scope.tsv` and `localizeProblem`)

| Code | Params | es | en |
|---|---|---|---|
| `analytics.too_many_dimensions` | max, given | Puedes agrupar por {max} dimensiones como máximo. | You can group by at most {max} dimensions. |
| `analytics.dimension_not_applicable` | measure, dimension | «{measure}» no se puede agrupar ni filtrar por «{dimension}». | "{measure}" can't be grouped or filtered by "{dimension}". |
| `analytics.sort_invalid` | sort | No se puede ordenar por «{sort}». | Can't sort by "{sort}". |
| `analytics.period_not_month_end` | — | Esta medida necesita un periodo que empiece el día 1 y termine a fin de mes o hoy. | This measure needs a period from the 1st to a month end or today. |
| `analytics.stock_options_invalid` | — | Las opciones de inventario no son válidas. | The inventory options aren't valid. |

- **Measure and dimension names**: `{measure}` and `{dimension}` are wire keys, passed through `measureLabel` and `dimensionLabel` (R5).
- **New TSV rows**: `period_not_month_end` and `stock_options_invalid` are added (they are missing today).
- **Route column**: `POST /analytics/query` is added to `analytics.period_invalid`, `analytics.before_history`, `auth.forbidden` and `facility.other_facility`.
- **PDF limit**: `POST /analytics/exports` (query source) already reaches `analytics.pdf_too_large`.

## Screen strings (ARB, es and en)

Counts are approximate.

| Group | About | Examples |
|---|---|---|
| Measure names | 76 | `analyticsMeasureNetSales` "Ventas netas", `analyticsMeasureMarginPct` "Margen %" |
| Dimension names | 26 | `analyticsDimensionSalesperson` "Vendedor", `analyticsDimensionPaymentTerms` "Condición de pago" |
| Grains | 5 | Día, Semana, Mes, Trimestre, Año |
| Explorar panel | 30 | Medidas, Agrupar por, Filtros, Ordenar por, Mostrar, Montos, Opciones de inventario, Máximo 12 medidas, Máximo 3 dimensiones, Predeterminado |
| Explorar result | 20 | the view tabs, the scope line pieces, Otros, Total, Sin valor, the five notes, Actualizando…, the states |
| Reportes | 30 | group titles, about 22 report titles, the search hint, no match, the choice dialog |
| Drill-down period | 2 | Periodo |
| Nav | 2 | Reportes, Explorar |

Every string uses `formattersProvider` for numbers and dates. None is concatenated across locales (§V).
