import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/features/inventory/domain/entities/inventory_document_status.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/purchase_order.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/supplier_payment_repository.dart';

import '../../../unit/features/purchases/purchase_order_fixtures.dart';
import '../../../unit/features/purchases/supplier_payment_fixtures.dart';
import 'purchases_harness.dart';
import 'supplier_payments_harness.dart' as sp;

/// Spec 082 US5, FR-015, FR-016, research R10, R13 (T030–T032): an order's
/// Pagos section, on the confirmed order's detail.
void main() {
  late PurchasesHarness h;
  late sp.MockSupplierPaymentRepository payments;
  var sectionLoads = 0;

  setUpAll(() {
    registerFallbackValue(Decimal.zero);
    registerFallbackValue(<ApplicationRequest>[]);
  });

  void stubOrderPayments(PurchaseOrderPayments p) {
    when(() => payments.orderPayments(310)).thenAnswer((_) async {
      sectionLoads++;
      return p;
    });
  }

  setUp(() {
    h = PurchasesHarness();
    payments = sp.MockSupplierPaymentRepository();
    sectionLoads = 0;
    stubOrderPayments(orderPayments());
    when(() => payments.supplierBalance(12)).thenAnswer(
      (_) async => supplierBalance(
        orders: [balanceOrder(orderId: 310, balance: '760.00')],
      ),
    );
  });

  final confirmed = anOrder(status: InventoryDocumentStatus.completed);

  List<Override> overrides() => [
    supplierPaymentRepositoryProvider.overrideWithValue(payments),
  ];

  Future<GoRouter> pump(
    WidgetTester tester, {
    PurchaseOrder? order,
    int paymentRights = 15,
  }) => h.pumpOrder(
    tester,
    order ?? confirmed,
    who: sp.SupplierPaymentsHarness.user(
      paymentRights: paymentRights,
      orderRights: 15,
    ),
    extraOverrides: overrides(),
  );

  String shown(WidgetTester tester, String k) =>
      tester.widget<Text>(key(k)).data!;

  testWidgets('a counting order shows total, paid, balance and its '
      'applications, with a link to the payment', (tester) async {
    await pump(tester);

    expect(key('po_payments_section'), findsOneWidget);
    expect(shown(tester, 'po_payments_total'), r'$1,160.00');
    expect(shown(tester, 'po_payments_paid'), r'$400.00');
    expect(shown(tester, 'po_payments_balance'), r'$760.00');
    expect(key('sp_link_501'), findsOneWidget);
    expect(find.text(r'$400.00'), findsWidgets);
    expect(key('po_payments_record'), findsOneWidget);
    expect(key('po_payments_apply_credit'), findsOneWidget);
  });

  testWidgets('the Payment column and its link sit at the leading edge '
      '(#461)', (tester) async {
    await pump(tester);

    final header = find.descendant(
      of: key('po_payments_table'),
      matching: find.text('Pago'),
    );
    final number = find.descendant(
      of: key('sp_link_501'),
      matching: find.text('501'),
    );
    expect(
      tester.getTopLeft(number).dx,
      closeTo(tester.getTopLeft(header).dx, 0.5),
    );
  });

  testWidgets('total equals paid plus balance, to the cent (SC-002)', (
    tester,
  ) async {
    final p = orderPayments();
    expect(p.total, p.applied + p.balance!);

    await pump(tester);

    expect(shown(tester, 'po_payments_total'), r'$1,160.00');
  });

  testWidgets('an order confirmed before the cutoff says it carries no '
      'balance, with no actions', (tester) async {
    stubOrderPayments(orderPayments(counts: false));

    await pump(tester);

    expect(key('po_payments_not_counting'), findsOneWidget);
    expect(
      find.text(
        'Esta orden se confirmó antes del inicio de saldos; no lleva saldo '
        'en el sistema.',
      ),
      findsOneWidget,
    );
    expect(key('po_payments_record'), findsNothing);
    expect(key('po_payments_apply_credit'), findsNothing);
  });

  testWidgets('with no cutoff set, it says there is no cutoff yet', (
    tester,
  ) async {
    stubOrderPayments(orderPayments(counts: false));
    when(
      () => payments.supplierBalance(12),
    ).thenAnswer((_) async => supplierBalance(withCutoff: false));

    await pump(tester);

    expect(
      find.text(
        'Aún no hay fecha de corte de saldos; esta orden no lleva saldo en '
        'el sistema.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('while the supplier balance loads, no cutoff message shows '
      '(#414)', (tester) async {
    stubOrderPayments(orderPayments(counts: false));
    final pending = Completer<SupplierBalance>();
    when(() => payments.supplierBalance(12)).thenAnswer((_) => pending.future);

    await pump(tester);

    expect(find.byType(InfoBanner), findsNothing);

    pending.complete(supplierBalance(withCutoff: false));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Aún no hay fecha de corte de saldos; esta orden no lleva saldo en '
        'el sistema.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a failed balance read gives the neutral message (#414)', (
    tester,
  ) async {
    stubOrderPayments(orderPayments(counts: false));
    when(
      () => payments.supplierBalance(12),
    ).thenThrow(const AppError.network());

    await pump(tester);

    expect(
      find.text('Esta orden no lleva saldo en el sistema.'),
      findsOneWidget,
    );
  });

  testWidgets('a fully paid order offers no payment action', (tester) async {
    stubOrderPayments(orderPayments(balance: '0.00'));

    await pump(tester);

    expect(shown(tester, 'po_payments_balance'), r'$0.00');
    expect(key('po_payments_record'), findsNothing);
    expect(key('po_payments_apply_credit'), findsNothing);
    expect(key('sp_link_501'), findsOneWidget);
  });

  testWidgets('an order with no payments says so', (tester) async {
    stubOrderPayments(
      PurchaseOrderPayments(
        orderId: 310,
        supplierId: 12,
        counts: true,
        total: Decimal.zero,
        applied: Decimal.zero,
        balance: Decimal.zero,
        applications: const [],
      ),
    );

    await pump(tester);

    expect(key('po_payments_empty'), findsOneWidget);
  });

  testWidgets('a load failure stays in the section, with a retry, and the '
      'order still renders', (tester) async {
    when(() => payments.orderPayments(310)).thenThrow(const AppError.server());

    await pump(tester);

    expect(key('po_payments_error'), findsOneWidget);
    expect(find.text('Ferretera del Norte'), findsWidgets);

    stubOrderPayments(orderPayments());
    await tester.tap(key('po_payments_retry'));
    await tester.pumpAndSettle();

    expect(key('po_payments_total'), findsOneWidget);
  });

  testWidgets('no Read on 21: no section', (tester) async {
    await pump(tester, paymentRights: 0);

    expect(key('po_payments_section'), findsNothing);
    verifyNever(() => payments.orderPayments(any()));
  });

  for (final status in [
    InventoryDocumentStatus.draft,
    InventoryDocumentStatus.cancelled,
  ]) {
    testWidgets('a ${status.name} order has no section', (tester) async {
      await pump(tester, order: anOrder(status: status));

      expect(key('po_payments_section'), findsNothing);
      verifyNever(() => payments.orderPayments(any()));
    });
  }

  testWidgets('Create alone records but does not apply credit', (tester) async {
    await pump(tester, paymentRights: 3);

    expect(key('po_payments_record'), findsOneWidget);
    expect(key('po_payments_apply_credit'), findsNothing);
  });

  testWidgets('Update alone applies credit but does not record', (
    tester,
  ) async {
    await pump(tester, paymentRights: 6);

    expect(key('po_payments_record'), findsNothing);
    expect(key('po_payments_apply_credit'), findsOneWidget);
  });

  testWidgets('no credit held: no Aplicar saldo a favor', (tester) async {
    when(
      () => payments.supplierBalance(12),
    ).thenAnswer((_) async => supplierBalance(payments: const []));

    await pump(tester);

    expect(key('po_payments_apply_credit'), findsNothing);
    expect(key('po_payments_record'), findsOneWidget);
  });

  group('Registrar pago from the order', () {
    testWidgets('fixes the supplier, prefills the balance, stays on the '
        'order and refreshes the section', (tester) async {
      when(
        () => payments.create(
          supplierId: any(named: 'supplierId'),
          amount: any(named: 'amount'),
          method: any(named: 'method'),
          date: any(named: 'date'),
          reference: any(named: 'reference'),
          comment: any(named: 'comment'),
          facilityId: any(named: 'facilityId'),
          applications: any(named: 'applications'),
        ),
      ).thenAnswer((_) async {
        stubOrderPayments(orderPayments(balance: '0.00'));
        return payment();
      });
      final router = await pump(tester);
      expect(sectionLoads, 1);

      await tester.tap(key('po_payments_record'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(key('sp_record_amount')).controller!.text,
        '760',
      );
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: key('sp_order_amount_310'),
                matching: find.byType(TextField),
              ),
            )
            .controller!
            .text,
        '760',
      );

      await tester.tap(key('sp_record_method'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transferencia electrónica de fondos').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(key('sp_record_submit'));
      await tester.tap(key('sp_record_submit'));
      await tester.pumpAndSettle();

      expect(key('record_supplier_payment_dialog'), findsNothing);
      expect(find.text('Pago registrado.'), findsOneWidget);
      expect(router.state.uri.path, '/purchases/orders/310');
      expect(sectionLoads, 2, reason: 'the section reloaded');
      expect(shown(tester, 'po_payments_balance'), r'$0.00');
    });
  });

  group('Aplicar saldo a favor', () {
    testWidgets('lists the supplier credit, prefills the most that fits and '
        'applies it to this order', (tester) async {
      when(() => payments.apply(501, any())).thenAnswer((_) async {
        stubOrderPayments(orderPayments(balance: '160.00'));
        return payment();
      });
      await pump(tester);

      await tester.tap(key('po_payments_apply_credit'));
      await tester.pumpAndSettle();

      expect(key('apply_credit_to_order_dialog'), findsOneWidget);
      expect(key('sp_credit_option_501'), findsOneWidget);
      expect(
        tester.widget<TextField>(key('sp_credit_amount')).controller!.text,
        '600',
        reason: 'the smaller of the credit 600 and the balance 760',
      );

      await tester.tap(key('sp_credit_submit'));
      await tester.pumpAndSettle();

      final sent =
          verify(() => payments.apply(501, captureAny())).captured.single
              as List<ApplicationRequest>;
      expect(sent, [(orderId: 310, amount: Decimal.parse('600.00'))]);
      expect(key('apply_credit_to_order_dialog'), findsNothing);
      expect(find.text('Pago aplicado a 1 orden.'), findsOneWidget);
      expect(shown(tester, 'po_payments_balance'), r'$160.00');
    });

    testWidgets('an amount above the maximum is refused', (tester) async {
      await pump(tester);
      await tester.tap(key('po_payments_apply_credit'));
      await tester.pumpAndSettle();

      await tester.enterText(key('sp_credit_amount'), '600.01');
      await tester.pumpAndSettle();

      expect(
        tester.widget<FilledButton>(key('sp_credit_submit')).onPressed,
        isNull,
      );
    });
  });
}
