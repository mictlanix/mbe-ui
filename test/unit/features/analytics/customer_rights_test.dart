import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';

import '../accounts/accounts_test_access.dart';

void main() {
  test('an administrator can open Cliente 360', () {
    expect(canOpenCustomer360(accessFor({}, administrator: true)), isTrue);
  });

  test('any sales object opens it', () {
    for (final o in kFamilyObjects[AnalyticsFamily.sales]!) {
      expect(canOpenCustomer360(accessFor({o: read})), isTrue, reason: '$o');
    }
  });

  test('any receivables object opens it', () {
    for (final o in kFamilyObjects[AnalyticsFamily.receivables]!) {
      expect(canOpenCustomer360(accessFor({o: read})), isTrue, reason: '$o');
    }
  });

  test('payments, inventory, payables, fiscal and cost alone do not', () {
    final others = [
      for (final f in AnalyticsFamily.values)
        if (f != AnalyticsFamily.sales && f != AnalyticsFamily.receivables)
          ...kFamilyObjects[f]!,
      ...kCostObjects,
    ];
    for (final o in others) {
      expect(canOpenCustomer360(accessFor({o: read})), isFalse, reason: '$o');
    }
  });

  test('neither, or a write without read, cannot', () {
    expect(canOpenCustomer360(accessFor({})), isFalse);
    expect(
      canOpenCustomer360(accessFor({SystemObject.accountsReceivable: update})),
      isFalse,
    );
  });
}
