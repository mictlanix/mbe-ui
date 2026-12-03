import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_summary_controller.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/supplier_payment_repository.dart';

import '../../../unit/features/accounts/payables_fixtures.dart';
import '../../../unit/features/purchases/supplier_payment_fixtures.dart';
import 'payables_harness.dart';

class _MockSupplierPaymentRepository extends Mock
    implements SupplierPaymentRepository {}

const _updater = {
  SystemObject.accountsPayable: 2,
  SystemObject.supplierPayment: 6,
};
const _readOnly = {
  SystemObject.accountsPayable: 2,
  SystemObject.supplierPayment: 2,
};

AppError _refusal(api.ErrorCode code) => AppError.validation(
  const [],
  null,
  ApiProblem(codeName: code.name, code: code),
);

void main() {
  late PayablesHarness harness;
  late _MockSupplierPaymentRepository supplierPayments;

  setUpAll(() => registerFallbackValue(Decimal.zero));

  setUp(() {
    harness = PayablesHarness();
    supplierPayments = _MockSupplierPaymentRepository();
    when(() => supplierPayments.apply(212, any())).thenAnswer(
      (_) async => payment(head: paymentSummary(id: 212, supplierId: 318)),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    Map<SystemObject, int> rights = _updater,
  }) => harness.pumpAccount(
    tester,
    who: PayablesHarness.user(rights: rights),
    extraOverrides: [
      supplierPaymentRepositoryProvider.overrideWithValue(supplierPayments),
    ],
  );

  group('the apply icon', () {
    testWidgets('shows on an order a payment can go to', (tester) async {
      await pump(tester);

      expect(key('payable_order_apply_412'), findsOneWidget);
      expect(key('payable_order_apply_431'), findsOneWidget);
      expect(key('payable_order_apply_447'), findsOneWidget);
    });

    testWidgets('is absent without Update on Supplier Payments', (
      tester,
    ) async {
      await pump(tester, rights: _readOnly);

      expect(key('payable_order_apply_412'), findsNothing);
      expect(key('payable_orders_table'), findsOneWidget);
    });

    testWidgets('is absent when no payment has credit', (tester) async {
      harness.repository.accountResult = domainSupplierAccount(
        payments: const [],
      );
      await pump(tester);

      expect(key('payable_order_apply_412'), findsNothing);
    });

    testWidgets('is absent when the payment has only a cent left', (
      tester,
    ) async {
      harness.repository.accountResult = domainSupplierAccount(
        payments: [domainSupplierPayment(unapplied: '0.01')],
      );
      await pump(tester);

      expect(key('payable_order_apply_412'), findsNothing);
    });
  });

  group('applying', () {
    testWidgets('applies one order, says so, and reads the account again', (
      tester,
    ) async {
      // After the write the server has used the credit up and settled the
      // order, so the second read of the account has neither.
      var reads = 0;
      harness.repository.accountHandler = (_) async {
        reads++;
        return reads == 1
            ? domainSupplierAccount()
            : domainSupplierAccount(documents: const [], payments: const []);
      };
      await pump(tester);

      await tester.tap(key('payable_order_apply_412'));
      await tester.pumpAndSettle();
      expect(key('apply_to_order_dialog'), findsOneWidget);
      expect(find.text('Aplicar pago a 412'), findsOneWidget);
      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();

      final sent =
          verify(
                () => supplierPayments.apply(212, captureAny()),
              ).captured.single
              as List<({int orderId, Decimal amount})>;
      expect(sent, [(orderId: 412, amount: Decimal.parse('25000'))]);
      expect(find.text('Pago aplicado'), findsOneWidget);
      expect(harness.repository.accountCalls, [318, 318]);
      // The order left the list, and the payment has nothing left.
      expect(key('payable_order_apply_412'), findsNothing);
      expect(find.text('Este proveedor no tiene órdenes abiertas.'), findsOne);
      expect(find.text('Sin pagos con saldo a favor.'), findsOneWidget);
      expect(key('payable_account_refusal'), findsNothing);
    });

    testWidgets('the summary is read again too, when it is open', (
      tester,
    ) async {
      await pump(tester);
      // The summary under this screen: the account screen doesn't watch it.
      const filter = AccountsFilter();
      harness.container.listen(
        payablesSummaryControllerProvider(filter),
        (_, _) {},
      );
      await harness.container.read(
        payablesSummaryControllerProvider(filter).future,
      );
      expect(harness.repository.listCalls, hasLength(1));

      await tester.tap(key('payable_order_apply_412'));
      await tester.pumpAndSettle();
      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();

      expect(find.text('Pago aplicado'), findsOneWidget);
      expect(harness.repository.listCalls, hasLength(2));
    });

    testWidgets('keeps the account on screen while it reloads', (tester) async {
      final reload = Completer<PartyAccount>();
      var reads = 0;
      harness.repository.accountHandler = (_) {
        reads++;
        return reads == 1
            ? Future.value(domainSupplierAccount())
            : reload.future;
      };
      await pump(tester);

      await tester.tap(key('payable_order_apply_412'));
      await tester.pumpAndSettle();
      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();

      // The second read is still pending: the account stays, no spinner.
      expect(reads, 2);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(key('receivable_account_figures'), findsOneWidget);
      expect(key('payable_orders_table'), findsOneWidget);

      reload.complete(domainSupplierAccount(documents: const []));
      await tester.pumpAndSettle();
      expect(key('payable_orders_table'), findsNothing);
    });

    testWidgets('a refusal reads in Spanish from its code, and the account is '
        'read again', (tester) async {
      when(() => supplierPayments.apply(212, any())).thenThrow(
        _refusal(api.ErrorCode.supplierPaymentPeriodAmountExceedsBalance),
      );
      await pump(tester);

      await tester.tap(key('payable_order_apply_412'));
      await tester.pumpAndSettle();
      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();

      expect(key('payable_account_refusal'), findsOneWidget);
      expect(
        find.textContaining('El monto supera el saldo de la orden de compra'),
        findsOneWidget,
      );
      expect(find.text('Pago aplicado'), findsNothing);
      expect(harness.repository.accountCalls, [318, 318]);
    });

    testWidgets('an order that is not confirmed reads as a payment message, '
        'not the printing one', (tester) async {
      when(
        () => supplierPayments.apply(212, any()),
      ).thenThrow(_refusal(api.ErrorCode.purchaseOrderPeriodNotConfirmed));
      await pump(tester);

      await tester.tap(key('payable_order_apply_412'));
      await tester.pumpAndSettle();
      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'La orden de compra no está confirmada o está cancelada; no acepta '
          'pagos.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('imprimir'), findsNothing);
    });

    testWidgets('a refusal can be dismissed', (tester) async {
      when(
        () => supplierPayments.apply(212, any()),
      ).thenThrow(const AppError.server());
      await pump(tester);

      await tester.tap(key('payable_order_apply_412'));
      await tester.pumpAndSettle();
      await tester.tap(key('apply_to_order_submit'));
      await tester.pumpAndSettle();
      expect(key('payable_account_refusal'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(key('payable_account_refusal'), findsNothing);
    });

    testWidgets('cancelling the dialog changes nothing', (tester) async {
      await pump(tester);

      await tester.tap(key('payable_order_apply_412'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      verifyNever(() => supplierPayments.apply(any(), any()));
      expect(harness.repository.accountCalls, [318]);
      expect(find.text('Pago aplicado'), findsNothing);
    });
  });
}
