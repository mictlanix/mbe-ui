import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/domain/account_side.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/apply_payment_to_order_dialog.dart';

import '../../../unit/features/accounts/payables_fixtures.dart';
import 'payables_harness.dart';

void main() {
  late PayablesHarness harness;
  late List<({int paymentId, Decimal amount})> calls;
  ApplyToOrderResult? result;

  setUp(() {
    harness = PayablesHarness();
    calls = [];
    result = null;
  });

  Future<void> open(
    WidgetTester tester, {
    List<ApplicablePayment>? payments,
    AppError? refusal,
  }) async {
    await harness.pumpChild(
      tester,
      Builder(
        builder: (context) => FilledButton(
          key: const Key('open_dialog'),
          onPressed: () async {
            result = await showApplyPaymentToOrderDialog(
              context,
              order: domainOrder(),
              orderLabel: '412',
              side: AccountSide.supplier,
              payments: payments ?? [domainSupplierPayment()],
              onApply: (paymentId, amount) async {
                calls.add((paymentId: paymentId, amount: amount));
                return refusal;
              },
            );
          },
          child: const Text('abrir'),
        ),
      ),
    );
    await tester.tap(key('open_dialog'));
    await tester.pumpAndSettle();
  }

  String amountText(WidgetTester tester) =>
      tester.widget<TextField>(key('apply_to_order_amount')).controller!.text;

  testWidgets('the title uses the order label, not a folio', (tester) async {
    await open(tester);

    expect(find.text('Aplicar pago a 412'), findsOneWidget);
    expect(find.textContaining('#412'), findsNothing);
  });

  testWidgets('the balance line says "orden", never "pedido"', (tester) async {
    await open(tester);

    final balance = tester.widget<Text>(key('apply_to_order_balance')).data!;
    expect(balance, startsWith('Saldo de la orden'));
    expect(balance, contains('220,000.00'));
    expect(find.textContaining('pedido'), findsNothing);
  });

  testWidgets('with nothing to apply the dialog says so in supplier words', (
    tester,
  ) async {
    await open(tester, payments: const []);

    expect(
      find.text('No hay un pago con saldo a favor por aplicar.'),
      findsOneWidget,
    );
    expect(key('apply_to_order_amount'), findsNothing);
  });

  testWidgets('an amount above the order balance is refused in supplier '
      'words, before sending', (tester) async {
    await open(
      tester,
      payments: [
        domainSupplierPayment(amount: '900000.00', unapplied: '900000.00'),
      ],
    );

    await tester.enterText(key('apply_to_order_amount'), '300000');
    await tester.pump();

    expect(
      find.textContaining('No puede exceder el saldo de la orden'),
      findsOneWidget,
    );
    expect(find.textContaining('pedido'), findsNothing);
    expect(
      tester.widget<FilledButton>(key('apply_to_order_submit')).onPressed,
      isNull,
    );
    expect(calls, isEmpty);
  });

  testWidgets('the amount starts at the smaller of the balance and the '
      'credit, and Aplicar sends it through onApply', (tester) async {
    await open(tester);

    expect(amountText(tester), '25000');

    await tester.tap(key('apply_to_order_submit'));
    await tester.pumpAndSettle();

    expect(calls, hasLength(1));
    expect(calls.single.paymentId, 212);
    expect(calls.single.amount, Decimal.parse('25000'));
    expect(result?.applied, isTrue);
    expect(key('apply_to_order_dialog'), findsNothing);
  });

  testWidgets('a refusal closes the dialog and is handed back', (tester) async {
    await open(tester, refusal: const AppError.network());

    await tester.tap(key('apply_to_order_submit'));
    await tester.pumpAndSettle();

    expect(result?.applied, isFalse);
    expect(result?.refusal, isA<NetworkError>());
    expect(key('apply_to_order_dialog'), findsNothing);
  });

  testWidgets('a tap while sending sends once', (tester) async {
    final gate = Completer<AppError?>();
    await harness.pumpChild(
      tester,
      Builder(
        builder: (context) => FilledButton(
          key: const Key('open_dialog'),
          onPressed: () => showApplyPaymentToOrderDialog(
            context,
            order: domainOrder(),
            side: AccountSide.supplier,
            payments: [domainSupplierPayment()],
            onApply: (paymentId, amount) {
              calls.add((paymentId: paymentId, amount: amount));
              return gate.future;
            },
          ),
          child: const Text('abrir'),
        ),
      ),
    );
    await tester.tap(key('open_dialog'));
    await tester.pumpAndSettle();

    await tester.tap(key('apply_to_order_submit'));
    await tester.pump();
    await tester.tap(key('apply_to_order_submit'), warnIfMissed: false);
    await tester.pump();

    expect(calls, hasLength(1));
    gate.complete(null);
    await tester.pumpAndSettle();
  });
}
