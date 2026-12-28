import 'package:built_value/built_value.dart' show EnumClass;
import 'package:built_value/serializer.dart' show FullType;
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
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
    _measureJson('turnover', 'ratio'),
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

// ---- 086: catalog and query ----

const _salesDims = [
  'date',
  'weekday',
  'hour',
  'facility',
  'salesperson',
  'customer',
  'product',
  'brand',
  'label',
  'payment_method',
];
const _stockDims = ['facility', 'warehouse', 'product', 'brand', 'label'];

/// A realistic admin catalog, one row per measure: key, unit, family, kind,
/// sensitive, vat, additive, dimensions. Cost measures are sensitive.
const _catalogMeasures =
    <(String, String, String, String, bool, bool, bool, List<String>)>[
      ('net_sales', 'money', 'sales', 'flow', false, true, true, _salesDims),
      ('gross_sales', 'money', 'sales', 'flow', false, true, true, _salesDims),
      ('orders', 'count', 'sales', 'flow', false, false, true, _salesDims),
      (
        'average_ticket',
        'money',
        'sales',
        'flow',
        false,
        true,
        false,
        _salesDims,
      ),
      (
        'units_sold',
        'quantity',
        'sales',
        'flow',
        false,
        false,
        true,
        _salesDims,
      ),
      ('cost_of_sales', 'money', 'cost', 'flow', true, false, true, _salesDims),
      ('gross_margin', 'money', 'cost', 'flow', true, false, true, _salesDims),
      ('margin_pct', 'ratio', 'cost', 'flow', true, false, false, _salesDims),
      (
        'cost_coverage',
        'ratio',
        'cost',
        'flow',
        true,
        false,
        false,
        _salesDims,
      ),
      (
        'collected',
        'money',
        'payments',
        'flow',
        false,
        false,
        true,
        ['date', 'facility', 'payment_method'],
      ),
      (
        'on_hand',
        'quantity',
        'inventory',
        'balance',
        false,
        false,
        true,
        _stockDims,
      ),
      (
        'stock_value',
        'money',
        'inventory',
        'balance',
        true,
        false,
        true,
        _stockDims,
      ),
      (
        'days_of_cover',
        'days',
        'inventory',
        'balance',
        false,
        false,
        false,
        _stockDims,
      ),
      (
        'dead_stock_quantity',
        'quantity',
        'inventory',
        'balance',
        false,
        false,
        true,
        _stockDims,
      ),
      (
        'receivable',
        'money',
        'receivables',
        'balance',
        false,
        false,
        true,
        ['facility', 'customer', 'aging_bucket'],
      ),
      (
        'invoiced',
        'money',
        'fiscal',
        'flow',
        false,
        false,
        true,
        ['date', 'facility', 'customer', 'document_type'],
      ),
    ];

const _catalogDimensions = [
  'date',
  'weekday',
  'hour',
  'facility',
  'salesperson',
  'customer',
  'product',
  'brand',
  'label',
  'payment_method',
  'warehouse',
  'aging_bucket',
  'document_type',
];

const _allGrains = ['day', 'week', 'month', 'quarter', 'year'];

String _fallbackLabel(String key) => 'EN $key';

T _enum<T extends EnumClass>(Iterable<T> values, String wire) =>
    values.firstWhere((e) => wireOf(e) == wire);

/// [catalogFixture] as the server sends it, with one measure of a family this
/// app does not know (`loyalty`), which the mapper skips.
Map<String, Object?> catalogFixtureJson() => {
  'as_of': '2026-12-16T10:00:00Z',
  'measures': [
    for (final (key, unit, family, kind, sensitive, vat, additive, dims)
        in _catalogMeasures)
      {
        'key': key,
        'label': _fallbackLabel(key),
        'unit': unit,
        'family': family,
        'kind': kind,
        'sensitive': sensitive,
        'vat': vat,
        'additive': additive,
        'dimensions': dims,
        'definition': 'English definition of $key',
      },
    {
      'key': 'payments',
      'label': 'Loyalty points',
      'unit': 'count',
      'family': 'loyalty',
      'kind': 'flow',
      'sensitive': false,
      'vat': false,
      'additive': true,
      'dimensions': ['date'],
      'definition': '',
    },
  ],
  'dimensions': [
    for (final key in _catalogDimensions)
      {
        'key': key,
        'label': _fallbackLabel(key),
        'grains': key == 'date' ? _allGrains : <String>[],
      },
  ],
};

