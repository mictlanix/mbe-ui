import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/view_run.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/range_period.dart';
import 'package:mbe_ui/features/analytics/domain/saved_view_target.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';

DateTime d(int y, int m, int day) => DateTime(y, m, day);

final today = d(2026, 12, 21);
const wide = WideAccountsScope();
const scoped = ScopedAccountsScope(3);

ExploreDefinition report() => ExploreDefinition(
  period: const PresetPeriod(PeriodPreset.lastMonth),
  facility: 5,
  comparison: ExploreComparison.lastYear,
  measures: const [api.MeasureKey.netSales, api.MeasureKey.grossSales],
  dimensions: const [api.DimensionKey.salesperson],
  filters: const [
    ExploreFilter(dimension: api.DimensionKey.customer, value: '7'),
    ExploreFilter(dimension: api.DimensionKey.customer, value: '9'),
  ],
  top: 5,
  vatIncluded: true,
  sort: const ExploreSort(key: 'net_sales', descending: true),
);

SavedView view(SavedViewTarget t, {int id = 1}) => SavedView(
  id: id,
  name: 'qa092',
  kind: t.kind,
  owner: 'admin',
  definition: t.definition,
  period: t.period,
  modifiedAt: today,
);

void main() {
  group('saving: definitions carry no dates', () {
    test('report', () {
      final t = ReportTarget.from(report(), today: today, scope: wide)!;
      expect(t.kind, SavedViewKind.report);
      expect(t.definition.keys, isNot(contains('start')));
      expect(t.definition.keys, isNot(contains('end')));
      expect(t.definition['facility'], 5);
      expect(t.period.key, ViewPeriodKey.lastMonth);
    });

    test('dashboard keeps facility and comparison', () {
      final t = DashboardTarget.from(
        const DashboardChoice(
          comparison: DashboardComparison.samePeriodLastYear,
          facilityId: 5,
        ),
        scope: wide,
      )!;
      expect(t.definition, {
        'facility': 5,
        'comparison': 'same_period_last_year',
      });
      expect(t.period.key, ViewPeriodKey.thisMonth);
    });

    test('detail drops dates and paging', () {
      final t = DetailTarget.from(
        DetailQuery(
          kind: api.DetailKind.values.first,
          start: d(2026, 11, 1),
          end: d(2026, 11, 30),
          facilityId: 5,
          pageIndex: 3,
        ),
        scope: wide,
        today: today,
      )!;
      for (final k in ['start', 'end', 'skip', 'limit']) {
        expect(t.definition.keys, isNot(contains(k)));
      }
      expect(t.definition['facility'], 5);
      // 1-30 November is exactly "Mes pasado" on 21 December.
      expect(t.period.key, ViewPeriodKey.lastMonth);
    });

    test('a range that matches no preset keeps its dates', () {
      final t = DetailTarget.from(
        DetailQuery(
          kind: api.DetailKind.values.first,
          start: d(2026, 11, 2),
          end: d(2026, 11, 30),
        ),
        scope: wide,
        today: today,
      )!;
      expect(t.period.key, ViewPeriodKey.fixed);
      expect(t.period.start, d(2026, 11, 2));
      expect(t.period.end, d(2026, 11, 30));
    });

    test('customer keeps the customer and facility', () {
      final t = CustomerTarget.from(
        Customer360Query(
          customerId: 1,
          start: d(2026, 1, 1),
          end: d(2026, 12, 21),
          period: RangePeriod.year,
          facilityId: 5,
        ),
        scope: wide,
        today: today,
      )!;
      expect(t.definition, {'customer': 1, 'facility': 5});
      expect(t.period.key, ViewPeriodKey.thisYear);
    });

    test('customer: the last 12 months keep their dates in December, never '
        'this year (#564)', () {
      final t = CustomerTarget.from(
        Customer360Query(
          customerId: 1,
          start: d(2026, 1, 1),
          end: d(2026, 12, 21),
        ),
        scope: wide,
        today: today,
      )!;
      expect(t.period.key, ViewPeriodKey.fixed);
      expect(t.period.start, d(2026, 1, 1));
      expect(t.period.end, d(2026, 12, 21));
    });

    test('customer: a this-year view opens on Este año in December (#564)', () {
      final t = CustomerTarget.from(
        Customer360Query(
          customerId: 1,
          start: d(2026, 1, 1),
          end: d(2026, 12, 21),
          period: RangePeriod.year,
        ),
        scope: wide,
        today: today,
      )!;
      final uri = SavedViewTarget.openUri(
        view(t),
        ViewRun(start: d(2026, 1, 1), end: d(2026, 12, 21)),
        today,
      );
      expect(uri.queryParameters['period'], 'this-year');
    });
  });

  group('a scoped user', () {
    test('leaves the facility out of every kind', () {
      expect(
        ReportTarget.from(report(), today: today, scope: scoped)!.definition,
        isNot(contains('facility')),
      );
      expect(
        DashboardTarget.from(
          const DashboardChoice(facilityId: 5),
          scope: scoped,
        )!.definition.keys,
        isNot(contains('facility')),
      );
      expect(
        CustomerTarget.from(
          Customer360Query(
            customerId: 1,
            start: d(2026, 1, 1),
            end: d(2026, 2, 1),
            facilityId: 5,
          ),
          scope: scoped,
          today: today,
        )!.definition.keys,
        isNot(contains('facility')),
      );
    });

    test('with no facility has nothing to save', () {
      const none = NoFacilityScope();
      expect(ReportTarget.from(report(), today: today, scope: none), isNull);
      expect(
        DashboardTarget.from(const DashboardChoice(), scope: none),
        isNull,
      );
    });
  });

  group('round trip', () {
    test('an Explorar report survives the stored definition', () {
      final original = report();
      final t = ReportTarget.from(original, today: today, scope: wide)!;
      final request = appSerializers.deserializeWith(
        api.AnalyticsQueryRequest.serializer,
        {...t.definition, 'start': '2026-11-01', 'end': '2026-11-30'},
      )!;
      final back = ExploreDefinition.fromRequest(request);
      expect(
        back,
        original
            .copyWith(period: CustomPeriod(d(2026, 11, 1), d(2026, 11, 30)))
            .normalized(),
      );
    });

    test('a report by day keeps its grain and no comparison', () {
      final original = ExploreDefinition(
        period: const PresetPeriod(PeriodPreset.thisMonth),
        comparison: ExploreComparison.none,
        measures: const [api.MeasureKey.netSales],
        dimensions: const [api.DimensionKey.date],
        grain: api.Grain.day,
      );
      final t = ReportTarget.from(original, today: today, scope: wide)!;
      final request = appSerializers.deserializeWith(
        api.AnalyticsQueryRequest.serializer,
        {...t.definition, 'start': '2026-12-01', 'end': '2026-12-21'},
      )!;
      final back = ExploreDefinition.fromRequest(request);
      expect(back.grain, api.Grain.day);
      expect(back.comparison, ExploreComparison.none);
      expect(back.dimensions, [api.DimensionKey.date]);
    });
  });

  group('opening', () {
    test('a report opens Explorar on the run\'s dates', () {
      final t = ReportTarget.from(report(), today: today, scope: wide)!;
      final request = appSerializers.deserializeWith(
        api.AnalyticsQueryRequest.serializer,
        {...t.definition, 'start': '2026-11-01', 'end': '2026-11-30'},
      )!;
      final uri = SavedViewTarget.openUri(
        view(t),
        ViewRun(query: request),
        today,
      );
      expect(uri.path, analyticsExplorePath);
      final q = ListQuery.fromUri(uri);
      expect(q.facet('from'), '2026-11-01');
      expect(q.facet('to'), '2026-11-30');
      expect(q.facet('period'), 'custom');
    });

    test('a report reopens with its screen settings (mbe-api#400)', () {
      final original = report().copyWith(
        view: ExploreView.table,
        showOthers: false,
        needs: {NeedChoice.customer},
      );
      final t = ReportTarget.from(original, today: today, scope: wide)!;
      expect(t.presentation, {
        'show': 'table',
        'others': '0',
        'need': 'customer',
      });
      final run = ViewRun(query: original.toRequest(today, wide));
      ExploreDefinition open(Map<String, Object?>? presentation) =>
          ExploreDefinition.fromQuery(
            ListQuery.fromUri(
              SavedViewTarget.openUri(
                view(t).copyWith(presentation: presentation),
                run,
                today,
              ),
            ),
            null,
            today,
          ).$1;
      final back = open(t.presentation);
      expect(back.view, ExploreView.table);
      expect(back.showOthers, isFalse);
      expect(back.needs, {NeedChoice.customer});

      // Saved before, or by something else: the defaults.
      for (final other in [
        null,
        {'show': 3, 'x': 'y'},
        {'show': 'pie'},
      ]) {
        expect(open(other).view, ExploreView.chartAndTable);
        expect(open(other).showOthers, isTrue);
      }
      // All defaults: nothing to keep.
      expect(
        ReportTarget.from(report(), today: today, scope: wide)!.presentation,
        isNull,
      );
    });

    test('a dashboard opens the Tablero on the run\'s dates', () {
      final t = DashboardTarget.from(
        const DashboardChoice(
          comparison: DashboardComparison.samePeriodLastYear,
          facilityId: 5,
        ),
        scope: wide,
      )!;
      final uri = SavedViewTarget.openUri(
        view(t),
        ViewRun(
          start: d(2026, 12, 1),
          end: d(2026, 12, 21),
          comparison: DashboardComparison.samePeriodLastYear,
          facility: 5,
        ),
        today,
      );
      expect(uri.path, analyticsPath);
      final choice = DashboardChoice.fromQuery(ListQuery.fromUri(uri));
      expect(choice.period, CustomPeriod(d(2026, 12, 1), d(2026, 12, 21)));
      expect(choice.comparison, DashboardComparison.samePeriodLastYear);
      expect(choice.facilityId, 5);
    });

    test('a detail view opens on the run\'s dates, first page', () {
      final t = DetailTarget.from(
        DetailQuery(
          kind: api.DetailKind.values.first,
          start: d(2026, 11, 1),
          end: d(2026, 11, 30),
          facilityId: 5,
          pageIndex: 4,
        ),
        scope: wide,
        today: today,
      )!;
      final relative = view(
        t,
      ).copyWith(period: const ViewPeriod(key: ViewPeriodKey.lastMonth));
      final uri = SavedViewTarget.openUri(
        relative,
        ViewRun(start: d(2026, 11, 1), end: d(2026, 11, 30)),
        today,
      );
      expect(uri.path, analyticsDetailPath);
      final query = DetailQuery.fromUri(uri)!;
      expect(query.start, d(2026, 11, 1));
      expect(query.end, d(2026, 11, 30));
      expect(query.pageIndex, 0);
      expect(query.facilityId, 5);
      expect(query.kind, api.DetailKind.values.first);
    });

    test('a customer view opens Cliente 360 on the run\'s dates', () {
      final t = CustomerTarget.from(
        Customer360Query(
          customerId: 12,
          start: d(2026, 1, 1),
          end: d(2026, 12, 1),
          facilityId: 5,
        ),
        scope: wide,
        today: today,
      )!;
      final uri = SavedViewTarget.openUri(
        view(t),
        ViewRun(start: d(2026, 1, 1), end: d(2026, 12, 21)),
        today,
      );
      expect(uri.path, '$analyticsCustomersPath/12');
      final q = Customer360Query.fromQuery(ListQuery.fromUri(uri), 12, today);
      expect(q.start, d(2026, 1, 1));
      expect(q.end, d(2026, 12, 21));
      expect(q.facilityId, 5);
    });
  });
}
