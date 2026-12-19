import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_api_client/mbe_api_client.dart' show DateTimeToDate;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';
import 'package:mbe_ui/features/sales/domain/repositories/payments_summary_repository.dart';

final paymentsSummaryRepositoryProvider = Provider<PaymentsSummaryRepository>(
  (ref) => PaymentsSummaryRepositoryImpl(ref.watch(dioProvider)),
);

/// `PaymentsSummaryRepository` backed by the generated `AnalyticsApi`.
class PaymentsSummaryRepositoryImpl implements PaymentsSummaryRepository {
  PaymentsSummaryRepositoryImpl(Dio dio)
    : _api = api.AnalyticsApi(dio, appSerializers);

  final api.AnalyticsApi _api;

  @override
  Future<PaymentsSummary> summary(PaymentsSummaryKey key) async {
    try {
      final r = (await _api.queryApiV1AnalyticsQueryPost(
        analyticsQueryRequest: paymentsSummaryRequest(key),
      )).data;
      if (r == null) throw const AppError.server();
      return mapPaymentsSummary(r, key);
    } on DioException catch (e) {
      final mapped = e.error;
      throw mapped is AppError ? mapped : mapDioException(e);
    }
  }
}

/// The query for [key] (spec 089 research R2). No `comparison`: the server
/// refuses `none`, and leaving it out asks for none.
api.AnalyticsQueryRequest paymentsSummaryRequest(PaymentsSummaryKey key) {
  api.AnalyticsFilter filter(api.DimensionKey dimension, int value) =>
      api.AnalyticsFilter(
        (f) => f
          ..dimension = dimension
          ..values.replace(['$value']),
      );
  return api.AnalyticsQueryRequest(
    (b) => b
      ..measures.replace([
        api.MeasureKey.payments,
        api.MeasureKey.collected,
        api.MeasureKey.refundsPaidOut,
      ])
      ..dimensions.replace([
        key.by == SummaryBy.facility
            ? api.DimensionKey.facility
            : api.DimensionKey.paymentMethod,
      ])
      ..start = key.start.toDate()
      ..end = key.end.toDate()
      ..facility = key.facilityId
      ..filters.replace([
        if (key.customerId case final id?)
          filter(api.DimensionKey.customer, id),
        if (key.methodCode case final code?)
          filter(api.DimensionKey.paymentMethod, code),
        if (key.cashSessionId case final id?)
          filter(api.DimensionKey.cashSession, id),
      ]),
  );
}

/// The server's totals, rows (in its order) and Otros, untouched. The
/// answer is limited to one branch when [key] asked for every branch and
/// the server's echo of the query names a facility (spec 089 T002).
PaymentsSummary mapPaymentsSummary(
  api.AnalyticsQueryResponse r,
  PaymentsSummaryKey key,
) {
  SummaryRow row(api.AnalyticsRow x) => SummaryRow(
    value: x.keys.isEmpty ? '' : x.keys.first.value ?? '',
    label: x.keys.isEmpty ? null : x.keys.first.label,
    payments: int.tryParse(x.values['payments'] ?? ''),
    collected: x.values['collected'],
  );
  return PaymentsSummary(
    payments: int.tryParse(r.totals.values['payments'] ?? ''),
    collected: r.totals.values['collected'],
    refundsPaidOut: r.totals.values['refunds_paid_out'],
    rows: [for (final x in r.rows) row(x)],
    others: r.others == null ? null : row(r.others!),
    branchOnly: key.facilityId == null && r.definition.facility != null,
  );
}
