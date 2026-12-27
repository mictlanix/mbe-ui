import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/reports/reports_screen.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/customer_repository.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_screen.dart'
    show kardexPath;
import 'package:mbe_ui/features/inventory/presentation/stock/stock_list_screen.dart'
    show stockPath;

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

class _MockCustomerRepository extends Mock implements CustomerRepository {}

/// The fixture catalog plus the refund measures it lacks, so every
/// Explorar report is listed for an administrator.
ExploreCatalog _fullCatalog() {
  final base = catalogFixture();
  CatalogMeasure sales(api.MeasureKey key, String unit) => CatalogMeasure(
    key: key,
    fallbackLabel: 'EN $key',
    unit: MeasureUnit.fromWire(unit),
    family: api.Family.sales,
    additive: true,
  );
  return ExploreCatalog(
    measures: [
      ...base.measures,
      sales(api.MeasureKey.refunds, 'money'),
      sales(api.MeasureKey.unitsRefunded, 'quantity'),
      sales(api.MeasureKey.units, 'quantity'),
    ],
    dimensions: base.dimensions,
  );
}

/// [_fullCatalog] plus the movement and turnover measures and the movement
/// type dimension, so every Inventario report is listed for an administrator.
ExploreCatalog _inventoryCatalog() {
  final full = _fullCatalog();
  CatalogMeasure inventory(api.MeasureKey key, String unit) => CatalogMeasure(
    key: key,
    fallbackLabel: 'EN $key',
    unit: MeasureUnit.fromWire(unit),
    family: api.Family.inventory,
    dimensions: const {
      api.DimensionKey.facility,
      api.DimensionKey.movementType,
    },
  );
  return ExploreCatalog(
    measures: [
      ...full.measures,
      inventory(api.MeasureKey.movementDocuments, 'count'),
      inventory(api.MeasureKey.unitsIn, 'quantity'),
      inventory(api.MeasureKey.unitsOut, 'quantity'),
      inventory(api.MeasureKey.turnover, 'ratio'),
      inventory(api.MeasureKey.daysOfInventory, 'days'),
    ],
    dimensions: {
      ...full.dimensions,
      api.DimensionKey.movementType: const CatalogDimension(
        key: api.DimensionKey.movementType,
        fallbackLabel: 'EN movement_type',
      ),
    },
  );
}

/// [_fullCatalog] plus the commission measure (spec 090), so Comisiones de los
/// últimos 6 meses is listed.
ExploreCatalog _commissionsCatalog() {
  final full = _fullCatalog();
  return ExploreCatalog(
    measures: [
      ...full.measures,
      CatalogMeasure(
        key: api.MeasureKey.commission,
        fallbackLabel: 'EN commission',
        unit: MeasureUnit.money,
        family: api.Family.commissions,
        additive: true,
      ),
    ],
    dimensions: full.dimensions,
  );
}

/// [_fullCatalog] without the cost family, as the server sends it to a user
/// without Cost (37/38/39).
ExploreCatalog _noCostCatalog() {
  final full = _fullCatalog();
  return ExploreCatalog(
    measures: [
      for (final m in full.measures)
        if (m.family != api.Family.cost) m,
    ],
    dimensions: full.dimensions,
  );
}

