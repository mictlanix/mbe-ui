import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';

/// Existencias over the analytics routes (spec 087 contracts/repository.md).
/// Every method throws `AppError` on failure; the server's coded refusals
/// (`analytics.before_history` with its `earliest`, `facility.other_facility`,
/// `auth.forbidden`) arrive as the error's problem.
abstract class StockAnalyticsRepository {
  /// `POST /analytics/detail`, kind `stock`: the page [query] names.
  Future<StockPage> list(StockAnalyticsQuery query, DateTime today);

  /// The total of [view] for [query]'s warehouse, day and product: the same
  /// request with that view's flag and one row.
  Future<int> count(StockAnalyticsQuery query, StockView view, DateTime today);

  /// `POST /analytics/query`: once for every warehouse, twice for one (stock
  /// measures by warehouse, turnover by [facilityForTurnover], its branch;
  /// no turnover when that is null).
  Future<StockKpis> kpis(
    StockAnalyticsQuery query,
    DateTime today, {
    required int? facilityForTurnover,
  });
}
