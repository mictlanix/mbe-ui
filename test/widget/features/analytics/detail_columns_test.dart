import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_columns.dart';
import 'package:mbe_ui/features/sales/data/sales_order_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/sale.dart';
import 'package:mbe_ui/features/sales/domain/entities/sale_origin.dart';
import 'package:mbe_ui/features/sales/domain/repositories/sales_order_repository.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/features/accounts/accounts_test_access.dart';
import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

class _MockSalesOrderRepository extends Mock implements SalesOrderRepository {}

api.AnalyticsDetailItem _item(
  api.DetailKind kind, {
  int id = 10,
  int? documentId,
  int? warehouse,
  String? cost,
  String? margin,
  Map<String, String?>? figures,
}) => api.AnalyticsDetailItem((b) {
  b
    ..kind = kind
    ..id = id
    ..documentId = documentId
    ..warehouse = warehouse
    ..folio = 'A-$id'
    ..date = DateTime(2026, 12, 2)
    ..productCode = 'P-9'
    ..productName = 'Cemento'
    ..quantity = '2.0000'
    ..amount = '100.00'
    ..cost = cost
    ..margin = margin;
  if (figures != null) b.figures.values.replace(figures);
});

DetailPage _page(
  List<api.AnalyticsDetailItem> items, {
  Map<String, String> sums = const {'amount': '100.00'},
}) => DetailPage(
  asOf: DateTime.utc(2026, 12, 16),
  page: CatalogPage(
    items: items,
    total: items.length,
    pageIndex: 0,
    pageSize: kDetailPageSize,
  ),
  sums: sums,
);

Sale _sale(SaleOrigin origin) => Sale(
  id: 55,
  facility: 3,
  pointSale: 3,
  salesperson: 100,
  customer: 7,
  paymentTerms: PaymentTerms.immediate,
  currency: Currency.mxn,
  exchangeRate: '1',
  promiseDate: DateTime(2026, 12, 2),
  status: SaleStatus.completed,
  subtotal: '100',
  taxTotal: '16',
  total: '116',
  balance: '116',
  date: DateTime(2026, 12, 2),
  dueDate: DateTime(2026, 12, 2),
  priority: Priority.normal,
  origin: origin,
);

