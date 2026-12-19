import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';

import 'access_right.dart';
import 'system_object.dart';

/// Deny-by-default RBAC surface consumed by every feature (constitution
/// §IV, contracts/access_control.md). Derived (read-only) from
/// `authProvider`'s current `AuthState`.
class AccessControlService {
  const AccessControlService(this._authState);

  final AuthState _authState;

  /// `true` only when [AuthState] is `authenticated`.
  bool get isAuthenticated => _authState is AuthAuthenticated;

  /// `true` when the current user's `administrator == true`.
  bool get isAdministrator {
    final state = _authState;
    return state is AuthAuthenticated && state.user.administrator;
  }

  /// `true` for a commission agent who reads only their own commissions
  /// (spec 090 R2): set at sign-in, never for an administrator or a holder of
  /// Commissions (112) read. `false` while signed out.
  bool get readsOwnCommissionsOnly {
    final state = _authState;
    return state is AuthAuthenticated &&
        !state.user.administrator &&
        state.user.readsOwnCommissionsOnly;
  }

  /// `true` if the current user is an administrator, OR has a `Privilege`
  /// for [object] whose bitmask includes [right]. `false` if
  /// unauthenticated, if [object] has no `Privilege` entry, or if the bit is
  /// unset.
  bool can(SystemObject object, AccessRight right) {
    final state = _authState;
    if (state is! AuthAuthenticated) return false;
    // TODO(design): administrators bypass all privilege checks. Revisit if
    // per-module restrictions should apply even to administrator accounts.
    if (state.user.administrator) return true;

    for (final privilege in state.user.privileges) {
      if (privilege.systemObject == object) {
        return privilege.has(right);
      }
    }
    return false;
  }
}

final accessControlProvider = Provider<AccessControlService>((ref) {
  final authState =
      ref.watch(authProvider).value ?? const AuthState.unauthenticated();
  return AccessControlService(authState);
});

/// Changes with each sign-in and is `null` when signed out. A per-user cache,
/// such as an id-to-name lookup, watches it so nothing it holds, including a
/// cached refusal, carries over from one session to the next (#339). Keyed on
/// the token rather than the user id, so signing in again as the same user
/// after a rights change also starts fresh; a settings update keeps the token
/// and so keeps the cache.
final sessionKeyProvider = Provider<String?>((ref) {
  return switch (ref.watch(authProvider).value) {
    AuthAuthenticated(:final token) => token,
    _ => null,
  };
});
