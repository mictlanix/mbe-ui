# Contract: Repository and providers (085)

## `AnalyticsRepository` (`lib/features/analytics/domain/repositories/analytics_repository.dart`)

| Method | Endpoint (generated `AnalyticsApi`) | Returns | Errors |
|---|---|---|---|
| `familyDashboard(DashboardRequest r, AnalyticsFamily f)` | `readDashboardApiV1AnalyticsDashboardGet(start, end, facility, comparison, families: [f])` | `FamilyDashboard` | `auth.forbidden`, `facility.other_facility`, `analytics.period_invalid`, network |
| `measureUnits()` | `readCatalogApiV1AnalyticsCatalogGet()` | `Map<String, MeasureUnit>` | `auth.forbidden` (then: empty map, everything formatted as quantity) |
| `detail(DetailQuery q)` | `readDetailApiV1AnalyticsDetailPost(q.toRequest())` | `DetailPage` | `auth.forbidden`, `facility.other_facility`, 422 validation, network |
| `createDetailExport(DetailQuery q, ExportFormat f)` | `createExportApiV1AnalyticsExportsPost(AnalyticsExportRequest(format: f, detail: q.toRequest()))` | `ExportJob` | `analytics.pdf_too_large`, `auth.forbidden` (bulk 113), `analytics.export_source_invalid` |
| `exportStatus(int id)` | `readExportApiV1AnalyticsExportsAnalyticsExportIdGet(id)` | `ExportJob` | `resource.not_found`, `analytics.export_expired` |
| `downloadExport(int id)` | `downloadExportApiV1AnalyticsExportsAnalyticsExportIdFileGet(id)` (bytes) | `Uint8List` | `analytics.export_not_ready`, `analytics.export_expired`, `resource.not_found` |

- **Implementation**: `AnalyticsRepositoryImpl(Dio)` in `data/analytics_repository_impl.dart`, following `PayablesRepositoryImpl`. It uses `api.AnalyticsApi(dio, appSerializers)`, throws `AppError.server()` on a null body, and turns `DioException` into `AppError` (`_toAppError`).
- **Mapping**: in `data/analytics_mapper.dart`, a pure function, unit-tested.
- **Not sent**: `If-None-Match` (research R4).

## Providers

| Provider | Kind | Keyed by | Notes |
|---|---|---|---|
| `analyticsRepositoryProvider` | `Provider` | — | `ref.watch(dioProvider)` |
| `heldFamiliesProvider` | `Provider<List<AnalyticsFamily>>` | access | research R3 |
| `holdsCostProvider` | `Provider<bool>` | access | |
| `measureUnitsProvider` | `FutureProvider`, keepAlive | `sessionKeyProvider` | catalog once per session |
| `dashboardChoiceStoreProvider` | `Provider<DashboardChoiceStore>` | user id | prefs read/write, `analytics.dashboard.<userId>` |
| `familyDashboardProvider` | autoDispose `FutureProvider.family<FamilyDashboardView, (DashboardRequest, AnalyticsFamily)>` | resolved request + family | one per section, with retry via `ref.invalidate`; `FamilyDashboardView{dashboard, facilityRefused}` says the chosen branch was refused and the family was read without it |
| `dashboardRequestProvider` | `Provider.family<DashboardRequest?, DashboardChoice>` | choice | null = a scoped user with no facility: request nothing |
| `detailPageProvider` | autoDispose `FutureProvider.family<DetailPage, DetailQuery>` | the query | |
| `exportTrackerProvider` | `NotifierProvider<ExportTracker, Map<int, ExportJob>>`, keepAlive | `sessionKeyProvider` | polling timers, notices via `appMessengerKeyProvider` |
| `appMessengerKeyProvider` | `Provider<GlobalKey<ScaffoldMessengerState>>` | — | given to `MaterialApp.router(scaffoldMessengerKey:)` |

`DashboardRequest` is the resolved choice (`start`, `end`, `facility`, `comparison`), not the `DashboardChoice` itself. This is so that "Este mes" opened on two days is two different keys, and so that the scope rules (research R6) are applied before the request.

## Reused, not changed

- `accountsScopeProvider` (083): branch scope.
- `facilityDisplayNameProvider`: facility names.
- `orderLinkTargetProvider` (054): order row targets.
- `fileSaverProvider` (066): file saving, plus the web branch in research R15.
- `formattersProvider`: formatting.
- `localizeProblem`: errors.
