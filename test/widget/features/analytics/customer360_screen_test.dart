import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/customer360/customer360_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/customer_repository.dart';
import 'package:mbe_ui/l10n/app_localizations_es.dart';

import '../../../unit/features/analytics/customer360_fixtures.dart';
import 'analytics_harness.dart';

class _MockCustomerRepository extends Mock implements CustomerRepository {}

final _l10n = AppLocalizationsEs();

/// Sales (34), receivables (18) and refunds (22), no SalesOrders (7), no
/// Customers (2); scoped to branch 51.
const _salesReceivablesRefunds = {
  SystemObject.salesByCustomer: 2,
  SystemObject.accountsReceivable: 2,
  SystemObject.customerRefunds: 2,
};

/// One refund on the page.
DetailPage _refunds({int total = 1}) => DetailPage(
  asOf: DateTime(2026, 12, 16, 10),
  page: CatalogPage(
    items: [
      api.AnalyticsDetailItem(
        (b) => b
          ..kind = api.DetailKind.refunds
          ..id = 300
          ..folio = 'D-300'
          ..amount = '1200.00',
      ),
    ],
    total: total,
    pageIndex: 0,
    pageSize: kDetailPageSize,
  ),
  sums: const {'amount': '1200.00'},
);

void main() {
  late AnalyticsHarness harness;
  late _MockCustomerRepository customers;

  /// The location a push from the screen opened.
  Uri? opened;

  setUp(() {
    opened = null;
    harness = AnalyticsHarness();
    harness.repository.detailResult = _refunds();
    customers = _MockCustomerRepository();
    when(() => customers.get(customerId: 9)).thenAnswer(
      (_) async => const Customer(
        customerId: 9,
        code: 'C-009',
        name: 'Ferretería El Clavo',
        creditLimit: '50000.00',
        creditDays: 30,
        priceList: PriceListRef(id: 1, name: 'General'),
        status: EntityStatus.active,
      ),
    );
  });

  Future<GoRouter> pump(
    WidgetTester tester, {
    String location = '/analytics/customers/9',
    User? who,
    Size surface = AnalyticsHarness.desktop,
  }) => harness.pumpRouter(
    tester,
    location: location,
    who: who ?? AnalyticsHarness.admin(),
    surface: surface,
    extraOverrides: [customerRepositoryProvider.overrideWithValue(customers)],
    routes: [
      GoRoute(
        path: '$analyticsCustomersPath/:customerId',
        builder: (context, state) => Customer360Screen(
          customerId: int.tryParse(state.pathParameters['customerId']!),
          query: ListQuery.fromUri(state.uri),
        ),
      ),
      GoRoute(
        path: analyticsDetailPath,
        builder: (context, state) {
          opened = state.uri;
          return const Text('detail');
        },
      ),
      GoRoute(
        path: '/sales/receivables/:id',
        builder: (context, state) {
          opened = state.uri;
          return const Text('account');
        },
      ),
      GoRoute(
        path: '/sales/refunds/:id',
        builder: (context, state) {
          opened = state.uri;
          return const Text('refund');
        },
      ),
    ],
  );

  testWidgets('a month-end never recorded is named over the cards (#556)', (
    tester,
  ) async {
    harness.repository.customerResult = aCustomer360().copyWith(
      missingMonthEnds: [DateTime(2026, 11, 30)],
    );
    await pump(tester);

    expect(
      find.descendant(
        of: key('customer360_history_missing'),
        matching: find.textContaining('2026-11-30'),
      ),
      findsOneWidget,
    );
    expect(key('customer360_aging'), findsOneWidget);
  });

  testWidgets('every section from the full response', (tester) async {
    harness.repository.customerResult = aCustomer360(
      lastPurchase: DateTime(2026, 12, 10),
    );
    await pump(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Ferretería El Clavo'),
      ),
      findsOneWidget,
    );
    // Under the name, in the app bar (#561).
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('C-009 · Crédito 30 días'),
      ),
      findsOneWidget,
    );
    // The dates only, in the chips' row; the balance card says its own day.
    final scope = tester.widget<Text>(key('customer360_scope')).data!;
    expect(scope, matches(RegExp(r'^\d{4}-\d\d-\d\d – \d{4}-\d\d-\d\d$')));
    // The tables stand without a card around them (#563).
    for (final k in ['customer360_top_products', 'customer360_refunds']) {
      expect(
        find.ancestor(of: key('${k}_table'), matching: find.byType(Card)),
        findsNothing,
        reason: k,
      );
      expect(
        tester.getRect(key('${k}_table')).width,
        tester.getRect(key('customer360_aging')).width,
        reason: k,
      );
    }
    for (final k in [
      'customer360_kpi_net_sales',
      'customer360_kpi_refunds',
      'customer360_kpi_collected',
      'customer360_kpi_margin',
      'customer360_kpi_more',
      'customer360_aging',
      'customer360_top_products',
      'customer360_refunds',
      'customer360_credit',
      'customer360_open_account',
    ]) {
      expect(key(k), findsOneWidget, reason: k);
    }
    // The KPI row: the server's figures, formatted.
    expect(find.text(r'$125,000.50'), findsOneWidget);
    // Top products with Otros.
    expect(find.text('Cemento gris 50 kg'), findsOneWidget);
    expect(find.text(_l10n.analyticsOthers), findsOneWidget);
    // Refunds for the customer and the period, one page.
    expect(find.text('D-300'), findsOneWidget);
    final refunds = harness.repository.detailCalls.single;
    expect(refunds.kind, api.DetailKind.refunds);
    expect(refunds.filters, [
      (dimension: api.DimensionKey.customer, value: '9'),
    ]);
    expect(refunds.start, DateTime(2026, 1, 1));
    expect(refunds.end, DateTime(2026, 12, 18));
    // Units next to net sales (mbe-api#388).
    expect(find.text('120'), findsOneWidget);
    expect(find.text('45'), findsOneWidget);
    // Today's balance.
    expect(find.text(_l10n.customer360Aging), findsOneWidget);
    expect(find.text(_l10n.customer360BalanceToday), findsOneWidget);
    // Crédito: limit, use and the company-wide balance it reads; an admin
    // is not told it's company-wide.
    expect(find.text(r'$50,000.00'), findsOneWidget);
    expect(key('customer360_credit_owed_company'), findsOneWidget);
    expect(find.text(r'$12,500.00'), findsOneWidget);
    expect(key('customer360_company_wide'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the request is the default last 12 months', (tester) async {
    await pump(tester);
    expect(
      harness.repository.customerCalls.single,
      Customer360Query(
        customerId: 9,
        start: DateTime(2026, 1, 1),
        end: DateTime(2026, 12, 16),
      ),
    );
    expect(key('customer360_period_last12'), findsOneWidget);
    expect(
      tester.widget<ChoiceChip>(key('customer360_period_last12')).selected,
      isTrue,
    );
    // In December this year is the same range: only one chip is selected.
    expect(
      tester.widget<ChoiceChip>(key('customer360_period_year')).selected,
      isFalse,
    );
  });

  testWidgets('without a sales section: no sales tiles, no top products, no '
      'refunds; aging and credit stay', (tester) async {
    harness.repository.customerResult = aCustomer360(
      sales: null,
      topProducts: null,
    );
    await pump(tester);

    expect(key('customer360_kpis'), findsNothing);
    expect(key('customer360_top_products'), findsNothing);
    expect(key('customer360_refunds'), findsNothing);
    expect(harness.repository.detailCalls, isEmpty);
    expect(key('customer360_aging'), findsOneWidget);
    expect(key('customer360_credit'), findsOneWidget);
  });

  testWidgets('without a receivable section: no aging and no credit card', (
    tester,
  ) async {
    harness.repository.customerResult = aCustomer360(aging: null);
    await pump(tester);

    expect(key('customer360_aging'), findsNothing);
    expect(key('customer360_credit'), findsNothing);
    expect(key('customer360_kpis'), findsOneWidget);
  });

  testWidgets('margin and payments absent when not sent', (tester) async {
    harness.repository.customerResult = aCustomer360(
      sales: const Customer360Sales(
        values: {'net_sales': '125000.50', 'refunds': '1200.00'},
        change: {},
      ),
    );
    await pump(tester);

    expect(key('customer360_kpi_net_sales'), findsOneWidget);
    expect(key('customer360_kpi_margin'), findsNothing);
    expect(key('customer360_kpi_collected'), findsNothing);
  });

  for (final (coverage, shown) in [
    ('0.0782', true),
    ('0.0000', true),
    ('1.0000', false),
    (null, false),
  ]) {
    testWidgets('the margin says its share of the sales only below 100 % '
        '($coverage, #577)', (tester) async {
      final base = aCustomer360();
      harness.repository.customerResult = base.copyWith(
        sales: base.sales!.copyWith(
          values: {...base.sales!.values, 'cost_coverage': coverage},
        ),
      );
      await pump(tester);

      final line = key('customer360_kpi_margin_coverage');
      expect(key('customer360_kpi_margin_pct'), findsOneWidget);
      expect(line, shown ? findsOneWidget : findsNothing);
      if (shown) {
        final percent = harness.container
            .read(formattersProvider)
            .display
            .percent(coverage);
        expect(tester.widget<Text>(line).data, contains(percent));
      }
    });
  }

  testWidgets('Ventas netas\' change says what it is against (#595)', (
    tester,
  ) async {
    await pump(tester);
    expect(find.textContaining(' vs periodo anterior'), findsOneWidget);
  });

  testWidgets('aging rows in fixed order; a missing range is absent, not '
      'zero', (tester) async {
    await pump(tester);

    final order = [
      for (final b in ['current', '1-30', '31-60', '90+'])
        tester.getTopLeft(key('customer360_aging_$b')).dy,
    ];
    expect(order, [...order]..sort());
    expect(key('customer360_aging_61-90'), findsNothing);
    expect(find.text(_l10n.receivablesRange90), findsNothing);
  });

  testWidgets('the server\'s share shows where sent', (tester) async {
    harness.repository.customerResult = aCustomer360(
      aging: anAging(
        ranges: {AgingBucket.current: '4000.00', AgingBucket.b90Plus: null},
        shares: {AgingBucket.current: '0.4000'},
        receivable: '4000.00',
        current: '4000.00',
        overdue: null,
      ),
    );
    await pump(tester);

    expect(key('customer360_aging_share_current'), findsOneWidget);
    expect(key('customer360_aging_share_90+'), findsNothing);
  });

  testWidgets('an empty top products list reads "Sin compras en el periodo"', (
    tester,
  ) async {
    harness.repository.customerResult = aCustomer360(
      topProducts: const Customer360TopProducts(
        items: [],
        others: null,
        othersUnits: null,
      ),
    );
    await pump(tester);
    expect(find.text(_l10n.customer360TopEmpty), findsOneWidget);
  });

  testWidgets('the refunds section is absent without CustomerRefunds (22)', (
    tester,
  ) async {
    await pump(
      tester,
      who: AnalyticsHarness.user(
        rights: const {
          SystemObject.salesByCustomer: 2,
          SystemObject.accountsReceivable: 2,
        },
      ),
    );
    expect(key('customer360_refunds'), findsNothing);
    expect(harness.repository.detailCalls, isEmpty);
  });

  testWidgets('a refund row opens its refund', (tester) async {
    await pump(tester);
    await tester.ensureVisible(find.text('D-300'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('D-300'));
    await tester.pumpAndSettle();
    expect(opened!.path, '/sales/refunds/300');
  });

  testWidgets('the subline is absent without Customers (2) read, and the '
      'customer is not read', (tester) async {
    await pump(
      tester,
      who: AnalyticsHarness.user(rights: _salesReceivablesRefunds),
    );
    expect(key('customer360_subline'), findsNothing);
    verifyNever(() => customers.get(customerId: any(named: 'customerId')));
  });

  testWidgets('an unknown customer reads "Cliente no encontrado" with the '
      'back button', (tester) async {
    harness.repository.customerHandler = (_) async =>
        throw const AppError.notFound(
          'Customer not found',
          ApiProblem(
            codeName: 'resource.not_found',
            code: api.ErrorCode.resourcePeriodNotFound,
            params: {'resource': 'customer'},
          ),
        );
    await pump(tester);

    expect(key('customer360_not_found'), findsOneWidget);
    expect(find.text(_l10n.customer360NotFound), findsOneWidget);
    expect(key('record_back_button'), findsOneWidget);
  });

  testWidgets('an address whose id does not parse is not found', (
    tester,
  ) async {
    await pump(tester, location: '/analytics/customers/abc');
    expect(key('customer360_not_found'), findsOneWidget);
    expect(harness.repository.customerCalls, isEmpty);
  });

  testWidgets('a branch-scoped user sees the company-wide note, no branch '
      'choice, and no account link without 18', (tester) async {
    await pump(
      tester,
      who: AnalyticsHarness.user(
        rights: const {
          SystemObject.salesByCustomer: 2,
          SystemObject.customerDebtReport: 2,
        },
      ),
    );
    expect(key('customer360_company_wide'), findsOneWidget);
    expect(key('customer360_filters'), findsNothing);
    expect(key('customer360_open_account'), findsNothing);
  });

  testWidgets('the period chips change the request', (tester) async {
    await pump(tester);
    await tester.tap(key('customer360_period_lastMonth'));
    await tester.pumpAndSettle();

    final last = harness.repository.customerCalls.last;
    expect(last.start, DateTime(2026, 11, 1));
    expect(last.end, DateTime(2026, 11, 30));
    expect(
      tester.widget<ChoiceChip>(key('customer360_period_lastMonth')).selected,
      isTrue,
    );

    await tester.tap(key('customer360_period_year'));
    await tester.pumpAndSettle();
    expect(harness.repository.customerCalls.last.start, DateTime(2026, 1, 1));
    expect(harness.repository.customerCalls.last.end, DateTime(2026, 12, 16));
  });

  testWidgets('the branch from the address is requested, and "Todas las '
      'sucursales" drops it', (tester) async {
    await pump(tester, location: '/analytics/customers/9?facility=51');
    expect(harness.repository.customerCalls.single.facilityId, 51);

    await tester.tap(key('customer360_filters'));
    await tester.pumpAndSettle();
    expect(key('customer360_facility'), findsOneWidget);
    await tester.tap(key('customer360_facility_all'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
    await tester.pumpAndSettle();
    expect(harness.repository.customerCalls.last.facilityId, isNull);
  });

  testWidgets('Exportar… opens the dialog with the customer source', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(key('customer360_export'));
    await tester.pumpAndSettle();

    final dialog = tester.widget<AnalyticsExportDialog>(
      find.byType(AnalyticsExportDialog),
    );
    final source = dialog.source as CustomerExportSource;
    expect(source.request.customer, 9);
    expect(source.customerCode, 'C-009');
  });

  testWidgets('the days between orders page in the KPI group', (tester) async {
    await pump(tester);
    // Última compra, Pedidos por mes, then Días entre compras.
    for (var i = 0; i < 2; i++) {
      await tester.tap(key('customer360_kpi_more_next'));
      await tester.pumpAndSettle();
    }
    Finder inGroup(Finder f) =>
        find.descendant(of: key('customer360_kpi_more'), matching: f);
    expect(
      inGroup(find.text(_l10n.customer360KpiDaysBetweenOrders)),
      findsOneWidget,
    );
    expect(inGroup(find.text('8.69', findRichText: true)), findsOneWidget);
  });

  testWidgets('a past month-end balance reads "Saldo al" and its rows open '
      'at that day (mbe-api#388)', (tester) async {
    harness.repository.customerResult = aCustomer360(
      aging: anAging(day: DateTime(2026, 11, 30)),
    );
    await pump(tester);

    // The dates line names the period; the card alone names the balance's day.
    expect(find.text('2026-01-01 – 2026-12-18'), findsOneWidget);
    expect(find.text(_l10n.customer360AgingPast), findsOneWidget);
    expect(find.text(_l10n.customer360Aging), findsNothing);
    expect(find.text(_l10n.customer360BalanceAt('2026-11-30')), findsOneWidget);
    await tester.ensureVisible(key('customer360_aging_90+'));
    await tester.pumpAndSettle();
    await tester.tap(key('customer360_aging_90+'));
    await tester.pumpAndSettle();
    final q = DetailQuery.fromUri(opened!)!;
    expect(q.start, DateTime(2026, 11, 30));
    expect(q.end, DateTime(2026, 11, 30));
  });

  testWidgets('with SalesOrders (7) an aging row opens its orders', (
    tester,
  ) async {
    await pump(tester);
    await tester.ensureVisible(key('customer360_aging_90+'));
    await tester.pumpAndSettle();
    await tester.tap(key('customer360_aging_90+'));
    await tester.pumpAndSettle();

    final uri = opened!;
    expect(uri.path, analyticsDetailPath);
    final q = DetailQuery.fromUri(uri)!;
    expect(q.kind, api.DetailKind.receivables);
    expect(q.start, DateTime(2026, 12, 16));
    expect(q.end, DateTime(2026, 12, 16));
    expect(
      q.filters,
      containsAll([
        (dimension: api.DimensionKey.customer, value: '9'),
        (dimension: api.DimensionKey.agingBucket, value: '90+'),
      ]),
    );
  });

  testWidgets('a range at zero does not tap (#600)', (tester) async {
    harness.repository.customerResult = aCustomer360(
      aging: anAging(
        ranges: {AgingBucket.current: '0.0000', AgingBucket.b90Plus: '3000.00'},
      ),
    );
    await pump(tester);
    expect(
      tester.widget(key('customer360_aging_current')),
      isA<KeyedSubtree>(),
    );
    expect(tester.widget(key('customer360_aging_90+')), isA<InkWell>());
  });

  testWidgets('without SalesOrders (7) the aging rows and the sales tiles do '
      'not tap', (tester) async {
    await pump(
      tester,
      who: AnalyticsHarness.user(rights: _salesReceivablesRefunds),
    );
    expect(
      find.descendant(
        of: key('customer360_aging_90+'),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
    expect(
      find.ancestor(
        of: key('customer360_aging_90+'),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
    await tester.tap(key('customer360_kpi_net_sales'));
    await tester.pumpAndSettle();
    expect(opened, isNull);
  });

  testWidgets('Ventas netas opens the customer\'s orders for the period', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(key('customer360_kpi_net_sales'));
    await tester.pumpAndSettle();

    final q = DetailQuery.fromUri(opened!)!;
    expect(q.kind, api.DetailKind.orders);
    expect(q.start, DateTime(2026, 1, 1));
    expect(q.end, DateTime(2026, 12, 18));
    expect(q.filters, [(dimension: api.DimensionKey.customer, value: '9')]);
  });

  testWidgets('Devoluciones opens the customer\'s refunds', (tester) async {
    await pump(tester);
    await tester.tap(key('customer360_kpi_refunds'));
    await tester.pumpAndSettle();

    final q = DetailQuery.fromUri(opened!)!;
    expect(q.kind, api.DetailKind.refunds);
    expect(q.filters, [(dimension: api.DimensionKey.customer, value: '9')]);
  });

  testWidgets('a period before the history shows the localized '
      'analytics.before_history message', (tester) async {
    harness.repository.customerHandler = (_) async =>
        throw const AppError.validation(
          [],
          'No receivables history before 2025-01-31',
          ApiProblem(
            codeName: 'analytics.before_history',
            code: api.ErrorCode.analyticsPeriodBeforeHistory,
            params: {'history': 'receivables', 'earliest': '2025-01-31'},
          ),
        );
    await pump(
      tester,
      location: '/analytics/customers/9?from=2024-01-01&to=2024-12-31',
    );

    expect(harness.repository.customerCalls.single.start, DateTime(2024));
    expect(
      find.textContaining(_l10n.analyticsFamilyReceivables.toLowerCase()),
      findsOneWidget,
    );
    expect(find.textContaining('2025-01-31'), findsOneWidget);
    expect(find.textContaining('No receivables history'), findsNothing);
    expect(key('list_state_retry_button'), findsOneWidget);
  });

  testWidgets('a refused period shows the localized analytics.period_invalid '
      'text, never the server\'s', (tester) async {
    harness.repository.customerHandler = (_) async =>
        throw const AppError.validation(
          [],
          'Invalid period',
          ApiProblem(
            codeName: 'analytics.period_invalid',
            code: api.ErrorCode.analyticsPeriodPeriodInvalid,
            params: {'max_days': 1826},
          ),
        );
    await pump(tester);

    expect(find.textContaining('El periodo no es válido'), findsOneWidget);
    expect(find.text('Invalid period'), findsNothing);
  });

  testWidgets('the compact tier is one column that does not overflow', (
    tester,
  ) async {
    await pump(tester, surface: AnalyticsHarness.phone);
    expect(tester.takeException(), isNull);
    final credit = tester.getTopLeft(key('customer360_credit')).dy;
    final aging = tester.getTopLeft(key('customer360_aging')).dy;
    expect(credit, lessThan(aging));
  });

  testWidgets('Guardar vista opens the dialog', (tester) async {
    harness.repository.customerResult = aCustomer360();
    await pump(tester);
    expect(key('customer360_save_view'), findsOneWidget);
    await tester.tap(key('customer360_save_view'));
    await tester.pumpAndSettle();
    expect(key('save_view_dialog'), findsOneWidget);
  });

  group('in December this year is the last 12 months too (#564)', () {
    bool selected(WidgetTester tester, String k) =>
        tester.widget<ChoiceChip>(key('customer360_period_$k')).selected;

    testWidgets('the pressed chip is the selected one, and the figures are '
        'not asked for again', (tester) async {
      final router = await pump(tester);
      expect(selected(tester, 'last12'), isTrue);
      final calls = harness.repository.customerCalls.length;

      await tester.tap(key('customer360_period_year'));
      await tester.pumpAndSettle();
      expect(selected(tester, 'year'), isTrue);
      expect(selected(tester, 'last12'), isFalse);
      expect(currentRouteUri(router).queryParameters, {
        'from': '2026-01-01',
        'to': '2026-12-16',
        'period': 'this-year',
      });
      expect(harness.repository.customerCalls, hasLength(calls));

      await tester.tap(key('customer360_period_last12'));
      await tester.pumpAndSettle();
      expect(selected(tester, 'last12'), isTrue);
      expect(currentRouteUri(router).queryParameters, isEmpty);
    });

    testWidgets('another period clears it', (tester) async {
      final router = await pump(
        tester,
        location:
            '/analytics/customers/9?from=2026-01-01&to=2026-12-16'
            '&period=this-year',
      );
      expect(selected(tester, 'year'), isTrue);

      await tester.tap(key('customer360_period_lastMonth'));
      await tester.pumpAndSettle();
      expect(selected(tester, 'lastMonth'), isTrue);
      expect(
        currentRouteUri(router).queryParameters,
        isNot(contains('period')),
      );
    });
  });
}
