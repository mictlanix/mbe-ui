import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';

final _today = DateTime(2026, 12, 17);
const _allDims = {
  api.DimensionKey.date,
  api.DimensionKey.weekday,
  api.DimensionKey.hour,
  api.DimensionKey.product,
  api.DimensionKey.customer,
  api.DimensionKey.facility,
};

CatalogMeasure _m(
  api.MeasureKey key, {
  api.Family family = api.Family.sales,
  Set<api.DimensionKey> dims = _allDims,
}) => CatalogMeasure(
  key: key,
  fallbackLabel: key.name,
  unit: MeasureUnit.money,
  family: family,
  dimensions: dims,
);

final _catalog = ExploreCatalog(
  measures: [
    _m(api.MeasureKey.netSales),
    _m(api.MeasureKey.grossMargin),
    _m(api.MeasureKey.marginPct),
    _m(api.MeasureKey.costCoverage),
    _m(api.MeasureKey.units),
    _m(
      api.MeasureKey.onHand,
      family: api.Family.inventory,
      dims: {api.DimensionKey.product, api.DimensionKey.facility},
    ),
  ],
  dimensions: {
    for (final d in _allDims)
      d: CatalogDimension(
        key: d,
        fallbackLabel: d.name,
        grains: d == api.DimensionKey.date ? api.Grain.values.toList() : [],
      ),
  },
);

ListQuery _q(Map<String, List<String>> facets) => ListQuery(facets: facets);

(ExploreDefinition, List<DefinitionNote>) _decode(
  Map<String, List<String>> facets, [
  ExploreCatalog? catalog,
]) => ExploreDefinition.fromQuery(_q(facets), catalog, _today);

ExploreDefinition _def({
  List<api.MeasureKey> measures = const [api.MeasureKey.netSales],
  List<api.DimensionKey> dimensions = const [],
}) => ExploreDefinition(measures: measures, dimensions: dimensions);

