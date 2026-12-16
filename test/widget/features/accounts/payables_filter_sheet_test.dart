import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_filter_sheet.dart';

import 'payables_harness.dart';

const _read = 2;

void main() {
  late PayablesHarness harness;
  setUp(() => harness = PayablesHarness());
  late List<AccountsFilter> changes;

  Future<void> pumpPanel(
    WidgetTester tester, {
    AccountsFilter filter = const AccountsFilter(),
    Map<SystemObject, int>? rights,
    bool administrator = false,
  }) async {
    changes = [];
    await harness.pumpChild(
      tester,
      PayablesFiltersPanel(filter: filter, onChanged: changes.add),
      who: PayablesHarness.user(rights: rights, administrator: administrator),
    );
  }

  testWidgets('a reader of 19 alone sees the sort and overdue only, and no '
      'supplier, agent or facility facet', (tester) async {
    await pumpPanel(tester);

    for (final sort in AccountsSort.values) {
      expect(key('payables_sort_${sort.name}'), findsOneWidget);
    }
    expect(key('payables_overdue_only'), findsOneWidget);
    expect(key('payables_filter_supplier'), findsNothing);
    expect(key('payables_filter_agent'), findsNothing);
    expect(key('payables_filter_facility'), findsNothing);
  });

  testWidgets('Suppliers read adds the supplier facet, and an administrator '
      'sees it too, but neither ever gets an agent or facility facet', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      rights: const {
        SystemObject.accountsPayable: _read,
        SystemObject.suppliers: _read,
      },
    );
    expect(key('payables_filter_supplier'), findsOneWidget);
    expect(key('payables_filter_agent'), findsNothing);
    expect(key('payables_filter_facility'), findsNothing);

    await pumpPanel(tester, rights: const {}, administrator: true);
    expect(key('payables_filter_supplier'), findsOneWidget);
    expect(key('payables_filter_agent'), findsNothing);
    expect(key('payables_filter_facility'), findsNothing);
  });

  testWidgets('the sort labels use the supplier wording', (tester) async {
    await pumpPanel(tester);

    expect(find.text('Mayor adeudo'), findsOneWidget);
    expect(find.text('Mayor vencido'), findsOneWidget);
    expect(find.text('Orden más antigua'), findsOneWidget);
    expect(find.text('Pedido más antiguo'), findsNothing);
  });

  testWidgets('choosing a sort and ticking overdue only each return the whole '
      'new filter', (tester) async {
    await pumpPanel(
      tester,
      filter: const AccountsFilter(partyId: 318, pageIndex: 3),
    );

    await tester.tap(key('payables_sort_overdue'));
    await tester.pump();
    expect(changes.last.sort, AccountsSort.overdue);
    expect(changes.last.partyId, 318);

    await tester.tap(key('payables_overdue_only'));
    await tester.pump();
    expect(changes.last.overdueOnly, isTrue);
    expect(changes.last.partyId, 318);
  });

  testWidgets('the current sort and overdue only are shown as selected', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      filter: const AccountsFilter(
        sort: AccountsSort.oldest,
        overdueOnly: true,
      ),
    );

    expect(
      tester
          .widget<RadioGroup<AccountsSort>>(
            find.byType(RadioGroup<AccountsSort>),
          )
          .groupValue,
      AccountsSort.oldest,
    );
    expect(
      tester.widget<CheckboxListTile>(key('payables_overdue_only')).value,
      isTrue,
    );
  });

  testWidgets('a supplier in the address shows its name, not its id', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      rights: const {
        SystemObject.accountsPayable: _read,
        SystemObject.suppliers: _read,
      },
      filter: const AccountsFilter(partyId: 318),
    );

    expect(find.text('Proveedor 318'), findsOneWidget);
  });

  testWidgets('an unset supplier facet reads "Todos", not a blank field', (
    tester,
  ) async {
    await pumpPanel(tester, rights: const {}, administrator: true);

    expect(find.text('Todos'), findsOneWidget);
  });

  group('payablesFilterFrom', () {
    test(
      'keeps the supplier, sort and overdue, and drops agent and facility',
      () {
        final stray = payablesFilterFrom(
          const ListQuery()
              .withFacet('party', '318')
              .withFacet('sort', 'oldest')
              .withFacet('overdue', '1')
              .withFacet('agent', '3')
              .withFacet('facility', '51'),
        );
        expect(stray.sort, AccountsSort.oldest);
        expect(stray.overdueOnly, isTrue);
        expect(stray.partyId, 318);
        expect(stray.salesAgentId, isNull);
        expect(stray.facilityId, isNull);
        // The badge counts only what this side uses, and the next URL the
        // drawer writes carries neither stray key.
        expect(stray.activeFilterCount, 3);
        expect(stray.toQuery().facet('agent'), isNull);
        expect(stray.toQuery().facet('facility'), isNull);
      },
    );
  });

  group('a supplier in the address with the picker hidden (#462)', () {
    testWidgets('shows read-only as "Proveedor #id" and its ✕ clears only it', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        filter: const AccountsFilter(
          partyId: 86,
          overdueOnly: true,
          pageIndex: 2,
        ),
      );

      expect(key('payables_filter_supplier'), findsNothing);
      final applied = key('payables_filter_supplier_applied');
      expect(applied, findsOneWidget);
      expect(
        find.descendant(of: applied, matching: find.text('Proveedor #86')),
        findsOneWidget,
      );
      expect(find.byTooltip('Quitar este filtro'), findsOneWidget);

      await tester.tap(
        find.descendant(of: applied, matching: find.byIcon(Icons.close)),
      );
      await tester.pump();
      expect(changes.last.partyId, isNull);
      expect(changes.last.overdueOnly, isTrue);
    });

    testWidgets('is absent when no supplier is set, or when the picker shows', (
      tester,
    ) async {
      await pumpPanel(tester);
      expect(key('payables_filter_supplier_applied'), findsNothing);

      await pumpPanel(
        tester,
        filter: const AccountsFilter(partyId: 86),
        rights: {
          SystemObject.accountsPayable: _read,
          SystemObject.suppliers: _read,
        },
      );
      expect(key('payables_filter_supplier'), findsOneWidget);
      expect(key('payables_filter_supplier_applied'), findsNothing);
    });
  });
}
