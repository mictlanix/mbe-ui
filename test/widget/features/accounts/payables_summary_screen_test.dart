import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_filter_sheet.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_summary_controller.dart';

import '../../../unit/features/accounts/payables_fixtures.dart';
import 'payables_harness.dart';

void main() {
  late PayablesHarness harness;
  setUp(() => harness = PayablesHarness());

  // A pushed route leaves the base configuration's URI, so read the top one.
  String path(GoRouter router) => currentRouteUri(router).toString();

  group('populated', () {
    testWidgets('a seven-digit amount is never cut at desktop width (#460)', (
      tester,
    ) async {
      harness.repository.pageResult = defaultPayablesPage(
        items: [
          domainSupplierSummary(
            name: 'DEACERO, S.A. DE C.V. y una razón social larga',
            owed: '1315024.33',
            net: '1314949.20',
          ),
        ],
      );
      await harness.pump(tester, surface: const Size(1280, 900));

      for (final k in ['payables_owed_318', 'payables_net_318']) {
        final text = tester.widget<Text>(key(k)).data!;
        final painter = TextPainter(
          text: TextSpan(
            text: text,
            style: DefaultTextStyle.of(tester.element(key(k))).style,
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        // The cell gives the amount at least the room it needs on one line.
        expect(
          tester.getSize(key(k)).width,
          greaterThanOrEqualTo(painter.width),
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows the cutoff, the totals, the rows and the utilization '
        'of each, and no scope banner', (tester) async {
      await harness.pump(tester);

      expect(key('payables_cutoff'), findsOneWidget);
      expect(find.text('Saldos desde el 2027-01-04.'), findsOneWidget);
      expect(key('receivables_scope'), findsNothing);
      expect(find.text('Todas las sucursales'), findsNothing);
      expect(key('receivables_totals'), findsOneWidget);
      expect(
        tester.widget<Text>(key('receivables_totals_owed')).data,
        contains('824,450.00'),
      );

      expect(key('payables_row_318'), findsOneWidget);
      expect(find.text('Aceros del Bajío'), findsOneWidget);
      expect(find.text('Pinturas Norte'), findsOneWidget);
      expect(
        tester.widget<Text>(key('payables_owed_318')).data,
        contains('640,000.00'),
      );
      expect(
        tester.widget<Text>(key('payables_overdue_318')).data,
        contains('220,000.00'),
      );
      expect(
        tester.widget<Text>(key('payables_net_318')).data,
        contains('615,000.00'),
      );
      expect(
        tester.widget<Text>(key('payables_b1_318')).data,
        contains('220,000.00'),
      );
    });

    testWidgets('the band and the totals share the filter button\'s and the '
        'table\'s edges (#446)', (tester) async {
      await harness.pump(tester, appTheme: true);

      // The table's surface: the Card's material, inside its margin.
      final surface = tester.getRect(
        find
            .descendant(
              of: find.descendant(
                of: key('payables_table'),
                matching: find.byType(Card),
              ),
              matching: find.byType(Material),
            )
            .first,
      );
      final filter = tester.getRect(find.byType(PayablesFiltersButton));
      final banner = tester.getRect(key('payables_cutoff'));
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

    testWidgets('a supplier over its limit is marked, and one with no limit '
        'reads "Sin límite"', (tester) async {
      await harness.pump(tester);

      // Over the limit: ⚠ and the percent as the formatter renders it.
      expect(find.text('128.00 %'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      // No limit.
      expect(find.text('Sin límite'), findsOneWidget);
    });

    testWidgets('the table has the supplier column and no agent column', (
      tester,
    ) async {
      await harness.pump(tester);

      expect(find.text('Proveedor'), findsOneWidget);
      expect(find.text('Agente'), findsNothing);
      expect(find.text('Cliente'), findsNothing);
    });

    testWidgets('the request never carries a facility or an agent, even if '
        'the address names them', (tester) async {
      await harness.pump(
        tester,
        location: '/purchases/payables?agent=3&facility=51&party=318',
      );

      final call = harness.repository.listCalls.single;
      expect(call.partyId, 318);
      // The recorded call has no facility or agent field at all.
      expect(call.sort.name, 'owed');
    });

    testWidgets('a row tap opens the supplier account', (tester) async {
      final router = await harness.pump(tester);

      await tester.tap(key('payables_row_318'));
      await tester.pumpAndSettle();

      expect(path(router), '/purchases/payables/318');
      expect(key('account_stand_in'), findsOneWidget);
    });

    testWidgets('a negative net shows as negative', (tester) async {
      harness.repository.pageResult = defaultPayablesPage(
        items: [
          domainSupplierSummary(
            owed: '0.00',
            overdue: '0.00',
            credit: '25000.00',
            net: '-25000.00',
          ),
        ],
      );
      await harness.pump(tester);

      final net = tester.widget<Text>(key('payables_net_318')).data!;
      expect(net, startsWith('-'));
      expect(net, contains('25,000.00'));
    });
  });

  group('cutoff and empty states', () {
    testWidgets('before go-live the band says so, and there are no totals, '
        'no table and no empty-list text', (tester) async {
      harness.repository.pageResult = defaultPayablesPage(
        items: const [],
        noCutoff: true,
      );
      await harness.pump(tester);

      expect(key('payables_cutoff'), findsOneWidget);
      expect(
        find.text(
          'Los saldos con proveedores comienzan con la puesta en marcha. '
          'Aún no hay saldos.',
        ),
        findsOneWidget,
      );
      expect(key('receivables_totals'), findsNothing);
      expect(key('payables_table'), findsNothing);
      expect(find.text('No hay cuentas por pagar.'), findsNothing);
    });

    testWidgets('the filter drawer still opens before go-live', (tester) async {
      harness.repository.pageResult = defaultPayablesPage(
        items: const [],
        noCutoff: true,
      );
      await harness.pump(tester);

      await tester.tap(key('payables_filters_button'));
      await tester.pumpAndSettle();

      expect(key('payables_overdue_only'), findsOneWidget);
    });

    testWidgets('a cutoff and nobody owed: the band and the empty message, '
        'no totals', (tester) async {
      harness.repository.pageResult = defaultPayablesPage(
        items: const [],
        total: 0,
      );
      await harness.pump(tester);

      expect(find.text('Saldos desde el 2027-01-04.'), findsOneWidget);
      expect(find.text('No hay cuentas por pagar.'), findsOneWidget);
      expect(key('receivables_totals'), findsNothing);
      expect(key('payables_table'), findsNothing);
    });

    testWidgets('filtered to nothing: the cutoff band stays, with the '
        'filtered-empty state cleared in one tap', (tester) async {
      harness.repository.listHandler = (call) async => call.overdueOnly
          ? defaultPayablesPage(items: const [], total: 0)
          : defaultPayablesPage();
      final router = await harness.pump(
        tester,
        location: '/purchases/payables?overdue=1',
      );

      expect(find.text('Saldos desde el 2027-01-04.'), findsOneWidget);
      expect(find.text('Limpiar filtros'), findsOneWidget);
      expect(key('receivables_totals'), findsNothing);

      await tester.tap(find.text('Limpiar filtros'));
      await tester.pumpAndSettle();

      expect(path(router), '/purchases/payables');
      expect(key('payables_row_318'), findsOneWidget);
    });

    testWidgets('an error offers Reintentar, and a retry loads the page', (
      tester,
    ) async {
      var calls = 0;
      harness.repository.listHandler = (_) async {
        calls++;
        if (calls == 1) throw const AppError.network();
        return defaultPayablesPage();
      };
      await harness.pump(tester);

      expect(find.text('Reintentar'), findsOneWidget);
      expect(key('payables_table'), findsNothing);

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(key('payables_row_318'), findsOneWidget);
    });
  });

  group('paging, sort and filters', () {
    testWidgets('a second page asks the server for the next skip', (
      tester,
    ) async {
      harness.repository.pageResult = defaultPayablesPage(
        items: [
          for (var i = 0; i < payablesPageSize; i++)
            domainSupplierSummary(partyId: 100 + i, name: 'Proveedor $i'),
        ],
        total: 120,
      );
      await harness.pump(tester, location: '/purchases/payables?page=2');

      expect(harness.repository.listCalls.first.skip, payablesPageSize);
    });

    testWidgets('a change returns to the first page and writes the address', (
      tester,
    ) async {
      harness.repository.pageResult = defaultPayablesPage(
        items: [
          for (var i = 0; i < payablesPageSize; i++)
            domainSupplierSummary(partyId: 100 + i, name: 'Proveedor $i'),
        ],
        total: 120,
      );
      final router = await harness.pump(
        tester,
        location: '/purchases/payables?page=2',
      );

      await tester.tap(key('payables_filters_button'));
      await tester.pumpAndSettle();
      await tester.tap(key('payables_overdue_only'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(path(router), '/purchases/payables?overdue=1');
      expect(harness.repository.listCalls.last.overdueOnly, isTrue);
      expect(harness.repository.listCalls.last.skip, 0);
    });

    testWidgets('the badge counts the active controls, sort included, and '
        'never a stray agent or facility', (tester) async {
      await harness.pump(
        tester,
        location:
            '/purchases/payables?sort=oldest&overdue=1&agent=3&facility=51',
      );

      expect(tester.widget<Badge>(find.byType(Badge)).label, isNotNull);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('a stray agent and facility are dropped from the next '
        'address the drawer writes', (tester) async {
      final router = await harness.pump(
        tester,
        location: '/purchases/payables?agent=3&facility=51',
      );

      await tester.tap(key('payables_filters_button'));
      await tester.pumpAndSettle();
      await tester.tap(key('payables_overdue_only'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(path(router), '/purchases/payables?overdue=1');
    });

    testWidgets('"Limpiar filtros" resets the sort and the supplier', (
      tester,
    ) async {
      final router = await harness.pump(
        tester,
        location: '/purchases/payables?sort=oldest&overdue=1&party=318&page=2',
      );

      await tester.tap(key('payables_filters_button'));
      await tester.pumpAndSettle();
      await tester.tap(key('filter_sheet_clear_all_button'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(path(router), '/purchases/payables');
    });
  });

  group('compact tier', () {
    testWidgets('keeps supplier, owed, overdue and used, and drops the '
        'rest', (tester) async {
      await harness.pump(tester, surface: const Size(400, 900));

      expect(tester.takeException(), isNull);
      expect(find.text('Proveedor'), findsOneWidget);
      expect(find.text('Adeudo'), findsWidgets);
      expect(find.text('Uso'), findsOneWidget);
      expect(find.text('Neto'), findsNothing);
    });
  });

  testWidgets('the rows carry no icons or View and Edit actions', (
    tester,
  ) async {
    await harness.pump(tester);

    expect(find.byIcon(Icons.edit), findsNothing);
    expect(find.byIcon(Icons.visibility), findsNothing);
  });

  testWidgets('every aging bucket column is shown with the server figure', (
    tester,
  ) async {
    await harness.pump(tester);

    for (final id in ['current', 'b1', 'b2', 'b3', 'b4']) {
      expect(key('payables_${id}_318'), findsOneWidget, reason: id);
    }
    expect(
      tester.widget<Text>(key('payables_current_318')).data,
      contains('420,000.00'),
    );
  });
}
