import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/reports/reports_screen.dart';

import 'analytics_harness.dart';

/// Spec 091 T029: the Fiscal y proveedores group of Reportes.
void main() {
  late AnalyticsHarness harness;
  Uri? pushed;

  setUp(() {
    harness = AnalyticsHarness();
    pushed = null;
  });

  Future<void> pump(WidgetTester tester, User who) => harness.pumpRouter(
    tester,
    location: analyticsReportsPath,
    who: who,
    surface: const Size(1280, 6000),
    routes: [
      GoRoute(
        path: analyticsReportsPath,
        builder: (_, state) =>
            Scaffold(body: ReportsScreen(query: ListQuery.fromUri(state.uri))),
      ),
      for (final path in [
        analyticsFiscalPath,
        analyticsDetailPath,
        analyticsExplorePath,
      ])
        GoRoute(
          path: path,
          builder: (_, state) {
            pushed = state.uri;
            return const Scaffold(body: Text('destino'));
          },
        ),
    ],
  );

  /// The report ids shown in the group, top to bottom.
  List<String> items(WidgetTester tester) => [
    for (final tile in tester.widgetList<ListTile>(
      find.descendant(
        of: key('reports_group_fiscal'),
        matching: find.byType(ListTile),
      ),
    ))
      (tile.key! as ValueKey<String>).value.replaceFirst('reports_item_', ''),
  ];

  User with_(Map<SystemObject, int> rights) =>
      AnalyticsHarness.user(rights: rights);

  testWidgets('an administrator sees the group with its entries', (
    tester,
  ) async {
    await pump(tester, AnalyticsHarness.admin());

    expect(find.text('Fiscal y proveedores'), findsOne);
    expect(
      items(tester),
      containsAll([
        'fiscal_month',
        'fiscal_documents',
        'uninvoiced_sales',
        'purchases_by_supplier',
      ]),
    );
  });

  testWidgets('a fiscal-documents reader gets Facturación and the documents, '
      'not Compras', (tester) async {
    await pump(tester, with_({SystemObject.fiscalDocuments: 2}));

    final shown = items(tester);
    expect(shown, containsAll(['fiscal_month', 'fiscal_documents']));
    expect(shown, isNot(contains('purchases_by_supplier')));
    expect(shown, isNot(contains('products_by_supplier')));
  });

  testWidgets('a purchases reader gets Compras, not the fiscal entries', (
    tester,
  ) async {
    await pump(tester, with_({SystemObject.purchasesOrders: 2}));

    final shown = items(tester);
    expect(shown, contains('purchases_by_supplier'));
    expect(shown, isNot(contains('fiscal_month')));
    expect(shown, isNot(contains('fiscal_documents')));
  });

  testWidgets('no fiscal or purchases right: no group', (tester) async {
    await pump(tester, with_({SystemObject.customers: 2}));
    expect(key('reports_group_fiscal'), findsNothing);
  });

  testWidgets('Facturación del mes opens the page', (tester) async {
    await pump(tester, AnalyticsHarness.admin());
    await tester.tap(key('reports_item_fiscal_month'));
    await tester.pumpAndSettle();
    expect(pushed?.path, analyticsFiscalPath);
  });

  testWidgets('Compras por proveedor opens the page grouped by supplier', (
    tester,
  ) async {
    await pump(tester, AnalyticsHarness.admin());
    await tester.tap(key('reports_item_purchases_by_supplier'));
    await tester.pumpAndSettle();
    expect(pushed?.path, analyticsFiscalPath);
    expect(pushed?.queryParameters['agrupar'], 'proveedor');
  });

  testWidgets('Documentos fiscales opens the invoices drill-down', (
    tester,
  ) async {
    await pump(tester, AnalyticsHarness.admin());
    await tester.tap(key('reports_item_fiscal_documents'));
    await tester.pumpAndSettle();
    expect(pushed?.path, analyticsDetailPath);
    expect(pushed?.queryParameters['kind'], 'invoices');
  });

  testWidgets('Ventas sin facturar opens the unbilled lines drill-down', (
    tester,
  ) async {
    await pump(tester, AnalyticsHarness.admin());
    await tester.tap(key('reports_item_uninvoiced_sales'));
    await tester.pumpAndSettle();
    expect(pushed?.path, analyticsDetailPath);
    expect(pushed?.queryParameters['kind'], 'uninvoiced_lines');
  });
}
