import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_screen.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/receivables_detail_link.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';

import '../../../unit/features/accounts/fake_receivables_repository.dart';
import 'receivables_harness.dart';

/// Cuentas por cobrar's drill-down taps and Exportar… (spec 088 US2, T020).
void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  const wide = Size(1800, 1000);
  final today = ReceivablesHarness.today;

  // SalesOrders (7) and AccountsReceivable (18) read: the drill-down's rights.
  final drill = ReceivablesHarness.user(
    rights: const {
      SystemObject.accountsReceivable: 2,
      SystemObject.salesOrders: 2,
    },
  );

  /// The summary at [location], the account stand-in, and a detail
  /// stand-in so a push lands.
  Future<GoRouter> pump(
    WidgetTester tester, {
    required String location,
    User? who,
  }) async {
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: receivablesPath,
          builder: (_, s) => Scaffold(
            body: ReceivablesSummaryScreen(query: ListQuery.fromUri(s.uri)),
          ),
        ),
        GoRoute(
          path: '$receivablesPath/:id',
          builder: (_, s) => Scaffold(
            body: Text(
              'account ${s.pathParameters['id']}',
              key: const Key('account_stand_in'),
            ),
          ),
        ),
        GoRoute(
          path: analyticsDetailPath,
          builder: (_, _) =>
              const Scaffold(body: Text('detail', key: Key('detail_stand_in'))),
        ),
      ],
    );
    await harness.pumpRouter(tester, router, who: who ?? drill, surface: wide);
    return router;
  }

  String uri(GoRouter router) => currentRouteUri(router).toString();

  testWidgets('a range cell opens the customer\'s range with the branch', (
    tester,
  ) async {
    final router = await pump(
      tester,
      location: '$receivablesPath?facility=51&agent=9',
    );

    await tester.tap(key('receivables_cell_31_60_7'));
    await tester.pumpAndSettle();

    expect(key('detail_stand_in'), findsOneWidget);
    expect(
      uri(router),
      receivablesDetailLocation(
        asOf: today,
        customerId: 7,
        range: AgingBucket.b31_60,
        facilityId: 51,
      ),
    );
  });

  testWidgets('Saldo al (mbe-api#388): the list is asked at the day, the '
      'server\'s month-end is named and the cells open at it', (tester) async {
    harness.repository.pageResult = harness.repository.pageResult.copyWith(
      asOf: DateTime(2026, 11, 30),
    );
    final router = await pump(
      tester,
      location: '$receivablesPath?as-of=2026-12-05',
    );

    expect(harness.repository.listCalls.last.asOf, DateTime(2026, 12, 5));
    expect(
      find.text('Saldos al 2026-11-30 de todas las sucursales'),
      findsOneWidget,
    );
    await tester.tap(key('receivables_cell_current_7'));
    await tester.pumpAndSettle();
    expect(
      uri(router),
      receivablesDetailLocation(
        asOf: DateTime(2026, 11, 30),
        customerId: 7,
        range: AgingBucket.current,
      ),
    );
  });

  testWidgets('a past day and one branch read as one sentence (#565)', (
    tester,
  ) async {
    harness.repository.pageResult = defaultPage(
      allFacilities: false,
      facilityId: 51,
    ).copyWith(asOf: DateTime(2026, 11, 30));
    await pump(tester, location: '$receivablesPath?as-of=2026-12-05');
    expect(
      find.descendant(
        of: key('receivables_scope'),
        matching: find.textContaining('Saldos al 2026-11-30 de la sucursal '),
      ),
      findsOneWidget,
    );
  });

  testWidgets('today reads "a hoy"', (tester) async {
    await pump(tester, location: receivablesPath);
    expect(harness.repository.listCalls.last.asOf, isNull);
    expect(
      find.text('Saldos actuales de todas las sucursales'),
      findsOneWidget,
    );
  });

  testWidgets('Al corriente and Vencido cells are links too', (tester) async {
    final router = await pump(tester, location: receivablesPath);

    await tester.tap(key('receivables_cell_current_7'));
    await tester.pumpAndSettle();
    expect(
      uri(router),
      receivablesDetailLocation(
        asOf: today,
        customerId: 7,
        range: AgingBucket.current,
      ),
    );

    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(key('receivables_cell_overdue_7'));
    await tester.pumpAndSettle();
    expect(
      uri(router),
      receivablesDetailLocation(asOf: today, customerId: 7, overdue: true),
    );
  });

  testWidgets('the Vencido tile uses the flag with the branch and agent, no '
      'customer', (tester) async {
    final router = await pump(
      tester,
      location: '$receivablesPath?facility=51&agent=9',
    );

    await tester.tap(key('receivables_totals_overdue'));
    await tester.pumpAndSettle();

    expect(
      uri(router),
      receivablesDetailLocation(
        asOf: today,
        overdue: true,
        facilityId: 51,
        salesAgentId: 9,
      ),
    );
  });

  testWidgets('the Al corriente tile opens aging_bucket=current', (
    tester,
  ) async {
    final router = await pump(tester, location: '$receivablesPath?agent=9');

    await tester.tap(key('receivables_totals_current'));
    await tester.pumpAndSettle();

    expect(
      uri(router),
      receivablesDetailLocation(
        asOf: today,
        range: AgingBucket.current,
        salesAgentId: 9,
      ),
    );
  });

  testWidgets('with 18 and no 7 nothing is a link, no tile taps and no '
      'Exportar…', (tester) async {
    final router = await pump(
      tester,
      location: receivablesPath,
      who: ReceivablesHarness.user(),
    );

    expect(find.byKey(const Key('receivables_cell_31_60_7')), findsNothing);
    expect(find.byKey(const Key('receivables_cell_current_7')), findsNothing);
    expect(find.byKey(const Key('receivables_cell_overdue_7')), findsNothing);
    expect(key('receivables_b2_7'), findsOneWidget);
    expect(key('receivables_export'), findsNothing);

    await tester.tap(key('receivables_totals_overdue'));
    await tester.pumpAndSettle();
    expect(uri(router), receivablesPath);
    expect(harness.analyticsDetail.detailCalls, isEmpty);
  });

  testWidgets('Exportar… opens the dialog with the receivables source of '
      'the filter', (tester) async {
    await pump(
      tester,
      location: '$receivablesPath?facility=51&agent=9&party=7&overdue=1',
    );

    await tester.tap(key('receivables_export'));
    await tester.pumpAndSettle();

    final dialog = tester.widget<AnalyticsExportDialog>(
      find.byType(AnalyticsExportDialog),
    );
    expect(
      dialog.source,
      DetailExportSource(
        receivablesDetailQuery(
          asOf: today,
          customerId: 7,
          overdue: true,
          facilityId: 51,
          salesAgentId: 9,
        ),
      ),
    );
    expect(
      dialog.total,
      harness.analyticsDetail.receivablesDetailResult.page.total,
    );
  });

  testWidgets('the row tap still opens the account', (tester) async {
    await pump(tester, location: receivablesPath);

    await tester.tap(key('receivables_row_7'));
    await tester.pumpAndSettle();

    expect(key('account_stand_in'), findsOneWidget);
  });
}
