import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/accounts/data/receivables_analytics_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/collection_performance_provider.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/sales/presentation/register_controller.dart'
    show userFacilityIdProvider;

import 'accounts_test_access.dart';
import 'fake_receivables_analytics_repository.dart';

ProviderContainer _container(
  FakeReceivablesAnalyticsRepository repository, {
  required AccessControlService access,
  int? facilityId = 51,
}) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      receivablesAnalyticsRepositoryProvider.overrideWithValue(repository),
      accessControlProvider.overrideWithValue(access),
      userFacilityIdProvider.overrideWithValue(facilityId),
      analyticsTodayProvider.overrideWithValue(DateTime(2026, 12, 18)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<CollectionPerformance> _load(ProviderContainer c, AccountsFilter f) {
  final provider = collectionPerformanceProvider(collectionKeyOf(f));
  c.listen(provider, (_, _) {});
  return c.read(provider.future);
}

final _wide = accessFor(const {}, administrator: true);

void main() {
  test('one request per key; the page, sort and "Solo vencidos" are not part '
      'of it', () async {
    final repository = FakeReceivablesAnalyticsRepository();
    final container = _container(repository, access: _wide);

    await _load(container, const AccountsFilter());
    await _load(container, const AccountsFilter(pageIndex: 3));
    await _load(
      container,
      const AccountsFilter(sort: AccountsSort.oldest, overdueOnly: true),
    );
    expect(repository.collectionCalls, hasLength(1));

    await _load(
      container,
      const AccountsFilter(collectionPeriod: CollectionPeriod.thisMonth()),
    );
    await _load(container, const AccountsFilter(salesAgentId: 3));
    await _load(container, const AccountsFilter(partyId: 4));
    expect(repository.collectionCalls, [
      const CollectionKey(),
      const CollectionKey(collectionPeriod: CollectionPeriod.thisMonth()),
      const CollectionKey(salesAgentId: 3),
      const CollectionKey(customerId: 4),
    ]);
  });

  test('a wide user sends the chosen branch', () async {
    final repository = FakeReceivablesAnalyticsRepository();
    final container = _container(repository, access: _wide);

    await _load(container, const AccountsFilter(facilityId: 52));
    expect(repository.collectionCalls.single.facilityId, 52);
  });

  test('a scoped user always sends their own branch', () async {
    final repository = FakeReceivablesAnalyticsRepository();
    final container = _container(repository, access: accessFor(scopedReader));

    await _load(container, const AccountsFilter(facilityId: 99));
    expect(repository.collectionCalls.single.facilityId, 51);
  });

  test('without 18 or 46 nothing is asked', () async {
    final repository = FakeReceivablesAnalyticsRepository();
    final access = accessFor(const {SystemObject.customerPayments: read});
    final container = _container(repository, access: access);

    expect(canSeeCollection(access), isFalse);
    await expectLater(
      _load(container, const AccountsFilter()),
      throwsA(isA<StateError>()),
    );
    expect(repository.collectionCalls, isEmpty);
  });

  test('46 alone is enough to see the figures', () {
    expect(
      canSeeCollection(
        accessFor(const {SystemObject.customerDebtReport: read}),
      ),
      isTrue,
    );
  });
}
