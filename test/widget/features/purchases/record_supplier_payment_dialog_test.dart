import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/domain/facility_type.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/features/catalog/domain/entities/facility_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/facility_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/supplier_repository.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/supplier_payment_repository.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/record_supplier_payment_dialog.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';

import '../../../unit/features/purchases/supplier_payment_fixtures.dart';
import 'purchases_harness.dart' show aRefusal;
import 'supplier_payments_harness.dart';

const _norte = SupplierListItem(
  supplierId: 12,
  code: 'P-012',
  name: 'Ferretera del Norte',
);
const _sur = SupplierListItem(
  supplierId: 13,
  code: 'P-013',
  name: 'Tornillos Sur',
);

/// One `create` call, as the dialog sent it.
typedef _Create = ({
  int supplierId,
  Decimal amount,
  int method,
  DateTime? date,
  String? reference,
  String? comment,
  int? facilityId,
  List<ApplicationRequest> applications,
});

/// Spec 082 US1, FR-006–FR-011, research R6 (T024).
void main() {
  late SupplierPaymentsHarness h;
  late List<_Create> creates;

  setUpAll(() {
    registerFallbackValue(Decimal.zero);
    registerFallbackValue(<ApplicationRequest>[]);
  });

  void stubCreate({Object? error}) {
    when(
      () => h.payments.create(
        supplierId: any(named: 'supplierId'),
        amount: any(named: 'amount'),
        method: any(named: 'method'),
        date: any(named: 'date'),
        reference: any(named: 'reference'),
        comment: any(named: 'comment'),
        facilityId: any(named: 'facilityId'),
        applications: any(named: 'applications'),
      ),
    ).thenAnswer((i) async {
      creates.add((
        supplierId: i.namedArguments[#supplierId] as int,
        amount: i.namedArguments[#amount] as Decimal,
        method: i.namedArguments[#method] as int,
        date: i.namedArguments[#date] as DateTime?,
        reference: i.namedArguments[#reference] as String?,
        comment: i.namedArguments[#comment] as String?,
        facilityId: i.namedArguments[#facilityId] as int?,
        applications:
            i.namedArguments[#applications] as List<ApplicationRequest>,
      ));
      if (error != null) throw error;
      return payment();
    });
  }

  setUp(() {
    h = SupplierPaymentsHarness();
    creates = [];
    h.serve(const []);
    h.serveBalance(supplierBalance());
    when(
      () => h.suppliers.list(
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const SupplierListResult(items: [_norte, _sur], total: 2),
    );
    when(
      () => h.facilities.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const FacilityListResult(
        items: [
          FacilityListItem(
            facilityId: 4,
            code: 'S4',
            name: 'Sucursal Centro',
            type: FacilityType.store,
            status: EntityStatus.active,
          ),
        ],
        total: 1,
      ),
    );
    stubCreate();
  });

  Future<void> open(
    WidgetTester tester, {
    int paymentRights = 15,
    bool administrator = false,
    int? facilityId = 2,
    CurrentSession? session,
  }) async {
    h.stubPayment(payment());
    await h.pump(
      tester,
      session: session,
      who: SupplierPaymentsHarness.user(
        paymentRights: paymentRights,
        administrator: administrator,
        facilityId: facilityId,
      ),
    );
    await tester.tap(key('supplier_payments_new'));
    await tester.pumpAndSettle();
  }

  Finder pickerField(String k) =>
      find.descendant(of: key(k), matching: find.byType(TextField));

  Future<void> pickSupplier(
    WidgetTester tester, {
    String text = 'P-012 — Ferretera del Norte',
  }) async {
    await tester.enterText(pickerField('sp_record_supplier'), 'P-0');
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> chooseMethod(
    WidgetTester tester, [
    String label = 'Transferencia electrónica de fondos',
  ]) async {
    await tester.tap(key('sp_record_method'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> typeAmount(WidgetTester tester, String text) async {
    await tester.enterText(key('sp_record_amount'), text);
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(key('sp_record_submit'));
    await tester.tap(key('sp_record_submit'));
    await tester.pumpAndSettle();
  }

  bool submitEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(key('sp_record_submit')).onPressed != null;

  Finder rowField(int orderId) => find.descendant(
    of: key('sp_order_amount_$orderId'),
    matching: find.byType(TextField),
  );

  testWidgets('the empty form shows every field, and Registrar is disabled', (
    tester,
  ) async {
    await open(tester);

    expect(key('record_supplier_payment_dialog'), findsOneWidget);
    for (final k in [
      'sp_record_supplier',
      'sp_record_method',
      'sp_record_amount',
      'sp_record_date',
      'sp_record_reference',
      'sp_record_notes',
    ]) {
      expect(key(k), findsOneWidget, reason: k);
    }
    expect(key('sp_record_facility'), findsNothing);
    expect(key('sp_orders_block'), findsNothing);
    expect(submitEnabled(tester), isFalse);
  });

  testWidgets('the method list leaves out "No aplica" and "Por definir"', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(key('sp_record_method'));
    await tester.pumpAndSettle();

    expect(find.text('Efectivo'), findsWidgets);
    expect(find.text('Por definir'), findsNothing);
    expect(find.text('No aplica'), findsNothing);
  });

  testWidgets('Registrar is enabled once supplier, method and amount are '
      'given, with no error shown on open (#424)', (tester) async {
    await open(tester);
    const amountError =
        'Escribe un monto mayor que cero, con dos decimales como máximo.';
    expect(find.text(amountError), findsNothing);

    await pickSupplier(tester);
    expect(submitEnabled(tester), isFalse);
    await chooseMethod(tester);
    expect(submitEnabled(tester), isFalse);
    await typeAmount(tester, '50');

    expect(submitEnabled(tester), isTrue);
    expect(find.text(amountError), findsNothing);
  });

  testWidgets('an amount of zero shows its error and disables Registrar', (
    tester,
  ) async {
    await open(tester);
    await pickSupplier(tester);
    await chooseMethod(tester);

    await typeAmount(tester, '0');

    expect(
      find.text(
        'Escribe un monto mayor que cero, con dos decimales como máximo.',
      ),
      findsOneWidget,
    );
    expect(submitEnabled(tester), isFalse);
  });

  testWidgets('a supplier shows its balance and its open orders', (
    tester,
  ) async {
    await open(tester);

    await pickSupplier(tester);

    expect(key('sp_record_balance'), findsOneWidget);
    expect(find.text(r'$1,740.00'), findsOneWidget);
    expect(find.text(r'$600.00'), findsOneWidget);
    expect(find.text(r'$1,140.00'), findsOneWidget);
    expect(key('sp_orders_block'), findsOneWidget);
    expect(key('sp_order_amount_11080'), findsOneWidget);
    expect(key('sp_order_amount_11081'), findsOneWidget);
  });

  testWidgets('records a transfer, spread over the orders oldest first, and '
      'closes with the payment', (tester) async {
    await open(tester);
    await pickSupplier(tester);
    await chooseMethod(tester);
    await typeAmount(tester, '1500');
    await tester.enterText(key('sp_record_reference'), ' SPEI-1 ');

    await tester.tap(key('sp_orders_fill'));
    await tester.pumpAndSettle();
    await submit(tester);

    final c = creates.single;
    expect(c.supplierId, 12);
    expect(c.amount, Decimal.parse('1500'));
    expect(c.method, 3);
    expect(c.date, isNull, reason: 'now is the server default');
    expect(c.facilityId, isNull);
    expect(c.applications, [
      (orderId: 11080, amount: Decimal.parse('1160')),
      (orderId: 11081, amount: Decimal.parse('340')),
    ]);
    expect(key('record_supplier_payment_dialog'), findsNothing);
    // The list pushed the new payment's detail.
    expect(find.text('Pago a proveedor 501'), findsOneWidget);
  });

  testWidgets('records credit only when nothing is applied', (tester) async {
    await open(tester);
    await pickSupplier(tester);
    await chooseMethod(tester);
    await typeAmount(tester, '1');

    await submit(tester);

    expect(creates.single.applications, isEmpty);
    expect(creates.single.amount, Decimal.one);
  });

  testWidgets('a row above its order balance blocks Registrar', (tester) async {
    await open(tester);
    await pickSupplier(tester);
    await chooseMethod(tester);
    await typeAmount(tester, '5000');

    await tester.enterText(rowField(11081), '580.01');
    await tester.pumpAndSettle();

    expect(key('sp_order_error_11081'), findsOneWidget);
    expect(submitEnabled(tester), isFalse);

    await tester.enterText(rowField(11081), '580');
    await tester.pumpAndSettle();
    expect(submitEnabled(tester), isTrue);
  });

  testWidgets('a total above the amount blocks Registrar', (tester) async {
    await open(tester);
    await pickSupplier(tester);
    await chooseMethod(tester);
    await typeAmount(tester, '1000');

    await tester.enterText(rowField(11080), '1000.01');
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(key('sp_orders_footer')).data,
      'Lo aplicado supera el monto del pago.',
    );
    expect(submitEnabled(tester), isFalse);

    // Raising the amount to cover the total enables it again (#424).
    await typeAmount(tester, '1000.01');
    expect(submitEnabled(tester), isTrue);
  });

  testWidgets('with no cutoff, the form says nothing is applicable and still '
      'records credit', (tester) async {
    h.serveBalance(supplierBalance(withCutoff: false));
    await open(tester);
    await pickSupplier(tester);
    await chooseMethod(tester);
    await typeAmount(tester, '50');

    expect(key('sp_record_cutoff_banner'), findsOneWidget);
    expect(key('sp_orders_block'), findsNothing);

    await submit(tester);

    expect(creates.single.applications, isEmpty);
  });

  testWidgets('a supplier with no open orders says so', (tester) async {
    h.serveBalance(supplierBalance(orders: const []));
    await open(tester);

    await pickSupplier(tester);

    expect(key('sp_record_no_orders'), findsOneWidget);
    expect(key('sp_orders_block'), findsNothing);
  });

  testWidgets('Create without Update still applies at record time (Q1)', (
    tester,
  ) async {
    await open(tester, paymentRights: 3);

    await pickSupplier(tester);

    expect(key('sp_orders_block'), findsOneWidget);
  });

  testWidgets('changing the supplier clears the applications', (tester) async {
    h.serveBalance(
      supplierBalance(orders: [balanceOrder(orderId: 20001, balance: '300')]),
    );
    when(() => h.payments.supplierBalance(13)).thenAnswer(
      (_) async => SupplierBalance(
        supplierId: 13,
        supplierName: 'Tornillos Sur',
        cutoff: DateTime(2026, 1, 1),
        owed: dec('300'),
        credit: Decimal.zero,
        net: dec('300'),
        orders: [balanceOrder(orderId: 20001, balance: '300')],
        payments: const [],
      ),
    );
    await open(tester);
    await pickSupplier(tester);
    await chooseMethod(tester);
    await typeAmount(tester, '300');
    await tester.tap(key('sp_orders_fill'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: key('sp_order_amount_20001'),
              matching: find.byType(TextField),
            ),
          )
          .controller!
          .text,
      '300',
    );

    await tester.enterText(pickerField('sp_record_supplier'), 'P-013');
    await tester.pumpAndSettle();
    await tester.tap(find.text('P-013 — Tornillos Sur').last);
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: key('sp_order_amount_20001'),
              matching: find.byType(TextField),
            ),
          )
          .controller!
          .text,
      '',
    );
  });

  group('the facility of an administrator with none', () {
    testWidgets('is asked for a non-cash payment, and required', (
      tester,
    ) async {
      await open(tester, administrator: true, facilityId: null);
      await pickSupplier(tester);
      await chooseMethod(tester);
      await typeAmount(tester, '10');
      expect(key('sp_record_facility'), findsOneWidget);

      expect(submitEnabled(tester), isFalse);

      await tester.enterText(pickerField('sp_record_facility'), 'Cen');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sucursal Centro').last);
      await tester.pumpAndSettle();
      await submit(tester);

      expect(creates.single.facilityId, 4);
    });

    testWidgets('is not asked of a user with a facility', (tester) async {
      await open(tester, administrator: true, facilityId: 2);
      await chooseMethod(tester);

      expect(key('sp_record_facility'), findsNothing);
    });

    testWidgets('is not asked for a cash payment', (tester) async {
      await open(tester, administrator: true, facilityId: null);

      await chooseMethod(tester, 'Efectivo');

      expect(key('sp_record_facility'), findsNothing);
    });
  });

  group('a cash payment (spec 082 FR-009, US6)', () {
    CurrentSession openSession() =>
        CurrentSession(state: SessionState.open, session: aCashSession(77));

    Future<void> startCash(
      WidgetTester tester, {
      CurrentSession? session,
      bool administrator = false,
      int? facilityId = 2,
    }) async {
      await open(
        tester,
        session: session ?? openSession(),
        administrator: administrator,
        facilityId: facilityId,
      );
      await pickSupplier(tester);
      await chooseMethod(tester, 'Efectivo');
      await typeAmount(tester, '50');
    }

    testWidgets('with an open session: no date, a notice naming the session '
        'and the expense-voucher hint', (tester) async {
      await startCash(tester);

      expect(key('sp_record_date'), findsNothing);
      expect(
        tester.widget<InfoBanner>(key('sp_record_cash_banner')).message,
        'Sale de tu caja (sesión 77) con la fecha y hora actuales. Para un '
        'gasto sin orden de compra, usa un ticket de gasto.',
      );
      expect(
        tester.widget<FilledButton>(key('sp_record_submit')).onPressed,
        isNotNull,
      );
    });

    testWidgets('is sent with no date and no facility, from the session', (
      tester,
    ) async {
      await startCash(tester);

      await submit(tester);

      final c = creates.single;
      expect(c.method, 1);
      expect(c.date, isNull);
      expect(c.facilityId, isNull);
      expect(c.amount, Decimal.parse('50'));
    });

    testWidgets('an administrator with no facility needs a session, not a '
        'facility', (tester) async {
      await startCash(tester, administrator: true, facilityId: null);

      expect(key('sp_record_facility'), findsNothing);
      await submit(tester);

      expect(creates.single.facilityId, isNull);
    });

    testWidgets('with no session: the cash wording, a link to the cash '
        'sessions, and Registrar disabled', (tester) async {
      await startCash(
        tester,
        session: const CurrentSession(state: SessionState.none),
      );

      expect(
        find.text(
          'Para pagar en efectivo necesitas una sesión de caja abierta hoy.',
        ),
        findsOneWidget,
      );
      expect(find.text('Ir a cajas'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(key('sp_record_submit')).onPressed,
        isNull,
      );
      expect(key('sp_record_date'), findsNothing);
    });

    testWidgets('with a stale session: names it, says to close it, and '
        'Registrar is disabled', (tester) async {
      await startCash(
        tester,
        session: CurrentSession(
          state: SessionState.stale,
          session: aCashSession(66),
        ),
      );

      expect(
        find.text(
          'Tu sesión de caja 66 es de un día anterior. Ciérrala para pagar '
          'en efectivo.',
        ),
        findsOneWidget,
      );
      expect(find.text('Ver sesión'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(key('sp_record_submit')).onPressed,
        isNull,
      );
    });

    testWidgets('a session that went stale before posting sends nothing', (
      tester,
    ) async {
      await startCash(tester);
      h.serveSession(
        CurrentSession(state: SessionState.stale, session: aCashSession(77)),
      );

      await submit(tester);

      expect(creates, isEmpty);
      expect(key('record_supplier_payment_dialog'), findsOneWidget);
      expect(
        find.textContaining('es de un día anterior'),
        findsOneWidget,
        reason: 'the notice follows the fresh read',
      );
    });

    testWidgets('choosing another method brings the date back and enables '
        'Registrar', (tester) async {
      await startCash(
        tester,
        session: const CurrentSession(state: SessionState.none),
      );

      await chooseMethod(tester);

      expect(key('sp_record_date'), findsOneWidget);
      expect(key('sp_record_cash_banner'), findsNothing);
      expect(
        tester.widget<FilledButton>(key('sp_record_submit')).onPressed,
        isNotNull,
      );
    });

    testWidgets('a non-cash payment never reads the caller session', (
      tester,
    ) async {
      await open(tester);
      await pickSupplier(tester);
      await chooseMethod(tester);

      verifyNever(() => h.sessions.getCurrent());
    });
  });

  group('a refusal', () {
    Future<void> fillAndSubmit(WidgetTester tester) async {
      await open(tester);
      await pickSupplier(tester);
      await chooseMethod(tester);
      await typeAmount(tester, '400');
      await tester.enterText(rowField(11080), '400');
      await tester.pumpAndSettle();
      await submit(tester);
    }

    testWidgets('keeps the form and what was typed, and says why in Spanish', (
      tester,
    ) async {
      stubCreate(
        error: aRefusal(
          api.ErrorCode.supplierPaymentPeriodAmountExceedsBalance,
          'supplier_payment.amount_exceeds_balance',
        ),
      );

      await fillAndSubmit(tester);

      expect(key('record_supplier_payment_dialog'), findsOneWidget);
      expect(key('sp_record_refusal'), findsOneWidget);
      expect(
        find.textContaining('El monto supera el saldo de la orden de compra'),
        findsOneWidget,
      );
      expect(find.text('SERVER TEXT'), findsNothing);
      expect(
        tester.widget<TextField>(key('sp_record_amount')).controller!.text,
        '400',
      );
      expect(tester.widget<TextField>(rowField(11080)).controller!.text, '400');
    });

    testWidgets('not_confirmed reads as a payment refusal', (tester) async {
      stubCreate(
        error: aRefusal(
          api.ErrorCode.purchaseOrderPeriodNotConfirmed,
          'purchase_order.not_confirmed',
        ),
      );

      await fillAndSubmit(tester);

      expect(find.textContaining('no acepta pagos'), findsOneWidget);
      expect(find.textContaining('imprimir'), findsNothing);
    });

    testWidgets('a lost connection says the result is unknown', (tester) async {
      stubCreate(error: const AppError.network());

      await fillAndSubmit(tester);

      expect(
        find.textContaining('No sabemos si el pago se registró'),
        findsOneWidget,
      );
    });
  });

  testWidgets('while saving, the dialog cannot be dismissed', (tester) async {
    final gate = Completer<SupplierPayment>();
    when(
      () => h.payments.create(
        supplierId: any(named: 'supplierId'),
        amount: any(named: 'amount'),
        method: any(named: 'method'),
        date: any(named: 'date'),
        reference: any(named: 'reference'),
        comment: any(named: 'comment'),
        facilityId: any(named: 'facilityId'),
        applications: any(named: 'applications'),
      ),
    ).thenAnswer((_) => gate.future);
    await open(tester);
    await pickSupplier(tester);
    await chooseMethod(tester);
    await typeAmount(tester, '1');

    await tester.ensureVisible(key('sp_record_submit'));
    await tester.tap(key('sp_record_submit'));
    await tester.pump();

    final cancel = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Cancelar'),
    );
    expect(cancel.onPressed, isNull);

    gate.complete(payment());
    await tester.pumpAndSettle();
  });

  group('opened from an order', () {
    testWidgets('fixes the supplier and prefills the amount and the order', (
      tester,
    ) async {
      h.stubPayment(payment());
      Future<SupplierPayment?>? result;
      await h.pump(
        tester,
        child: Builder(
          builder: (context) => TextButton(
            key: const Key('open_dialog'),
            onPressed: () => result = showRecordSupplierPaymentDialog(
              context,
              fixedSupplierId: 12,
              prefillOrderId: 11081,
              prefillAmount: dec('580'),
            ),
            child: const Text('abrir'),
          ),
        ),
      );
      await tester.tap(key('open_dialog'));
      await tester.pumpAndSettle();

      // Read-only supplier: no picker field, the name instead.
      expect(
        find.descendant(
          of: key('sp_record_supplier'),
          matching: find.byType(TextField),
        ),
        findsNothing,
      );
      expect(find.text('Ferretera del Norte'), findsOneWidget);
      expect(
        tester.widget<TextField>(key('sp_record_amount')).controller!.text,
        '580',
      );
      expect(tester.widget<TextField>(rowField(11081)).controller!.text, '580');

      await chooseMethod(tester);
      await submit(tester);

      expect(creates.single.applications, [
        (orderId: 11081, amount: dec('580')),
      ]);
      expect((await result)!.id, 501);
    });
  });
}
