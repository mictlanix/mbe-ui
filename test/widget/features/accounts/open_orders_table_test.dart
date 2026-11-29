import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/open_orders_table.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_link_providers.dart'
    show orderLinkTargetProvider;

import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  const reader = {SystemObject.accountsReceivable: 2};
  const employeesReader = {
    SystemObject.accountsReceivable: 2,
    SystemObject.employees: 2,
  };

  Future<void> pumpTable(
    WidgetTester tester,
    List<OpenDocument> orders, {
    Map<SystemObject, int> rights = reader,
    ValueChanged<OpenDocument>? onApply,
    bool Function(OpenDocument)? canApply,
    Size surface = const Size(1400, 1000),
    String? Function(int id)? linkTarget,
  }) => harness.pumpChild(
    tester,
    OpenOrdersTable(orders: orders, onApply: onApply, canApply: canApply),
    who: ReceivablesHarness.user(rights: rights),
    surface: surface,
    extraOverrides: [
      employeeDisplayNameProvider.overrideWith(
        (ref, id) async => 'Empleado $id',
      ),
      orderLinkTargetProvider.overrideWith(
        (ref, id) async => linkTarget?.call(id),
      ),
    ],
  );

  String text(WidgetTester tester, String k) =>
      tester.widget<Text>(key(k)).data!;

  testWidgets('shows the order as the server gives it, never recomputed', (
    tester,
  ) async {
    await pumpTable(tester, [domainDocument()], rights: employeesReader);

    expect(text(tester, 'receivable_order_881'), 'CEN-881');
    expect(find.text('2026-08-14'), findsOneWidget);
    expect(find.text('2026-09-13'), findsOneWidget);
    expect(text(tester, 'receivable_order_days_881'), '77 (61–90)');
    expect(find.text('CEN'), findsOneWidget);
    expect(find.text('Empleado 3'), findsOneWidget);
    expect(find.text('A-1204'), findsOneWidget);
    expect(text(tester, 'receivable_order_total_881'), contains('20,000.00'));
    expect(text(tester, 'receivable_order_deductions_881'), contains('0.00'));
    expect(text(tester, 'receivable_order_applied_881'), contains('10,000.00'));
    expect(text(tester, 'receivable_order_balance_881'), contains('10,000.00'));
  });

  testWidgets('several invoices are listed together', (tester) async {
    await pumpTable(tester, [
      domainDocument().copyWith(
        linked: const [
          LinkedDocumentRef(id: 1, label: 'A-1290'),
          LinkedDocumentRef(id: 2, label: 'A-1291'),
        ],
      ),
    ]);

    expect(find.text('A-1290, A-1291'), findsOneWidget);
  });

  testWidgets('an order with no invoice, no due date and no facility reads '
      '"—"', (tester) async {
    await pumpTable(tester, [
      domainDocument(
        facilityCode: null,
        serial: null,
      ).copyWith(linked: const [], dueDate: null, salespersonId: null),
    ]);

    expect(text(tester, 'receivable_order_881'), '#881');
    expect(find.text('—'), findsNWidgets(4));
  });

  testWidgets('an unknown bucket is shown as the server sent it', (
    tester,
  ) async {
    await pumpTable(tester, [
      domainDocument(bucket: AgingBucket.unknown).copyWith(bucketWire: '120+'),
    ]);

    expect(text(tester, 'receivable_order_days_881'), '77 (120+)');
  });

  testWidgets('a dollar order shows its currency beside each figure', (
    tester,
  ) async {
    await pumpTable(tester, [domainDocument(currency: Currency.usd)]);

    expect(text(tester, 'receivable_order_balance_881'), endsWith(' USD'));
    expect(text(tester, 'receivable_order_total_881'), endsWith(' USD'));
  });

  group('the salesperson', () {
    testWidgets('a user without Employees read sees "—", never the id', (
      tester,
    ) async {
      await pumpTable(tester, [domainDocument()]);

      expect(find.text('Empleado 3'), findsNothing);
      expect(find.text('3'), findsNothing);
      expect(find.text('—'), findsOneWidget);
    });

    testWidgets('the server\'s own name wins over the lookup', (tester) async {
      await pumpTable(tester, [
        domainDocument(salespersonName: 'Laura Paz'),
      ], rights: employeesReader);

      expect(find.text('Laura Paz'), findsOneWidget);
      expect(find.text('Empleado 3'), findsNothing);
    });

    testWidgets('the server\'s name shows even without Employees read', (
      tester,
    ) async {
      await pumpTable(tester, [domainDocument(salespersonName: 'Laura Paz')]);

      expect(find.text('Laura Paz'), findsOneWidget);
    });
  });

  group('the folio', () {
    testWidgets('is a link where the order can be opened, and opens it', (
      tester,
    ) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                Scaffold(body: OpenOrdersTable(orders: [domainDocument()])),
          ),
          GoRoute(
            path: '/sales/orders/:id',
            builder: (_, s) => Text('order ${s.pathParameters['id']}'),
          ),
        ],
      );
      await harness.pumpRouter(
        tester,
        router,
        who: ReceivablesHarness.user(rights: reader),
        extraOverrides: [
          orderLinkTargetProvider.overrideWith(
            (ref, id) async => '/sales/orders/$id',
          ),
        ],
      );

      expect(key('receivable_order_link_881'), findsOneWidget);
      await tester.tap(key('receivable_order_link_881'));
      await tester.pumpAndSettle();

      expect(currentRouteUri(router).path, '/sales/orders/881');
    });

    testWidgets('is plain text where there is nowhere to open it', (
      tester,
    ) async {
      await pumpTable(tester, [domainDocument()], linkTarget: (_) => null);

      expect(key('receivable_order_link_881'), findsNothing);
      expect(find.text('CEN-881'), findsOneWidget);
    });
  });

  group('the apply icon', () {
    testWidgets('is absent without a callback', (tester) async {
      await pumpTable(tester, [domainDocument()]);

      expect(key('receivable_apply_881'), findsNothing);
      expect(find.byIcon(Icons.add_circle_outline), findsNothing);
    });

    testWidgets('calls back with its own order', (tester) async {
      final applied = <OpenDocument>[];
      await pumpTable(tester, [
        domainDocument(),
        domainDocument(id: 882, serial: 882),
      ], onApply: applied.add);

      await tester.tap(key('receivable_apply_882'));
      await tester.pump();

      expect(applied.map((d) => d.id), [882]);
    });

    testWidgets('is empty on an order the screen refuses it for', (
      tester,
    ) async {
      await pumpTable(
        tester,
        [domainDocument(), domainDocument(id: 882, serial: 882)],
        onApply: (_) {},
        canApply: (d) => d.id == 881,
      );

      expect(key('receivable_apply_881'), findsOneWidget);
      expect(key('receivable_apply_882'), findsNothing);
    });

    testWidgets('is the only icon on the row', (tester) async {
      await pumpTable(tester, [domainDocument()], onApply: (_) {});

      expect(find.byType(IconButton), findsOneWidget);
      expect(find.byIcon(Icons.edit), findsNothing);
      expect(find.byIcon(Icons.visibility), findsNothing);
    });
  });

  testWidgets('the compact tier keeps folio, due date, days, balance and the '
      'apply icon', (tester) async {
    await pumpTable(
      tester,
      [domainDocument()],
      onApply: (_) {},
      surface: const Size(400, 900),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Folio'), findsOneWidget);
    expect(find.text('Vence'), findsOneWidget);
    expect(find.text('Días'), findsOneWidget);
    expect(find.text('Saldo'), findsOneWidget);
    expect(find.text('Fecha'), findsNothing);
    expect(find.text('Vendedor'), findsNothing);
    expect(find.text('Facturas'), findsNothing);
    expect(find.text('Total'), findsNothing);
    expect(key('receivable_apply_881'), findsOneWidget);
  });
}
