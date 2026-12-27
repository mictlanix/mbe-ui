import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';

Schedule schedule({
  ScheduleCadence cadence = ScheduleCadence.weekly,
  List<int> weekdays = const [1, 4],
  int? monthDay,
  ScheduleFormat format = ScheduleFormat.xlsx,
}) => Schedule(
  id: 7,
  viewId: 3,
  viewName: 'Ventas',
  owner: 'admin',
  cadence: cadence,
  weekdays: weekdays,
  monthDay: monthDay,
  time: (hour: 8, minute: 0),
  format: format,
  subject: 'Ventas',
  recipients: const ['a', 'b'],
  enabled: true,
  nextRunAt: DateTime(2026, 12, 21, 8),
);

void main() {
  test('time parses the server form and writes HH:MM', () {
    expect(parseScheduleTime('08:00:00'), (hour: 8, minute: 0));
    expect(parseScheduleTime('07:30:00'), (hour: 7, minute: 30));
    expect(scheduleTimeWire((hour: 7, minute: 5)), '07:05');
    expect(() => parseScheduleTime('8'), throwsFormatException);
  });

  test('wire values', () {
    expect(ScheduleCadence.fromWire('monthly'), ScheduleCadence.monthly);
    expect(ScheduleFormat.fromWire('pdf'), ScheduleFormat.pdf);
    expect(SendOutcomeKind.fromWire('running'), SendOutcomeKind.running);
    expect(SendOutcomeKind.fromWire('sent'), SendOutcomeKind.sent);
    expect(SendOutcomeKind.fromWire('failed'), SendOutcomeKind.failed);
    expect(SendOutcomeKind.fromWire('skipped'), SendOutcomeKind.skipped);
    expect(() => SendOutcomeKind.fromWire('ok'), throwsArgumentError);
  });

  group('draft rules', () {
    ScheduleDraft draft({
      ScheduleCadence cadence = ScheduleCadence.daily,
      List<int> weekdays = const [],
      int? monthDay,
      ScheduleFormat format = ScheduleFormat.pdf,
      String subject = 'Ventas',
    }) => ScheduleDraft(
      cadence: cadence,
      weekdays: weekdays,
      monthDay: monthDay,
      time: (hour: 8, minute: 0),
      format: format,
      subject: subject,
    );

    test('a daily draft with a subject is valid', () {
      expect(draft().validate(), isNull);
    });

    test('weekly needs a weekday', () {
      expect(
        draft(cadence: ScheduleCadence.weekly).validate(),
        ScheduleProblem.weekdayMissing,
      );
      expect(
        draft(cadence: ScheduleCadence.weekly, weekdays: [2]).validate(),
        isNull,
      );
    });

    test('monthly needs a day from 1 to 31', () {
      ScheduleProblem? v(int? day) =>
          draft(cadence: ScheduleCadence.monthly, monthDay: day).validate();
      expect(v(null), ScheduleProblem.monthDayMissing);
      expect(v(0), ScheduleProblem.monthDayMissing);
      expect(v(32), ScheduleProblem.monthDayMissing);
      expect(v(31), isNull);
    });

    test('a subject is required', () {
      expect(draft(subject: '  ').validate(), ScheduleProblem.subjectMissing);
    });

    test('a dashboard view exports PDF only', () {
      expect(
        draft(format: ScheduleFormat.xlsx).validate(isDashboard: true),
        ScheduleProblem.formatNotAllowed,
      );
      expect(draft().validate(isDashboard: true), isNull);
      expect(draft(format: ScheduleFormat.csv).validate(), isNull);
    });
  });

  group('changesFrom', () {
    test('an unchanged draft changes nothing', () {
      final s = schedule();
      expect(ScheduleDraft.from(s).changesFrom(s).isEmpty, isTrue);
    });

    test('only the changed fields are named', () {
      final s = schedule();
      final changes = ScheduleDraft.from(
        s,
      ).copyWith(time: (hour: 9, minute: 15), enabled: false).changesFrom(s);
      expect(changes.time, (hour: 9, minute: 15));
      expect(changes.enabled, isFalse);
      expect(changes.subject, isNull);
      expect(changes.cadence, isNull);
      expect(changes.weekdays, isNull);
      expect(changes.recipients, isNull);
    });

    test('the same weekdays in another order are not a change', () {
      final s = schedule();
      final changes = ScheduleDraft.from(
        s,
      ).copyWith(weekdays: [4, 1]).changesFrom(s);
      expect(changes.weekdays, isNull);
      expect(changes.isEmpty, isTrue);
    });

    test('never carries the view', () {
      // ScheduleChanges has no view field: the schedule's view is fixed.
      final changes = ScheduleDraft.from(
        schedule(),
      ).copyWith(subject: 'Otro').changesFrom(schedule());
      expect(changes.toString(), isNot(contains('view')));
    });
  });
}
