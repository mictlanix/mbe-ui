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
