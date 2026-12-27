import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/data/fiscal_suppliers_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_suppliers_screen.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_controller.dart'
    show kardexProductLabelProvider;

import '../../../unit/features/analytics/fake_fiscal_suppliers_repository.dart';
import '../../../unit/features/analytics/fiscal_suppliers_fixtures.dart';
import 'analytics_harness.dart';

/// A holder of ProductsBySupplierReport (75) alone: the figures, no cost, no
/// purchase lines.
final _report75 = AnalyticsHarness.user(
  rights: {SystemObject.productsBySupplierReport: 2},
);

/// A holder of PurchasesOrders (20) alone: the figures and the lines.
final _orders20 = AnalyticsHarness.user(
  rights: {SystemObject.purchasesOrders: 2},
);

/// A holder of the fiscal family alone.
final _fiscal48 = AnalyticsHarness.user(
  rights: {SystemObject.fiscalDocumentsReport: 2},
);

/// Spec 091 T019: Compras por proveedor.
void main() {
  late AnalyticsHarness harness;
  late FakeFiscalSuppliersRepository fake;
  Uri? opened;
  Uri? exploreOpened;

  setUp(() {
    harness = AnalyticsHarness();
    opened = null;
    exploreOpened = null;
    fake = FakeFiscalSuppliersRepository();
  });

  Future<GoRouter> pump(
    WidgetTester tester, {
    String location = analyticsFiscalPath,
    User? who,
  }) => harness.pumpRouter(
    tester,
    location: location,
    who: who ?? AnalyticsHarness.admin(),
    // Tall, so Compras below Facturación is built and on screen.
    surface: const Size(1280, 2600),
    extraOverrides: [
      fiscalSuppliersRepositoryProvider.overrideWithValue(fake),
      supplierDisplayNameProvider.overrideWith((ref, id) async => 'DEACERO'),
      kardexProductLabelProvider.overrideWith(
        (ref, id) async => 'CLASTDCC4MS CLAVO',
      ),
    ],
    routes: [
      GoRoute(
        path: analyticsDetailPath,
        builder: (context, state) {
          opened = state.uri;
          return const Text('detail');
        },
      ),
      GoRoute(
        path: analyticsExplorePath,
        builder: (context, state) {
          exploreOpened = state.uri;
          return const Text('explore');
        },
      ),
      GoRoute(
        path: analyticsFiscalPath,
        builder: (context, state) => Scaffold(
          body: FiscalSuppliersScreen(query: ListQuery.fromUri(state.uri)),
        ),
      ),
    ],
  );

  String textOf(String k) {
    final w = key(k).evaluate().first.widget;
    if (w is Text) return w.data!;
    return (find
                .descendant(of: key(k), matching: find.byType(Text))
                .evaluate()
                .first
                .widget
            as Text)
        .data!;
  }

  PurchasesTable table(
    String grouping, {
    bool salePrice = true,
    bool spread = false,
  }) {
    PurchasesRow row(String value, String label, {String? avgPurchase}) =>
        aPurchasesRow(
          value: value,
          label: label,
          salePrice: salePrice,
          spread: spread,
        ).copyWith(
          avgPurchasePrice: avgPurchase ?? '42.13',
          drill: [(dimension: grouping, value: value)],
        );
    return PurchasesTable(
      rows: switch (grouping) {
        'date' => [row('2026-11-01', '2026-11')],
        'product' => [
          row('903', 'CLASTDCC4MS CLAVO'),
          row('904', 'SIN COMPRA').copyWith(
            purchases: '0.00',
            orders: 0,
            avgPurchasePrice: null,
            spreadPct: null,
          ),
        ],
        _ => [row('86', 'DEACERO')],
      },
      totals: aPurchasesRow(
        value: '',
        salePrice: salePrice,
        spread: spread,
      ).copyWith(purchases: '1050.60'),
      hasSalePrice: salePrice,
      hasSpread: spread,
    );
  }

  group('the groupings', () {
    testWidgets('by supplier: the server\'s name, the sale price and '
        'difference, the note and the total row', (tester) async {
      await pump(tester);

      expect(key('fiscal_purchases'), findsOneWidget);
      expect(textOf('fiscal_purchases_row_86'), 'DEACERO');
      expect(textOf('fiscal_purchases_86_amount'), r'$1,050.60');
      expect(textOf('fiscal_purchases_86_orders'), '10');
      expect(textOf('fiscal_purchases_86_ordered'), '24.938');
      expect(textOf('fiscal_purchases_86_received'), '3');
      expect(textOf('fiscal_purchases_86_avg_purchase'), r'$42.13');
      expect(textOf('fiscal_purchases_86_avg_sale'), r'$63.20');
      expect(textOf('fiscal_purchases_86_spread'), '50.01 %');
      expect(textOf('fiscal_purchases_total'), 'Total');
      expect(textOf('fiscal_purchases_total_amount'), r'$1,050.60');
      expect(key('fiscal_purchases_note'), findsOneWidget);
      expect(fake.purchasesCalls.single.$1.start, DateTime(2026, 11));
    });

    testWidgets('by product: sale price and difference (with cost), and a '
        'product sold but never bought reads "—"', (tester) async {
      fake.purchasesResult = table('product', spread: true);
      await pump(tester, location: '$analyticsFiscalPath?group=product');

      expect(textOf('fiscal_purchases_row_903'), 'CLASTDCC4MS CLAVO');
      expect(textOf('fiscal_purchases_903_avg_sale'), r'$63.20');
      expect(textOf('fiscal_purchases_903_spread'), '50.01 %');
      expect(textOf('fiscal_purchases_904_avg_purchase'), '—');
      expect(textOf('fiscal_purchases_904_spread'), '—');
      expect(fake.purchasesCalls.single.$1.groupBy, PurchasesGroupBy.product);
    });

    testWidgets('by month: the month named', (tester) async {
      fake.purchasesResult = table('date', spread: true);
      await pump(tester, location: '$analyticsFiscalPath?group=month');

      expect(textOf('fiscal_purchases_row_2026-11-01'), 'Noviembre de 2026');
    });

    testWidgets('without cost the difference is not asked for or shown', (
      tester,
    ) async {
      await pump(
        tester,
        who: _report75,
        location: '$analyticsFiscalPath?group=product',
      );

      expect(fake.purchasesCalls.single.$2, isFalse);
      expect(key('fiscal_purchases_86_avg_sale'), findsOneWidget);
      expect(key('fiscal_purchases_86_spread'), findsNothing);
    });

    testWidgets('the name shows without Suppliers read; a row without a name '
        'is its number, and one without a supplier says so', (tester) async {
      fake.purchasesResult = PurchasesTable(
        rows: [
          aPurchasesRow(),
          aPurchasesRow(value: '87', label: ''),
          aPurchasesRow().copyWith(value: null, label: '(none)'),
        ],
        totals: aPurchasesRow(value: ''),
      );
      await pump(tester, who: _report75);
      expect(textOf('fiscal_purchases_row_86'), 'DEACERO');
      expect(textOf('fiscal_purchases_row_87'), 'Proveedor #87');
      expect(textOf('fiscal_purchases_row_'), 'Sin valor');
    });

    testWidgets('an empty period says so', (tester) async {
      fake.purchasesResult = PurchasesTable(
        rows: const [],
        totals: aPurchasesRow(value: ''),
      );
      await pump(tester);

      expect(key('fiscal_purchases_empty'), findsOneWidget);
      expect(key('fiscal_purchases_table'), findsNothing);
    });
  });

  group('the grouping lives in the address', () {
    testWidgets('choosing Producto changes it and reloads Compras only', (
      tester,
    ) async {
      final router = await pump(tester);
      final summaries = fake.summaryCalls.length;

      await tester.tap(key('fiscal_group_product'));
      await tester.pumpAndSettle();

      final uri = router.routeInformationProvider.value.uri;
      expect(uri.queryParameters['group'], 'product');
      expect(fake.purchasesCalls.last.$1.groupBy, PurchasesGroupBy.product);
      expect(fake.summaryCalls, hasLength(summaries));
    });
  });

  group('Abrir en Explorar (US4)', () {
    testWidgets('opens Explorar with the section\'s measures and grouping', (
      tester,
    ) async {
      await pump(
        tester,
        location: '$analyticsFiscalPath?group=month&product=902',
      );
      await tester.tap(key('fiscal_purchases_explore'));
      await tester.pumpAndSettle();

      expect(exploreOpened?.path, analyticsExplorePath);
      final q = Uri.decodeQueryComponent(exploreOpened!.query);
      expect(q, contains('average_purchase_price'));
      expect(q, contains('2026-11-01'));
      expect(q, contains('902'));
    });
  });

  group('the product and supplier filters (US4)', () {
    testWidgets('they reach the request and badge the button', (tester) async {
      await pump(
        tester,
        location: '$analyticsFiscalPath?group=product&product=902',
      );

      final q = fake.purchasesCalls.single.$1;
      expect(q.productId, 902);
      expect(q.groupBy, PurchasesGroupBy.product);
      expect(
        find.descendant(of: find.byType(Badge), matching: find.text('1')),
        findsOneWidget,
      );
    });

    testWidgets('a chosen product by month is the month-by-month table', (
      tester,
    ) async {
      fake.purchasesResult = table('date');
      await pump(
        tester,
        location: '$analyticsFiscalPath?group=month&product=902',
      );

      expect(fake.purchasesCalls.single.$1.productId, 902);
      expect(fake.purchasesCalls.single.$1.groupBy, PurchasesGroupBy.month);
      expect(textOf('fiscal_purchases_row_2026-11-01'), 'Noviembre de 2026');
      expect(key('fiscal_purchases_2026-11-01_avg_sale'), findsOneWidget);
    });

    testWidgets('a supplier filter keeps the sale price', (tester) async {
      fake.purchasesResult = table('product');
      await pump(
        tester,
        location: '$analyticsFiscalPath?group=product&supplier=86',
      );

      expect(fake.purchasesCalls.single.$1.supplierId, 86);
      expect(textOf('fiscal_purchases_903_avg_sale'), r'$63.20');
    });

    testWidgets('the sheet shows both choices and removes one', (tester) async {
      final router = await pump(
        tester,
        location: '$analyticsFiscalPath?product=902&supplier=86',
      );

      await tester.tap(key('fiscal_filters'));
      await tester.pumpAndSettle();
      expect(key('fiscal_product'), findsOneWidget);
      expect(key('fiscal_supplier'), findsOneWidget);

      await tester.tap(key('fiscal_product_clear'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      final q = router.routeInformationProvider.value.uri.queryParameters;
      expect(q.containsKey('product'), isFalse);
      expect(q['supplier'], '86');
    });

    testWidgets('without the catalogs\' read only an applied choice shows', (
      tester,
    ) async {
      await pump(tester, who: _report75);
      expect(key('fiscal_filters'), findsNothing);
    });

    testWidgets('an applied choice stays removable without the read', (
      tester,
    ) async {
      final router = await pump(
        tester,
        who: _report75,
        location: '$analyticsFiscalPath?product=902',
      );

      await tester.tap(key('fiscal_filters'));
      await tester.pumpAndSettle();
      expect(key('fiscal_product'), findsNothing);
      expect(key('fiscal_product_applied'), findsOneWidget);
      expect(find.text('Producto #902'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: key('fiscal_product_applied'),
          matching: find.byType(IconButton),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.queryParameters,
        isNot(contains('product')),
      );
    });
  });

  group('taps open the purchase lines', () {
    testWidgets('a supplier row opens its lines for the period', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(key('fiscal_purchases_86_amount'));
      await tester.pumpAndSettle();

      expect(opened!.queryParameters['kind'], 'purchases');
      expect(opened!.queryParameters['from'], '2026-11-01');
      expect(opened!.queryParameters['to'], '2026-11-30');
      expect(opened!.queryParametersAll['f'], ['supplier:86']);
    });

    testWidgets('a product row opens its lines', (tester) async {
      fake.purchasesResult = table('product');
      await pump(tester, location: '$analyticsFiscalPath?group=product');
      await tester.tap(key('fiscal_purchases_903_amount'));
      await tester.pumpAndSettle();

      expect(opened!.queryParametersAll['f'], ['product:903']);
    });

    testWidgets('a month row opens that month, inside the period', (
      tester,
    ) async {
      fake.purchasesResult = table('date');
      await pump(
        tester,
        location:
            '$analyticsFiscalPath?group=month&from=2026-10-15&to=2026-11-20',
      );
      await tester.tap(key('fiscal_purchases_2026-11-01_amount'));
      await tester.pumpAndSettle();

      expect(opened!.queryParameters['from'], '2026-11-01');
      expect(opened!.queryParameters['to'], '2026-11-20');
      expect(opened!.queryParametersAll['f'], isNull);
    });

    testWidgets('a zero figure and the total row are inert', (tester) async {
      fake.purchasesResult = table('product');
      await pump(tester, location: '$analyticsFiscalPath?group=product');

      await tester.tap(key('fiscal_purchases_904_amount'));
      await tester.tap(key('fiscal_purchases_total_amount'));
      await tester.pumpAndSettle();
      expect(opened, isNull);
    });

    testWidgets('without PurchasesOrders (20) no figure taps', (tester) async {
      await pump(tester, who: _report75);
      await tester.tap(key('fiscal_purchases_86_amount'));
      await tester.pumpAndSettle();
      expect(opened, isNull);
    });

    testWidgets('with PurchasesOrders (20) alone it does', (tester) async {
      await pump(tester, who: _orders20);
      await tester.tap(key('fiscal_purchases_86_amount'));
      await tester.pumpAndSettle();
      expect(opened?.queryParameters['kind'], 'purchases');
    });
  });

  group('rights and failures', () {
    testWidgets('a holder of the fiscal family alone has no Compras', (
      tester,
    ) async {
      await pump(tester, who: _fiscal48);
      expect(key('fiscal_purchases'), findsNothing);
      expect(fake.purchasesCalls, isEmpty);
      expect(key('fiscal_invoicing'), findsOneWidget);
    });

    testWidgets('a purchases-only user has no Facturación, and the branch '
        'caption comes from Compras', (tester) async {
      fake.purchasesResult = table('supplier').copyWith(servedFacility: 51);
      await pump(tester, who: _report75);

      expect(key('fiscal_invoicing'), findsNothing);
      expect(fake.summaryCalls, isEmpty);
      expect(key('fiscal_branch_caption'), findsOneWidget);
    });

    testWidgets('a failed Compras shows its banner and Facturación stays; '
        'Reintentar loads it', (tester) async {
      var fail = true;
      fake.purchasesHandler = (q, cost) async {
        if (fail) throw const AppError.server();
        return table('supplier');
      };
      await pump(tester);

      expect(key('fiscal_purchases_error'), findsOneWidget);
      expect(key('fiscal_kpis'), findsOneWidget);

      fail = false;
      await tester.tap(
        find.descendant(
          of: key('fiscal_purchases_error'),
          matching: find.text('Reintentar'),
        ),
      );
      await tester.pumpAndSettle();
      expect(key('fiscal_purchases_table'), findsOneWidget);
    });
  });
}
