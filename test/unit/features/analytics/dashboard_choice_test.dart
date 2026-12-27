import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';

DashboardChoice _preset(PeriodPreset p) =>
    DashboardChoice(period: PresetPeriod(p));

DashboardChoice _custom(DateTime s, DateTime e) =>
    DashboardChoice(period: CustomPeriod(s, e));

void main() {
  group('resolve', () {
    // 2026-12-16 is a Wednesday.
    final normal = DateTime(2026, 12, 16);
    test('normal day', () {
      expect(_preset(PeriodPreset.today).resolve(normal), (normal, normal));
      expect(_preset(PeriodPreset.thisWeek).resolve(normal), (
        DateTime(2026, 12, 14),
        normal,
      ));
      expect(_preset(PeriodPreset.thisMonth).resolve(normal), (
        DateTime(2026, 12, 1),
        normal,
      ));
      expect(_preset(PeriodPreset.lastMonth).resolve(normal), (
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 30),
      ));
      expect(_preset(PeriodPreset.thisYear).resolve(normal), (
        DateTime(2026, 1, 1),
        normal,
      ));
    });

    test('on a Monday the week is just today', () {
      final monday = DateTime(2026, 12, 14);
      expect(_preset(PeriodPreset.thisWeek).resolve(monday), (monday, monday));
    });

    test('on a Sunday the week starts six days back', () {
      expect(
        _preset(PeriodPreset.thisWeek).resolve(DateTime(2026, 12, 20)).$1,
        DateTime(2026, 12, 14),
      );
    });

    test('on the 1st', () {
      final first = DateTime(2026, 12, 1);
      expect(_preset(PeriodPreset.thisMonth).resolve(first), (first, first));
      expect(_preset(PeriodPreset.lastMonth).resolve(first), (
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 30),
      ));
    });

    test('on Jan 1 the week reaches into the previous year', () {
      final jan1 = DateTime(2026, 1, 1); // Thursday
      expect(_preset(PeriodPreset.thisWeek).resolve(jan1), (
        DateTime(2025, 12, 29),
        jan1,
      ));
      expect(_preset(PeriodPreset.thisYear).resolve(jan1), (jan1, jan1));
    });

    test('on Dec 31', () {
      final dec31 = DateTime(2026, 12, 31);
      expect(_preset(PeriodPreset.thisYear).resolve(dec31), (
        DateTime(2026, 1, 1),
        dec31,
      ));
      expect(
        _preset(PeriodPreset.thisMonth).resolve(dec31).$1,
        DateTime(2026, 12, 1),
      );
    });

    test('mes-pasado in January is December of the year before', () {
      expect(_preset(PeriodPreset.lastMonth).resolve(DateTime(2026, 1, 15)), (
        DateTime(2025, 12, 1),
        DateTime(2025, 12, 31),
      ));
    });

    test('mes-pasado after a 29-day February', () {
      expect(
        _preset(PeriodPreset.lastMonth).resolve(DateTime(2028, 3, 10)).$2,
        DateTime(2028, 2, 29),
      );
    });

    test('a custom period resolves to itself', () {
      final c = _custom(DateTime(2026, 1, 2), DateTime(2026, 3, 4));
      expect(c.resolve(normal), (DateTime(2026, 1, 2), DateTime(2026, 3, 4)));
    });

    test('a time of day on today is ignored', () {
      expect(
        _preset(PeriodPreset.today).resolve(DateTime(2026, 12, 16, 23, 59)).$1,
        DateTime(2026, 12, 16),
      );
    });
  });

  group('validate', () {
    test('presets are valid', () {
      for (final p in PeriodPreset.values) {
        expect(_preset(p).validate(), isNull);
      }
    });

    test('a single day and end after start are valid', () {
      final d = DateTime(2026, 5, 1);
      expect(_custom(d, d).validate(), isNull);
      expect(_custom(d, DateTime(2026, 5, 2)).validate(), isNull);
    });

    test('end before start', () {
      expect(
        _custom(DateTime(2026, 5, 2), DateTime(2026, 5, 1)).validate(),
        PeriodProblem.endBeforeStart,
      );
    });

    test('1825 days apart is the longest allowed', () {
      final s = DateTime(2020, 1, 1);
      expect(_custom(s, DateTime(2020, 1, 1 + 1825)).validate(), isNull);
      expect(
        _custom(s, DateTime(2020, 1, 1 + 1826)).validate(),
        PeriodProblem.tooLong,
      );
    });
  });

  group('URL codec', () {
    test('the default is a bare query', () {
      expect(const DashboardChoice().toQuery().facets, isEmpty);
      expect(
        DashboardChoice.fromQuery(const ListQuery()),
        const DashboardChoice(),
      );
    });

    test('presets use their URL values', () {
      expect(
        [for (final p in PeriodPreset.values) p.urlValue],
        ['today', 'this-week', 'this-month', 'last-month', 'this-year'],
      );
    });

    test('round trip through a URI', () {
      final choices = [
        for (final p in PeriodPreset.values) _preset(p),
        _custom(DateTime(2026, 12, 1), DateTime(2026, 12, 16)),
        DashboardChoice(
          period: const PresetPeriod(PeriodPreset.lastMonth),
          comparison: DashboardComparison.samePeriodLastYear,
          facilityId: 12,
        ),
        const DashboardChoice(
          comparison: DashboardComparison.samePeriodLastYear,
        ),
        const DashboardChoice(facilityId: 3),
      ];
      for (final c in choices) {
        final uri = c.toQuery().toUri('/analytics');
        expect(
          DashboardChoice.fromQuery(ListQuery.fromUri(uri)),
          c,
          reason: '$uri',
        );
      }
    });

    test('canonical key order and values', () {
      final c = DashboardChoice(
        period: CustomPeriod(DateTime(2026, 12, 1), DateTime(2026, 12, 16)),
        comparison: DashboardComparison.samePeriodLastYear,
        facilityId: 12,
      );
      expect(c.toQuery().facets.keys, [
        'period',
        'from',
        'to',
        'vs',
        'facility',
      ]);
      expect(
        c.toQuery().toUri('/analytics').toString(),
        '/analytics?period=custom&from=2026-12-01&to=2026-12-16&vs=ly&facility=12',
      );
    });

    test('garbage falls back to defaults', () {
      for (final uri in [
        '/a?period=nope&vs=x&facility=abc',
        '/a?period=custom',
        '/a?period=custom&from=2026-12-01',
        '/a?period=custom&from=2026-12-01&to=garbage',
        '/a?period=custom&from=2026-02-31&to=2026-03-01',
        '/a?period=custom&from=2026-1-1&to=2026-3-1',
        '/a?period=custom&to=2026-03-01',
        '/a?from=2026-01-01&to=2026-02-01',
      ]) {
        expect(
          DashboardChoice.fromQuery(ListQuery.fromUri(Uri.parse(uri))),
          const DashboardChoice(),
          reason: uri,
        );
      }
    });

    test('a repeated key takes the first', () {
      final q = ListQuery.fromUri(
        Uri.parse('/a?period=today&period=this-week'),
      );
      expect(
        DashboardChoice.fromQuery(q).period,
        const PresetPeriod(PeriodPreset.today),
      );
    });

    test('an end before the start survives the URL for validate to refuse', () {
      final c = _custom(DateTime(2026, 5, 2), DateTime(2026, 5, 1));
      final back = DashboardChoice.fromQuery(c.toQuery());
      expect(back, c);
      expect(back.validate(), PeriodProblem.endBeforeStart);
    });
  });

  group('JSON codec', () {
    test('round trip', () {
      final choices = [
        const DashboardChoice(),
        _preset(PeriodPreset.thisYear),
        _custom(DateTime(2026, 12, 1), DateTime(2026, 12, 16)),
        DashboardChoice(
          comparison: DashboardComparison.samePeriodLastYear,
          facilityId: 7,
        ),
      ];
      for (final c in choices) {
        expect(DashboardChoice.fromJson(c.toJson()), c);
      }
    });

    test('a preset is stored as the preset, a range as dates', () {
      expect(_preset(PeriodPreset.today).toJson()['period'], 'today');
      expect(_preset(PeriodPreset.today).toJson().containsKey('from'), isFalse);
      final j = _custom(DateTime(2026, 12, 1), DateTime(2026, 12, 16)).toJson();
      expect(j['from'], '2026-12-01');
      expect(j['to'], '2026-12-16');
    });

    test('the Spanish period values stored before #526 are still read', () {
      const former = {
        'hoy': PeriodPreset.today,
        'semana': PeriodPreset.thisWeek,
        'este-mes': PeriodPreset.thisMonth,
        'mes-pasado': PeriodPreset.lastMonth,
        'año': PeriodPreset.thisYear,
      };
      for (final MapEntry(:key, :value) in former.entries) {
        expect(
          DashboardChoice.fromJson({'period': key, 'facility': 7}),
          DashboardChoice(period: PresetPeriod(value), facilityId: 7),
        );
      }
    });

    test('garbage gives the default', () {
      for (final bad in <Object?>[
        null,
        'x',
        42,
        <Object?>[],
        <String, Object?>{},
        <String, Object?>{'period': 5, 'facility': 'a', 'vs': 1},
        <String, Object?>{'period': 'custom', 'from': 3, 'to': null},
      ]) {
        expect(
          DashboardChoice.fromJson(bad),
          const DashboardChoice(),
          reason: '$bad',
        );
      }
    });
  });

  group('DashboardRequest', () {
    test('toRequest resolves and has value equality', () {
      final today = DateTime(2026, 12, 16);
      final a = const DashboardChoice(facilityId: 2).toRequest(today);
      final b = const DashboardChoice(facilityId: 2).toRequest(today);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.start, DateTime(2026, 12, 1));
      expect(a.end, today);
      expect(a.facilityId, 2);
      expect(const DashboardChoice().toRequest(today), isNot(a));
    });
  });
}
