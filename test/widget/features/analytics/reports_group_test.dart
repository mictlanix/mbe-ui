import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart'
    show receivablesPath;
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/reports/reports_screen.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/customer_repository.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

class _MockCustomerRepository extends Mock implements CustomerRepository {}

/// [base] plus the payments measures, as the server sends them to a holder of
/// the payments family.
ExploreCatalog _withPayments(ExploreCatalog base) => ExploreCatalog(
  measures: [
    for (final m in base.measures)
      if (m.key != api.MeasureKey.collected && m.key != api.MeasureKey.payments)
        m,
    for (final (key, unit) in [
      (api.MeasureKey.collected, 'money'),
      (api.MeasureKey.payments, 'count'),
    ])
      CatalogMeasure(
        key: key,
        fallbackLabel: 'EN $key',
        unit: MeasureUnit.fromWire(unit),
        family: api.Family.payments,
        dimensions: const {
          api.DimensionKey.paymentMethod,
          api.DimensionKey.facility,
        },
      ),
  ],
  dimensions: base.dimensions,
);

/// The fixture catalog plus the receivables measures and the aging range
/// dimension, as the server sends them to a receivables reader.
ExploreCatalog _receivablesCatalog() {
  final base = catalogFixture();
  CatalogMeasure receivables(api.MeasureKey key, String unit) => CatalogMeasure(
    key: key,
    fallbackLabel: 'EN $key',
    unit: MeasureUnit.fromWire(unit),
    family: api.Family.receivables,
    dimensions: const {api.DimensionKey.customer, api.DimensionKey.agingBucket},
  );
  return ExploreCatalog(
    measures: [
      for (final m in base.measures)
        if (m.key != api.MeasureKey.dso) m,
      receivables(api.MeasureKey.receivable, 'money'),
      receivables(api.MeasureKey.receivableCurrent, 'money'),
      receivables(api.MeasureKey.receivableOverdue, 'money'),
      receivables(api.MeasureKey.creditSales, 'money'),
      receivables(api.MeasureKey.collectedOnCredit, 'money'),
      receivables(api.MeasureKey.dso, 'days'),
      receivables(api.MeasureKey.cei, 'ratio'),
    ],
    dimensions: {
      ...base.dimensions,
      api.DimensionKey.agingBucket: const CatalogDimension(
        key: api.DimensionKey.agingBucket,
        fallbackLabel: 'EN aging_bucket',
      ),
    },
  );
}

const _all = [
  'receivables_aging',
  'collection_performance',
  'receivables_month_end',
  'credit_collection_by_month',
  'customer_360',
];

