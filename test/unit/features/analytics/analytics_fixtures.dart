import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';

// ---- wire JSON, for the mapper and repository tests ----

Map<String, Object?> _queryJson({
  List<String> measures = const ['net_sales'],
}) => {'measures': measures, 'start': '2026-12-01', 'end': '2026-12-16'};

Map<String, Object?> _rowJson({
  List<Map<String, Object?>> keys = const [],
  Map<String, String?> values = const {'net_sales': '1204330.10'},
  Map<String, String?>? comparison,
  Map<String, String?> share = const {},
}) => {
  'keys': keys,
  'values': values,
  'share': share,
  'comparison': ?comparison,
  'drill': <Object?>[],
};

/// A sales dashboard: a KPI with a comparison, a KPI without one, a line
/// series and a donut whose chart name is [chart].
Map<String, Object?> dashboardResponseJson({
  String chart = 'donut',
  List<Map<String, Object?>>? alerts,
}) => {
  'as_of': '2026-12-16T10:00:00Z',
  'definition': {
    'start': '2026-12-01',
    'end': '2026-12-16',
    'comparison': 'previous_period',
    'families': ['sales'],
  },
  'comparison_start': '2026-11-15',
  'comparison_end': '2026-11-30',
  'kpis': [
    {
      'key': 'net_sales',
      'value': '1204330.10',
      'comparison': '1100000.00',
      'change': '104330.10',
      'change_pct': '0.0948',
      'sparkline': [
        {'date': '2026-12-01', 'value': '10.50'},
        {'date': '2026-12-02', 'value': null},
      ],
      'drill': _queryJson(),
    },
    {
      'key': 'margin_pct',
      'value': '0.2530',
      'comparison': null,
      'change': null,
      'change_pct': null,
      'sparkline': <Object?>[],
      'drill': _queryJson(measures: ['margin_pct']),
    },
  ],
  'series': [
    {
      'key': 'sales_by_day',
      'chart': 'line',
      'query': {
        'as_of': '2026-12-16T10:00:00Z',
        'definition': _queryJson(),
        'rows': [
          _rowJson(
            keys: [
              {'dimension': 'date', 'value': '2026-12-01', 'label': '1 dic'},
            ],
            comparison: {'net_sales': '9.00'},
          ),
        ],
        'totals': _rowJson(),
        'overlapping': false,
      },
    },
    {
      'key': 'sales_by_facility',
      'chart': chart,
      'query': {
        'as_of': '2026-12-16T10:00:00Z',
        'definition': _queryJson(),
        'rows': [
          _rowJson(
            keys: [
              {'dimension': 'facility', 'value': '3', 'label': 'Centro'},
            ],
            share: {'net_sales': '0.6000'},
          ),
        ],
        'others': _rowJson(share: {'net_sales': '0.4000'}),
        'totals': _rowJson(),
        'overlapping': false,
      },
    },
  ],
  'alerts':
      alerts ??
      [alertJson(), alertJson(key: 'payables_overdue', detail: false)],
};

Map<String, Object?> alertJson({
  String key = 'overdue_credit_orders',
  bool detail = true,
}) => {
  'key': key,
  'facility': null,
  'count': 4,
  'amount': '25000.00',
  if (detail)
    'detail': {
      'kind': 'orders',
      'flag': 'overdue',
      'start': '2026-12-01',
      'end': '2026-12-16',
    },
};

Map<String, Object?> catalogResponseJson() => {
  'as_of': '2026-12-16T10:00:00Z',
  'measures': [
    _measureJson('net_sales', 'money'),
    _measureJson('orders', 'count'),
    _measureJson('margin_pct', 'ratio'),
    _measureJson('dso', 'days'),
    _measureJson('on_hand', 'something-new'),
  ],
  'dimensions': <Object?>[],
};

Map<String, Object?> _measureJson(String key, String unit) => {
  'key': key,
  'label': key,
  'unit': unit,
  'family': 'sales',
  'kind': 'flow',
  'sensitive': false,
  'vat': false,
  'additive': true,
  'dimensions': <Object?>[],
  'definition': '',
};

/// One orders page. With [cost] the sums carry `cost` and `margin`; without
/// it they are absent (not null).
Map<String, Object?> detailResponseJson({bool cost = false}) => {
  'as_of': '2026-12-16T10:00:00Z',
  'items': [
    {
      'kind': 'orders',
      'id': 10,
      'folio': 'A-10',
      'date': '2026-12-02T09:00:00Z',
      'customer_name': 'Constructora Rivera',
      'amount': '5800.00',
      if (cost) 'cost': '4000.00',
      if (cost) 'margin': '1800.00',
    },
    {'kind': 'orders', 'id': 11, 'amount': '100.50'},
  ],
  'total': 41,
  'sums': {
    'amount': '5900.50',
    if (cost) 'cost': '4000.00',
    if (cost) 'margin': '1800.00',
  },
};

