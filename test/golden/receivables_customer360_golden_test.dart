import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/app/router/shell_safe_router.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/accounts/data/receivables_analytics_repository_impl.dart';
import 'package:mbe_ui/features/accounts/data/receivables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_screen.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/customer360/customer360_screen.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/customer_repository.dart';

import '../unit/features/accounts/fake_receivables_analytics_repository.dart';
import '../unit/features/accounts/fake_receivables_repository.dart';
import '../unit/features/analytics/customer360_fixtures.dart';
import '../unit/features/analytics/fake_analytics_repository.dart';
import '../widget/features/analytics/analytics_harness.dart'
    show AnalyticsHarness;
import 'golden_harness.dart';

class _MockCustomerRepository extends Mock implements CustomerRepository {}

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._user);
  final User _user;
  @override
  Future<AuthState> build() async =>
      AuthState.authenticated(token: 't', user: _user);
}

/// Spec 088 T038 — Cuentas por cobrar with the collection tiles, Cliente 360
/// with every section, and Cliente 360 with only the receivables sections
/// (the server nulls sales and top products for a user without 34), light
/// and dark, compact (narrow) and expanded (wide), over a router so the
/// screens can write their address. Faked data, today fixed.
///
/// Goldens are checked on the CI machine (mbe-ui#209), not locally.
void main() {
  late FakeReceivablesRepository receivables;
  late FakeReceivablesAnalyticsRepository collection;
  late FakeAnalyticsRepository analytics;
  late _MockCustomerRepository customers;

  setUpAll(loadGoldenFonts);
  setUp(() {
    receivables = FakeReceivablesRepository();
    collection = FakeReceivablesAnalyticsRepository();
    analytics = FakeAnalyticsRepository()
      ..customerResult = aCustomer360(lastPurchase: DateTime(2026, 12, 10))
      ..detailResult = DetailPage(
        asOf: DateTime(2026, 12, 16, 10),
        page: CatalogPage(
          items: [
            api.AnalyticsDetailItem(
              (b) => b
                ..kind = api.DetailKind.refunds
                ..id = 300
                ..folio = 'D-300'
                ..date = DateTime.utc(2026, 11, 3, 18)
                ..amount = '1200.00',
            ),
          ],
          total: 1,
          pageIndex: 0,
          pageSize: kDetailPageSize,
        ),
        sums: const {'amount': '1200.00'},
      );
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

  Future<void> matrix(
    WidgetTester tester,
    String name,
    String location,
    String routePath,
    User who,
    Widget Function(GoRouterState state) screen,
  ) => expectGoldenMatrix(
    tester,
    name,
    (brightness, width) {
      final router = ShellSafeGoRouter(
        initialLocation: location,
        routes: [
          GoRoute(
            path: routePath,
            builder: (_, state) => Scaffold(body: screen(state)),
          ),
        ],
      );
      addTearDown(router.dispose);
      return Router.withConfig(
        key: ValueKey('$brightness$width'),
        config: router,
      );
    },
    overrides: [
      authProvider.overrideWith(() => _FixedAuthNotifier(who)),
      receivablesRepositoryProvider.overrideWithValue(receivables),
      receivablesAnalyticsRepositoryProvider.overrideWithValue(collection),
      analyticsRepositoryProvider.overrideWithValue(analytics),
      customerRepositoryProvider.overrideWithValue(customers),
      analyticsTodayProvider.overrideWithValue(DateTime(2026, 12, 18)),
      facilityDisplayNameProvider.overrideWith(
        (ref, id) async => 'Sucursal $id',
      ),
      employeeDisplayNameProvider.overrideWith(
        (ref, id) async => 'Empleado $id',
      ),
      customerDisplayNameProvider.overrideWith(
        (ref, id) async => 'Cliente $id',
      ),
    ],
  );

  Widget customer360(GoRouterState state) => Customer360Screen(
    customerId: int.tryParse(state.pathParameters['customerId']!),
    query: ListQuery.fromUri(state.uri),
  );

  testWidgets('Cuentas por cobrar: with the collection tiles', (tester) async {
    await matrix(
      tester,
      'receivables_collection',
      receivablesPath,
      receivablesPath,
      AnalyticsHarness.admin(),
      (state) => ReceivablesSummaryScreen(query: ListQuery.fromUri(state.uri)),
    );
  });

  testWidgets('Cliente 360: every section', (tester) async {
    await matrix(
      tester,
      'customer360_full',
      '$analyticsCustomersPath/9',
      '$analyticsCustomersPath/:customerId',
      AnalyticsHarness.admin(),
      customer360,
    );
  });

  testWidgets('Cliente 360: only the receivables sections', (tester) async {
    analytics.customerResult = aCustomer360(
      sales: null,
      topProducts: null,
      lastPurchase: DateTime(2026, 12, 10),
    );
    await matrix(
      tester,
      'customer360_receivables_only',
      '$analyticsCustomersPath/9',
      '$analyticsCustomersPath/:customerId',
      // Receivables (18) only: no sales (34), so the server nulls sales and
      // top products.
      AnalyticsHarness.user(rights: const {SystemObject.accountsReceivable: 2}),
      customer360,
    );
  });
}