void main() {
  late AnalyticsHarness harness;
  // The drill-down is pushed, so the router's own location stays put.
  Uri? pushed;
  setUp(() {
    harness = AnalyticsHarness();
    pushed = null;
  });

  Future<GoRouter> pump(
    WidgetTester tester,
    String location, {
    User? who,
    Size surface = const Size(1280, 2400),
    ExploreCatalog? catalog,
    CustomerRepository? customers,
    bool appTheme = false,
  }) {
    if (catalog != null) harness.repository.catalogResult = catalog;
    return harness.pumpRouter(
      tester,
      location: location,
      who: who ?? AnalyticsHarness.admin(),
      surface: surface,
      appTheme: appTheme,
      extraOverrides: [
        if (customers != null)
          customerRepositoryProvider.overrideWithValue(customers),
      ],
      routes: [
        GoRoute(
          path: analyticsReportsPath,
          // The shell gives the screen its Scaffold.
          builder: (_, state) => Scaffold(
            body: ReportsScreen(query: ListQuery.fromUri(state.uri)),
          ),
        ),
        GoRoute(
          path: analyticsExplorePath,
          builder: (_, _) => const Scaffold(body: Text('explorar')),
        ),
        GoRoute(
          path: analyticsDetailPath,
          builder: (_, state) {
            pushed = state.uri;
            return const Scaffold(body: Text('detalle'));
          },
        ),
        GoRoute(
          path: stockPath,
          builder: (_, _) => const Scaffold(body: Text('existencias')),
        ),
        GoRoute(
          path: kardexPath,
          builder: (_, _) => const Scaffold(body: Text('kardex')),
        ),
        GoRoute(
          path: '/commissions/:year/:month',
          builder: (_, _) => const Scaffold(body: Text('comisiones')),
        ),
      ],
    );
  }

  /// The report ids shown in [group], top to bottom.
  List<String> itemsOf(WidgetTester tester, String group) => [
    for (final tile in tester.widgetList<ListTile>(
      find.descendant(
        of: key('reports_group_$group'),
        matching: find.byType(ListTile),
      ),
    ))
      (tile.key! as ValueKey<String>).value.replaceFirst('reports_item_', ''),
  ];

  /// A non-administrator with SalesByCustomer (34) and SalesOrders (7) read
  /// plus [extra].
  User analyst([Map<SystemObject, int> extra = const {}]) =>
      AnalyticsHarness.user(
        rights: {
          ...AnalyticsHarness.salesOnly,
          SystemObject.salesOrders: 2,
          ...extra,
        },
      );

  testWidgets('a group\'s title and its reports have different styles (#527)', (
    tester,
  ) async {
    await pump(tester, analyticsReportsPath, appTheme: true);
    TextStyle styleOf(Finder within) => tester
        .widget<RichText>(
          find.descendant(of: within, matching: find.byType(RichText)).first,
        )
        .text
        .style!;
    final group = find
        .byWidgetPredicate(
          (w) => w is Card && '${w.key}'.contains('reports_group_'),
        )
        .first;
    final item = find.descendant(of: group, matching: find.byType(ListTile));
    final title = styleOf(group);
    final report = styleOf(item.first);
    expect(title.fontWeight, isNot(report.fontWeight));
    expect(title.fontSize, greaterThanOrEqualTo(report.fontSize!));
  });

  testWidgets('admin sees the three groups', (tester) async {
    await pump(tester, analyticsReportsPath);

    expect(key('reports_group_ventas'), findsOne);
    expect(key('reports_group_productos'), findsOne);
    expect(key('reports_group_utilidad'), findsOne);
  });

  testWidgets('admin sees every report, grouped and in order', (tester) async {
    await pump(tester, analyticsReportsPath, catalog: _fullCatalog());

    expect(find.text('Ventas'), findsOne);
    expect(find.text('Ventas por producto'), findsWidgets);
    expect(find.text('Utilidad y más vendidos'), findsOne);
    expect(itemsOf(tester, 'ventas'), [
      'sales_by_day',
      'sales_by_month',
      'sales_by_customer',
      'sales_by_salesperson',
      'sales_refunds_by_salesperson',
      'orders_of_customer_or_salesperson',
      'lines_sold',
    ]);
    expect(itemsOf(tester, 'productos'), [
      'sales_by_product',
      'sales_by_brand',
      'sales_by_model',
      'sales_by_label',
      'products_by_salesperson',
      'labels_by_salesperson',
      'brands_by_salesperson',
      'models_by_salesperson',
      'units_sold_refunded_net',
    ]);
    expect(itemsOf(tester, 'utilidad'), [
      'profit_by_customer',
      'profit_by_salesperson',
      'profit_by_product',
      'lowest_profit_customers',
      'lowest_profit_products',
      'best_sellers_of_customer',
      'best_sellers_of_salesperson',
    ]);
  });

  testWidgets('a report whose measure is not in the catalog is hidden', (
    tester,
  ) async {
    // The fixture catalog has no refunds measures.
    await pump(tester, analyticsReportsPath);

    expect(key('reports_item_sales_refunds_by_salesperson'), findsNothing);
    expect(key('reports_item_units_sold_refunded_net'), findsNothing);
    expect(key('reports_item_sales_by_salesperson'), findsOne);
  });

  testWidgets('profit reports are hidden without the cost measures', (
    tester,
  ) async {
    await pump(tester, analyticsReportsPath, catalog: _noCostCatalog());

    expect(itemsOf(tester, 'utilidad'), [
      'best_sellers_of_customer',
      'best_sellers_of_salesperson',
    ]);
    expect(find.text('Utilidad por cliente'), findsNothing);
  });

  testWidgets('a group with no report disappears', (tester) async {
    // No cost and no picker right: Utilidad has nothing left to show.
    await pump(
      tester,
      analyticsReportsPath,
      who: analyst(),
      catalog: _noCostCatalog(),
    );

    expect(key('reports_group_ventas'), findsOne);
    expect(key('reports_group_productos'), findsOne);
    expect(key('reports_group_utilidad'), findsNothing);
    expect(find.text('Utilidad y más vendidos'), findsNothing);
  });

  testWidgets('a search matches across groups, ignoring case and accents', (
    tester,
  ) async {
    await pump(
      tester,
      '$analyticsReportsPath?search=MAS%20VENDIDOS',
      catalog: _fullCatalog(),
    );

    expect(key('reports_group_ventas'), findsNothing);
    expect(key('reports_group_productos'), findsNothing);
    expect(itemsOf(tester, 'utilidad'), [
      'best_sellers_of_customer',
      'best_sellers_of_salesperson',
    ]);
  });

  testWidgets('a search hit in several groups keeps each group', (
    tester,
  ) async {
    await pump(
      tester,
      '$analyticsReportsPath?search=vendedor',
      catalog: _fullCatalog(),
    );

    expect(itemsOf(tester, 'ventas'), [
      'sales_by_salesperson',
      'sales_refunds_by_salesperson',
      'orders_of_customer_or_salesperson',
    ]);
    expect(itemsOf(tester, 'productos'), [
      'products_by_salesperson',
      'labels_by_salesperson',
      'brands_by_salesperson',
      'models_by_salesperson',
    ]);
    expect(itemsOf(tester, 'utilidad'), [
      'profit_by_salesperson',
      'best_sellers_of_salesperson',
    ]);
  });

  testWidgets('typing a search writes it to the address', (tester) async {
    final router = await pump(tester, analyticsReportsPath);

    await tester.enterText(
      find.descendant(
        of: key('reports_search'),
        matching: find.byType(TextField),
      ),
      ' utilidad ',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    final uri = router.routerDelegate.currentConfiguration.uri;
    expect(uri.path, analyticsReportsPath);
    expect(uri.queryParameters['search'], 'utilidad');
    expect(key('reports_group_ventas'), findsNothing);
    expect(key('reports_group_utilidad'), findsOne);
  });

  testWidgets('a search with no match says so', (tester) async {
    await pump(tester, '$analyticsReportsPath?search=zzz');

    expect(key('reports_no_match'), findsOne);
    expect(find.text('Ningún reporte coincide con «zzz»'), findsOne);
  });

  testWidgets('a choice report is hidden without its picker right', (
    tester,
  ) async {
    // Customers (2) read, but not Employees (6).
    await pump(
      tester,
      analyticsReportsPath,
      who: analyst({SystemObject.customers: 2}),
      catalog: _noCostCatalog(),
    );

    expect(key('reports_item_best_sellers_of_customer'), findsOne);
    expect(key('reports_item_best_sellers_of_salesperson'), findsNothing);
    // The orders dialog has a picker it can show, so it stays.
    expect(key('reports_item_orders_of_customer_or_salesperson'), findsOne);
  });

  testWidgets('the orders report is hidden with no picker right', (
    tester,
  ) async {
    await pump(tester, analyticsReportsPath, who: analyst());

    expect(key('reports_item_orders_of_customer_or_salesperson'), findsNothing);
    expect(key('reports_item_lines_sold'), findsOne);
  });

  testWidgets('a report opens Explorar with its definition', (tester) async {
    final router = await pump(tester, analyticsReportsPath);

    await tester.tap(key('reports_item_sales_by_customer'));
    await tester.pumpAndSettle();

    final uri = router.routerDelegate.currentConfiguration.uri;
    expect(uri.path, analyticsExplorePath);
    expect(uri.queryParametersAll['m'], ['net_sales', 'orders']);
    expect(uri.queryParameters['d'], 'customer');
    expect(uri.queryParameters['top'], '25');
    expect(uri.queryParameters.containsKey('need'), isFalse);
  });

  testWidgets('a two-dimension report opens Explorar with both', (
    tester,
  ) async {
    final router = await pump(tester, analyticsReportsPath);

    await tester.tap(key('reports_item_products_by_salesperson'));
    await tester.pumpAndSettle();

    final uri = router.routerDelegate.currentConfiguration.uri;
    expect(uri.path, analyticsExplorePath);
    expect(uri.queryParametersAll['m'], ['net_sales', 'units_sold']);
    expect(uri.queryParametersAll['d'], ['salesperson', 'product']);
  });

  testWidgets('a choice report opens Explorar with its need', (tester) async {
    final router = await pump(tester, analyticsReportsPath);

    await tester.tap(key('reports_item_best_sellers_of_customer'));
    await tester.pumpAndSettle();

    final uri = router.routerDelegate.currentConfiguration.uri;
    expect(uri.path, analyticsExplorePath);
    expect(uri.queryParametersAll['m'], ['net_sales', 'units_sold']);
    expect(uri.queryParameters['d'], 'product');
    expect(uri.queryParameters['top'], '20');
    expect(
      uri.queryParameters['sort'],
      const ExploreSort(key: 'units_sold', descending: true).wire,
    );
    expect(uri.queryParameters['need'], 'customer');
    expect(uri.queryParametersAll['f'], isNull);
  });

  testWidgets('Partidas vendidas opens the lines drill-down for Este mes', (
    tester,
  ) async {
    await pump(tester, analyticsReportsPath);

    await tester.tap(key('reports_item_lines_sold'));
    await tester.pumpAndSettle();

    final uri = pushed!;
    expect(uri.path, analyticsDetailPath);
    expect(uri.queryParameters['kind'], 'lines');
    expect(uri.queryParameters['from'], '2026-12-01');
    expect(uri.queryParameters['to'], '2026-12-16');
    expect(uri.queryParametersAll['f'], isNull);
  });

  testWidgets('the choice dialog enables Ver pedidos once one is set', (
    tester,
  ) async {
    await pump(tester, analyticsReportsPath);

    await tester.tap(key('reports_item_orders_of_customer_or_salesperson'));
    await tester.pumpAndSettle();

    expect(key('reports_choice_dialog'), findsOne);
    expect(key('reports_choice_customer'), findsOne);
    expect(key('reports_choice_salesperson'), findsOne);
    final confirm = find.descendant(
      of: key('reports_choice_confirm'),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      matchRoot: true,
    );
    expect(tester.widget<ButtonStyleButton>(confirm).onPressed, isNull);
  });

  group('the orders dialog', () {
    late _MockCustomerRepository customers;

    setUp(() {
      customers = _MockCustomerRepository();
      when(
        () => customers.list(
          search: any(named: 'search'),
          status: any(named: 'status'),
          priceList: any(named: 'priceList'),
          salesperson: any(named: 'salesperson'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => const CustomerPage(
          items: [
            CustomerListItem(
              customerId: 12,
              code: 'C-12',
              name: 'Ferretería Sol',
              creditLimit: '0',
              creditDays: 0,
              priceList: PriceListRef(id: 1, name: 'General'),
              status: EntityStatus.active,
            ),
          ],
          total: 1,
        ),
      );
    });

    testWidgets('shows only the pickers the user may use', (tester) async {
      await pump(
        tester,
        analyticsReportsPath,
        who: analyst({SystemObject.customers: 2}),
      );

      await tester.tap(key('reports_item_orders_of_customer_or_salesperson'));
      await tester.pumpAndSettle();

      expect(key('reports_choice_customer'), findsOne);
      expect(key('reports_choice_salesperson'), findsNothing);
    });

    testWidgets('a picked customer opens the orders drill-down filtered', (
      tester,
    ) async {
      await pump(tester, analyticsReportsPath, customers: customers);

      await tester.tap(key('reports_item_orders_of_customer_or_salesperson'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: key('reports_choice_customer'),
          matching: find.byType(TextFormField),
        ),
        'f',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ferretería Sol').last);
      await tester.pumpAndSettle();
      await tester.tap(key('reports_choice_confirm'));
      await tester.pumpAndSettle();

      final uri = pushed!;
      expect(uri.path, analyticsDetailPath);
      expect(uri.queryParameters['kind'], 'orders');
      expect(uri.queryParameters['from'], '2026-12-01');
      expect(uri.queryParameters['to'], '2026-12-16');
      expect(uri.queryParametersAll['f'], ['customer:12']);
    });

    testWidgets('cancelling opens nothing', (tester) async {
      final router = await pump(tester, analyticsReportsPath);

      await tester.tap(key('reports_item_orders_of_customer_or_salesperson'));
      await tester.pumpAndSettle();
      await tester.tap(key('reports_choice_cancel'));
      await tester.pumpAndSettle();

      expect(key('reports_choice_dialog'), findsNothing);
      expect(pushed, isNull);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        analyticsReportsPath,
      );
    });
  });

  testWidgets('no Favoritos or Mis vistas (FR-025)', (tester) async {
    await pump(tester, analyticsReportsPath, catalog: _fullCatalog());

    expect(find.textContaining('Favorit'), findsNothing);
    expect(find.textContaining('Mis vistas'), findsNothing);
    expect(find.byIcon(Icons.star), findsNothing);
    expect(find.byIcon(Icons.star_border), findsNothing);
  });

  // `qanoaccess` (no measure family) being redirected home from
  // /analytics/reports needs the real router gate, which this harness does
  // not host: test/unit/app/router/app_router_test.dart covers it ("a user
  // with no access is redirected home from /analytics/reports").

  group('Inventario (spec 087 US5, US6)', () {
    testWidgets('an administrator sees the eight reports after Utilidad', (
      tester,
    ) async {
      await pump(tester, analyticsReportsPath, catalog: _inventoryCatalog());

      expect(find.text('Inventario'), findsOne);
      expect(itemsOf(tester, 'inventario'), [
        'stock_valued',
        'stock_reorder',
        'stock_outs',
        'stock_dead',
        'stock_slow',
        'stock_turnover',
        'kardex',
        'movements_summary',
      ]);
      final cards = tester
          .widgetList<Card>(find.byType(Card))
          .map((c) => (c.key! as ValueKey<String>).value)
          .toList();
      // Clientes y cobranza follows it (spec 089's groups come after, some
      // past the lazily built end of the list).
      final i = cards.indexOf('reports_group_inventario');
      expect(cards.sublist(i, i + 2), [
        'reports_group_inventario',
        'reports_group_cobranza',
      ]);
    });

    testWidgets('Warehouse stock report (67) alone lists the four views', (
      tester,
    ) async {
      await pump(
        tester,
        analyticsReportsPath,
        who: analyst({SystemObject.warehouseStockReport: 2}),
      );

      expect(itemsOf(tester, 'inventario'), [
        'stock_reorder',
        'stock_outs',
        'stock_dead',
        'stock_slow',
      ]);
    });

    testWidgets('Por reabastecer lands on Existencias with its chip (SC-003)', (
      tester,
    ) async {
      final router = await pump(tester, analyticsReportsPath);

      await tester.tap(key('reports_item_stock_reorder'));
      await tester.pumpAndSettle();

      final uri = router.routerDelegate.currentConfiguration.uri;
      expect(uri.path, stockPath);
      expect(find.text('existencias'), findsOne);
      final query = StockAnalyticsQuery.fromQuery(
        ListQuery.fromUri(uri),
        AnalyticsHarness.today,
      );
      expect(query.view, StockView.reorder);
    });

    testWidgets('Kardex lands on the Kardex, asking for the product', (
      tester,
    ) async {
      final router = await pump(tester, analyticsReportsPath);

      await tester.tap(key('reports_item_kardex'));
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        kardexPath,
      );
    });

    testWidgets('Resumen de movimientos opens Explorar by branch and type, '
        'last month', (tester) async {
      final router = await pump(
        tester,
        analyticsReportsPath,
        catalog: _inventoryCatalog(),
      );

      await tester.tap(key('reports_item_movements_summary'));
      await tester.pumpAndSettle();

      final uri = router.routerDelegate.currentConfiguration.uri;
      expect(uri.path, analyticsExplorePath);
      expect(uri.queryParametersAll['m'], [
        'movement_documents',
        'units_in',
        'units_out',
      ]);
      expect(uri.queryParametersAll['d'], ['facility', 'movement_type']);
      expect(uri.queryParameters['period'], 'mes-pasado');
    });

    testWidgets('Rotación opens Explorar over the last 12 months', (
      tester,
    ) async {
      final router = await pump(
        tester,
        analyticsReportsPath,
        catalog: _inventoryCatalog(),
      );

      await tester.tap(key('reports_item_stock_turnover'));
      await tester.pumpAndSettle();

      final uri = router.routerDelegate.currentConfiguration.uri;
      expect(uri.path, analyticsExplorePath);
      expect(uri.queryParametersAll['m'], ['turnover', 'days_of_inventory']);
      expect(uri.queryParameters['d'], 'facility');
      expect(uri.queryParameters['from'], '2025-12-17');
      expect(uri.queryParameters['to'], '2026-12-16');
    });
  });

  group('Comisiones (spec 090 US7)', () {
    // The group comes last: past the lazily built end of the list.
    const tallSurface = Size(1280, 7000);

    const ids = [
      'commissions_by_agent',
      'commissions_by_label',
      'commissions_by_participation',
      'commissions_last_six',
    ];

    testWidgets('an administrator sees the four, in their own group', (
      tester,
    ) async {
      await pump(
        tester,
        analyticsReportsPath,
        catalog: _commissionsCatalog(),
        surface: tallSurface,
      );

      expect(itemsOf(tester, 'comisiones'), ids);
      expect(find.text('Comisiones del mes por agente'), findsOne);
      expect(find.text('Comisiones de los últimos 6 meses'), findsOne);
    });

    testWidgets('the month entries open the last complete month, by their '
        'grouping', (tester) async {
      final router = await pump(
        tester,
        analyticsReportsPath,
        catalog: _commissionsCatalog(),
        surface: tallSurface,
      );

      for (final (id, query) in [
        (ids[0], null),
        (ids[1], 'etiqueta'),
        (ids[2], 'participacion'),
      ]) {
        await tester.ensureVisible(key('reports_item_$id'));
        await tester.tap(key('reports_item_$id'));
        await tester.pumpAndSettle();
        final uri = router.routerDelegate.currentConfiguration.uri;
        expect(uri.path, '/commissions/2026/11', reason: id);
        expect(uri.queryParameters['agrupar'], query, reason: id);
        router.go(analyticsReportsPath);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('the six months open Explorar: commission by month', (
      tester,
    ) async {
      final router = await pump(
        tester,
        analyticsReportsPath,
        catalog: _commissionsCatalog(),
        surface: tallSurface,
      );

      await tester.ensureVisible(key('reports_item_${ids[3]}'));
      await tester.tap(key('reports_item_${ids[3]}'));
      await tester.pumpAndSettle();

      final uri = router.routerDelegate.currentConfiguration.uri;
      expect(uri.path, analyticsExplorePath);
      expect(uri.queryParametersAll['m'], ['commission']);
      expect(uri.queryParameters['d'], 'date');
      expect(uri.queryParameters['from'], '2026-06-01');
      expect(uri.queryParameters['to'], '2026-11-30');
    });

    testWidgets('without 112 the month entries are absent', (tester) async {
      await pump(
        tester,
        analyticsReportsPath,
        who: analyst(),
        catalog: _commissionsCatalog(),
        surface: tallSurface,
      );

      expect(itemsOf(tester, 'comisiones'), [ids[3]]);
    });
  });
}
