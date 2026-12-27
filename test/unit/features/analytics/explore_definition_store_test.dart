import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/analytics/data/explore_definition_store.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state);
  final AuthState _state;
  @override
  Future<AuthState> build() async => _state;
}

AuthState _signedIn(String userId) => AuthState.authenticated(
  token: 't',
  user: User(
    userId: userId,
    email: '$userId@example.com',
    employeeId: 5,
    administrator: false,
    status: EntityStatus.active,
    sessionVersion: 1,
    privileges: const [],
  ),
);

Future<ExploreDefinitionStore> _store(
  SharedPreferences prefs,
  AuthState state,
) async {
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      authProvider.overrideWith(() => _FixedAuthNotifier(state)),
    ],
  );
  addTearDown(container.dispose);
  await container.read(authProvider.future);
  return container.read(exploreDefinitionStoreProvider);
}

void main() {
  final today = DateTime(2026, 12, 17);
  const def = ExploreDefinition(
    measures: [api.MeasureKey.netSales],
    dimensions: [api.DimensionKey.date],
    top: 5,
  );

  test('nothing remembered reads as null', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await _store(
      await SharedPreferences.getInstance(),
      _signedIn('u1'),
    );
    expect(store.read(null, today), isNull);
  });

  test('a write is read back and lives under the user key', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = await _store(prefs, _signedIn('u1'));
    await store.write(def);
    final (back, notes) = store.read(null, today)!;
    expect(back, def);
    expect(notes, isEmpty);
    expect(prefs.getString('analytics.explore.u1'), isNotNull);
  });

  test('another user never reads it', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await (await _store(prefs, _signedIn('u1'))).write(def);
    expect((await _store(prefs, _signedIn('u2'))).read(null, today), isNull);
  });

  test('signed out reads and writes nothing', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = await _store(prefs, const AuthState.unauthenticated());
    await store.write(def);
    expect(prefs.getKeys(), isEmpty);
    expect(store.read(null, today), isNull);
  });

  test('unreadable JSON reads as null', () async {
    SharedPreferences.setMockInitialValues({
      'analytics.explore.u1': '{not json',
    });
    final store = await _store(
      await SharedPreferences.getInstance(),
      _signedIn('u1'),
    );
    expect(store.read(null, today), isNull);
  });

  test('a stored value of the wrong shape gives the default', () async {
    SharedPreferences.setMockInitialValues({
      'analytics.explore.u1': jsonEncode([1, 2]),
    });
    final store = await _store(
      await SharedPreferences.getInstance(),
      _signedIn('u1'),
    );
    expect(store.read(null, today)!.$1, const ExploreDefinition());
  });
}
