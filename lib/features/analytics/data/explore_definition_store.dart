import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';

/// The signed-in user's last Explorar definition on this device (research R3,
/// FR-021a), as JSON under `analytics.explore.<userId>`. The key carries the
/// user's id, so another user never reads it; with no one signed in there is
/// nothing to read or write.
class ExploreDefinitionStore {
  const ExploreDefinitionStore(this._prefs, this._userId);

  final SharedPreferences _prefs;
  final String? _userId;

  static String keyFor(String userId) => 'analytics.explore.$userId';

  /// The remembered definition and what it lost, decoded against [catalog] and [today]; null
  /// when there is none, it can't be read, or no one is signed in.
  (ExploreDefinition, List<DefinitionNote>)? read(
    ExploreCatalog? catalog,
    DateTime today,
  ) {
    final userId = _userId;
    if (userId == null) return null;
    final raw = _prefs.getString(keyFor(userId));
    if (raw == null) return null;
    try {
      return ExploreDefinition.fromJson(jsonDecode(raw), catalog, today);
    } on FormatException {
      return null;
    }
  }

  /// Remembers [definition] for the signed-in user; does nothing when signed
  /// out.
  Future<void> write(ExploreDefinition definition) async {
    final userId = _userId;
    if (userId == null) return;
    await _prefs.setString(keyFor(userId), jsonEncode(definition.toJson()));
  }
}

final exploreDefinitionStoreProvider = Provider<ExploreDefinitionStore>((ref) {
  final state = ref.watch(authProvider).value;
  return ExploreDefinitionStore(
    ref.watch(sharedPreferencesProvider),
    state is AuthAuthenticated ? state.user.userId : null,
  );
});
