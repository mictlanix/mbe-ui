import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';

import '../../../unit/features/purchases/supplier_payment_fixtures.dart';
import 'purchases_harness.dart' show aRefusal;
import 'supplier_payments_harness.dart';

const _location = '/purchases/supplier-payments/501';

/// Spec 082 US4, FR-013, FR-014, research R11, R12 (T028, T029): reverse an
/// application, cancel a payment.
void main() {
  late SupplierPaymentsHarness h;

  setUp(() {
    h = SupplierPaymentsHarness();
    h.serve(const []);
    h.stubPayment(payment());
  });

  Future<void> open(
    WidgetTester tester, {
    int paymentRights = 15,
    bool posRead = true,
  }) => h.pump(
    tester,
    location: _location,
    who: SupplierPaymentsHarness.user(
      paymentRights: paymentRights,
      posRead: posRead,
    ),
  );

  Future<void> typeReason(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pumpAndSettle();
  }

  group('reverse an application', () {
    testWidgets('a live application has ↶, a reversed one has none', (
      tester,
    ) async {
      h.stubPayment(
        payment(
          applications: [
            application(),
            application(id: 9002, orderId: 11081, reversed: true),
          ],
        ),
      );

      await open(tester);

      expect(key('sp_reverse_9001'), findsOneWidget);
      expect(key('sp_reverse_9002'), findsNothing);
    });

    testWidgets('names the amount and the purchase order, asks a reason, and '
        'the detail shows the answer', (tester) async {
      final answer = payment(
        head: paymentSummary(applied: '0.00', credit: '1000.00'),
        applications: [application(reversed: true)],
      );
      when(
        () => h.payments.reverse(501, 9001, reason: 'Orden equivocada'),
      ).thenAnswer((_) async => answer);
      await open(tester);

      await tester.tap(key('sp_reverse_9001'));
      await tester.pumpAndSettle();

      expect(
        find.text(r'$400.00 aplicados a la orden de compra #11080.'),
        findsOneWidget,
      );
      await typeReason(tester, 'reversal_reason_field', 'Orden equivocada');
      await tester.tap(key('reversal_reason_confirm'));
      await tester.pumpAndSettle();

      expect(key('reversal_reason_dialog'), findsNothing);
      expect(find.text('Aplicación revertida.'), findsOneWidget);
      expect(find.text('Revertida'), findsOneWidget);
      expect(
        tester.widget<Text>(key('supplier_payment_credit')).data,
        r'$1,000.00',
      );
      // The detail took the server's answer: no second GET.
      verify(() => h.payments.get(501)).called(1);
    });

    testWidgets('an "already reversed" refusal closes the dialog, says so '
        'over the reloaded payment (#425)', (tester) async {
      when(() => h.payments.reverse(501, 9001, reason: 'x')).thenThrow(
        aRefusal(
          api.ErrorCode.supplierPaymentPeriodApplicationAlreadyReversed,
          'supplier_payment.application_already_reversed',
        ),
      );
      await open(tester);
      h.stubPayment(
        payment(
          head: paymentSummary(applied: '0.00', credit: '1000.00'),
          applications: [application(reversed: true)],
        ),
      );

      await tester.tap(key('sp_reverse_9001'));
      await tester.pumpAndSettle();
      await typeReason(tester, 'reversal_reason_field', 'x');
      await tester.tap(key('reversal_reason_confirm'));
      await tester.pumpAndSettle();

      expect(key('reversal_reason_dialog'), findsNothing);
      expect(find.text('Esta aplicación ya estaba revertida.'), findsOneWidget);
      expect(find.text('SERVER TEXT'), findsNothing);
      verify(() => h.payments.get(501)).called(2);
    });

    testWidgets('without Delete on 21 there is no action column', (
      tester,
    ) async {
      await open(tester, paymentRights: 7);

      expect(key('sp_reverse_9001'), findsNothing);
      expect(find.byIcon(Icons.undo), findsNothing);
    });
  });

  group('cancel a payment', () {
    Future<void> openDialog(WidgetTester tester) async {
      await open(tester);
      await tester.tap(key('sp_cancel'));
      await tester.pumpAndSettle();
    }

    testWidgets('says how many applications it reverses', (tester) async {
      await openDialog(tester);

      expect(key('cancel_supplier_payment_dialog'), findsOneWidget);
      expect(
        tester.widget<Text>(key('sp_cancel_summary')).data,
        r'Se revertirá 1 aplicación ($400.00). El pago quedará cancelado y no '
        'se puede deshacer.',
      );
    });

    testWidgets('says so plainly when there is nothing to reverse', (
      tester,
    ) async {
      h.stubPayment(legacyPayment());
      await h.pump(tester, location: '/purchases/supplier-payments/12');

      await tester.tap(key('sp_cancel'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(key('sp_cancel_summary')).data,
        'El pago quedará cancelado y no se puede deshacer.',
      );
    });

    testWidgets('has "Volver" and "Cancelar pago", never two "Cancelar"', (
      tester,
    ) async {
      await openDialog(tester);

      expect(find.text('Volver'), findsOneWidget);
      expect(
        find.descendant(
          of: key('cancel_supplier_payment_dialog'),
          matching: find.text('Cancelar pago'),
        ),
        findsWidgets,
      );
      expect(find.text('Cancelar'), findsNothing);
    });

    testWidgets('a reason is required: blank or spaces do not enable it', (
      tester,
    ) async {
      await openDialog(tester);
      FilledButton confirm() =>
          tester.widget<FilledButton>(key('sp_cancel_confirm'));

      expect(confirm().onPressed, isNull);
      await typeReason(tester, 'sp_cancel_reason', '   ');
      expect(confirm().onPressed, isNull);
      await typeReason(tester, 'sp_cancel_reason', 'Duplicado');
      expect(confirm().onPressed, isNotNull);
    });

    testWidgets('the reason takes at most 500 characters', (tester) async {
      await openDialog(tester);

      final field = tester.widget<TextField>(key('sp_cancel_reason'));

      expect(field.maxLength, 500);
    });

    testWidgets('cancelling shows the cancelled payment with every '
        'application reversed', (tester) async {
      when(
        () => h.payments.cancel(501, reason: 'Duplicado'),
      ).thenAnswer((_) async => cancelledPayment());
      await openDialog(tester);

      await typeReason(tester, 'sp_cancel_reason', ' Duplicado ');
      await tester.tap(key('sp_cancel_confirm'));
      await tester.pumpAndSettle();

      expect(key('cancel_supplier_payment_dialog'), findsNothing);
      expect(find.text('Pago cancelado.'), findsOneWidget);
      expect(key('supplier_payment_cancelled_banner'), findsOneWidget);
      expect(find.text('Revertida'), findsOneWidget);
      expect(key('sp_cancel'), findsNothing);
      expect(key('sp_apply'), findsNothing);
    });

    testWidgets('an "already cancelled" refusal closes the dialog with no '
        'discard prompt and says so over the reloaded payment (#425)', (
      tester,
    ) async {
      when(() => h.payments.cancel(501, reason: 'Duplicado')).thenThrow(
        aRefusal(
          api.ErrorCode.supplierPaymentPeriodAlreadyCancelled,
          'supplier_payment.already_cancelled',
        ),
      );
      await openDialog(tester);
      h.stubPayment(cancelledPayment());

      await typeReason(tester, 'sp_cancel_reason', 'Duplicado');
      await tester.tap(key('sp_cancel_confirm'));
      await tester.pumpAndSettle();

      expect(key('cancel_supplier_payment_dialog'), findsNothing);
      expect(find.text('Este pago ya estaba cancelado.'), findsOneWidget);
      verify(() => h.payments.get(501)).called(2);
    });

    testWidgets('any other refusal keeps the dialog open with the reason', (
      tester,
    ) async {
      when(
        () => h.payments.cancel(501, reason: 'Duplicado'),
      ).thenThrow(aRefusal(api.ErrorCode.lockPeriodBusy, 'lock.busy'));
      await openDialog(tester);

      await typeReason(tester, 'sp_cancel_reason', 'Duplicado');
      await tester.tap(key('sp_cancel_confirm'));
      await tester.pumpAndSettle();

      expect(key('cancel_supplier_payment_dialog'), findsOneWidget);
      expect(key('sp_cancel_refusal'), findsOneWidget);
    });

    testWidgets('"Volver" closes it without writing', (tester) async {
      await openDialog(tester);

      await tester.tap(key('sp_cancel_back'));
      await tester.pumpAndSettle();

      expect(key('cancel_supplier_payment_dialog'), findsNothing);
      verifyNever(() => h.payments.cancel(any(), reason: any(named: 'reason')));
    });

    testWidgets('is absent without Delete on 21', (tester) async {
      await open(tester, paymentRights: 7);

      expect(key('sp_cancel'), findsNothing);
    });

    testWidgets('is absent on a cancelled payment', (tester) async {
      h.stubPayment(cancelledPayment());

      await open(tester);

      expect(key('sp_cancel'), findsNothing);
    });
  });

  group('a cash payment', () {
    SupplierPayment cash() => cashPayment();

    testWidgets('whose session is open can be cancelled', (tester) async {
      h.stubPayment(cash());
      h.serveCashSession(aCashSession(77));

      await open(tester);

      expect(key('sp_cancel'), findsOneWidget);
      expect(key('supplier_payment_session_closed_note'), findsNothing);
    });

    testWidgets('whose session is closed shows the note, not Cancelar pago', (
      tester,
    ) async {
      h.stubPayment(cash());
      h.serveCashSession(aCashSession(77, end: DateTime(2026, 11, 28, 20)));

      await open(tester);

      expect(key('sp_cancel'), findsNothing);
      expect(key('supplier_payment_session_closed_note'), findsOneWidget);
      expect(
        find.text('La caja de este pago ya se cerró; ya no se puede cancelar.'),
        findsOneWidget,
      );
    });

    testWidgets('with no Read on POS still offers cancel; the server decides', (
      tester,
    ) async {
      h.stubPayment(cash());

      await open(tester, posRead: false);

      expect(key('sp_cancel'), findsOneWidget);
      verifyNever(
        () => h.sessions.get(cashSessionId: any(named: 'cashSessionId')),
      );
    });

    testWidgets('whose session cannot be read still offers cancel', (
      tester,
    ) async {
      h.stubPayment(cash());
      when(
        () => h.sessions.get(cashSessionId: 77),
      ).thenThrow(Exception('boom'));

      await open(tester);

      expect(key('sp_cancel'), findsOneWidget);
    });
  });
}
