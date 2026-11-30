import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_orders_table.dart';

import '../../../unit/features/accounts/payables_fixtures.dart';
import 'payables_harness.dart';

void main() {
  late PayablesHarness harness;
  setUp(() => harness = PayablesHarness());

  Future<void> pumpTable(
    WidgetTester tester,
    List<OpenDocument> orders, {
    ValueChanged<OpenDocument>? onOpen,
    ValueChanged<OpenDocument>? onApply,
    bool Function(OpenDocument)? canApply,
    Size surface = const Size(1400, 1000),
  }) => harness.pumpChild(
    tester,
    PayableOrdersTable(
      orders: orders,
      onOpen: onOpen,
      onApply: onApply,
      canApply: canApply,
    ),
    surface: surface,
  );

  String text(WidgetTester tester, String k) =>
      tester.widget<Text>(key(k)).data!;

  testWidgets('shows the order as the server gives it, never recomputed', (
    tester,
  ) async {
    await pumpTable(tester, [domainOrder(applied: '80000.00')]);

    // A purchase order has no serial or facility: its number is its id.
    expect(tester.widget<RecordIdText>(key('payable_order_412')).text, '412');
    expect(find.text('2027-01-10'), findsOneWidget);
    expect(text(tester, 'payable_order_due_412'), '2027-02-14');
    expect(text(tester, 'payable_order_days_412'), '12 (1–30)');
    expect(find.text('CEN-88'), findsOneWidget);
    expect(text(tester, 'payable_order_total_412'), contains('220,000.00'));
    expect(text(tester, 'payable_order_deductions_412'), contains('0.00'));
    expect(text(tester, 'payable_order_applied_412'), contains('80,000.00'));
    expect(text(tester, 'payable_order_balance_412'), contains('220,000.00'));
  });

  testWidgets('there is no facility, salesperson or invoice column', (
    tester,
  ) async {
    await pumpTable(tester, [domainOrder()]);

    expect(find.text('Suc.'), findsNothing);
    expect(find.text('Vendedor'), findsNothing);
    expect(find.text('Facturas'), findsNothing);
    expect(find.text('Folio'), findsNothing);
    expect(find.text('Orden'), findsOneWidget);
    expect(find.text('Recepciones'), findsOneWidget);
  });

  testWidgets('an order with no confirmed receipt reads "Sin recepción", '
      '0 days and "Al corriente"', (tester) async {
    await pumpTable(tester, [domainOrder(id: 447, noReceipt: true)]);

    expect(text(tester, 'payable_order_due_447'), 'Sin recepción');
    expect(text(tester, 'payable_order_days_447'), '0 (Al corriente)');
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('several receipts are listed together', (tester) async {
    await pumpTable(tester, [
      domainOrder(
        linked: const [
          LinkedDocumentRef(id: 95, label: 'CEN-95'),
          LinkedDocumentRef(id: 14, label: 'SUR-14'),
        ],
      ),
    ]);

    expect(find.text('CEN-95, SUR-14'), findsOneWidget);
  });

  testWidgets('an unknown bucket is shown as the server sent it', (
    tester,
  ) async {
    await pumpTable(tester, [
      domainOrder(bucket: AgingBucket.unknown).copyWith(bucketWire: '120+'),
    ]);

    expect(text(tester, 'payable_order_days_412'), '12 (120+)');
  });

  testWidgets('a non-peso order shows its currency beside each figure', (
    tester,
  ) async {
    await pumpTable(tester, [domainOrder().copyWith(currency: Currency.usd)]);

    expect(text(tester, 'payable_order_balance_412'), endsWith(' USD'));
  });

  group('opening the order', () {
    testWidgets('the number is plain text without onOpen', (tester) async {
      await pumpTable(tester, [domainOrder()]);

      expect(key('payable_order_link_412'), findsNothing);
      expect(key('payable_order_412'), findsOneWidget);
    });

    testWidgets('with onOpen the number is a link that reports its order', (
      tester,
    ) async {
      OpenDocument? opened;
      await pumpTable(tester, [domainOrder()], onOpen: (d) => opened = d);

      await tester.tap(key('payable_order_link_412'));
      await tester.pump();

      expect(opened?.id, 412);
    });
  });

  group('⊕ Aplicar pago', () {
    testWidgets('there is no ⊕ without onApply', (tester) async {
      await pumpTable(tester, [domainOrder()]);

      expect(key('payable_order_apply_412'), findsNothing);
    });

    testWidgets('with onApply every order has one, and a tap reports it', (
      tester,
    ) async {
      final applied = <int>[];
      await pumpTable(tester, [
        domainOrder(),
        domainOrder(id: 431),
      ], onApply: (d) => applied.add(d.id));

      await tester.tap(key('payable_order_apply_431'));
      await tester.pump();

      expect(key('payable_order_apply_412'), findsOneWidget);
      expect(applied, [431]);
    });

    testWidgets('canApply hides the ⊕ on the orders it refuses', (
      tester,
    ) async {
      await pumpTable(
        tester,
        [domainOrder(), domainOrder(id: 431)],
        onApply: (_) {},
        canApply: (d) => d.id == 431,
      );

      expect(key('payable_order_apply_412'), findsNothing);
      expect(key('payable_order_apply_431'), findsOneWidget);
    });
  });

  testWidgets('the compact tier keeps number, due date, days, balance and ⊕', (
    tester,
  ) async {
    await pumpTable(
      tester,
      [domainOrder()],
      onApply: (_) {},
      surface: const Size(400, 900),
    );

    expect(tester.takeException(), isNull);
    expect(key('payable_order_412'), findsOneWidget);
    expect(key('payable_order_due_412'), findsOneWidget);
    expect(key('payable_order_days_412'), findsOneWidget);
    expect(key('payable_order_balance_412'), findsOneWidget);
    expect(key('payable_order_apply_412'), findsOneWidget);
    expect(key('payable_order_total_412'), findsNothing);
    expect(find.text('Recepciones'), findsNothing);
  });
}