void main() {
  late AnalyticsHarness harness;
  late _MockCustomerRepository customers;
  // Cliente 360 is pushed, so the router's own location stays put.
  Uri? pushed;

  setUp(() {
    harness = AnalyticsHarness();
    pushed = null;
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
            customerId: 10135,
            code: 'C-10135',
            name: 'Constructora Rivera',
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

  Future<GoRouter> pump(
    WidgetTester tester, {
    User? who,
    ExploreCatalog? catalog,
  }) {
    harness.repository.catalogResult = catalog ?? _receivablesCatalog();
    return harness.pumpRouter(
      tester,
      location: analyticsReportsPath,
      who: who ?? AnalyticsHarness.admin(),
      surface: const Size(1280, 4000),
      extraOverrides: [customerRepositoryProvider.overrideWithValue(customers)],
      routes: [
        GoRoute(
          path: analyticsReportsPath,
          builder: (_, state) => Scaffold(
            body: ReportsScreen(query: ListQuery.fromUri(state.uri)),
          ),
        ),
        GoRoute(
          path: analyticsExplorePath,
          builder: (_, _) => const Scaffold(body: Text('explorar')),
        ),
        GoRoute(
          path: receivablesPath,
          builder: (_, _) => const Scaffold(body: Text('cartera')),
        ),
        GoRoute(
          path: '/sales/payments',
          builder: (_, _) => const Scaffold(body: Text('pagos')),
        ),
        GoRoute(
          path: analyticsDownloadsPath,
          builder: (_, _) => const Scaffold(body: Text('descargas')),
        ),
        GoRoute(
          path: '$analyticsCustomersPath/:customerId',
          builder: (_, state) {
            pushed = state.uri;
            return const Scaffold(body: Text('cliente 360'));
          },
        ),
      ],
    );
  }

  /// The report ids shown in Clientes y cobranza, top to bottom.
  List<String> items(WidgetTester tester) => [
    for (final tile in tester.widgetList<ListTile>(
      find.descendant(
        of: key('reports_group_cobranza'),
        matching: find.byType(ListTile),
      ),
    ))
      (tile.key! as ValueKey<String>).value.replaceFirst('reports_item_', ''),
  ];

  User withRights(Map<SystemObject, int> rights) =>
      AnalyticsHarness.user(rights: rights);

  group('Clientes y cobranza (spec 088 US5)', () {
    testWidgets('an administrator sees the five entries', (tester) async {
      await pump(tester);

      expect(find.text('Clientes y cobranza'), findsOne);
      expect(items(tester), _all);
    });

    testWidgets('a receivables-only user: no Cliente 360 without Customers', (
      tester,
    ) async {
      await pump(tester, who: withRights({SystemObject.accountsReceivable: 2}));

      expect(items(tester), _all.where((id) => id != 'customer_360'));
    });

    testWidgets('a receivables user with Customers (2) gets Cliente 360', (
      tester,
    ) async {
      await pump(
        tester,
        who: withRights({
          SystemObject.accountsReceivable: 2,
          SystemObject.customers: 2,
        }),
      );

      expect(items(tester), _all);
    });

    testWidgets('a sales-only user who can pick a customer: Cliente 360 only', (
      tester,
    ) async {
      // The server sends no receivables measures to this user.
      await pump(
        tester,
        who: withRights({
          ...AnalyticsHarness.salesOnly,
          SystemObject.customers: 2,
        }),
        catalog: catalogFixture(),
      );

      expect(items(tester), ['customer_360']);
    });

    testWidgets('a sales-only user without Customers: no group', (
      tester,
    ) async {
      await pump(
        tester,
        who: withRights(AnalyticsHarness.salesOnly),
        catalog: catalogFixture(),
      );

      expect(key('reports_group_cobranza'), findsNothing);
    });

    for (final id in ['receivables_aging', 'collection_performance']) {
      testWidgets('$id goes to Cuentas por cobrar', (tester) async {
        final router = await pump(tester);

        await tester.tap(key('reports_item_$id'));
        await tester.pumpAndSettle();

        expect(
          router.routerDelegate.currentConfiguration.uri.toString(),
          receivablesPath,
        );
        expect(find.text('cartera'), findsOne);
      });
    }

    testWidgets('Cartera al cierre de mes opens Explorar at the last '
        'month-end', (tester) async {
      final router = await pump(tester);

      await tester.tap(key('reports_item_receivables_month_end'));
      await tester.pumpAndSettle();

      final uri = router.routerDelegate.currentConfiguration.uri;
      expect(uri.path, analyticsExplorePath);
      expect(uri.queryParametersAll['m'], [
        'receivable',
        'receivable_current',
        'receivable_overdue',
      ]);
      expect(uri.queryParametersAll['d'], ['customer', 'aging_bucket']);
      expect(uri.queryParameters['period'], 'last-month');
      expect(uri.queryParameters['top'], '100');
    });

    testWidgets('Ventas a crédito y cobranza opens Explorar over the last 12 '
        'complete months', (tester) async {
      final router = await pump(tester);

      await tester.tap(key('reports_item_credit_collection_by_month'));
      await tester.pumpAndSettle();

      final uri = router.routerDelegate.currentConfiguration.uri;
      expect(uri.path, analyticsExplorePath);
      expect(uri.queryParametersAll['m'], [
        'credit_sales',
        'collected_on_credit',
        'dso',
        'cei',
      ]);
      expect(uri.queryParametersAll['d'], ['date']);
      expect(uri.queryParameters['from'], '2025-12-01');
      expect(uri.queryParameters['to'], '2026-11-30');
    });

    testWidgets('Cliente 360 asks for the customer only, then pushes its '
        'screen', (tester) async {
      final router = await pump(tester);

      await tester.tap(key('reports_item_customer_360'));
      await tester.pumpAndSettle();

      expect(key('reports_choice_customer'), findsOne);
      // An administrator could pick a salesperson, but Cliente 360 asks
      // for none.
      expect(key('reports_choice_salesperson'), findsNothing);
      expect(
        find.descendant(
          of: key('reports_choice_dialog'),
          matching: find.text('Cliente 360'),
        ),
        findsOne,
      );

      await tester.enterText(
        find.descendant(
          of: key('reports_choice_customer'),
          matching: find.byType(TextFormField),
        ),
        'c',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Constructora Rivera').last);
      await tester.pumpAndSettle();
      await tester.tap(key('reports_choice_confirm'));
      await tester.pumpAndSettle();

      expect(pushed.toString(), customer360Path(10135));
      expect(find.text('cliente 360'), findsOne);
      // Pushed over Reportes, which stays below.
      expect(router.canPop(), isTrue);
    });

    testWidgets('cancelling the customer choice opens nothing', (tester) async {
      await pump(tester);

      await tester.tap(key('reports_item_customer_360'));
      await tester.pumpAndSettle();
      await tester.tap(key('reports_choice_cancel'));
      await tester.pumpAndSettle();

      expect(key('reports_choice_dialog'), findsNothing);
      expect(pushed, isNull);
    });
  });

  group('Pagos recibidos and Descargas (spec 089 US6)', () {
    /// The report ids of [group], top to bottom; empty when it is absent.
    List<String> itemsOf(WidgetTester tester, String group) => [
      for (final tile in tester.widgetList<ListTile>(
        find.descendant(
          of: key('reports_group_$group'),
          matching: find.byType(ListTile),
        ),
      ))
        (tile.key! as ValueKey<String>).value.replaceFirst('reports_item_', ''),
    ];

    testWidgets('an administrator sees both groups with their entries', (
      tester,
    ) async {
      await pump(tester, catalog: _withPayments(catalogFixture()));

      expect(itemsOf(tester, 'pagos'), [
        'payments_received',
        'payments_summary',
      ]);
      expect(itemsOf(tester, 'descargas'), ['csv_downloads']);
      expect(find.text('Descargas'), findsOne);
      expect(find.text('Resumen por forma de pago y sucursal'), findsOne);
      expect(find.text('Ventas, pagos y compras en CSV'), findsOne);
    });

    testWidgets('8 and no family: only Pagos recibidos; the Reportes screen '
        'still opens on a measure family', (tester) async {
      await pump(
        tester,
        who: withRights({
          ...AnalyticsHarness.salesOnly,
          SystemObject.customerPayments: 2,
        }),
      );

      expect(itemsOf(tester, 'pagos'), ['payments_received']);
      expect(key('reports_group_descargas'), findsNothing);
    });

    testWidgets('8 with a payments-family object: both Pagos entries', (
      tester,
    ) async {
      await pump(
        tester,
        catalog: _withPayments(catalogFixture()),
        who: withRights({
          ...AnalyticsHarness.paymentsOnly,
          SystemObject.customerPayments: 2,
        }),
      );

      expect(itemsOf(tester, 'pagos'), [
        'payments_received',
        'payments_summary',
      ]);
    });

    testWidgets('113 and a measure family: only the Descargas group', (
      tester,
    ) async {
      await pump(
        tester,
        who: withRights({
          ...AnalyticsHarness.salesOnly,
          SystemObject.downloadCSVFiles: 2,
        }),
      );

      expect(key('reports_group_pagos'), findsNothing);
      expect(itemsOf(tester, 'descargas'), ['csv_downloads']);
    });

    testWidgets('a sales-only user sees neither group', (tester) async {
      await pump(tester, who: withRights(AnalyticsHarness.salesOnly));

      expect(key('reports_group_pagos'), findsNothing);
      expect(key('reports_group_descargas'), findsNothing);
    });

    testWidgets('payments_received opens Pagos over the last complete month', (
      tester,
    ) async {
      final router = await pump(tester);

      await tester.tap(key('reports_item_payments_received'));
      await tester.pumpAndSettle();

      // The harness's today is 2026-12-16.
      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        '/sales/payments?date-from=2026-11-01&date-to=2026-11-30',
      );
      expect(find.text('pagos'), findsOne);
    });

    testWidgets('payments_summary opens Explorar by method and branch (#621)', (
      tester,
    ) async {
      final router = await pump(
        tester,
        catalog: _withPayments(catalogFixture()),
      );

      await tester.tap(key('reports_item_payments_summary'));
      await tester.pumpAndSettle();

      final uri = router.routerDelegate.currentConfiguration.uri;
      expect(uri.path, analyticsExplorePath);
      expect(uri.toString(), contains('payment_method'));
      expect(uri.toString(), contains('facility'));
    });

    testWidgets('Ventas, pagos y compras en CSV opens Descargas CSV', (
      tester,
    ) async {
      final router = await pump(tester);

      await tester.tap(key('reports_item_csv_downloads'));
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        analyticsDownloadsPath,
      );
      expect(find.text('descargas'), findsOne);
    });
  });
}
