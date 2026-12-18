import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';

/// The open credit orders behind a receivables figure at [asOf] (spec 088
/// research R3): the `receivables` drill-down with `from` = `to` = [asOf].
///
/// - [range] narrows to one aging range (`aging_bucket`); Al corriente is
///   [AgingBucket.current].
/// - [overdue] sets the `overdue` flag, for Vencido. Give a range or the
///   flag, not both; neither is the whole balance.
/// - [customerId], [facilityId] and [salesAgentId] (`sales_agent`) narrow
///   it further.
///
/// Cuentas por cobrar's cells and tiles and Cliente 360's aging rows build
/// their link here, so accounts imports analytics and never the reverse.
/// Callers check `canOpenDetail(access, api.DetailKind.receivables)`
/// (SalesOrders 7 and Accounts receivable 18 or 46) first.
DetailQuery receivablesDetailQuery({
  required DateTime asOf,
  int? customerId,
  AgingBucket? range,
  bool overdue = false,
  int? facilityId,
  int? salesAgentId,
}) {
  assert(range == null || !overdue, 'a range or the overdue flag, not both');
  final day = DateTime(asOf.year, asOf.month, asOf.day);
  return DetailQuery(
    kind: api.DetailKind.receivables,
    flag: overdue ? api.DetailFlag.overdue : null,
    start: day,
    end: day,
    facilityId: facilityId,
    filters: [
      if (customerId != null)
        (dimension: api.DimensionKey.customer, value: '$customerId'),
      if (salesAgentId != null)
        (dimension: api.DimensionKey.salesAgent, value: '$salesAgentId'),
      if (range != null)
        (dimension: api.DimensionKey.agingBucket, value: range.wire),
    ],
  );
}

/// [receivablesDetailQuery]'s address under `analyticsDetailPath`, to
/// `push`.
String receivablesDetailLocation({
  required DateTime asOf,
  int? customerId,
  AgingBucket? range,
  bool overdue = false,
  int? facilityId,
  int? salesAgentId,
}) => receivablesDetailQuery(
  asOf: asOf,
  customerId: customerId,
  range: range,
  overdue: overdue,
  facilityId: facilityId,
  salesAgentId: salesAgentId,
).toUri(analyticsDetailPath).toString();
