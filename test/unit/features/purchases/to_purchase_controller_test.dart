import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/purchases/data/purchase_order_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/purchase_order.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/purchase_order_repository.dart';
import 'package:mbe_ui/features/purchases/presentation/orders/purchase_order_actions.dart';
import 'package:mbe_ui/features/purchases/presentation/to_purchase/to_purchase_controller.dart';
import 'package:mbe_ui/features/purchases/presentation/to_purchase/to_purchase_filter.dart';

import 'purchase_order_fixtures.dart';

class MockPurchaseOrderRepository extends Mock
    implements PurchaseOrderRepository {}

List<ToPurchaseGroup> _groups(int n) => [
  for (var i = 0; i < n; i++) aToPurchaseGroup(supplierId: i + 1),
];

/// Stubs every `toPurchase` call to answer [answer].
void _stub(
  MockPurchaseOrderRepository repository,
  Future<ToPurchasePage> Function(Invocation) answer,
) => when(
  () => repository.toPurchase(
    facilityId: any(named: 'facilityId'),
    supplierId: any(named: 'supplierId'),
    noSupplier: any(named: 'noSupplier'),
    search: any(named: 'search'),
    skip: any(named: 'skip'),
    limit: any(named: 'limit'),
  ),
).thenAnswer(answer);

