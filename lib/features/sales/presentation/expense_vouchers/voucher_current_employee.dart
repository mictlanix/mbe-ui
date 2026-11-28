import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';

/// The signed-in user's employee id, or `null` when signed out or when the
/// account has no employee (spec 081 research R12). A voucher's creator is an
/// employee, so "Mis tickets" and the creator checks need this.
final currentEmployeeIdProvider = Provider<int?>((ref) {
  final state = ref.watch(authProvider).value;
  return state is AuthAuthenticated ? state.user.employeeId : null;
});
