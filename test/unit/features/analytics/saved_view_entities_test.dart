import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';

void main() {
  test('kind wire values; the server calls a report a query', () {
    expect(SavedViewKind.fromWire('query'), SavedViewKind.report);
    expect(SavedViewKind.fromWire('dashboard'), SavedViewKind.dashboard);
    expect(SavedViewKind.fromWire('detail'), SavedViewKind.detail);
    expect(SavedViewKind.fromWire('customer'), SavedViewKind.customer);
    expect(() => SavedViewKind.fromWire('report'), throwsArgumentError);
  });

  test('all twelve period keys round-trip and an unknown one is refused', () {
    expect(ViewPeriodKey.values, hasLength(12));
    for (final k in ViewPeriodKey.values) {
      expect(ViewPeriodKey.fromWire(k.wire), k);
    }
    expect(() => ViewPeriodKey.fromWire('next_week'), throwsArgumentError);
  });

  group('a period\'s dates (#643)', () {
    (String, String) dates(ViewPeriodKey key, DateTime today, {int? days}) {
      final (s, e) = ViewPeriod(key: key, days: days).resolve(today);
      String iso(DateTime d) => d.toIso8601String().substring(0, 10);
      return (iso(s), iso(e));
    }

    test('on a Tuesday in December', () {
      final today = DateTime(2026, 12, 29);
      for (final (key, start, end) in [
        (ViewPeriodKey.today, '2026-12-29', '2026-12-29'),
        (ViewPeriodKey.yesterday, '2026-12-28', '2026-12-28'),
        (ViewPeriodKey.thisWeek, '2026-12-28', '2026-12-29'),
        (ViewPeriodKey.thisMonth, '2026-12-01', '2026-12-29'),
        (ViewPeriodKey.thisQuarter, '2026-10-01', '2026-12-29'),
        (ViewPeriodKey.thisYear, '2026-01-01', '2026-12-29'),
        (ViewPeriodKey.lastWeek, '2026-12-21', '2026-12-27'),
        (ViewPeriodKey.lastMonth, '2026-11-01', '2026-11-30'),
        (ViewPeriodKey.lastQuarter, '2026-07-01', '2026-09-30'),
        (ViewPeriodKey.lastYear, '2025-01-01', '2025-12-31'),
      ]) {
        expect(dates(key, today), (start, end), reason: key.wire);
      }
      expect(dates(ViewPeriodKey.lastNDays, today, days: 7), (
        '2026-12-23',
        '2026-12-29',
      ));
    });

    test('on a Sunday in January, across the year', () {
      final today = DateTime(2027, 1, 3);
      for (final (key, start, end) in [
        (ViewPeriodKey.thisWeek, '2026-12-28', '2027-01-03'),
        (ViewPeriodKey.thisQuarter, '2027-01-01', '2027-01-03'),
        (ViewPeriodKey.lastWeek, '2026-12-21', '2026-12-27'),
        (ViewPeriodKey.lastMonth, '2026-12-01', '2026-12-31'),
        (ViewPeriodKey.lastQuarter, '2026-10-01', '2026-12-31'),
        (ViewPeriodKey.lastYear, '2026-01-01', '2026-12-31'),
      ]) {
        expect(dates(key, today), (start, end), reason: key.wire);
      }
    });

    test('a fixed range keeps its dates', () {
      final p = ViewPeriod(
        key: ViewPeriodKey.fixed,
        start: DateTime(2026, 2, 1),
        end: DateTime(2026, 2, 5),
      );
      expect(p.resolve(DateTime(2026, 12, 29)), (p.start, p.end));
    });
  });

  test('isMine compares the owner id', () {
    final v = SavedView(
      id: 1,
      name: 'a',
      kind: SavedViewKind.report,
      owner: 'admin',
      definition: const {},
      period: const ViewPeriod(key: ViewPeriodKey.today),
      modifiedAt: DateTime(2026),
    );
    expect(v.isMine('admin'), isTrue);
    expect(v.isMine('other'), isFalse);
  });

  test('equality is by value', () {
    const a = ViewPeriod(key: ViewPeriodKey.lastNDays, days: 7);
    const b = ViewPeriod(key: ViewPeriodKey.lastNDays, days: 7);
    expect(a, b);
    expect(a, isNot(const ViewPeriod(key: ViewPeriodKey.lastNDays, days: 8)));
    expect(
      const SavedViewDraft(name: 'x', period: a),
      const SavedViewDraft(name: 'x', period: b),
    );
  });
}