void main() {
  group('codec', () {
    test('a full definition survives toQuery and fromQuery', () {
      final def = ExploreDefinition(
        period: CustomPeriod(DateTime(2026, 1, 1), DateTime(2026, 3, 31)),
        facility: 4,
        comparison: ExploreComparison.lastYear,
        measures: const [api.MeasureKey.netSales, api.MeasureKey.units],
        dimensions: const [api.DimensionKey.date, api.DimensionKey.product],
        grain: api.Grain.week,
        filters: const [
          ExploreFilter(dimension: api.DimensionKey.customer, value: '7'),
          ExploreFilter(dimension: api.DimensionKey.customer, value: '9'),
        ],
        top: 10,
        showOthers: false,
        vatIncluded: true,
        sort: const ExploreSort(key: 'net_sales', descending: true),
        view: ExploreView.table,
        needs: const {NeedChoice.customer, NeedChoice.salesperson},
      );
      final (back, notes) = _decode(def.toQuery().facets);
      expect(back, def);
      expect(notes, isEmpty);
    });

    test('a definition remembered with the Spanish names is still read '
        '(#526)', () {
      final (def, notes) = ExploreDefinition.fromJson(
        {
          'period': ['año'],
          'm': ['on_hand'],
          'd': ['warehouse'],
          'otros': ['0'],
          'vel': ['60'],
          'vista': ['tabla'],
        },
        null,
        _today,
      );
      expect(notes, isEmpty);
      expect(
        def,
        const ExploreDefinition(
          period: PresetPeriod(PeriodPreset.thisYear),
          measures: [api.MeasureKey.onHand],
          dimensions: [api.DimensionKey.warehouse],
          showOthers: false,
          stock: StockOptionsChoice(velocityDays: 60),
          view: ExploreView.table,
        ),
      );
    });

    test('stock options round trip through JSON', () {
      final def = ExploreDefinition(
        measures: const [api.MeasureKey.onHand],
        stock: const StockOptionsChoice(
          velocityDays: 60,
          deadDays: 90,
          slowCoverDays: 200,
          leadDays: 0,
          coverDays: 30,
        ),
      );
      final json = def.toJson();
      expect(ExploreDefinition.fromJson(json, null, _today).$1, def);
      expect(json['dead'], ['90']);
      expect(
        ExploreDefinition.fromJson('nonsense', null, _today).$1,
        const ExploreDefinition(),
      );
    });

    test('defaults are left out of the address', () {
      expect(const ExploreDefinition().toQuery().facets, isEmpty);
      expect(_def(dimensions: const [api.DimensionKey.date]).toQuery().facets, {
        'm': ['net_sales'],
        'd': ['date'],
      });
    });

    test('the grain is written only with date and only when not month', () {
      final withDate = _def(
        dimensions: const [api.DimensionKey.date],
      ).copyWith(grain: api.Grain.day);
      expect(withDate.toQuery().facet('g'), 'day');
      final noDate = _def().copyWith(grain: api.Grain.day).normalized();
      expect(noDate.grain, api.Grain.month);
      expect(noDate.toQuery().facet('g'), isNull);
    });

    test('keys use the documented names', () {
      final q = _def(dimensions: const [api.DimensionKey.product])
          .copyWith(
            comparison: ExploreComparison.none,
            vatIncluded: true,
            showOthers: false,
            top: 5,
            view: ExploreView.heatmap,
            sort: const ExploreSort(key: 'product'),
          )
          .toQuery();
      expect(q.facet('vs'), 'none');
      expect(q.facet('vat'), '1');
      expect(q.facet('others'), '0');
      expect(q.facet('top'), '5');
      expect(q.facet('show'), 'heatmap');
      expect(q.facet('sort'), 'product');
    });

    test('unknown keys and values are ignored silently', () {
      final (def, notes) = _decode({
        'zzz': ['1'],
        'm': ['net_sales', 'no_such_measure', 'net_sales'],
        'd': ['nope'],
        'show': ['weird'],
        'need': ['customer|stranger'],
        'top': ['0'],
        'sort': ['-units'],
        'velocity': ['5'],
      });
      expect(def.measures, [api.MeasureKey.netSales]);
      expect(def.dimensions, isEmpty);
      expect(def.view, ExploreView.chartAndTable);
      expect(def.needs, {NeedChoice.customer});
      expect(def.top, isNull);
      expect(def.sort, isNull);
      expect(def.stock.velocityDays, isNull);
      expect(notes, isEmpty);
    });

    test('a sort naming a chosen dimension is kept', () {
      final (def, _) = _decode({
        'm': ['net_sales'],
        'd': ['product'],
        'sort': ['-product'],
      });
      expect(def.sort, const ExploreSort(key: 'product', descending: true));
    });
  });

  group('against the catalog', () {
    test('measures the catalog lacks are dropped with one note', () {
      final small = ExploreCatalog(
        measures: [_m(api.MeasureKey.netSales)],
        dimensions: _catalog.dimensions,
      );
      final (def, notes) = _decode({
        'm': ['net_sales', 'units', 'gross_margin'],
      }, small);
      expect(def.measures, [api.MeasureKey.netSales]);
      expect(notes, [const DefinitionNote.droppedMeasures(2)]);
    });

    test('a dimension a remaining measure rejects is dropped with a note', () {
      final (def, notes) = _decode({
        'm': ['net_sales', 'on_hand'],
        'd': ['date', 'product', 'customer'],
        'f': ['customer:7', 'product:3'],
      }, _catalog);
      expect(def.dimensions, [api.DimensionKey.product]);
      expect(notes, [
        const DefinitionNote.droppedDimensions(2),
        const DefinitionNote.droppedFilters(1),
      ]);
      expect(def.filters.map((f) => f.dimension), [api.DimensionKey.product]);
    });

    test('removing a measure drops the sort and filters that lose meaning', () {
      final def = ExploreDefinition(
        measures: const [api.MeasureKey.netSales, api.MeasureKey.onHand],
        sort: const ExploreSort(key: 'on_hand'),
        filters: const [
          ExploreFilter(dimension: api.DimensionKey.product, value: '1'),
        ],
      );
      final next = def.removeMeasure(api.MeasureKey.onHand, _catalog);
      expect(next.sort, isNull);
      expect(next.filters, hasLength(1));
    });

    test('stock options are cleared without an inventory measure', () {
      final def = ExploreDefinition(
        measures: const [api.MeasureKey.netSales],
        stock: const StockOptionsChoice(velocityDays: 60),
      );
      expect(def.normalized(_catalog).stock.isEmpty, isTrue);
    });
  });

  group('period', () {
    test('a future end and a start before 2025 are clamped with a note', () {
      final (def, notes) = _decode({
        'period': ['custom'],
        'from': ['2024-06-01'],
        'to': ['2027-01-01'],
        'm': ['net_sales'],
      });
      expect(def.period, CustomPeriod(DateTime(2025, 1, 1), _today));
      expect(notes, [const DefinitionNote.clampedPeriod()]);
    });

    test('a period over five years is shortened to the limit', () {
      final (def, notes) = ExploreDefinition.fromQuery(
        _q({
          'period': ['custom'],
          'from': ['2025-01-01'],
          'to': ['2031-01-01'],
        }),
        null,
        DateTime(2031, 12, 17),
      );
      expect(notes, [const DefinitionNote.clampedPeriod()]);
      expect((def.period as CustomPeriod).end, DateTime(2031, 1, 1));
      expect(def.toRequest(_today, const WideAccountsScope()), isNotNull);
    });

    test('a valid period and presets are untouched', () {
      final (def, notes) = _decode({
        'period': ['custom'],
        'from': ['2026-01-01'],
        'to': ['2026-02-01'],
      });
      expect(
        def.period,
        CustomPeriod(DateTime(2026, 1, 1), DateTime(2026, 2, 1)),
      );
      expect(notes, isEmpty);
      expect(_decode({}).$1.period, const PresetPeriod(PeriodPreset.thisMonth));
    });
  });

  group('address (T030)', () {
    test('an address rebuilds the same request', () {
      final def = ExploreDefinition(
        period: const PresetPeriod(PeriodPreset.lastMonth),
        facility: 4,
        comparison: ExploreComparison.none,
        measures: const [api.MeasureKey.netSales, api.MeasureKey.grossMargin],
        dimensions: const [api.DimensionKey.date, api.DimensionKey.customer],
        grain: api.Grain.week,
        filters: const [
          ExploreFilter(dimension: api.DimensionKey.product, value: '3'),
        ],
        top: 20,
        vatIncluded: true,
        sort: const ExploreSort(key: 'gross_margin', descending: true),
      );
      final (back, notes) = _decode(def.toQuery().facets, _catalog);
      expect(notes, isEmpty);
      expect(
        back.toRequest(_today, const WideAccountsScope(), catalog: _catalog),
        def.toRequest(_today, const WideAccountsScope(), catalog: _catalog),
      );
    });

    test('a sales-only catalog drops the measure and the dimension it does '
        'not offer, noting both, and keeps the rest', () {
      final salesOnly = ExploreCatalog(
        measures: [_m(api.MeasureKey.netSales)],
        dimensions: {
          for (final e in _catalog.dimensions.entries)
            if (e.key != api.DimensionKey.facility) e.key: e.value,
        },
      );
      final (def, notes) = _decode({
        'm': ['gross_margin', 'net_sales'],
        'd': ['facility', 'customer'],
        'top': ['5'],
      }, salesOnly);
      expect(def.measures, [api.MeasureKey.netSales]);
      expect(def.dimensions, [api.DimensionKey.customer]);
      expect(def.top, 5);
      expect(notes, [
        const DefinitionNote.droppedMeasures(1),
        const DefinitionNote.droppedDimensions(1),
      ]);
    });

    test('a period wholly in the future is clamped to today', () {
      final (def, notes) = _decode({
        'period': ['custom'],
        'from': ['2027-03-01'],
        'to': ['2027-04-01'],
        'm': ['net_sales'],
      });
      expect(def.period, CustomPeriod(_today, _today));
      expect(notes, [const DefinitionNote.clampedPeriod()]);
    });

    test('a filter that cannot be used is dropped with a note (#536)', () {
      const kept = ExploreFilter(
        dimension: api.DimensionKey.customer,
        value: '7',
      );
      for (final (reason, f) in [
        ('no colon', 'nocolon'),
        ('unknown dimension', 'bogus:1'),
        ('not in the catalog', 'warehouse:3'),
      ]) {
        final (def, notes) = _decode({
          'm': ['net_sales'],
          'f': [f, 'customer:7'],
        }, _catalog);
        expect(def.filters, [kept], reason: reason);
        expect(notes, [const DefinitionNote.droppedFilters(1)], reason: reason);
      }
    });

    test('a filter a chosen measure rejects is dropped with a note', () {
      final (def, notes) = _decode({
        'm': ['net_sales', 'on_hand'],
        'f': ['customer:7', 'customer:8', 'product:1'],
      }, _catalog);
      expect(def.filters, const [
        ExploreFilter(dimension: api.DimensionKey.product, value: '1'),
      ]);
      expect(notes, [const DefinitionNote.droppedFilters(2)]);
    });

    test('a repeated filter is one filter, without a note', () {
      final (def, notes) = _decode({
        'm': ['net_sales'],
        'f': ['customer:7', 'customer:7'],
      }, _catalog);
      expect(def.filters, hasLength(1));
      expect(notes, isEmpty);
    });

    test('a remembered definition tells only of the filters it lost', () {
      final (def, notes) = ExploreDefinition.fromJson(
        const {
          'm': ['net_sales'],
          'd': ['warehouse'],
          'f': ['warehouse:3'],
        },
        _catalog,
        _today,
      );
      expect(def.measures, [api.MeasureKey.netSales]);
      expect(def.dimensions, isEmpty);
      expect(notes, [const DefinitionNote.droppedFilters(1)]);
    });
  });

  group('limits', () {
    test('the 13th measure is refused', () {
      var def = const ExploreDefinition();
      for (final m in api.MeasureKey.values.take(13)) {
        def = def.addMeasure(m);
      }
      expect(def.measures, hasLength(kMaxExploreMeasures));
      expect(def.addMeasure(api.MeasureKey.values.toList()[20]), same(def));
    });

    test('the 4th dimension is refused', () {
      var def = _def();
      for (final d in [
        api.DimensionKey.date,
        api.DimensionKey.product,
        api.DimensionKey.customer,
        api.DimensionKey.facility,
      ]) {
        def = def.addDimension(d);
      }
      expect(def.dimensions, hasLength(kMaxExploreDimensions));
    });

    test('a rejected dimension cannot be added, a duplicate is ignored', () {
      final def = _def(measures: const [api.MeasureKey.onHand]);
      expect(
        def.addDimension(api.DimensionKey.date, _catalog).dimensions,
        isEmpty,
      );
      final one = def.addDimension(api.DimensionKey.product, _catalog);
      expect(one.addDimension(api.DimensionKey.product), same(one));
    });

    test('a query with 14 measures and 5 dimensions is capped', () {
      final (def, _) = _decode({
        'm': [for (final m in api.MeasureKey.values.take(14)) wireOf(m)],
        'd': [for (final d in api.DimensionKey.values.take(5)) wireOf(d)],
      });
      expect(def.measures, hasLength(12));
      expect(def.dimensions, hasLength(3));
    });

    test('removing date resets the grain', () {
      final def = _def(
        dimensions: const [api.DimensionKey.date],
      ).copyWith(grain: api.Grain.year);
      final next = def.removeDimension(api.DimensionKey.date);
      expect(next.grain, api.Grain.month);
    });

    test('stock bounds', () {
      expect(const StockOptionsChoice(velocityDays: 30).isValid, isTrue);
      expect(const StockOptionsChoice(velocityDays: 366).isValid, isFalse);
      expect(const StockOptionsChoice(deadDays: 100).isValid, isFalse);
      expect(const StockOptionsChoice(slowCoverDays: 731).isValid, isFalse);
      expect(const StockOptionsChoice(leadDays: 121).isValid, isFalse);
      expect(const StockOptionsChoice(coverDays: 0).isValid, isFalse);
    });
  });

  group('chartShape', () {
    test('line for date alone', () {
      expect(
        _def(dimensions: const [api.DimensionKey.date]).chartShape,
        ChartShape.line,
      );
    });
    test('bar for one other dimension', () {
      expect(
        _def(dimensions: const [api.DimensionKey.product]).chartShape,
        ChartShape.bar,
      );
    });
    test('heatmap for weekday x hour with one measure only', () {
      const both = [api.DimensionKey.weekday, api.DimensionKey.hour];
      expect(_def(dimensions: both).chartShape, ChartShape.heatmap);
      expect(
        _def(
          dimensions: both,
          measures: const [api.MeasureKey.netSales, api.MeasureKey.units],
        ).chartShape,
        ChartShape.none,
      );
    });
    test('none otherwise', () {
      expect(_def().chartShape, ChartShape.none);
      expect(
        _def(
          dimensions: const [api.DimensionKey.date, api.DimensionKey.product],
        ).chartShape,
        ChartShape.none,
      );
    });
  });

  group('isRunnable', () {
    test('needs a measure and the filters the needs ask for', () {
      expect(const ExploreDefinition().isRunnable, isFalse);
      final needy = _def().copyWith(needs: {NeedChoice.customer});
      expect(needy.isRunnable, isFalse);
      expect(
        needy
            .copyWith(
              filters: const [
                ExploreFilter(dimension: api.DimensionKey.customer, value: '1'),
              ],
            )
            .isRunnable,
        isTrue,
      );
    });
  });

  group('toRequest', () {
    test('groups filter values per dimension and maps the options', () {
      final def = ExploreDefinition(
        facility: 3,
        measures: const [api.MeasureKey.netSales],
        dimensions: const [api.DimensionKey.date],
        grain: api.Grain.quarter,
        filters: const [
          ExploreFilter(dimension: api.DimensionKey.customer, value: '1'),
          ExploreFilter(dimension: api.DimensionKey.product, value: '5'),
          ExploreFilter(dimension: api.DimensionKey.customer, value: '2'),
        ],
        vatIncluded: true,
        top: 7,
        sort: const ExploreSort(key: 'net_sales', descending: true),
        stock: const StockOptionsChoice(deadDays: 90),
      );
      final r = def.toRequest(_today, const WideAccountsScope())!;
      expect(r.filters!, hasLength(2));
      expect(r.filters!.first.dimension, api.DimensionKey.customer);
      expect(r.filters!.first.values.toList(), ['1', '2']);
      expect(r.vat, api.VatTreatment.included);
      expect(r.grain, api.Grain.quarter);
      expect(r.facility, 3);
      expect(r.top, 7);
      expect(r.sort, '-net_sales');
      expect(
        r.comparison,
        api.AnalyticsQueryRequestComparisonEnum.previousPeriod,
      );
      expect(r.stockOptions!.deadDays, 90);
      expect(r.start.toDateTime(), DateTime(2026, 12, 1));
      expect(r.end.toDateTime(), _today);
    });

    test('empty dates are asked for only when the date is the one dimension '
        '(#533)', () {
      bool? fill(List<api.DimensionKey> dimensions) => ExploreDefinition(
        measures: const [api.MeasureKey.netSales],
        dimensions: dimensions,
      ).toRequest(_today, const WideAccountsScope())!.fillDates;

      expect(fill(const [api.DimensionKey.date]), isTrue);
      expect(
        fill(const [api.DimensionKey.date, api.DimensionKey.product]),
        isFalse,
      );
      expect(fill(const [api.DimensionKey.product]), isFalse);
    });

    group('commission measures (#626)', () {
      const commission = api.MeasureKey.commission;
      const label = ExploreFilter(
        dimension: api.DimensionKey.label,
        value: '1',
        label: 'PLOMERIA',
      );
      const customer = ExploreFilter(
        dimension: api.DimensionKey.customer,
        value: '7',
      );

      test('onlyCommissions: every measure, and at least one', () {
        expect(const ExploreDefinition().onlyCommissions, isFalse);
        expect(_def(measures: const [commission]).onlyCommissions, isTrue);
        expect(
          _def(
            measures: const [commission, api.MeasureKey.netSales],
          ).onlyCommissions,
          isFalse,
        );
      });

      test('changing whose labels they are drops only the label filters', () {
        final sales = _def(
          measures: const [api.MeasureKey.netSales],
        ).copyWith(filters: const [label, customer]);
        expect(sales.addMeasure(api.MeasureKey.orders).filters, [
          label,
          customer,
        ]);
        final emptied = sales.removeMeasure(api.MeasureKey.netSales);
        expect(emptied.filters, [label, customer]);
        expect(emptied.addMeasure(commission).filters, [customer]);

        final commissions = _def(
          measures: const [commission],
        ).copyWith(filters: const [label, customer]);
        expect(commissions.addMeasure(api.MeasureKey.netSales).filters, [
          customer,
        ]);
      });
    });

    test('no comparison and no date leave those fields out', () {
      final r = _def()
          .copyWith(comparison: ExploreComparison.none)
          .toRequest(_today, const WideAccountsScope())!;
      expect(r.comparison, isNull);
      expect(r.grain, isNull);
      expect(r.stockOptions, isNull);
      expect(r.vat, api.VatTreatment.excluded);
    });

    test('a scoped user always sends their own facility', () {
      final r = _def()
          .copyWith(facility: 9)
          .toRequest(_today, const ScopedAccountsScope(2))!;
      expect(r.facility, 2);
      expect(_def().toRequest(_today, const NoFacilityScope()), isNull);
    });

    test('cost_coverage is added hidden with a margin measure', () {
      final def = _def(measures: const [api.MeasureKey.grossMargin]);
      expect(def.hiddenMeasures(_catalog), [api.MeasureKey.costCoverage]);
      final r = def.toRequest(
        _today,
        const WideAccountsScope(),
        catalog: _catalog,
      )!;
      expect(r.measures.toList(), [
        api.MeasureKey.grossMargin,
        api.MeasureKey.costCoverage,
      ]);
      expect(def.toQuery().facetValues('m'), ['gross_margin']);
      expect(def.hiddenMeasures(null), isEmpty);
    });

    test('cost_coverage is not added at 12 measures or when chosen', () {
      final twelve = _def(
        measures: [
          api.MeasureKey.marginPct,
          ...api.MeasureKey.values
              .where(
                (m) =>
                    m != api.MeasureKey.marginPct &&
                    m != api.MeasureKey.costCoverage,
              )
              .take(11),
        ],
      );
      expect(twelve.measures, hasLength(12));
      expect(twelve.hiddenMeasures(_catalog), isEmpty);
      final chosen = _def(
        measures: const [
          api.MeasureKey.grossMargin,
          api.MeasureKey.costCoverage,
        ],
      );
      expect(chosen.hiddenMeasures(_catalog), isEmpty);
    });

    test('a catalog without cost_coverage adds nothing', () {
      final noCost = ExploreCatalog(
        measures: [_m(api.MeasureKey.grossMargin)],
        dimensions: _catalog.dimensions,
      );
      expect(
        _def(
          measures: const [api.MeasureKey.grossMargin],
        ).hiddenMeasures(noCost),
        isEmpty,
      );
    });
  });
}
