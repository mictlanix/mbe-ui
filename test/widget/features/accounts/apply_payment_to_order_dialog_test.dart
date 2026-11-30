import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/apply_payment_to_order_dialog.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_actions.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_editor_controller.dart';

import '../../../unit/features/accounts/fake_payment_editor.dart';
import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

void main() {
  late ReceivablesHarness harness;
  late List<ApplyCall> calls;
  ApplyToOrderResult? result;
  var closed = false;

  setUp(() {
    harness = ReceivablesHarness();
    calls = [];
    result = null;
    closed = false;
  });

  final payments = [
    domainPayment(),
    domainPayment(id: 4398, amount: '600.00', unapplied: '600.00'),
    domainPayment(id: 4400, currency: Currency.usd, unapplied: '900.00'),
    domainPayment(id: 4401, unapplied: '0.01'),
  ];

  Future<void> open(
    WidgetTester tester, {
    OpenDocument? order,
    List<ApplicablePayment>? withPayments,
    AppError? refusal,
    Completer<void>? gate,
  }) async {
    await harness.pumpChild(
      tester,
      Builder(
        builder: (context) => FilledButton(
          key: const Key('open_dialog'),
          onPressed: () async {
            final shown = order ?? domainDocument();
            result = await showApplyPaymentToOrderDialog(
              context,
              order: shown,
              payments: withPayments ?? payments,
              onApply: (paymentId, amount) => ProviderScope.containerOf(context)
                  .read(receivablesActionsProvider.notifier)
                  .apply(
                    paymentId: paymentId,
                    saleId: shown.id,
                    customerId: 7,
                    amount: amount,
                  ),
            );
            closed = true;
          },
          child: const Text('abrir'),
        ),
      ),
      extraOverrides: [
        paymentEditorProvider.overrideWith(
          () => FakePaymentEditor(calls, refusal: refusal, gate: gate),
        ),
      ],
    );
    await tester.tap(key('open_dialog'));
    await tester.pumpAndSettle();
  }

  Future<void> typeAmount(WidgetTester tester, String text) async {
    await tester.enterText(key('apply_to_order_amount'), text);
    await tester.pump();
  }

  String amountText(WidgetTester tester) =>
      tester.widget<TextField>(key('apply_to_order_amount')).controller!.text;

  FilledButton submit(WidgetTester tester) =>
      tester.widget<FilledButton>(key('apply_to_order_submit'));

  testWidgets('offers only payments in the order\'s currency with something '
      'left', (tester) async {
    await open(tester);

    expect(key('apply_to_order_payment_4410'), findsOneWidget);
    expect(key('apply_to_order_payment_4398'), findsOneWidget);
    // Dollars, and a cent: neither can be applied to a peso order.
    expect(key('apply_to_order_payment_4400'), findsNothing);
    expect(key('apply_to_order_payment_4401'), findsNothing);
  });

  testWidgets('shows the order balance and each payment\'s method and what is '
      'left', (tester) async {
    await open(tester);

    expect(
      tester.widget<Text>(key('apply_to_order_balance')).data,
      contains('10,000.00'),
    );
    expect(find.textContaining('por aplicar'), findsNWidgets(2));
    expect(find.textContaining('1,500.00'), findsWidgets);
  });

  group('the amount', () {
    testWidgets('starts at the smaller of the balance and what is left', (
      tester,
    ) async {
      await open(tester);

      expect(amountText(tester), '1500');
    });

    testWidgets('follows the chosen payment until the user edits it', (
      tester,
    ) async {
      await open(tester);

      await tester.tap(key('apply_to_order_payment_4398'));
      await tester.pump();
      expect(amountText(tester), '600');

      await typeAmount(tester, '250');
      await tester.tap(key('apply_to_order_payment_4410'));
      await tester.pump();
      expect(amountText(tester), '250');
    });

    testWidgets('is the balance when the balance is the smaller', (
      tester,
    ) async {
      await open(tester, order: domainDocument(balance: '400.00'));

      expect(amountText(tester), '400');
    });

    testWidgets('shows the most it can be', (tester) async {
      await open(tester);

      expect(find.textContaining('máx.'), findsOneWidget);
    });
  });

  group('validation', () {
    testWidgets('a valid amount enables Aplicar and shows no error', (
      tester,
    ) async {
      await open(tester);

      expect(key('apply_to_order_error'), findsNothing);
      expect(submit(tester).onPressed, isNotNull);
    });

    testWidgets('blank asks for an amount', (tester) async {
      await open(tester);
      await typeAmount(tester, '');

      expect(find.text('Escribe un monto.'), findsOneWidget);
      expect(submit(tester).onPressed, isNull);
    });

    testWidgets('zero is refused', (tester) async {
      await open(tester);
      await typeAmount(tester, '0');

      expect(find.text('El monto debe ser mayor que cero.'), findsOneWidget);
      expect(submit(tester).onPressed, isNull);
    });

    testWidgets('three decimals are refused', (tester) async {
      await open(tester);
      await typeAmount(tester, '10.123');

      expect(find.text('Usa como máximo dos decimales.'), findsOneWidget);
    });

    testWidgets('above the order\'s balance names the balance', (tester) async {
      await open(
        tester,
        order: domainDocument(balance: '1000.00'),
        withPayments: [domainPayment(unapplied: '5000.00')],
      );
      await typeAmount(tester, '1500');

      expect(
        find.textContaining('No puede exceder el saldo del pedido'),
        findsOneWidget,
      );
      expect(find.textContaining('1,000.00'), findsWidgets);
      expect(submit(tester).onPressed, isNull);
    });

    testWidgets('above what is left of the payment names the payment', (
      tester,
    ) async {
      await open(tester);
      await typeAmount(tester, '1600');

      expect(
        find.textContaining('No puede exceder lo que queda del pago'),
        findsOneWidget,
      );
      expect(submit(tester).onPressed, isNull);
    });

    testWidgets('exactly the limit is accepted', (tester) async {
      await open(tester);
      await typeAmount(tester, '1500.00');

      expect(key('apply_to_order_error'), findsNothing);
      expect(submit(tester).onPressed, isNotNull);
    });
  });

  group('applying', () {
    testWidgets('sends the payment, the order and the amount, and closes '
        'applied', (tester) async {
      await open(tester);
      await typeAmount(tester, '1200.50');

      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();

      expect(calls, [(paymentId: 4410, saleId: 881, amount: '1200.5')]);
      expect(closed, isTrue);
      expect(result?.applied, isTrue);
      expect(key('apply_to_order_dialog'), findsNothing);
    });

    testWidgets('applies the payment that was chosen', (tester) async {
      await open(tester);
      await tester.tap(key('apply_to_order_payment_4398'));
      await tester.pump();

      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();

      expect(calls.single.paymentId, 4398);
      expect(calls.single.amount, '600');
    });

    testWidgets('a second tap while it is sending sends nothing more', (
      tester,
    ) async {
      final gate = Completer<void>();
      await open(tester, gate: gate);

      await tester.tap(key('apply_to_order_submit'));
      await tester.pump();
      // Busy: the button is disabled and the dialog cannot be dismissed.
      expect(submit(tester).onPressed, isNull);
      await tester.tap(key('apply_to_order_submit'), warnIfMissed: false);
      await tester.pump();
      expect(calls, hasLength(1));
      expect(key('apply_to_order_dialog'), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(calls, hasLength(1));
      expect(closed, isTrue);
    });

    testWidgets('a refusal closes the dialog and hands it back', (
      tester,
    ) async {
      const refusal = AppError.server();
      await open(tester, refusal: refusal);

      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();

      expect(closed, isTrue);
      expect(result?.applied, isFalse);
      expect(result?.refusal, same(refusal));
    });

    testWidgets('Cancelar closes it with nothing sent', (tester) async {
      await open(tester);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(closed, isTrue);
      expect(result, isNull);
      expect(calls, isEmpty);
    });
  });

  testWidgets('with no payment to apply it says so and cannot confirm', (
    tester,
  ) async {
    await open(tester, withPayments: const []);

    expect(key('apply_to_order_none'), findsOneWidget);
    expect(key('apply_to_order_amount'), findsNothing);
    expect(submit(tester).onPressed, isNull);
  });

  testWidgets('a dollar order shows its currency beside the amounts', (
    tester,
  ) async {
    await open(
      tester,
      order: domainDocument(currency: Currency.usd, balance: '500.00'),
      withPayments: [
        domainPayment(currency: Currency.usd, unapplied: '900.00'),
      ],
    );

    expect(
      tester.widget<Text>(key('apply_to_order_balance')).data,
      contains('USD'),
    );
    expect(amountText(tester), '500');
  });
}
