import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A weekday's short name, 1 = Monday … 7 = Sunday (spec 092).
String weekdayShortLabel(AppLocalizations l10n, int day) => switch (day) {
  1 => l10n.schedulesWeekdayMon,
  2 => l10n.schedulesWeekdayTue,
  3 => l10n.schedulesWeekdayWed,
  4 => l10n.schedulesWeekdayThu,
  5 => l10n.schedulesWeekdayFri,
  6 => l10n.schedulesWeekdaySat,
  _ => l10n.schedulesWeekdaySun,
};

/// The time as the server keeps it, in business time: `HH:MM`.
String scheduleTimeLabel(ScheduleTime time) => scheduleTimeWire(time);

/// "Cuándo": "Diario · 07:30", "Lun y jue · 08:00", "Mensual · día 31 ·
/// 07:30".
String scheduleWhenLabel(AppLocalizations l10n, Schedule s) {
  final time = scheduleTimeLabel(s.time);
  return switch (s.cadence) {
    ScheduleCadence.daily => l10n.schedulesWhenDaily(time),
    ScheduleCadence.monthly => l10n.schedulesWhenMonthly(
      '${s.monthDay ?? ''}',
      time,
    ),
    ScheduleCadence.weekly => l10n.schedulesWhenWeekly(
      _days(l10n, [...s.weekdays]..sort()),
      time,
    ),
  };
}

/// The end of a weekly schedule's [scheduleWhenLabel], " · 08:00", and what
/// comes before it, its days: the days may be cut, the time never (#567).
({String days, String time}) scheduleWeeklyParts(
  AppLocalizations l10n,
  Schedule s,
) => (
  days: _days(l10n, [...s.weekdays]..sort()),
  time: l10n.schedulesWhenWeekly('', scheduleTimeLabel(s.time)),
);

/// "Lun", "Lun y jue", "Lun, mar y jue": the first name capitalized, the
/// rest in lower case, as a phrase. English keeps its capitals: "Mon and Thu"
/// (#645).
String _days(AppLocalizations l10n, List<int> days) {
  final capitals = l10n.localeName.startsWith('en');
  final names = [
    for (final (i, d) in days.indexed)
      i == 0 || capitals
          ? weekdayShortLabel(l10n, d)
          : weekdayShortLabel(l10n, d).toLowerCase(),
  ];
  if (names.length < 2) return names.join();
  return l10n.schedulesListAnd(
    names.sublist(0, names.length - 1).join(', '),
    names.last,
  );
}

/// The next send's date and time; none while paused, although the server keeps
/// one (#642).
String scheduleNextRunLabel(AppFormatters fmt, Schedule s) =>
    s.enabled ? fmt.display.dateTime(s.nextRunAt) : emptyValuePlaceholder;

String scheduleFormatLabel(ScheduleFormat f) => f.wire.toUpperCase();

String scheduleCadenceLabel(AppLocalizations l10n, ScheduleCadence c) =>
    switch (c) {
      ScheduleCadence.daily => l10n.scheduleCadenceDaily,
      ScheduleCadence.weekly => l10n.scheduleCadenceWeekly,
      ScheduleCadence.monthly => l10n.scheduleCadenceMonthly,
    };
