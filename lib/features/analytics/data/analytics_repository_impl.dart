import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:built_collection/built_collection.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/analytics/data/analytics_mapper.dart';
import 'package:mbe_ui/features/analytics/data/customer360_mapper.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/repositories/analytics_repository.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => AnalyticsRepositoryImpl(ref.watch(dioProvider)),
);

/// `AnalyticsRepository` backed by the generated `AnalyticsApi`. It never
/// sends `If-None-Match` (research R4).
class AnalyticsRepositoryImpl implements AnalyticsRepository {
  AnalyticsRepositoryImpl(Dio dio)
    : _api = api.AnalyticsApi(dio, appSerializers);

  final api.AnalyticsApi _api;

  @override
  Future<FamilyDashboard> familyDashboard(
    DashboardRequest request,
    AnalyticsFamily family,
  ) => _guard(() async {
    final result = (await _api.readDashboardApiV1AnalyticsDashboardGet(
      start: api.Date(
        request.start.year,
        request.start.month,
        request.start.day,
      ),
      end: api.Date(request.end.year, request.end.month, request.end.day),
      facility: request.facilityId,
      comparison: switch (request.comparison) {
        DashboardComparison.previousPeriod => api.Comparison.previousPeriod,
        DashboardComparison.samePeriodLastYear =>
          api.Comparison.samePeriodLastYear,
      },
      families: BuiltList<api.Family>([family.apiFamily]),
    )).data;
    if (result == null) throw const AppError.server();
    return mapFamilyDashboard(family, result);
  });

  @override
  Future<ExploreCatalog> catalog() => _guard(() async {
    final result = (await _api.readCatalogApiV1AnalyticsCatalogGet()).data;
    if (result == null) throw const AppError.server();
    return mapExploreCatalog(result);
  });

  @override
  Future<Map<String, MeasureUnit>> measureUnits() async =>
      catalogUnits(await catalog());

  @override
  Future<ExploreResult> query(
    api.AnalyticsQueryRequest request, {
    Future<void>? cancelled,
  }) => _guard(() async {
    final token = CancelToken();
    unawaited(cancelled?.then((_) => token.cancel()));
    final result = (await _api.queryApiV1AnalyticsQueryPost(
      analyticsQueryRequest: request,
      cancelToken: token,
    )).data;
    if (result == null) throw const AppError.server();
    return mapExploreResult(result);
  });

  @override
  Future<DetailPage> detail(DetailQuery query) => _guard(() async {
    final result = (await _api.readDetailApiV1AnalyticsDetailPost(
      analyticsDetailRequest: query.toRequest(),
    )).data;
    if (result == null) throw const AppError.server();
    return mapDetailPage(result, pageIndex: query.pageIndex);
  });

  @override
  Future<Customer360> customer(Customer360Query query) => _guard(() async {
    final request = query.toRequest();
    final result = (await _api.readCustomerApiV1AnalyticsCustomersCustomerIdGet(
      customerId: request.customer,
      start: request.start,
      end: request.end,
      facility: request.facility,
    )).data;
    if (result == null) throw const AppError.server();
    return mapCustomer360(result);
  });

  @override
  Future<ExportJob> createExport(ExportSource source, ExportFormat format) =>
      _guard(() async {
        final result = (await _api.createExportApiV1AnalyticsExportsPost(
          analyticsExportRequest: source.toRequest(format),
        )).data;
        if (result == null) throw const AppError.server();
        final title = switch (source) {
          DetailExportSource(:final query) =>
            query.alertKey ?? wireOf(query.kind),
          QueryExportSource() => 'explore',
          KardexExportSource() => 'kardex',
          CustomerExportSource() => 'customer-360',
        };
        return mapExportJob(
          result,
          title: title,
          filename: source.fileName(
            title: title,
            format: format,
            today: DateTime.now(),
          ),
        );
      });

  @override
  Future<ExportJob> exportStatus(int id) => _guard(() async {
    final result =
        (await _api.readExportApiV1AnalyticsExportsAnalyticsExportIdGet(
          analyticsExportId: id,
        )).data;
    if (result == null) throw const AppError.server();
    return mapExportJob(result);
  });

  @override
  Future<Uint8List> downloadExport(int id) => _guard(() async {
    final result =
        (await _api.downloadExportApiV1AnalyticsExportsAnalyticsExportIdFileGet(
          analyticsExportId: id,
        )).data;
    if (result == null) throw const AppError.server();
    return result;
  });
}

Future<T> _guard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    throw _toAppError(e);
  }
}

AppError _toAppError(DioException error) {
  final mapped = error.error;
  return mapped is AppError ? mapped : mapDioException(error);
}
