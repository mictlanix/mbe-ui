# Data Model: Explorar and Reportes

**Spec**: [spec.md](spec.md) | **Research**: [research.md](research.md)

All types are client-side and immutable. None is persisted, except the remembered definition (R3). Every figure stays the server's decimal string until it is formatted.

## ExploreCatalog (R4)

Mapped once per session from `api.AnalyticsCatalogResponse`.

| Field | Type | Notes |
|---|---|---|
| `measures` | `List<CatalogMeasure>` | catalog order |
| `dimensions` | `Map<api.DimensionKey, CatalogDimension>` | |

**CatalogMeasure**

| Field | Type | Notes |
|---|---|---|
| `key` | `api.MeasureKey` | |
| `fallbackLabel` | `String` | the catalog's English label, used only when R5 has no string |
| `unit` | `MeasureUnit` | 085's enum: money, quantity, count, ratio, days |
| `family` | `api.Family` | grouping in the panel |
| `isBalance` | `bool` | `kind == balance` |
| `sensitive` | `bool` | informational: the catalog already omits it without cost |
| `vatAffected` | `bool` | shows the VAT control |
| `additive` | `bool` | share is sent only for additive measures |
| `dimensions` | `Set<api.DimensionKey>` | the dimensions it can be grouped or filtered by |

**CatalogDimension**: `key`, `fallbackLabel`, `grains` (`List<api.Grain>`; non-empty only for `date`).

**Derived**:
- `applies(measure, dimension)`;
- `disabledReason(dimension, chosenMeasures)`: the first chosen measure that rejects the dimension;
- `measuresByFamily`.

## ExploreDefinition (R3, R12)

| Field | Type | Rule |
|---|---|---|
| `period` | `PeriodChoice` (085) | five-year limit, history clamp |
| `facility` | `int?` | Tablero's scope rules |
| `comparison` | `ExploreComparison` | `previous` (default), `lastYear`, `none` |
| `measures` | `List<api.MeasureKey>` | 1–12, ordered, no duplicates |
| `dimensions` | `List<api.DimensionKey>` | 0–3, ordered, no duplicates |
| `grain` | `api.Grain` | meaningful only when `dimensions` contains `date`; default `month` |
| `filters` | `List<ExploreFilter>` | values grouped per dimension when sent |
| `top` | `int?` | 1–100; null means all rows |
| `showOthers` | `bool` | default true; hides the received "Otros" row only |
| `vatIncluded` | `bool` | default false |
| `sort` | `ExploreSort?` | `(key: measure or dimension wire key, descending)`; must name a chosen key |
| `stock` | `StockOptionsChoice` | five nullable ints with the server's bounds |
| `vista` | `ExploreView` | `chartAndTable` (default), `table`, `heatmap` |
| `needs` | `Set<NeedChoice>` | `customer`, `salesperson`, from a ready-made report |

**ExploreFilter**: `dimension`, `value` (the wire string), `label` (`String?`, resolved per R11).

**Methods**:
- `fromQuery(ListQuery, ExploreCatalog?, today) → (ExploreDefinition, List<DefinitionNote>)`: total. It returns notes for dropped measures and dimensions and for a clamped period.
- `toQuery()`: leaves out defaults.
- `toRequest(today, scope) → api.AnalyticsQueryRequest`. When a margin measure (`gross_margin`, `margin_pct`) is chosen, `cost_coverage` is in the catalog, it isn't chosen, and fewer than 12 measures are chosen, the request adds it (FR-013).
- `hiddenMeasures`: the measures `toRequest` added; the table and chart don't show them, and they never appear in the URL.
- `toJson()` / `fromJson()`: the store, with the same keys as the URL.
- `isRunnable`: at least one measure, and every `needs` has a filter on its dimension.
- `chartShape → ChartShape` (R6): `line`, `bar`, `heatmap` or `none`.

**Invariants, enforced by the panel and re-checked by the codec**:
- When a measure is removed, sorts and filters that no longer apply are removed.
- A dimension rejected by any chosen measure cannot be added.
- Removing `date` drops the grain from the URL.

**Transitions**:
- Every change produces a new value, which is written to the URL with `context.replace` and to the store.

## ExploreResult (R7, R13)

Mapped from `api.AnalyticsQueryResponse`.

| Field | Type | Notes |
|---|---|---|
| `asOf` | `DateTime` | the scope line |
| `effectiveGrain` | `api.Grain?` | from `definition.grain`; shows the commissions note when it differs |
| `rows` | `List<ExploreRow>` | server order |
| `others` | `ExploreRow?` | keys empty |
| `totals` | `ExploreRow` | keys empty; carries share, comparison, change and change % like any row |
| `overlapping` | `bool` | note (FR-013) |
| `coverage` | `String?` | `cost_coverage` from `totals.values`, whether the user chose it or the app added it (`hiddenMeasures`); shown when below 1 |

**ExploreRow**

| Field | Type | Notes |
|---|---|---|
| `keys` | `List<RowKey>` | `(dimension, value?, label)`; a null value is "(none)", shown as "Sin valor" |
| `values` | `Map<String, String?>` | an absent key is not shown (FR-014); a present null (e.g. an uncosted line's cost) shows an empty cell, never zero |
| `share` | `Map<String, String?>` | same rule |
| `comparison`, `change`, `changePct` | `Map<String, String?>?` | null when no comparison was requested; same rule per key |
| `drill` | `List<api.AnalyticsFilter>` | |

## Drill mapping (R8)

`kMeasureDetail: Map<api.MeasureKey, MeasureDetail>`.

**MeasureDetail** has:
- `kind` (`api.DetailKind`);
- `flag` (`api.DetailFlag?`);
- `lineLevelKind` (`api.DetailKind?`): `lines` for sales measures when a dimension is product, brand, model or label;
- `reconciles` (`bool`).

**Functions**:
- `cellTarget(row, measure, definition, access) → DetailQuery?`: null when the measure is unmapped, the row is Otros or Total, or `canOpenDetail` fails.
- `rowTarget(row, definition, access) → DetailQuery?`: non-null only when every mapped measure's target is equal.

## ReadyReport (R9)

| Field | Type | Notes |
|---|---|---|
| `id` | `String` | stable, used by spec 8 |
| `group` | `ReportGroup` | `ventas`, `productos`, `utilidad` |
| `title` | `String Function(AppLocalizations)` | |
| `target` | `ExploreTarget(ExploreDefinition template)` or `DocumentTarget(api.DetailKind kind, Set<NeedChoice> needs)` | |
| `needs` | `Set<NeedChoice>` | for Explorar targets; empty for most |

- `listed(catalog, access) → bool`: the R9 listing rule.
- `matches(query, l10n) → bool`: accent- and case-insensitive.

## ExportSource (R15)

A sealed type with two cases:
- `DetailExportSource(DetailQuery)`;
- `QueryExportSource(api.AnalyticsQueryRequest request, String title)`.

Both have equality, because the tracker keys jobs by source. `toRequest(format)` builds `api.AnalyticsExportRequest`.

## KpiFigure (085, extended, R16)

It gains `drill`, an `ExploreDefinition?`, built by `mapKpi` from `api.AnalyticsKpi.drill` with the drill's own dates as a custom period. The Tablero section swaps that for its preset when the dates match (R16). It is null when the drill names a measure the generated enum doesn't know.

## DetailQuery (085, extended, R10)

No new fields. When `alert` is null, its filter panel can change `from` and `to` through a `PeriodChoice`. The URL stays `from`/`to`, so links from 085 remain valid.
