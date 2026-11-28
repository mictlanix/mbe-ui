import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_filter.dart';

void main() {
  ExpenseVouchersFilter parse(String query) => ExpenseVouchersFilter.fromQuery(
    ListQuery.fromUri(Uri.parse('/x?$query')),
  );

  group('ExpenseVouchersFilter', () {
    test('an empty address is the default view', () {
      final f = parse('');
      expect(f.mine, isFalse);
      expect(f.creatorId, isNull);
      expect(f.status, isNull);
      expect(f.facilityId, isNull);
      expect(f.from, isNull);
      expect(f.pageIndex, 0);
      expect(f.activeFilterCount, 0);
      expect(f.isNarrowed, isFalse);
    });

    test('every key round-trips through the address', () {
      final filter = ExpenseVouchersFilter(
        creatorId: 7,
        status: ExpenseVoucherStatusFilter.completed,
        facilityId: 3,
        from: DateTime(2026, 11, 1),
        to: DateTime(2026, 11, 28),
        pageIndex: 2,
      );
      final back = ExpenseVouchersFilter.fromQuery(filter.toQuery());
      expect(back, filter);
    });

    test('mine round-trips and is dropped when off', () {
      const on = ExpenseVouchersFilter(mine: true);
      expect(ExpenseVouchersFilter.fromQuery(on.toQuery()).mine, isTrue);
      expect(const ExpenseVouchersFilter().toQuery().facets, isEmpty);
    });

    test('the status facet takes the three server values', () {
      for (final s in ExpenseVoucherStatusFilter.values) {
        expect(parse('status=${s.name}').status, s);
      }
    });

    test('an unknown status, creator or facility is ignored', () {
      final f = parse('status=voided&creator=abc&facility=x');
      expect(f.status, isNull);
      expect(f.creatorId, isNull);
      expect(f.facilityId, isNull);
    });

    test('a half-open or reversed date range is dropped', () {
      expect(parse('from=2026-11-01').from, isNull);
      expect(parse('to=2026-11-01').to, isNull);
      final reversed = parse('from=2026-11-28&to=2026-11-01');
      expect(reversed.from, isNull);
      expect(reversed.to, isNull);
    });

    test('mine and creator exclude each other', () {
      expect(parse('mine=true&creator=5').mine, isFalse);
      expect(parse('mine=true&creator=5').creatorId, 5);

      const picked = ExpenseVouchersFilter(creatorId: 5);
      final mine = picked.withMine(true);
      expect(mine.mine, isTrue);
      expect(mine.creatorId, isNull);

      const mineOn = ExpenseVouchersFilter(mine: true);
      final creator = mineOn.withCreator(9);
      expect(creator.creatorId, 9);
      expect(creator.mine, isFalse);

      // Clearing the creator leaves mine alone.
      expect(mineOn.withCreator(null).mine, isTrue);
    });

    test('changing mine or creator goes back to page 1', () {
      const f = ExpenseVouchersFilter(pageIndex: 3);
      expect(f.withMine(true).pageIndex, 0);
      expect(f.withCreator(2).pageIndex, 0);
    });

    test('the badge counts mine/creator once, status, facility and dates', () {
      final f = ExpenseVouchersFilter(
        mine: true,
        status: ExpenseVoucherStatusFilter.draft,
        facilityId: 1,
        from: DateTime(2026, 11, 1),
        to: DateTime(2026, 11, 2),
        pageIndex: 4,
      );
      expect(f.activeFilterCount, 4);
      expect(f.isNarrowed, isTrue);
      expect(const ExpenseVouchersFilter(creatorId: 3).activeFilterCount, 1);
    });

    test('cleared() empties everything and returns to page 1', () {
      final f = ExpenseVouchersFilter(
        mine: true,
        status: ExpenseVoucherStatusFilter.draft,
        pageIndex: 2,
      );
      expect(f.cleared(), const ExpenseVouchersFilter());
    });
  });
}