/// The admin catalog: sales (net_sales, gross_sales, orders, average_ticket,
/// units_sold), cost (cost_of_sales, gross_margin, margin_pct,
/// cost_coverage: all sensitive), payments (collected), inventory (on_hand,
/// stock_value [sensitive], days_of_cover, dead_stock_quantity: balances,
/// with stock options), receivables (receivable) and fiscal (invoiced).
/// `net_sales`, `gross_sales` and `average_ticket` are VAT-affected. `date`
/// has all five grains; `weekday` and `hour` are offered for sales.
ExploreCatalog catalogFixture() => ExploreCatalog(
  measures: [
    for (final (key, unit, family, kind, sensitive, vat, additive, dims)
        in _catalogMeasures)
      CatalogMeasure(
        key: _enum(api.MeasureKey.values, key),
        fallbackLabel: _fallbackLabel(key),
        unit: MeasureUnit.fromWire(unit),
        family: _enum(api.Family.values, family),
        isBalance: kind == 'balance',
        sensitive: sensitive,
        vatAffected: vat,
        additive: additive,
        dimensions: {for (final d in dims) _enum(api.DimensionKey.values, d)},
      ),
  ],
  dimensions: {
    for (final key in _catalogDimensions)
      _enum(api.DimensionKey.values, key): CatalogDimension(
        key: _enum(api.DimensionKey.values, key),
        fallbackLabel: _fallbackLabel(key),
        grains: key == 'date'
            ? [for (final g in _allGrains) _enum(api.Grain.values, g)]
            : const [],
      ),
  },
);

/// A query of net_sales and gross_sales by salesperson, previous period,
/// top 2: two rows (the second without a salesperson), Otros and the totals.
/// Without [comparison] the comparison maps are absent. [grain] is the
/// definition's grain as the server echoes it (it always sends one).
Map<String, Object?> queryResponseJson({
  bool comparison = true,
  bool others = true,
  bool overlapping = false,
  String grain = 'day',
}) {
  Map<String, Object?> row({
    List<Map<String, Object?>> keys = const [],
    required Map<String, String?> values,
    Map<String, String?> share = const {},
    Map<String, String?>? cmp,
    Map<String, String?>? change,
    Map<String, String?>? changePct,
    List<Map<String, Object?>> drill = const [],
  }) => {
    'keys': keys,
    'values': values,
    'share': share,
    if (comparison) 'comparison': cmp,
    if (comparison) 'change': change,
    if (comparison) 'change_pct': changePct,
    'drill': drill,
  };

  return {
    'as_of': '2026-12-16T10:00:00Z',
    if (comparison) 'comparison_start': '2026-11-01',
    if (comparison) 'comparison_end': '2026-11-16',
    'definition': {
      'measures': ['net_sales', 'gross_sales'],
      'dimensions': ['salesperson'],
      'grain': grain,
      'start': '2026-12-01',
      'end': '2026-12-16',
      'top': 2,
      if (comparison) 'comparison': 'previous_period',
    },
    'rows': [
      row(
        keys: [
          {'dimension': 'salesperson', 'value': '7', 'label': 'Ana López'},
        ],
        values: {'net_sales': '600000.00', 'gross_sales': '650000.50'},
        share: {'net_sales': '0.5000', 'gross_sales': '0.5000'},
        cmp: {'net_sales': '500000.00', 'gross_sales': null},
        change: {'net_sales': '100000.00', 'gross_sales': null},
        changePct: {'net_sales': '0.2000', 'gross_sales': null},
        drill: [
          {
            'dimension': 'salesperson',
            'values': ['7'],
          },
        ],
      ),
      row(
        keys: [
          {'dimension': 'salesperson', 'value': null, 'label': '(none)'},
        ],
        values: {'net_sales': '400000.00', 'gross_sales': null},
        share: {'net_sales': '0.3333'},
        cmp: {'net_sales': '400000.00'},
        change: {'net_sales': '0.00'},
        changePct: {'net_sales': '0.0000'},
      ),
    ],
    'others': others
        ? row(
            values: {'net_sales': '200000.00', 'gross_sales': '210000.00'},
            share: {'net_sales': '0.1667', 'gross_sales': '0.1615'},
            cmp: {'net_sales': '100000.00'},
            change: {'net_sales': '100000.00'},
            changePct: {'net_sales': '1.0000'},
          )
        : null,
    'totals': row(
      values: {
        'net_sales': '1200000.00',
        'gross_sales': '1300000.50',
        'cost_coverage': '0.9500',
      },
      share: {'net_sales': '1.0000', 'gross_sales': '1.0000'},
      cmp: {'net_sales': '1000000.00'},
      change: {'net_sales': '200000.00'},
      changePct: {'net_sales': '0.2000'},
    ),
    'overlapping': overlapping,
  };
}

