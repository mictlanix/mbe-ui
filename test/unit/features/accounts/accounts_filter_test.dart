import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';

AccountsFilter _parse(String url) =>
    AccountsFilter.fromQuery(ListQuery.fromUri(Uri.parse(url)));

void main() {
  group('AccountsFilter URL round trip', () {
    test('the default filter leaves the URL bare', () {
      const filter = AccountsFilter();
      expect(
        filter.toQuery().toUri('/sales/receivables').toString(),
        '/sales/receivables',
      );
      expect(_parse('/sales/receivables'), filter);
    });

    test('every facet round-trips, in the canonical order', () {
      const filter = AccountsFilter(
        sort: AccountsSort.overdue,
        overdueOnly: true,
        partyId: 7,
        salesAgentId: 3,
        facilityId: 51,
        pageIndex: 2,
      );
      final uri = filter.toQuery().toUri('/sales/receivables');
      expect(
        uri.toString(),
        '/sales/receivables?page=3&sort=overdue&overdue=1&party=7&agent=3&facility=51',
      );
      expect(_parse(uri.toString()), filter);
    });

    test('the default sort and "overdue only" off are never written', () {
      final uri = const AccountsFilter(
        sort: AccountsSort.owed,
        partyId: 1,
      ).toQuery().toUri('/x');
      expect(uri.toString(), '/x?party=1');
    });

    test('an unknown sort and non-numeric ids are ignored', () {
      final filter = _parse('/x?sort=bogus&party=abc&agent=&facility=1.5');
      expect(filter, const AccountsFilter());
    });

    test('only overdue=1 turns "overdue only" on', () {
      expect(_parse('/x?overdue=1').overdueOnly, isTrue);
      expect(_parse('/x?overdue=true').overdueOnly, isFalse);
      expect(_parse('/x?overdue=0').overdueOnly, isFalse);
    });
  });

  group('badge and narrowing', () {
    test('the badge counts every non-default control, a sort included', () {
      expect(const AccountsFilter().activeFilterCount, 0);
      expect(
        const AccountsFilter(sort: AccountsSort.oldest).activeFilterCount,
        1,
      );
      expect(
        const AccountsFilter(
          sort: AccountsSort.overdue,
          overdueOnly: true,
          partyId: 1,
          salesAgentId: 2,
          facilityId: 3,
        ).activeFilterCount,
        5,
      );
    });

    test('a sort reorders but does not narrow', () {
      expect(
        const AccountsFilter(sort: AccountsSort.oldest).isNarrowed,
        isFalse,
      );
      expect(const AccountsFilter(overdueOnly: true).isNarrowed, isTrue);
      expect(const AccountsFilter(partyId: 1).isNarrowed, isTrue);
    });

    test('the page does not count toward the badge', () {
      expect(const AccountsFilter(pageIndex: 4).activeFilterCount, 0);
    });
  });

  group('page reset', () {
    test('onFirstPage returns to page 0 and keeps the rest', () {
      const filter = AccountsFilter(partyId: 9, pageIndex: 3);
      expect(filter.onFirstPage(), const AccountsFilter(partyId: 9));
    });

    test('cleared empties everything, page included', () {
      const filter = AccountsFilter(
        sort: AccountsSort.oldest,
        overdueOnly: true,
        facilityId: 2,
        pageIndex: 5,
      );
      expect(filter.cleared(), const AccountsFilter());
    });
  });
}
