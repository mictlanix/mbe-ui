import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_controller.dart';

import '../../../unit/features/accounts/fake_receivables_repository.dart';
import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

const _read = 2;
const _scopedRights = {
  SystemObject.accountsReceivable: _read,
  SystemObject.customerPayments: 6,
};

void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  // A pushed route leaves the base configuration's URI, so read the top one.
  String path(GoRouter router) => currentRouteUri(router).toString();

  group('populated', () {
    testWidgets('an administrator sees every facility, the totals, the rows '
        'and the utilization of each', (tester) async {
      await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
      );

      expect(
        find.text('Saldos actuales de todas las sucursales'),
        findsOneWidget,
      );
      expect(key('receivables_totals'), findsOneWidget);
      expect(
        tester.widget<Text>(key('receivables_totals_owed')).data,
        contains('147,420.00'),
      );

      expect(key('receivables_row_7'), findsOneWidget);
      expect(find.text('Constructora Rivera'), findsOneWidget);
      expect(find.text('Ferremat del Sureste'), findsOneWidget);
      expect(
        tester.widget<Text>(key('receivables_owed_7')).data,
        contains('96,400.00'),
      );
      expect(
        tester.widget<Text>(key('receivables_overdue_7')).data,
        contains('40,200.00'),
      );
      expect(
        tester.widget<Text>(key('receivables_net_7')).data,
        contains('94,900.00'),
      );
      expect(find.text('Laura Paz'), findsOneWidget);

      // Over the limit: ⚠ and the percent as the formatter renders it.
      expect(find.text('113.41 %'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      // No limit.
      expect(find.text('Sin límite'), findsOneWidget);
    });

    testWidgets('the band and the totals share the filter button\'s and the '
        'table\'s edges (#446)', (tester) async {
      await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
        appTheme: true,
      );

      // The table's surface: the Card's material, inside its margin.
      final surface = tester.getRect(
        find
            .descendant(
              of: find.descendant(
                of: key('receivables_table'),
                matching: find.byType(Card),
              ),
              matching: find.byType(Material),
            )
            .first,
      );
      // The bar's first control: Exportar…, before the filters (spec 088).
      final filter = tester.getRect(key('receivables_export'));
      final banner = tester.getRect(key('receivables_scope'));
      final totals = tester.getRect(key('receivables_totals'));
      expect(filter.left, surface.left);
      expect(banner.left, surface.left);
      expect(totals.left, surface.left);
      expect(banner.right, surface.right);
      expect(totals.right, surface.right);
      expect(
        tester.getTopLeft(find.byType(KpiTileCard).first).dx,
        surface.left,
      );
    });

    testWidgets('a wide user sends no facility by default', (tester) async {
      await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
      );

      final call = harness.repository.listCalls.single;
      expect(call.facilityId, isNull);
      expect(call.sort, AccountsSort.owed);
      expect(call.skip, 0);
    });

    testWidgets('a row tap opens the customer account', (tester) async {
      final router = await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
      );

      await tester.tap(key('receivables_row_7'));
      await tester.pumpAndSettle();

      expect(path(router), '/sales/receivables/7');
      expect(key('account_stand_in'), findsOneWidget);
    });

    testWidgets('a negative net shows as negative', (tester) async {
      harness.repository.pageResult = defaultPage(
        items: [
          domainSummary(
            owed: '0.00',
            overdue: '0.00',
            credit: '1500.00',
            net: '-1500.00',
          ),
        ],
      );
      await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
      );

      expect(tester.widget<Text>(key('receivables_net_7')).data, contains('-'));
    });
  });

  group('scope', () {
    testWidgets('a scoped user sends their own facility and sees only it', (
      tester,
    ) async {
      harness.repository.pageResult = defaultPage(
        allFacilities: false,
        facilityId: 51,
      );
      await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: _scopedRights, facilityId: 51),
        // The URL tries to name another facility; it is overridden.
        location: '/sales/receivables?facility=99',
      );

      expect(harness.repository.listCalls.single.facilityId, 51);
      // No Facilities read: the banner shows the id, not a name.
      expect(find.text('Saldos actuales de la sucursal #51'), findsOneWidget);
      expect(find.textContaining('todas las sucursales'), findsNothing);
    });

    testWidgets('a scoped user with Facilities read sees the facility named', (
      tester,
    ) async {
      harness.repository.pageResult = defaultPage(
        allFacilities: false,
        facilityId: 51,
      );
      await harness.pump(
        tester,
        who: ReceivablesHarness.user(
          rights: {..._scopedRights, SystemObject.facilities: _read},
        ),
      );

      expect(
        find.text('Saldos actuales de la sucursal Sucursal 51'),
        findsOneWidget,
      );
    });

    testWidgets('a scoped user with no facility sends nothing', (tester) async {
      await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: _scopedRights, facilityId: null),
      );

      expect(key('receivables_no_facility'), findsOneWidget);
      expect(harness.repository.listCalls, isEmpty);
      expect(key('receivables_table'), findsNothing);
    });

    testWidgets('a facility the server refuses is dropped from the address and '
        'the user is told', (tester) async {
      harness.repository.listHandler = (call) async {
        if (call.facilityId != null) {
          throw AppError.server(
            problem: ApiProblem(
              codeName: 'facility.other_facility',
              code: api.ErrorCode.facilityPeriodOtherFacility,
              params: const {'resource': 'receivable'},
            ),
          );
        }
        return defaultPage();
      };

      final router = await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
        location: '/sales/receivables?facility=99',
      );

      expect(
        find.text('No tienes acceso a esa sucursal. Se muestra la tuya.'),
        findsOneWidget,
      );
      expect(path(router), '/sales/receivables');
      expect(key('receivables_row_7'), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('nothing open: the empty message and no totals', (
      tester,
    ) async {
      harness.repository.pageResult = defaultPage(items: const [], total: 0);
      await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
      );

      expect(find.text('No hay cuentas por cobrar abiertas.'), findsOneWidget);
      expect(key('receivables_totals'), findsNothing);
      expect(key('receivables_table'), findsNothing);
    });

    testWidgets('filtered to nothing: the filtered-empty state, cleared in one '
        'tap', (tester) async {
      harness.repository.listHandler = (call) async => call.overdueOnly
          ? defaultPage(items: const [], total: 0)
          : defaultPage();
      final router = await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
        location: '/sales/receivables?overdue=1',
      );

      expect(find.text('Limpiar filtros'), findsOneWidget);
      expect(key('receivables_totals'), findsNothing);

      await tester.tap(find.text('Limpiar filtros'));
      await tester.pumpAndSettle();

      expect(path(router), '/sales/receivables');
      expect(key('receivables_row_7'), findsOneWidget);
    });

    testWidgets('an error offers Reintentar, and a retry loads the page', (
      tester,
    ) async {
      var calls = 0;
      harness.repository.listHandler = (_) async {
        calls++;
        if (calls == 1) throw const AppError.network();
        return defaultPage();
      };
      await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
      );

      expect(find.text('Reintentar'), findsOneWidget);
      expect(key('receivables_table'), findsNothing);

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(key('receivables_row_7'), findsOneWidget);
    });

    testWidgets('a second page asks the server for the next skip', (
      tester,
    ) async {
      harness.repository.pageResult = defaultPage(
        items: [
          for (var i = 0; i < receivablesPageSize; i++)
            domainSummary(partyId: 100 + i, name: 'Cliente $i'),
        ],
        total: 120,
      );
      await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
        location: '/sales/receivables?page=2',
      );

      expect(harness.repository.listCalls.first.skip, receivablesPageSize);
    });
  });

  group('the filter drawer', () {
    testWidgets('a change returns to the first page and writes the address', (
      tester,
    ) async {
      harness.repository.pageResult = defaultPage(
        items: [
          for (var i = 0; i < receivablesPageSize; i++)
            domainSummary(partyId: 100 + i, name: 'Cliente $i'),
        ],
        total: 120,
      );
      final router = await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
        location: '/sales/receivables?page=2',
      );

      await tester.tap(key('receivables_filters_button'));
      await tester.pumpAndSettle();
      await tester.tap(key('receivables_overdue_only'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(path(router), '/sales/receivables?overdue=1');
      expect(harness.repository.listCalls.last.overdueOnly, isTrue);
      expect(harness.repository.listCalls.last.skip, 0);
    });

    testWidgets('the badge counts the active controls, sort included', (
      tester,
    ) async {
      await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
        location: '/sales/receivables?sort=oldest&overdue=1',
      );

      expect(tester.widget<Badge>(find.byType(Badge)).label, isNotNull);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('"Limpiar filtros" resets the sort and every facet', (
      tester,
    ) async {
      final router = await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
        location: '/sales/receivables?sort=oldest&overdue=1&party=7&page=2',
      );

      await tester.tap(key('receivables_filters_button'));
      await tester.pumpAndSettle();
      await tester.tap(key('filter_sheet_clear_all_button'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(path(router), '/sales/receivables');
    });
  });

  group('compact tier', () {
    testWidgets('keeps customer, owed, overdue and used, and drops the '
        'rest', (tester) async {
      await harness.pump(
        tester,
        who: ReceivablesHarness.user(rights: const {}, administrator: true),
        surface: const Size(400, 900),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Cliente'), findsOneWidget);
      expect(find.text('Adeudo'), findsWidgets);
      expect(find.text('Uso'), findsOneWidget);
      expect(find.text('Neto'), findsNothing);
      expect(find.text('Agente'), findsNothing);
      expect(find.text('Al corriente'), findsWidgets);
    });
  });

  testWidgets('the rows carry no icons or View and Edit actions', (
    tester,
  ) async {
    await harness.pump(
      tester,
      who: ReceivablesHarness.user(rights: const {}, administrator: true),
    );

    expect(find.byIcon(Icons.edit), findsNothing);
    expect(find.byIcon(Icons.visibility), findsNothing);
  });

  testWidgets('every aging bucket column is shown with the server figure', (
    tester,
  ) async {
    await harness.pump(
      tester,
      who: ReceivablesHarness.user(rights: const {}, administrator: true),
    );

    for (final id in ['current', 'b1', 'b2', 'b3', 'b4']) {
      expect(key('receivables_${id}_7'), findsOneWidget, reason: id);
    }
    expect(
      tester.widget<Text>(key('receivables_b1_7')).data,
      contains('30,000.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_b2_7')).data,
      contains('10,200.00'),
    );
  });

  test('an unrelated PartyAccountSummary type check keeps the import used', () {
    expect(domainSummary(), isA<PartyAccountSummary>());
  });
}