/// [queryResponseJson] as a domain value, built by hand.
ExploreResult exploreResultFixture({
  bool comparison = true,
  bool others = true,
  bool overlapping = false,
  api.Grain grain = api.Grain.day,
}) {
  Map<String, String?>? c(Map<String, String?> m) => comparison ? m : null;
  return ExploreResult(
    asOf: DateTime.utc(2026, 12, 16, 10).toLocal(),
    effectiveGrain: grain,
    start: DateTime(2026, 12, 1),
    end: DateTime(2026, 12, 16),
    compared: comparison
        ? (start: DateTime(2026, 11, 1), end: DateTime(2026, 11, 16))
        : null,
    rows: [
      ExploreRow(
        keys: const [
          RowKey(
            dimension: api.DimensionKey.salesperson,
            value: '7',
            label: 'Ana López',
          ),
        ],
        values: const {'net_sales': '600000.00', 'gross_sales': '650000.50'},
        share: const {'net_sales': '0.5000', 'gross_sales': '0.5000'},
        comparison: c(const {'net_sales': '500000.00', 'gross_sales': null}),
        change: c(const {'net_sales': '100000.00', 'gross_sales': null}),
        changePct: c(const {'net_sales': '0.2000', 'gross_sales': null}),
        drill: [
          api.AnalyticsFilter(
            (b) => b
              ..dimension = api.DimensionKey.salesperson
              ..values.add('7'),
          ),
        ],
      ),
      ExploreRow(
        keys: const [
          RowKey(dimension: api.DimensionKey.salesperson, label: '(none)'),
        ],
        values: const {'net_sales': '400000.00', 'gross_sales': null},
        share: const {'net_sales': '0.3333'},
        comparison: c(const {'net_sales': '400000.00'}),
        change: c(const {'net_sales': '0.00'}),
        changePct: c(const {'net_sales': '0.0000'}),
      ),
    ],
    others: others
        ? ExploreRow(
            values: const {
              'net_sales': '200000.00',
              'gross_sales': '210000.00',
            },
            share: const {'net_sales': '0.1667', 'gross_sales': '0.1615'},
            comparison: c(const {'net_sales': '100000.00'}),
            change: c(const {'net_sales': '100000.00'}),
            changePct: c(const {'net_sales': '1.0000'}),
          )
        : null,
    totals: ExploreRow(
      values: const {
        'net_sales': '1200000.00',
        'gross_sales': '1300000.50',
        'cost_coverage': '0.9500',
      },
      share: const {'net_sales': '1.0000', 'gross_sales': '1.0000'},
      comparison: c(const {'net_sales': '1000000.00'}),
      change: c(const {'net_sales': '200000.00'}),
      changePct: c(const {'net_sales': '0.2000'}),
    ),
    overlapping: overlapping,
  );
}

// ---- spec 088: receivables ----

/// A receivables page as the server sends it (verified 2026-12-18): an
/// overdue order past its due date, a current one, and one without figures.
Map<String, Object?> receivablesDetailResponseJson() => {
  'as_of': '2026-12-18T11:40:20Z',
  'items': [
    {
      'kind': 'receivables',
      'id': 344062,
      'document_id': 344062,
      'folio': '20489',
      'date': '2026-10-25T14:08:29',
      'facility': 51,
      'customer': 4,
      'customer_name': 'Constructora Rivera',
      'salesperson': 1,
      'amount': '3199.00',
      'figures': {
        'values': {
          'balance': '3199.00',
          'exchange_rate': '1.0000',
          'due_date': '2026-11-09T14:08:29',
          'days_past_due': '39',
          'bucket': '31-60',
          'due_bucket': 'overdue',
        },
      },
    },
    {
      'kind': 'receivables',
      'id': 344100,
      'document_id': 344100,
      'folio': '20530',
      'date': '2026-12-10T09:00:00',
      'facility': 51,
      'customer': 4,
      'customer_name': 'Constructora Rivera',
      'salesperson': 1,
      'amount': '1500.50',
      'figures': {
        'values': {
          'balance': '1500.50',
          'exchange_rate': '1.0000',
          'due_date': '2026-12-25T09:00:00',
          'days_past_due': '-7',
          'bucket': 'current',
          'due_bucket': '1-7',
        },
      },
    },
    {'kind': 'receivables', 'id': 344101, 'amount': '10.00'},
  ],
  'total': 3,
  'sums': {'amount': '4709.50'},
};

