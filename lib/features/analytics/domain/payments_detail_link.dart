import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';

/// The payments behind a Pagos figure (spec 089 research R4): the `payments`
/// drill-down over [start]–[end], narrowed by the summary's branch,
/// customer, payment method and cash session.
///
/// - [flag]: `collected` behind Pagos, Cobrado and a breakdown tile;
///   `paid_out` behind Reembolsos pagados.
/// - [row]: a breakdown tile's dimension and value. A payment method row
///   narrows by `payment_method`; a branch row becomes the facility.
///
/// Null for a row with the server's "none" value (`""`): there is nothing
/// to list by it.
///
/// It takes plain values, never sales' summary types: sales builds its links
/// here, and analytics never imports sales (plan, Constitution Check I).
/// Callers check `canOpenDetail(access, api.DetailKind.payments)` first.
DetailQuery? paymentsDetailQuery({
  required DateTime start,
  required DateTime end,
  int? facilityId,
  int? customerId,
  int? methodCode,
  int? cashSessionId,
  required api.DetailFlag flag,
  ({api.DimensionKey dimension, String value})? row,
}) {
  if (row != null && row.value.isEmpty) return null;
  final byFacility = row?.dimension == api.DimensionKey.facility;
  final byMethod = row?.dimension == api.DimensionKey.paymentMethod;
  return DetailQuery(
    kind: api.DetailKind.payments,
    flag: flag,
    start: start,
    end: end,
    facilityId: byFacility ? int.tryParse(row!.value) : facilityId,
    filters: _filters(
      customerId: customerId,
      methodCode: byMethod ? int.tryParse(row!.value) : methodCode,
      cashSessionId: cashSessionId,
    ),
  );
}

/// [paymentsDetailQuery]'s address under `analyticsDetailPath`, to `push`;
/// null when the query is.
String? paymentsDetailLocation({
  required DateTime start,
  required DateTime end,
  int? facilityId,
  int? customerId,
  int? methodCode,
  int? cashSessionId,
  required api.DetailFlag flag,
  ({api.DimensionKey dimension, String value})? row,
}) => paymentsDetailQuery(
  start: start,
  end: end,
  facilityId: facilityId,
  customerId: customerId,
  methodCode: methodCode,
  cashSessionId: cashSessionId,
  flag: flag,
  row: row,
)?.toUri(analyticsDetailPath).toString();

/// What Pagos' Exportar… exports (spec 089 research R5): the `payments`
/// detail **with no flag**, so every payment class the list shows, over the
/// same period, branch and filters.
DetailExportSource paymentsExportSource({
  required DateTime start,
  required DateTime end,
  int? facilityId,
  int? customerId,
  int? methodCode,
  int? cashSessionId,
}) => DetailExportSource(
  DetailQuery(
    kind: api.DetailKind.payments,
    start: start,
    end: end,
    facilityId: facilityId,
    filters: _filters(
      customerId: customerId,
      methodCode: methodCode,
      cashSessionId: cashSessionId,
    ),
  ),
);

List<({api.DimensionKey dimension, String value})> _filters({
  int? customerId,
  int? methodCode,
  int? cashSessionId,
}) => [
  if (customerId != null)
    (dimension: api.DimensionKey.customer, value: '$customerId'),
  if (methodCode != null)
    (dimension: api.DimensionKey.paymentMethod, value: '$methodCode'),
  if (cashSessionId != null)
    (dimension: api.DimensionKey.cashSession, value: '$cashSessionId'),
];
