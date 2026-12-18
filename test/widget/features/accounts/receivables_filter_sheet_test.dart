import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_filter_sheet.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';

import 'receivables_harness.dart';

const _read = 2;
const _reader = {
  SystemObject.accountsReceivable: _read,
  SystemObject.customerPayments: 6,
};

void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());
  late List<AccountsFilter> changes;

  Future<void> pumpPanel(
    WidgetTester tester, {
    AccountsFilter filter = const AccountsFilter(),
    Map<SystemObject, int> rights = _reader,
    bool administrator = false,
  }) async {
    changes = [];
    await harness.pumpChild(
      tester,
      ReceivablesFiltersPanel(filter: filter, onChanged: changes.add),
      who: ReceivablesHarness.user(
        rights: rights,
        administrator: administrator,
      ),
      extraOverrides: [
        customerDisplayNameProvider.overrideWith(
          (ref, id) async => 'Cliente $id',
        ),
        employeeDisplayNameProvider.overrideWith(
          (ref, id) async => 'Agente $id',
        ),
        facilityDisplayNameProvider.overrideWith(
          (ref, id) async => 'Sucursal $id',
        ),
      ],
    );
  }

  testWidgets('an administrator sees the sort, overdue only and all three '
      'facets', (tester) async {
    await pumpPanel(tester, rights: const {}, administrator: true);

    for (final sort in AccountsSort.values) {
      expect(key('receivables_sort_${sort.name}'), findsOneWidget);
    }
    expect(key('receivables_overdue_only'), findsOneWidget);
    expect(key('receivables_filter_customer'), findsOneWidget);
    expect(key('receivables_filter_agent'), findsOneWidget);
    expect(key('receivables_filter_facility'), findsOneWidget);
  });

  testWidgets('a scoped reader with no Customers or Employees read sees only '
      'the sort and overdue only', (tester) async {
    await pumpPanel(tester);

    expect(key('receivables_sort_owed'), findsOneWidget);
    expect(key('receivables_overdue_only'), findsOneWidget);
    expect(key('receivables_filter_customer'), findsNothing);
    expect(key('receivables_filter_agent'), findsNothing);
    expect(key('receivables_filter_facility'), findsNothing);
  });

  testWidgets('Customers read alone adds the customer facet', (tester) async {
    await pumpPanel(
      tester,
      rights: {..._reader, SystemObject.customers: _read},
    );

    expect(key('receivables_filter_customer'), findsOneWidget);
    expect(key('receivables_filter_agent'), findsNothing);
    expect(key('receivables_filter_facility'), findsNothing);
  });

  testWidgets('Employees read alone adds the agent facet', (tester) async {
    await pumpPanel(
      tester,
      rights: {..._reader, SystemObject.employees: _read},
    );

    expect(key('receivables_filter_agent'), findsOneWidget);
    expect(key('receivables_filter_customer'), findsNothing);
  });

  testWidgets('a reader of 101 with Facilities read gets the facility facet '
      'and nothing else', (tester) async {
    await pumpPanel(
      tester,
      rights: {
        ..._reader,
        SystemObject.searchCreditsFromAllStores: _read,
        SystemObject.facilities: _read,
      },
    );

    expect(key('receivables_filter_facility'), findsOneWidget);
    expect(key('receivables_filter_customer'), findsNothing);
    expect(key('receivables_filter_agent'), findsNothing);
  });

  testWidgets('a reader of 101 without Facilities read gets no facility '
      'picker: its options would be refused', (tester) async {
    await pumpPanel(
      tester,
      rights: {..._reader, SystemObject.searchCreditsFromAllStores: _read},
    );

    expect(key('receivables_filter_facility'), findsNothing);
  });

  testWidgets('choosing a sort and ticking overdue only each return the whole '
      'new filter', (tester) async {
    await pumpPanel(
      tester,
      filter: const AccountsFilter(partyId: 7, pageIndex: 3),
    );

    await tester.tap(key('receivables_sort_overdue'));
    await tester.pump();
    expect(changes.last.sort, AccountsSort.overdue);
    expect(changes.last.partyId, 7);

    await tester.tap(key('receivables_overdue_only'));
    await tester.pump();
    expect(changes.last.overdueOnly, isTrue);
    expect(changes.last.partyId, 7);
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
      tester.widget<CheckboxListTile>(key('receivables_overdue_only')).value,
      isTrue,
    );
  });

  testWidgets(
    'a facet that arrives in the address shows its name, not its id',
    (tester) async {
      await pumpPanel(
        tester,
        rights: const {},
        administrator: true,
        filter: const AccountsFilter(
          partyId: 7,
          salesAgentId: 3,
          facilityId: 51,
        ),
      );

      expect(find.text('Cliente 7'), findsOneWidget);
      expect(find.text('Agente 3'), findsOneWidget);
      expect(find.text('Sucursal 51'), findsOneWidget);
    },
  );

  testWidgets('an unset facet reads "Todos" (the facility, "Todas las '
      'sucursales"), not a blank field', (tester) async {
    await pumpPanel(tester, rights: const {}, administrator: true);

    expect(find.text('Todos'), findsNWidgets(2));
    expect(find.text('Todas las sucursales'), findsOneWidget);
  });

  group('facets in the address with their pickers hidden (#462)', () {
    testWidgets('a scoped reader sees the customer and agent read-only, by '
        'kind and number, and no facility (it does not filter for them)', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        filter: const AccountsFilter(
          partyId: 5,
          salesAgentId: 7,
          facilityId: 51,
        ),
      );

      expect(key('receivables_filter_customer'), findsNothing);
      expect(key('receivables_filter_agent'), findsNothing);
      expect(
        find.descendant(
          of: key('receivables_filter_customer_applied'),
          matching: find.text('Cliente #5'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: key('receivables_filter_agent_applied'),
          matching: find.text('Empleado #7'),
        ),
        findsOneWidget,
      );
      expect(key('receivables_filter_facility_applied'), findsNothing);

      await tester.tap(
        find.descendant(
          of: key('receivables_filter_agent_applied'),
          matching: find.byIcon(Icons.close),
        ),
      );
      await tester.pump();
      expect(changes.last.salesAgentId, isNull);
      expect(changes.last.partyId, 5);
    });

    testWidgets('a wide reader without Facilities read sees the facility '
        'read-only, and its ✕ clears only it', (tester) async {
      await pumpPanel(
        tester,
        filter: const AccountsFilter(facilityId: 51, overdueOnly: true),
        rights: {..._reader, SystemObject.searchCreditsFromAllStores: _read},
      );

      final applied = key('receivables_filter_facility_applied');
      expect(
        find.descendant(of: applied, matching: find.text('Instalación #51')),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: applied, matching: find.byIcon(Icons.close)),
      );
      await tester.pump();
      expect(changes.last.facilityId, isNull);
      expect(changes.last.overdueOnly, isTrue);
    });
  });

  group('Periodo de cobranza (spec 088)', () {
    testWidgets('lists last month, this month, the spans and the last 12 '
        'months, and returns the whole new filter', (tester) async {
      await pumpPanel(
        tester,
        filter: const AccountsFilter(partyId: 7, pageIndex: 3),
      );

      final field = key('receivables_collection_period');
      expect(field, findsOneWidget);
      expect(find.text('Mes pasado (noviembre de 2026)'), findsOneWidget);

      await tester.tap(field);
      await tester.pumpAndSettle();
      for (final option in [
        'Este mes (al 2026-12-18)',
        'Últimos 3 meses',
        'Últimos 6 meses',
        'Últimos 12 meses',
        'Noviembre de 2026',
        'Diciembre de 2025',
      ]) {
        expect(find.text(option), findsWidgets, reason: option);
      }
      expect(find.text('Noviembre de 2025'), findsNothing);

      await tester.tap(find.text('Últimos 6 meses').last);
      await tester.pumpAndSettle();
      expect(
        changes.last,
        const AccountsFilter(
          partyId: 7,
          pageIndex: 3,
          collectionPeriod: CollectionPeriod.lastMonths(6),
        ),
      );
    });

    testWidgets('shows the period already chosen', (tester) async {
      await pumpPanel(
        tester,
        filter: const AccountsFilter(
          collectionPeriod: CollectionPeriod.month(2026, 3),
        ),
      );

      expect(find.text('Marzo de 2026'), findsOneWidget);
    });

    testWidgets('is absent without 18 or 46 read', (tester) async {
      await pumpPanel(tester, rights: const {SystemObject.customerPayments: 6});

      expect(key('receivables_collection_period'), findsNothing);
    });
  });
}
