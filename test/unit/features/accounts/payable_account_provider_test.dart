import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/data/payables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_account_provider.dart';

import 'fake_payables_repository.dart';
import 'payables_fixtures.dart';

ProviderContainer _container(FakePayablesRepository repository) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [payablesRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  return container;
}

Future<PartyAccount> _load(ProviderContainer container, int supplierId) {
  final provider = payableAccountProvider(supplierId);
  container.listen(provider, (_, _) {});
  return container.read(provider.future);
}

void main() {
  test('loads the account of the supplier it is keyed by', () async {
    final repository = FakePayablesRepository();
    final container = _container(repository);

    final account = await _load(container, 318);

    expect(repository.accountCalls, [318]);
    expect(account.summary.partyId, 318);
    expect(account.documents, hasLength(3));
    expect(account.payments, isNotEmpty);
  });

  test('two suppliers are two requests, one supplier is one', () async {
    final repository = FakePayablesRepository();
    final container = _container(repository);

    await _load(container, 318);
    await _load(container, 318);
    await _load(container, 320);

    expect(repository.accountCalls, [318, 320]);
  });

  test(
    'a missing supplier surfaces its code, for the screen to say so',
    () async {
      final repository = FakePayablesRepository();
      repository.accountHandler = (_) async => throw AppError.notFound(
        null,
        ApiProblem(
          codeName: 'resource.not_found',
          code: api.ErrorCode.resourcePeriodNotFound,
          params: const {'resource': 'supplier'},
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

  test('invalidating reloads it: what an apply does (FR-014)', () async {
    final repository = FakePayablesRepository();
    final container = _container(repository);
    await _load(container, 318);

    container.invalidate(payableAccountProvider(318));
    await container.read(payableAccountProvider(318).future);

    expect(repository.accountCalls, [318, 318]);
  });

  test('a supplier with nothing open still loads, with no orders', () async {
    final repository = FakePayablesRepository(
      account: domainSupplierAccount(documents: const []),
    );
    final container = _container(repository);

    final account = await _load(container, 318);

    expect(account.documents, isEmpty);
    expect(account.payments, isNotEmpty);
  });
}
