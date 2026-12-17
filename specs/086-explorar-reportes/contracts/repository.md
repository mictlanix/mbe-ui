# Repository Contract: Explorar and Reportes

**Spec**: [../spec.md](../spec.md) | **Research**: [../research.md](../research.md)

All calls go through the generated `AnalyticsApi` (§III). There is no raw Dio.

## AnalyticsRepository (085, extended)

| Method | Endpoint | Returns | Notes |
|---|---|---|---|
| `catalog()` **new** | `GET /api/v1/analytics/catalog` (`readCatalogApiV1AnalyticsCatalogGet`) | `ExploreCatalog` | mapped by `mapExploreCatalog` |
| `measureUnits()` | (derived) | `Map<String, MeasureUnit>` | now reads from `catalog()`'s result; no second call |
| `query(api.AnalyticsQueryRequest)` **new** | `POST /api/v1/analytics/query` (`queryApiV1AnalyticsQueryPost`) | `ExploreResult` | mapped by `mapExploreResult` |
| `createExport(ExportSource, ExportFormat)` **renamed** | `POST /api/v1/analytics/exports` | `ExportJob` | replaces `createDetailExport`; `QueryExportSource` fills `query` |
| `familyDashboard`, `detail`, `exportStatus`, `downloadExport` | unchanged | | |

## Providers

| Provider | Kind | Notes |
|---|---|---|
| `exploreCatalogProvider` | keepAlive, reset on session change | `auth.forbidden` becomes an empty catalog |
| `measureUnitsProvider` (085) | keepAlive | now `ref.watch(exploreCatalogProvider)` mapped to units |
| `exploreDefinitionStoreProvider` | plain | SharedPreferences `analytics.explore.<userId>` |
| `exploreResultProvider(api.AnalyticsQueryRequest)` | autoDispose family | only the current key is watched (R14) |
| `readyReportsProvider` | computed | listed reports per catalog and access |

## Mapping rules

- **Decimal strings stay strings.** Only `formatValue` (085) formats them.
- **Absent keys** in `values`, `share`, `comparison`, `change` or `change_pct` stay absent. Nothing is defaulted to `"0"`.
- **Row keys**: `value: null` maps to `RowKey(value: null, label: <server label>)`.
- **Unknown values**: an unknown `MeasureKey` or `DimensionKey` from the catalog is skipped. The generated enums deserialize unknown values as null-safe fallbacks, as in 085 R18.

## Fakes

`FakeAnalyticsRepository` (085) gains:
- `catalogResult`, `queryResult` and `queryHandler`;
- `queryCalls` and `exportCalls`, which now record `ExportSource`.

`analytics_fixtures.dart` gains `catalogFixture()`, `queryResponseJson(...)` and `exploreResultFixture(...)`.
