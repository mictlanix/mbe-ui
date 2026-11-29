import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/supplier_payment_repository.dart';

import '../../../unit/features/purchases/supplier_payment_fixtures.dart';
import 'purchases_harness.dart' show aRefusal;
import 'supplier_payments_harness.dart';

const _location = '/purchases/supplier-payments/501';

/// Spec 082 US3, FR-012, research R9 (T025, T026).
void main() {
  late SupplierPaymentsHarness h;
  late List<List<ApplicationRequest>> applies;

  setUpAll(() {
    registerFallbackValue(<ApplicationRequest>[]);
  });

  void stubApply({Object? error, SupplierPayment? answer}) {
    when(() => h.payments.apply(501, any())).thenAnswer((i) async {
      applies.add(i.positionalArguments[1] as List<ApplicationRequest>);
      if (error != null) throw error;
      return answer ??
          payment(
            head: paymentSummary(applied: '1000.00', credit: '0.00'),
            applications: [
              application(),
              application(id: 9002, orderId: 11081, amount: '600.00'),
            ],
          );
    });
  }

  setUp(() {
    h = SupplierPaymentsHarness();
    applies = [];
    h.serve(const []);
    h.stubPayment(payment());
    h.serveBalance(supplierBalance());
    stubApply();
  });

  Future<void> open(WidgetTester tester, {int paymentRights = 15}) async {
    await h.pump(
      tester,
      location: _location,
      who: SupplierPaymentsHarness.user(paymentRights: paymentRights),
    );
  }

  Future<void> openDialog(WidgetTester tester) async {
    await open(tester);
    await tester.tap(key('sp_apply'));
    await tester.pumpAndSettle();
  }

  Finder rowField(int orderId) => find.descendant(
    of: key('sp_apply_order_amount_$orderId'),
    matching: find.byType(TextField),
  );

  testWidgets('shows the available credit and the supplier open orders', (
    tester,
  ) async {
    await openDialog(tester);

    expect(key('apply_supplier_payment_dialog'), findsOneWidget);
    expect(
      tester.widget<Text>(key('sp_apply_available')).data,
      r'Crédito disponible: $600.00',
    );
    expect(key('sp_apply_order_amount_11080'), findsOneWidget);
    expect(key('sp_apply_order_amount_11081'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(key('sp_apply_submit')).onPressed,
      isNull,
      reason: 'nothing to apply yet',
    );
  });

  testWidgets('fills oldest first up to the credit and applies in one '
      'request, then the detail shows the answer', (tester) async {
    await openDialog(tester);

    await tester.tap(key('sp_apply_orders_fill'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(key('sp_apply_orders_footer')).data,
      r'Aplicado $600.00 · Queda como crédito $0.00',
    );
    await tester.tap(key('sp_apply_submit'));
    await tester.pumpAndSettle();

    expect(applies.single, [(orderId: 11080, amount: Decimal.parse('600'))]);
    expect(key('apply_supplier_payment_dialog'), findsNothing);
    expect(find.text('Pago aplicado a 1 orden.'), findsOneWidget);
    // The detail took the answer: credit 0 and no Aplicar.
    expect(tester.widget<Text>(key('supplier_payment_credit')).data, r'$0.00');
    expect(key('sp_apply'), findsNothing);
    verify(() => h.payments.get(501)).called(1);
  });

  testWidgets('applying to two orders says so', (tester) async {
    await openDialog(tester);

    await tester.enterText(rowField(11080), '300');
    await tester.enterText(rowField(11081), '300');
    await tester.pumpAndSettle();
    await tester.tap(key('sp_apply_submit'));
    await tester.pumpAndSettle();

    expect(applies.single, hasLength(2));
    expect(find.text('Pago aplicado a 2 órdenes.'), findsOneWidget);
  });

  testWidgets('a total above the credit blocks Aplicar', (tester) async {
    await openDialog(tester);

    await tester.enterText(rowField(11080), '600.01');
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(key('sp_apply_orders_footer')).data,
      'Lo aplicado supera el crédito disponible.',
    );
    expect(
      tester.widget<FilledButton>(key('sp_apply_submit')).onPressed,
      isNull,
    );
  });

  testWidgets('a supplier with no open order says so and offers nothing', (
    tester,
  ) async {
    h.serveBalance(supplierBalance(orders: const []));

    await openDialog(tester);

    expect(key('sp_apply_no_orders'), findsOneWidget);
    expect(key('sp_apply_orders_block'), findsNothing);
  });

  testWidgets('with no cutoff, nothing can be applied', (tester) async {
    h.serveBalance(supplierBalance(withCutoff: false));

    await openDialog(tester);

    expect(key('sp_apply_cutoff_banner'), findsOneWidget);
    expect(key('sp_apply_orders_block'), findsNothing);
  });

  testWidgets('a refusal keeps the dialog open and says why in Spanish', (
    tester,
  ) async {
    stubApply(
      error: aRefusal(
        api.ErrorCode.supplierPaymentPeriodAmountsExceedCredit,
        'supplier_payment.amounts_exceed_credit',
      ),
    );
    await openDialog(tester);
    await tester.enterText(rowField(11080), '100');
    await tester.pumpAndSettle();

    await tester.tap(key('sp_apply_submit'));
    await tester.pumpAndSettle();

    expect(key('apply_supplier_payment_dialog'), findsOneWidget);
    expect(
      find.textContaining('supera el crédito disponible del pago'),
      findsOneWidget,
    );
    expect(find.text('SERVER TEXT'), findsNothing);
    expect(tester.widget<TextField>(rowField(11080)).controller!.text, '100');
  });

  group('the Aplicar button on the detail', () {
    testWidgets('is absent without Update on 21', (tester) async {
      await open(tester, paymentRights: 11);

      expect(key('sp_apply'), findsNothing);
    });

    for (final (name, p) in [
      (
        'with no credit',
        payment(
          head: paymentSummary(applied: '1000.00', credit: '0.00'),
        ),
      ),
      ('cancelled', cancelledPayment()),
      ('legacy', legacyPayment()),
    ]) {
      testWidgets('is absent for a payment $name', (tester) async {
        h.stubPayment(p);

        await h.pump(tester, location: '/purchases/supplier-payments/${p.id}');

        expect(key('sp_apply'), findsNothing);
      });
    }

    testWidgets('is offered on a live payment with credit', (tester) async {
      await open(tester);

      expect(key('sp_apply'), findsOneWidget);
      expect(find.text('Aplicar'), findsOneWidget);
    });
  });
}
