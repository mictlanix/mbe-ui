import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';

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

  group('the collection period (spec 088, collection)', () {
    final today = DateTime(2026, 12, 18);
    AccountsFilter parse(String url) => AccountsFilter.fromQuery(
      ListQuery.fromUri(Uri.parse(url)),
      today: today,
    );

    test('the default, last month, is left out of the URL', () {
      expect(const AccountsFilter().toQuery().toUri('/x').toString(), '/x');
      expect(parse('/x').collectionPeriod, const CollectionPeriod.lastMonth());
    });

    test('every other period round-trips, after the facility', () {
      for (final (period, value) in [
        (const CollectionPeriod.thisMonth(), 'this-month'),
        (const CollectionPeriod.lastMonths(6), '6m'),
        (const CollectionPeriod.month(2026, 3), '2026-03'),
      ]) {
        final filter = AccountsFilter(facilityId: 51, collectionPeriod: period);
        final uri = filter.toQuery().toUri('/x').toString();
        expect(uri, '/x?facility=51&collection=$value');
        expect(parse(uri), filter);
      }
    });

    test('a month outside the last 12 falls back to the default', () {
      expect(
        parse('/x?collection=2025-11').collectionPeriod,
        const CollectionPeriod.lastMonth(),
      );
    });

    test('without today (payables) collection is ignored', () {
      expect(_parse('/x?collection=this-month'), const AccountsFilter());
    });

    test('al (mbe-api#388): a past day round-trips; today, later or without '
        'today (payables) is null', () {
      final filter = AccountsFilter(
        facilityId: 51,
        asOf: DateTime(2026, 11, 30),
      );
      final uri = filter.toQuery().toUri('/x').toString();
      expect(uri, '/x?facility=51&as-of=2026-11-30');
      expect(parse(uri), filter);
      expect(filter.activeFilterCount, 2);
      expect(filter.isNarrowed, isTrue); // the facility, not the day
      expect(parse('/x?as-of=2026-12-18').asOf, isNull);
      expect(parse('/x?as-of=2027-01-31').asOf, isNull);
      expect(parse('/x?as-of=nope').asOf, isNull);
      expect(_parse('/x?as-of=2026-11-30').asOf, isNull);
      expect(AccountsFilter(asOf: DateTime(2026, 11, 30)).isNarrowed, isFalse);
    });

    test('it counts toward the badge but does not narrow the list', () {
      const filter = AccountsFilter(
        collectionPeriod: CollectionPeriod.thisMonth(),
      );
      expect(filter.activeFilterCount, 1);
      expect(filter.isNarrowed, isFalse);
    });

    test('changing it keeps the page; any other change returns to page 0', () {
      const previous = AccountsFilter(partyId: 7, pageIndex: 3);
      final period = previous.copyWith(
        collectionPeriod: const CollectionPeriod.lastMonths(3),
      );
      expect(period.after(previous), period);
      final overdue = previous.copyWith(overdueOnly: true);
      expect(overdue.after(previous).pageIndex, 0);
      final both = period.copyWith(overdueOnly: true);
      expect(both.after(previous).pageIndex, 0);
    });
  });
}
