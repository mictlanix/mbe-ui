//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mbe_api_client/src/model/analytics_dashboard_request.dart';
import 'package:mbe_api_client/src/model/analytics_query_response.dart';
import 'package:mbe_api_client/src/model/analytics_kpi.dart';
import 'package:mbe_api_client/src/model/warning_part.dart';
import 'package:mbe_api_client/src/model/analytics_series.dart';
import 'package:mbe_api_client/src/model/date.dart';
import 'package:mbe_api_client/src/model/analytics_customer_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:mbe_api_client/src/model/analytics_detail_item.dart';
import 'package:mbe_api_client/src/model/analytics_alert.dart';
import 'package:mbe_api_client/src/model/analytics_detail_response.dart';
import 'package:mbe_api_client/src/model/analytics_dashboard_response.dart';
import 'package:mbe_api_client/src/model/analytics_row.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'response_run_view_api_v1_analytics_views_analytics_view_id_run_post.g.dart';

/// ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost
///
/// Properties:
/// * [asOf] - Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
/// * [definition]
/// * [rows]
/// * [others]
/// * [totals]
/// * [comparisonStart]
/// * [comparisonEnd]
/// * [overlapping] - True when one document can count in several rows (grouped by label, or orders by a line dimension), so rows can add up to more than the totals.
/// * [warnings] - The receivable section's: `analytics.history_missing` when its month-end was never written; credit_utilization and owed_company are then null (#414).
/// * [kpis]
/// * [series]
/// * [alerts]
/// * [items]
/// * [total]
/// * [sums] - amount, quantity, discount, and cost and margin for holders of the cost privilege, over every page: they equal the aggregate. Orders, lines and refunds add, for holders, amount_with_cost (the amount of the lines that have a cost) and cost_coverage (amount_with_cost ÷ amount, null when amount is 0) (#413). Receivables: amount is null with `analytics.history_missing` (#435).
/// * [start]
/// * [end]
/// * [customer]
/// * [customerName]
/// * [sales] - Net sales, refunds, collected (payments family), and margin, margin % and cost coverage (cost) for the period, with the previous period; cost coverage is the share of net sales the margin covers, null without net sales. Null without the sales family.
/// * [receivable] - Receivable, current and overdue at end, by aging bucket: now when end is today or later, else the stored month-end on or before end, which the definition shows. Null without the receivables family or when end is before 2025-01-31.
/// * [topProducts] - The ten products with the most net sales in the period, with their units. Null without the sales family.
/// * [lastPurchase] - Local wall-clock time in America/Mexico_City, with no UTC offset. A value sent with an offset is converted to America/Mexico_City; a value without one is taken as already local.
/// * [ordersPerMonth] - Orders in the 12 months up to end ÷ 12, two decimals. Sales family.
/// * [daysBetweenOrders] - The days of the same 12 months ÷ its orders, two decimals; null with fewer than 2 orders. Sales family.
/// * [creditLimit] - Spec 033's: the customer's one limit, company-wide, not per facility. Receivables family.
/// * [creditUtilization] - Spec 033's: owed_company ÷ the limit, company-wide whatever the facility scope; null without a limit. At the receivable section's moment. Receivables family.
/// * [owedCompany] - Spec 033's: what the customer owes across every facility at the receivable section's moment, the balance credit_utilization reads. A facility-scoped receivable can be less. Receivables family.
@BuiltValue()
abstract class ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost
    implements
        Built<
          ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost,
          ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPostBuilder
        > {
  /// Any Of [AnalyticsCustomerResponse], [AnalyticsDashboardResponse], [AnalyticsDetailResponse], [AnalyticsQueryResponse]
  AnyOf get anyOf;

  ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost._();

  factory ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost([
    void updates(
      ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPostBuilder b,
    ),
  ]) = _$ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
    ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPostBuilder b,
  ) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost>
  get serializer =>
      _$ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPostSerializer();
}

class _$ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPostSerializer
    implements
        PrimitiveSerializer<
          ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost
        > {
  @override
  final Iterable<Type> types = const [
    ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost,
    _$ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost,
  ];

  @override
  final String wireName =
      r'ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(
      anyOf,
      specifiedType: FullType(
        AnyOf,
        anyOf.types.map((type) => FullType(type)).toList(),
      ),
    )!;
  }

  @override
  ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPost deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result =
        ResponseRunViewApiV1AnalyticsViewsAnalyticsViewIdRunPostBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [
      FullType(AnalyticsQueryResponse),
      FullType(AnalyticsDashboardResponse),
      FullType(AnalyticsDetailResponse),
      FullType(AnalyticsCustomerResponse),
    ]);
    anyOfDataSrc = serialized;
    result.anyOf =
        serializers.deserialize(anyOfDataSrc, specifiedType: targetType)
            as AnyOf;
    return result.build();
  }
}
