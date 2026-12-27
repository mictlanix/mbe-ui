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
}
