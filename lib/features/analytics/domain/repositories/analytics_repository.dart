import 'dart:typed_data';

import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';

/// Analytics reads and exports (spec 085 contracts/repository.md). Every
/// failure is an `AppError`.
abstract class AnalyticsRepository {
  /// One family's dashboard for the resolved [request].
  Future<FamilyDashboard> familyDashboard(
    DashboardRequest request,
    AnalyticsFamily family,
  );

  /// The measures and dimensions the user may choose (086 research R4). The
  /// server may refuse it (`auth.forbidden`).
  Future<ExploreCatalog> catalog();

  /// Unit of each measure, by measure key, read from [catalog]. The server
  /// may refuse the catalog: callers then treat it as empty.
  Future<Map<String, MeasureUnit>> measureUnits();

  /// One Explorar query (086 contracts/repository.md). It is cancelled when
  /// [cancelled] completes, and then throws an error nobody should show.
  Future<ExploreResult> query(
    api.AnalyticsQueryRequest request, {
    Future<void>? cancelled,
  });

  Future<DetailPage> detail(DetailQuery query);

  /// Cliente 360 (spec 088): `GET /analytics/customers/{id}`. An unknown
  /// customer is `resource.not_found`; the sections the user may not see
  /// come back null.
  Future<Customer360> customer(Customer360Query query);

  /// Starts an export of [source]. The job's title is a stand-in (a
  /// drill-down's alert key or kind, or `explore`); the caller may replace
  /// it with a label.
  Future<ExportJob> createExport(ExportSource source, ExportFormat format);

  /// The job's title and filename are empty: the caller keeps its own.
  Future<ExportJob> exportStatus(int id);

  Future<Uint8List> downloadExport(int id);
}
