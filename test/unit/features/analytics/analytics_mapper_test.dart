import 'package:built_value/serializer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/features/analytics/data/analytics_mapper.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';

import 'analytics_fixtures.dart';

T _wire<T>(Map<String, Object?> json) =>
    appSerializers.deserialize(json, specifiedType: FullType(T)) as T;

api.AnalyticsDashboardResponse _dash({String chart = 'donut'}) =>
    _wire<api.AnalyticsDashboardResponse>(dashboardResponseJson(chart: chart));

void main() {
  group('dashboard', () {
    test('maps dates, KPIs, series and alerts', () {
      final d = mapFamilyDashboard(AnalyticsFamily.sales, _dash());
      expect(d.family, AnalyticsFamily.sales);
      expect(d.start, DateTime(2026, 12, 1));
      expect(d.end, DateTime(2026, 12, 16));
      expect(d.comparisonStart, DateTime(2026, 11, 15));
      expect(d.comparisonEnd, DateTime(2026, 11, 30));
      expect(d.asOf.isAtSameMomentAs(DateTime.utc(2026, 12, 16, 10)), isTrue);
      expect(d.kpis, hasLength(2));
      expect(d.series, hasLength(2));
      expect(d.alerts, hasLength(2));
      expect(d.hasSection, isTrue);
    });

    test('decimals stay strings and a null comparison stays null', () {
      final d = mapFamilyDashboard(AnalyticsFamily.sales, _dash());
      final sales = d.kpis.first;
      expect(sales.value, '1204330.10');
      expect(sales.comparison, '1100000.00');
      expect(sales.change, '104330.10');
      expect(sales.changePct, '0.0948');
      expect(sales.sparkline, [
        (date: DateTime(2026, 12, 1), value: '10.50'),
        (date: DateTime(2026, 12, 2), value: null),
      ]);
      final margin = d.kpis.last;
      expect(margin.value, '0.2530');
      expect(margin.comparison, isNull);
      expect(margin.change, isNull);
      expect(margin.changePct, isNull);
      expect(margin.sparkline, isEmpty);
    });

    test('series rows keep keys, values, comparison, share, others', () {
      final d = mapFamilyDashboard(AnalyticsFamily.sales, _dash());
      final line = d.series.first;
      expect(line.chart, ChartKind.line);
      expect(line.data.measures, ['net_sales']);
      expect(line.drill!.measures, [api.MeasureKey.netSales]);
      expect(
        line.drill!.period,
        isA<CustomPeriod>(),
        reason: 'Tablero swaps it for its preset',
      );
      final row = line.data.rows.single;
      expect(row.keys.single.dimension, api.DimensionKey.date);
      expect(row.keys.single.label, '1 dic');
      expect(row.values['net_sales'], '1204330.10');
      expect(row.comparison, {'net_sales': '9.00'});
      expect(line.data.others, isNull);

      final donut = d.series.last;
      expect(donut.chart, ChartKind.donut);
      expect(donut.data.rows.single.comparison, isNull);
      expect(donut.data.rows.single.share['net_sales'], '0.6000');
      expect(donut.data.others!.share['net_sales'], '0.4000');
      expect(donut.data.rows.single.keys.single.label, 'Centro');
    });

    test('an unknown chart kind maps to unknown', () {
      final d = mapFamilyDashboard(
        AnalyticsFamily.sales,
        _dash(chart: 'sankey'),
      );
      expect(d.series.last.chart, ChartKind.unknown);
    });

    test('an alert keeps its detail request only when it has one', () {
      final d = mapFamilyDashboard(AnalyticsFamily.sales, _dash());
      final withDetail = d.alerts.first;
      expect(withDetail.key, 'overdue_credit_orders');
      expect(withDetail.count, 4);
      expect(withDetail.amount, '25000.00');
      expect(withDetail.facilityId, isNull);
      expect(withDetail.detail!.kind, api.DetailKind.orders);
      expect(withDetail.detail!.flag, api.DetailFlag.overdue);
      expect(d.alerts.last.detail, isNull);
    });

    test('a dashboard with only alerts has no section', () {
      final json = dashboardResponseJson()
        ..['kpis'] = <Object?>[]
        ..['series'] = <Object?>[];
      final d = mapFamilyDashboard(
        AnalyticsFamily.payables,
        _wire<api.AnalyticsDashboardResponse>(json),
      );
      expect(d.hasSection, isFalse);
      expect(d.isEmpty, isFalse);
    });
  });

  group('catalog', () {
    test('maps each measure key to its unit, unknown for the unrecognised', () {
      final units = catalogUnits(
        mapExploreCatalog(
          _wire<api.AnalyticsCatalogResponse>(catalogResponseJson()),
        ),
      );
      expect(units, {
        'net_sales': MeasureUnit.money,
        'orders': MeasureUnit.count,
        'margin_pct': MeasureUnit.ratio,
        // The server's "ratio", but not a share (#587).
        'turnover': MeasureUnit.times,
        'dso': MeasureUnit.days,
        'on_hand': MeasureUnit.unknown,
      });
    });
  });

  group('explore catalog', () {
    ExploreCatalog map() => mapExploreCatalog(
      _wire<api.AnalyticsCatalogResponse>(catalogFixtureJson()),
    );

    test('maps every measure and dimension in catalog order', () {
      final c = map();
      final expected = catalogFixture();
      expect(
        [for (final m in c.measures) m.key],
        [for (final m in expected.measures) m.key],
      );
      expect(c.dimensions.keys, expected.dimensions.keys);
    });

    test('skips a measure of a family this app does not know', () {
      final c = map();
      expect(
        c.measures.where((m) => m.fallbackLabel == 'Loyalty points'),
        isEmpty,
      );
      expect(c.measure(api.MeasureKey.payments), isNull);
    });

    test('keeps the flags, unit, family and allowed dimensions', () {
      final c = map();
      final margin = c.measure(api.MeasureKey.marginPct)!;
      expect(margin.unit, MeasureUnit.ratio);
      expect(margin.family, api.Family.cost);
      expect(margin.sensitive, isTrue);
      expect(margin.additive, isFalse);
      expect(margin.isBalance, isFalse);

      final net = c.measure(api.MeasureKey.netSales)!;
      expect(net.vatAffected, isTrue);
      expect(net.additive, isTrue);
      expect(net.fallbackLabel, 'EN net_sales');
      expect(net.dimensions, contains(api.DimensionKey.weekday));

      final onHand = c.measure(api.MeasureKey.onHand)!;
      expect(onHand.isBalance, isTrue);
      expect(onHand.family, api.Family.inventory);
      expect(onHand.dimensions, isNot(contains(api.DimensionKey.date)));
    });

    test('only date carries grains, all five of them', () {
      final c = map();
      expect(c.dimensions[api.DimensionKey.date]!.grains, api.Grain.values);
      expect(c.dimensions[api.DimensionKey.hour]!.grains, isEmpty);
      expect(c.dimensions[api.DimensionKey.date]!.fallbackLabel, 'EN date');
    });
  });

  group('explore result', () {
    ExploreResult map(Map<String, Object?> json) =>
        mapExploreResult(_wire<api.AnalyticsQueryResponse>(json));

    test('maps rows, Otros and totals as received', () {
      expect(map(queryResponseJson()), exploreResultFixture());
    });

    test('a null row key keeps the server label', () {
      final key = map(queryResponseJson()).rows[1].keys.single;
      expect(key.value, isNull);
      expect(key.label, '(none)');
    });

    test('absent keys stay absent and nulls stay null, never zero', () {
      final r = map(queryResponseJson());
      final second = r.rows[1];
      expect(second.values.containsKey('gross_sales'), isTrue);
      expect(second.values['gross_sales'], isNull);
      expect(second.share.containsKey('gross_sales'), isFalse);
      expect(second.comparison!.containsKey('gross_sales'), isFalse);
      expect(r.coverage, '0.9500');
    });

    test('without a comparison the comparison maps are null', () {
      final r = map(queryResponseJson(comparison: false, others: false));
      expect(r, exploreResultFixture(comparison: false, others: false));
      expect(r.rows.first.comparison, isNull);
      expect(r.rows.first.change, isNull);
      expect(r.rows.first.changePct, isNull);
      expect(r.others, isNull);
    });

    test('the grain is the one the server used; overlapping is kept', () {
      final r = map(queryResponseJson(grain: 'month', overlapping: true));
      expect(r.effectiveGrain, api.Grain.month);
      expect(r.overlapping, isTrue);
    });

    test('the drill filters are kept', () {
      final drill = map(queryResponseJson()).rows.first.drill.single;
      expect(drill.dimension, api.DimensionKey.salesperson);
      expect(drill.values.toList(), ['7']);
    });

    test('the dates are the ones the server used (spec 088 research R5)', () {
      final json = queryResponseJson();
      (json['definition']! as Map<String, Object?>)
        ..['start'] = '2026-10-31'
        ..['end'] = '2026-10-31';
      final r = map(json);
      expect(r.start, DateTime(2026, 10, 31));
      expect(r.end, DateTime(2026, 10, 31));
      expect(r.served, (
        start: DateTime(2026, 10, 31),
        end: DateTime(2026, 10, 31),
      ));
    });

    test('the comparison dates are the server\'s, null without one (#533)', () {
      expect(map(queryResponseJson()).compared, (
        start: DateTime(2026, 11, 1),
        end: DateTime(2026, 11, 16),
      ));
      expect(map(queryResponseJson(comparison: false)).compared, isNull);
    });
  });

  group('range order (spec 088 research R6)', () {
    RowKey range(api.DimensionKey d, String? v) =>
        RowKey(dimension: d, value: v, label: v ?? '(none)');
    ExploreRow row(List<RowKey> keys, String value) =>
        ExploreRow(keys: keys, values: {'receivable': value});
    List<String?> values(List<ExploreRow> rows, api.DimensionKey d) => [
      for (final r in rows) r.keys.firstWhere((k) => k.dimension == d).value,
    ];
    const aging = api.DimensionKey.agingBucket;
    const due = api.DimensionKey.dueBucket;
    const customer = api.DimensionKey.customer;

    test('aging rows sent in label order come out current first, as the '
        'live server sends them', () {
      final rows = orderRangeRows([
        for (final v in ['1-30', '31-60', '61-90', '90+', 'current'])
          row([range(aging, v)], '1.00'),
      ]);
      expect(values(rows, aging), ['current', '1-30', '31-60', '61-90', '90+']);
    });

    test('due rows come out overdue, 1-7, 8-30, 31-60, 60+', () {
      final rows = orderRangeRows([
        for (final v in ['60+', '8-30', 'overdue', '31-60', '1-7'])
          row([range(due, v)], '1.00'),
      ]);
      expect(values(rows, due), ['overdue', '1-7', '8-30', '31-60', '60+']);
    });

    test('a missing range is not added and nothing is summed', () {
      final input = [
        row([range(aging, '90+')], '443585.00'),
        row([range(aging, '61-90')], '191754.00'),
      ];
      final rows = orderRangeRows(input);
      expect(rows, hasLength(2));
      expect(values(rows, aging), ['61-90', '90+']);
      expect(rows.first.values, {'receivable': '191754.00'});
      expect(rows.last.values, {'receivable': '443585.00'});
    });

    test('an unknown or empty range goes last, in the server order', () {
      final rows = orderRangeRows([
        row([range(aging, 'later')], '1.00'),
        row([range(aging, null)], '2.00'),
        row([range(aging, '90+')], '3.00'),
        row([range(aging, 'current')], '4.00'),
      ]);
      expect(values(rows, aging), ['current', '90+', 'later', null]);
    });

    test('other dimensions are untouched', () {
      final input = [
        row([range(customer, '9')], '1.00'),
        row([range(customer, '2')], '2.00'),
      ];
      expect(orderRangeRows(input), same(input));
    });

    test('customer × aging keeps the customer order and orders the ranges '
        'within each customer', () {
      final rows = orderRangeRows([
        row([range(customer, '7128'), range(aging, '90+')], '1.00'),
        row([range(customer, '10135'), range(aging, '90+')], '2.00'),
        row([range(customer, '10135'), range(aging, '61-90')], '3.00'),
        row([range(customer, '7128'), range(aging, 'current')], '4.00'),
      ]);
      expect(
        [
          for (final r in rows) [for (final k in r.keys) k.value],
        ],
        [
          ['7128', 'current'],
          ['7128', '90+'],
          ['10135', '61-90'],
          ['10135', '90+'],
        ],
      );
    });

    test('mapExploreResult orders the rows it maps', () {
      final json = queryResponseJson(comparison: false, others: false);
      json['rows'] = [
        for (final v in ['90+', 'current', '1-30'])
          {
            'keys': [
              {'dimension': 'aging_bucket', 'value': v, 'label': v},
            ],
            'values': {'receivable': '1.00'},
            'share': <String, Object?>{},
            'drill': <Object?>[],
          },
      ];
      final r = mapExploreResult(_wire<api.AnalyticsQueryResponse>(json));
      expect(values(r.rows, aging), ['current', '1-30', '90+']);
    });
  });

  group('detail', () {
    test('without cost the sums have no cost or margin key', () {
      final page = mapDetailPage(
        _wire<api.AnalyticsDetailResponse>(detailResponseJson()),
        pageIndex: 2,
      );
      expect(page.sums, {'amount': '5900.50'});
      expect(page.sums.containsKey('cost'), isFalse);
      expect(page.showsCost, isFalse);
      expect(page.showsMargin, isFalse);
      expect(page.page.total, 41);
      expect(page.page.pageIndex, 2);
      expect(page.page.pageSize, 20);
      expect(page.page.items, hasLength(2));
      expect(page.page.items.first.amount, '5800.00');
      expect(page.page.items.first.cost, isNull);
    });

    test('an empty list has no cost coverage, and is still read (#543)', () {
      final json = detailResponseJson(cost: true)
        ..['items'] = <Object?>[]
        ..['total'] = 0
        ..['sums'] = {'amount': '0.00', 'cost': '0.00', 'cost_coverage': null};
      final page = mapDetailPage(
        _wire<api.AnalyticsDetailResponse>(json),
        pageIndex: 0,
      );
      expect(page.page.total, 0);
      expect(page.sums, {'amount': '0.00', 'cost': '0.00'});
      expect(page.partialCostCoverage, isNull);
    });

    test('with cost the sums carry cost and margin', () {
      final page = mapDetailPage(
        _wire<api.AnalyticsDetailResponse>(detailResponseJson(cost: true)),
        pageIndex: 0,
      );
      expect(page.sums['cost'], '4000.00');
      expect(page.sums['margin'], '1800.00');
      expect(page.showsCost, isTrue);
      expect(page.showsMargin, isTrue);
    });

    test('stock rows keep their figures and warehouse', () {
      final page = mapDetailPage(
        _wire<api.AnalyticsDetailResponse>(stockDetailResponseJson()),
        pageIndex: 0,
      );
      final item = page.page.items.single;
      expect(item.kind, api.DetailKind.stock);
      expect(item.productCode, 'P-9');
      expect(item.warehouse, 2);
      expect(item.quantity, '12.0000');
      expect(item.figures!.values['reorder_point'], '20.0000');
      expect(item.figures!.values['stock_value'], isNull);
    });
  });

  group('receivables detail (spec 088)', () {
    DetailPage page() => mapDetailPage(
      _wire<api.AnalyticsDetailResponse>(receivablesDetailResponseJson()),
      pageIndex: 0,
    );

    test('the page keeps its items and the Saldo sum', () {
      final p = page();
      expect(p.sums, {'amount': '4709.50'});
      expect(p.page.items, hasLength(3));
      expect(p.page.items.first.kind, api.DetailKind.receivables);
    });

    test('an overdue order: balance from amount, figures read', () {
      final row = mapReceivableOrderRow(page().page.items.first);
      expect(row.id, 344062);
      expect(row.documentId, 344062);
      expect(row.folio, '20489');
      expect(row.facility, 51);
      expect(row.customer, 4);
      expect(row.customerName, 'Constructora Rivera');
      expect(row.salesperson, 1);
      expect(row.balance, '3199.00');
      expect(row.dueDate, DateTime(2026, 11, 9, 14, 8, 29));
      expect(row.daysPastDue, 39);
      expect(row.bucket, AgingBucket.b31_60);
      expect(row.dueBucket, DueBucket.overdue);
    });

    test('a current order, not yet due', () {
      final row = mapReceivableOrderRow(page().page.items[1]);
      expect(row.balance, '1500.50');
      expect(row.daysPastDue, -7);
      expect(row.bucket, AgingBucket.current);
      expect(row.dueBucket, DueBucket.d1_7);
    });

    test('missing figures stay null, never zero', () {
      final row = mapReceivableOrderRow(page().page.items.last);
      expect(row.balance, '10.00');
      expect(row.dueDate, isNull);
      expect(row.daysPastDue, isNull);
      expect(row.bucket, isNull);
      expect(row.dueBucket, isNull);
    });

    test('the domain fixture matches the wire page', () {
      expect(receivablesDetailPageFixture().page.items, page().page.items);
    });
  });

  group('export', () {
    test('maps each status and format', () {
      for (final s in ['pending', 'running', 'ready', 'failed']) {
        for (final f in ['xlsx', 'pdf', 'csv']) {
          final job = mapExportJob(
            _wire<api.AnalyticsExportResponse>(
              exportResponseJson(status: s, format: f),
            ),
            title: 't',
            filename: 'f',
          );
          expect(job.status.name, s);
          expect(job.format.name, f);
          expect(job.title, 't');
        }
      }
    });

    test('row count and expiry carry through, absent stays null', () {
      final ready = mapExportJob(
        _wire<api.AnalyticsExportResponse>(exportResponseJson()),
      );
      expect(ready.id, 42);
      expect(ready.rowCount, 41);
      expect(
        ready.expiryTime!.isAtSameMomentAs(DateTime.utc(2026, 12, 17, 10)),
        isTrue,
      );
      final pending = mapExportJob(
        _wire<api.AnalyticsExportResponse>(
          exportResponseJson(status: 'pending', rowCount: null, expiry: null),
        ),
      );
      expect(pending.status, ExportJobStatus.pending);
      expect(pending.rowCount, isNull);
      expect(pending.expiryTime, isNull);
      expect(pending.downloaded, isFalse);
    });
  });

  group('fixtures', () {
    test('every family has a dashboard fixture', () {
      for (final f in AnalyticsFamily.values) {
        expect(familyDashboardFixture(f).family, f);
      }
      expect(
        familyDashboardFixture(AnalyticsFamily.payables).hasSection,
        isFalse,
      );
    });
  });

  group('KPI drill (R16)', () {
    KpiFigure kpi(String key, Map<String, Object?> drill) => mapKpi(
      _wire<api.AnalyticsKpi>({
        'key': key,
        'value': '1.00',
        'sparkline': <Object?>[],
        'drill': drill,
      }),
    );

    test('a KPI with a comparison: one measure, its own dates as a custom '
        'period, no dimensions', () {
      final d = kpi('net_sales', {
        'measures': ['net_sales'],
        'start': '2026-12-01',
        'end': '2026-12-16',
        'comparison': 'previous_period',
        'vat': 'excluded',
      }).drill!;
      expect(d.measures, [api.MeasureKey.netSales]);
      expect(d.dimensions, isEmpty);
      expect(
        d.period,
        CustomPeriod(DateTime(2026, 12, 1), DateTime(2026, 12, 16)),
      );
      expect(d.facility, isNull);
      expect(d.comparison, ExploreComparison.previous);
      expect(d.vatIncluded, isFalse);
    });

    test('last year, a facility and VAT included are kept', () {
      final d = kpi('margin_pct', {
        'measures': ['margin_pct'],
        'start': '2026-11-01',
        'end': '2026-11-30',
        'facility': 3,
        'comparison': 'same_period_last_year',
        'vat': 'included',
      }).drill!;
      expect(d.measures, [api.MeasureKey.marginPct]);
      expect(d.facility, 3);
      expect(d.comparison, ExploreComparison.lastYear);
      expect(d.vatIncluded, isTrue);
    });

    test('a drill without a comparison maps to none', () {
      final d = kpi('stock_value', {
        'measures': ['stock_value'],
        'start': '2026-12-16',
        'end': '2026-12-16',
      }).drill!;
      expect(d.comparison, ExploreComparison.none);
    });

    test('collected_today keeps its own day, not the dashboard period', () {
      final d = kpi('collected_today', {
        'measures': ['collected'],
        'start': '2026-12-16',
        'end': '2026-12-16',
        'comparison': 'previous_period',
      }).drill!;
      expect(d.measures, [api.MeasureKey.collected]);
      expect(
        d.period,
        CustomPeriod(DateTime(2026, 12, 16), DateTime(2026, 12, 16)),
      );
    });

    test('a drill with no measure is null', () {
      expect(
        kpi('net_sales', {
          'measures': <String>[],
          'start': '2026-12-01',
          'end': '2026-12-16',
        }).drill,
        isNull,
      );
    });

    test('the dashboard fixture KPIs carry their drills', () {
      final d = mapFamilyDashboard(AnalyticsFamily.sales, _dash());
      expect(d.kpis.first.drill!.measures, [api.MeasureKey.netSales]);
      expect(d.kpis.last.drill!.measures, [api.MeasureKey.marginPct]);
    });
  });
}
