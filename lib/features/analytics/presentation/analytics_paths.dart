import 'package:mbe_ui/core/navigation/list_query.dart';

/// Routes of the analytics screens (spec 085 contracts/ui-contract.md).
///
/// Kept apart from the router so any screen can link to them without
/// importing another screen.
const analyticsPath = '/analytics';

/// Reportes (spec 086), shell branch 47.
const analyticsReportsPath = '/analytics/reports';

/// Explorar (spec 086), shell branch 48.
const analyticsExplorePath = '/analytics/explore';

/// An alert's drill-down, a top-level route opened with `push`.
const analyticsDetailPath = '/analytics/detail';

/// Cliente 360 (spec 088), a top-level route opened with `push`:
/// `/analytics/customers/:customerId`.
const analyticsCustomersPath = '/analytics/customers';

/// Cliente 360's address for [customerId], with [query]'s `desde`, `hasta`
/// and `sucursal` when given (`Customer360Query.toQuery`).
String customer360Path(int customerId, {ListQuery? query}) {
  final path = '$analyticsCustomersPath/$customerId';
  return query == null ? path : query.toUri(path).toString();
}

/// Descargas CSV (spec 089), shell branch 49: keys `desde`, `hasta`,
/// `sucursal` (`DownloadsRange.toQuery`).
const analyticsDownloadsPath = '/analytics/downloads';

/// Fiscal y proveedores (spec 091).
const analyticsFiscalPath = '/analytics/fiscal';

/// Vistas guardadas (spec 092), shell branch 52. `/analytics/views/:viewId`
/// runs a view and replaces itself with the screen's own address.
const analyticsViewsPath = '/analytics/views';

String analyticsViewPath(int viewId) => '$analyticsViewsPath/$viewId';

/// Envíos programados (spec 092), shell branch 53. `/analytics/schedules/
/// :scheduleId` is a schedule's send history.
const analyticsSchedulesPath = '/analytics/schedules';

String analyticsSchedulePath(int scheduleId) =>
    '$analyticsSchedulesPath/$scheduleId';
