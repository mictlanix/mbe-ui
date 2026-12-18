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
import 'package:mbe_ui/features/accounts/data/receivables_analytics_repository_impl.dart';
import 'package:mbe_ui/features/accounts/data/receivables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivable_account_screen.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_screen.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/features/accounts/fake_receivables_analytics_repository.dart';
import '../../../unit/features/accounts/fake_receivables_repository.dart';
import '../../../unit/features/analytics/fake_analytics_repository.dart';

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state);
  final AuthState _state;
  @override
  Future<AuthState> build() async => _state;
}

/// The spec 083 widget tests' setup: the receivables repository faked, and the
/// session user configurable (its rights, whether it is an administrator and
/// its facility). The collection figures (spec 088) come from [analytics],
/// and today is [today]. The receivables drill-down behind Exportar… comes
/// from [analyticsDetail].
class ReceivablesHarness {
  final repository = FakeReceivablesRepository();
  final analytics = FakeReceivablesAnalyticsRepository();
  final analyticsDetail = FakeAnalyticsRepository();

  /// Today for every pump: a fixed date, so period labels are stable.
  static final today = DateTime(2026, 12, 18);

  /// The last pump's providers.
  late ProviderContainer container;

  /// The session user. [rights] are raw bits per system object.
  /// Defaults to the scoped reader `qa083receivables` holds.
  static User user({
    Map<SystemObject, int>? rights,
    bool administrator = false,
    int? facilityId = 51,
  }) {
    final grants =
        rights ??
        const {
          SystemObject.accountsReceivable: 2,
          SystemObject.customerPayments: 6,
        };
    return User(
      userId: 'clerk',
      email: 'clerk@example.com',
      employeeId: 5,
      administrator: administrator,
      status: EntityStatus.active,
      sessionVersion: 1,
      settings: UserSettings(facilityId: facilityId),
      privileges: [
        for (final e in grants.entries)
          if (e.value != 0) Privilege(systemObject: e.key, rawValue: e.value),
      ],
    );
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
    tester.view.physicalSize = surface;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authProvider.overrideWith(
          () => _FixedAuthNotifier(
            AuthState.authenticated(token: 't', user: who ?? user()),
          ),
        ),
        receivablesRepositoryProvider.overrideWithValue(repository),
        receivablesAnalyticsRepositoryProvider.overrideWithValue(analytics),
        analyticsRepositoryProvider.overrideWithValue(analyticsDetail),
        analyticsTodayProvider.overrideWithValue(today),
        inputDebounceProvider.overrideWithValue(
          const Duration(milliseconds: 100),
        ),
        ...extraOverrides,
      ],
    );
    addTearDown(container.dispose);
    await container.read(authProvider.future);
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

  /// Pumps the receivables screens at [location] (the summary by default),
  /// with the faked repository. The account route is a stand-in until its
  /// screen exists, so a row tap only has to land.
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
      initialLocation: location ?? receivablesPath,
      routes: [
        GoRoute(
          path: receivablesPath,
          builder: (_, s) => Scaffold(
            body: ReceivablesSummaryScreen(query: ListQuery.fromUri(s.uri)),
          ),
        ),
        GoRoute(
          path: '$receivablesPath/:id',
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

  /// Pumps the account screen at `/sales/receivables/[location]`: the real
  /// account route, with stand-ins for the summary (Back) and for the payment
  /// and order a row can open.
  Future<GoRouter> pumpAccount(
    WidgetTester tester, {
    String customerId = '7',
    User? who,
    Size surface = const Size(1400, 1000),
    bool settle = true,
    List<Override> extraOverrides = const [],
  }) async {
    Widget standIn(String label, String key) =>
        Scaffold(body: Text(label, key: Key(key)));
    final router = GoRouter(
      initialLocation: '$receivablesPath/$customerId',
      routes: [
        GoRoute(
          path: receivablesPath,
          builder: (_, _) => standIn('summary', 'summary_stand_in'),
        ),
        GoRoute(
          path: '$receivablesPath/:customerId',
          builder: (_, s) => ReceivableAccountScreen(
            customerId: int.tryParse(s.pathParameters['customerId'] ?? ''),
          ),
        ),
        GoRoute(
          path: '/sales/payments/:id',
          builder: (_, s) =>
              standIn('payment ${s.pathParameters['id']}', 'payment_stand_in'),
        ),
        GoRoute(
          path: '/sales/orders/:id',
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

  /// Pumps an app around [router], with the faked repository, the display-name
  /// providers answering "Sucursal {id}", "Empleado {id}" and "Cliente {id}",
  /// and [who] signed in.
  Future<void> pumpRouter(
    WidgetTester tester,
    GoRouter router, {
    User? who,
    Size surface = const Size(1400, 1000),
    bool settle = true,
    List<Override> extraOverrides = const [],
    bool appTheme = false,
  }) async {
    tester.view.physicalSize = surface;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authProvider.overrideWith(
          () => _FixedAuthNotifier(
            AuthState.authenticated(token: 't', user: who ?? user()),
          ),
        ),
        receivablesRepositoryProvider.overrideWithValue(repository),
        receivablesAnalyticsRepositoryProvider.overrideWithValue(analytics),
        analyticsRepositoryProvider.overrideWithValue(analyticsDetail),
        analyticsTodayProvider.overrideWithValue(today),
        inputDebounceProvider.overrideWithValue(
          const Duration(milliseconds: 100),
        ),
        facilityDisplayNameProvider.overrideWith(
          (ref, id) async => 'Sucursal $id',
        ),
        employeeDisplayNameProvider.overrideWith(
          (ref, id) async => 'Empleado $id',
        ),
        customerDisplayNameProvider.overrideWith(
          (ref, id) async => 'Cliente $id',
        ),
        ...extraOverrides,
      ],
    );
    addTearDown(container.dispose);
    await container.read(authProvider.future);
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

/// The phone's one vertical scroll (constitution §VI): the page's own
/// scrollable, and no other vertical one that can move (a shrink-wrapped
/// table keeps its library's scrollables, sized to their content).
void expectOneVerticalScroll(WidgetTester tester) {
  final movable = [
    for (final e
        in find
            .byWidgetPredicate(
              (w) =>
                  w is Scrollable &&
                  axisDirectionToAxis(w.axisDirection) == Axis.vertical,
            )
            .evaluate())
      if ((e as StatefulElement).state is ScrollableState &&
          (e.state as ScrollableState).position.maxScrollExtent > 0)
        e,
  ];
  expect(movable, hasLength(1), reason: 'vertical scrollables that move');
  expect(
    find.ancestor(
      of: find.byWidget(movable.single.widget),
      matching: key('receivables_compact_scroll'),
    ),
    findsOneWidget,
  );
}
