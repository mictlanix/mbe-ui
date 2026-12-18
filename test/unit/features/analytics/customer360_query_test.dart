import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';

final _today = DateTime(2026, 12, 18);

Customer360Query _parse(String url) =>
    Customer360Query.fromQuery(ListQuery.fromUri(Uri.parse(url)), 9, _today);

void main() {
  test('the default range is the 12 months to today', () {
    final d = Customer360Query.defaultRange(_today);
    expect(d.start, DateTime(2026, 1, 1));
    expect(d.end, DateTime(2026, 12, 18));
    expect(
      Customer360Query.defaultRange(DateTime(2027, 3, 31)).start,
      DateTime(2026, 4, 1),
    );
  });

  test('a bare URL is the default and writes nothing back', () {
    final q = _parse('/x');
    expect(q.customerId, 9);
    expect(q.start, DateTime(2026, 1, 1));
    expect(q.end, _today);
    expect(q.facilityId, isNull);
    expect(q.toQuery(_today).facets, isEmpty);
  });

  test('every key round trips', () {
    final q = _parse('/x?desde=2026-03-01&hasta=2026-05-31&sucursal=4');
    expect(q.start, DateTime(2026, 3, 1));
    expect(q.end, DateTime(2026, 5, 31));
    expect(q.facilityId, 4);
    final back = q.toQuery(_today);
    expect(back.facet('desde'), '2026-03-01');
    expect(back.facet('hasta'), '2026-05-31');
    expect(back.facet('sucursal'), '4');
    expect(Customer360Query.fromQuery(back, 9, _today), q);
  });

  test('only the key that differs from the default is written', () {
    final q = _parse('/x?desde=2026-03-01');
    final back = q.toQuery(_today);
    expect(back.facet('desde'), '2026-03-01');
    expect(back.facet('hasta'), isNull);
  });

  test('invalid dates or an inverted range take the default', () {
    expect(_parse('/x?desde=2026-02-31').start, DateTime(2026, 1, 1));
    expect(_parse('/x?sucursal=abc').facilityId, isNull);
    final inverted = _parse('/x?desde=2026-06-01&hasta=2026-05-01');
    expect(inverted.start, DateTime(2026, 1, 1));
    expect(inverted.end, _today);
  });

  test('toRequest carries the customer, the range and the branch', () {
    final r = Customer360Query(
      customerId: 9,
      start: DateTime(2026, 3, 1),
      end: DateTime(2026, 5, 31),
      facilityId: 4,
    ).toRequest();
    expect(r.customer, 9);
    expect(r.start.toDateTime(), DateTime(2026, 3, 1));
    expect(r.end.toDateTime(), DateTime(2026, 5, 31));
    expect(r.facility, 4);
    expect(_parse('/x').toRequest().facility, isNull);
  });

  test('buckets keep display order and wire values', () {
    expect(AgingBucket.values.map((b) => b.wire), [
      'current',
      '1-30',
      '31-60',
      '61-90',
      '90+',
    ]);
    expect(DueBucket.values.map((b) => b.wire), [
      'overdue',
      '1-7',
      '8-30',
      '31-60',
      '60+',
    ]);
    expect(AgingBucket.fromWire('61-90'), AgingBucket.b61_90);
    expect(AgingBucket.fromWire('x'), isNull);
    expect(DueBucket.fromWire('60+'), DueBucket.d60Plus);
  });
}
