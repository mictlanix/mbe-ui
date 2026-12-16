import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';

import '../../../unit/features/purchases/supplier_payment_fixtures.dart';
import 'supplier_payments_harness.dart';

const _location = '/purchases/supplier-payments/501';

/// Spec 082 US2, contracts/ui-contract.md "Screen" (T017).
void main() {
  late SupplierPaymentsHarness h;

  setUp(() {
    h = SupplierPaymentsHarness();
    h.serve(const []);
  });

  testWidgets('a payment with credit: the amounts, the facts and its live '
      'application', (tester) async {
    h.stubPayment(payment());

    await h.pump(tester, location: _location);

    expect(find.text('Pago a proveedor 501'), findsOneWidget);
    expect(key('supplier_payment_amount'), findsOneWidget);
    expect(
      tester.widget<Text>(key('supplier_payment_amount')).data,
      r'$1,000.00',
    );
    expect(
      tester.widget<Text>(key('supplier_payment_applied')).data,
      r'$400.00',
    );
    expect(
      tester.widget<Text>(key('supplier_payment_credit')).data,
      r'$600.00',
    );
    expect(find.text('Vigente'), findsOneWidget);
    expect(find.text('Ferretera del Norte'), findsOneWidget);
    expect(find.text('Transferencia electrónica de fondos'), findsOneWidget);
    expect(find.text('SPEI-889'), findsOneWidget);
    expect(find.text('Sucursal 2'), findsOneWidget);
    expect(
      tester.widget<RecordIdText>(key('supplier_payment_serial')).text,
      '17',
    );
    expect(key('supplier_payment_application_amount_9001'), findsOneWidget);
    expect(find.text('Revertida'), findsNothing);
    expect(key('supplier_payment_legacy_banner'), findsNothing);
    expect(key('supplier_payment_cancelled_banner'), findsNothing);
  });

  testWidgets('an active payment shows amount = applied + credit, to the '
      'cent (SC-002)', (tester) async {
    // Credit is 0 once a payment is cancelled or legacy, so the identity is
    // for an active, non-legacy payment.
    for (final p in [
      payment(),
      cashPayment(),
      payment(
        head: paymentSummary(applied: '1000.00', credit: '0.00'),
      ),
    ]) {
      final head = p.head;
      expect(head.amount, head.applied + head.credit, reason: '${head.id}');
    }
    h.stubPayment(payment());

    await h.pump(tester, location: _location);

    String shown(String k) => tester.widget<Text>(key(k)).data!;
    expect(shown('supplier_payment_amount'), r'$1,000.00');
    expect(shown('supplier_payment_applied'), r'$400.00');
    expect(shown('supplier_payment_credit'), r'$600.00');
  });

  testWidgets('a fully applied payment shows credit 0.00 and no apply', (
    tester,
  ) async {
    h.stubPayment(
      payment(
        head: paymentSummary(applied: '1000.00', credit: '0.00'),
      ),
    );

    await h.pump(tester, location: _location);

    expect(tester.widget<Text>(key('supplier_payment_credit')).data, r'$0.00');
    expect(key('sp_apply'), findsNothing);
  });

  testWidgets('a cancelled payment: the banner, the status, and every '
      'application marked reversed', (tester) async {
    h.stubPayment(cancelledPayment());

    await h.pump(tester, location: _location);

    expect(key('supplier_payment_cancelled_banner'), findsOneWidget);
    expect(find.text('Cancelado'), findsOneWidget);
    expect(find.text('Revertida'), findsOneWidget);
  });

  testWidgets('a legacy payment: the banner, and no serial or facility', (
    tester,
  ) async {
    final legacy = legacyPayment();
    h.stubPayment(legacy);

    await h.pump(tester, location: '/purchases/supplier-payments/12');

    expect(key('supplier_payment_legacy_banner'), findsOneWidget);
    expect(
      tester.widget<RecordIdText>(key('supplier_payment_serial')).text,
      '—',
    );
    expect(find.text('Sucursal 2'), findsNothing);
    expect(key('supplier_payment_applications_empty'), findsOneWidget);
  });

  testWidgets('a cash payment links to its session with Read on POS', (
    tester,
  ) async {
    h.stubPayment(cashPayment());

    final router = await h.pump(tester, location: _location);

    expect(find.text('Sesión 77'), findsOneWidget);
    await tester.tap(key('supplier_payment_cash_session'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/sales/cash-sessions/77');
  });

  testWidgets('without Read on POS the session is plain text', (tester) async {
    h.stubPayment(cashPayment());

    await h.pump(
      tester,
      location: _location,
      who: SupplierPaymentsHarness.user(posRead: false),
    );

    expect(find.text('Sesión 77'), findsOneWidget);
    expect(
      find.descendant(
        of: key('supplier_payment_cash_session'),
        matching: find.byType(TextButton),
      ),
      findsNothing,
    );
  });

  testWidgets('a non-cash payment shows a dash for the session', (
    tester,
  ) async {
    h.stubPayment(payment());

    await h.pump(tester, location: _location);

    expect(tester.widget<Text>(key('supplier_payment_cash_session')).data, '—');
  });

  testWidgets('an application links to its order', (tester) async {
    h.stubPayment(payment());

    final router = await h.pump(tester, location: _location);
    await tester.tap(key('purchase_order_link_11080'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/purchases/orders/11080');
  });

  testWidgets('the Order column and its link sit at the leading edge '
      '(#461)', (tester) async {
    h.stubPayment(payment());

    await h.pump(tester, location: _location);

    final number = find.descendant(
      of: key('purchase_order_link_11080'),
      matching: find.text('11080'),
    );
    expect(
      tester.getTopLeft(number).dx,
      closeTo(tester.getTopLeft(find.text('Orden')).dx, 0.5),
    );
  });

  testWidgets('without Read on orders the order is plain text', (tester) async {
    h.stubPayment(payment());

    await h.pump(
      tester,
      location: _location,
      who: SupplierPaymentsHarness.user(orderRights: 0),
    );

    expect(key('purchase_order_link_11080'), findsNothing);
    expect(find.text('11080'), findsOneWidget);
  });

  testWidgets('a read-only user sees no action area', (tester) async {
    h.stubPayment(payment());

    await h.pump(
      tester,
      location: _location,
      who: SupplierPaymentsHarness.user(paymentRights: 2),
    );

    expect(key('supplier_payment_actions'), findsNothing);
    expect(key('sp_apply'), findsNothing);
    expect(key('sp_cancel'), findsNothing);
  });

  testWidgets('the AppBar has no actions', (tester) async {
    h.stubPayment(payment());

    await h.pump(tester, location: _location);

    expect(tester.widget<AppBar>(find.byType(AppBar)).actions, isNull);
  });

  testWidgets('a missing payment says so and goes back to the list', (
    tester,
  ) async {
    when(() => h.payments.get(501)).thenThrow(const AppError.notFound());

    final router = await h.pump(tester, location: _location);

    expect(key('supplier_payment_not_found'), findsOneWidget);
    expect(find.text('No encontramos el pago.'), findsOneWidget);
    await tester.tap(key('supplier_payment_back_to_list'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/purchases/supplier-payments');
  });

  testWidgets('a load failure shows a retry that reloads', (tester) async {
    when(() => h.payments.get(501)).thenThrow(const AppError.server());

    await h.pump(tester, location: _location);
    expect(key('supplier_payment_load_failed'), findsOneWidget);

    h.stubPayment(payment());
    await tester.tap(key('supplier_payment_retry_button'));
    await tester.pumpAndSettle();

    expect(key('supplier_payment_amount'), findsOneWidget);
  });
}
