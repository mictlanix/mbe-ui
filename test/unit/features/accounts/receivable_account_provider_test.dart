import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/data/receivables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivable_account_provider.dart';

import 'fake_receivables_repository.dart';
import 'receivables_fixtures.dart';

ProviderContainer _container(FakeReceivablesRepository repository) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [receivablesRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  return container;
}

Future<PartyAccount> _load(ProviderContainer container, int customerId) {
  final provider = receivableAccountProvider(customerId);
  container.listen(provider, (_, _) {});
  return container.read(provider.future);
}

void main() {
  test('loads the account of the customer it is keyed by', () async {
    final repository = FakeReceivablesRepository();
    final container = _container(repository);

    final account = await _load(container, 7);

    expect(repository.accountCalls, [7]);
    expect(account.summary.partyId, 7);
    expect(account.documents, isNotEmpty);
    expect(account.payments, isNotEmpty);
  });

  test('two customers are two requests, one customer is one', () async {
    final repository = FakeReceivablesRepository();
    final container = _container(repository);

    await _load(container, 7);
    await _load(container, 7);
    await _load(container, 8);

    expect(repository.accountCalls, [7, 8]);
  });

  test(
    'a missing customer surfaces its code, for the screen to say so',
    () async {
      final repository = FakeReceivablesRepository();
      repository.accountHandler = (_) async => throw AppError.notFound(
        null,
        ApiProblem(
          codeName: 'resource.not_found',
          code: api.ErrorCode.resourcePeriodNotFound,
          params: const {'resource': 'customer'},
        ),
      );
      final container = _container(repository);

      await expectLater(
        _load(container, 99),
        throwsA(
          isA<AppError>().having(
            (e) => e.problem?.code,
            'code',
            api.ErrorCode.resourcePeriodNotFound,
          ),
        ),
      );
    },
  );

  test('invalidating reloads it: what an apply does (FR-013)', () async {
    final repository = FakeReceivablesRepository();
    final container = _container(repository);
    await _load(container, 7);

    container.invalidate(receivableAccountProvider(7));
    await container.read(receivableAccountProvider(7).future);

    expect(repository.accountCalls, [7, 7]);
  });

  test('a customer with nothing open still loads, with no orders', () async {
    final repository = FakeReceivablesRepository(
      account: domainAccount(documents: const []),
    );
    final container = _container(repository);

    final account = await _load(container, 7);

    expect(account.documents, isEmpty);
    expect(account.payments, isNotEmpty);
  });
}
