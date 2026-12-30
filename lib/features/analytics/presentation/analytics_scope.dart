import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';

/// The branches an analytics request covers for the signed-in user: the
/// accounts' rule, except that a reader of Commissions (112) reads every
/// branch's commissions whatever their own branch (mbe-api#395, #627).
///
/// The argument says whether the request is about commissions only: beside
/// another measure the server keeps the user's branch.
final analyticsScopeProvider = Provider.family<AccountsScope, bool>(
  (ref, onlyCommissions) =>
      onlyCommissions &&
          ref
              .watch(accessControlProvider)
              .can(SystemObject.commissionsBySalesPerson, AccessRight.read)
      ? const WideAccountsScope()
      : ref.watch(accountsScopeProvider),
);
