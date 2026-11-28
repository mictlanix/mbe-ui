import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_current_employee.dart';

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state);
  final AuthState _state;
  @override
  Future<AuthState> build() async => _state;
}

User _user({int? employeeId}) => User(
  userId: 'u-1',
  email: 'user@example.com',
  employeeId: employeeId,
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: const [],
);

Future<int?> _read(AuthState state) async {
  final c = ProviderContainer(
    retry: (_, _) => null,
    overrides: [authProvider.overrideWith(() => _FixedAuthNotifier(state))],
  );
  addTearDown(c.dispose);
  await c.read(authProvider.future);
  return c.read(currentEmployeeIdProvider);
}

/// Spec 081.
void main() {
  test('is the signed-in user\'s employee id', () async {
    expect(
      await _read(
        AuthState.authenticated(token: 't', user: _user(employeeId: 42)),
      ),
      42,
    );
  });

  test('is null when the account has no employee', () async {
    expect(
      await _read(AuthState.authenticated(token: 't', user: _user())),
      isNull,
    );
  });

  test('is null when signed out', () async {
    expect(await _read(const AuthState.unauthenticated()), isNull);
  });
}
