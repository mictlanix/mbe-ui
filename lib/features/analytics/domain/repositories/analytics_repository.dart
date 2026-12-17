import 'dart:typed_data';

import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';

/// Analytics reads and exports (spec 085 contracts/repository.md). Every
/// failure is an `AppError`.
abstract class AnalyticsRepository {
  /// One family's dashboard for the resolved [request].
  Future<FamilyDashboard> familyDashboard(
    DashboardRequest request,
    AnalyticsFamily family,
  );

  /// Unit of each measure, by measure key. The server may refuse the
  /// catalog: callers then treat it as empty.
  Future<Map<String, MeasureUnit>> measureUnits();

  Future<DetailPage> detail(DetailQuery query);

  /// Starts an export of the drill-down. The job's title is the alert key
  /// (or the kind) as a stand-in; the caller may replace it with a label.
  Future<ExportJob> createDetailExport(DetailQuery query, ExportFormat format);

  /// The job's title and filename are empty: the caller keeps its own.
  Future<ExportJob> exportStatus(int id);

  Future<Uint8List> downloadExport(int id);
}
