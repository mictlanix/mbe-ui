import 'package:flutter/foundation.dart' show listEquals;
import 'package:freezed_annotation/freezed_annotation.dart';

part 'schedule.freezed.dart';

enum ScheduleCadence {
  daily('daily'),
  weekly('weekly'),
  monthly('monthly');

  const ScheduleCadence(this.wire);

  final String wire;

  static ScheduleCadence fromWire(String wire) => values.firstWhere(
    (c) => c.wire == wire,
    orElse: () => throw ArgumentError.value(wire, 'wire', 'unknown cadence'),
  );
}

enum ScheduleFormat {
  pdf('pdf'),
  xlsx('xlsx'),
  csv('csv');

  const ScheduleFormat(this.wire);

  final String wire;

  static ScheduleFormat fromWire(String wire) => values.firstWhere(
    (f) => f.wire == wire,
    orElse: () => throw ArgumentError.value(wire, 'wire', 'unknown format'),
  );
}

enum SendOutcomeKind {
  running('running'),
  sent('sent'),
  failed('failed'),
  skipped('skipped');

  const SendOutcomeKind(this.wire);

  final String wire;

  static SendOutcomeKind fromWire(String wire) => values.firstWhere(
    (o) => o.wire == wire,
    orElse: () => throw ArgumentError.value(wire, 'wire', 'unknown outcome'),
  );
}

/// A time of day in business time, as the server keeps it.
typedef ScheduleTime = ({int hour, int minute});

/// Reads the server's `"HH:MM:SS"` (seconds dropped).
ScheduleTime parseScheduleTime(String wire) {
  final parts = wire.split(':');
  if (parts.length < 2) {
    throw FormatException('Not a time of day', wire);
  }
  return (hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

/// The form the server accepts: `"HH:MM"`.
String scheduleTimeWire(ScheduleTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// A schedule's latest attempt; [code] is a failure's or skip's, as in
/// [ScheduleSend].
typedef LastSend = ({
  DateTime occurrence,
  SendOutcomeKind outcome,
  String? code,
});

/// A scheduled send of one of the caller's own views.
@freezed
abstract class Schedule with _$Schedule {
  const factory Schedule({
    required int id,

    /// Fixed for the schedule's life.
    required int viewId,
    required String viewName,

    /// The view's owner: a user id, and their employee name.
    required String owner,
    String? ownerName,
    required ScheduleCadence cadence,

    /// 1 (Monday) to 7; `weekly` only.
    @Default(<int>[]) List<int> weekdays,

    /// 1 to 31; `monthly` only.
    int? monthDay,
    required ScheduleTime time,
    required ScheduleFormat format,
    required String subject,

    /// User ids. Empty: each send goes to the owner alone.
    @Default(<String>[]) List<String> recipients,
    required bool enabled,

    /// Business time, shown as the server sends it.
    required DateTime nextRunAt,

    /// The latest attempt; null before any.
    LastSend? lastSend,
  }) = _Schedule;
}

/// Why a [ScheduleDraft] cannot be sent.
enum ScheduleProblem {
  weekdayMissing,
  monthDayMissing,
  subjectMissing,
  formatNotAllowed,
}

/// What the editor produces. Create sends every field.
@freezed
abstract class ScheduleDraft with _$ScheduleDraft {
  const ScheduleDraft._();

  const factory ScheduleDraft({
    required ScheduleCadence cadence,
    @Default(<int>[]) List<int> weekdays,
    int? monthDay,
    required ScheduleTime time,
    required ScheduleFormat format,
    required String subject,
    @Default(<String>[]) List<String> recipients,
    @Default(true) bool enabled,
  }) = _ScheduleDraft;

  /// The editor's starting point for [schedule].
  factory ScheduleDraft.from(Schedule schedule) => ScheduleDraft(
    cadence: schedule.cadence,
    weekdays: schedule.weekdays,
    monthDay: schedule.monthDay,
    time: schedule.time,
    format: schedule.format,
    subject: schedule.subject,
    recipients: schedule.recipients,
    enabled: schedule.enabled,
  );

  /// Null when the draft may be sent. A Tablero view exports PDF only.
  ScheduleProblem? validate({bool isDashboard = false}) {
    if (subject.trim().isEmpty) return ScheduleProblem.subjectMissing;
    if (cadence == ScheduleCadence.weekly && weekdays.isEmpty) {
      return ScheduleProblem.weekdayMissing;
    }
    final day = monthDay;
    if (cadence == ScheduleCadence.monthly &&
        (day == null || day < 1 || day > 31)) {
      return ScheduleProblem.monthDayMissing;
    }
    if (isDashboard && format != ScheduleFormat.pdf) {
      return ScheduleProblem.formatNotAllowed;
    }
    return null;
  }

  /// Only the fields that differ from [schedule]. It never names the view.
  ScheduleChanges changesFrom(Schedule schedule) {
    final sortedDays = [...weekdays]..sort();
    final oldDays = [...schedule.weekdays]..sort();
    final sortedRecipients = [...recipients]..sort();
    final oldRecipients = [...schedule.recipients]..sort();
    return ScheduleChanges(
      cadence: cadence == schedule.cadence ? null : cadence,
      weekdays: listEquals(sortedDays, oldDays) ? null : weekdays,
      monthDay: monthDay == schedule.monthDay ? null : monthDay,
      time: time == schedule.time ? null : time,
      format: format == schedule.format ? null : format,
      subject: subject == schedule.subject ? null : subject,
      recipients: listEquals(sortedRecipients, oldRecipients)
          ? null
          : recipients,
      enabled: enabled == schedule.enabled ? null : enabled,
    );
  }
}

/// A partial update: a null field is left as it is.
@freezed
abstract class ScheduleChanges with _$ScheduleChanges {
  const ScheduleChanges._();

  const factory ScheduleChanges({
    ScheduleCadence? cadence,
    List<int>? weekdays,
    int? monthDay,
    ScheduleTime? time,
    ScheduleFormat? format,
    String? subject,
    List<String>? recipients,
    bool? enabled,
  }) = _ScheduleChanges;

  bool get isEmpty =>
      cadence == null &&
      weekdays == null &&
      monthDay == null &&
      time == null &&
      format == null &&
      subject == null &&
      recipients == null &&
      enabled == null;
}

/// One run of a schedule, as the server recorded it.
@freezed
abstract class ScheduleSend with _$ScheduleSend {
  const factory ScheduleSend({
    required int id,

    /// The run the send was for, in business time.
    required DateTime occurrence,
    required DateTime startedAt,
    DateTime? finishedAt,

    /// A run left over 10 minutes already comes as failed.
    required SendOutcomeKind outcome,

    /// A failure's or skip's code, localized through `localizeProblem`.
    String? code,
    @Default(<String>[]) List<String> sentTo,
    @Default(<String>[]) List<String> dropped,

    /// Bytes.
    int? size,
    int? rowCount,
  }) = _ScheduleSend;
}

/// One page of a schedule's sends.
@freezed
abstract class SendPage with _$SendPage {
  const factory SendPage({
    required List<ScheduleSend> items,
    required int total,
  }) = _SendPage;
}
