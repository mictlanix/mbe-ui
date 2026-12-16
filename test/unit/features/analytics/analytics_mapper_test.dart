import 'package:built_value/serializer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/features/analytics/data/analytics_mapper.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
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
      expect(donut.data.rows.single.label, 'Centro');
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
      final units = mapMeasureUnits(
        _wire<api.AnalyticsCatalogResponse>(catalogResponseJson()),
      );
      expect(units, {
        'net_sales': MeasureUnit.money,
        'orders': MeasureUnit.count,
        'margin_pct': MeasureUnit.ratio,
        'dso': MeasureUnit.days,
        'on_hand': MeasureUnit.unknown,
      });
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
}
