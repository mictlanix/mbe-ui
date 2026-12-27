import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/features/analytics/domain/entities/view_run.dart';

/// JSON read back as plain maps and lists (built collections unwrapped).
Object? _plain(Object? v) => switch (v) {
  JsonObject() => _plain(v.value),
  BuiltMap() => {for (final e in v.asMap().entries) e.key: _plain(e.value)},
  Map() => {for (final e in v.entries) e.key as String: _plain(e.value)},
  BuiltList() => [for (final x in v) _plain(x)],
  Iterable() => [for (final x in v) _plain(x)],
  _ => v,
};

ViewPeriod mapViewPeriod(api.AnalyticsPeriod p) => ViewPeriod(
  key: ViewPeriodKey.fromWire(wireOf(p.key)),
  days: p.days,
  start: p.start?.toDateTime(),
  end: p.end?.toDateTime(),
);

api.AnalyticsPeriod periodToApi(ViewPeriod p) => api.AnalyticsPeriod(
  (b) => b
    ..key = api.RelativePeriod.values.firstWhere((k) => wireOf(k) == p.key.wire)
    ..days = p.days
    ..start = p.start?.toDate()
    ..end = p.end?.toDate(),
);

SavedView mapSavedView(api.AnalyticsViewResponse r) => SavedView(
  id: r.analyticsViewId,
  name: r.name,
  kind: SavedViewKind.fromWire(wireOf(r.kind)),
  owner: r.owner,
  definition: {for (final e in r.definition.entries) e.key: _plain(e.value)},
  period: mapViewPeriod(r.period),
  sharedWith: r.sharedWith.toList(),
  modifiedAt: r.modificationTime,
  presentation: switch (r.presentation) {
    final p? => {for (final e in p.entries) e.key: _plain(e.value)},
    null => null,
  },
  problem: r.valid ? null : r.problem ?? 'analytics.view_invalid',
);

BuiltMap<String, JsonObject?> definitionToApi(Map<String, Object?> d) =>
    BuiltMap<String, JsonObject?>({
      for (final e in d.entries)
        e.key: e.value == null ? null : JsonObject(e.value!),
    });

api.AnalyticsViewCreate viewCreateToApi(
  SavedViewKind kind,
  Map<String, Object?> definition,
  SavedViewDraft draft, {
  Map<String, Object?>? presentation,
}) => api.AnalyticsViewCreate(
  (b) => b
    ..name = draft.name
    ..kind = api.ViewKind.values.firstWhere((k) => wireOf(k) == kind.wire)
    ..definition.replace(definitionToApi(definition))
    ..period.replace(periodToApi(draft.period))
    ..presentation = presentation == null
        ? null
        : definitionToApi(presentation).toBuilder(),
);

api.AnalyticsViewUpdate viewUpdateToApi({
  String? name,
  ViewPeriod? period,
  List<String>? sharedWith,
}) => api.AnalyticsViewUpdate(
  (b) => b
    ..name = name
    ..period = period == null ? null : periodToApi(period).toBuilder()
    ..sharedWith = sharedWith == null ? null : ListBuilder<String>(sharedWith),
);

Schedule mapSchedule(api.AnalyticsScheduleResponse r) => Schedule(
  id: r.analyticsScheduleId,
  viewId: r.analyticsView,
  viewName: r.viewName,
  owner: r.owner,
  ownerName: r.ownerName,
  cadence: ScheduleCadence.fromWire(wireOf(r.cadence)),
  weekdays: r.weekdays.toList(),
  monthDay: r.monthDay,
  time: parseScheduleTime(r.timeOfDay),
  format: ScheduleFormat.fromWire(wireOf(r.format)),
  subject: r.subject,
  recipients: r.recipients.toList(),
  enabled: r.enabled,
  nextRunAt: r.nextRunTime,
  lastSend: switch (r.lastSend) {
    final s? => (
      occurrence: s.occurrence,
      outcome: SendOutcomeKind.fromWire(wireOf(s.outcome)),
      code: s.code,
    ),
    null => null,
  },
);

