import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/analytics/data/dashboard_choice_store.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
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

/// The store as [state] sees it, over [prefs].
Future<DashboardChoiceStore> _store(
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
  return container.read(dashboardChoiceStoreProvider);
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('a choice round-trips under analytics.dashboard.<userId>', () async {
    final store = await _store(prefs, _signedIn('ana'));
    const choice = DashboardChoice(
      period: PresetPeriod(PeriodPreset.lastMonth),
      comparison: DashboardComparison.samePeriodLastYear,
      facilityId: 12,
    );

    await store.write(choice);

    expect(prefs.getString('analytics.dashboard.ana'), isNotNull);
    expect(store.read(), choice);
  });

  test('nothing remembered reads the default', () async {
    final store = await _store(prefs, _signedIn('ana'));
    expect(store.read(), const DashboardChoice());
  });

  test('a custom range is stored as dates, a preset as the preset', () async {
    final store = await _store(prefs, _signedIn('ana'));

    await store.write(
      DashboardChoice(
        period: CustomPeriod(DateTime(2026, 3, 1), DateTime(2026, 3, 31)),
      ),
    );
    final custom = jsonDecode(prefs.getString('analytics.dashboard.ana')!);
    expect(custom, containsPair('period', 'custom'));
    expect(custom, containsPair('from', '2026-03-01'));
    expect(custom, containsPair('to', '2026-03-31'));
    expect(
      store.read().period,
      CustomPeriod(DateTime(2026, 3, 1), DateTime(2026, 3, 31)),
    );

    await store.write(
      const DashboardChoice(period: PresetPeriod(PeriodPreset.thisWeek)),
    );
    final preset = jsonDecode(prefs.getString('analytics.dashboard.ana')!);
    expect(preset, containsPair('period', 'this-week'));
    expect(preset, isNot(contains('from')));
    expect(preset, isNot(contains('to')));
    expect(store.read().period, const PresetPeriod(PeriodPreset.thisWeek));
  });

  test('garbage is ignored and reads the default', () async {
    for (final garbage in ['not json', '[1, 2]', '{"period": 7}', '"x"']) {
      await prefs.setString('analytics.dashboard.ana', garbage);
      final store = await _store(prefs, _signedIn('ana'));
      expect(store.read(), const DashboardChoice(), reason: garbage);
    }
  });

  test('two users keep separate choices', () async {
    final ana = await _store(prefs, _signedIn('ana'));
    final beto = await _store(prefs, _signedIn('beto'));

    await ana.write(
      const DashboardChoice(period: PresetPeriod(PeriodPreset.today)),
    );
    expect(beto.read(), const DashboardChoice());

    await beto.write(const DashboardChoice(facilityId: 7));
    expect(
      ana.read(),
      const DashboardChoice(period: PresetPeriod(PeriodPreset.today)),
    );
    expect(beto.read(), const DashboardChoice(facilityId: 7));
  });

  test('with no one signed in, nothing is read or written', () async {
    await prefs.setString(
      'analytics.dashboard.ana',
      jsonEncode(
        const DashboardChoice(
          period: PresetPeriod(PeriodPreset.today),
        ).toJson(),
      ),
    );
    final store = await _store(prefs, const AuthState.unauthenticated());

    expect(store.read(), const DashboardChoice());
    await store.write(const DashboardChoice(facilityId: 3));
    expect(prefs.getKeys(), {'analytics.dashboard.ana'});
  });
}
