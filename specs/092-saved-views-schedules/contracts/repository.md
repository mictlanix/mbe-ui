# Contract: saved views and schedules repository

**Data model**: [../data-model.md](../data-model.md)

## `SavedViewsRepository` (`lib/features/analytics/domain/repositories/saved_views_repository.dart`)

Over the generated `AnalyticsApi`. Every call maps `DioException` to `AppError` through the existing problem mapping, so `resource.already_exists`, `analytics.view_invalid`, `analytics.recipient_ineligible` and `auth.forbidden` reach the UI with their params (R13).

| Method | Request | Returns |
|---|---|---|
| `listViews()` | `GET /analytics/views` | `List<SavedView>` (the server's order, by name) |
| `createView(kind, definition, SavedViewDraft)` | `POST /analytics/views` | `SavedView` |
| `updateView(id, {name?, period?, sharedWith?})` | `PATCH /analytics/views/{id}` with only the given fields | `SavedView` |
| `deleteView(id)` | `DELETE /analytics/views/{id}` | `void`; its schedules go with it (R1) |
| `runView(id)` | `POST /analytics/views/{id}/run` | `ViewRun`: the resolved start and end when the answer has them (query, dashboard, customer), and for a query the returned `AnalyticsQueryRequest` |
| `listSchedules()` | `GET /analytics/schedules` | `List<Schedule>` |
| `createSchedule(viewId, ScheduleDraft)` | `POST /analytics/schedules` | `Schedule` |
| `updateSchedule(id, ScheduleDraft changes)` | `PATCH /analytics/schedules/{id}`, never `analytics_view` | `Schedule` |
| `deleteSchedule(id)` | `DELETE /analytics/schedules/{id}` | `void` |
| `listSends(id, {skip, limit = 20})` | `GET /analytics/schedules/{id}/sends` | `SendPage` |

**`runView` parsing:** the generated `anyOf` answer is read by the view's kind, which the caller passes in, not by guessing the shape:
- query → `AnalyticsQueryResponse.definition`;
- dashboard → `AnalyticsDashboardResponse.definition`;
- customer → `AnalyticsCustomerResponse.start` and `end`;
- detail → no dates (G1).

The rest of the answer is dropped, because the screen queries again (R5).

**Users (administrators only, until G3):** the pickers call the auth feature's public `userRepositoryProvider.list(search:, status: active)`. No new user call is added.

## Providers (`lib/features/analytics/presentation/views/saved_views_providers.dart`)

| Provider | Kind | Notes |
|---|---|---|
| `savedViewsProvider` | autoDispose `AsyncNotifier<List<SavedView>>` | `refresh()` after any create, update or delete. |
| `schedulesProvider` | autoDispose `AsyncNotifier<List<Schedule>>` | Watches `savedViewsProvider` to name views and decide `isMine`. |
| `scheduleSendsProvider((scheduleId, page))` | autoDispose `FutureProvider` | One page. |
| `viewOpenerProvider(viewId)` | autoDispose `FutureProvider<Uri>` | Runs the view and returns the target address (R5). The opener screen `go`es there with `replace`. |

The save, edit, copy, delete and schedule actions are methods on the two notifiers. They return the saved entity, or throw the `AppError`, which the dialog shows inline.

## Fakes

`test/unit/features/analytics/fake_saved_views_repository.dart`:
- keeps views, schedules and sends in memory;
- records each call;
- takes per-method failure handlers to simulate 409, 422 `recipient_ineligible`, 403 and 404.

`saved_views_fixtures.dart` holds one view of each kind, plus one shared view, in the probe's shapes (R1):
- **schedules:** weekly, monthly day 31, and one on another owner's view;
- **sends:** one each for sent, failed (`analytics.attachment_too_large`), skipped (`email.no_recipients`) and running.
