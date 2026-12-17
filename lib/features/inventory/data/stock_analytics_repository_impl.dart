import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/inventory/data/stock_analytics_mapper.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';
import 'package:mbe_ui/features/inventory/domain/repositories/stock_analytics_repository.dart';

final stockAnalyticsRepositoryProvider = Provider<StockAnalyticsRepository>(
  (ref) => StockAnalyticsRepositoryImpl(ref.watch(dioProvider)),
);

/// `StockAnalyticsRepository` backed by the generated `AnalyticsApi`
/// (spec 087 contracts/repository.md).
class StockAnalyticsRepositoryImpl implements StockAnalyticsRepository {
  StockAnalyticsRepositoryImpl(Dio dio)
    : _api = api.AnalyticsApi(dio, appSerializers);

  final api.AnalyticsApi _api;

  Future<api.AnalyticsDetailResponse> _detail(
    api.AnalyticsDetailRequest request,
  ) async {
    try {
      final result = (await _api.readDetailApiV1AnalyticsDetailPost(
        analyticsDetailRequest: request,
      )).data;
      if (result == null) throw const AppError.server();
      return result;
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<StockPage> list(StockAnalyticsQuery query, DateTime today) async =>
      mapStockPage(
        await _detail(query.toDetailRequest(today)),
        pageIndex: query.pageIndex,
      );

  @override
  Future<int> count(
    StockAnalyticsQuery query,
    StockView view,
    DateTime today,
  ) async => (await _detail(query.countRequest(view, today))).total;

  @override
  Future<StockKpis> kpis(
    StockAnalyticsQuery query,
    DateTime today, {
    required int? facilityForTurnover,
  }) async {
    try {
      final responses = await Future.wait([
        for (final request in query.kpiRequests(
          today,
          facilityId: facilityForTurnover,
        ))
          _api
              .queryApiV1AnalyticsQueryPost(analyticsQueryRequest: request)
              .then((r) => r.data ?? (throw const AppError.server())),
      ]);
      return mapStockKpis(responses);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }
}

AppError _toAppError(DioException error) {
  final mapped = error.error;
  return mapped is AppError ? mapped : mapDioException(error);
}
