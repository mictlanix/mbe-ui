# Data model: Commissions analytics (spec 090)

Every amount is the server's decimal string; counts are ints as sent. Nothing here is computed on the client.

## Session

### `User` (core, extended)

| Field | Type | Notes |
|---|---|---|
| `readsOwnCommissionsOnly` | `bool`, default false | Set by `AuthRepositoryImpl.me()` (research R2): non-administrator, no 112 read, has an employee, and `GET /analytics/catalog` lists a `commissions`-family measure. Never set from privileges. |

`AccessControlService.readsOwnCommissionsOnly` returns it (false while signed out).

### `NavGate` (core, extended)

- `CommissionAgentGate()`: allowed when `access.readsOwnCommissionsOnly`.
- `AnyPrivilegeGate(pairs, {allowOwnCommissions = false})`: allowed when any pair holds, or when `allowOwnCommissions` and `access.readsOwnCommissionsOnly`.

Every switch over `NavGate` gains the new case: `_isVisible` (nav), the router redirect.

## Commissions (feature `commissions`)

### `CommissionGroupBy` (enum)

`agent` (`agente`, dimension `salesperson`), `label` (`etiqueta`, `label`), `participation` (`participacion`, `commission_participation`). `wire` is the URL value; `dimension` the API key. `fromWire(String?, {required bool agentChosen})`: unknown or absent → `agent`, or `label` when an agent is chosen; `agent` with an agent chosen → `label`.

### `CommissionSummaryKey` (freezed)

| Field | Type | Notes |
|---|---|---|
| `month` | `CommissionMonth` | spec 078's year/month value |
| `agentId` | `int?` | `salesperson` filter; null for Mis comisiones (server forces it) and for "all agents" |
| `groupBy` | `CommissionGroupBy` | |

### `CommissionSummary` (freezed)

| Field | Type | Notes |
|---|---|---|
| `commission` | `String` | `totals.values.commission` |
| `base` | `String` | `totals.values.commission_base` |
| `lines` | `int` | `totals.values.commission_lines` |
| `rows` | `List<CommissionGroupRow>` | server order |
| `branchOnly` | `bool` | the response's `definition.facility` is set although none was asked (research R5) |

### `CommissionGroupRow` (freezed)

| Field | Type | Notes |
|---|---|---|
| `value` | `String?` | the key's value; null for `(none)` |
| `label` | `String?` | the server's name |
| `commission`, `base` | `String` | |
| `lines` | `int` | |
| `drill` | `List<({DimensionKey dimension, String value})>` | the row's `drill`, used as the drill-down filter (`""` for none) |

### `CommissionSeriesKey` (freezed)

`month` (the last month shown) and `agentId` (`int?`). The range is the 5 months before `month` through `month`.

### `CommissionSeriesPoint` (freezed)

| Field | Type | Notes |
|---|---|---|
| `month` | `CommissionMonth` | from the row's `date` value |
| `commission` | `String` | |
| `provisional` | `bool` | the row's `commission_status == provisional` |

`CommissionSeries` = the 6 slots in order, each a `CommissionSeriesPoint?` (null: the server sent no row for that month).

## Analytics (feature `analytics`, extended)

- **`canOpenDetail`**: `commission_lines` → 112 read or `readsOwnCommissionsOnly`.
- **`kMeasureDetail`**: `commission`, `commission_base`, `commission_lines` → `MeasureDetail(commission_lines, reconciles: true)`.
- **Detail columns** for `commission_lines` (research R8) and its title.
- **`commissionLinesDetailQuery`** (`commission_detail_link.dart`, primitives only): month start/end, `agentId?`, extra filters (`drill`) → `DetailQuery(kind: commission_lines, …)`; `commissionLinesDetailLocation` the same as an address; `commissionLinesExportSource` the `DetailExportSource`.
- **`CsvFile.comisiones`**: `commission_lines`, shown with 112 read, file name `comisiones_<desde>_<hasta>.csv`.
- **`ReportGroup.comisiones`** and its four entries (research R11).

## Routes

| Path | Branch | Gate |
|---|---|---|
| `/commissions/:year/:month?agent=&agrupar=` | 37 (existing) | 112 read |
| `/my-commissions/:year/:month?agrupar=` | 50 (new, `NavBranch.myCommissions`) | `CommissionAgentGate` |
| `/analytics/detail` | (existing, pushed) | `AnyPrivilegeGate(kMeasureFamilyReadPairs, allowOwnCommissions: true)` |
