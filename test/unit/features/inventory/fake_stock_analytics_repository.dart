import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';
import 'package:mbe_ui/features/inventory/domain/repositories/stock_analytics_repository.dart';

import 'stock_fixtures.dart';

/// A scriptable [StockAnalyticsRepository]. Set a `*Result`, or a `*Handler`
/// to throw or branch; every call is recorded.
class FakeStockAnalyticsRepository implements StockAnalyticsRepository {
  StockPage listResult = aStockAnalyticsPage();
  int countResult = 0;
  StockKpis kpisResult = const StockKpis(
    stockValue: '6159998.60',
    costCoverage: '0.9589',
    onHand: '159110.4251',
    suggestedQuantity: '1044.1604',
    turnover: '2.1332',
  );

  Future<StockPage> Function(StockAnalyticsQuery query)? listHandler;
  Future<int> Function(StockAnalyticsQuery query, StockView view)? countHandler;
  Future<StockKpis> Function(StockAnalyticsQuery query, int? facility)?
  kpisHandler;

  final listCalls = <StockAnalyticsQuery>[];
  final countCalls = <({StockAnalyticsQuery query, StockView view})>[];
  final kpisCalls = <({StockAnalyticsQuery query, int? facility})>[];

  @override
  Future<StockPage> list(StockAnalyticsQuery query, DateTime today) async {
    listCalls.add(query);
    final handler = listHandler;
    return handler != null ? handler(query) : listResult;
  }

  @override
  Future<int> count(
    StockAnalyticsQuery query,
    StockView view,
    DateTime today,
  ) async {
    countCalls.add((query: query, view: view));
    final handler = countHandler;
    return handler != null ? handler(query, view) : countResult;
  }

  @override
  Future<StockKpis> kpis(
    StockAnalyticsQuery query,
    DateTime today, {
    required int? facilityForTurnover,
  }) async {
    kpisCalls.add((query: query, facility: facilityForTurnover));
    final handler = kpisHandler;
    return handler != null ? handler(query, facilityForTurnover) : kpisResult;
  }
}
