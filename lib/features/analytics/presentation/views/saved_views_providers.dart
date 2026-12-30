import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/features/analytics/domain/entities/view_run.dart';
import 'package:mbe_ui/features/analytics/domain/saved_view_target.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';

part 'saved_views_providers.g.dart';

/// The sends page size (spec 092).
const kSendsPageSize = 20;

/// The signed-in user's id, null when signed out.
@riverpod
String? savedViewsUserId(Ref ref) => switch (ref.watch(authProvider).value) {
  AuthAuthenticated(:final user) => user.userId,
  _ => null,
};

/// The caller's own views and those shared with them. Every write refreshes
/// the list; a failure is thrown as the `AppError` for the dialog to show.
@riverpod
class SavedViews extends _$SavedViews {
  @override
  Future<List<SavedView>> build() =>
      ref.watch(savedViewsRepositoryProvider).listViews();

  Future<SavedView> create(
    SavedViewKind kind,
    Map<String, Object?> definition,
    SavedViewDraft draft, {
    Map<String, Object?>? presentation,
  }) async {
    // A write from a screen that does not watch the list (Guardar vista on
    // Explorar) must not lose its notifier while it awaits.
    final link = ref.keepAlive();
    try {
      final view = await ref
          .read(savedViewsRepositoryProvider)
          .createView(kind, definition, draft, presentation: presentation);
      ref.invalidateSelf();
      return view;
    } finally {
      link.close();
    }
  }

  /// Sends only the fields given.
  Future<SavedView> edit(
    int id, {
    String? name,
    ViewPeriod? period,
    List<String>? sharedWith,
  }) async {
    final link = ref.keepAlive();
    try {
      final view = await ref
          .read(savedViewsRepositoryProvider)
          .updateView(id, name: name, period: period, sharedWith: sharedWith);
      ref.invalidateSelf();
      return view;
    } finally {
      link.close();
    }
  }

  /// Its schedules go with it, so the schedule list refreshes too. A view
  /// that is already gone still refreshes both lists before the error is
  /// thrown.
  Future<void> remove(int id) async {
    final link = ref.keepAlive();
    try {
      await ref.read(savedViewsRepositoryProvider).deleteView(id);
    } finally {
      ref.invalidateSelf();
      ref.invalidate(schedulesProvider);
      link.close();
    }
  }
}

/// Every schedule the caller may see (the server returns the caller's own,
/// and for an administrator everyone's). Writes refresh the list.
@riverpod
class Schedules extends _$Schedules {
  @override
  Future<List<Schedule>> build() =>
      ref.watch(savedViewsRepositoryProvider).listSchedules();

  Future<Schedule> create(int viewId, ScheduleDraft draft) async {
    final link = ref.keepAlive();
    try {
      final schedule = await ref
          .read(savedViewsRepositoryProvider)
          .createSchedule(viewId, draft);
      ref.invalidateSelf();
      return schedule;
    } finally {
      link.close();
    }
  }

  /// Sends only what changed; the view is never sent.
  Future<Schedule> edit(int id, ScheduleChanges changes) async {
    final link = ref.keepAlive();
    try {
      final schedule = await ref
          .read(savedViewsRepositoryProvider)
          .updateSchedule(id, changes);
      ref.invalidateSelf();
      return schedule;
    } finally {
      link.close();
    }
  }

  Future<void> remove(int id) async {
    final link = ref.keepAlive();
    try {
      await ref.read(savedViewsRepositoryProvider).deleteSchedule(id);
    } finally {
      ref.invalidateSelf();
      link.close();
    }
  }
}

/// A schedule with what the list needs from its view.
class ScheduleRow {
  const ScheduleRow({
    required this.schedule,
    required this.isMine,
    required this.viewKind,
  });

  final Schedule schedule;

  /// The schedule's view is the caller's own.
  final bool isMine;

  /// Null when the view is not in the caller's list: another user's.
  final SavedViewKind? viewKind;
}

/// The schedules with the kind of their views, which the server's schedule
/// list does not carry.
@riverpod
Future<List<ScheduleRow>> scheduleRows(Ref ref) async {
  final views = await ref.watch(savedViewsProvider.future);
  final schedules = await ref.watch(schedulesProvider.future);
  final userId = ref.watch(savedViewsUserIdProvider);
  final byId = {for (final v in views) v.id: v};
  return [
    for (final s in schedules)
      ScheduleRow(
        schedule: s,
        isMine: s.owner == userId,
        viewKind: byId[s.viewId]?.kind,
      ),
  ];
}

/// One page (0-based) of a schedule's sends.
@riverpod
Future<SendPage> scheduleSends(Ref ref, int scheduleId, int page) => ref
    .watch(savedViewsRepositoryProvider)
    .listSends(scheduleId, skip: page * kSendsPageSize, limit: kSendsPageSize);

/// The address of the screen a view opens on today (research R5). A report or
/// a detail is run for its request and dates. A Tablero's or a Cliente 360's run
/// computes every figure, which takes seconds, so their dates are worked out
/// here (#643); one the server marks with a problem is still run, for its
/// reason. A view that is not in the fresh list reads as not found.
@riverpod
Future<Uri> viewOpener(Ref ref, int viewId) async {
  final repo = ref.watch(savedViewsRepositoryProvider);
  final views = await repo.listViews();
  final view = views.where((v) => v.id == viewId).firstOrNull;
  if (view == null) throw const AppError.notFound();
  final today = ref.read(analyticsTodayProvider);
  final needsRun =
      view.problem != null ||
      view.kind == SavedViewKind.report ||
      view.kind == SavedViewKind.detail;
  final run = needsRun
      ? await repo.runView(view.id, view.kind)
      : ViewRun.resolved(view, today);
  return SavedViewTarget.openUri(view, run, today);
}
