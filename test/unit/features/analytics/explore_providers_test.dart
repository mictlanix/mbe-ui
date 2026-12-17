import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/data/explore_definition_store.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_providers.dart';

import 'analytics_fixtures.dart';
import 'fake_analytics_repository.dart';

final _today = DateTime(2026, 12, 17);

void main() {
  late FakeAnalyticsRepository repository;
  late SharedPreferences prefs;
  late ExploreDefinitionStore store;

  setUp(() async {
    repository = FakeAnalyticsRepository();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = ExploreDefinitionStore(prefs, 'u1');
  });

  ProviderContainer container({
    AccountsScope scope = const WideAccountsScope(),
  }) {
    final c = ProviderContainer(
      // Riverpod retries a failed provider by default; a test wants the failure.
      retry: (_, _) => null,
      overrides: [
        analyticsRepositoryProvider.overrideWithValue(repository),
        sessionKeyProvider.overrideWithValue('s'),
        analyticsTodayProvider.overrideWithValue(_today),
        accountsScopeProvider.overrideWithValue(scope),
        exploreDefinitionStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<ExploreStart> start(ProviderContainer c, ListQuery query) {
    final provider = exploreDefinitionProvider(query);
    c.listen(provider, (_, _) {});
    return c.read(provider.future);
  }

  group('exploreDefinitionProvider', () {
    test('no address and nothing remembered: net sales by month, '
        'Este mes, previous period', () async {
      final s = await start(container(), const ListQuery());
      expect(s.fromStore, isFalse);
      expect(s.notes, isEmpty);
      expect(s.definition.measures, [api.MeasureKey.netSales]);
      expect(s.definition.dimensions, [api.DimensionKey.date]);
      expect(s.definition.grain, api.Grain.month);
      expect(s.definition.period, const PresetPeriod(PeriodPreset.thisMonth));
      expect(s.definition.comparison, ExploreComparison.previous);
    });

    test(
      'the remembered definition opens when the address has no measure',
      () async {
        const remembered = ExploreDefinition(
          measures: [api.MeasureKey.grossSales],
          dimensions: [api.DimensionKey.salesperson],
          top: 5,
        );
        await store.write(remembered);
        final s = await start(
          container(),
          const ListQuery(
            facets: {
              'vs': ['ly'],
            },
          ),
        );
        expect(s.fromStore, isTrue);
        expect(s.definition, remembered);
      },
    );

    test('the address wins over the remembered definition', () async {
      await store.write(
        const ExploreDefinition(measures: [api.MeasureKey.grossSales]),
      );
      final s = await start(
        container(),
        const ListQuery(
          facets: {
            'm': ['orders', 'stock_value_x'],
            'd': ['salesperson'],
          },
        ),
      );
      expect(s.fromStore, isFalse);
      expect(s.definition.measures, [api.MeasureKey.orders]);
      expect(s.definition.dimensions, [api.DimensionKey.salesperson]);
    });

    test(
      'a measure the catalog does not offer is dropped with a note',
      () async {
        repository.catalogResult = ExploreCatalog(
          measures: [
            for (final m in catalogFixture().measures)
              if (m.key != api.MeasureKey.grossSales) m,
          ],
          dimensions: catalogFixture().dimensions,
        );
        final s = await start(
          container(),
          const ListQuery(
            facets: {
              'm': ['net_sales', 'gross_sales'],
            },
          ),
        );
        expect(s.definition.measures, [api.MeasureKey.netSales]);
        expect(s.notes, [const DefinitionNote.droppedMeasures(1)]);
      },
    );

    test('a remembered definition left with no measure falls back to the '
        'default', () async {
      await store.write(
        const ExploreDefinition(measures: [api.MeasureKey.grossSales]),
      );
      repository.catalogResult = ExploreCatalog(
        measures: [
          for (final m in catalogFixture().measures)
            if (m.key != api.MeasureKey.grossSales) m,
        ],
        dimensions: catalogFixture().dimensions,
      );
      final s = await start(container(), const ListQuery());
      expect(s.fromStore, isFalse);
      expect(s.definition.measures, [api.MeasureKey.netSales]);
    });

    test(
      'without sales: the first catalog measure, by date when it applies',
      () async {
        final fixture = catalogFixture();
        repository.catalogResult = ExploreCatalog(
          measures: [
            for (final m in fixture.measures)
              if (m.family == api.Family.payments) m,
          ],
          dimensions: fixture.dimensions,
        );
        final first = repository.catalogResult.measures.first;
        final s = await start(container(), const ListQuery());
        expect(s.definition.measures, [first.key]);
        expect(
          s.definition.dimensions,
          first.dimensions.contains(api.DimensionKey.date)
              ? [api.DimensionKey.date]
              : isEmpty,
        );
      },
    );

    test(
      'without sales: no date dimension when the first measure rejects it',
      () async {
        repository.catalogResult = ExploreCatalog(
          measures: const [
            CatalogMeasure(
              key: api.MeasureKey.onHand,
              fallbackLabel: 'On hand',
              unit: MeasureUnit.quantity,
              family: api.Family.inventory,
              dimensions: {api.DimensionKey.warehouse},
            ),
          ],
          dimensions: catalogFixture().dimensions,
        );
        final s = await start(container(), const ListQuery());
        expect(s.definition.measures, [api.MeasureKey.onHand]);
        expect(s.definition.dimensions, isEmpty);
      },
    );

    test('an empty catalog gives no measure', () async {
      repository.catalogResult = const ExploreCatalog();
      final s = await start(container(), const ListQuery());
      expect(s.definition.measures, isEmpty);
    });
  });

  group('exploreRequestProvider', () {
    const def = ExploreDefinition(
      measures: [api.MeasureKey.netSales],
      facility: 9,
    );

    Future<api.AnalyticsQueryRequest?> request(
      ProviderContainer c,
      ExploreDefinition d,
    ) {
      final provider = exploreRequestProvider(d);
      c.listen(provider, (_, _) {});
      return c.read(provider.future);
    }

    test('a wide user sends the chosen facility', () async {
      expect((await request(container(), def))!.facility, 9);
    });

    test('a scoped user always sends their own', () async {
      final c = container(scope: const ScopedAccountsScope(51));
      expect((await request(c, def))!.facility, 51);
    });

    test('nothing for a user with no facility or no measure', () async {
      final c = container(scope: const NoFacilityScope());
      expect(await request(c, def), isNull);
      expect(await request(container(), const ExploreDefinition()), isNull);
    });
  });

  group('exploreResultProvider', () {
    api.AnalyticsQueryRequest req(int top) => const ExploreDefinition(
      measures: [api.MeasureKey.netSales],
    ).copyWith(top: top).toRequest(_today, const WideAccountsScope())!;

    test('a superseded request is dropped: only the latest result is '
        'observed', () async {
      final first = Completer<ExploreResult>();
      final second = exploreResultFixture(comparison: false);
      final firstResult = exploreResultFixture();
      repository.queryHandler = (r) =>
          r.top == 1 ? first.future : Future.value(second);
      final c = container();

      final seen = <ExploreResult>[];
      final a = c.listen(exploreResultProvider(req(1)), (_, next) {
        if (next.hasValue) seen.add(next.requireValue);
      });
      // The definition changes: the screen now watches only the new key.
      a.close();
      c.listen(exploreResultProvider(req(2)), (_, next) {
        if (next.hasValue) seen.add(next.requireValue);
      });
      await c.read(exploreResultProvider(req(2)).future);
      await Future<void>.delayed(Duration.zero);
      expect(c.exists(exploreResultProvider(req(1))), isFalse);

      first.complete(firstResult);
      await Future<void>.delayed(Duration.zero);
      expect(seen, [second]);
      expect(repository.queryCalls.map((r) => r.top), [1, 2]);
    });
  });

  // testWidgets runs in flutter_test's fakeAsync zone; pump moves its clock
  // (fake_async is not a direct dependency, as in export_tracker_test).
  group('Debouncer', () {
    testWidgets('runs only the last action, 400 ms after the last call', (
      tester,
    ) async {
      final d = Debouncer();
      final runs = <int>[];
      d(() => runs.add(1));
      await tester.pump(const Duration(milliseconds: 300));
      d(() => runs.add(2));
      await tester.pump(const Duration(milliseconds: 399));
      expect(runs, isEmpty);
      expect(d.isPending, isTrue);
      await tester.pump(const Duration(milliseconds: 1));
      expect(runs, [2]);
      expect(d.isPending, isFalse);
    });

    testWidgets('flush runs the waiting action now; cancel drops it', (
      tester,
    ) async {
      final d = Debouncer();
      final runs = <int>[];
      d(() => runs.add(1));
      d.flush();
      expect(runs, [1]);
      await tester.pump(kExploreDebounce);
      expect(runs, [1]);

      d(() => runs.add(2));
      d.dispose();
      await tester.pump(kExploreDebounce);
      expect(runs, [1]);
      d.flush();
      expect(runs, [1]);
    });
  });
}
