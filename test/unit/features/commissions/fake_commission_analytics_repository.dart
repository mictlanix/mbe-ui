import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';
import 'package:mbe_ui/features/commissions/domain/repositories/commission_analytics_repository.dart';

import 'commission_analytics_fixtures.dart';

/// A scriptable [CommissionAnalyticsRepository]: answers the fixture for the
/// key's grouping, or whatever [summaryHandler] / [seriesHandler] return or
/// throw. Every key asked is recorded.
class FakeCommissionAnalyticsRepository
    implements CommissionAnalyticsRepository {
  CommissionSummary? summaryResult;
  CommissionSeries seriesResult = aSeries();

  Future<CommissionSummary> Function(CommissionSummaryKey key)? summaryHandler;
  Future<CommissionSeries> Function(CommissionSeriesKey key)? seriesHandler;

  final summaryCalls = <CommissionSummaryKey>[];
  final seriesCalls = <CommissionSeriesKey>[];

  @override
  Future<CommissionSummary> summary(CommissionSummaryKey key) async {
    summaryCalls.add(key);
    final h = summaryHandler;
    if (h != null) return h(key);
    return summaryResult ??
        switch (key.groupBy) {
          CommissionGroupBy.agent => aSummaryByAgent(),
          CommissionGroupBy.label => aSummaryByLabel(),
          CommissionGroupBy.participation => aSummaryByParticipation(),
        };
  }

  @override
  Future<CommissionSeries> series(CommissionSeriesKey key) async {
    seriesCalls.add(key);
    final h = seriesHandler;
    if (h != null) return h(key);
    return seriesResult;
  }
}
