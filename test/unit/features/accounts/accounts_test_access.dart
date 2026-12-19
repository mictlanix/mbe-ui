import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';

const read = 2;
const update = 4;

/// An authenticated user holding exactly [grants], or an administrator.
AccessControlService accessFor(
  Map<SystemObject, int> grants, {
  bool administrator = false,
  bool readsOwnCommissionsOnly = false,
}) => AccessControlService(
  AuthState.authenticated(
    token: 't',
    user: User(
      userId: 'u',
      email: 'u@example.com',
      administrator: administrator,
      readsOwnCommissionsOnly: readsOwnCommissionsOnly,
      status: EntityStatus.active,
      sessionVersion: 1,
      privileges: [
        for (final e in grants.entries)
          Privilege(systemObject: e.key, rawValue: e.value),
      ],
    ),
  ),
);

/// What the scoped test account `qa083receivables` holds.
const scopedReader = {
  SystemObject.accountsReceivable: read,
  SystemObject.customerPayments: read | update,
};
