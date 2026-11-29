import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/order_applications_block.dart';

import '../../../unit/features/purchases/supplier_payment_fixtures.dart';
import 'supplier_payments_harness.dart';

/// Spec 082 FR-007, FR-008, research R6, R8 (T021).
void main() {
  late SupplierPaymentsHarness h;

  setUp(() => h = SupplierPaymentsHarness());

  final orders = [
    balanceOrder(orderId: 11080, total: '1160.00', balance: '1160.00'),
    balanceOrder(orderId: 11081, total: '580.00', balance: '580.00', day: 5),
  ];

  Future<void> pump(
    WidgetTester tester, {
    Decimal? bound,
    bool boundIsCredit = false,
    Map<int, String> initial = const {},
    List<SupplierBalanceOrder>? rows,
  }) => h.pump(
    tester,
    child: _Host(
      orders: rows ?? orders,
      bound: bound,
      boundIsCredit: boundIsCredit,
      initial: initial,
    ),
  );

  String amountText(WidgetTester tester, int orderId) => tester
      .widget<TextField>(
        find.descendant(
          of: key('sp_order_amount_$orderId'),
          matching: find.byType(TextField),
        ),
      )
      .controller!
      .text;

  testWidgets('lists each order with total, applied and balance', (
    tester,
  ) async {
    await pump(tester, bound: dec('1000'));

    expect(key('sp_orders_table'), findsOneWidget);
    expect(find.text('Aplicar a órdenes'), findsOneWidget);
    expect(find.text(r'$1,160.00'), findsWidgets);
    expect(key('sp_order_balance_11080'), findsOneWidget);
    expect(key('sp_order_balance_11081'), findsOneWidget);
    expect(key('sp_order_amount_11080'), findsOneWidget);
  });

  testWidgets('the footer starts at nothing applied, all as credit', (
    tester,
  ) async {
    await pump(tester, bound: dec('1000'));

    expect(
      tester.widget<Text>(key('sp_orders_footer')).data,
      r'Aplicado $0.00 · Queda como crédito $1,000.00',
    );
  });

  testWidgets('"Aplicar en orden" fills oldest first, each up to its balance', (
    tester,
  ) async {
    await pump(tester, bound: dec('1500'));

    await tester.tap(key('sp_orders_fill'));
    await tester.pumpAndSettle();

    expect(amountText(tester, 11080), '1160');
    expect(amountText(tester, 11081), '340');
    expect(
      tester.widget<Text>(key('sp_orders_footer')).data,
      r'Aplicado $1,500.00 · Queda como crédito $0.00',
    );
  });

  testWidgets('the fill replaces what was typed', (tester) async {
    await pump(tester, bound: dec('100'), initial: {11081: '50'});

    await tester.tap(key('sp_orders_fill'));
    await tester.pumpAndSettle();

    expect(amountText(tester, 11080), '100');
    expect(amountText(tester, 11081), '');
  });

  testWidgets('the fill waits for a valid bound', (tester) async {
    await pump(tester, bound: null);

    expect(
      tester.widget<OutlinedButton>(key('sp_orders_fill')).onPressed,
      isNull,
    );
  });

  testWidgets('an amount above the order balance is refused in its row', (
    tester,
  ) async {
    await pump(tester, bound: dec('5000'));

    await tester.enterText(
      find.descendant(
        of: key('sp_order_amount_11081'),
        matching: find.byType(TextField),
      ),
      '580.01',
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(key('sp_order_error_11081')).data,
      r'#11081 · No puede ser más que el saldo, $580.00.',
    );
    expect(key('sp_order_error_11080'), findsNothing);
  });

  testWidgets('a total above the payment amount is refused in the footer', (
    tester,
  ) async {
    await pump(tester, bound: dec('1000'));

    await tester.enterText(
      find.descendant(
        of: key('sp_order_amount_11080'),
        matching: find.byType(TextField),
      ),
      '1000.01',
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(key('sp_orders_footer')).data,
      'Lo aplicado supera el monto del pago.',
    );
  });

  testWidgets('applying names the credit in the footer error', (tester) async {
    await pump(tester, bound: dec('100'), boundIsCredit: true);

    await tester.enterText(
      find.descendant(
        of: key('sp_order_amount_11080'),
        matching: find.byType(TextField),
      ),
      '101',
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(key('sp_orders_footer')).data,
      'Lo aplicado supera el crédito disponible.',
    );
  });

  testWidgets('more than 50 rows are refused in the footer', (tester) async {
    final many = [
      for (var i = 1; i <= 51; i++)
        balanceOrder(orderId: i, total: '1.00', balance: '1.00', day: 3),
    ];
    await pump(
      tester,
      bound: dec('1000'),
      rows: many,
      initial: {for (final o in many) o.orderId: '1'},
    );

    expect(
      tester.widget<Text>(key('sp_orders_footer')).data,
      'Puedes aplicar a 50 órdenes como máximo por pago.',
    );
  });

  testWidgets('a typed amount shows up in the footer', (tester) async {
    await pump(tester, bound: dec('1000'));

    await tester.enterText(
      find.descendant(
        of: key('sp_order_amount_11080'),
        matching: find.byType(TextField),
      ),
      '250',
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(key('sp_orders_footer')).data,
      r'Aplicado $250.00 · Queda como crédito $750.00',
    );
  });
}

class _Host extends StatefulWidget {
  const _Host({
    required this.orders,
    required this.bound,
    required this.boundIsCredit,
    required this.initial,
  });

  final List<SupplierBalanceOrder> orders;
  final Decimal? bound;
  final bool boundIsCredit;
  final Map<int, String> initial;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late Map<int, String> typed = {...widget.initial};

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: OrderApplicationsBlock(
      orders: widget.orders,
      typed: typed,
      onTypedChanged: (t) => setState(() => typed = t),
      bound: widget.bound,
      boundIsCredit: widget.boundIsCredit,
      keyPrefix: 'sp_',
    ),
  );
}
