import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/reports/reports_screen.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/supplier_repository.dart';

import 'analytics_harness.dart';

class _MockSupplierRepository extends Mock implements SupplierRepository {}

/// Spec 091 (T023, T024): Productos por proveedor asks for a supplier, then
/// opens the Products list filtered by it.
void main() {
  late AnalyticsHarness harness;
  late _MockSupplierRepository suppliers;
  Uri? products;

  setUp(() {
    harness = AnalyticsHarness();
    products = null;
    suppliers = _MockSupplierRepository();
    when(
      () => suppliers.list(
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const SupplierListResult(
        items: [
          SupplierListItem(
            supplierId: 86,
            code: 'S-86',
            name: 'DEACERO, S.A. DE C.V.',
          ),
        ],
        total: 1,
      ),
    );
  });

  User who([Map<SystemObject, int> rights = const {}]) =>
      AnalyticsHarness.user(rights: {...AnalyticsHarness.salesOnly, ...rights});

  Future<GoRouter> pump(WidgetTester tester, User user) => harness.pumpRouter(
    tester,
    location: analyticsReportsPath,
    who: user,
    surface: const Size(1280, 2400),
    extraOverrides: [supplierRepositoryProvider.overrideWithValue(suppliers)],
    routes: [
      GoRoute(
        path: analyticsReportsPath,
        builder: (_, state) =>
            Scaffold(body: ReportsScreen(query: ListQuery.fromUri(state.uri))),
      ),
      GoRoute(
        path: '/products',
        builder: (_, state) {
          products = state.uri;
          return const Scaffold(body: Text('productos'));
        },
      ),
    ],
  );

  const rights = {
    SystemObject.products: 2,
    SystemObject.suppliers: 2,
    SystemObject.purchasesOrders: 2,
  };

  testWidgets('the dialog offers the supplier picker alone, and confirm '
      'opens the Products list for the supplier', (tester) async {
    final router = await pump(tester, who(rights));

    await tester.tap(key('reports_item_products_by_supplier'));
    await tester.pumpAndSettle();

    expect(key('reports_choice_dialog'), findsOneWidget);
    expect(key('report_choice_supplier'), findsOneWidget);
    expect(key('reports_choice_customer'), findsNothing);
    expect(key('reports_choice_salesperson'), findsNothing);
    expect(find.text('Ver productos'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: key('report_choice_supplier'),
        matching: find.byType(TextFormField),
      ),
      'dea',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('S-86 — DEACERO, S.A. DE C.V.').last);
    await tester.pumpAndSettle();
    await tester.tap(key('reports_choice_confirm'));
    await tester.pumpAndSettle();

    expect(products?.path, '/products');
    expect(products?.queryParameters['supplier'], '86');
    // Gone to, not pushed: pushed, the shell keeps Reportes' title (#636).
    expect(router.canPop(), isFalse);
  });

  testWidgets('without Suppliers (3) read the entry is not listed', (
    tester,
  ) async {
    await pump(
      tester,
      who({SystemObject.products: 2, SystemObject.purchasesOrders: 2}),
    );
    expect(key('reports_item_products_by_supplier'), findsNothing);
  });

  testWidgets('the Fiscal y proveedores group lists it', (tester) async {
    await pump(tester, who(rights));
    expect(key('reports_group_fiscal'), findsOneWidget);
    expect(find.text('Productos por proveedor'), findsOneWidget);
  });
}
