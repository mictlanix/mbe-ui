import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/data/payables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_summary_controller.dart';

import 'fake_payables_repository.dart';
import 'payables_fixtures.dart';

ProviderContainer _container(FakePayablesRepository repository) {
  final container = ProviderContainer(
    // Riverpod retries a failed provider by default; a test wants the failure.
    retry: (_, _) => null,
    overrides: [payablesRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  return container;
}

/// The auto-dispose controller is held open while it loads, as a screen would.
Future<PayablesView> _load(ProviderContainer container, AccountsFilter f) {
  final provider = payablesSummaryControllerProvider(f);
  container.listen(provider, (_, _) {});
  return container.read(provider.future);
}

void main() {
  test('the request carries the filter and no facility or agent', () async {
    final repository = FakePayablesRepository();
    final container = _container(repository);

    const filter = AccountsFilter(
      sort: AccountsSort.overdue,
      overdueOnly: true,
      partyId: 318,
    );
    final view = await _load(container, filter);

    final call = repository.listCalls.single;
    expect(call.sort, AccountsSort.overdue);
    expect(call.overdueOnly, isTrue);
    expect(call.partyId, 318);
    expect(call.skip, 0);
    expect(call.limit, payablesPageSize);
    expect(view.page.items, hasLength(2));
    expect(view.totals!.owed.toString(), '824450');
  });

  test('paging maps to skip', () async {
    final repository = FakePayablesRepository(
      page: defaultPayablesPage(total: 500),
    );
    final container = _container(repository);

    await _load(container, const AccountsFilter(pageIndex: 2));

    expect(repository.listCalls.first.skip, 2 * payablesPageSize);
  });

  test('a page past the end clamps to the last page', () async {
    final repository = FakePayablesRepository();
    repository.listHandler = (call) async => call.skip >= 50
        ? defaultPayablesPage(items: const [], total: 60)
        : defaultPayablesPage(total: 60);
    final container = _container(repository);

    final view = await _load(container, const AccountsFilter(pageIndex: 9));

    expect(repository.listCalls.map((c) => c.skip), [450, 50]);
    expect(view.page.pageIndex, 1);
  });

  test('the cutoff comes from the response', () async {
    final repository = FakePayablesRepository(
      page: defaultPayablesPage(cutoff: DateTime(2027, 1, 4)),
    );
    final container = _container(repository);

    final view = await _load(container, const AccountsFilter());

    expect(view.cutoff, DateTime(2027, 1, 4));
  });

  test('before go-live the cutoff is null and the page is empty', () async {
    final repository = FakePayablesRepository(
      page: defaultPayablesPage(items: const [], noCutoff: true),
    );
    final container = _container(repository);

    final view = await _load(container, const AccountsFilter());

    expect(view.cutoff, isNull);
    expect(view.page.items, isEmpty);
    expect(view.page.total, 0);
  });

  test('a failure is surfaced as it is', () async {
    final repository = FakePayablesRepository();
    repository.listHandler = (_) async => throw const AppError.network();
    final container = _container(repository);

    await expectLater(
      _load(container, const AccountsFilter()),
      throwsA(isA<NetworkError>()),
    );
    expect(repository.listCalls, hasLength(1));
  });
}
