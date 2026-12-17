import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/warehouse_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/stock_analytics_repository_impl.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';

part 'stock_list_controller.g.dart';

/// The warehouse Existencias starts on (FR-002, research R7): the user's
/// point-of-sale warehouse, from the session settings (mbe-api#369), so it
/// needs no Points of Sale read (#336). No facility rule, since stock has no
/// facility scope. `null` when the user has no point of sale.
@riverpod
Future<int?> stockStartingWarehouse(Ref ref) async {
  final state = ref.watch(authProvider).value;
  return state is AuthAuthenticated
      ? state.user.settings?.pointSaleWarehouseId
      : null;
}

/// Existencias's query for the address [query] (spec 087 research R9). With
/// no warehouse in the address it starts on the point-of-sale warehouse; with
/// none of those either, on every warehouse. `null` only while the starting
/// warehouse is being read. Synchronous, so a new address never blanks the
/// screen (and never drops the counts and KPIs it keeps).
@riverpod
StockAnalyticsQuery? stockAnalyticsQuery(Ref ref, ListQuery query) {
  final today = ref.watch(analyticsTodayProvider);
  final named =
      query.facet('almacen') != null || query.facet('warehouse') != null;
  int? start;
  if (!named) {
    final starting = ref.watch(stockStartingWarehouseProvider);
    if (!starting.hasValue && !starting.hasError) return null;
    start = starting.value;
  }
  final result = StockAnalyticsQuery.fromQuery(
    query,
    today,
    startingWarehouse: start,
  );
  final all = result.warehouseId == null && !result.allWarehouses
      ? result.copyWith(allWarehouses: true)
      : result;
  // Sin costo is a cost view: without the privilege its address shows Todo.
  return all.view == StockView.uncosted &&
          !holdsCost(ref.watch(accessControlProvider))
      ? all.copyWith(view: StockView.all)
      : all;
}

/// What the KPIs depend on: the warehouse and the day (data-model.md
/// StockKpis). Pass it to [stockKpisProvider], so a page, sort, product or
/// view change does not ask them again.
extension StockQueryKeys on StockAnalyticsQuery {
  StockAnalyticsQuery get kpiKey => StockAnalyticsQuery(
    warehouseId: warehouseId,
    allWarehouses: allWarehouses,
    asOf: asOf,
  );

  /// What the view counts depend on: the warehouse, the day and the product
  /// (data-model.md StockViewCounts). Pass it to [stockViewCountsProvider].
  StockAnalyticsQuery get countKey => StockAnalyticsQuery(
    warehouseId: warehouseId,
    allWarehouses: allWarehouses,
    asOf: asOf,
    productId: productId,
  );
}

/// The views a user sees: Sin costo only with the cost privilege (37/38/39
/// read, or administrator; research R11).
List<StockView> visibleStockViews({required bool cost}) => [
  for (final v in StockView.values)
    if (v != StockView.uncosted || cost) v,
];

/// One Existencias page (spec 087 FR-007): `POST /analytics/detail`, kind
/// `stock`, 50 rows, with the chosen view's flag (FR-004). Keyed on the
/// whole query, so a page, sort or view change asks for the list alone.
@riverpod
Future<StockPage> stockPage(Ref ref, StockAnalyticsQuery query) => ref
    .watch(stockAnalyticsRepositoryProvider)
    .list(query, ref.watch(analyticsTodayProvider));

/// The KPI row (FR-005), keyed on [StockQueryKeys.kpiKey]. `null`, with no
/// request, without the cost privilege (37/38/39 read, or administrator).
///
/// For one warehouse, Rotación is its branch's: the warehouse's facility
/// comes from the cached warehouse lookup, and without it (no Warehouses read,
/// a failed lookup) turnover is left out.
// simplified: turnover per branch, since the server cannot split it by warehouse; show the warehouse's own when mbe-api#387 adds it.
@riverpod
Future<StockKpis?> stockKpis(Ref ref, StockAnalyticsQuery key) async {
  if (!holdsCost(ref.watch(accessControlProvider))) return null;
  final warehouseId = key.warehouseId;
  final facility = warehouseId == null
      ? null
      : (await ref.watch(
          warehouseByIdProvider(warehouseId).future,
        ))?.facilityId;
  return ref
      .watch(stockAnalyticsRepositoryProvider)
      .kpis(
        key,
        ref.watch(analyticsTodayProvider),
        facilityForTurnover: facility,
      );
}

/// One view's server count (its list's `total`), keyed on
/// [StockQueryKeys.countKey]. Each view fails on its own.
@riverpod
Future<int> stockViewCount(Ref ref, StockAnalyticsQuery key, StockView view) =>
    ref
        .watch(stockAnalyticsRepositoryProvider)
        .count(key, view, ref.watch(analyticsTodayProvider));

/// Every visible view's count (FR-004), keyed on [StockQueryKeys.countKey]:
/// the chips, the KPI row's Sin costo and the total row's "N por pedir" read
/// it. One request per view; Sin costo only with the cost privilege.
@riverpod
Map<StockView, AsyncValue<int>> stockViewCounts(
  Ref ref,
  StockAnalyticsQuery key,
) => {
  for (final v in visibleStockViews(
    cost: holdsCost(ref.watch(accessControlProvider)),
  ))
    v: ref.watch(stockViewCountProvider(key, v)),
};
