import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/analytics/data/history_missing.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/entities/receivable_order_row.dart';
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
  missingMonthEnds: missingMonthEnds(r.warnings),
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
      api.AnalyticsQueryRequestComparisonEnum.samePeriodLastYear =>
        ExploreComparison.lastYear,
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
      grouped: q.definition.dimensions?.isNotEmpty ?? false,
      rows: [for (final row in q.rows) _mapRow(row)],
      others: q.others == null ? null : _mapRow(q.others!),
      totals: _mapRow(q.totals),
    ),
    drill: q.definition.measures.isEmpty
        ? null
        : ExploreDefinition.fromRequest(q.definition),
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
              unit: m.key == api.MeasureKey.turnover
                  ? MeasureUnit.times
                  : MeasureUnit.fromWire(m.unit),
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
/// (contracts/repository.md); the grain and the dates are the ones the
/// server used (a balance's end moves back to the last month-end, spec 088
/// research R5). Aging and due ranges come out in their order
/// ([orderRangeRows]).
ExploreResult mapExploreResult(api.AnalyticsQueryResponse r) => ExploreResult(
  asOf: r.asOf,
  effectiveGrain: r.definition.grain,
  start: r.definition.start.toDateTime(),
  end: r.definition.end.toDateTime(),
  compared: switch ((r.comparisonStart, r.comparisonEnd)) {
    (final api.Date s, final api.Date e) => (
      start: s.toDateTime(),
      end: e.toDateTime(),
    ),
    _ => null,
  },
  rows: orderRangeRows([for (final row in r.rows) _mapExploreRow(row)]),
  others: r.others == null ? null : _mapExploreRow(r.others!),
  totals: _mapExploreRow(r.totals),
  overlapping: r.overlapping,
  missingMonthEnds: missingMonthEnds(r.warnings),
);

/// [rows] with those keyed by `aging_bucket` or `due_bucket` in the ranges'
/// order (spec 088 research R6), for display only: nothing is added, dropped
/// or summed. Rows that share every other key stay together, in the order
/// the server first sent them (customer × aging keeps the customer order),
/// and sort among themselves by range; a range the app doesn't know, or
/// none, goes after the known ones. Rows without a range key keep the
/// server's order.
List<ExploreRow> orderRangeRows(List<ExploreRow> rows) {
  // The server orders the ranges, with zeros, only when the range is the
  // first or only dimension (mbe-api#388); customer × aging and the due
  // ranges still come in its own order, so the order is kept here.
  int? rank(RowKey k) => switch (k.dimension) {
    api.DimensionKey.agingBucket =>
      AgingBucket.fromWire(k.value)?.index ?? AgingBucket.values.length,
    api.DimensionKey.dueBucket =>
      DueBucket.fromWire(k.value)?.index ?? DueBucket.values.length,
    _ => null,
  };
  bool isRange(RowKey k) => rank(k) != null;
  if (!rows.any((r) => r.keys.any(isRange))) return rows;

  final groups = <String, List<ExploreRow>>{};
  for (final row in rows) {
    final rest = [
      for (final k in row.keys)
        if (!isRange(k)) '${k.dimension}:${k.value}',
    ].join('|');
    (groups[rest] ??= []).add(row);
  }
  List<int> ranks(ExploreRow r) => [for (final k in r.keys) ?rank(k)];
  int compare(ExploreRow a, ExploreRow b) {
    final x = ranks(a);
    final y = ranks(b);
    for (var i = 0; i < x.length && i < y.length; i++) {
      if (x[i] != y[i]) return x[i].compareTo(y[i]);
    }
    return x.length.compareTo(y.length);
  }

  return [for (final group in groups.values) ..._stableSorted(group, compare)];
}

/// [list] sorted by [compare], equal elements in their original order.
List<T> _stableSorted<T>(List<T> list, int Function(T, T) compare) {
  final indexed = [for (var i = 0; i < list.length; i++) (i, list[i])];
  indexed.sort((a, b) {
    final c = compare(a.$2, b.$2);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return [for (final (_, e) in indexed) e];
}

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

/// [sums] are copied as received, but for a null one (`cost_coverage` of a list
/// whose amount is 0), which is left out: `cost` and `margin` are present only when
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
  sums: {for (final e in r.sums.entries) e.key: ?e.value},
  missingMonthEnds: missingMonthEnds(r.warnings),
);

/// A `receivables` drill-down item (spec 088 data-model
/// "ReceivableOrderRow"): the balance is the item's `amount`; the due date,
/// days past due and ranges are its `figures`. An unreadable figure is null.
ReceivableOrderRow mapReceivableOrderRow(api.AnalyticsDetailItem i) {
  String? figure(String key) => i.figures?.values[key];
  return ReceivableOrderRow(
    id: i.id,
    documentId: i.documentId,
    folio: i.folio,
    date: i.date,
    facility: i.facility,
    customer: i.customer,
    customerName: i.customerName,
    salesperson: i.salesperson,
    balance: i.amount,
    dueDate: DateTime.tryParse(figure('due_date') ?? ''),
    daysPastDue: int.tryParse(figure('days_past_due') ?? ''),
    bucket: AgingBucket.fromWire(figure('bucket')),
    dueBucket: DueBucket.fromWire(figure('due_bucket')),
  );
}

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
