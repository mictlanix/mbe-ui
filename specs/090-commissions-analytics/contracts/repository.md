# Contract: repositories (spec 090)

## `CommissionAnalyticsRepository` (feature `commissions`, new)

`lib/features/commissions/domain/repositories/commission_analytics_repository.dart`, implemented over the generated `AnalyticsApi` in `data/commission_analytics_repository_impl.dart`.

```dart
Future<CommissionSummary> summary(CommissionSummaryKey key);
Future<CommissionSeries> series(CommissionSeriesKey key);
```

**`summary`** → `POST /analytics/query`:
- `measures`: `commission`, `commission_base`, `commission_lines`;
- `dimensions`: `[key.groupBy.dimension]`;
- `start`/`end`: the month's first and last day;
- `filters`: `salesperson = key.agentId` when set;
- no `facility`, no `comparison`, no `top`.

Maps `totals.values` and each row (value, label, values, drill). `branchOnly` = the response's `definition.facility != null`.

**`series`** → `POST /analytics/query`:
- `measures`: `commission`; `dimensions`: `date`, `commission_status`; `grain`: `month`;
- `start`: first day of `key.month` minus 5 months; `end`: last day of `key.month`;
- `filters`: `salesperson` as above.

Places each row in its slot by its `date` value; slots without a row stay null.

**Errors**: `DioException` → `AppError` through the shared mapper; codes localized as R13 lists.

**Providers** (`presentation/periods/commission_analytics_providers.dart`): `commissionSummaryProvider(key)` and `commissionSeriesProvider(key)`, both autoDispose; the month screen invalidates them with spec 078's month after close, reopen or pay.

**Fakes**: `FakeCommissionAnalyticsRepository` (test/helpers) returning fixtures from `commission_analytics_fixtures.dart` (August 2026 shapes from research R1, including a `(none)` label row and a series with a missing month).

## `AuthRepositoryImpl.me()` (feature `auth`, extended)

After `/auth/me`, when the user is not an administrator, lacks 112 read and has an employee: `AnalyticsApi.readCatalogApiV1AnalyticsCatalogGet()`; `readsOwnCommissionsOnly = measures.any((m) => m.family == 'commissions')`. Any `DioException` → false (the sign-in never fails on it). The repository receives `AnalyticsApi` from the same `Dio` as `AuthApi`.

## Analytics repository (unchanged)

The drill-down (`detail`), export (`startExport`, `exportStatus`, file) and catalog calls are 085's; `commission_lines` is only a new kind value.
