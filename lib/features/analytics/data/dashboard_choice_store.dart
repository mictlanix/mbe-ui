import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';

/// The signed-in user's last Tablero choice on this device (research R5,
/// FR-006), as JSON under `analytics.dashboard.<userId>`. The key carries the
/// user's id, so another user never reads it; with no one signed in there is
/// nothing to read or write.
class DashboardChoiceStore {
  const DashboardChoiceStore(this._prefs, this._userId);

  final SharedPreferences _prefs;
  final String? _userId;

  static String keyFor(String userId) => 'analytics.dashboard.$userId';

  /// The remembered choice; the default when there is none, it can't be
  /// read, or no one is signed in.
  DashboardChoice read() {
    final userId = _userId;
    if (userId == null) return const DashboardChoice();
    final raw = _prefs.getString(keyFor(userId));
    if (raw == null) return const DashboardChoice();
    try {
      return DashboardChoice.fromJson(jsonDecode(raw));
    } on FormatException {
      return const DashboardChoice();
    }
  }

  /// Remembers [choice] for the signed-in user; does nothing when signed out.
  Future<void> write(DashboardChoice choice) async {
    final userId = _userId;
    if (userId == null) return;
    await _prefs.setString(keyFor(userId), jsonEncode(choice.toJson()));
  }
}

final dashboardChoiceStoreProvider = Provider<DashboardChoiceStore>((ref) {
  final state = ref.watch(authProvider).value;
  return DashboardChoiceStore(
    ref.watch(sharedPreferencesProvider),
    state is AuthAuthenticated ? state.user.userId : null,
  );
});
