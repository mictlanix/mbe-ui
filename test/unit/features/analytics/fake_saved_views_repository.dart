import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/features/analytics/domain/entities/view_run.dart';
import 'package:mbe_ui/features/analytics/domain/repositories/saved_views_repository.dart';

import 'saved_views_fixtures.dart';

/// An in-memory [SavedViewsRepository] (spec 092): keeps views, schedules and
/// sends, records each call by name, and fails a method when told to.
class FakeSavedViewsRepository implements SavedViewsRepository {
  FakeSavedViewsRepository({
    List<SavedView>? views,
    List<Schedule>? schedules,
    Map<int, List<ScheduleSend>>? sends,
    this.currentUser = 'admin',
  }) : views = [...?views],
       schedules = [...?schedules],
       sends = {...?sends};

  /// The signed-in user, owner of what [createView] makes.
  final String currentUser;
  final List<SavedView> views;
  final List<Schedule> schedules;
  final Map<int, List<ScheduleSend>> sends;

  /// What [runView] answers; null gives a run with no dates.
  ViewRun? runResult;

  /// Who may receive any view, before the search text.
  List<ViewRecipient> recipients = const [
    (id: 'ana', name: 'Ana Ruiz'),
    (id: 'analyst', name: null),
    (id: 'beto', name: 'Beto Díaz'),
  ];

  /// Every call as `method` plus its arguments.
  final calls = <String>[];
  final created = <(SavedViewKind, Map<String, Object?>, SavedViewDraft)>[];
  final presentations = <Map<String, Object?>?>[];
  final viewUpdates = <(int, String?, ViewPeriod?, List<String>?)>[];
  final scheduleUpdates = <(int, ScheduleChanges)>[];
  final createdSchedules = <(int, ScheduleDraft)>[];

  /// Methods that throw on their next call, then clear: `createView`,
  /// `updateView`, `deleteView`, `runView`, `createSchedule`, ...
  final failures = <String, AppError>{};

  /// Methods that throw on every call until cleared.
  final alwaysFail = <String, AppError>{};

  int _nextId = 100;

  void _enter(String call) {
    calls.add(call);
    final name = call.split(' ').first;
    final once = failures.remove(name);
    if (once != null) throw once;
    final always = alwaysFail[name];
    if (always != null) throw always;
  }

  int _count(String name) =>
      calls.where((c) => c.split(' ').first == name).length;
  int callCount(String name) => _count(name);

  @override
  Future<List<SavedView>> listViews() async {
    _enter('listViews');
    return List.of(views);
  }

  @override
  Future<SavedView> createView(
    SavedViewKind kind,
    Map<String, Object?> definition,
    SavedViewDraft draft, {
    Map<String, Object?>? presentation,
  }) async {
    _enter('createView');
    presentations.add(presentation);
    created.add((kind, definition, draft));
    final v = SavedView(
      id: _nextId++,
      name: draft.name,
      kind: kind,
      owner: currentUser,
      definition: definition,
      period: draft.period,
      modifiedAt: fixtureModified,
      presentation: presentation,
    );
    views.add(v);
    return v;
  }

  @override
  Future<SavedView> updateView(
    int id, {
    String? name,
    ViewPeriod? period,
    List<String>? sharedWith,
  }) async {
    _enter('updateView $id');
    viewUpdates.add((id, name, period, sharedWith));
    final i = views.indexWhere((v) => v.id == id);
    if (i < 0) throw aRefusal(404, 'resource.not_found');
    views[i] = views[i].copyWith(
      name: name ?? views[i].name,
      period: period ?? views[i].period,
      sharedWith: sharedWith ?? views[i].sharedWith,
    );
    return views[i];
  }

  @override
  Future<void> deleteView(int id) async {
    _enter('deleteView $id');
    if (!views.any((v) => v.id == id)) {
      throw aRefusal(404, 'resource.not_found');
    }
    views.removeWhere((v) => v.id == id);
    schedules.removeWhere((s) => s.viewId == id);
  }

  @override
  Future<ViewRun> runView(int id, SavedViewKind kind) async {
    _enter('runView $id');
    if (!views.any((v) => v.id == id)) {
      throw aRefusal(404, 'resource.not_found');
    }
    return runResult ?? const ViewRun();
  }

  @override
  Future<List<ViewRecipient>> listRecipients(
    int viewId, {
    String? search,
  }) async {
    _enter('listRecipients $viewId ${search ?? ''}');
    return List.of(recipients);
  }

  @override
  Future<List<Schedule>> listSchedules() async {
    _enter('listSchedules');
    return List.of(schedules);
  }

  @override
  Future<Schedule> createSchedule(int viewId, ScheduleDraft draft) async {
    _enter('createSchedule $viewId');
    createdSchedules.add((viewId, draft));
    final s = Schedule(
      id: _nextId++,
      viewId: viewId,
      viewName: views.firstWhere((v) => v.id == viewId).name,
      owner: currentUser,
      cadence: draft.cadence,
      weekdays: draft.weekdays,
      monthDay: draft.monthDay,
      time: draft.time,
      format: draft.format,
      subject: draft.subject,
      recipients: draft.recipients,
      enabled: draft.enabled,
      nextRunAt: DateTime(2026, 12, 22, draft.time.hour, draft.time.minute),
    );
    schedules.add(s);
    return s;
  }

  @override
  Future<Schedule> updateSchedule(int id, ScheduleChanges changes) async {
    _enter('updateSchedule $id');
    scheduleUpdates.add((id, changes));
    final i = schedules.indexWhere((s) => s.id == id);
    if (i < 0) throw aRefusal(404, 'resource.not_found');
    final s = schedules[i];
    schedules[i] = s.copyWith(
      cadence: changes.cadence ?? s.cadence,
      weekdays: changes.weekdays ?? s.weekdays,
      monthDay: changes.monthDay ?? s.monthDay,
      time: changes.time ?? s.time,
      format: changes.format ?? s.format,
      subject: changes.subject ?? s.subject,
      recipients: changes.recipients ?? s.recipients,
      enabled: changes.enabled ?? s.enabled,
    );
    return schedules[i];
  }

  @override
  Future<void> deleteSchedule(int id) async {
    _enter('deleteSchedule $id');
    if (!schedules.any((s) => s.id == id)) {
      throw aRefusal(404, 'resource.not_found');
    }
    schedules.removeWhere((s) => s.id == id);
  }

  @override
  Future<SendPage> listSends(int id, {int skip = 0, int limit = 20}) async {
    _enter('listSends $id $skip');
    final all = sends[id] ?? const <ScheduleSend>[];
    return SendPage(
      items: all.skip(skip).take(limit).toList(),
      total: all.length,
    );
  }
}
