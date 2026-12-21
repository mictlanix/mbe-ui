import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';

DateTime d(int y, int m, int day) => DateTime(y, m, day);

void main() {
  group('fromScreen (research R4)', () {
    test('every preset maps to its key', () {
      const expected = {
        PeriodPreset.today: ViewPeriodKey.today,
        PeriodPreset.thisWeek: ViewPeriodKey.thisWeek,
        PeriodPreset.thisMonth: ViewPeriodKey.thisMonth,
        PeriodPreset.lastMonth: ViewPeriodKey.lastMonth,
        PeriodPreset.thisYear: ViewPeriodKey.thisYear,
      };
      for (final preset in PeriodPreset.values) {
        final p = ViewPeriod.fromScreen(PresetPeriod(preset));
        expect(p.key, expected[preset], reason: '$preset');
        expect(p.start, isNull);
        expect(p.end, isNull);
      }
    });

    test('a custom range becomes fixed with its exact dates', () {
      final p = ViewPeriod.fromScreen(
        CustomPeriod(d(2026, 11, 1), d(2026, 11, 5)),
      );
      expect(p.key, ViewPeriodKey.fixed);
      expect(p.start, d(2026, 11, 1));
      expect(p.end, d(2026, 11, 5));
    });
  });

  group('validate', () {
    test('relative keys are always valid', () {
      for (final k in ViewPeriodKey.values) {
        if (k == ViewPeriodKey.lastNDays || k == ViewPeriodKey.fixed) continue;
        expect(ViewPeriod(key: k).validate(), isNull, reason: '$k');
      }
    });

    test('last N days needs 1 to 3,650', () {
      ViewPeriodProblem? v(int? n) =>
          ViewPeriod(key: ViewPeriodKey.lastNDays, days: n).validate();
      expect(v(null), ViewPeriodProblem.daysOutOfRange);
      expect(v(0), ViewPeriodProblem.daysOutOfRange);
      expect(v(3651), ViewPeriodProblem.daysOutOfRange);
      expect(v(1), isNull);
      expect(v(3650), isNull);
    });

    test('a fixed range needs both dates, start on or before end', () {
      ViewPeriodProblem? v(DateTime? s, DateTime? e) =>
          ViewPeriod(key: ViewPeriodKey.fixed, start: s, end: e).validate();
      expect(v(null, d(2026, 1, 1)), ViewPeriodProblem.rangeMissing);
      expect(v(d(2026, 1, 2), d(2026, 1, 1)), ViewPeriodProblem.endBeforeStart);
      expect(v(d(2026, 1, 1), d(2026, 1, 1)), isNull);
    });
  });

  group('resolveForDetail', () {
    (DateTime, DateTime) r(ViewPeriodKey k, DateTime today, {int? days}) =>
        ViewPeriod(key: k, days: days).resolveForDetail(today);

    // The server's own answers for Monday 2026-12-21 (probed 2026-12-21).
    test('on a Monday it matches the server', () {
      final t = d(2026, 12, 21);
      expect(r(ViewPeriodKey.today, t), (t, t));
      expect(r(ViewPeriodKey.yesterday, t), (d(2026, 12, 20), d(2026, 12, 20)));
      expect(r(ViewPeriodKey.thisWeek, t), (t, t));
      expect(r(ViewPeriodKey.thisMonth, t), (d(2026, 12, 1), t));
      expect(r(ViewPeriodKey.thisQuarter, t), (d(2026, 10, 1), t));
      expect(r(ViewPeriodKey.thisYear, t), (d(2026, 1, 1), t));
      expect(r(ViewPeriodKey.lastWeek, t), (d(2026, 12, 14), d(2026, 12, 20)));
      expect(r(ViewPeriodKey.lastMonth, t), (d(2026, 11, 1), d(2026, 11, 30)));
      expect(r(ViewPeriodKey.lastQuarter, t), (d(2026, 7, 1), d(2026, 9, 30)));
      expect(r(ViewPeriodKey.lastYear, t), (d(2025, 1, 1), d(2025, 12, 31)));
      expect(r(ViewPeriodKey.lastNDays, t, days: 7), (d(2026, 12, 15), t));
      expect(r(ViewPeriodKey.lastNDays, t, days: 1), (t, t));
    });

    test('on a Sunday the week still starts on Monday', () {
      final t = d(2026, 12, 20);
      expect(r(ViewPeriodKey.thisWeek, t), (d(2026, 12, 14), t));
      expect(r(ViewPeriodKey.lastWeek, t), (d(2026, 12, 7), d(2026, 12, 13)));
    });

    test('on the first day of a month', () {
      final t = d(2026, 12, 1);
      expect(r(ViewPeriodKey.thisMonth, t), (t, t));
      expect(r(ViewPeriodKey.thisWeek, t), (d(2026, 11, 30), t));
      expect(r(ViewPeriodKey.lastMonth, t), (d(2026, 11, 1), d(2026, 11, 30)));
    });

    test('across a year boundary', () {
      final t = d(2027, 1, 1);
      expect(r(ViewPeriodKey.lastMonth, t), (d(2026, 12, 1), d(2026, 12, 31)));
      expect(r(ViewPeriodKey.thisQuarter, t), (t, t));
      expect(r(ViewPeriodKey.lastQuarter, t), (
        d(2026, 10, 1),
        d(2026, 12, 31),
      ));
      expect(r(ViewPeriodKey.lastYear, t), (d(2026, 1, 1), d(2026, 12, 31)));
      expect(r(ViewPeriodKey.lastNDays, t, days: 3), (d(2026, 12, 30), t));
    });

    test('a fixed range resolves to itself', () {
      final p = ViewPeriod(
        key: ViewPeriodKey.fixed,
        start: d(2026, 11, 1),
        end: d(2026, 11, 5),
      );
      expect(p.resolveForDetail(d(2026, 12, 21)), (
        d(2026, 11, 1),
        d(2026, 11, 5),
      ));
    });

    test('ignores the time of day', () {
      final t = DateTime(2026, 12, 21, 23, 59);
      expect(r(ViewPeriodKey.today, t), (d(2026, 12, 21), d(2026, 12, 21)));
    });
  });
}
