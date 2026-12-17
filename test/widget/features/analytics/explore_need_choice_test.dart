import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_screen.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/customer_repository.dart';

import 'analytics_harness.dart';

class _MockCustomerRepository extends Mock implements CustomerRepository {}

/// "Más vendidos de un cliente" as Reportes opens it (FR-018).
const _bestSellersOfCustomer =
    '$analyticsExplorePath?m=net_sales&m=units_sold&d=product&top=20'
    '&sort=-units_sold&need=customer';

void main() {
  late AnalyticsHarness harness;
  late _MockCustomerRepository customers;

  setUp(() {
    harness = AnalyticsHarness();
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

  Future<GoRouter> pump(
    WidgetTester tester,
    String location,
  ) => harness.pumpRouter(
    tester,
    location: location,
    who: AnalyticsHarness.admin(),
    // Tall, so the lazy parts of the screen are all built.
    surface: const Size(1280, 2400),
    extraOverrides: [customerRepositoryProvider.overrideWithValue(customers)],
    routes: [
      GoRoute(
        path: analyticsExplorePath,
        // The shell gives the screen its Scaffold.
        builder: (_, state) =>
            Scaffold(body: ExploreScreen(query: ListQuery.fromUri(state.uri))),
      ),
    ],
  );

  testWidgets('a need in the address shows the choice and sends nothing', (
    tester,
  ) async {
    await pump(tester, _bestSellersOfCustomer);

    expect(key('explore_needs_choice'), findsOne);
    expect(find.text('Este reporte necesita un cliente'), findsOne);
    expect(key('explore_need_customer'), findsOne);
    expect(harness.repository.queryCalls, isEmpty);
  });

  testWidgets('picking runs exactly one request with the filter', (
    tester,
  ) async {
    final router = await pump(tester, _bestSellersOfCustomer);

    await tester.enterText(
      find.descendant(
        of: key('explore_need_customer'),
        matching: find.byType(TextFormField),
      ),
      'f',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(harness.repository.queryCalls, isEmpty);

    await tester.tap(find.text('Ferretería Sol').last);
    await tester.pumpAndSettle();

    expect(key('explore_needs_choice'), findsNothing);
    expect(harness.repository.queryCalls, hasLength(1));
    final request = harness.repository.queryCalls.single;
    expect(request.measures, [
      api.MeasureKey.netSales,
      api.MeasureKey.unitsSold,
    ]);
    expect(request.filters, hasLength(1));
    expect(request.filters!.single.dimension, api.DimensionKey.customer);
    expect(request.filters!.single.values, ['12']);

    final uri = router.routerDelegate.currentConfiguration.uri;
    expect(uri.queryParameters.containsKey('need'), isFalse);
    expect(uri.queryParametersAll['f'], ['customer:12']);
  });
}
