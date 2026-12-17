import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/app/router/shell_safe_router.dart';
import 'package:mbe_ui/app/theme/app_theme.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/access/user_settings.dart';
import 'package:mbe_ui/core/branding/brand_config.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/features/analytics/fake_analytics_repository.dart';

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state);
  final AuthState _state;
  @override
  Future<AuthState> build() async => _state;
}

/// The spec 085 widget tests' setup: the analytics repository faked, today
/// fixed, facility names faked, preferences in memory, and the session user
/// configurable (its rights, whether it is an administrator and its facility,
/// which together decide the branch scope through `accountsScopeProvider`).
/// Create it per test, in `setUp`: it holds the fake's recorded calls.
class AnalyticsHarness {
  final repository = FakeAnalyticsRepository();

  /// The last pump's providers.
  late ProviderContainer container;

  /// The last pump's preferences.
  late SharedPreferences prefs;

  /// The date every preset resolves against.
  static final today = DateTime(2026, 12, 16);

  static const phone = Size(390, 844);
  static const desktop = Size(1280, 800);

  /// The privilege sets under test, as raw bits per system object.
  /// Payments (Cobranza) only: ReceivedPayments (33) Read.
  static const paymentsOnly = {SystemObject.receivedPayments: 2};

  /// Sales only, without cost: SalesByCustomer (34) Read.
  static const salesOnly = {SystemObject.salesByCustomer: 2};

  /// No analytics right at all.
  static const none = <SystemObject, int>{};

  /// Sales with every branch: SalesByCustomer (34) and
  /// SearchCreditsFromAllStores (101) Read, so the scope is wide.
  static const salesAllBranches = {
    SystemObject.salesByCustomer: 2,
    SystemObject.searchCreditsFromAllStores: 2,
  };

  /// The session user. [rights] are raw bits per system object, defaulting
  /// to [salesOnly]. An administrator or a holder of 101 is wide; anyone else
  /// is scoped to [facilityId], or has no facility when it is null.
  static User user({
    Map<SystemObject, int> rights = salesOnly,
    bool administrator = false,
    int? facilityId = 51,
    String userId = 'analyst',
  }) => User(
    userId: userId,
    email: '$userId@example.com',
    employeeId: 5,
    administrator: administrator,
    status: EntityStatus.active,
    sessionVersion: 1,
    settings: UserSettings(facilityId: facilityId),
    privileges: [
      for (final e in rights.entries)
        if (e.value != 0) Privilege(systemObject: e.key, rawValue: e.value),
    ],
  );

  /// An administrator: every family, cost, and wide scope.
  static User admin({int? facilityId = 51}) =>
      user(rights: none, administrator: true, facilityId: facilityId);

  Future<void> _setUpContainer(
    WidgetTester tester,
    User who,
    Size surface,
    Map<String, Object> initialPrefs,
    List<Override> extraOverrides,
  ) async {
    tester.view.physicalSize = surface;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(initialPrefs);
    prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      // Riverpod retries a failed provider by default; a test wants the failure.
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authProvider.overrideWith(
          () => _FixedAuthNotifier(
            AuthState.authenticated(token: 't', user: who),
          ),
        ),
        analyticsRepositoryProvider.overrideWithValue(repository),
        analyticsTodayProvider.overrideWithValue(today),
        facilityDisplayNameProvider.overrideWith(
          (ref, id) async => 'Sucursal $id',
        ),
        ...extraOverrides,
      ],
    );
    addTearDown(container.dispose);
    await container.read(authProvider.future);
  }

  /// Pumps [child] on its own, scrollable, with [who] signed in (the default
  /// [user]). [settle] false pumps one frame only, to see a loading state.
  Future<void> pumpChild(
    WidgetTester tester,
    Widget child, {
    User? who,
    Size surface = desktop,
    bool settle = true,
    bool appTheme = false,
    Map<String, Object> initialPrefs = const {},
    List<Override> extraOverrides = const [],
  }) async {
    await _setUpContainer(
      tester,
      who ?? user(),
      surface,
      initialPrefs,
      extraOverrides,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _app(
          appTheme: appTheme,
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
    settle ? await tester.pumpAndSettle() : await tester.pump();
  }

  /// Pumps an app over a [ShellSafeGoRouter] of [routes] at [location], with
  /// [who] signed in (the default [user]), and returns the router so a test
  /// can read its location.
  Future<GoRouter> pumpRouter(
    WidgetTester tester, {
    required List<RouteBase> routes,
    required String location,
    User? who,
    Size surface = desktop,
    bool settle = true,
    bool appTheme = false,
    Map<String, Object> initialPrefs = const {},
    List<Override> extraOverrides = const [],
  }) async {
    await _setUpContainer(
      tester,
      who ?? user(),
      surface,
      initialPrefs,
      extraOverrides,
    );
    final router = ShellSafeGoRouter(routes: routes, initialLocation: location);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _app(appTheme: appTheme, router: router),
      ),
    );
    settle ? await tester.pumpAndSettle() : await tester.pump();
    return router;
  }
}

/// The app around either a [home] or a [router], in es-MX.
Widget _app({required bool appTheme, Widget? home, GoRouter? router}) {
  const locale = Locale('es', 'MX');
  // The real theme, for geometry that depends on its tokens (a bare theme
  // gives a Card Flutter's 4dp margin, not cardPadding).
  final theme = appTheme
      ? AppTheme.of(const BrandConfig(displayName: 'Test')).light
      : null;
  Widget tiered(BuildContext context, Widget? child) => Theme(
    data: DesignTheme.forTier(
      Theme.of(context),
      LayoutBreakpoints.tierOfContext(context),
    ),
    child: child!,
  );
  final builder = appTheme ? tiered : null;
  return router != null
      ? MaterialApp.router(
          routerConfig: router,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: theme,
          builder: builder,
        )
      : MaterialApp(
          home: home,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: theme,
          builder: builder,
        );
}

Finder key(String k) => find.byKey(Key(k));
