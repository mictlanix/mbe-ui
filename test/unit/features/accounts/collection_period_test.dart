import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';

final _today = DateTime(2026, 12, 18);

CollectionPeriod _parse(String? url, [DateTime? today]) =>
    CollectionPeriod.fromUrl(url, today ?? _today);

void main() {
  group('URL', () {
    test('the default is omitted and an absent key is the default', () {
      expect(const CollectionPeriod.lastMonth().toUrl(), isNull);
      expect(_parse(null), const CollectionPeriod.lastMonth());
    });

    test('every form round trips', () {
      for (final p in const [
        CollectionPeriod.thisMonth(),
        CollectionPeriod.lastMonths(3),
        CollectionPeriod.lastMonths(6),
        CollectionPeriod.lastMonths(12),
        CollectionPeriod.month(2026, 11),
        CollectionPeriod.month(2025, 12),
      ]) {
        expect(_parse(p.toUrl()), p, reason: '${p.toUrl()}');
      }
      expect(const CollectionPeriod.month(2026, 3).toUrl(), '2026-03');
      expect(const CollectionPeriod.thisMonth().toUrl(), 'this-month');
      expect(const CollectionPeriod.lastMonths(6).toUrl(), '6m');
    });

    test('a month outside the last 12 complete months falls back', () {
      // Today is December 2026: November 2026 back to December 2025.
      expect(_parse('2026-12'), const CollectionPeriod.lastMonth());
      expect(_parse('2027-01'), const CollectionPeriod.lastMonth());
      expect(_parse('2025-11'), const CollectionPeriod.lastMonth());
      expect(_parse('2026-13'), const CollectionPeriod.lastMonth());
      expect(_parse('2026-00'), const CollectionPeriod.lastMonth());
    });

    test('the window follows today, across the year boundary', () {
      final january = DateTime(2027, 1, 5);
      expect(
        _parse('2026-12', january),
        const CollectionPeriod.month(2026, 12),
      );
      expect(_parse('2026-01', january), const CollectionPeriod.month(2026, 1));
      expect(_parse('2025-12', january), const CollectionPeriod.lastMonth());
    });

    test('anything else falls back', () {
      for (final v in ['', 'x', '5m', '0m', '24m', '2026-1', 'MES']) {
        expect(_parse(v), const CollectionPeriod.lastMonth(), reason: v);
      }
    });
  });

  group('range', () {
    test('last month', () {
      final r = const CollectionPeriod.lastMonth().range(_today);
      expect(r.start, DateTime(2026, 11, 1));
      expect(r.end, DateTime(2026, 11, 30));
    });

    test('last month in January is the previous year\'s December', () {
      final r = const CollectionPeriod.lastMonth().range(DateTime(2027, 1, 9));
      expect(r.start, DateTime(2026, 12, 1));
      expect(r.end, DateTime(2026, 12, 31));
    });

    test('a month runs from its 1st to its last day, leap February too', () {
      final r = const CollectionPeriod.month(2028, 2).range(DateTime(2028, 6));
      expect(r.start, DateTime(2028, 2, 1));
      expect(r.end, DateTime(2028, 2, 29));
      final s = const CollectionPeriod.month(2026, 4).range(_today);
      expect(s.end, DateTime(2026, 4, 30));
    });

    test('this month ends today', () {
      final r = const CollectionPeriod.thisMonth().range(_today);
      expect(r.start, DateTime(2026, 12, 1));
      expect(r.end, DateTime(2026, 12, 18));
    });

    test('the last n months end at the previous month-end', () {
      final r3 = const CollectionPeriod.lastMonths(3).range(_today);
      expect(r3.start, DateTime(2026, 9, 1));
      expect(r3.end, DateTime(2026, 11, 30));
      final r12 = const CollectionPeriod.lastMonths(12).range(_today);
      expect(r12.start, DateTime(2025, 12, 1));
      expect(r12.end, DateTime(2026, 11, 30));
    });

    test('the last n months cross the year boundary in January', () {
      final r = const CollectionPeriod.lastMonths(
        6,
      ).range(DateTime(2027, 1, 9));
      expect(r.start, DateTime(2026, 7, 1));
      expect(r.end, DateTime(2026, 12, 31));
    });
  });

  test('recentMonths lists the 12 complete months, newest first', () {
    final months = CollectionPeriod.recentMonths(_today);
    expect(months.length, 12);
    expect(months.first, const CollectionPeriod.month(2026, 11));
    expect(months.last, const CollectionPeriod.month(2025, 12));
    for (final m in months) {
      expect(_parse(m.toUrl()), m);
    }
  });

  test('CollectionKey has value equality', () {
    const a = CollectionKey(facilityId: 2, salesAgentId: 5);
    const b = CollectionKey(facilityId: 2, salesAgentId: 5);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == const CollectionKey(facilityId: 2), isFalse);
    expect(
      a == a.copyWith(collectionPeriod: const CollectionPeriod.thisMonth()),
      isFalse,
    );
  });
}
