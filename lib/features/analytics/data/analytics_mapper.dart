import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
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
  drill: mapKpiDrill(k.drill),
);

/// A KPI's link into Explorar (research R16): its single measure, no
/// dimensions, the drill's own dates as a custom period, its facility,
/// comparison and VAT. Tablero swaps the period for its preset when the dates
/// match (family_section.dart). Null when the drill names no measure: a key
/// the generated enum does not know never reaches here, since the client
/// refuses it when decoding.
ExploreDefinition? mapKpiDrill(api.AnalyticsQueryRequest d) {
  final measure = d.measures.firstOrNull;
  if (measure == null) return null;
  return ExploreDefinition(
    period: CustomPeriod(d.start.toDateTime(), d.end.toDateTime()),
    facility: d.facility,
    comparison: switch (d.comparison) {
      null => ExploreComparison.none,
      api.Comparison.samePeriodLastYear => ExploreComparison.lastYear,
      _ => ExploreComparison.previous,
    },
    measures: [measure],
    vatIncluded: d.vat == api.VatTreatment.included,
  );
}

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
Map<String, MeasureUnit> catalogUnits(ExploreCatalog c) => {
  for (final m in c.measures) wireOf(m.key): m.unit,
};

/// The whole catalog (research R4). A measure whose family this app does not
/// know is skipped. Unknown measure, dimension and grain keys cannot reach
/// here: the generated enums reject them when the response is read. The
/// English `label` is kept only as the fallback name; `definition` is
/// dropped.
ExploreCatalog mapExploreCatalog(api.AnalyticsCatalogResponse r) =>
    ExploreCatalog(
      measures: [
        for (final m in r.measures)
          if (api.Family.values.where((f) => wireOf(f) == m.family).firstOrNull
              case final family?)
            CatalogMeasure(
              key: m.key,
              fallbackLabel: m.label,
              unit: MeasureUnit.fromWire(m.unit),
              family: family,
              isBalance: m.kind == 'balance',
              sensitive: m.sensitive,
              vatAffected: m.vat,
              additive: m.additive,
              dimensions: m.dimensions.toSet(),
            ),
      ],
      dimensions: {
        for (final d in r.dimensions)
          d.key: CatalogDimension(
            key: d.key,
            fallbackLabel: d.label,
            grains: d.grains.toList(),
          ),
      },
    );

/// A query's answer. Figures stay strings and absent keys stay absent
/// (contracts/repository.md); the grain is the one the server used.
ExploreResult mapExploreResult(api.AnalyticsQueryResponse r) => ExploreResult(
  asOf: r.asOf,
  effectiveGrain: r.definition.grain,
  rows: [for (final row in r.rows) _mapExploreRow(row)],
  others: r.others == null ? null : _mapExploreRow(r.others!),
  totals: _mapExploreRow(r.totals),
  overlapping: r.overlapping,
);

ExploreRow _mapExploreRow(api.AnalyticsRow row) => ExploreRow(
  keys: [
    for (final k in row.keys)
      RowKey(dimension: k.dimension, value: k.value, label: k.label),
  ],
  values: row.values.toMap(),
  share: row.share.toMap(),
  comparison: row.comparison?.toMap(),
  change: row.change?.toMap(),
  changePct: row.changePct?.toMap(),
  drill: row.drill.toList(),
);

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
