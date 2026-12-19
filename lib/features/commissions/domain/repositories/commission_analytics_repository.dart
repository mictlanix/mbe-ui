import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';

/// Comisiones del mes' analytics over the query route (spec 090
/// contracts/repository.md). Every failure is an `AppError`.
abstract class CommissionAnalyticsRepository {
  /// `POST /analytics/query` with `commission`, `commission_base` and
  /// `commission_lines` grouped by the key's grouping, over the month, with
  /// the salesperson filter when an agent is chosen; no facility, comparison
  /// or top.
  Future<CommissionSummary> summary(CommissionSummaryKey key);

  /// `POST /analytics/query` with `commission` by month and
  /// `commission_status` over the six months ending with the key's month.
  Future<CommissionSeries> series(CommissionSeriesKey key);
}
