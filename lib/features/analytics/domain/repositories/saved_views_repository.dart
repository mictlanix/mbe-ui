import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/features/analytics/domain/entities/view_run.dart';

/// Saved views and scheduled sends (spec 092, contracts/repository.md).
/// Every call throws an `AppError` on failure, so the codes and params
/// (`resource.already_exists`, `analytics.view_invalid`,
/// `analytics.recipient_ineligible`, 403, 404) reach the UI.
abstract interface class SavedViewsRepository {
  /// The caller's own views and those shared with them, in the server's order.
  Future<List<SavedView>> listViews();

  Future<SavedView> createView(
    SavedViewKind kind,
    Map<String, Object?> definition,
    SavedViewDraft draft, {
    Map<String, Object?>? presentation,
  });

  /// Sends only the fields given.
  Future<SavedView> updateView(
    int id, {
    String? name,
    ViewPeriod? period,
    List<String>? sharedWith,
  });

  /// Its schedules go with it.
  Future<void> deleteView(int id);

  /// Runs the view for today; [kind] says how to read the answer.
  Future<ViewRun> runView(int id, SavedViewKind kind);

  /// The active users who may receive view [viewId], by id; [search] matches
  /// part of the user id or name.
  Future<List<ViewRecipient>> listRecipients(int viewId, {String? search});

  Future<List<Schedule>> listSchedules();

  Future<Schedule> createSchedule(int viewId, ScheduleDraft draft);

  /// Never sends the view.
  Future<Schedule> updateSchedule(int id, ScheduleChanges changes);

  Future<void> deleteSchedule(int id);

  Future<SendPage> listSends(int id, {int skip = 0, int limit = 20});
}
