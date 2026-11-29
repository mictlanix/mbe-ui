import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/sales/presentation/register_controller.dart'
    show userFacilityIdProvider;

import 'accounts_test_access.dart';

AccountsScope _scope(AccessControlService access, {int? facilityId = 51}) {
  final container = ProviderContainer(
    overrides: [
      accessControlProvider.overrideWithValue(access),
      userFacilityIdProvider.overrideWithValue(facilityId),
    ],
  );
  addTearDown(container.dispose);
  return container.read(accountsScopeProvider);
}

void main() {
  test('an administrator is wide, with or without a facility', () {
    expect(
      _scope(accessFor(const {}, administrator: true)),
      isA<WideAccountsScope>(),
    );
    expect(
      _scope(accessFor(const {}, administrator: true), facilityId: null),
      isA<WideAccountsScope>(),
    );
  });

  test('a reader of 101 is wide', () {
    final access = accessFor({
      ...scopedReader,
      SystemObject.searchCreditsFromAllStores: read,
    });
    expect(_scope(access), isA<WideAccountsScope>());
  });

  test('a reader of 18 without 101 is scoped to their own facility', () {
    final scope = _scope(accessFor(scopedReader), facilityId: 51);
    expect(scope, isA<ScopedAccountsScope>());
    expect((scope as ScopedAccountsScope).facilityId, 51);
  });

  test('a scoped reader with no facility is blocked, not defaulted', () {
    expect(
      _scope(accessFor(scopedReader), facilityId: null),
      isA<NoFacilityScope>(),
    );
  });

  test('101 alone, without Read, does not widen the view', () {
    // A right with no Read bit grants nothing (data-model: deny by default).
    final access = accessFor({
      ...scopedReader,
      SystemObject.searchCreditsFromAllStores: update,
    });
    expect(_scope(access), isA<ScopedAccountsScope>());
  });
}
