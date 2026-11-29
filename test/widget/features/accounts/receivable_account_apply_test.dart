import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_editor_controller.dart';

import '../../../unit/features/accounts/fake_payment_editor.dart';
import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

const _updater = {
  SystemObject.accountsReceivable: 2,
  SystemObject.customerPayments: 6,
};
const _readOnly = {
  SystemObject.accountsReceivable: 2,
  SystemObject.customerPayments: 2,
};

void main() {
  late ReceivablesHarness harness;
  late List<ApplyCall> calls;

  setUp(() {
    harness = ReceivablesHarness();
    calls = [];
  });

  Future<void> pump(
    WidgetTester tester, {
    Map<SystemObject, int> rights = _updater,
    AppError? refusal,
  }) => harness.pumpAccount(
    tester,
    who: ReceivablesHarness.user(rights: rights),
    extraOverrides: [
      paymentEditorProvider.overrideWith(
        () => FakePaymentEditor(calls, refusal: refusal),
      ),
    ],
  );

  group('the apply icon', () {
    testWidgets('shows on an order a payment can go to', (tester) async {
      await pump(tester);

      expect(key('receivable_apply_881'), findsOneWidget);
    });

    testWidgets('is absent without Update on Customer Payments', (
      tester,
    ) async {
      await pump(tester, rights: _readOnly);

      expect(key('receivable_apply_881'), findsNothing);
      expect(key('receivable_orders_table'), findsOneWidget);
    });

    testWidgets('is absent when no payment has anything left', (tester) async {
      harness.repository.accountResult = domainAccount(payments: const []);
      await pump(tester);

      expect(key('receivable_apply_881'), findsNothing);
    });

    testWidgets('is absent when the only payment is in another currency', (
      tester,
    ) async {
      harness.repository.accountResult = domainAccount(
        payments: [domainPayment(currency: Currency.usd)],
      );
      await pump(tester);

      expect(key('receivable_apply_881'), findsNothing);
    });

    testWidgets('is absent when the payment has only a cent left', (
      tester,
    ) async {
      harness.repository.accountResult = domainAccount(
        payments: [domainPayment(unapplied: '0.01')],
      );
      await pump(tester);

      expect(key('receivable_apply_881'), findsNothing);
    });

    testWidgets('shows only on the orders whose currency has a payment', (
      tester,
    ) async {
      harness.repository.accountResult = domainAccount(
        documents: [
          domainDocument(),
          domainDocument(id: 882, serial: 882, currency: Currency.usd),
        ],
      );
      await pump(tester);

      expect(key('receivable_apply_881'), findsOneWidget);
      expect(key('receivable_apply_882'), findsNothing);
    });
  });

  group('applying', () {
    testWidgets('applies, says so, and reads the account again', (
      tester,
    ) async {
      // After the write the server has used the payment up and settled the
      // order, so the second read of the account has neither.
      var reads = 0;
      harness.repository.accountHandler = (_) async {
        reads++;
        return reads == 1
            ? domainAccount()
            : domainAccount(documents: const [], payments: const []);
      };
      await pump(tester);

      await tester.tap(key('receivable_apply_881'));
      await tester.pumpAndSettle();
      expect(key('apply_to_order_dialog'), findsOneWidget);
      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();

      expect(calls, [(paymentId: 4410, saleId: 881, amount: '1500')]);
      expect(find.text('Pago aplicado'), findsOneWidget);
      expect(harness.repository.accountCalls, [7, 7]);
      // The order left the list, and the payment has nothing left.
      expect(key('receivable_apply_881'), findsNothing);
      expect(
        find.text('Este cliente no tiene pedidos abiertos en tu alcance.'),
        findsOneWidget,
      );
      expect(find.text('Sin pagos por aplicar.'), findsOneWidget);
      expect(key('receivable_account_refusal'), findsNothing);
    });

    testWidgets('keeps the account on screen while it reloads', (tester) async {
      final reload = Completer<PartyAccount>();
      var reads = 0;
      harness.repository.accountHandler = (_) {
        reads++;
        return reads == 1 ? Future.value(domainAccount()) : reload.future;
      };
      await pump(tester);

      await tester.tap(key('receivable_apply_881'));
      await tester.pumpAndSettle();
      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();

      // The second read is still pending: the account stays, no spinner.
      expect(reads, 2);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(key('receivable_account_figures'), findsOneWidget);
      expect(key('receivable_orders_table'), findsOneWidget);

      reload.complete(domainAccount(documents: const []));
      await tester.pumpAndSettle();
      expect(key('receivable_orders_table'), findsNothing);
    });

    testWidgets('a refusal reads in Spanish from its code, and the account '
        'is read again', (tester) async {
      await pump(
        tester,
        refusal: AppError.server(
          problem: ApiProblem(
            codeName: 'payment.exceeds_unapplied',
            code: api.ErrorCode.paymentPeriodExceedsUnapplied,
            params: const {'amount': '1500.00', 'unapplied': '900.00'},
          ),
        ),
      );

      await tester.tap(key('receivable_apply_881'));
      await tester.pumpAndSettle();
      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();

      expect(key('receivable_account_refusal'), findsOneWidget);
      expect(
        find.textContaining('supera lo que queda por aplicar del pago'),
        findsOneWidget,
      );
      expect(find.text('Pago aplicado'), findsNothing);
      expect(harness.repository.accountCalls, [7, 7]);
    });

    testWidgets('a refusal can be dismissed', (tester) async {
      await pump(tester, refusal: const AppError.server());

      await tester.tap(key('receivable_apply_881'));
      await tester.pumpAndSettle();
      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();
      expect(key('receivable_account_refusal'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(key('receivable_account_refusal'), findsNothing);
    });

    testWidgets('cancelling the dialog changes nothing', (tester) async {
      await pump(tester);

      await tester.tap(key('receivable_apply_881'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(calls, isEmpty);
      expect(harness.repository.accountCalls, [7]);
      expect(find.text('Pago aplicado'), findsNothing);
    });
  });
}
