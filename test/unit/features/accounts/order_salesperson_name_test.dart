import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/order_salesperson_name.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';

import 'accounts_test_access.dart';

void main() {
  late List<int> lookups;

  ProviderContainer containerFor(
    AccessControlService access, {
    Map<int, String?> names = const {3: 'Laura Paz'},
  }) {
    lookups = [];
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        accessControlProvider.overrideWithValue(access),
        employeeDisplayNameProvider.overrideWith((ref, id) async {
          lookups.add(id);
          return names[id];
        }),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('a reader of Employees gets the name', () async {
    final container = containerFor(accessFor({SystemObject.employees: read}));

    expect(
      await container.read(orderSalespersonNameProvider(3).future),
      'Laura Paz',
    );
  });

  test('an administrator gets the name', () async {
    final container = containerFor(accessFor(const {}, administrator: true));

    expect(
      await container.read(orderSalespersonNameProvider(3).future),
      'Laura Paz',
    );
  });

  test('without Employees read there is no name and no request', () async {
    final container = containerFor(accessFor(scopedReader));

    expect(
      await container.read(orderSalespersonNameProvider(3).future),
      isNull,
    );
    expect(lookups, isEmpty);
  });

  test('a read of other catalogs does not stand in for Employees', () async {
    final container = containerFor(
      accessFor({
        SystemObject.customers: read,
        SystemObject.suppliers: read,
        SystemObject.employees: 1, // create only, no read bit
      }),
    );

    expect(
      await container.read(orderSalespersonNameProvider(3).future),
      isNull,
    );
    expect(lookups, isEmpty);
  });

  test('an employee that no longer exists reads as null, not an id', () async {
    final container = containerFor(
      accessFor({SystemObject.employees: read}),
      names: const {},
    );

    expect(
      await container.read(orderSalespersonNameProvider(99).future),
      isNull,
    );
  });

  test(
    'each employee is looked up once, however many orders name them',
    () async {
      final container = containerFor(accessFor({SystemObject.employees: read}));
      container.listen(orderSalespersonNameProvider(3), (_, _) {});

      await container.read(orderSalespersonNameProvider(3).future);
      await container.read(orderSalespersonNameProvider(3).future);

      expect(lookups, [3]);
    },
  );
}
