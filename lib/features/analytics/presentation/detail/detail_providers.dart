import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';

part 'detail_providers.g.dart';

/// One page of a drill-down, as the server answers [query] (spec 085 US3).
/// Every failure is an `AppError` (the repository's contract).
@riverpod
Future<DetailPage> detailPage(Ref ref, DetailQuery query) =>
    ref.watch(analyticsRepositoryProvider).detail(query);

/// The drill-down of [alert]: its `detail` request plus `alert=<key>`, on the
/// first page. Null for an alert with no list behind it.
///
/// A filter with several values becomes one `dimension:value` entry per value,
/// as the URL carries them. The request's `skip` and `limit` are the page's,
/// so they are not carried; its `price_change_pct` belongs to a kind no alert
/// opens (research R13 "Scope").
DetailQuery? detailQueryForAlert(AlertFigure alert) {
  final detail = alert.detail;
  if (detail == null) return null;
  return DetailQuery(
    alertKey: alert.key,
    kind: detail.kind,
    flag: detail.flag,
    start: detail.start.toDateTime(),
    end: detail.end.toDateTime(),
    facilityId: detail.facility,
    vat: detail.vat ?? api.VatTreatment.excluded,
    filters: [
      for (final f in detail.filters ?? const <api.AnalyticsFilter>[])
        for (final value in f.values) (dimension: f.dimension, value: value),
    ],
    sort: DetailSort.fromWire(detail.sort) ?? DetailSort.dateDesc,
  );
}
