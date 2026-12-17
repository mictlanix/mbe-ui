import 'dart:typed_data';

import 'package:mbe_ui/core/files/file_saver.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/repositories/analytics_repository.dart';

import 'analytics_fixtures.dart';

/// A scriptable [AnalyticsRepository]. Set a `*Result`, or a `*Handler` to
/// throw or branch; every call is recorded.
class FakeAnalyticsRepository implements AnalyticsRepository {
  /// The dashboard each family answers; a family not listed answers its
  /// fixture.
  final dashboards = <AnalyticsFamily, FamilyDashboard>{};

  Map<String, MeasureUnit> unitsResult = const {
    'net_sales': MeasureUnit.money,
    'orders': MeasureUnit.count,
    'margin_pct': MeasureUnit.ratio,
  };
  DetailPage detailResult = detailPageFixture();
  ExportJob exportResult = exportJobFixture();
  Uint8List downloadResult = Uint8List.fromList([1, 2, 3]);

  Future<FamilyDashboard> Function(
    DashboardRequest request,
    AnalyticsFamily family,
  )?
  dashboardHandler;
  Future<Map<String, MeasureUnit>> Function()? unitsHandler;
  Future<DetailPage> Function(DetailQuery query)? detailHandler;
  Future<ExportJob> Function(DetailQuery query, ExportFormat format)?
  createExportHandler;
  Future<ExportJob> Function(int id)? statusHandler;
  Future<Uint8List> Function(int id)? downloadHandler;

  final dashboardCalls =
      <({DashboardRequest request, AnalyticsFamily family})>[];
  int unitsCalls = 0;
  final detailCalls = <DetailQuery>[];
  final createExportCalls = <({DetailQuery query, ExportFormat format})>[];
  final statusCalls = <int>[];
  final downloadCalls = <int>[];

  @override
  Future<FamilyDashboard> familyDashboard(
    DashboardRequest request,
    AnalyticsFamily family,
  ) async {
    dashboardCalls.add((request: request, family: family));
    final handler = dashboardHandler;
    if (handler != null) return handler(request, family);
    return dashboards[family] ?? familyDashboardFixture(family);
  }

  @override
  Future<Map<String, MeasureUnit>> measureUnits() async {
    unitsCalls++;
    final handler = unitsHandler;
    return handler != null ? handler() : unitsResult;
  }

  @override
  Future<DetailPage> detail(DetailQuery query) async {
    detailCalls.add(query);
    final handler = detailHandler;
    return handler != null ? handler(query) : detailResult;
  }

  @override
  Future<ExportJob> createDetailExport(
    DetailQuery query,
    ExportFormat format,
  ) async {
    createExportCalls.add((query: query, format: format));
    final handler = createExportHandler;
    return handler != null ? handler(query, format) : exportResult;
  }

  @override
  Future<ExportJob> exportStatus(int id) async {
    statusCalls.add(id);
    final handler = statusHandler;
    return handler != null ? handler(id) : exportResult;
  }

  @override
  Future<Uint8List> downloadExport(int id) async {
    downloadCalls.add(id);
    final handler = downloadHandler;
    return handler != null ? handler(id) : downloadResult;
  }
}

/// A [FileSaver] that records what it was given and answers [answer]
/// (`false`: the user cancelled the save dialog).
class FakeFileSaver implements FileSaver {
  bool answer = true;
  final saved = <({Uint8List bytes, String filename})>[];

  @override
  Future<bool> save({
    required Uint8List bytes,
    required String filename,
  }) async {
    saved.add((bytes: bytes, filename: filename));
    return answer;
  }
}