void main() {
  late AnalyticsHarness harness;
  setUp(() => harness = AnalyticsHarness());

  /// Pumps the table of [page] for [kind] and returns its column labels.
  Future<List<String>> pumpTable(
    WidgetTester tester,
    api.DetailKind kind,
    DetailPage page, {
    api.DetailFlag? flag,
    bool showAgent = true,
  }) async {
    late List<String> labels;
    await harness.pumpChild(
      tester,
      Consumer(
        builder: (context, ref, _) {
          final columns = detailColumns(
            l10n: AppLocalizations.of(context)!,
            fmt: ref.watch(formattersProvider),
            kind: kind,
            flag: flag,
            page: page,
            showAgent: showAgent,
          );
          labels = [for (final c in columns) c.label];
          return DataTableView<api.AnalyticsDetailItem>(
            shrinkWrap: true,
            rows: page.page.items,
            columns: columns,
          );
        },
      ),
    );
    return labels;
  }

  group('columns per kind (research R13)', () {
    testWidgets('orders: Folio and Fecha lead; Saldo with overdue', (
      tester,
    ) async {
      final labels = await pumpTable(
        tester,
        api.DetailKind.orders,
        _page([_item(api.DetailKind.orders)]),
        flag: api.DetailFlag.overdue,
      );
      expect(labels, [
        'Folio',
        'Fecha',
        'Sucursal',
        'Cliente',
        'Vendedor',
        'Saldo',
      ]);
      expect(find.byKey(const Key('analytics_detail_row_10')), findsOneWidget);
    });

    testWidgets('lines with cost: Costo and Margen', (tester) async {
      final labels = await pumpTable(
        tester,
        api.DetailKind.lines,
        _page(
          [_item(api.DetailKind.lines, cost: '60.00', margin: '40.00')],
          sums: const {'amount': '100.00', 'cost': '60.00', 'margin': '40.00'},
        ),
      );
      expect(labels, [
        'Folio',
        'Fecha',
        'Producto',
        'Cantidad',
        'Ventas brutas',
        'Costo',
        'Margen',
      ]);
      expect(find.text('P-9 Cemento'), findsOneWidget);
    });

    testWidgets('refunds', (tester) async {
      final labels = await pumpTable(
        tester,
        api.DetailKind.refunds,
        _page([_item(api.DetailKind.refunds)]),
      );
      expect(labels, [
        'Folio',
        'Fecha',
        'Sucursal',
        'Cliente',
        'Cantidad',
        'Importe',
      ]);
    });

    testWidgets('stock: Producto leads; a missing figure is a dash; no Valor '
        'without the value figure', (tester) async {
      final labels = await pumpTable(
        tester,
        api.DetailKind.stock,
        _page([
          _item(
            api.DetailKind.stock,
            id: 7,
            warehouse: 2,
            figures: {'on_hand': '3.0000', 'reorder_point': '20.0000'},
          ),
        ]),
      );
      expect(labels, [
        'Producto',
        'Almacén',
        'Existencia',
        'Punto de reorden',
        'Sugerido',
        'Último movimiento',
      ]);
      expect(find.byKey(const Key('analytics_detail_row_7')), findsOneWidget);
      expect(find.text('Almacén #2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      // Sugerido and Último movimiento are missing.
      expect(find.text(emptyValuePlaceholder), findsNWidgets(2));
    });

    testWidgets('stock: Valor when a row has the value figure', (tester) async {
      final labels = await pumpTable(
        tester,
        api.DetailKind.stock,
        _page([
          _item(api.DetailKind.stock, figures: {'value': '1500.00'}),
        ]),
      );
      expect(labels.last, 'Valor');
    });
  });

  group('movements columns (spec 087 research R7)', () {
    testWidgets('Folio and Fecha lead; Origen by the type number; signed '
        'Cantidad', (tester) async {
      final out =
          _item(
            api.DetailKind.movements,
            id: 31,
            warehouse: 2,
            figures: {
              'movement_type': '3',
              'source': 'Warehouse issue',
              'reference': '77',
            },
          ).rebuild(
            (b) => b
              ..amount = null
              ..quantity = '-4.0000',
          );
      final unknown = _item(
        api.DetailKind.movements,
        id: 32,
        warehouse: 2,
        figures: {'movement_type': 'x'},
      ).rebuild((b) => b..amount = null);
      final labels = await pumpTable(
        tester,
        api.DetailKind.movements,
        _page(
          [out, unknown],
          sums: const {
            'quantity': '-2.0000',
            'units_in': '2.0000',
            'units_out': '4.0000',
          },
        ),
      );
      expect(labels, [
        'Folio',
        'Fecha',
        'Origen',
        'Almacén',
        'Producto',
        'Cantidad',
      ]);
      expect(find.byKey(const Key('analytics_detail_row_31')), findsOneWidget);
      expect(find.text('A-31'), findsOneWidget);
      expect(find.text('Salida de almacén'), findsOneWidget);
      // Never the server's source name.
      expect(find.text('Warehouse issue'), findsNothing);
      expect(find.text(emptyValuePlaceholder), findsOneWidget);
      expect(find.text('Almacén #2'), findsNWidgets(2));
      final fmt = harness.container.read(formattersProvider);
      expect(find.text(fmt.display.quantity('-4.0000')), findsOneWidget);
    });

    test('is a built kind', () {
      expect(kBuiltDetailKinds, contains(api.DetailKind.movements));
    });

    test('rows open no document', () {
      expect(
        detailRowsOpen(
          accessFor({}, administrator: true),
          api.DetailKind.movements,
        ),
        isFalse,
      );
    });
  });

  group('payments columns (spec 089 research R4)', () {
    test('is a built kind', () {
      expect(kBuiltDetailKinds, contains(api.DetailKind.payments));
    });

    testWidgets('Folio, Fecha, Cliente, Forma de pago, Sucursal, Importe; '
        'the method by its code, a missing one a dash', (tester) async {
      final labels = await pumpTable(
        tester,
        api.DetailKind.payments,
        paymentsDetailPageFixture(),
        flag: api.DetailFlag.collected,
      );

      expect(labels, [
        'Folio',
        'Fecha',
        'Cliente',
        'Forma de pago',
        'Sucursal',
        'Importe',
      ]);
      expect(find.text('Efectivo'), findsOneWidget);
      expect(find.text('Tarjeta de crédito'), findsOneWidget);
      expect(find.text('Constructora Rivera'), findsOneWidget);
      // The third row has no method, name, date or branch.
      expect(find.text(emptyValuePlaceholder), findsWidgets);
      expect(find.byKey(const Key('analytics_detail_row_500')), findsOne);
    });

    test('rows open the payment with CustomerPayments (8) read', () {
      expect(
        detailRowsOpen(
          accessFor({SystemObject.customerPayments: read}),
          api.DetailKind.payments,
        ),
        isTrue,
      );
      expect(
        detailRowsOpen(
          accessFor({SystemObject.receivedPayments: read}),
          api.DetailKind.payments,
        ),
        isFalse,
      );
    });

    test('a row targets /sales/payments/<document_id>, or the id without '
        'one; none without 8', () async {
      final item = _item(api.DetailKind.payments, id: 500, documentId: 9500);
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          accessControlProvider.overrideWithValue(
            accessFor({SystemObject.customerPayments: read}),
          ),
        ],
      );
      addTearDown(c.dispose);
      expect(
        await c.read(detailRowTargetProvider(item).future),
        '/sales/payments/9500',
      );
      expect(
        await c.read(
          detailRowTargetProvider(
            _item(api.DetailKind.payments, id: 501),
          ).future,
        ),
        '/sales/payments/501',
      );

      final without = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          accessControlProvider.overrideWithValue(
            accessFor({SystemObject.receivedPayments: read}),
          ),
        ],
      );
      addTearDown(without.dispose);
      expect(await without.read(detailRowTargetProvider(item).future), isNull);
    });
  });

  group('commission lines columns (spec 090 research R8)', () {
    api.AnalyticsDetailItem line({
      int id = 700,
      String movement = 'sale',
      String amount = '14.40',
      String? labelName = 'FERRETERÍA',
    }) => api.AnalyticsDetailItem((b) {
      b
        ..kind = api.DetailKind.commissionLines
        ..id = id
        ..documentId = 9000 + id
        ..folio = '5983'
        ..date = DateTime(2026, 8, 31, 14, 16)
        ..salesperson = 17
        ..customerName = 'TRANSPORTES FERMAN'
        ..productCode = 'P-9'
        ..productName = 'DISCO ABRASIVO'
        ..amount = amount;
      b.figures.values.replace({
        'movement': movement,
        'label_name': ?labelName,
        'participation_name': 'CLIENTE VITALICIO',
        'rate': '0.040000',
        'base': '360.00',
        'amount': amount,
      });
    });

    test('is a built kind', () {
      expect(kBuiltDetailKinds, contains(api.DetailKind.commissionLines));
    });

    testWidgets('Pedido, Pagado, Agente, Cliente, Producto, Etiqueta, '
        'Participación, Base, Tasa, Comisión; the figures are the '
        'server\'s', (tester) async {
      final labels = await pumpTable(
        tester,
        api.DetailKind.commissionLines,
        _page([line()], sums: const {'amount': '14.40', 'base': '360.00'}),
      );

      expect(labels, [
        'Pedido',
        'Pagado',
        'Agente',
        'Cliente',
        'Producto',
        'Etiqueta',
        'Participación',
        'Base',
        'Tasa',
        'Comisión',
      ]);
      expect(find.text('5983'), findsOneWidget);
      expect(find.text('FERRETERÍA'), findsOneWidget);
      expect(find.text('CLIENTE VITALICIO'), findsOneWidget);
      expect(find.text(r'$360.00'), findsOneWidget);
      expect(find.text('4.00 %'), findsOneWidget);
      expect(find.text(r'$14.40'), findsOneWidget);
    });

    testWidgets('an agent without 112 has no Agente column', (tester) async {
      final labels = await pumpTable(
        tester,
        api.DetailKind.commissionLines,
        _page([line()]),
        showAgent: false,
      );

      expect(labels, isNot(contains('Agente')));
      expect(labels.first, 'Pedido');
      expect(labels.last, 'Comisión');
    });

    testWidgets('a refund keeps its negative amounts and shows the arrow; a '
        'line with no label reads Sin etiqueta', (tester) async {
      await pumpTable(
        tester,
        api.DetailKind.commissionLines,
        _page([line(movement: 'refund', amount: '-80.00', labelName: null)]),
      );

      expect(find.text(r'-$80.00'), findsOneWidget);
      expect(find.byKey(const Key('analytics_detail_refund_icon')), findsOne);
      expect(find.text('Sin etiqueta'), findsOneWidget);
    });

    test('rows open the sales order with SalesOrders (7) read', () {
      expect(
        detailRowsOpen(
          accessFor({SystemObject.salesOrders: read}),
          api.DetailKind.commissionLines,
        ),
        isTrue,
      );
      expect(
        detailRowsOpen(
          accessFor({SystemObject.commissionsBySalesPerson: read}),
          api.DetailKind.commissionLines,
        ),
        isFalse,
      );
    });
  });

  group('fiscal and purchases kinds (spec 091 research R6)', () {
    api.AnalyticsDetailItem invoice({
      int id = 63955,
      String status = 'stamped',
      String type = 'invoice',
      String? uuid = '2F7130C5-43D3-4A2C-A59E-B7386267FB49',
    }) => api.AnalyticsDetailItem((b) {
      b
        ..kind = api.DetailKind.invoices
        ..id = id
        ..documentId = id
        ..folio = 'A-5275'
        ..date = DateTime(2026, 11, 19, 10, 30)
        ..customerName = 'PÚBLICO EN GENERAL'
        ..amount = '27.59';
      b.figures.values.replace({
        'type': type,
        'status': status,
        'issuer': 'DRA2110148A1',
        'uuid': ?uuid,
        'subtotal': '27.59',
        'vat': '4.41',
        'total': '32.00',
      });
    });

    api.AnalyticsDetailItem unbilled() => api.AnalyticsDetailItem((b) {
      b
        ..kind = api.DetailKind.uninvoicedLines
        ..id = 1086997
        ..documentId = 344219
        ..folio = '20499'
        ..date = DateTime(2026, 11, 19)
        ..customerName = 'PÚBLICO EN GENERAL'
        ..productCode = 'CLASTDCC4MS'
        ..productName = 'CLAVO'
        ..quantity = '1.0000'
        ..amount = '27.59';
      b.figures.values.replace({
        'sold': '1.0000',
        'invoiced': '0.0000',
        'invoiced_amount': '0.00',
      });
    });

    api.AnalyticsDetailItem purchase({String? supplierName = 'DEACERO'}) =>
        api.AnalyticsDetailItem((b) {
          b
            ..kind = api.DetailKind.purchases
            ..id = 88076
            ..documentId = 11093
            ..folio = '11344'
            ..date = DateTime(2026, 11, 28)
            ..productCode = '30733'
            ..productName = 'CLAVO'
            ..quantity = '1.0000'
            ..amount = '30.06';
          b.figures.values.replace({
            'supplier': '86',
            'supplier_name': ?supplierName,
            'unit_price': '30.0600',
            'previous_price': '10.1235',
            'change': '19.9365',
            'change_pct': '1.9693',
            'received': '0.0000',
          });
        });

    test('all three are built kinds', () {
      expect(kBuiltDetailKinds, contains(api.DetailKind.invoices));
      expect(kBuiltDetailKinds, contains(api.DetailKind.uninvoicedLines));
      expect(kBuiltDetailKinds, contains(api.DetailKind.purchases));
    });

    testWidgets('invoices: the server\'s figures, a status chip, mono ids', (
      tester,
    ) async {
      final labels = await pumpTable(
        tester,
        api.DetailKind.invoices,
        _page([invoice()]),
      );

      expect(labels, [
        'Folio',
        'Fecha',
        'Tipo',
        'Estado',
        'Emisor',
        'Cliente',
        'UUID',
        'Subtotal',
        'IVA',
        'Total',
      ]);
      expect(find.text('Factura'), findsOneWidget);
      expect(
        find.byKey(const Key('analytics_detail_status_stamped')),
        findsOne,
      );
      expect(find.text('Timbrado'), findsOneWidget);
      expect(find.text('DRA2110148A1'), findsOneWidget);
      expect(find.text('2F7130C5-43D3-4A2C-A59E-B7386267FB49'), findsOne);
      expect(find.text(r'$27.59'), findsOneWidget);
      expect(find.text(r'$4.41'), findsOneWidget);
      expect(find.text(r'$32.00'), findsOneWidget);
    });

    testWidgets('a cancelled invoice and a credit note read as such', (
      tester,
    ) async {
      await pumpTable(
        tester,
        api.DetailKind.invoices,
        _page([
          invoice(id: 1, status: 'cancelled'),
          invoice(id: 2, type: 'credit_note', uuid: null),
        ]),
      );

      expect(find.text('Cancelado'), findsOneWidget);
      expect(
        find.byKey(const Key('analytics_detail_status_cancelled')),
        findsOne,
      );
      expect(find.text('Nota de crédito'), findsOneWidget);
      // The credit note without a UUID shows a dash there.
      expect(find.text(emptyValuePlaceholder), findsOneWidget);
    });

    testWidgets('unbilled lines: sold, invoiced and the amount', (
      tester,
    ) async {
      final labels = await pumpTable(
        tester,
        api.DetailKind.uninvoicedLines,
        _page([unbilled()]),
      );

      expect(labels, [
        'Folio',
        'Fecha',
        'Cliente',
        'Producto',
        'Vendido',
        'Facturado',
        'Importe',
        'Días',
      ]);
      expect(find.text('20499'), findsOneWidget);
      expect(find.text('CLASTDCC4MS CLAVO'), findsOneWidget);
      expect(find.text(r'$27.59'), findsOneWidget);
    });

    testWidgets('purchase lines: the supplier\'s name, prices and the change '
        'as the server sent it', (tester) async {
      final labels = await pumpTable(
        tester,
        api.DetailKind.purchases,
        _page([purchase()]),
      );

      expect(labels, [
        'Folio',
        'Fecha',
        'Proveedor',
        'Producto',
        'Cantidad',
        'Recibido',
        'P. unitario',
        'P. anterior',
        'Cambio',
        'Importe',
      ]);
      expect(find.text('11344'), findsOneWidget);
      expect(find.text('DEACERO'), findsOneWidget);
      expect(find.text(r'$30.06'), findsNWidgets(2));
      expect(find.text(r'$10.12'), findsOneWidget);
      expect(find.text('196.93 %'), findsOneWidget);
    });

    testWidgets('a purchase line without a supplier name shows a dash', (
      tester,
    ) async {
      await pumpTable(
        tester,
        api.DetailKind.purchases,
        _page([purchase(supplierName: null)]),
      );
      expect(find.text('DEACERO'), findsNothing);
      expect(find.text(emptyValuePlaceholder), findsOneWidget);
    });

    test('rows open with the right of their document', () {
      bool opens(api.DetailKind k, Map<SystemObject, int> g) =>
          detailRowsOpen(accessFor(g), k);
      expect(
        opens(api.DetailKind.invoices, {SystemObject.fiscalDocuments: read}),
        isTrue,
      );
      expect(
        opens(api.DetailKind.invoices, {
          SystemObject.fiscalDocumentsReport: read,
        }),
        isFalse,
      );
      expect(
        opens(api.DetailKind.uninvoicedLines, {SystemObject.salesOrders: read}),
        isTrue,
      );
      expect(
        opens(api.DetailKind.purchases, {SystemObject.purchasesOrders: read}),
        isTrue,
      );
      expect(opens(api.DetailKind.purchases, {}), isFalse);
    });

    test('row targets: the fiscal document and the purchase order', () async {
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          accessControlProvider.overrideWithValue(
            accessFor({
              SystemObject.fiscalDocuments: read,
              SystemObject.purchasesOrders: read,
            }),
          ),
        ],
      );
      addTearDown(c.dispose);
      expect(
        await c.read(detailRowTargetProvider(invoice(id: 7)).future),
        '/invoicing/fiscal-documents/7',
      );
      expect(
        await c.read(detailRowTargetProvider(purchase()).future),
        '/purchases/orders/11093',
      );
    });
  });

  group('cost columns (FR-014)', () {
    testWidgets('absent when the sums lack cost', (tester) async {
      final labels = await pumpTable(
        tester,
        api.DetailKind.lines,
        _page([_item(api.DetailKind.lines)]),
      );
      expect(labels, isNot(contains('Costo')));
      expect(labels, isNot(contains('Margen')));
      expect(find.text(emptyValuePlaceholder), findsNothing);
    });

    testWidgets('a null cost shows a dash only where the column exists', (
      tester,
    ) async {
      await pumpTable(
        tester,
        api.DetailKind.lines,
        _page(
          [_item(api.DetailKind.lines, margin: '40.00')],
          sums: const {'amount': '100.00', 'cost': '60.00', 'margin': '40.00'},
        ),
      );
      expect(find.text('Costo'), findsOneWidget);
      expect(find.text(emptyValuePlaceholder), findsOneWidget);
    });
  });

  group('row targets (FR-021)', () {
    late _MockSalesOrderRepository orders;
    setUp(() => orders = _MockSalesOrderRepository());

    ProviderContainer container(Map<SystemObject, int> grants) {
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          salesOrderRepositoryProvider.overrideWithValue(orders),
          accessControlProvider.overrideWithValue(accessFor(grants)),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    const salesAndPos = {
      SystemObject.salesOrders: read,
      SystemObject.pos: read,
    };

    test('a back-office order opens in Pedidos', () async {
      when(
        () => orders.getById(saleId: 55),
      ).thenAnswer((_) async => _sale(SaleOrigin.backOffice));
      final target = await container(salesAndPos).read(
        detailRowTargetProvider(_item(api.DetailKind.orders, id: 55)).future,
      );
      expect(target, '/sales/orders/55');
    });

    test('a register sale opens in the register', () async {
      when(
        () => orders.getById(saleId: 55),
      ).thenAnswer((_) async => _sale(SaleOrigin.pointOfSale));
      final target = await container(salesAndPos).read(
        detailRowTargetProvider(_item(api.DetailKind.orders, id: 55)).future,
      );
      expect(target, '/sales/pos/55');
    });

    test("a line opens its order, by document_id", () async {
      when(
        () => orders.getById(saleId: 55),
      ).thenAnswer((_) async => _sale(SaleOrigin.backOffice));
      final target = await container(salesAndPos).read(
        detailRowTargetProvider(
          _item(api.DetailKind.lines, id: 901, documentId: 55),
        ).future,
      );
      expect(target, '/sales/orders/55');
    });

    test('a refund opens with CustomerRefunds (22) read only', () async {
      final item = _item(api.DetailKind.refunds, id: 7);
      expect(
        await container({
          SystemObject.customerRefunds: read,
        }).read(detailRowTargetProvider(item).future),
        '/sales/refunds/7',
      );
      expect(
        await container({
          SystemObject.salesOrders: read,
        }).read(detailRowTargetProvider(item).future),
        isNull,
      );
    });

    test('a stock row has no target', () async {
      final c = container(salesAndPos);
      expect(
        await c.read(
          detailRowTargetProvider(_item(api.DetailKind.stock)).future,
        ),
        isNull,
      );
      expect(
        detailRowsOpen(c.read(accessControlProvider), api.DetailKind.stock),
        isFalse,
      );
      verifyNever(() => orders.getById(saleId: any(named: 'saleId')));
    });
  });
}
