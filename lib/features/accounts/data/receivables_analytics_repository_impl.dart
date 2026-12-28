import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_api_client/mbe_api_client.dart' show DateTimeToDate;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/domain/repositories/receivables_analytics_repository.dart';
import 'package:mbe_ui/features/analytics/data/history_missing.dart';

final receivablesAnalyticsRepositoryProvider =
    Provider<ReceivablesAnalyticsRepository>(
      (ref) => ReceivablesAnalyticsRepositoryImpl(ref.watch(dioProvider)),
    );

/// `ReceivablesAnalyticsRepository` backed by the generated `AnalyticsApi`.
class ReceivablesAnalyticsRepositoryImpl
    implements ReceivablesAnalyticsRepository {
  ReceivablesAnalyticsRepositoryImpl(Dio dio)
    : _api = api.AnalyticsApi(dio, appSerializers);

  final api.AnalyticsApi _api;

  @override
  Future<CollectionPerformance> collection(
    CollectionPeriod period,
    DateTime today, {
    int? facilityId,
    int? salesAgentId,
    int? customerId,
  }) async {
    final range = period.range(today);
    final request = api.AnalyticsQueryRequest(
      (b) => b
        ..measures.replace([
          api.MeasureKey.dso,
          api.MeasureKey.cei,
          api.MeasureKey.dueInPeriod,
          api.MeasureKey.dueCollected,
          api.MeasureKey.creditSales,
        ])
        ..start = range.start.toDate()
        ..end = range.end.toDate()
        ..facility = facilityId
        ..comparison = api.AnalyticsQueryRequestComparisonEnum.previousPeriod
        ..filters.replace([
          if (salesAgentId != null)
            api.AnalyticsFilter(
              (f) => f
                ..dimension = api.DimensionKey.salesAgent
                ..values.replace(['$salesAgentId']),
            ),
          if (customerId != null)
            api.AnalyticsFilter(
              (f) => f
                ..dimension = api.DimensionKey.customer
                ..values.replace(['$customerId']),
            ),
        ]),
    );
    try {
      final r = (await _api.queryApiV1AnalyticsQueryPost(
        analyticsQueryRequest: request,
      )).data;
      if (r == null) throw const AppError.server();
      return mapCollectionPerformance(r);
    } on DioException catch (e) {
      final mapped = e.error;
      throw mapped is AppError ? mapped : mapDioException(e);
    }
  }
}

/// The figures from the totals row, the changes against the previous period
/// and the range the server used. Nothing is derived.
CollectionPerformance mapCollectionPerformance(api.AnalyticsQueryResponse r) =>
    CollectionPerformance(
      dso: r.totals.values['dso'],
      dsoChange: r.totals.change?['dso'],
      cei: r.totals.values['cei'],
      ceiChange: r.totals.change?['cei'],
      dueInPeriod: r.totals.values['due_in_period'],
      dueCollected: r.totals.values['due_collected'],
      creditSales: r.totals.values['credit_sales'],
      start: r.definition.start.toDateTime(),
      end: r.definition.end.toDateTime(),
      missingMonthEnds: missingMonthEnds(r.warnings),
    );
