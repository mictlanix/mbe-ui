import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';

/// Pure mappers from the generated analytics responses to domain types.
/// Decimals stay strings; an absent comparison stays null (FR-012).

FamilyDashboard mapFamilyDashboard(
  AnalyticsFamily family,
  api.AnalyticsDashboardResponse r,
) => FamilyDashboard(
  family: family,
  asOf: r.asOf,
  start: r.definition.start.toDateTime(),
  end: r.definition.end.toDateTime(),
  comparisonStart: r.comparisonStart.toDateTime(),
  comparisonEnd: r.comparisonEnd.toDateTime(),
  kpis: [for (final k in r.kpis) mapKpi(k)],
  series: [for (final s in r.series) mapSeries(s)],
  alerts: [for (final a in r.alerts) mapAlert(a)],
);

KpiFigure mapKpi(api.AnalyticsKpi k) => KpiFigure(
  key: k.key,
  value: k.value,
  comparison: k.comparison,
  change: k.change,
  changePct: k.changePct,
  sparkline: [
    for (final p in k.sparkline) (date: p.date.toDateTime(), value: p.value),
  ],
);

SeriesFigure mapSeries(api.AnalyticsSeries s) {
  final q = s.query;
  return SeriesFigure(
    key: s.key,
    chart: ChartKind.fromWire(s.chart),
    data: SeriesData(
      measures: [for (final m in q.definition.measures) wireOf(m)],
      rows: [for (final row in q.rows) _mapRow(row)],
      others: q.others == null ? null : _mapRow(q.others!),
      totals: _mapRow(q.totals),
    ),
  );
}

SeriesRow _mapRow(api.AnalyticsRow row) => SeriesRow(
  keys: [
    for (final k in row.keys)
      SeriesKey(dimension: k.dimension, value: k.value, label: k.label),
  ],
  values: row.values.toMap(),
  comparison: row.comparison?.toMap(),
  change: row.change?.toMap(),
  share: row.share.toMap(),
);

AlertFigure mapAlert(api.AnalyticsAlert a) => AlertFigure(
  key: a.key,
  facilityId: a.facility,
  count: a.count,
  amount: a.amount,
  detail: a.detail,
);

/// Measure key to unit; an unrecognised unit is [MeasureUnit.unknown].
Map<String, MeasureUnit> mapMeasureUnits(api.AnalyticsCatalogResponse r) => {
  for (final m in r.measures) wireOf(m.key): MeasureUnit.fromWire(m.unit),
};

/// [sums] are copied as received: `cost` and `margin` are present only when
/// the server sent them (FR-014).
DetailPage mapDetailPage(
  api.AnalyticsDetailResponse r, {
  required int pageIndex,
}) => DetailPage(
  asOf: r.asOf,
  page: CatalogPage(
    items: r.items.toList(),
    total: r.total,
    pageIndex: pageIndex,
    pageSize: kDetailPageSize,
  ),
  sums: r.sums.toMap(),
);

ExportJob mapExportJob(
  api.AnalyticsExportResponse r, {
  String title = '',
  String filename = '',
}) => ExportJob(
  id: r.analyticsExportId,
  format: ExportFormat.values.byName(r.format.name),
  status: ExportJobStatus.values.byName(r.status.name),
  rowCount: r.rowCount,
  expiryTime: r.expiryTime,
  title: title,
  filename: filename,
);
