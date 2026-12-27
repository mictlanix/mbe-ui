import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivable_account_screen.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';

import 'receivables_harness.dart';

/// Cliente 360's entry points on Cuentas por cobrar and the account (spec 088
/// US3, T024), and the drill cells' zero and alignment rules (US2).
void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  // Wide enough for every column in the test font.
  const wide = Size(2400, 1000);

  // AccountsReceivable (18) read: the receivables family opens Cliente 360.
  final reader = ReceivablesHarness.user(
    rights: const {SystemObject.accountsReceivable: 2},
  );

  // CustomerPayments (6) alone: no sales or receivables family.
  final paymentsOnly = ReceivablesHarness.user(
    rights: const {SystemObject.customerPayments: 6},
  );

  // 7 and 18 read: the drill-down's rights.
  final drill = ReceivablesHarness.user(
    rights: const {
      SystemObject.accountsReceivable: 2,
      SystemObject.salesOrders: 2,
    },
  );

  Widget standIn(String label, String key) =>
      Scaffold(body: Text(label, key: Key(key)));

  /// The summary at [receivablesPath], or the account of customer 7 with
  /// [account], and stand-ins for the routes a tap can open.
  Future<GoRouter> pump(
    WidgetTester tester, {
    required User who,
    bool account = false,
    Size surface = wide,
  }) async {
    final router = GoRouter(
      initialLocation: account ? receivableAccountPath(7) : receivablesPath,
      routes: [
        GoRoute(
          path: receivablesPath,
          builder: (_, s) => Scaffold(
            body: ReceivablesSummaryScreen(query: ListQuery.fromUri(s.uri)),
          ),
        ),
        GoRoute(
          path: '$receivablesPath/:customerId',
          builder: (_, s) => account
              ? ReceivableAccountScreen(
                  customerId: int.tryParse(s.pathParameters['customerId']!),
                )
              : standIn('account', 'account_stand_in'),
        ),
        GoRoute(
          path: '$analyticsCustomersPath/:id',
          builder: (_, s) =>
              standIn('360 ${s.pathParameters['id']}', 'customer360_stand_in'),
        ),
        GoRoute(
          path: analyticsDetailPath,
          builder: (_, _) => standIn('detail', 'detail_stand_in'),
        ),
      ],
    );
    await harness.pumpRouter(tester, router, who: who, surface: surface);
    return router;
  }

  String uri(GoRouter router) => currentRouteUri(router).toString();

  group('summary 360 icon', () {
    testWidgets('a reader of 18 gets the icon; it opens the '
        'customer\'s Cliente 360, not the account', (tester) async {
      final router = await pump(tester, who: reader);

      expect(key('receivables_360_7'), findsOneWidget);
      expect(key('receivables_360_8'), findsOneWidget);
      expect(
        tester.widget<IconButton>(key('receivables_360_7')).tooltip,
        'Cliente 360',
      );

      await tester.tap(key('receivables_360_8'));
      await tester.pumpAndSettle();

      expect(key('customer360_stand_in'), findsOneWidget);
      expect(key('account_stand_in'), findsNothing);
      expect(uri(router), customer360Path(8));
    });

    testWidgets('sits right after the name, in view at 1280 px (#565)', (
      tester,
    ) async {
      await pump(tester, who: reader, surface: const Size(1280, 800));

      final name = tester.getRect(key('receivables_row_7'));
      final icon = tester.getRect(key('receivables_360_7'));
      final owed = tester.getRect(key('receivables_owed_7'));
      expect(icon.left, moreOrLessEquals(name.right, epsilon: 1));
      expect(icon.right, lessThan(owed.left));
      // The icon doesn't squeeze the name down to a few letters.
      expect(name.width, greaterThan(150));
      expect(key('receivables_360_7').hitTestable(), findsOneWidget);

      // The rest of the row still opens the account.
      await tester.tap(key('receivables_row_7'));
      await tester.pumpAndSettle();
      expect(key('account_stand_in'), findsOneWidget);
    });

    testWidgets('absent without the sales or receivables family', (
      tester,
    ) async {
      await pump(tester, who: paymentsOnly);

      expect(key('receivables_row_7'), findsOneWidget);
      expect(key('receivables_360_7'), findsNothing);
    });
  });

  group('drill cells', () {
    testWidgets('a zero figure stays plain text', (tester) async {
      await pump(tester, who: drill);

      // Customer 8 owes nothing overdue; nobody has 61–90 or 90+.
      expect(key('receivables_cell_overdue_7'), findsOneWidget);
      expect(key('receivables_cell_overdue_8'), findsNothing);
      expect(key('receivables_overdue_8'), findsOneWidget);
      expect(key('receivables_cell_61_90_7'), findsNothing);
      expect(key('receivables_cell_90_plus_7'), findsNothing);
      expect(key('receivables_b3_7'), findsOneWidget);
      expect(key('receivables_cell_31_60_7'), findsOneWidget);
    });

    testWidgets('a linked figure ends where a plain one does', (tester) async {
      await pump(tester, who: drill);

      // Same column: 7's overdue is a link, 8's (zero) is plain text.
      final link = tester.getRect(key('receivables_overdue_7'));
      final plain = tester.getRect(key('receivables_overdue_8'));
      expect(link.right, moreOrLessEquals(plain.right, epsilon: 0.5));
    });
  });

  group('account Cliente 360', () {
    testWidgets('a reader of 18 gets the button in the actions; it opens '
        'Cliente 360', (tester) async {
      final router = await pump(tester, who: reader, account: true);

      expect(
        find.descendant(
          of: key('receivable_account_actions'),
          matching: key('receivable_account_360'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: key('receivable_account_360'),
        ),
        findsNothing,
      );

      await tester.tap(key('receivable_account_360'));
      await tester.pumpAndSettle();

      expect(key('customer360_stand_in'), findsOneWidget);
      expect(uri(router), customer360Path(7));
    });

    testWidgets('absent without the sales or receivables family', (
      tester,
    ) async {
      await pump(tester, who: paymentsOnly, account: true);

      expect(key('receivable_statement_view'), findsOneWidget);
      expect(key('receivable_account_360'), findsNothing);
    });
  });
}
