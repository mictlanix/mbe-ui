import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';

/// What running a saved view tells the app (spec 092, research R5): the dates
/// the server resolved for today, and for a report the whole request. The rest
/// of the answer is dropped, because the screen asks again.
///
/// A detail view's run has no dates (mbe-api#400 point 1), so [start] and
/// [end] are null for it.
class ViewRun {
  const ViewRun({
    this.start,
    this.end,
    this.query,
    this.comparison,
    this.facility,
  });

  final DateTime? start;
  final DateTime? end;

  /// A report's request as the server ran it.
  final api.AnalyticsQueryRequest? query;

  /// A Tablero's comparison.
  final DashboardComparison? comparison;

  /// A Tablero's facility.
  final int? facility;
}
