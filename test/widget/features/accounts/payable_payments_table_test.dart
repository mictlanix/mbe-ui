import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_payments_table.dart';

import '../../../unit/features/accounts/payables_fixtures.dart';
import 'payables_harness.dart';

void main() {
  late PayablesHarness harness;
  setUp(() => harness = PayablesHarness());

  const reader = {
    SystemObject.accountsPayable: 2,
    SystemObject.supplierPayment: 2,
  };

  testWidgets('lists number, date, method, currency, amount and what is left', (
    tester,
  ) async {
    await harness.pumpChild(
      tester,
      PayablePaymentsTable(
        payments: [
          domainSupplierPayment(),
          domainSupplierPayment(
            id: 198,
            amount: '9000.00',
            unapplied: '600.00',
          ),
        ],
      ),
      who: PayablesHarness.user(rights: reader),
    );

    expect(find.text('#212'), findsOneWidget);
    expect(find.text('#198'), findsOneWidget);
    expect(find.text('2027-02-01'), findsNWidgets(2));
    expect(find.text('MXN'), findsNWidgets(2));
    expect(
      tester.widget<Text>(key('payable_payment_amount_212')).data,
      contains('25,000.00'),
    );
    expect(
      tester.widget<Text>(key('payable_payment_unapplied_212')).data,
      contains('25,000.00'),
    );
    expect(
      tester.widget<Text>(key('payable_payment_unapplied_198')).data,
      contains('600.00'),
    );
  });

  testWidgets('the Payment column sits at the leading edge (#461)', (
    tester,
  ) async {
    await harness.pumpChild(
      tester,
      PayablePaymentsTable(payments: [domainSupplierPayment()]),
      who: PayablesHarness.user(rights: reader),
    );

    expect(
      tester.getTopLeft(find.text('#212')).dx,
      closeTo(tester.getTopLeft(find.text('Pago')).dx, 0.5),
    );
  });

  testWidgets('no payment with credit says so, with no table', (tester) async {
    await harness.pumpChild(
      tester,
      const PayablePaymentsTable(payments: []),
      who: PayablesHarness.user(rights: reader),
    );

    expect(find.text('Sin pagos con saldo a favor.'), findsOneWidget);
    expect(key('payable_payments_table'), findsNothing);
  });

  GoRouter routerWith() => GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: PayablePaymentsTable(payments: [domainSupplierPayment()]),
        ),
      ),
      GoRoute(
        path: '/purchases/supplier-payments/:id',
        builder: (_, s) => Text('payment ${s.pathParameters['id']}'),
      ),
    ],
  );

  testWidgets('a reader of Supplier Payments opens the payment', (
    tester,
  ) async {
    final router = routerWith();
    await harness.pumpRouter(
      tester,
      router,
      who: PayablesHarness.user(rights: reader),
    );

    await tester.tap(find.text('#212'));
    await tester.pumpAndSettle();

    expect(currentRouteUri(router).path, '/purchases/supplier-payments/212');
  });

  testWidgets('without Read on Supplier Payments the row is not a link', (
    tester,
  ) async {
    final router = routerWith();
    await harness.pumpRouter(tester, router, who: PayablesHarness.user());

    await tester.tap(find.text('#212'));
    await tester.pumpAndSettle();

    expect(currentRouteUri(router).path, '/');
  });
}
