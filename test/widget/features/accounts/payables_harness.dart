import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/app/theme/app_theme.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/access/user_settings.dart';
import 'package:mbe_ui/core/branding/brand_config.dart';
import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/accounts/data/payables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_account_screen.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_summary_screen.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/features/accounts/fake_payables_repository.dart';

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state);
  final AuthState _state;
  @override
  Future<AuthState> build() async => _state;
}

/// The spec 084 widget tests' setup: the payables repository faked, and the
/// session user configurable (its rights, whether it is an administrator).
/// Create it per test, in `setUp`: it holds the fake's recorded calls.
class PayablesHarness {
  final repository = FakePayablesRepository();

  /// The last pump's providers.
  late ProviderContainer container;

  /// The session user. [rights] are raw bits per system object. Defaults to
  /// the rights-limited reader `qa084payables`: Read on payables and nothing
  /// else. Payables are company-wide, so there is no facility.
  static User user({
    Map<SystemObject, int>? rights,
    bool administrator = false,
  }) {
    final grants = rights ?? const {SystemObject.accountsPayable: 2};
    return User(
      userId: 'treasurer',
      email: 'treasurer@example.com',
      employeeId: 5,
      administrator: administrator,
      status: EntityStatus.active,
      sessionVersion: 1,
      settings: const UserSettings(),
      privileges: [
        for (final e in grants.entries)
          if (e.value != 0) Privilege(systemObject: e.key, rawValue: e.value),
      ],
    );
  }

  /// A user who can read payables, suppliers and purchase orders and read and
  /// update supplier payments: every link and the apply action show.
  static User fullUser() => user(
    rights: const {
      SystemObject.accountsPayable: 2,
      SystemObject.suppliers: 2,
      SystemObject.purchasesOrders: 2,
      SystemObject.supplierPayment: 6,
    },
  );

  List<Override> get _overrides => [
    payablesRepositoryProvider.overrideWithValue(repository),
    inputDebounceProvider.overrideWithValue(const Duration(milliseconds: 100)),
    supplierDisplayNameProvider.overrideWith(
      (ref, id) async => 'Proveedor $id',
    ),
  ];

  Future<void> _setUpContainer(
    WidgetTester tester,
    User who,
    Size surface,
    List<Override> extraOverrides,
  ) async {
    tester.view.physicalSize = surface;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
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
        ..._overrides,
        ...extraOverrides,
      ],
    );
    addTearDown(container.dispose);
    await container.read(authProvider.future);
  }

  /// Pumps [child] on its own, with the faked repository and [who] signed in.
  /// [settle] false pumps one frame only, to see a loading state.
  Future<void> pumpChild(
    WidgetTester tester,
    Widget child, {
    User? who,
    Size surface = const Size(1400, 1000),
    bool settle = true,
    List<Override> extraOverrides = const [],
  }) async {
    await _setUpContainer(tester, who ?? user(), surface, extraOverrides);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('es', 'MX'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
    settle ? await tester.pumpAndSettle() : await tester.pump();
  }

  /// Pumps the payables summary at [location] (the list by default), with the
  /// faked repository. The account route is a stand-in until its screen is
  /// pumped by [pumpAccount], so a row tap only has to land.
  Future<GoRouter> pump(
    WidgetTester tester, {
    User? who,
    String? location,
    Size surface = const Size(1400, 1000),
    bool settle = true,
    List<Override> extraOverrides = const [],
    bool appTheme = false,
  }) async {
    final router = GoRouter(
      initialLocation: location ?? payablesPath,
      routes: [
        GoRoute(
          path: payablesPath,
          builder: (_, s) => Scaffold(
            body: PayablesSummaryScreen(query: ListQuery.fromUri(s.uri)),
          ),
        ),
        GoRoute(
          path: '$payablesPath/:id',
          builder: (_, s) => Scaffold(
            body: Text(
              'account ${s.pathParameters['id']}',
              key: const Key('account_stand_in'),
            ),
          ),
        ),
      ],
    );
    await pumpRouter(
      tester,
      router,
      who: who,
      surface: surface,
      settle: settle,
      extraOverrides: extraOverrides,
      appTheme: appTheme,
    );
    return router;
  }

  /// Pumps the account screen at `/purchases/payables/[supplierId]`: the real
  /// account route, with stand-ins for the summary (Back) and for the purchase
  /// order and supplier payment a row can open.
  Future<GoRouter> pumpAccount(
    WidgetTester tester, {
    String supplierId = '318',
    User? who,
    Size surface = const Size(1400, 1000),
    bool settle = true,
    List<Override> extraOverrides = const [],
  }) async {
    Widget standIn(String label, String key) =>
        Scaffold(body: Text(label, key: Key(key)));
    final router = GoRouter(
      initialLocation: '$payablesPath/$supplierId',
      routes: [
        GoRoute(
          path: payablesPath,
          builder: (_, _) => standIn('summary', 'summary_stand_in'),
        ),
        GoRoute(
          path: '$payablesPath/:supplierId',
          builder: (_, s) => PayableAccountScreen(
            supplierId: int.tryParse(s.pathParameters['supplierId'] ?? ''),
          ),
        ),
        GoRoute(
          path: '/purchases/supplier-payments/:id',
          builder: (_, s) =>
              standIn('payment ${s.pathParameters['id']}', 'payment_stand_in'),
        ),
        GoRoute(
          path: '/purchases/orders/:id',
          builder: (_, s) =>
              standIn('order ${s.pathParameters['id']}', 'order_stand_in'),
        ),
      ],
    );
    await pumpRouter(
      tester,
      router,
      who: who,
      surface: surface,
      settle: settle,
      extraOverrides: extraOverrides,
    );
    return router;
  }

  /// Pumps an app around [router], with the faked repository and [who] signed
  /// in.
  Future<void> pumpRouter(
    WidgetTester tester,
    GoRouter router, {
    User? who,
    Size surface = const Size(1400, 1000),
    bool settle = true,
    List<Override> extraOverrides = const [],
    bool appTheme = false,
  }) async {
    await _setUpContainer(tester, who ?? user(), surface, extraOverrides);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('es', 'MX'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // The real theme, for geometry that depends on its tokens (a bare
          // theme gives a Card Flutter's 4dp margin, not cardPadding).
          theme: appTheme
              ? AppTheme.of(const BrandConfig(displayName: 'Test')).light
              : null,
          builder: appTheme
              ? (context, child) => Theme(
                  data: DesignTheme.forTier(
                    Theme.of(context),
                    LayoutBreakpoints.tierOfContext(context),
                  ),
                  child: child!,
                )
              : null,
        ),
      ),
    );
    settle ? await tester.pumpAndSettle() : await tester.pump();
  }
}

Finder key(String k) => find.byKey(Key(k));
