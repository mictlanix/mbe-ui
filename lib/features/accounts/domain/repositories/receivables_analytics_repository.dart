import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';

/// Cuentas por cobrar's collection figures over the analytics query route
/// (spec 088 contracts/repository.md). Every failure is an `AppError`.
abstract class ReceivablesAnalyticsRepository {
  /// `POST /analytics/query` with `dso`, `cei`, `due_in_period`,
  /// `due_collected` and `credit_sales`, no dimensions and the previous
  /// period as the comparison, over [period]'s range for [today]. The branch,
  /// the sales agent and the customer narrow it when given.
  Future<CollectionPerformance> collection(
    CollectionPeriod period,
    DateTime today, {
    int? facilityId,
    int? salesAgentId,
    int? customerId,
  });
}
