import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/dashboard_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_providers.dart';
import 'package:mbe_ui/features/sales/presentation/register_controller.dart'
    show userFacilityIdProvider;

import '../accounts/accounts_test_access.dart';
import 'analytics_fixtures.dart';
import 'fake_analytics_repository.dart';

AppError _problem(String name, api.ErrorCode code) => AppError.server(
  problem: ApiProblem(codeName: name, code: code, params: const {}),
);

AppError _facilityRefusal() => _problem(
  'facility.other_facility',
  api.ErrorCode.facilityPeriodOtherFacility,
);

/// The session key a test can change, as a new sign-in would.
class _SessionKey extends Notifier<String?> {
  @override
  String? build() => 'first';

  void set(String? key) => state = key;
}

final _sessionKey = NotifierProvider<_SessionKey, String?>(_SessionKey.new);

final _today = DateTime(2026, 12, 16);

ProviderContainer _container(
  FakeAnalyticsRepository repository, {
  required AccessControlService access,
  int? facilityId = 51,
}) {
  final container = ProviderContainer(
    // Riverpod retries a failed provider by default; a test wants the failure.
    retry: (_, _) => null,
    overrides: [
      analyticsRepositoryProvider.overrideWithValue(repository),
      accessControlProvider.overrideWithValue(access),
      userFacilityIdProvider.overrideWithValue(facilityId),
      analyticsTodayProvider.overrideWithValue(_today),
      sessionKeyProvider.overrideWith((ref) => ref.watch(_sessionKey)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// The auto-dispose provider is held open while it loads, as a screen would.
Future<FamilyDashboardView> _load(
  ProviderContainer container,
  DashboardRequest request,
  AnalyticsFamily family,
) {
  final provider = familyDashboardProvider((request, family));
  container.listen(provider, (_, _) {});
  return container.read(provider.future);
}

final _admin = accessFor(const {}, administrator: true);
final _wideReader = accessFor(const {
  SystemObject.salesByCustomer: read,
  SystemObject.searchCreditsFromAllStores: read,
});
final _scopedReader = accessFor(const {SystemObject.salesByCustomer: read});

void main() {
  group('held families', () {
    test('an administrator holds every family and cost', () {
      final container = _container(FakeAnalyticsRepository(), access: _admin);
      expect(container.read(heldFamiliesProvider), AnalyticsFamily.values);
      expect(container.read(holdsCostProvider), isTrue);
    });

    test('a privilege opens only its own family', () {
      final container = _container(
        FakeAnalyticsRepository(),
        access: accessFor(const {SystemObject.receivedPayments: read}),
      );
      expect(container.read(heldFamiliesProvider), [AnalyticsFamily.payments]);
      expect(container.read(holdsCostProvider), isFalse);
    });

    test('families keep section order; cost comes from its own objects', () {
      final container = _container(
        FakeAnalyticsRepository(),
        access: accessFor(const {
          SystemObject.fiscalDocuments: read,
          SystemObject.salesByCustomer: read,
          SystemObject.grossProfitsByProduct: read,
        }),
      );
      expect(container.read(heldFamiliesProvider), [
        AnalyticsFamily.sales,
        AnalyticsFamily.fiscal,
      ]);
      expect(container.read(holdsCostProvider), isTrue);
    });

    test('no privilege holds nothing', () {
      final container = _container(
        FakeAnalyticsRepository(),
        access: accessFor(const {}),
      );
      expect(container.read(heldFamiliesProvider), isEmpty);
      expect(container.read(holdsCostProvider), isFalse);
    });
  });

  group('dashboard request scope', () {
    const choice = DashboardChoice(facilityId: 7);

    test('the choice resolves against today', () {
      final container = _container(FakeAnalyticsRepository(), access: _admin);
      final request = container.read(
        dashboardRequestProvider(const DashboardChoice()),
      )!;
      expect(request.start, DateTime(2026, 12, 1));
      expect(request.end, _today);
      expect(request.comparison, DashboardComparison.previousPeriod);
      expect(request.facilityId, isNull);
    });

    test('a wide user passes the chosen facility', () {
      final container = _container(
        FakeAnalyticsRepository(),
        access: _wideReader,
      );
      expect(container.read(dashboardRequestProvider(choice))!.facilityId, 7);
    });

    test('a scoped user always sends their own facility', () {
      final container = _container(
        FakeAnalyticsRepository(),
        access: _scopedReader,
      );
      expect(container.read(dashboardRequestProvider(choice))!.facilityId, 51);
      expect(
        container
            .read(dashboardRequestProvider(const DashboardChoice()))!
            .facilityId,
        51,
      );
    });

    test('a scoped user with no facility gets no request', () {
      final container = _container(
        FakeAnalyticsRepository(),
        access: _scopedReader,
        facilityId: null,
      );
      expect(container.read(dashboardRequestProvider(choice)), isNull);
    });
  });

  group('family dashboard', () {
    final request = DashboardRequest(
      start: DateTime(2026, 12, 1),
      end: _today,
      comparison: DashboardComparison.previousPeriod,
      facilityId: 7,
    );

    test('one repository call per held family, for that family', () async {
      final repository = FakeAnalyticsRepository();
      final container = _container(repository, access: _admin);

      for (final f in container.read(heldFamiliesProvider)) {
        final view = await _load(container, request, f);
        expect(view.dashboard.family, f);
        expect(view.facilityRefused, isFalse);
      }

      expect(
        repository.dashboardCalls.map((c) => c.family),
        AnalyticsFamily.values,
      );
      expect(repository.dashboardCalls.map((c) => c.request).toSet(), {
        request,
      });
    });

    test(
      'a wide user\'s refused facility is retried once without it',
      () async {
        final repository = FakeAnalyticsRepository()
          ..dashboardHandler = (r, f) async {
            if (r.facilityId != null) throw _facilityRefusal();
            return familyDashboardFixture(f);
          };
        final container = _container(repository, access: _wideReader);

        final view = await _load(container, request, AnalyticsFamily.sales);

        expect(view.facilityRefused, isTrue);
        expect(repository.dashboardCalls.map((c) => c.request.facilityId), [
          7,
          null,
        ]);
      },
    );

    test('a scoped user\'s refusal is surfaced, not retried', () async {
      final repository = FakeAnalyticsRepository()
        ..dashboardHandler = (_, _) async => throw _facilityRefusal();
      final container = _container(repository, access: _scopedReader);

      await expectLater(
        _load(container, request, AnalyticsFamily.sales),
        throwsA(isA<AppError>()),
      );
      expect(repository.dashboardCalls, hasLength(1));
    });

    test('another failure is surfaced, not retried', () async {
      final repository = FakeAnalyticsRepository()
        ..dashboardHandler = (_, _) async => throw const AppError.network();
      final container = _container(repository, access: _wideReader);

      await expectLater(
        _load(container, request, AnalyticsFamily.sales),
        throwsA(isA<NetworkError>()),
      );
      expect(repository.dashboardCalls, hasLength(1));
    });
  });

  group('measure units', () {
    test('read once per session', () async {
      final repository = FakeAnalyticsRepository();
      final container = _container(repository, access: _admin);

      final units = await container.read(measureUnitsProvider.future);
      await container.read(measureUnitsProvider.future);
      expect(units['net_sales'], MeasureUnit.money);
      expect(repository.catalogCalls, 1);

      container.read(_sessionKey.notifier).set('second');
      await container.read(measureUnitsProvider.future);
      expect(repository.catalogCalls, 2);
    });

    test('units and the catalog share one call', () async {
      final repository = FakeAnalyticsRepository();
      final container = _container(repository, access: _admin);

      final catalog = await container.read(exploreCatalogProvider.future);
      final units = await container.read(measureUnitsProvider.future);
      expect(repository.catalogCalls, 1);
      expect(catalog.measures, hasLength(units.length));
      expect(units['margin_pct'], MeasureUnit.ratio);
    });

    test('a refused catalog is an empty catalog', () async {
      final repository = FakeAnalyticsRepository()
        ..catalogHandler = () async =>
            throw _problem('auth.forbidden', api.ErrorCode.authPeriodForbidden);
      final container = _container(repository, access: _admin);

      expect(
        (await container.read(exploreCatalogProvider.future)).isEmpty,
        isTrue,
      );
    });

    test('a refused catalog is an empty map', () async {
      final repository = FakeAnalyticsRepository()
        ..catalogHandler = () async =>
            throw _problem('auth.forbidden', api.ErrorCode.authPeriodForbidden);
      final container = _container(repository, access: _admin);

      expect(await container.read(measureUnitsProvider.future), isEmpty);
    });

    test('another failure is surfaced', () async {
      final repository = FakeAnalyticsRepository()
        ..catalogHandler = () async => throw const AppError.network();
      final container = _container(repository, access: _admin);

      await expectLater(
        container.read(measureUnitsProvider.future),
        throwsA(isA<NetworkError>()),
      );
    });
  });
}
