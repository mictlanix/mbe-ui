# Data model: Saved views and scheduled sends

**Spec**: [spec.md](spec.md) | **Research**: [research.md](research.md)

All entities are freezed, in `lib/features/analytics/domain/`, and mapped from the generated models in `data/saved_views_mapper.dart`. Nothing is stored on the device (§VII).

## SavedView

From `AnalyticsViewResponse`.

| Field | Type | From | Notes |
|---|---|---|---|
| `id` | `int` | `analyticsViewId` | |
| `name` | `String` | `name` | Unique per owner (409 otherwise). |
| `kind` | `SavedViewKind` | `kind` | `report` (query), `dashboard`, `detail`, `customer`. |
| `owner` | `String` | `owner` | User id. |
| `definition` | `Map<String, Object?>` | `definition` | The kind's request without dates (R3). Kept as plain JSON; only `SavedViewTarget` reads it. |
| `period` | `ViewPeriod` | `period` | |
| `sharedWith` | `List<String>` | `sharedWith` | Shown to the owner only; empty for others. |
| `modifiedAt` | `DateTime` | `modificationTime` | Business time, not shown in the list. |

**Derived for a given user id:** `isMine` (`owner == userId`) and `isShared` (`!isMine`).

## ViewPeriod

From `AnalyticsPeriod`.

| Field | Type | Rule |
|---|---|---|
| `key` | `ViewPeriodKey` | One of the twelve server keys. |
| `days` | `int?` | `lastNDays` only; 1–3,650. |
| `start`, `end` | `DateTime?` | `fixed` only; `start <= end`. |

- **`fromScreen(PeriodChoice)`:** the screen's preset maps to its key (R4 table), and a custom range becomes `fixed`.
- **`label(l10n, formatters)`:** the key's name, "Últimos N días", or the two dates.
- **`resolveForDetail(today)`:** the start and end of the period for `today`, with weeks starting Monday. It is used **only** for detail views until G1 ships (R5).

## SavedViewTarget

The bridge between a screen and a view, in `domain/saved_view_target.dart`. It is a sealed class with one case per kind:

| Case | Built from (saving) | Definition | Opened to (address) |
|---|---|---|---|
| `ReportTarget` | `ExploreDefinition` + scope | `toRequest` JSON minus `start`/`end`; facility left out for a scoped user | `explorePath` with the run's `AnalyticsQueryRequest` mapped back into an `ExploreDefinition`, custom range = the run's dates |
| `DashboardTarget` | `DashboardChoice` | `{facility, comparison}` | `analyticsPath` with the Tablero's own period parameters set to the run's `definition.start`/`end`, plus facility and comparison |
| `DetailTarget` | `DetailQuery` | request minus `start`, `end`, `skip`, `limit` | `DetailQuery.toUri(analyticsDetailPath)` with dates from `ViewPeriod.resolveForDetail` (G1), page 1 |
| `CustomerTarget` | customer id + facility | `{customer, facility}` | `customer360Path(customer)` with the run's `start`/`end` |

**Invariant:** `SavedViewTarget.fromView(view).toDefinition()` gives back `view.definition`, apart from keys the server added as defaults (round-trip test).

## SavedViewDraft

What the save and edit dialogs produce.

| Field | Rule |
|---|---|
| `name` | Required and trimmed. Any length limit is the server's, shown as its localized refusal. |
| `period` | A valid `ViewPeriod`. |
| `sharedWith` | Administrators only (FR-008); otherwise always empty on create and left out on update. |

## Schedule

From `AnalyticsScheduleResponse`.

| Field | Type | From | Notes |
|---|---|---|---|
| `id` | `int` | `analyticsScheduleId` | |
| `viewId` | `int` | `analyticsView` | Fixed for the schedule's life. |
| `cadence` | `ScheduleCadence` | `cadence` | `daily`, `weekly`, `monthly` |
| `weekdays` | `List<int>` | `weekdays` | 1 (Monday) to 7; `weekly` only, at least one. |
| `monthDay` | `int?` | `monthDay` | 1–31; `monthly` only. |
| `time` | `({int hour, int minute})` | `timeOfDay` `"HH:MM:SS"` | Business time; seconds dropped. |
| `format` | `ScheduleFormat` | `format` | `pdf`, `xlsx`, `csv`; a dashboard view allows `pdf` only. |
| `subject` | `String` | `subject` | Required. |
| `recipients` | `List<String>` | `recipients` | User ids. |
| `enabled` | `bool` | `enabled` | |
| `nextRunAt` | `DateTime` | `nextRunTime` | Business time, shown as sent. |

**Derived against the loaded views:**
- `viewName`: the view's name, or null when it isn't listed (G2);
- `isMine`: the schedule's view is in the list and is the caller's own.

## ScheduleDraft

What the editor produces. The rules are checked before sending:
- `weekly` needs at least one weekday;
- `monthly` needs a day from 1 to 31;
- `subject` is required;
- `format` is `pdf` when the view is a dashboard.

**Create** sends every field, with `analytics_view`. **Update** sends only the changed fields, and never `analytics_view`.

## ScheduleSend

From `AnalyticsSendResponse`.

| Field | Type | Notes |
|---|---|---|
| `id` | `int` | |
| `occurrence` | `DateTime` | The run the send was for, in business time. |
| `startedAt`, `finishedAt` | `DateTime`, `DateTime?` | |
| `outcome` | `SendOutcomeKind` | `sent`, `failed`, `skipped`, `running`. A run left over 10 minutes already comes as `failed`. |
| `code` | `String?` | A failure's or skip's code, localized through `localizeProblem`. |
| `sentTo`, `dropped` | `List<String>` | User ids. |
| `size` | `int?` | Bytes; shown as KB or MB. |
| `rowCount` | `int?` | |

**Page:** `SendPage {items, total}` from `ListResponseAnalyticsSendResponse`, with `skip` and `limit` at 20.

## Routes and state

| Route | Branch | State in the address |
|---|---|---|
| `/analytics/views` | 52 | `?propietario=mias|compartidas` (the facet; none means Todas) and `?pagina=n`. |
| `/analytics/views/:viewId` | 52 | None. It runs the view and replaces itself with the target address. |
| `/analytics/schedules` | 53 | `?activo=si|no` (the tri-state facet; none means Todos) and `?pagina=n`. |
| `/analytics/schedules/:scheduleId` | 53 | `?pagina=n` (the history page). |

## Shared additions (additive)

- `NavBranch.analyticsViews = 52` and `analyticsSchedules = 53`, with their nav entries, gated by `kMeasureFamilyReadPairs`.
- `analytics_paths.dart`:
  - `analyticsViewsPath`, `analyticsViewPath(id)`;
  - `analyticsSchedulesPath`, `analyticsSchedulePath(id)`.
- `localize_problem.dart`: the codes and resource labels in R13.
- `analytics_value_format.dart`: `formatFileSize(bytes, formatters)`.
- A "Guardar vista" action on Explorar, the Tablero, the drill-down and Cliente 360, each building its `SavedViewTarget`.
