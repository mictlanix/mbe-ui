import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';

/// What running a saved view tells the app (spec 092, research R5): the dates
/// the server resolved for today, and for a report the whole request. The rest
/// of the answer is dropped, because the screen asks again.
class ViewRun {
  const ViewRun({
    this.start,
    this.end,
    this.query,
    this.comparison,
    this.facility,
  });

  /// A Tablero's or a Cliente 360's, worked out without the server (#643).
  factory ViewRun.resolved(SavedView view, DateTime today) {
    final (start, end) = view.period.resolve(today);
    final facility = view.definition['facility'];
    return ViewRun(
      start: start,
      end: end,
      comparison: view.definition['comparison'] == 'same_period_last_year'
          ? DashboardComparison.samePeriodLastYear
          : DashboardComparison.previousPeriod,
      facility: facility is int ? facility : null,
    );
  }

  final DateTime? start;
  final DateTime? end;

  /// A report's request as the server ran it.
  final api.AnalyticsQueryRequest? query;

  /// A Tablero's comparison.
  final DashboardComparison? comparison;

  /// A Tablero's facility.
  final int? facility;
}