api.Cadence _cadence(ScheduleCadence c) =>
    api.Cadence.values.firstWhere((x) => wireOf(x) == c.wire);

api.ExportFormat _format(ScheduleFormat f) =>
    api.ExportFormat.values.firstWhere((x) => wireOf(x) == f.wire);

api.AnalyticsScheduleCreate scheduleCreateToApi(int viewId, ScheduleDraft d) =>
    api.AnalyticsScheduleCreate(
      (b) => b
        ..analyticsView = viewId
        ..cadence = _cadence(d.cadence)
        ..weekdays.replace(
          d.cadence == ScheduleCadence.weekly ? d.weekdays : [],
        )
        ..monthDay = d.cadence == ScheduleCadence.monthly ? d.monthDay : null
        ..timeOfDay = scheduleTimeWire(d.time)
        ..format = _format(d.format)
        ..subject = d.subject
        ..recipients.replace(d.recipients)
        ..enabled = d.enabled,
    );

/// Only the fields changed; the schedule's view is never sent.
api.AnalyticsScheduleUpdate scheduleUpdateToApi(ScheduleChanges c) =>
    api.AnalyticsScheduleUpdate(
      (b) => b
        ..cadence = c.cadence == null ? null : _cadence(c.cadence!)
        ..weekdays = c.weekdays == null ? null : ListBuilder<int>(c.weekdays!)
        ..monthDay = c.monthDay
        ..timeOfDay = c.time == null ? null : scheduleTimeWire(c.time!)
        ..format = c.format == null ? null : _format(c.format!)
        ..subject = c.subject
        ..recipients = c.recipients == null
            ? null
            : ListBuilder<String>(c.recipients!)
        ..enabled = c.enabled,
    );

ScheduleSend mapSend(api.AnalyticsSendResponse r) => ScheduleSend(
  id: r.analyticsSendId,
  occurrence: r.occurrence,
  startedAt: r.startedAt,
  finishedAt: r.finishedAt,
  outcome: SendOutcomeKind.fromWire(wireOf(r.outcome)),
  code: r.code,
  sentTo: r.sentTo.toList(),
  dropped: r.dropped.toList(),
  size: r.size,
  rowCount: r.rowCount,
);

SendPage mapSendPage(api.ListResponseAnalyticsSendResponse r) =>
    SendPage(items: [for (final s in r.items) mapSend(s)], total: r.total);

/// Reads `run`'s `anyOf` answer by the view's [kind], not by guessing its
/// shape (contracts/repository.md).
ViewRun mapViewRun(SavedViewKind kind, Iterable<Object?> answers) {
  switch (kind) {
    case SavedViewKind.report:
      final q = answers.whereType<api.AnalyticsQueryResponse>().firstOrNull;
      return ViewRun(
        start: q?.definition.start.toDateTime(),
        end: q?.definition.end.toDateTime(),
        query: q?.definition,
      );
    case SavedViewKind.dashboard:
      final d = answers.whereType<api.AnalyticsDashboardResponse>().firstOrNull;
      final def = d?.definition;
      return ViewRun(
        start: def?.start.toDateTime(),
        end: def?.end.toDateTime(),
        facility: def?.facility,
        comparison: def?.comparison == api.Comparison.samePeriodLastYear
            ? DashboardComparison.samePeriodLastYear
            : DashboardComparison.previousPeriod,
      );
    case SavedViewKind.customer:
      final c = answers.whereType<api.AnalyticsCustomerResponse>().firstOrNull;
      return ViewRun(start: c?.start.toDateTime(), end: c?.end.toDateTime());
    case SavedViewKind.detail:
      final d = answers.whereType<api.AnalyticsDetailResponse>().firstOrNull;
      return ViewRun(start: d?.start?.toDateTime(), end: d?.end?.toDateTime());
  }
}