/// A stock page, as the server sends it for `kind: stock`.
Map<String, Object?> stockDetailResponseJson() => {
  'as_of': '2026-12-16T10:00:00Z',
  'items': [
    {
      'kind': 'stock',
      'id': 7,
      'product': 9,
      'product_code': 'P-9',
      'product_name': 'Cemento',
      'warehouse': 2,
      'quantity': '12.0000',
      'figures': {
        'values': {'reorder_point': '20.0000', 'stock_value': null},
      },
    },
  ],
  'total': 1,
  'sums': {'quantity': '12.0000'},
};

Map<String, Object?> exportResponseJson({
  int id = 42,
  String status = 'ready',
  String format = 'xlsx',
  int? rowCount = 41,
  String? expiry = '2026-12-17T10:00:00Z',
}) => {
  'analytics_export_id': id,
  'source': 'detail',
  'format': format,
  'status': status,
  'row_count': rowCount,
  'creation_time': '2026-12-16T10:00:00Z',
  'completion_time': null,
  'expiry_time': expiry,
  'download_url': null,
};

// ---- domain values, for the tests that don't go through the wire ----

DetailQuery detailQueryFixture({
  String? alertKey = 'overdue_credit_orders',
  int pageIndex = 0,
}) => DetailQuery(
  alertKey: alertKey,
  kind: api.DetailKind.orders,
  flag: api.DetailFlag.overdue,
  start: DateTime(2026, 12, 1),
  end: DateTime(2026, 12, 16),
  pageIndex: pageIndex,
);

/// An alert that opens a drill-down.
AlertFigure alertWithDetail() => AlertFigure(
  key: 'overdue_credit_orders',
  count: 4,
  amount: '25000.00',
  detail: detailQueryFixture().toRequest(),
);

/// An alert with no list behind it, such as `payables_overdue`.
const alertWithoutDetail = AlertFigure(
  key: 'payables_overdue',
  count: 2,
  amount: '8000.00',
);

/// A dashboard for [family], decimals as strings. Payables has only its
/// alert, as the server sends it.
FamilyDashboard familyDashboardFixture(
  AnalyticsFamily family, {
  List<AlertFigure>? alerts,
}) {
  final base = (
    asOf: DateTime.utc(2026, 12, 16, 10),
    start: DateTime(2026, 12, 1),
    end: DateTime(2026, 12, 16),
    cs: DateTime(2026, 11, 15),
    ce: DateTime(2026, 11, 30),
  );
  const kpiKey = {
    AnalyticsFamily.sales: 'net_sales',
    AnalyticsFamily.payments: 'collected_today',
    AnalyticsFamily.inventory: 'stock_value',
    AnalyticsFamily.receivables: 'receivable',
    AnalyticsFamily.fiscal: 'invoiced',
  };
  final key = kpiKey[family];
  return FamilyDashboard(
    family: family,
    asOf: base.asOf,
    start: base.start,
    end: base.end,
    comparisonStart: base.cs,
    comparisonEnd: base.ce,
    kpis: [
      if (key != null)
        KpiFigure(
          key: key,
          value: '1204330.10',
          comparison: '1100000.00',
          change: '104330.10',
          changePct: '0.0948',
          sparkline: [
            (date: DateTime(2026, 12, 1), value: '10.50'),
            (date: DateTime(2026, 12, 2), value: null),
          ],
        ),
    ],
    series: [
      if (key != null)
        SeriesFigure(
          key: '${key}_by_day',
          chart: ChartKind.line,
          data: SeriesData(
            measures: [key],
            rows: [
              SeriesRow(
                keys: [
                  SeriesKey(
                    dimension: api.DimensionKey.date,
                    value: '2026-12-01',
                    label: '1 dic',
                  ),
                ],
                values: {key: '10.50'},
              ),
            ],
            totals: SeriesRow(values: {key: '10.50'}),
          ),
        ),
    ],
    alerts:
        alerts ??
        [
          if (family == AnalyticsFamily.sales) alertWithDetail(),
          if (family == AnalyticsFamily.payables) alertWithoutDetail,
        ],
  );
}

DetailPage detailPageFixture({bool cost = false, int total = 41}) => DetailPage(
  asOf: DateTime.utc(2026, 12, 16, 10),
  page: CatalogPage(
    items: [
      api.AnalyticsDetailItem(
        (b) => b
          ..kind = api.DetailKind.orders
          ..id = 10
          ..folio = 'A-10'
          ..amount = '5800.00',
      ),
    ],
    total: total,
    pageIndex: 0,
    pageSize: kDetailPageSize,
  ),
  sums: {
    'amount': '5900.50',
    if (cost) 'cost': '4000.00',
    if (cost) 'margin': '1800.00',
  },
);

/// An export in [status].
ExportJob exportJobFixture({
  ExportJobStatus status = ExportJobStatus.ready,
  ExportFormat format = ExportFormat.xlsx,
  int id = 42,
}) => ExportJob(
  id: id,
  format: format,
  status: status,
  rowCount: status == ExportJobStatus.ready ? 41 : null,
  expiryTime: status == ExportJobStatus.ready
      ? DateTime.utc(2026, 12, 17, 10)
      : null,
  title: 'Pedidos a crédito vencidos',
  filename: 'pedidos-a-credito-vencidos_2026-12-01_2026-12-16.xlsx',
);
