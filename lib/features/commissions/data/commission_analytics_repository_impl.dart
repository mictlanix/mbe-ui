import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_api_client/mbe_api_client.dart' show DateTimeToDate;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';
import 'package:mbe_ui/features/commissions/domain/repositories/commission_analytics_repository.dart';

final commissionAnalyticsRepositoryProvider =
    Provider<CommissionAnalyticsRepository>(
      (ref) => CommissionAnalyticsRepositoryImpl(ref.watch(dioProvider)),
    );

/// `CommissionAnalyticsRepository` backed by the generated `AnalyticsApi`.
class CommissionAnalyticsRepositoryImpl
    implements CommissionAnalyticsRepository {
  CommissionAnalyticsRepositoryImpl(Dio dio)
    : _api = api.AnalyticsApi(dio, appSerializers);

  final api.AnalyticsApi _api;

  Future<api.AnalyticsQueryResponse> _query(
    api.AnalyticsQueryRequest request,
  ) async {
    try {
      final r = (await _api.queryApiV1AnalyticsQueryPost(
        analyticsQueryRequest: request,
      )).data;
      if (r == null) throw const AppError.server();
      return r;
    } on DioException catch (e) {
      final mapped = e.error;
      throw mapped is AppError ? mapped : mapDioException(e);
    }
  }

  @override
  Future<CommissionSummary> summary(CommissionSummaryKey key) async =>
      mapCommissionSummary(await _query(commissionSummaryRequest(key)));

  @override
  Future<CommissionSeries> series(CommissionSeriesKey key) async =>
      mapCommissionSeries(await _query(commissionSeriesRequest(key)), key);
}

api.AnalyticsFilter _agentFilter(int agentId) => api.AnalyticsFilter(
  (f) => f
    ..dimension = api.DimensionKey.salesperson
    ..values.replace(['$agentId']),
);

/// The query for [key] (spec 090 research R4). No `facility`, no
/// `comparison` and no `top`: the server scopes by the user.
api.AnalyticsQueryRequest commissionSummaryRequest(CommissionSummaryKey key) {
  final first = DateTime(key.month.year, key.month.month);
  final last = DateTime(key.month.year, key.month.month + 1, 0);
  return api.AnalyticsQueryRequest(
    (b) => b
      ..measures.replace([
        api.MeasureKey.commission,
        api.MeasureKey.commissionBase,
        api.MeasureKey.commissionLines,
      ])
      ..dimensions.replace([
        switch (key.groupBy) {
          CommissionGroupBy.agent => api.DimensionKey.salesperson,
          CommissionGroupBy.label => api.DimensionKey.label,
          CommissionGroupBy.participation =>
            api.DimensionKey.commissionParticipation,
        },
      ])
      ..start = first.toDate()
      ..end = last.toDate()
      ..filters.replace([if (key.agentId case final id?) _agentFilter(id)]),
  );
}

/// The six-month series query (research R7).
api.AnalyticsQueryRequest commissionSeriesRequest(CommissionSeriesKey key) =>
    api.AnalyticsQueryRequest(
      (b) => b
        ..measures.replace([api.MeasureKey.commission])
        ..dimensions.replace([
          api.DimensionKey.date,
          api.DimensionKey.commissionStatus,
        ])
        ..grain = api.Grain.month
        ..start = key.start.toDate()
        ..end = key.end.toDate()
        ..filters.replace([if (key.agentId case final id?) _agentFilter(id)]),
    );

/// A count the server sends as a string (`"941"`).
int? _count(String? value) => int.tryParse(value ?? '');

/// The server's totals and rows, in its order and untouched. A value of
/// `null` stays null: an empty cell, never zero.
CommissionSummary mapCommissionSummary(api.AnalyticsQueryResponse r) {
  CommissionGroupRow row(api.AnalyticsRow x) => CommissionGroupRow(
    value: x.keys.isEmpty ? null : x.keys.first.value,
    label: x.keys.isEmpty ? null : x.keys.first.label,
    commission: x.values['commission'],
    base: x.values['commission_base'],
    lines: _count(x.values['commission_lines']),
    drill: [
      for (final f in x.drill)
        for (final v in f.values) (dimension: wireOf(f.dimension), value: v),
    ],
  );
  return CommissionSummary(
    commission: r.totals.values['commission'],
    base: r.totals.values['commission_base'],
    lines: _count(r.totals.values['commission_lines']),
    rows: [for (final x in r.rows) row(x)],
    // No facility was asked: a facility in the echo is the server's scope.
    branchOnly: r.definition.facility != null,
  );
}

/// Places each row in its month's slot by its `date` value; a month with no
/// row stays null. The row's status is `provisional` until the month closes.
CommissionSeries mapCommissionSeries(
  api.AnalyticsQueryResponse r,
  CommissionSeriesKey key,
) {
  final months = key.months;
  final slots = List<CommissionSeriesPoint?>.filled(months.length, null);
  for (final x in r.rows) {
    String? date;
    String? status;
    for (final k in x.keys) {
      if (k.dimension == api.DimensionKey.date) date = k.value;
      if (k.dimension == api.DimensionKey.commissionStatus) status = k.value;
    }
    final at = DateTime.tryParse(date ?? '');
    final commission = x.values['commission'];
    if (at == null || commission == null) continue;
    final month = CommissionMonth(year: at.year, month: at.month);
    final i = months.indexOf(month);
    if (i < 0) continue;
    slots[i] = CommissionSeriesPoint(
      month: month,
      commission: commission,
      provisional: status != 'closed',
    );
  }
  return CommissionSeries(months: months, slots: slots);
}
