import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';

/// Fixtures for spec 092 in the shapes the server answers (research R1).
/// Later tasks add to the end of the file.

final fixtureModified = DateTime(2026, 12, 20, 10, 30);

SavedView aSavedView({
  int id = 1,
  String name = 'Ventas del mes',
  SavedViewKind kind = SavedViewKind.report,
  String owner = 'admin',
  Map<String, Object?>? definition,
  ViewPeriod period = const ViewPeriod(key: ViewPeriodKey.lastMonth),
  List<String> sharedWith = const [],
  Map<String, Object?>? presentation,
  String? problem,
}) => SavedView(
  id: id,
  name: name,
  kind: kind,
  owner: owner,
  definition:
      definition ??
      switch (kind) {
        SavedViewKind.report => {
          'measures': ['net_sales'],
          'dimensions': <String>[],
        },
        SavedViewKind.dashboard => {'comparison': 'previous_period'},
        SavedViewKind.detail => {'kind': 'orders'},
        SavedViewKind.customer => {'customer': 1},
      },
  period: period,
  sharedWith: sharedWith,
  modifiedAt: fixtureModified,
  presentation: presentation,
  problem: problem,
);

/// One view of each kind, plus one shared by another user.
List<SavedView> someSavedViews() => [
  aSavedView(id: 1),
  aSavedView(
    id: 2,
    name: 'Tablero semanal',
    kind: SavedViewKind.dashboard,
    period: const ViewPeriod(key: ViewPeriodKey.thisWeek),
  ),
  aSavedView(
    id: 3,
    name: 'Pedidos vencidos',
    kind: SavedViewKind.detail,
    period: const ViewPeriod(key: ViewPeriodKey.lastNDays, days: 7),
  ),
  aSavedView(
    id: 4,
    name: 'Cliente 1',
    kind: SavedViewKind.customer,
    period: ViewPeriod(
      key: ViewPeriodKey.fixed,
      start: DateTime(2026, 11, 1),
      end: DateTime(2026, 11, 5),
    ),
  ),
  aSavedView(id: 5, name: 'Compartida', owner: 'otro', sharedWith: const []),
];

Schedule aSchedule({
  int id = 1,
  int viewId = 1,
  String viewName = 'Ventas del mes',
  String owner = 'admin',
  String? ownerName,
  LastSend? lastSend,
  ScheduleCadence cadence = ScheduleCadence.weekly,
  List<int> weekdays = const [1, 4],
  int? monthDay,
  ScheduleTime time = (hour: 8, minute: 0),
  ScheduleFormat format = ScheduleFormat.xlsx,
  String subject = 'Ventas',
  List<String> recipients = const ['qa085salesdetail'],
  bool enabled = true,
}) => Schedule(
  id: id,
  viewId: viewId,
  viewName: viewName,
  owner: owner,
  ownerName: ownerName,
  lastSend: lastSend,
  cadence: cadence,
  weekdays: weekdays,
  monthDay: monthDay,
  time: time,
  format: format,
  subject: subject,
  recipients: recipients,
  enabled: enabled,
  nextRunAt: DateTime(2026, 12, 21, 8),
);

/// A weekly schedule, a monthly one on day 31, and one on another owner's
/// view (view 5).
List<Schedule> someSchedules() => [
  aSchedule(id: 1),
  aSchedule(
    id: 2,
    viewId: 2,
    viewName: 'Tablero semanal',
    cadence: ScheduleCadence.monthly,
    weekdays: const [],
    monthDay: 31,
    time: (hour: 7, minute: 30),
    format: ScheduleFormat.pdf,
    recipients: const [],
    enabled: false,
  ),
  aSchedule(
    id: 3,
    viewId: 5,
    viewName: 'Compartida',
    owner: 'otro',
    ownerName: 'Olga Torres',
    lastSend: (
      occurrence: DateTime(2026, 12, 20, 7, 30),
      outcome: SendOutcomeKind.failed,
      code: 'analytics.attachment_too_large',
    ),
    cadence: ScheduleCadence.daily,
    weekdays: const [],
    time: (hour: 7, minute: 30),
  ),
];

ScheduleSend aSend({
  int id = 1,
  SendOutcomeKind outcome = SendOutcomeKind.sent,
  String? code,
  List<String> sentTo = const ['qa085salesdetail'],
  List<String> dropped = const [],
  int? size = 45213,
  int? rowCount = 120,
}) => ScheduleSend(
  id: id,
  occurrence: DateTime(2026, 12, 21, 8),
  startedAt: DateTime(2026, 12, 21, 8, 0, 1),
  finishedAt: DateTime(2026, 12, 21, 8, 0, 9),
  outcome: outcome,
  code: code,
  sentTo: sentTo,
  dropped: dropped,
  size: size,
  rowCount: rowCount,
);

/// One send of each outcome, newest first.
List<ScheduleSend> someSends() => [
  aSend(
    id: 4,
    outcome: SendOutcomeKind.running,
    sentTo: const [],
    size: null,
    rowCount: null,
  ),
  aSend(
    id: 3,
    outcome: SendOutcomeKind.failed,
    code: 'analytics.attachment_too_large',
    sentTo: const [],
    size: null,
    rowCount: null,
  ),
  aSend(
    id: 2,
    outcome: SendOutcomeKind.skipped,
    code: 'email.no_recipients',
    sentTo: const [],
    size: null,
    rowCount: null,
  ),
  aSend(id: 1, dropped: const ['qanoaccess']),
];

/// A coded refusal, typed as the real client types it, for the fake's
/// failure handlers.
AppError aRefusal(
  int status,
  String code, [
  Map<String, Object?> params = const {},
]) {
  final problem = ApiProblem.fromBody({'code': code, 'params': params});
  // As the client's interceptor maps them.
  return status == 404
      ? AppError.notFound(null, problem)
      : AppError.server(statusCode: status, problem: problem);
}
