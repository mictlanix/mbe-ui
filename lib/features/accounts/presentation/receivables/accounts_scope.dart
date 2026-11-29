import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/sales/presentation/register_controller.dart'
    show userFacilityIdProvider;

/// Which facilities the receivables views cover for the signed-in user
/// (spec 083 research R6). It mirrors mbe-api's own rule, and the response's
/// `scope` is what the screen reads back.
sealed class AccountsScope {
  const AccountsScope();
}

/// An administrator or a reader of SearchCreditsFromAllStores (101): every
/// facility by default, and free to narrow to one.
final class WideAccountsScope extends AccountsScope {
  const WideAccountsScope();
}

/// Anyone else with Read on AccountsReceivable (18): their own facility only.
/// It is always sent explicitly, never left to the server's default (the
/// mbe-api#271 lesson: the client is the only thing keeping a user inside
/// their facility).
final class ScopedAccountsScope extends AccountsScope {
  const ScopedAccountsScope(this.facilityId);

  final int facilityId;
}

/// Scoped, but the account has no facility: there is nothing to scope the
/// request to, so none is sent (the other facility-scoped lists do the same).
final class NoFacilityScope extends AccountsScope {
  const NoFacilityScope();
}

final accountsScopeProvider = Provider<AccountsScope>((ref) {
  final access = ref.watch(accessControlProvider);
  // 101: SearchCreditsFromAllStores widens the view to every facility.
  if (access.isAdministrator ||
      access.can(SystemObject.searchCreditsFromAllStores, AccessRight.read)) {
    return const WideAccountsScope();
  }
  final facilityId = ref.watch(userFacilityIdProvider);
  return facilityId == null
      ? const NoFacilityScope()
      : ScopedAccountsScope(facilityId);
});
