import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/access/user_settings.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/catalog/data/warehouse_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/warehouse.dart';
import 'package:mbe_ui/features/inventory/data/stock_analytics_repository_impl.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';
import 'package:mbe_ui/features/inventory/presentation/stock/stock_list_controller.dart';

import 'fake_stock_analytics_repository.dart';

/// Spec 087 T010 and T016: Existencias's page, KPI and count providers.
void main() {
  final today = DateTime(2026, 12, 17);
  late FakeStockAnalyticsRepository repository;

  setUp(() => repository = FakeStockAnalyticsRepository());

  User user({bool cost = false, int? pointSaleWarehouseId}) => User(
    userId: 'clerk',
    email: 'clerk@example.com',
    administrator: false,
    status: EntityStatus.active,
    sessionVersion: 1,
    settings: UserSettings(
      facilityId: 2,
      pointSaleWarehouseId: pointSaleWarehouseId,
    ),
    privileges: [
      const Privilege(
        systemObject: SystemObject.warehouseStockReport,
        rawValue: 2,
      ),
      if (cost)
        const Privilege(
          systemObject: SystemObject.grossProfitsByProduct,
          rawValue: 2,
        ),
    ],
  );

  ProviderContainer container({bool cost = true, int? startingWarehouse}) {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        stockAnalyticsRepositoryProvider.overrideWithValue(repository),
        analyticsTodayProvider.overrideWithValue(today),
        accessControlProvider.overrideWithValue(
          AccessControlService(
            AuthState.authenticated(
              token: 't',
              user: user(cost: cost),
            ),
          ),
        ),
        stockStartingWarehouseProvider.overrideWith(
          (ref) async => startingWarehouse,
        ),
        warehouseByIdProvider.overrideWith(
          (ref, id) async => Warehouse(
            warehouseId: id,
            facilityId: 8,
            facilityName: 'Sucursal 8',
            code: 'W$id',
            name: 'Almacén $id',
            status: EntityStatus.active,
          ),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  /// Every visible view's count, settled.
  Future<Map<StockView, AsyncValue<int>>> counts(
    ProviderContainer c,
    StockAnalyticsQuery key,
  ) async {
    c.listen(stockViewCountsProvider(key), (_, _) {});
    for (final view in c.read(stockViewCountsProvider(key)).keys) {
      try {
        await c.read(stockViewCountProvider(key, view).future);
      } catch (_) {}
    }
    return c.read(stockViewCountsProvider(key));
  }

  /// The query for [address], once the starting warehouse is read.
  Future<StockAnalyticsQuery?> resolve(
    ProviderContainer c,
    ListQuery address,
  ) async {
    c.listen(stockAnalyticsQueryProvider(address), (_, _) {});
    await c.read(stockStartingWarehouseProvider.future);
    return c.read(stockAnalyticsQueryProvider(address));
  }

  group('stockAnalyticsQueryProvider', () {
    test('starts on the point-of-sale warehouse', () async {
      final q = await resolve(
        container(startingWarehouse: 7),
        const ListQuery(),
      );
      expect(q!.warehouseId, 7);
      expect(q.allWarehouses, isFalse);
    });

    test('the address wins, with no wait for the starting warehouse', () {
      final q = container(startingWarehouse: 7).read(
        stockAnalyticsQueryProvider(
          const ListQuery().withFacet('warehouse', '3'),
        ),
      );
      expect(q!.warehouseId, 3);
    });

    test('with no warehouse anywhere it shows every warehouse', () async {
      final q = await resolve(container(), const ListQuery());
      expect(q!.warehouseId, isNull);
      expect(q.allWarehouses, isTrue);
    });

    test('Sin costo without the cost privilege reads as Todo', () {
      final address = const ListQuery()
          .withFacet('warehouse', '3')
          .withFacet('show', 'uncosted');
      expect(
        container(cost: false).read(stockAnalyticsQueryProvider(address))!.view,
        StockView.all,
      );
      expect(
        container().read(stockAnalyticsQueryProvider(address))!.view,
        StockView.uncosted,
      );
    });

    test('a value sort without the cost privilege reads as by code', () {
      final address = const ListQuery()
          .withFacet('warehouse', '3')
          .withFacet('sort', '-value');
      expect(
        container(cost: false).read(stockAnalyticsQueryProvider(address))!.sort,
        StockSort.codeAsc,
      );
      expect(
        container().read(stockAnalyticsQueryProvider(address))!.sort,
        StockSort.valueDesc,
      );
      // Cover, suggested and name need no cost.
      expect(
        container(cost: false)
            .read(
              stockAnalyticsQueryProvider(
                address.withFacet('sort', '-suggested'),
              ),
            )!
            .sort,
        StockSort.suggestedDesc,
      );
    });
  });

  group('stockPageProvider', () {
    test('one list request per page change', () async {
      final c = container();
      const q = StockAnalyticsQuery(warehouseId: 3);
      c.listen(stockPageProvider(q.copyWith(pageIndex: 1)), (_, _) {});
      await c.read(stockPageProvider(q).future);
      await c.read(stockPageProvider(q.copyWith(pageIndex: 1)).future);
      await c.read(stockPageProvider(q.copyWith(pageIndex: 1)).future);
      expect(
        repository.listCalls.map((q) => q.pageIndex),
        unorderedEquals([0, 1]),
      );
      expect(
        q.copyWith(pageIndex: 1).toDetailRequest(today).skip,
        kStockPageSize,
      );
    });

    test('each view sends its flag', () async {
      final c = container();
      for (final view in StockView.values) {
        await c.read(
          stockPageProvider(
            const StockAnalyticsQuery(warehouseId: 3).withView(view),
          ).future,
        );
        final sent = repository.listCalls.last;
        expect(sent.view, view);
        expect(sent.toDetailRequest(today).flag, view.flag);
      }
      expect(StockView.reorder.flag, api.DetailFlag.belowReorder);
    });

    test('a view change asks for the list only', () async {
      final c = container();
      const q = StockAnalyticsQuery(warehouseId: 3, pageIndex: 2);
      c.listen(stockKpisProvider(q.kpiKey), (_, _) {});
      await c.read(stockKpisProvider(q.kpiKey).future);
      await counts(c, q.countKey);
      await c.read(stockPageProvider(q).future);
      final kpis = repository.kpisCalls.length;
      final countCalls = repository.countCalls.length;

      final next = q.withView(StockView.stockOut);
      c.listen(stockKpisProvider(next.kpiKey), (_, _) {});
      expect(next.pageIndex, 0);
      await c.read(stockPageProvider(next).future);
      await c.read(stockKpisProvider(next.kpiKey).future);
      await counts(c, next.countKey);

      expect(repository.listCalls, hasLength(2));
      expect(repository.kpisCalls, hasLength(kpis));
      expect(repository.countCalls, hasLength(countCalls));
    });
  });

  group('stockKpisProvider', () {
    test('no KPI request without the cost privilege', () async {
      final kpis = await container(cost: false).read(
        stockKpisProvider(const StockAnalyticsQuery(warehouseId: 3)).future,
      );
      expect(kpis, isNull);
      expect(repository.kpisCalls, isEmpty);
    });

    test('not asked again on a page, sort, product or view change', () async {
      final c = container();
      const q = StockAnalyticsQuery(warehouseId: 3);
      c.listen(stockKpisProvider(q.kpiKey), (_, _) {});
      await c.read(stockKpisProvider(q.kpiKey).future);
      for (final other in [
        q.copyWith(pageIndex: 3),
        q.withSort(StockSort.onHandDesc),
        q.withProduct(9),
        q.withView(StockView.dead),
      ]) {
        expect(other.kpiKey, q.kpiKey);
        await c.read(stockKpisProvider(other.kpiKey).future);
      }
      expect(repository.kpisCalls, hasLength(1));

      await c.read(
        stockKpisProvider(q.withAsOf(DateTime(2026, 6, 30)).kpiKey).future,
      );
      expect(repository.kpisCalls, hasLength(2));
    });

    test(
      'one warehouse asks one query, turnover included (mbe-api#387)',
      () async {
        final c = container();
        const q = StockAnalyticsQuery(warehouseId: 3);
        final kpis = await c.read(stockKpisProvider(q.kpiKey).future);
        expect(kpis, repository.kpisResult);
        expect(repository.kpisCalls.single, q.kpiKey);
        final requests = q.kpiRequests(today);
        expect(requests, hasLength(1));
        expect(requests.single.measures, contains(api.MeasureKey.turnover));
      },
    );
  });

  group('stockViewCountsProvider', () {
    test('six counts with the cost privilege', () async {
      repository.countHandler = (_, view) async => view.index * 10;
      final result = await counts(
        container(),
        const StockAnalyticsQuery(warehouseId: 3),
      );
      expect(result.keys, StockView.values);
      expect(result[StockView.slow]!.value, 40);
      expect(repository.countCalls, hasLength(6));
    });

    test('five without it: no Sin costo', () async {
      final result = await counts(
        container(cost: false),
        const StockAnalyticsQuery(warehouseId: 3),
      );
      expect(result.keys, isNot(contains(StockView.uncosted)));
      expect(repository.countCalls, hasLength(5));
    });

    test('one failed count leaves the others', () async {
      repository.countHandler = (_, view) async =>
          view == StockView.dead ? throw const AppError.server() : 5;
      final result = await counts(
        container(),
        const StockAnalyticsQuery(warehouseId: 3),
      );
      expect(result[StockView.dead]!.hasError, isTrue);
      expect(result[StockView.reorder]!.value, 5);
      expect(result[StockView.uncosted]!.value, 5);
    });

    test('keyed on warehouse, day and product only', () {
      const q = StockAnalyticsQuery(warehouseId: 3, productId: 9);
      expect(
        q
            .withView(StockView.slow)
            .withSort(StockSort.lastMovementDesc)
            .countKey,
        q.countKey,
      );
    });
  });
}
