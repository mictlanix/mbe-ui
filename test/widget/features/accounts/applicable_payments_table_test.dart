import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/applicable_payments_table.dart';

import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  const reader = {
    SystemObject.accountsReceivable: 2,
    SystemObject.customerPayments: 2,
  };
  const noPayments = {SystemObject.accountsReceivable: 2};

  testWidgets('lists number, date, method, currency, amount and what is left', (
    tester,
  ) async {
    await harness.pumpChild(
      tester,
      ApplicablePaymentsTable(
        payments: [
          domainPayment(),
          domainPayment(id: 4398, amount: '600.00', unapplied: '600.00'),
        ],
      ),
      who: ReceivablesHarness.user(rights: reader),
    );

    expect(find.text('#4410'), findsOneWidget);
    expect(find.text('#4398'), findsOneWidget);
    expect(find.text('2026-11-25'), findsNWidgets(2));
    expect(find.text('MXN'), findsNWidgets(2));
    expect(
      tester.widget<Text>(key('receivable_payment_amount_4410')).data,
      contains('5,000.00'),
    );
    expect(
      tester.widget<Text>(key('receivable_payment_unapplied_4410')).data,
      contains('1,500.00'),
    );
    expect(
      tester.widget<Text>(key('receivable_payment_unapplied_4398')).data,
      contains('600.00'),
    );
  });

  testWidgets('the Payment column sits at the leading edge (#461)', (
    tester,
  ) async {
    await harness.pumpChild(
      tester,
      ApplicablePaymentsTable(payments: [domainPayment()]),
      who: ReceivablesHarness.user(rights: reader),
    );

    expect(
      tester.getTopLeft(find.text('#4410')).dx,
      closeTo(tester.getTopLeft(find.text('Pago')).dx, 0.5),
    );
  });

  testWidgets('an unknown method shows its raw code, a missing one "—"', (
    tester,
  ) async {
    await harness.pumpChild(
      tester,
      ApplicablePaymentsTable(
        payments: [
          domainPayment(methodCode: 777),
          domainPayment(id: 4399, methodCode: null),
        ],
      ),
      who: ReceivablesHarness.user(rights: reader),
    );

    expect(find.text('777'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('a dollar payment shows its own currency', (tester) async {
    await harness.pumpChild(
      tester,
      ApplicablePaymentsTable(
        payments: [domainPayment(currency: domainPayment().currency)],
      ),
      who: ReceivablesHarness.user(rights: reader),
    );

    expect(find.text('MXN'), findsOneWidget);
  });

  testWidgets('nothing to apply says so, with no table', (tester) async {
    await harness.pumpChild(
      tester,
      const ApplicablePaymentsTable(payments: []),
      who: ReceivablesHarness.user(rights: reader),
    );

    expect(find.text('Sin pagos por aplicar.'), findsOneWidget);
    expect(key('receivable_payments_table'), findsNothing);
  });

  testWidgets('a reader of Customer Payments opens the payment', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: ApplicablePaymentsTable(payments: [domainPayment()]),
          ),
        ),
        GoRoute(
          path: '/sales/payments/:id',
          builder: (_, s) => Text('payment ${s.pathParameters['id']}'),
        ),
      ],
    );
    await harness.pumpRouter(
      tester,
      router,
      who: ReceivablesHarness.user(rights: reader),
    );

    await tester.tap(find.text('#4410'));
    await tester.pumpAndSettle();

    expect(currentRouteUri(router).path, '/sales/payments/4410');
  });

  testWidgets('without Read on Customer Payments the row is not a link', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: ApplicablePaymentsTable(payments: [domainPayment()]),
          ),
        ),
        GoRoute(
          path: '/sales/payments/:id',
          builder: (_, s) => Text('payment ${s.pathParameters['id']}'),
        ),
      ],
    );
    await harness.pumpRouter(
      tester,
      router,
      who: ReceivablesHarness.user(rights: noPayments),
    );

    await tester.tap(find.text('#4410'));
    await tester.pumpAndSettle();

    expect(currentRouteUri(router).path, '/');
  });
}
