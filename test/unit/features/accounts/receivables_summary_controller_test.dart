import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_ui/features/accounts/data/receivables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_controller.dart';
import 'package:mbe_ui/features/sales/presentation/register_controller.dart'
    show userFacilityIdProvider;

import 'accounts_test_access.dart';
import 'fake_receivables_repository.dart';

AppError _facilityRefusal() => AppError.server(
  problem: ApiProblem(
    codeName: 'facility.other_facility',
    code: api.ErrorCode.facilityPeriodOtherFacility,
    params: const {'resource': 'receivable'},
  ),
);

ProviderContainer _container(
  FakeReceivablesRepository repository, {
  required AccessControlService access,
  int? facilityId = 51,
}) {
  final container = ProviderContainer(
    // Riverpod retries a failed provider by default; a test wants the failure.
    retry: (_, _) => null,
    overrides: [
      receivablesRepositoryProvider.overrideWithValue(repository),
      accessControlProvider.overrideWithValue(access),
      userFacilityIdProvider.overrideWithValue(facilityId),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// The auto-dispose controller is held open while it loads, as a screen would.
Future<ReceivablesView> _load(ProviderContainer container, AccountsFilter f) {
  final provider = receivablesSummaryControllerProvider(f);
  container.listen(provider, (_, _) {});
  return container.read(provider.future);
}

final _wide = accessFor(const {}, administrator: true);
final _scoped = accessFor(scopedReader);

void main() {
  group('request mapping', () {
    test('a wide user sends the filter, with no facility by default', () async {
      final repository = FakeReceivablesRepository();
      final container = _container(repository, access: _wide);

      const filter = AccountsFilter(
        sort: AccountsSort.overdue,
        overdueOnly: true,
        partyId: 7,
        salesAgentId: 3,
      );
      final view = await _load(container, filter);

      final call = repository.listCalls.single;
      expect(call.sort, AccountsSort.overdue);
      expect(call.overdueOnly, isTrue);
      expect(call.partyId, 7);
      expect(call.salesAgentId, 3);
      expect(call.facilityId, isNull);
      expect(call.skip, 0);
      expect(call.limit, receivablesPageSize);
      expect(view.page.items, hasLength(2));
      expect(view.totals!.owed.toString(), '147420');
      expect(view.facilityRefused, isFalse);
    });

    test('a wide user may narrow to one facility', () async {
      final repository = FakeReceivablesRepository();
      final container = _container(repository, access: _wide);

      await _load(container, const AccountsFilter(facilityId: 52));

      expect(repository.listCalls.single.facilityId, 52);
    });

    test(
      'a scoped user always sends their own facility, never the facet',
      () async {
        final repository = FakeReceivablesRepository();
        final container = _container(
          repository,
          access: _scoped,
          facilityId: 51,
        );

        // Even a URL that names another facility is overridden.
        await _load(container, const AccountsFilter(facilityId: 99));

        expect(repository.listCalls.single.facilityId, 51);
      },
    );

    test('paging maps to skip', () async {
      final repository = FakeReceivablesRepository(
        page: defaultPage(total: 500),
      );
      final container = _container(repository, access: _wide);

      await _load(container, const AccountsFilter(pageIndex: 2));

      expect(repository.listCalls.first.skip, 2 * receivablesPageSize);
    });

    test('a page past the end clamps to the last page', () async {
      final repository = FakeReceivablesRepository();
      repository.listHandler = (call) async => call.skip >= 50
          ? defaultPage(items: const [], total: 60)
          : defaultPage(total: 60);
      final container = _container(repository, access: _wide);

      final view = await _load(container, const AccountsFilter(pageIndex: 9));

      expect(repository.listCalls.map((c) => c.skip), [450, 50]);
      expect(view.page.pageIndex, 1);
    });

    test('a user with no facility is a programming error, not a request', () {
      final repository = FakeReceivablesRepository();
      final container = _container(
        repository,
        access: _scoped,
        facilityId: null,
      );

      expect(
        _load(container, const AccountsFilter()),
        throwsA(isA<StateError>()),
      );
      expect(repository.listCalls, isEmpty);
    });
  });

  group('a refused facility', () {
    test('a wide user is retried once without it, and told', () async {
      final repository = FakeReceivablesRepository();
      repository.listHandler = (call) async {
        if (call.facilityId != null) throw _facilityRefusal();
        return defaultPage();
      };
      final container = _container(repository, access: _wide);

      final view = await _load(container, const AccountsFilter(facilityId: 99));

      expect(repository.listCalls.map((c) => c.facilityId), [99, null]);
      expect(view.facilityRefused, isTrue);
      expect(view.page.items, isNotEmpty);
    });

    test('a scoped user is not retried: the refusal surfaces', () async {
      final repository = FakeReceivablesRepository();
      repository.listHandler = (_) async => throw _facilityRefusal();
      final container = _container(repository, access: _scoped);

      await expectLater(
        _load(container, const AccountsFilter()),
        throwsA(isA<AppError>()),
      );
      expect(repository.listCalls, hasLength(1));
    });

    test('any other failure is surfaced as it is', () async {
      final repository = FakeReceivablesRepository();
      repository.listHandler = (_) async => throw const AppError.network();
      final container = _container(repository, access: _wide);

      await expectLater(
        _load(container, const AccountsFilter(facilityId: 99)),
        throwsA(isA<NetworkError>()),
      );
      expect(repository.listCalls, hasLength(1));
    });
  });

  test('the scope and totals come from the response, not the client', () async {
    final repository = FakeReceivablesRepository(
      page: defaultPage(allFacilities: false, facilityId: 51),
    );
    final container = _container(repository, access: _scoped);

    final view = await _load(container, const AccountsFilter());

    expect(view.scope.allFacilities, isFalse);
    expect(view.scope.facilityId, 51);
  });
}
