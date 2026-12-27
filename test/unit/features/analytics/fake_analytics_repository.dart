import 'dart:async';
import 'dart:typed_data';

import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/files/file_saver.dart';
import 'package:mbe_ui/features/analytics/data/analytics_mapper.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/repositories/analytics_repository.dart';

import 'analytics_fixtures.dart';
import 'customer360_fixtures.dart';

/// A scriptable [AnalyticsRepository]. Set a `*Result`, or a `*Handler` to
/// throw or branch; every call is recorded.
class FakeAnalyticsRepository implements AnalyticsRepository {
  /// The dashboard each family answers; a family not listed answers its
  /// fixture.
  final dashboards = <AnalyticsFamily, FamilyDashboard>{};

  ExploreCatalog catalogResult = catalogFixture();
  ExploreResult queryResult = exploreResultFixture();
  DetailPage detailResult = detailPageFixture();

  /// What a `receivables` drill-down answers (spec 088) when no handler is
  /// set.
  DetailPage receivablesDetailResult = receivablesDetailPageFixture();

  /// What a `payments` drill-down answers (spec 089) when no handler is set.
  DetailPage paymentsDetailResult = paymentsDetailPageFixture();
  Customer360 customerResult = aCustomer360();
  ExportJob exportResult = exportJobFixture();
  Uint8List downloadResult = Uint8List.fromList([1, 2, 3]);

  Future<FamilyDashboard> Function(
    DashboardRequest request,
    AnalyticsFamily family,
  )?
  dashboardHandler;
  Future<ExploreCatalog> Function()? catalogHandler;
  Future<ExploreResult> Function(api.AnalyticsQueryRequest request)?
  queryHandler;
  Future<DetailPage> Function(DetailQuery query)? detailHandler;
  Future<Customer360> Function(Customer360Query query)? customerHandler;
  Future<ExportJob> Function(ExportSource source, ExportFormat format)?
  createExportHandler;
  Future<ExportJob> Function(int id)? statusHandler;
  Future<Uint8List> Function(int id)? downloadHandler;

  final dashboardCalls =
      <({DashboardRequest request, AnalyticsFamily family})>[];
  int catalogCalls = 0;
  final queryCalls = <api.AnalyticsQueryRequest>[];

  /// The queries whose caller stopped wanting the answer, answered or not.
  final cancelledQueries = <api.AnalyticsQueryRequest>[];
  final detailCalls = <DetailQuery>[];
  final customerCalls = <Customer360Query>[];
  final createExportCalls = <({ExportSource source, ExportFormat format})>[];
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
  Future<ExploreCatalog> catalog() async {
    catalogCalls++;
    final handler = catalogHandler;
    return handler != null ? handler() : catalogResult;
  }

  /// Reads through [catalog], as the real repository does.
  @override
  Future<Map<String, MeasureUnit>> measureUnits() async =>
      catalogUnits(await catalog());

  @override
  Future<ExploreResult> query(
    api.AnalyticsQueryRequest request, {
    Future<void>? cancelled,
  }) async {
    queryCalls.add(request);
    unawaited(cancelled?.then((_) => cancelledQueries.add(request)));
    final handler = queryHandler;
    return handler != null ? handler(request) : queryResult;
  }

  @override
  Future<DetailPage> detail(DetailQuery query) async {
    detailCalls.add(query);
    final handler = detailHandler;
    if (handler != null) return handler(query);
    return switch (query.kind) {
      api.DetailKind.receivables => receivablesDetailResult,
      api.DetailKind.payments => paymentsDetailResult,
      _ => detailResult,
    };
  }

  @override
  Future<Customer360> customer(Customer360Query query) async {
    customerCalls.add(query);
    final handler = customerHandler;
    return handler != null ? handler(query) : customerResult;
  }

  @override
  Future<ExportJob> createExport(
    ExportSource source,
    ExportFormat format,
  ) async {
    createExportCalls.add((source: source, format: format));
    final handler = createExportHandler;
    return handler != null ? handler(source, format) : exportResult;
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
