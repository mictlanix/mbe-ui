import 'package:flutter/material.dart' show Icons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/navigation/nav_destination.dart';
import 'package:mbe_ui/core/navigation/nav_destinations.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';

/// Spec 049 FR-003/FR-004: the exchange-rates destination exists only on a
/// multi-currency deployment, on top of its privilege gate.
void main() {
  const exchangeRatesReader = Privilege(
    systemObject: SystemObject.exchangeRates,
    rawValue: 2,
  );

  List<NavItem> visibleTree({
    required bool multiCurrency,
    required bool administrator,
    List<Privilege> privileges = const [],
    bool readsOwnCommissionsOnly = false,
  }) {
    final user = User(
      userId: 'u',
      email: 'u@example.com',
      administrator: administrator,
      readsOwnCommissionsOnly: readsOwnCommissionsOnly,
      status: EntityStatus.active,
      sessionVersion: 1,
      privileges: privileges,
    );
    final container = ProviderContainer(
      overrides: [
        multiCurrencyEnabledProvider.overrideWithValue(multiCurrency),
        accessControlProvider.overrideWithValue(
          AccessControlService(AuthState.authenticated(token: 't', user: user)),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container.read(navDestinationsProvider);
  }

  Set<String> visibleIds({
    required bool multiCurrency,
    required bool administrator,
    List<Privilege> privileges = const [],
    bool readsOwnCommissionsOnly = false,
  }) => {
    for (final item in visibleTree(
      multiCurrency: multiCurrency,
      administrator: administrator,
      privileges: privileges,
      readsOwnCommissionsOnly: readsOwnCommissionsOnly,
    ))
      ...switch (item) {
        NavDestination() => [item.id],
        NavGroup() => item.children.map((d) => d.id),
      },
  };

  test('off: the entry is hidden even for an administrator', () {
    expect(
      visibleIds(multiCurrency: false, administrator: true),
      isNot(contains('exchange-rates')),
    );
  });

  test('on: an administrator sees it', () {
    expect(
      visibleIds(multiCurrency: true, administrator: true),
      contains('exchange-rates'),
    );
  });

  test('on: the privilege gate still applies', () {
    expect(
      visibleIds(multiCurrency: true, administrator: false),
      isNot(contains('exchange-rates')),
    );
    expect(
      visibleIds(
        multiCurrency: true,
        administrator: false,
        privileges: const [exchangeRatesReader],
      ),
      contains('exchange-rates'),
    );
  });

  test('the option does not hide other destinations', () {
    expect(
      visibleIds(multiCurrency: false, administrator: true),
      contains('price-lists'),
    );
  });

  test('routeRequiresMultiCurrency covers the destination and its records', () {
    expect(routeRequiresMultiCurrency('/exchange-rates'), isTrue);
    expect(routeRequiresMultiCurrency('/exchange-rates/new'), isTrue);
    expect(routeRequiresMultiCurrency('/exchange-rates/7'), isTrue);
    expect(routeRequiresMultiCurrency('/products'), isFalse);
    expect(routeRequiresMultiCurrency('/exchange-rates-archive'), isFalse);
  });

  group('Pagos destination (spec 054 FR-001)', () {
    test('a user without Customer Payments read has no entry', () {
      expect(
        visibleIds(multiCurrency: false, administrator: false),
        isNot(contains('payments')),
      );
      // POS read alone is not enough: a payment is permissioned separately.
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.pos, rawValue: 2),
          ],
        ),
        isNot(contains('payments')),
      );
    });

    test('a user with Customer Payments read has the entry', () {
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.customerPayments, rawValue: 2),
          ],
        ),
        contains('payments'),
      );
    });

    test('an administrator has the entry', () {
      expect(
        visibleIds(multiCurrency: false, administrator: true),
        contains('payments'),
      );
    });
  });

  group('Notas de crédito destination (spec 056 FR-013)', () {
    test('a user without Credit Payments read has no entry', () {
      expect(
        visibleIds(multiCurrency: false, administrator: false),
        isNot(contains('credit-notes')),
      );
      // Customer Payments read alone is not enough: a credit note is
      // permissioned separately, as Credit Payments (83).
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.customerPayments, rawValue: 2),
          ],
        ),
        isNot(contains('credit-notes')),
      );
    });

    test('a user with Credit Payments read has the entry', () {
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.creditPayments, rawValue: 2),
          ],
        ),
        contains('credit-notes'),
      );
    });

    test('an administrator has the entry', () {
      expect(
        visibleIds(multiCurrency: false, administrator: true),
        contains('credit-notes'),
      );
    });

    test('it sits right after Pagos', () {
      final container = ProviderContainer(
        overrides: [
          multiCurrencyEnabledProvider.overrideWithValue(false),
          accessControlProvider.overrideWithValue(
            AccessControlService(
              AuthState.authenticated(
                token: 't',
                user: const User(
                  userId: 'u',
                  email: 'u@example.com',
                  administrator: true,
                  status: EntityStatus.active,
                  sessionVersion: 1,
                  privileges: [],
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final ids = [
        for (final item in container.read(navDestinationsProvider))
          ...switch (item) {
            NavDestination() => [item.id],
            NavGroup() => item.children.map((d) => d.id),
          },
      ];

      // Verificación de pagos sits between Pagos and Notas de crédito
      // (spec 060), so a user holding both rights sees them in that order.
      expect(ids.indexOf('credit-notes'), greaterThan(ids.indexOf('payments')));
    });
  });

  group('Verificación de pagos destination (spec 060 FR-001)', () {
    test('a user without Payments Verification read has no entry', () {
      expect(
        visibleIds(multiCurrency: false, administrator: false),
        isNot(contains('payment-verification')),
      );
      // Customer Payments read alone is not enough: verification is its own
      // right, on the server too.
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.customerPayments, rawValue: 2),
          ],
        ),
        isNot(contains('payment-verification')),
      );
    });

    test('a user with Payments Verification read has the entry', () {
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(
              systemObject: SystemObject.paymentsVerification,
              rawValue: 2,
            ),
          ],
        ),
        contains('payment-verification'),
      );
    });

    test('an administrator has the entry', () {
      expect(
        visibleIds(multiCurrency: false, administrator: true),
        contains('payment-verification'),
      );
    });

    test('it sits right after Pagos, on its own branch', () {
      final container = ProviderContainer(
        overrides: [
          multiCurrencyEnabledProvider.overrideWithValue(false),
          accessControlProvider.overrideWithValue(
            AccessControlService(
              AuthState.authenticated(
                token: 't',
                user: const User(
                  userId: 'u',
                  email: 'u@example.com',
                  administrator: true,
                  status: EntityStatus.active,
                  sessionVersion: 1,
                  privileges: [],
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final destinations = [
        for (final item in container.read(navDestinationsProvider))
          ...switch (item) {
            NavDestination() => [item],
            NavGroup() => item.children.whereType<NavDestination>(),
          },
      ];
      final ids = [for (final d in destinations) d.id];

      expect(ids.indexOf('payment-verification'), ids.indexOf('payments') + 1);
      expect(
        destinations
            .firstWhere((d) => d.id == 'payment-verification')
            .branchIndex,
        25,
      );
    });
  });

  group('Devoluciones destination (spec 057 FR-013)', () {
    test('a user without Customer Refunds read has no entry', () {
      expect(
        visibleIds(multiCurrency: false, administrator: false),
        isNot(contains('refunds')),
      );
      // Customer Payments and Credit Payments read are not enough: a refund
      // is permissioned on its own.
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.customerPayments, rawValue: 2),
            Privilege(systemObject: SystemObject.creditPayments, rawValue: 2),
          ],
        ),
        isNot(contains('refunds')),
      );
    });

    test('a user with Customer Refunds read has the entry', () {
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.customerRefunds, rawValue: 2),
          ],
        ),
        contains('refunds'),
      );
    });

    test('an administrator has the entry', () {
      expect(
        visibleIds(multiCurrency: false, administrator: true),
        contains('refunds'),
      );
    });

    test('it sits right after Notas de crédito, on branch 24', () {
      final container = ProviderContainer(
        overrides: [
          multiCurrencyEnabledProvider.overrideWithValue(false),
          accessControlProvider.overrideWithValue(
            AccessControlService(
              AuthState.authenticated(
                token: 't',
                user: const User(
                  userId: 'u',
                  email: 'u@example.com',
                  administrator: true,
                  status: EntityStatus.active,
                  sessionVersion: 1,
                  privileges: [],
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final destinations = [
        for (final item in container.read(navDestinationsProvider))
          ...switch (item) {
            NavDestination() => [item],
            NavGroup() => item.children,
          },
      ];
      final ids = [for (final d in destinations) d.id];

      expect(ids.indexOf('refunds'), ids.indexOf('credit-notes') + 1);
      expect(destinations.firstWhere((d) => d.id == 'refunds').branchIndex, 24);
    });
  });
  group('Órdenes de entrega destination (spec 061 FR-001, C1)', () {
    test('a user without Delivery Orders read has no entry', () {
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.salesOrders, rawValue: 2),
          ],
        ),
        isNot(contains('delivery-orders')),
      );
    });

    test('a user with Delivery Orders read has the entry', () {
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.deliveryOrders, rawValue: 2),
          ],
        ),
        contains('delivery-orders'),
      );
    });

    test(
      'it sits after Cajas in Operación, ahead of vehicles and operators, on branch 26',
      () {
        final container = ProviderContainer(
          overrides: [
            multiCurrencyEnabledProvider.overrideWithValue(false),
            accessControlProvider.overrideWithValue(
              AccessControlService(
                AuthState.authenticated(
                  token: 't',
                  user: const User(
                    userId: 'u',
                    email: 'u@example.com',
                    administrator: true,
                    status: EntityStatus.active,
                    sessionVersion: 1,
                    privileges: [],
                  ),
                ),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);
        final items = container.read(navDestinationsProvider);
        final operation =
            items.firstWhere((i) => i is NavGroup && i.id == 'operation')
                as NavGroup;
        final ids = [for (final d in operation.children) d.id];
        // Tickets de gasto (spec 081) sits between them.
        expect(
          ids.indexOf('delivery-orders'),
          ids.indexOf('expense-vouchers') + 1,
        );
        expect(ids.sublist(ids.indexOf('delivery-orders')), [
          'delivery-orders',
          'delivery-order-approval',
          'for-delivery',
          'delivery-itineraries',
          'vehicles',
          'vehicle-operators',
        ]);
        final others = [
          for (final g in items.whereType<NavGroup>().where(
            (g) => g.id != 'operation',
          ))
            for (final d in g.children) d.id,
        ];
        expect(others, isNot(contains('delivery-orders')));
        expect(others, isNot(contains('vehicles')));
        expect(others, isNot(contains('vehicle-operators')));
        expect(
          operation.children
              .firstWhere((d) => d.id == 'delivery-orders')
              .branchIndex,
          NavBranch.deliveryOrders,
        );
        expect(NavBranch.deliveryOrders, 26);
      },
    );
  });

  group('Aprobación de entregas destination (spec 062 FR-001, C1)', () {
    test('a user without Delivery Order Approval read has no entry, even '
        'with Delivery Orders read', () {
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.deliveryOrders, rawValue: 2),
          ],
        ),
        isNot(contains('delivery-order-approval')),
      );
    });

    test('a user with Delivery Order Approval read has the entry, and no '
        'Delivery Orders entry unless they hold that right too', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(
            systemObject: SystemObject.deliveryOrderApproval,
            rawValue: 2,
          ),
        ],
      );
      expect(ids, contains('delivery-order-approval'));
      expect(ids, isNot(contains('delivery-orders')));
    });

    test('it sits right after Órdenes de entrega in Operación, on branch 27 '
        'at /sales/delivery-order-approval', () {
      final container = ProviderContainer(
        overrides: [
          multiCurrencyEnabledProvider.overrideWithValue(false),
          accessControlProvider.overrideWithValue(
            AccessControlService(
              AuthState.authenticated(
                token: 't',
                user: const User(
                  userId: 'u',
                  email: 'u@example.com',
                  administrator: true,
                  status: EntityStatus.active,
                  sessionVersion: 1,
                  privileges: [],
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final operation =
          container
                  .read(navDestinationsProvider)
                  .firstWhere((i) => i is NavGroup && i.id == 'operation')
              as NavGroup;
      final ids = [for (final d in operation.children) d.id];
      expect(
        ids.indexOf('delivery-order-approval'),
        ids.indexOf('delivery-orders') + 1,
      );
      final entry = operation.children.firstWhere(
        (d) => d.id == 'delivery-order-approval',
      );
      expect(entry.branchIndex, NavBranch.deliveryOrderApproval);
      expect(entry.route, '/sales/delivery-order-approval');
      expect(NavBranch.deliveryOrderApproval, 27);
    });
  });
  group('Por entregar destination (spec 063 FR-001, C1)', () {
    test('a user without For Delivery read has no entry, even with Delivery '
        'Orders and Delivery Order Approval read', () {
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.deliveryOrders, rawValue: 2),
            Privilege(
              systemObject: SystemObject.deliveryOrderApproval,
              rawValue: 2,
            ),
          ],
        ),
        isNot(contains('for-delivery')),
      );
    });

    test('a user with For Delivery read has the entry, and no Delivery '
        'Orders entry unless they hold that right too', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.forDeliver, rawValue: 2),
        ],
      );
      expect(ids, contains('for-delivery'));
      expect(ids, isNot(contains('delivery-orders')));
    });

    test('it sits right after Aprobación de entregas in Operación, on branch '
        '28 at /sales/for-delivery', () {
      final container = ProviderContainer(
        overrides: [
          multiCurrencyEnabledProvider.overrideWithValue(false),
          accessControlProvider.overrideWithValue(
            AccessControlService(
              AuthState.authenticated(
                token: 't',
                user: const User(
                  userId: 'u',
                  email: 'u@example.com',
                  administrator: true,
                  status: EntityStatus.active,
                  sessionVersion: 1,
                  privileges: [],
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final operation =
          container
                  .read(navDestinationsProvider)
                  .firstWhere((i) => i is NavGroup && i.id == 'operation')
              as NavGroup;
      final ids = [for (final d in operation.children) d.id];
      expect(
        ids.indexOf('for-delivery'),
        ids.indexOf('delivery-order-approval') + 1,
      );
      final entry = operation.children.firstWhere(
        (d) => d.id == 'for-delivery',
      );
      expect(entry.branchIndex, NavBranch.forDelivery);
      expect(entry.route, '/sales/for-delivery');
      expect(NavBranch.forDelivery, 28);
    });
  });

  group('Itinerarios destination (spec 075 FR-001)', () {
    test('a user without Delivery Itineraries read has no entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.deliveryOrders, rawValue: 2),
          Privilege(systemObject: SystemObject.forDeliver, rawValue: 2),
          // Create without read still doesn't open the list.
          Privilege(
            systemObject: SystemObject.deliveryItineraries,
            rawValue: 1,
          ),
        ],
      );
      expect(ids, isNot(contains('delivery-itineraries')));
    });

    test('a user with Delivery Itineraries read has the entry, and no '
        'Delivery Orders entry unless they hold that right too', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(
            systemObject: SystemObject.deliveryItineraries,
            rawValue: 2,
          ),
        ],
      );
      expect(ids, contains('delivery-itineraries'));
      expect(ids, isNot(contains('delivery-orders')));
      expect(ids, isNot(contains('for-delivery')));
    });

    test('an administrator has the entry', () {
      expect(
        visibleIds(multiCurrency: false, administrator: true),
        contains('delivery-itineraries'),
      );
    });

    test('it sits right after Por entregar in Operación, on branch 36 at '
        '/sales/delivery-itineraries', () {
      final container = ProviderContainer(
        overrides: [
          multiCurrencyEnabledProvider.overrideWithValue(false),
          accessControlProvider.overrideWithValue(
            AccessControlService(
              AuthState.authenticated(
                token: 't',
                user: const User(
                  userId: 'u',
                  email: 'u@example.com',
                  administrator: true,
                  status: EntityStatus.active,
                  sessionVersion: 1,
                  privileges: [],
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final operation =
          container
                  .read(navDestinationsProvider)
                  .firstWhere((i) => i is NavGroup && i.id == 'operation')
              as NavGroup;
      final ids = [for (final d in operation.children) d.id];
      expect(
        ids.indexOf('delivery-itineraries'),
        ids.indexOf('for-delivery') + 1,
      );
      final entry = operation.children.firstWhere(
        (d) => d.id == 'delivery-itineraries',
      );
      expect(entry.branchIndex, NavBranch.deliveryItineraries);
      expect(entry.route, '/sales/delivery-itineraries');
      expect(NavBranch.deliveryItineraries, 36);
    });
  });

  group('Comisiones destination (spec 078)', () {
    test('a user without commissionsBySalesPerson read has no entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.expenses, rawValue: 2),
        ],
      );
      expect(ids, isNot(contains('commissions')));
    });

    test('read on commissionsBySalesPerson (112) shows the entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(
            systemObject: SystemObject.commissionsBySalesPerson,
            rawValue: 2,
          ),
        ],
      );
      expect(ids, contains('commissions'));
    });

    test('it sits right after Gastos in Finanzas, on branch 37 at '
        '/commissions', () {
      final container = ProviderContainer(
        overrides: [
          multiCurrencyEnabledProvider.overrideWithValue(false),
          accessControlProvider.overrideWithValue(
            AccessControlService(
              AuthState.authenticated(
                token: 't',
                user: const User(
                  userId: 'u',
                  email: 'u@example.com',
                  administrator: true,
                  status: EntityStatus.active,
                  sessionVersion: 1,
                  privileges: [],
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final finance =
          container
                  .read(navDestinationsProvider)
                  .firstWhere((i) => i is NavGroup && i.id == 'finance')
              as NavGroup;
      final ids = [for (final d in finance.children) d.id];
      expect(ids.indexOf('commissions'), ids.indexOf('expenses') + 1);
      final entry = finance.children.firstWhere((d) => d.id == 'commissions');
      expect(entry.branchIndex, NavBranch.commissions);
      expect(entry.route, '/commissions');
      expect(NavBranch.commissions, 37);
    });
  });

  group('Mis comisiones destination (spec 090 research R10)', () {
    test('the own-commissions flag shows it, and not Comisiones', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        readsOwnCommissionsOnly: true,
      );
      expect(ids, contains('my-commissions'));
      expect(ids, isNot(contains('commissions')));
    });

    test('a 112 holder, an administrator and a user with no access do not '
        'see it', () {
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(
              systemObject: SystemObject.commissionsBySalesPerson,
              rawValue: 2,
            ),
          ],
        ),
        isNot(contains('my-commissions')),
      );
      expect(
        visibleIds(multiCurrency: false, administrator: true),
        isNot(contains('my-commissions')),
      );
      expect(
        visibleIds(multiCurrency: false, administrator: false),
        isNot(contains('my-commissions')),
      );
    });

    test('it sits right after Comisiones in Finanzas, on branch 50 at '
        '/my-commissions', () {
      final finance =
          visibleTree(
                multiCurrency: false,
                administrator: false,
                readsOwnCommissionsOnly: true,
              ).firstWhere((i) => i is NavGroup && i.id == 'finance')
              as NavGroup;
      final ids = [for (final d in finance.children) d.id];
      expect(ids.last, 'my-commissions');
      final entry = finance.children.last;
      expect(entry.branchIndex, NavBranch.myCommissions);
      expect(entry.route, '/my-commissions');
      expect(NavBranch.myCommissions, 50);
    });
  });

  group('Solicitudes de compra destination (spec 079)', () {
    test('a user without PurchaseRequest (86) read has no Compras group', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.inventoryReceipts, rawValue: 2),
        ],
      );
      expect(ids, isNot(contains('purchase-requests')));
    });

    test('read on PurchaseRequest (86) shows the entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.purchaseRequest, rawValue: 2),
        ],
      );
      expect(ids, contains('purchase-requests'));
    });

    test('it opens the Compras group, between Inventario and Finanzas, on '
        'branch 38 at /purchases/requests', () {
      final groups = kNavigationTree.whereType<NavGroup>().toList();
      final groupIds = [for (final g in groups) g.id];
      expect(groupIds.indexOf('purchases'), groupIds.indexOf('inventory') + 1);
      expect(groupIds.indexOf('finance'), groupIds.indexOf('purchases') + 1);
      final entry = groups
          .firstWhere((g) => g.id == 'purchases')
          .children
          .first;
      expect(entry.id, 'purchase-requests');
      expect(entry.route, '/purchases/requests');
      expect(entry.branchIndex, NavBranch.purchaseRequests);
      expect(NavBranch.purchaseRequests, 38);
      expect(entry.icon, Icons.assignment_outlined);
      expect(entry.selectedIcon, Icons.assignment);
    });
  });

  group('Aprobación de solicitudes destination (spec 079)', () {
    test('read on PurchaseRequestApproval (96) alone shows the entry and '
        'the Compras group, without Solicitudes de compra', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(
            systemObject: SystemObject.purchaseRequestApproval,
            rawValue: 2,
          ),
        ],
      );
      // The Compras group shows, holding only this entry.
      expect(ids, contains('purchase-request-approval'));
      expect(ids, isNot(contains('purchase-requests')));
    });

    test('read on PurchaseRequest (86) alone shows the group without the '
        'approval entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.purchaseRequest, rawValue: 2),
        ],
      );
      expect(ids, contains('purchase-requests'));
      expect(ids, isNot(contains('purchase-request-approval')));
    });

    test('it follows Solicitudes de compra in Compras, on branch 39 at '
        '/purchases/request-approval', () {
      final entry = kNavigationTree
          .whereType<NavGroup>()
          .firstWhere((g) => g.id == 'purchases')
          .children[1];
      expect(entry.id, 'purchase-request-approval');
      expect(entry.route, '/purchases/request-approval');
      expect(entry.branchIndex, NavBranch.purchaseRequestApproval);
      expect(NavBranch.purchaseRequestApproval, 39);
      expect(entry.icon, Icons.fact_check_outlined);
      expect(entry.selectedIcon, Icons.fact_check);
    });
  });

  group('Por comprar destination (spec 080)', () {
    test('read on PurchasesOrders (20) alone shows the entry and the '
        'Compras group, without the request entries', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.purchasesOrders, rawValue: 2),
        ],
      );
      expect(ids, contains('to-purchase'));
      expect(ids, isNot(contains('purchase-requests')));
      expect(ids, isNot(contains('purchase-request-approval')));
    });

    test('without read on PurchasesOrders (20) there is no entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.purchasesOrders, rawValue: 1),
          Privilege(systemObject: SystemObject.purchaseRequest, rawValue: 2),
        ],
      );
      expect(ids, isNot(contains('to-purchase')));
    });

    test('it follows Aprobación de solicitudes in Compras, on branch 40 at '
        '/purchases/to-purchase', () {
      final entry = kNavigationTree
          .whereType<NavGroup>()
          .firstWhere((g) => g.id == 'purchases')
          .children[2];
      expect(entry.id, 'to-purchase');
      expect(entry.route, '/purchases/to-purchase');
      expect(entry.branchIndex, NavBranch.toPurchase);
      expect(NavBranch.toPurchase, 40);
      expect(entry.icon, Icons.shopping_cart_outlined);
      expect(entry.selectedIcon, Icons.shopping_cart);
      final gate = entry.gate as PrivilegeGate;
      expect(gate.object, SystemObject.purchasesOrders);
      expect(gate.right, AccessRight.read);
    });
  });

  group('Órdenes de compra destination (spec 080)', () {
    test('read on PurchasesOrders (20) alone shows the entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.purchasesOrders, rawValue: 2),
        ],
      );
      expect(ids, contains('purchase-orders'));
    });

    test('without read on PurchasesOrders (20) there is no entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.purchasesOrders, rawValue: 1),
          Privilege(systemObject: SystemObject.purchaseRequest, rawValue: 2),
        ],
      );
      expect(ids, isNot(contains('purchase-orders')));
    });

    test('it follows Por comprar in Compras, on branch 41 at '
        '/purchases/orders', () {
      final entry = kNavigationTree
          .whereType<NavGroup>()
          .firstWhere((g) => g.id == 'purchases')
          .children[3];
      expect(entry.id, 'purchase-orders');
      expect(entry.route, '/purchases/orders');
      expect(entry.branchIndex, NavBranch.purchaseOrders);
      expect(NavBranch.purchaseOrders, 41);
      expect(entry.icon, Icons.receipt_long_outlined);
      expect(entry.selectedIcon, Icons.receipt_long);
      final gate = entry.gate as PrivilegeGate;
      expect(gate.object, SystemObject.purchasesOrders);
      expect(gate.right, AccessRight.read);
    });
  });

  group('Tickets de gasto destination (spec 081)', () {
    test('read on ExpenseTicket (82) alone shows the entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.expenseTicket, rawValue: 2),
        ],
      );
      expect(ids, contains('expense-vouchers'));
    });

    test('without read on ExpenseTicket (82) there is no entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.expenseTicket, rawValue: 1),
          Privilege(systemObject: SystemObject.expenses, rawValue: 2),
        ],
      );
      expect(ids, isNot(contains('expense-vouchers')));
    });

    test('it follows Cortes de caja in Operación, on branch 42 at '
        '/sales/expense-vouchers', () {
      final children = kNavigationTree
          .whereType<NavGroup>()
          .firstWhere((g) => g.id == 'operation')
          .children;
      final entry =
          children[children.indexWhere((d) => d.id == 'cash-sessions') + 1];
      expect(entry.id, 'expense-vouchers');
      expect(entry.route, '/sales/expense-vouchers');
      expect(entry.branchIndex, NavBranch.expenseVouchers);
      expect(NavBranch.expenseVouchers, 42);
      expect(entry.icon, Icons.receipt_outlined);
      expect(entry.selectedIcon, Icons.receipt);
      final gate = entry.gate as PrivilegeGate;
      expect(gate.object, SystemObject.expenseTicket);
      expect(gate.right, AccessRight.read);
    });
  });

  group('Cuentas por pagar destination (spec 084)', () {
    test('read on AccountsPayable (19) alone shows the entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.accountsPayable, rawValue: 2),
        ],
      );
      expect(ids, contains('accounts-payable'));
    });

    test('without read on AccountsPayable (19) there is no entry, and '
        'neither receivables, supplier payments nor 101 stand in for it', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.accountsPayable, rawValue: 1),
          Privilege(systemObject: SystemObject.accountsReceivable, rawValue: 2),
          Privilege(systemObject: SystemObject.supplierPayment, rawValue: 2),
          Privilege(
            systemObject: SystemObject.searchCreditsFromAllStores,
            rawValue: 2,
          ),
        ],
      );
      expect(ids, isNot(contains('accounts-payable')));
    });

    test('an administrator sees it', () {
      expect(
        visibleIds(multiCurrency: false, administrator: true),
        contains('accounts-payable'),
      );
    });

    test('it follows Pagos a proveedores in Compras, on branch 45 at '
        '/purchases/payables', () {
      final children = kNavigationTree
          .whereType<NavGroup>()
          .firstWhere((g) => g.id == 'purchases')
          .children;
      final entry =
          children[children.indexWhere((d) => d.id == 'supplier-payments') + 1];
      expect(entry.id, 'accounts-payable');
      expect(entry.route, '/purchases/payables');
      expect(entry.branchIndex, NavBranch.accountsPayable);
      expect(NavBranch.accountsPayable, 45);
      expect(entry.icon, Icons.account_balance_wallet_outlined);
      expect(entry.selectedIcon, Icons.account_balance_wallet);
      final gate = entry.gate as PrivilegeGate;
      expect(gate.object, SystemObject.accountsPayable);
      expect(gate.right, AccessRight.read);
    });
  });

  group('Análisis group and Tablero destination (spec 085)', () {
    Set<String> groupIds(List<Privilege> privileges) => {
      for (final item in visibleTree(
        multiCurrency: false,
        administrator: false,
        privileges: privileges,
      ))
        if (item is NavGroup) item.id,
    };

    test('ReceivedPayments (33) read alone shows the group and Tablero', () {
      const privileges = [
        Privilege(systemObject: SystemObject.receivedPayments, rawValue: 2),
      ];
      expect(groupIds(privileges), contains('analytics'));
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: privileges,
        ),
        contains('analytics-dashboard'),
      );
    });

    test('an account with no tile family has no group: cost (37/38/39) '
        'alone opens none', () {
      expect(
        groupIds(const [
          Privilege(
            systemObject: SystemObject.grossProfitsByCustomer,
            rawValue: 2,
          ),
          Privilege(
            systemObject: SystemObject.grossProfitsBySalesPerson,
            rawValue: 2,
          ),
          Privilege(
            systemObject: SystemObject.grossProfitsByProduct,
            rawValue: 2,
          ),
          Privilege(systemObject: SystemObject.customerPayments, rawValue: 2),
        ]),
        isNot(contains('analytics')),
      );
    });

    test('an account with no access at all has no group', () {
      expect(groupIds(const []), isNot(contains('analytics')));
    });

    test('a right other than read on a family object does not open it', () {
      expect(
        groupIds(const [
          Privilege(systemObject: SystemObject.receivedPayments, rawValue: 1),
        ]),
        isNot(contains('analytics')),
      );
    });

    test('an administrator sees it', () {
      expect(
        visibleIds(multiCurrency: false, administrator: true),
        contains('analytics-dashboard'),
      );
    });

    test('the group lists Tablero, Reportes, Explorar, Descargas CSV, '
        'Fiscal y proveedores, Vistas guardadas and Envíos programados, in '
        'that order', () {
      final group = kNavigationTree.whereType<NavGroup>().firstWhere(
        (g) => g.id == 'analytics',
      );
      expect(
        [for (final d in group.children) d.id],
        [
          'analytics-dashboard',
          'analytics-reports',
          'analytics-explore',
          'analytics-downloads',
          'analytics-fiscal',
          'analytics-views',
          'analytics-schedules',
        ],
      );
    });

    test('Tablero is on branch 46 at /analytics, gated on every tile family '
        'read pair', () {
      final entry = kNavigationTree
          .whereType<NavGroup>()
          .firstWhere((g) => g.id == 'analytics')
          .children
          .firstWhere((d) => d.id == 'analytics-dashboard');
      expect(entry.route, '/analytics');
      expect(entry.branchIndex, NavBranch.analyticsDashboard);
      expect(NavBranch.analyticsDashboard, 46);
      expect(entry.icon, Icons.insights_outlined);
      expect(entry.selectedIcon, Icons.insights);
      final gate = entry.gate as AnyPrivilegeGate;
      expect(gate.pairs, kTileFamilyReadPairs);
    });
  });

  group('Reportes and Explorar destinations (spec 086)', () {
    NavDestination entry(String id) => kNavigationTree
        .whereType<NavGroup>()
        .firstWhere((g) => g.id == 'analytics')
        .children
        .firstWhere((d) => d.id == id);

    test('Reportes is on branch 47 at /analytics/reports, gated on every '
        'measure family read pair', () {
      final d = entry('analytics-reports');
      expect(d.route, '/analytics/reports');
      expect(d.branchIndex, NavBranch.analyticsReports);
      expect(NavBranch.analyticsReports, 47);
      expect(d.icon, Icons.summarize_outlined);
      expect((d.gate as AnyPrivilegeGate).pairs, kMeasureFamilyReadPairs);
    });

    test('Explorar is on branch 48 at /analytics/explore, gated on every '
        'measure family read pair', () {
      final d = entry('analytics-explore');
      expect(d.route, '/analytics/explore');
      expect(d.branchIndex, NavBranch.analyticsExplore);
      expect(NavBranch.analyticsExplore, 48);
      expect(d.icon, Icons.query_stats);
      expect((d.gate as AnyPrivilegeGate).pairs, kMeasureFamilyReadPairs);
    });

    test('CommissionsBySalesPerson (112) read alone shows Reportes and '
        'Explorar but not Tablero', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(
            systemObject: SystemObject.commissionsBySalesPerson,
            rawValue: 2,
          ),
        ],
      );
      expect(ids, containsAll(['analytics-reports', 'analytics-explore']));
      expect(ids, isNot(contains('analytics-dashboard')));
    });

    test('cost (37/38/39) alone shows neither', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(
            systemObject: SystemObject.grossProfitsByCustomer,
            rawValue: 2,
          ),
        ],
      );
      expect(ids, isNot(contains('analytics-reports')));
      expect(ids, isNot(contains('analytics-explore')));
    });
  });

  group('Descargas CSV destination (spec 089)', () {
    test('is on branch 49 at /analytics/downloads, gated on CSV downloads '
        '(113) read', () {
      final d = kNavigationTree
          .whereType<NavGroup>()
          .firstWhere((g) => g.id == 'analytics')
          .children
          .firstWhere((d) => d.id == 'analytics-downloads');
      expect(d.route, '/analytics/downloads');
      expect(NavBranch.analyticsDownloads, 49);
      expect(d.branchIndex, NavBranch.analyticsDownloads);
      expect(
        d.gate,
        const PrivilegeGate(SystemObject.downloadCSVFiles, AccessRight.read),
      );
    });

    test('113 alone shows it; a measure family alone does not', () {
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.downloadCSVFiles, rawValue: 2),
          ],
        ),
        contains('analytics-downloads'),
      );
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.receivedPayments, rawValue: 2),
          ],
        ),
        isNot(contains('analytics-downloads')),
      );
    });
  });

  group('Fiscal y proveedores destination (spec 091)', () {
    test('is on branch 51 at /analytics/fiscal, gated on the fiscal and '
        'purchases family read pairs', () {
      final d = kNavigationTree
          .whereType<NavGroup>()
          .firstWhere((g) => g.id == 'analytics')
          .children
          .firstWhere((d) => d.id == 'analytics-fiscal');
      expect(d.route, '/analytics/fiscal');
      expect(NavBranch.analyticsFiscal, 51);
      expect(d.branchIndex, NavBranch.analyticsFiscal);
      expect((d.gate as AnyPrivilegeGate).pairs, kFiscalSuppliersReadPairs);
    });

    for (final object in [
      SystemObject.fiscalDocuments,
      SystemObject.fiscalDocumentsReport,
      SystemObject.purchasesOrders,
      SystemObject.productsBySupplierReport,
    ]) {
      test('read on ${object.name} alone shows the entry', () {
        expect(
          visibleIds(
            multiCurrency: false,
            administrator: false,
            privileges: [Privilege(systemObject: object, rawValue: 2)],
          ),
          contains('analytics-fiscal'),
        );
      });
    }

    test('no privilege, or another family alone, hides it', () {
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [],
        ),
        isNot(contains('analytics-fiscal')),
      );
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(systemObject: SystemObject.receivedPayments, rawValue: 2),
          ],
        ),
        isNot(contains('analytics-fiscal')),
      );
    });
  });

  group('Vistas guardadas and Envíos programados (spec 092)', () {
    NavDestination entry(String id) =>
        kNavigationTree
                .whereType<NavGroup>()
                .firstWhere((g) => g.id == 'analytics')
                .children
                .firstWhere((d) => d.id == id)
            as NavDestination;

    test('are on branches 52 and 53, gated on every measure family', () {
      expect(entry('analytics-views').route, '/analytics/views');
      expect(NavBranch.analyticsViews, 52);
      expect(entry('analytics-views').branchIndex, NavBranch.analyticsViews);
      expect(
        (entry('analytics-views').gate as AnyPrivilegeGate).pairs,
        kMeasureFamilyReadPairs,
      );
      expect(entry('analytics-schedules').route, '/analytics/schedules');
      expect(NavBranch.analyticsSchedules, 53);
      expect(
        entry('analytics-schedules').branchIndex,
        NavBranch.analyticsSchedules,
      );
      expect(
        (entry('analytics-schedules').gate as AnyPrivilegeGate).pairs,
        kMeasureFamilyReadPairs,
      );
    });

    test('one family read shows both, no privilege shows neither', () {
      final shown = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: [
          Privilege(systemObject: SystemObject.fiscalDocuments, rawValue: 2),
        ],
      );
      expect(shown, containsAll(['analytics-views', 'analytics-schedules']));
      final none = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [],
      );
      expect(none, isNot(contains('analytics-views')));
      expect(none, isNot(contains('analytics-schedules')));
    });
  });

  group('Cuentas por cobrar destination (spec 083)', () {
    test('read on AccountsReceivable (18) alone shows the entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.accountsReceivable, rawValue: 2),
        ],
      );
      expect(ids, contains('receivables'));
    });

    test('without read on AccountsReceivable (18) there is no entry, and '
        'neither payments nor 101 stand in for it', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.accountsReceivable, rawValue: 1),
          Privilege(systemObject: SystemObject.customerPayments, rawValue: 2),
          Privilege(
            systemObject: SystemObject.searchCreditsFromAllStores,
            rawValue: 2,
          ),
        ],
      );
      expect(ids, isNot(contains('receivables')));
    });

    test('an administrator sees it', () {
      expect(
        visibleIds(multiCurrency: false, administrator: true),
        contains('receivables'),
      );
    });

    test('it follows Devoluciones in Finanzas, on branch 44 at '
        '/sales/receivables', () {
      final children = kNavigationTree
          .whereType<NavGroup>()
          .firstWhere((g) => g.id == 'finance')
          .children;
      final entry = children[children.indexWhere((d) => d.id == 'refunds') + 1];
      expect(entry.id, 'receivables');
      expect(entry.route, '/sales/receivables');
      expect(entry.branchIndex, NavBranch.accountsReceivable);
      expect(NavBranch.accountsReceivable, 44);
      expect(entry.icon, Icons.account_balance_wallet_outlined);
      expect(entry.selectedIcon, Icons.account_balance_wallet);
      final gate = entry.gate as PrivilegeGate;
      expect(gate.object, SystemObject.accountsReceivable);
      expect(gate.right, AccessRight.read);
    });
  });

  group('Pagos a proveedores destination (spec 082)', () {
    test('read on SupplierPayment (21) alone shows the entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.supplierPayment, rawValue: 2),
        ],
      );
      expect(ids, contains('supplier-payments'));
    });

    test('without read on SupplierPayment (21) there is no entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.supplierPayment, rawValue: 1),
          Privilege(systemObject: SystemObject.purchasesOrders, rawValue: 2),
        ],
      );
      expect(ids, isNot(contains('supplier-payments')));
    });

    test('it follows Órdenes de compra in Compras, on branch 43 at '
        '/purchases/supplier-payments', () {
      final children = kNavigationTree
          .whereType<NavGroup>()
          .firstWhere((g) => g.id == 'purchases')
          .children;
      final entry =
          children[children.indexWhere((d) => d.id == 'purchase-orders') + 1];
      expect(entry.id, 'supplier-payments');
      expect(entry.route, '/purchases/supplier-payments');
      expect(entry.branchIndex, NavBranch.supplierPayments);
      expect(NavBranch.supplierPayments, 43);
      expect(entry.icon, Icons.payments_outlined);
      expect(entry.selectedIcon, Icons.payments);
      final gate = entry.gate as PrivilegeGate;
      expect(gate.object, SystemObject.supplierPayment);
      expect(gate.right, AccessRight.read);
    });
  });

  group('Facturas destination (spec 066 C1)', () {
    test('a user without FiscalDocuments read has no Facturas entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.deliveryOrders, rawValue: 2),
        ],
      );
      expect(ids, isNot(contains('fiscal-documents')));
    });

    test(
      'a user with FiscalDocuments read has the entry, on branch 29 at '
      '/invoicing/fiscal-documents, in Finanzas, after Cuentas por cobrar',
      () {
        final privileges = const [
          Privilege(systemObject: SystemObject.fiscalDocuments, rawValue: 2),
        ];
        expect(
          visibleIds(
            multiCurrency: false,
            administrator: false,
            privileges: privileges,
          ),
          contains('fiscal-documents'),
        );
        final children = kNavigationTree
            .whereType<NavGroup>()
            .firstWhere((g) => g.id == 'finance')
            .children;
        final ids = [for (final d in children) d.id];
        // Spec 083 put Cuentas por cobrar between Devoluciones and Facturas.
        expect(ids.indexOf('fiscal-documents'), ids.indexOf('receivables') + 1);
        final entry = children.firstWhere((d) => d.id == 'fiscal-documents');
        expect(entry.route, '/invoicing/fiscal-documents');
        expect(entry.branchIndex, NavBranch.fiscalDocuments);
        expect(NavBranch.fiscalDocuments, 29);
      },
    );
  });

  group('Entradas de almacén destination (spec 067 ui-contract)', () {
    test('a user without InventoryReceipts read has no Inventario group', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.fiscalDocuments, rawValue: 2),
        ],
      );
      expect(ids, isNot(contains('inventory-receipts')));
    });

    test('a user with InventoryReceipts read has the entry, on branch 30 at '
        '/inventory/receipts, in its Inventario group between Operación and '
        'Finanzas', () {
      expect(
        visibleIds(
          multiCurrency: false,
          administrator: false,
          privileges: const [
            Privilege(
              systemObject: SystemObject.inventoryReceipts,
              rawValue: 2,
            ),
          ],
        ),
        contains('inventory-receipts'),
      );
      final groupIds = [
        for (final g in kNavigationTree.whereType<NavGroup>()) g.id,
      ];
      expect(groupIds.indexOf('inventory'), groupIds.indexOf('operation') + 1);
      // Compras (spec 079) sits between Inventario and Finanzas.
      expect(
        groupIds.indexOf('finance'),
        greaterThan(groupIds.indexOf('inventory')),
      );
      final entry = kNavigationTree
          .whereType<NavGroup>()
          .firstWhere((g) => g.id == 'inventory')
          .children
          .first;
      expect(entry.id, 'inventory-receipts');
      expect(entry.route, '/inventory/receipts');
      expect(entry.branchIndex, NavBranch.inventoryReceipts);
      expect(NavBranch.inventoryReceipts, 30);
    });
  });

  group('Salidas de almacén destination (spec 068 ui-contract)', () {
    NavGroup inventoryGroup() => kNavigationTree
        .whereType<NavGroup>()
        .firstWhere((g) => g.id == 'inventory');

    test('a user without InventoryIssues read has no Salidas entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.inventoryReceipts, rawValue: 2),
        ],
      );
      expect(ids, contains('inventory-receipts'));
      expect(ids, isNot(contains('inventory-issues')));
    });

    test('a user with InventoryIssues read has the entry, and the group stays '
        'when they can read only that one', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.inventoryIssues, rawValue: 2),
        ],
      );
      expect(ids, contains('inventory-issues'));
      expect(ids, isNot(contains('inventory-receipts')));
    });

    test('it is the second entry of Inventario, after Entradas, on branch 31 '
        'at /inventory/issues', () {
      final children = inventoryGroup().children;
      expect(
        [for (final c in children.take(6)) c.id],
        [
          'inventory-receipts',
          'inventory-issues',
          'inventory-transfers',
          'inventory-counts',
          'inventory-stock',
          'inventory-kardex',
        ],
      );
      final entry = children[1];
      expect(entry.route, '/inventory/issues');
      expect(entry.branchIndex, NavBranch.inventoryIssues);
      expect(NavBranch.inventoryIssues, 31);
      expect(entry.icon, Icons.outbox_outlined);
      expect(entry.selectedIcon, Icons.outbox);
    });
  });

  group('Traspasos destination (spec 069 ui-contract)', () {
    NavGroup inventoryGroup() => kNavigationTree
        .whereType<NavGroup>()
        .firstWhere((g) => g.id == 'inventory');

    test('a user without InventoryTransfers read has no Traspasos entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.inventoryIssues, rawValue: 2),
        ],
      );
      expect(ids, contains('inventory-issues'));
      expect(ids, isNot(contains('inventory-transfers')));
    });

    test('a user with InventoryTransfers read has the entry, and the group '
        'stays when they can read only that one', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.inventoryTransfers, rawValue: 2),
        ],
      );
      expect(ids, contains('inventory-transfers'));
      expect(ids, isNot(contains('inventory-receipts')));
      expect(ids, isNot(contains('inventory-issues')));
    });

    test('it is the third entry of Inventario, after Salidas, on branch 32 '
        'at /inventory/transfers', () {
      final children = inventoryGroup().children;
      expect(
        [for (final c in children.take(6)) c.id],
        [
          'inventory-receipts',
          'inventory-issues',
          'inventory-transfers',
          'inventory-counts',
          'inventory-stock',
          'inventory-kardex',
        ],
      );
      final entry = children[2];
      expect(entry.route, '/inventory/transfers');
      expect(entry.branchIndex, NavBranch.inventoryTransfers);
      expect(NavBranch.inventoryTransfers, 32);
      expect(entry.icon, Icons.swap_horiz_outlined);
      expect(entry.selectedIcon, Icons.swap_horiz);
    });
  });

  group('Conteos físicos destination (spec 070 ui-contract)', () {
    NavGroup inventoryGroup() => kNavigationTree
        .whereType<NavGroup>()
        .firstWhere((g) => g.id == 'inventory');

    test('a user without PhysicalCountAdjustment read has no Conteos '
        'entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.inventoryTransfers, rawValue: 2),
        ],
      );
      expect(ids, contains('inventory-transfers'));
      expect(ids, isNot(contains('inventory-counts')));
    });

    test('a user with PhysicalCountAdjustment read has the entry, and the '
        'group stays when they can read only that one', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(
            systemObject: SystemObject.physicalCountAdjustment,
            rawValue: 2,
          ),
        ],
      );
      expect(ids, contains('inventory-counts'));
      expect(ids, isNot(contains('inventory-receipts')));
      expect(ids, isNot(contains('inventory-issues')));
      expect(ids, isNot(contains('inventory-transfers')));
    });

    test('it is the fourth entry of Inventario, after Traspasos, on branch 33 '
        'at /inventory/counts', () {
      final children = inventoryGroup().children;
      expect(
        [for (final c in children.take(6)) c.id],
        [
          'inventory-receipts',
          'inventory-issues',
          'inventory-transfers',
          'inventory-counts',
          'inventory-stock',
          'inventory-kardex',
        ],
      );
      final entry = children[3];
      expect(entry.route, '/inventory/counts');
      expect(entry.branchIndex, NavBranch.inventoryCounts);
      expect(NavBranch.inventoryCounts, 33);
      expect(entry.icon, Icons.fact_check_outlined);
      expect(entry.selectedIcon, Icons.fact_check);
    });
  });

  group('Existencias destination (spec 071 ui-contract)', () {
    NavGroup inventoryGroup() => kNavigationTree
        .whereType<NavGroup>()
        .firstWhere((g) => g.id == 'inventory');

    test('a user without WarehouseStockReport read has no Existencias '
        'entry', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(
            systemObject: SystemObject.physicalCountAdjustment,
            rawValue: 2,
          ),
        ],
      );
      expect(ids, contains('inventory-counts'));
      expect(ids, isNot(contains('inventory-stock')));
    });

    test('a user with WarehouseStockReport read has the entry, and the group '
        'stays when they can read only that one', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(
            systemObject: SystemObject.warehouseStockReport,
            rawValue: 2,
          ),
        ],
      );
      expect(ids, contains('inventory-stock'));
      expect(ids, isNot(contains('inventory-receipts')));
      expect(ids, isNot(contains('inventory-issues')));
      expect(ids, isNot(contains('inventory-transfers')));
      expect(ids, isNot(contains('inventory-counts')));
    });

    test('it is the fifth entry of Inventario, after Conteos físicos, on '
        'branch 34 at /inventory/stock', () {
      final children = inventoryGroup().children;
      expect(
        [for (final c in children.take(6)) c.id],
        [
          'inventory-receipts',
          'inventory-issues',
          'inventory-transfers',
          'inventory-counts',
          'inventory-stock',
          'inventory-kardex',
        ],
      );
      final entry = children[4];
      expect(entry.route, '/inventory/stock');
      expect(entry.branchIndex, NavBranch.inventoryStock);
      expect(NavBranch.inventoryStock, 34);
      expect(entry.icon, Icons.inventory_2_outlined);
      expect(entry.selectedIcon, Icons.inventory_2);
    });
  });

  group('Kardex destination (spec 071 ui-contract)', () {
    NavGroup inventoryGroup() => kNavigationTree
        .whereType<NavGroup>()
        .firstWhere((g) => g.id == 'inventory');

    test('a user with only WarehouseStockReport read sees Existencias but '
        'not Kardex', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(
            systemObject: SystemObject.warehouseStockReport,
            rawValue: 2,
          ),
        ],
      );
      expect(ids, contains('inventory-stock'));
      expect(ids, isNot(contains('inventory-kardex')));
    });

    test('a user with Kardex (32) read has the entry, and the group stays '
        'when they can read only that one', () {
      final ids = visibleIds(
        multiCurrency: false,
        administrator: false,
        privileges: const [
          Privilege(systemObject: SystemObject.kardex, rawValue: 2),
        ],
      );
      expect(ids, contains('inventory-kardex'));
      expect(ids, isNot(contains('inventory-stock')));
      expect(ids, isNot(contains('inventory-receipts')));
    });

    test('it is the sixth entry of Inventario, after Existencias, on branch '
        '35 at /inventory/kardex', () {
      final children = inventoryGroup().children;
      expect(children.map((c) => c.id).toList().indexOf('inventory-kardex'), 5);
      final entry = children[5];
      expect(entry.route, '/inventory/kardex');
      expect(entry.branchIndex, NavBranch.inventoryKardex);
      expect(NavBranch.inventoryKardex, 35);
      expect(entry.icon, Icons.receipt_long_outlined);
      expect(entry.selectedIcon, Icons.receipt_long);
    });
  });

  test('six sections in order, Home first, every destination exactly once', () {
    expect(kNavigationTree.first, isA<NavDestination>());
    expect((kNavigationTree.first as NavDestination).id, 'home');
    final groups = kNavigationTree.whereType<NavGroup>().toList();
    expect(kNavigationTree.length, 1 + groups.length);
    expect(
      {
        for (final g in groups) g.id: [for (final d in g.children) d.id],
      },
      {
        'operation': [
          'pos',
          'sales-orders',
          'sales-quotes',
          'pricing',
          'customers',
          'cash-sessions',
          'expense-vouchers',
          'delivery-orders',
          'delivery-order-approval',
          'for-delivery',
          'delivery-itineraries',
          'vehicles',
          'vehicle-operators',
        ],
        'inventory': [
          'inventory-receipts',
          'inventory-issues',
          'inventory-transfers',
          'inventory-counts',
          'inventory-stock',
          'inventory-kardex',
          'products',
          'price-lists',
          'suppliers',
          'labels',
        ],
        'purchases': [
          'purchase-requests',
          'purchase-request-approval',
          'to-purchase',
          'purchase-orders',
          'supplier-payments',
          'accounts-payable',
        ],
        'finance': [
          'payments',
          'payment-verification',
          'credit-notes',
          'refunds',
          'receivables',
          'fiscal-documents',
          'taxpayer-issuers',
          'taxpayer-recipients',
          'exchange-rates',
          'payment-method-options',
          'expenses',
          'commissions',
          'my-commissions',
        ],
        'analytics': [
          'analytics-dashboard',
          'analytics-reports',
          'analytics-explore',
          'analytics-downloads',
          'analytics-fiscal',
          'analytics-views',
          'analytics-schedules',
        ],
        'system': ['users', 'user-profiles', 'employees', 'facilities'],
      },
    );
    expect(
      [for (final g in groups) g.id],
      ['operation', 'inventory', 'purchases', 'finance', 'analytics', 'system'],
    );
    final all = [
      for (final item in kNavigationTree)
        ...switch (item) {
          NavDestination() => [item.id],
          NavGroup() => item.children.map((d) => d.id),
        },
    ];
    expect(all.length, 54);
    expect(all.toSet().length, 54);
  });

  test('the branch indices are 0..53 with no gap and no repeat: a shell '
      'branch is positional, so a destination appended out of order would '
      'open the wrong screen', () {
    final indices = [
      for (final item in kNavigationTree)
        ...switch (item) {
          NavDestination() => [item.branchIndex],
          NavGroup() => item.children.map((d) => d.branchIndex),
        },
    ]..sort();
    expect(indices, List.generate(54, (i) => i));
  });
}