/// Spec 080 FR-007–FR-009, FR-031, research R5 (T011); server paging, search
/// and the supplier facet from mictlanix/mbe-api#354.
void main() {
  late MockPurchaseOrderRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = MockPurchaseOrderRepository();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        purchaseOrderRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
  });

  group('ToPurchaseFilter', () {
    test('reads the search, facility, supplier and page from the URL', () {
      final filter = ToPurchaseFilter.fromQuery(
        const ListQuery(
          search: 'tornillo',
          pageIndex: 2,
        ).withFacet('facility', '4').withFacet('supplier', '12'),
      );
      expect(
        filter,
        const ToPurchaseFilter(
          facilityId: 4,
          supplierId: 12,
          search: 'tornillo',
          pageIndex: 2,
        ),
      );
      expect(filter.activeFilterCount, 2);
      expect(filter.isNarrowed, isTrue);
    });

    test('supplier=none is "Sin proveedor"', () {
      final filter = ToPurchaseFilter.fromQuery(
        const ListQuery().withFacet('supplier', toPurchaseNoSupplierFacet),
      );
      expect(filter.noSupplier, isTrue);
      expect(filter.supplierId, isNull);
      expect(filter.activeFilterCount, 1);
    });

    test('ignores a non-numeric facility or supplier', () {
      final filter = ToPurchaseFilter.fromQuery(
        const ListQuery().withFacet('facility', 'x').withFacet('supplier', 'y'),
      );
      expect(filter.facilityId, isNull);
      expect(filter.supplierId, isNull);
      expect(filter.noSupplier, isFalse);
      expect(filter.activeFilterCount, 0);
    });

    test('the search alone narrows but is no facet', () {
      final filter = ToPurchaseFilter.fromQuery(
        const ListQuery(search: 'A-100'),
      );
      expect(filter.activeFilterCount, 0);
      expect(filter.isNarrowed, isTrue);
    });
  });

  test('sends the filter and the page window to the repository', () async {
    _stub(repository, (_) async => aToPurchasePage(_groups(1), total: 41));

    await container.read(
      toPurchaseControllerProvider(
        const ToPurchaseFilter(
          facilityId: 4,
          supplierId: 12,
          search: '  tornillo ',
          pageIndex: 2,
        ),
      ).future,
    );

    verify(
      () => repository.toPurchase(
        facilityId: 4,
        supplierId: 12,
        search: 'tornillo',
        skip: 40,
        limit: toPurchasePageSize,
      ),
    ).called(1);
  });

  test('sends "Sin proveedor" and no blank search', () async {
    _stub(repository, (_) async => aToPurchasePage(_groups(1)));

    await container.read(
      toPurchaseControllerProvider(
        const ToPurchaseFilter(noSupplier: true, search: '   '),
      ).future,
    );

    verify(
      () => repository.toPurchase(noSupplier: true, skip: 0, limit: 20),
    ).called(1);
  });

  test("keeps the page in the server's order", () async {
    final page = aToPurchasePage([
      aToPurchaseGroup(supplierId: 9),
      aToPurchaseGroup(supplierId: 3),
      aToPurchaseGroup(supplierId: null, supplierName: null),
    ]);
    _stub(repository, (_) async => page);

    expect(
      await container.read(
        toPurchaseControllerProvider(const ToPurchaseFilter()).future,
      ),
      page,
    );
  });

  test('a page past the last one is clamped to the last', () async {
    _stub(repository, (invocation) async {
      final skip = invocation.namedArguments[#skip] as int;
      return skip == 0
          ? aToPurchasePage(_groups(5), total: 25)
          : skip == 20
          ? aToPurchasePage(_groups(5), total: 25, pageIndex: 1)
          : aToPurchasePage(const [], total: 25, pageIndex: 9);
    });

    final page = await container.read(
      toPurchaseControllerProvider(const ToPurchaseFilter(pageIndex: 9)).future,
    );

    expect(page.pageIndex, 1);
    expect(page.items, hasLength(5));
  });

  test('keeps an error as an AppError', () async {
    _stub(repository, (_) async => throw const AppError.network());

    await expectLater(
      container.read(
        toPurchaseControllerProvider(const ToPurchaseFilter()).future,
      ),
      throwsA(isA<NetworkError>()),
    );
  });

  group('invalidated by the order actions', () {
    const filter = ToPurchaseFilter();

    setUp(() async {
      _stub(repository, (_) async => aToPurchasePage(_groups(1)));
      // The screen keeps it alive.
      container.listen(toPurchaseControllerProvider(filter), (_, _) {});
      await container.read(toPurchaseControllerProvider(filter).future);
    });

    void verifyFetched(int times) => verify(
      () => repository.toPurchase(skip: 0, limit: toPurchasePageSize),
    ).called(times);

    Future<void> reloaded() async {
      await container.read(toPurchaseControllerProvider(filter).future);
      verifyFetched(2);
    }

    test('after createFromGroup', () async {
      when(
        () => repository.createFromGroup(supplierId: 1, facilityId: 2),
      ).thenAnswer((_) async => anOrder(id: 402));

      await container
          .read(purchaseOrderActionsProvider.notifier)
          .createFromGroup(supplierId: 1, facilityId: 2);

      await reloaded();
    });

    test('after cancel', () async {
      when(() => repository.cancel(310)).thenAnswer((_) async => anOrder());

      await container.read(purchaseOrderActionsProvider.notifier).cancel(310);

      await reloaded();
    });

    test('after a createFromGroup refused with nothing_pending', () async {
      when(
        () => repository.createFromGroup(supplierId: 1, facilityId: 2),
      ).thenAnswer(
        (_) async => throw AppError.validation(
          [],
          'purchase_order.nothing_pending',
          ApiProblem(
            codeName: 'purchase_order.nothing_pending',
            code: api.ErrorCode.purchaseOrderPeriodNothingPending,
          ),
        ),
      );

      final result = await container
          .read(purchaseOrderActionsProvider.notifier)
          .createFromGroup(supplierId: 1, facilityId: 2);

      expect(result.error, isNotNull);
      await reloaded();
    });

    test('not after another createFromGroup refusal', () async {
      when(
        () => repository.createFromGroup(supplierId: 1, facilityId: 2),
      ).thenAnswer(
        (_) async => throw AppError.validation(
          [],
          'purchase_order.no_supplier',
          ApiProblem(
            codeName: 'purchase_order.no_supplier',
            code: api.ErrorCode.purchaseOrderPeriodNoSupplier,
          ),
        ),
      );

      await container
          .read(purchaseOrderActionsProvider.notifier)
          .createFromGroup(supplierId: 1, facilityId: 2);
      await container.read(toPurchaseControllerProvider(filter).future);

      verifyFetched(1);
    });

    test('not after a refusal', () async {
      when(
        () => repository.cancel(310),
      ).thenAnswer((_) async => throw const AppError.network());

      await container.read(purchaseOrderActionsProvider.notifier).cancel(310);
      await container.read(toPurchaseControllerProvider(filter).future);

      verifyFetched(1);
    });
  });
}
