import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';

import '../accounts/accounts_test_access.dart';

/// A copy of mbe-api's `FAMILY_PRIVILEGES`, in system-object numbers
/// (`app/services/analytics/catalog.py:74-108` at commit 3e8d2e7).
const _serverFamilies = <String, List<int>>{
  'sales': [34, 35, 36, 40, 41, 47, 51, 52, 53, 55, 61, 62, 63],
  'cost': [37, 38, 39],
  'payments': [33, 109],
  'inventory': [67, 32, 99],
  'receivables': [18, 46],
  'payables': [19],
  'fiscal': [23, 48],
};

void main() {
  test('the map equals the server FAMILY_PRIVILEGES', () {
    final mine = <String, Set<int>>{
      for (final e in kFamilyObjects.entries)
        e.key.name: e.value.map((o) => o.value).toSet(),
      'cost': kCostObjects.map((o) => o.value).toSet(),
    };
    final server = {
      for (final e in _serverFamilies.entries) e.key: e.value.toSet(),
    };
    expect(mine, server);
  });

  test('section order is declaration order', () {
    expect(AnalyticsFamily.values.map((f) => f.name), [
      'sales',
      'payments',
      'inventory',
      'receivables',
      'payables',
      'fiscal',
    ]);
  });

  for (final family in AnalyticsFamily.values) {
    test('${family.name} opens with exactly its objects', () {
      for (final o in SystemObject.values) {
        final held = heldFamilies(accessFor({o: read}));
        expect(
          held.contains(family),
          kFamilyObjects[family]!.contains(o),
          reason: '${o.name} for ${family.name}',
        );
      }
    });
  }

  test('administrators hold all six families and cost', () {
    final admin = accessFor({}, administrator: true);
    expect(heldFamilies(admin), AnalyticsFamily.values);
    expect(holdsCost(admin), isTrue);
  });

  test('only receivedPayments holds only payments', () {
    final a = accessFor({SystemObject.receivedPayments: read});
    expect(heldFamilies(a), [AnalyticsFamily.payments]);
    expect(holdsCost(a), isFalse);
  });

  test('cost alone holds no family', () {
    final a = accessFor({SystemObject.grossProfitsByProduct: read});
    expect(heldFamilies(a), isEmpty);
    expect(holdsCost(a), isTrue);
  });

  test('a right other than read does not open a family', () {
    expect(
      heldFamilies(accessFor({SystemObject.receivedPayments: update})),
      isEmpty,
    );
  });

  test('read pairs cover every tile object, none of cost', () {
    expect(kTileFamilyReadPairs, [
      for (final objects in kFamilyObjects.values)
        for (final o in objects) (o, AccessRight.read),
    ]);
    expect(
      kTileFamilyReadPairs.any((p) => kCostObjects.contains(p.$1)),
      isFalse,
    );
  });

  test('maps to the generated family', () {
    expect(AnalyticsFamily.payables.apiFamily, api.Family.payables);
    expect(AnalyticsFamily.fiscal.apiFamily, api.Family.fiscal);
    expect(AnalyticsFamily.values.map((f) => f.apiFamily).toSet().length, 6);
  });

  test('the Fiscal y proveedores pairs are the fiscal and purchases '
      'objects, at read', () {
    expect(kFiscalSuppliersReadPairs, [
      for (final o in [
        ...kFamilyObjects[AnalyticsFamily.fiscal]!,
        ...kExploreOnlyFamilyObjects[api.Family.purchases]!,
      ])
        (o, AccessRight.read),
    ]);
  });
}