/// The same page as a domain value, for tests that don't go through the
/// wire.
DetailPage receivablesDetailPageFixture() {
  api.AnalyticsDetailItem item(Map<String, Object?> json) =>
      appSerializers.deserialize(
            json,
            specifiedType: const FullType(api.AnalyticsDetailItem),
          )
          as api.AnalyticsDetailItem;
  final json = receivablesDetailResponseJson();
  return DetailPage(
    asOf: DateTime.utc(2026, 12, 18, 11, 40, 20),
    page: CatalogPage(
      items: [
        for (final i in json['items']! as List<Object?>)
          item(i! as Map<String, Object?>),
      ],
      total: 3,
      pageIndex: 0,
      pageSize: kDetailPageSize,
    ),
    sums: const {'amount': '4709.50'},
  );
}

// ---- spec 089: payments ----

/// A collected `payments` page as the server sends it: a cash payment, a
/// card payment and one without a method, with the whole list's sum.
Map<String, Object?> paymentsDetailResponseJson() => {
  'as_of': '2026-12-18T11:40:20Z',
  'items': [
    {
      'kind': 'payments',
      'id': 500,
      'document_id': 9500,
      'folio': 'P-500',
      'date': '2026-11-10T10:00:00',
      'facility': 51,
      'customer': 4,
      'customer_name': 'Constructora Rivera',
      'payment_method': 1,
      'amount': '1200.00',
    },
    {
      'kind': 'payments',
      'id': 501,
      'document_id': 9501,
      'folio': 'P-501',
      'date': '2026-11-11T12:30:00',
      'facility': 52,
      'customer': 5,
      'customer_name': 'Ferretería Sol',
      'payment_method': 4,
      'amount': '300.50',
    },
    {'kind': 'payments', 'id': 502, 'amount': '10.00'},
  ],
  'total': 3,
  'sums': {'amount': '1510.50'},
};

/// A paid-out (refunds) `payments` page: one refund paid out.
Map<String, Object?> paymentsPaidOutResponseJson() => {
  'as_of': '2026-12-18T11:40:20Z',
  'items': [
    {
      'kind': 'payments',
      'id': 600,
      'document_id': 9600,
      'folio': 'R-600',
      'date': '2026-11-20T09:00:00',
      'facility': 51,
      'customer': 4,
      'customer_name': 'Constructora Rivera',
      'payment_method': 1,
      'amount': '250.00',
    },
  ],
  'total': 1,
  'sums': {'amount': '250.00'},
};

/// A `payments` page with no rows.
Map<String, Object?> paymentsEmptyResponseJson() => {
  'as_of': '2026-12-18T11:40:20Z',
  'items': <Object?>[],
  'total': 0,
  'sums': {'amount': '0.00'},
};

DetailPage _paymentsPage(Map<String, Object?> json) {
  api.AnalyticsDetailItem item(Map<String, Object?> json) =>
      appSerializers.deserialize(
            json,
            specifiedType: const FullType(api.AnalyticsDetailItem),
          )
          as api.AnalyticsDetailItem;
  final items = [
    for (final i in json['items']! as List<Object?>)
      item(i! as Map<String, Object?>),
  ];
  return DetailPage(
    asOf: DateTime.utc(2026, 12, 18, 11, 40, 20),
    page: CatalogPage(
      items: items,
      total: json['total']! as int,
      pageIndex: 0,
      pageSize: kDetailPageSize,
    ),
    sums: Map<String, String>.from(json['sums']! as Map),
  );
}

/// The collected page as a domain value.
DetailPage paymentsDetailPageFixture() =>
    _paymentsPage(paymentsDetailResponseJson());

/// The paid-out page as a domain value.
DetailPage paymentsPaidOutPageFixture() =>
    _paymentsPage(paymentsPaidOutResponseJson());

/// The empty page as a domain value.
DetailPage paymentsEmptyPageFixture() =>
    _paymentsPage(paymentsEmptyResponseJson());
