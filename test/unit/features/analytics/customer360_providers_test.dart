import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/presentation/customer360/customer360_providers.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/customer_repository.dart';

import 'fake_analytics_repository.dart';

class _MockCustomerRepository extends Mock implements CustomerRepository {}

const _customer = Customer(
  customerId: 9,
  code: 'C-009',
  name: 'Ferretería El Clavo',
  creditLimit: '50000.00',
  creditDays: 30,
  priceList: PriceListRef(id: 1, name: 'General'),
  status: EntityStatus.active,
);

User _user(Map<SystemObject, int> rights) => User(
  userId: 'analyst',
  email: 'analyst@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    for (final e in rights.entries)
      Privilege(systemObject: e.key, rawValue: e.value),
  ],
);

/// Spec 088 T021: Cliente 360's providers.
void main() {
  late FakeAnalyticsRepository analytics;
  late _MockCustomerRepository customers;

  ProviderContainer container(Map<SystemObject, int> rights) {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        analyticsRepositoryProvider.overrideWithValue(analytics),
        customerRepositoryProvider.overrideWithValue(customers),
        accessControlProvider.overrideWithValue(
          AccessControlService(
            AuthState.authenticated(token: 't', user: _user(rights)),
          ),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    analytics = FakeAnalyticsRepository();
    customers = _MockCustomerRepository();
    when(() => customers.get(customerId: 9)).thenAnswer((_) async => _customer);
  });

  final query = Customer360Query(
    customerId: 9,
    start: DateTime(2026, 1, 1),
    end: DateTime(2026, 12, 18),
  );

  group('customer360Provider', () {
    test('asks once per query, and again when the query changes', () async {
      final c = container(const {SystemObject.salesByCustomer: 2});
      final sub = c.listen(customer360Provider(query), (_, _) {});
      addTearDown(sub.close);
      await c.read(customer360Provider(query).future);
      await c.read(customer360Provider(query).future);
      expect(analytics.customerCalls, [query]);

      final other = query.copyWith(facilityId: 51);
      await c.read(customer360Provider(other).future);
      expect(analytics.customerCalls, [query, other]);
    });
  });

  group('customer360HeaderProvider', () {
    test('reads the customer with Customers (2) read', () async {
      final c = container(const {SystemObject.customers: 2});
      final header = await c.read(customer360HeaderProvider(9).future);
      expect(header?.code, 'C-009');
      expect(header?.creditDays, 30);
      verify(() => customers.get(customerId: 9)).called(1);
    });

    test('is null and requests nothing without Customers (2) read', () async {
      final c = container(const {SystemObject.salesByCustomer: 2});
      expect(await c.read(customer360HeaderProvider(9).future), isNull);
      verifyNever(() => customers.get(customerId: any(named: 'customerId')));
    });
  });
}
