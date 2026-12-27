import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/analytics/data/explore_definition_store.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_value_format.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_definition_panel.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_screen.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// The fixture's own definition: net and gross sales by salesperson.
const _bySalesperson =
    '$analyticsExplorePath?m=net_sales&m=gross_sales'
    '&d=salesperson';

/// A `qa085sales` catalog: sales measures only, nothing sensitive, and only
/// the dimensions sales offer.
ExploreCatalog _salesOnlyCatalog() {
  final full = catalogFixture();
  final measures = [
    for (final m in full.measures)
      if (m.family == api.Family.sales && !m.sensitive) m,
  ];
  final dims = {for (final m in measures) ...m.dimensions};
  return ExploreCatalog(
    measures: measures,
    dimensions: {
      for (final e in full.dimensions.entries)
        if (dims.contains(e.key)) e.key: e.value,
    },
  );
}

/// One row per label, by salesperson, with net sales only.
ExploreResult _rows(List<String> labels) => ExploreResult(
  asOf: DateTime(2026, 12, 16, 10, 42),
  effectiveGrain: api.Grain.month,
  rows: [
    for (final l in labels)
      ExploreRow(
        keys: [
          RowKey(dimension: api.DimensionKey.salesperson, value: l, label: l),
        ],
        values: const {'net_sales': '10.00'},
      ),
  ],
  totals: const ExploreRow(values: {'net_sales': '10.00'}),
);

void main() {
  late AnalyticsHarness harness;
  setUp(() => harness = AnalyticsHarness());

  Future<GoRouter> pump(
    WidgetTester tester,
    String location, {
    Size surface = const Size(1600, 2400),
    User? who,
    Map<String, Object> initialPrefs = const {},
    bool settle = true,
  }) => harness.pumpRouter(
    tester,
    location: location,
    who: who ?? AnalyticsHarness.admin(),
    surface: surface,
    initialPrefs: initialPrefs,
    settle: settle,
    routes: [
      GoRoute(
        path: analyticsExplorePath,
        // The shell gives the screen its Scaffold.
        builder: (_, state) =>
            Scaffold(body: ExploreScreen(query: ListQuery.fromUri(state.uri))),
      ),
    ],
  );

  Uri location(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri;

  api.AnalyticsQueryRequest lastRequest() => harness.repository.queryCalls.last;

  AppLocalizations l10nOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(ExploreScreen)))!;

  Future<void> tap(WidgetTester tester, String k) async {
    await tester.ensureVisible(key(k));
    await tester.tap(key(k));
    await tester.pumpAndSettle();
  }

  /// Taps without settling, so the wait for the last change still runs.
  Future<void> click(WidgetTester tester, String k) async {
    await tester.ensureVisible(key(k));
    await tester.tap(key(k));
    await tester.pump();
  }

  bool exportEnabled(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(key('explore_export')).enabled;

  Finder inTable(Finder f) =>
      find.descendant(of: key('explore_table'), matching: f);

  /// Drops the pumped app so a second pump starts afresh, letting the old
  /// container's scheduled disposals run first.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  bool enabled(WidgetTester tester, String k) =>
      tester.widget<CheckboxListTile>(key(k)).onChanged != null;

  testWidgets('shows the panel beside the result', (tester) async {
    await pump(tester, '$analyticsExplorePath?m=net_sales');

    expect(key('explore_measure_net_sales'), findsOne);
    expect(key('explore_view_table'), findsOne);
    expect(
      tester.getTopLeft(key('explore_view_table')).dx,
      greaterThan(tester.getTopRight(key('explore_measure_net_sales')).dx),
    );
    expect(harness.repository.queryCalls.last.measures, [
      api.MeasureKey.netSales,
    ]);
  });

  testWidgets('the default definition is written to the address once', (
    tester,
  ) async {
    final router = await pump(tester, analyticsExplorePath);

    expect(location(router).queryParametersAll['m'], ['net_sales']);
  });

  testWidgets('a measure change rewrites the address and reloads', (
    tester,
  ) async {
    final router = await pump(tester, '$analyticsExplorePath?m=net_sales');

    await tester.ensureVisible(key('explore_measure_orders'));
    await tester.tap(key('explore_measure_orders'));
    await tester.pumpAndSettle();

    expect(location(router).queryParametersAll['m'], ['net_sales', 'orders']);
    expect(harness.repository.queryCalls.last.measures, [
      api.MeasureKey.netSales,
      api.MeasureKey.orders,
    ]);
  });

  testWidgets('a phone stacks the panel above the result', (tester) async {
    await pump(
      tester,
      '$analyticsExplorePath?m=net_sales',
      surface: AnalyticsHarness.phone,
    );

    expect(tester.takeException(), isNull);
    expect(key('explore_scroll'), findsOne);
  });

  group('panel to request (US1)', () {
    testWidgets('measures by family with Spanish names; search filters', (
      tester,
    ) async {
      await pump(tester, '$analyticsExplorePath?m=net_sales');
      final l10n = l10nOf(tester);

      expect(find.text('Costo y utilidad'), findsOneWidget);
      expect(find.text(l10n.analyticsMeasureNetSales), findsWidgets);
      expect(find.text('EN net_sales'), findsNothing);

      await tester.enterText(key('explore_measure_search'), 'netas');
      await tester.pumpAndSettle();
      expect(key('explore_measure_net_sales'), findsOne);
      expect(key('explore_measure_orders'), findsNothing);
      // Searching sends nothing.
      expect(harness.repository.queryCalls, hasLength(1));
    });

    testWidgets('a dimension and a period change send the matching request', (
      tester,
    ) async {
      final router = await pump(tester, '$analyticsExplorePath?m=net_sales');

      await tap(tester, 'explore_dimension_salesperson');
      expect(lastRequest().dimensions, [api.DimensionKey.salesperson]);
      expect(location(router).queryParametersAll['d'], ['salesperson']);

      await tap(tester, 'explore_period_lastMonth');
      expect(lastRequest().start, api.Date(2026, 11, 1));
      expect(lastRequest().end, api.Date(2026, 11, 30));
      expect(lastRequest().dimensions, [api.DimensionKey.salesperson]);
      expect(location(router).queryParameters['period'], 'last-month');
    });

    testWidgets('at 12 measures the 13th is disabled; at 3 dimensions the '
        '4th', (tester) async {
      final twelve = [
        for (final m in catalogFixture().measures.take(12)) wireOf(m.key),
      ];
      final thirteenth = wireOf(catalogFixture().measures[12].key);
      await pump(
        tester,
        Uri(
          path: analyticsExplorePath,
          queryParameters: {
            'm': [...twelve, thirteenth],
          },
        ).toString(),
      );

      expect(lastRequest().measures, hasLength(12));
      expect(find.text('Máximo 12 medidas'), findsOneWidget);
      expect(enabled(tester, 'explore_measure_$thirteenth'), isFalse);

      await unmount(tester);
      await pump(
        tester,
        '$analyticsExplorePath?m=net_sales'
        '&d=facility&d=product&d=brand&d=label',
      );
      expect(lastRequest().dimensions, [
        api.DimensionKey.facility,
        api.DimensionKey.product,
        api.DimensionKey.brand,
      ]);
      expect(find.text('Máximo 3 dimensiones'), findsOneWidget);
      expect(enabled(tester, 'explore_dimension_label'), isFalse);
    });

    testWidgets('a dimension a chosen measure rejects is disabled with the '
        'reason, and the other way round', (tester) async {
      await pump(tester, '$analyticsExplorePath?m=collected');
      expect(enabled(tester, 'explore_dimension_customer'), isFalse);
      expect(find.textContaining('no se agrupa por «Cliente»'), findsWidgets);

      await tap(tester, 'explore_measure_net_sales');
      await tap(tester, 'explore_measure_collected');
      await tap(tester, 'explore_dimension_customer');
      expect(lastRequest().dimensions, [api.DimensionKey.customer]);
      expect(enabled(tester, 'explore_measure_collected'), isFalse);
    });

    testWidgets('the grain shows only with Fecha, offers the catalog grains '
        'and reaches the request', (tester) async {
      final router = await pump(tester, '$analyticsExplorePath?m=net_sales');
      expect(key('explore_grain'), findsNothing);
      expect(lastRequest().grain, isNull);

      await tap(tester, 'explore_dimension_date');
      for (final g in ['day', 'week', 'month', 'quarter', 'year']) {
        expect(key('explore_grain_$g'), findsOne);
      }
      expect(lastRequest().grain, api.Grain.month);

      await tap(tester, 'explore_grain_week');
      expect(lastRequest().grain, api.Grain.week);
      expect(location(router).queryParameters['g'], 'week');
    });

    testWidgets('top N 1–100 reaches the request after the pause; the Otros '
        'toggle hides the row without asking again', (tester) async {
      final router = await pump(tester, _bySalesperson);
      final calls = harness.repository.queryCalls.length;

      await tester.enterText(key('explore_top'), '101');
      await tester.pump(kExploreTypingDebounce);
      await tester.pumpAndSettle();
      expect(find.text('Escribe un número entre 1 y 100.'), findsOneWidget);
      expect(harness.repository.queryCalls, hasLength(calls));

      await tester.enterText(key('explore_top'), '5');
      await tester.pump(kExploreTypingDebounce);
      await tester.pumpAndSettle();
      expect(lastRequest().top, 5);
      expect(location(router).queryParameters['top'], '5');

      final l10n = l10nOf(tester);
      expect(inTable(find.text(l10n.analyticsOthers)), findsOneWidget);
      final before = harness.repository.queryCalls.length;
      await tap(tester, 'explore_others');
      expect(inTable(find.text(l10n.analyticsOthers)), findsNothing);
      expect(inTable(find.text(l10n.analyticsExploreTotal)), findsOneWidget);
      expect(location(router).queryParameters['others'], '0');
      expect(harness.repository.queryCalls, hasLength(before));
    });

    testWidgets('sort lists only the chosen keys and sends the server sort '
        'string', (tester) async {
      await pump(tester, '$analyticsExplorePath?m=net_sales&d=customer');
      expect(lastRequest().sort, isNull);

      await tap(tester, 'explore_sort');
      expect(find.text('Cliente (ascendente)'), findsWidgets);
      expect(find.textContaining('Pedidos ('), findsNothing);
      await tester.tap(find.text('Ventas netas (descendente)').last);
      await tester.pumpAndSettle();

      expect(lastRequest().sort, '-net_sales');
    });

    testWidgets('VAT shows only for a VAT-affected measure and reaches the '
        'request', (tester) async {
      await pump(tester, '$analyticsExplorePath?m=orders');
      expect(key('explore_vat'), findsNothing);
      expect(key('explore_stock'), findsNothing);

      await tap(tester, 'explore_measure_net_sales');
      expect(key('explore_vat'), findsOne);
      expect(lastRequest().vat, api.VatTreatment.excluded);

      await tester.ensureVisible(key('explore_vat'));
      await tester.tap(
        find.descendant(of: key('explore_vat'), matching: find.text('Con IVA')),
      );
      await tester.pumpAndSettle();
      expect(lastRequest().vat, api.VatTreatment.included);
    });

    testWidgets('inventory options show only with an inventory measure and '
        'reach the request', (tester) async {
      await pump(tester, '$analyticsExplorePath?m=on_hand');
      expect(key('explore_vat'), findsNothing);
      expect(lastRequest().stockOptions, isNull);

      await tap(tester, 'explore_stock');
      await tester.enterText(key('explore_stock_velocity'), '60');
      await tester.pump(kExploreTypingDebounce);
      await tester.pumpAndSettle();
      expect(lastRequest().stockOptions?.velocityDays, 60);
    });
  });

  group('result (US1)', () {
    testWidgets('rows, share, comparison, change, Otros and Total as the '
        'server sent them', (tester) async {
      await pump(tester, _bySalesperson);
      final l10n = l10nOf(tester);
      final fmt = harness.container.read(formattersProvider);
      String money(String raw) =>
          formatValue(fmt, l10n, MeasureUnit.money, raw);
      String text(String k) => tester.widget<Text>(key(k)).data!;

      expect(inTable(find.text('Ana López')), findsOneWidget);
      // The empty salesperson (spec 088 research R6).
      expect(inTable(find.text(l10n.analyticsNoAgent)), findsOneWidget);
      expect(text('explore_cell_0_net_sales'), money('600000.00'));
      expect(text('explore_cell_1_net_sales'), money('400000.00'));
      // A figure the server left null is an empty cell, never zero.
      expect(text('explore_cell_1_gross_sales'), '');
      expect(text('explore_cell_others_net_sales'), money('200000.00'));
      expect(text('explore_cell_total_net_sales'), money('1200000.00'));
      expect(text('explore_cell_total_gross_sales'), money('1300000.50'));

      final name = l10n.analyticsMeasureNetSales;
      for (final header in [
        l10n.analyticsExploreColumnShare,
        l10n.analyticsExploreColumnComparison,
        l10n.analyticsExploreColumnChange,
      ]) {
        expect(
          inTable(
            find.byTooltip(l10n.analyticsExploreColumnPart(name, header)),
          ),
          findsOneWidget,
        );
      }
      expect(inTable(find.text(fmt.display.percent('0.3333'))), findsOne);
      expect(inTable(find.text(money('500000.00'))), findsOne);
      expect(
        inTable(find.text('+${fmt.display.percent('0.2000')}')),
        findsWidgets,
      );
      expect(inTable(find.text(l10n.analyticsOthers)), findsOneWidget);
      expect(inTable(find.text(l10n.analyticsExploreTotal)), findsOneWidget);
      // The hidden cost coverage the totals carry is never a column.
      expect(key('explore_cell_total_cost_coverage'), findsNothing);
    });

    testWidgets('a cost measure the server sent no key for shows no column', (
      tester,
    ) async {
      await pump(tester, '$analyticsExplorePath?m=net_sales&m=cost_of_sales');
      final l10n = l10nOf(tester);

      expect(lastRequest().measures, contains(api.MeasureKey.costOfSales));
      expect(key('explore_cell_0_net_sales'), findsOne);
      expect(key('explore_cell_0_cost_of_sales'), findsNothing);
      expect(key('explore_cell_total_cost_of_sales'), findsNothing);
      expect(
        inTable(find.textContaining(l10n.analyticsMeasureCostOfSales)),
        findsNothing,
      );
    });

    testWidgets('the overlap note', (tester) async {
      harness.repository.queryResult = exploreResultFixture(overlapping: true);
      await pump(tester, _bySalesperson);
      expect(key('explore_note_overlap'), findsOne);
    });

    testWidgets('Utilidad bruta alone: the coverage note, no Cobertura de '
        'costo column', (tester) async {
      harness.repository.queryResult = ExploreResult(
        asOf: DateTime(2026, 12, 16, 10, 42),
        rows: const [
          ExploreRow(
            keys: [
              RowKey(
                dimension: api.DimensionKey.salesperson,
                value: '7',
                label: 'Ana López',
              ),
            ],
            values: {'gross_margin': '30.00', 'cost_coverage': '0.9000'},
          ),
        ],
        totals: const ExploreRow(
          values: {'gross_margin': '30.00', 'cost_coverage': '0.9000'},
        ),
      );
      final router = await pump(
        tester,
        '$analyticsExplorePath?m=gross_margin&d=salesperson',
      );

      expect(lastRequest().measures, [
        api.MeasureKey.grossMargin,
        api.MeasureKey.costCoverage,
      ]);
      expect(location(router).queryParametersAll['m'], ['gross_margin']);
      expect(key('explore_note_coverage'), findsOne);
      expect(key('explore_cell_0_gross_margin'), findsOne);
      expect(key('explore_cell_0_cost_coverage'), findsNothing);
    });

    testWidgets('a raised grain shows the commissions note', (tester) async {
      harness.repository.queryResult = ExploreResult(
        asOf: DateTime(2026, 12, 16, 10, 42),
        effectiveGrain: api.Grain.month,
        rows: const [
          ExploreRow(
            keys: [
              RowKey(
                dimension: api.DimensionKey.date,
                value: '2026-12-01',
                label: '2026-12-01',
              ),
            ],
            values: {'net_sales': '5.00'},
          ),
        ],
        totals: const ExploreRow(values: {'net_sales': '5.00'}),
      );
      await pump(tester, '$analyticsExplorePath?m=net_sales&d=date&g=day');

      expect(lastRequest().grain, api.Grain.day);
      expect(key('explore_note_grain'), findsOne);
    });
  });

  group('states (US1)', () {
    testWidgets('the catalog loading, then the first result loading', (
      tester,
    ) async {
      final catalog = Completer<ExploreCatalog>();
      final answer = Completer<ExploreResult>();
      harness.repository.catalogHandler = () => catalog.future;
      harness.repository.queryHandler = (_) => answer.future;
      await pump(tester, _bySalesperson, settle: false);
      expect(key('explore_catalog_loading'), findsOne);

      catalog.complete(catalogFixture());
      await tester.pump();
      await tester.pump();
      expect(key('explore_loading'), findsOne);

      answer.complete(exploreResultFixture());
      await tester.pumpAndSettle();
      expect(key('explore_loading'), findsNothing);
      expect(inTable(find.text('Ana López')), findsOne);
    });

    testWidgets('a change hides the figures and Exportar while it waits and '
        'loads (#560)', (tester) async {
      await pump(tester, _bySalesperson);
      final next = Completer<ExploreResult>();
      harness.repository.queryHandler = (_) => next.future;
      final calls = harness.repository.queryCalls.length;
      expect(exportEnabled(tester), isTrue);

      await click(tester, 'explore_measure_orders');
      expect(harness.repository.queryCalls, hasLength(calls));
      expect(key('explore_loading'), findsOne);
      expect(find.text('Ana López'), findsNothing);
      expect(exportEnabled(tester), isFalse);

      await tester.pump(kExploreRequestDebounce);
      await tester.pump();
      expect(harness.repository.queryCalls, hasLength(calls + 1));
      expect(key('explore_loading'), findsOne);
      expect(find.text('Ana López'), findsNothing);
      expect(exportEnabled(tester), isFalse);

      next.complete(_rows(['Beto']));
      await tester.pumpAndSettle();
      expect(key('explore_loading'), findsNothing);
      expect(inTable(find.text('Beto')), findsOne);
      expect(exportEnabled(tester), isTrue);
    });

    testWidgets('an empty result says so', (tester) async {
      harness.repository.queryResult = ExploreResult(
        asOf: DateTime(2026, 12, 16, 10, 42),
        rows: const [],
        totals: const ExploreRow(values: {'net_sales': null}),
      );
      await pump(tester, '$analyticsExplorePath?m=net_sales&d=salesperson');
      expect(key('explore_empty_result'), findsOne);
      expect(find.text('Sin datos en el periodo'), findsOne);
      expect(key('explore_table'), findsNothing);
    });

    testWidgets('an error shows the banner and keeps the definition', (
      tester,
    ) async {
      harness.repository.queryHandler = (_) async =>
          throw const AppError.server();
      final router = await pump(tester, _bySalesperson);

      expect(key('explore_error'), findsOne);
      expect(key('explore_retry'), findsOne);
      expect(location(router).queryParametersAll['m'], [
        'net_sales',
        'gross_sales',
      ]);
      expect(
        tester
            .widget<CheckboxListTile>(key('explore_measure_gross_sales'))
            .value,
        isTrue,
      );
    });

    testWidgets('a failed catalog shows the failure with a retry', (
      tester,
    ) async {
      harness.repository.catalogHandler = () async =>
          throw const AppError.server();
      await pump(tester, _bySalesperson);
      expect(find.byType(ListFailedView), findsOne);
      expect(harness.repository.queryCalls, isEmpty);
    });

    testWidgets('an empty catalog: no measures, no request', (tester) async {
      harness.repository.catalogResult = const ExploreCatalog();
      await pump(tester, analyticsExplorePath);
      expect(key('explore_no_measures'), findsOne);
      expect(harness.repository.queryCalls, isEmpty);
    });

    testWidgets(
      'unchecking the last measure: Elige al menos una medida, no request',
      (tester) async {
        await pump(tester, '$analyticsExplorePath?m=net_sales');
        final calls = harness.repository.queryCalls.length;

        await tap(tester, 'explore_measure_net_sales');
        expect(key('explore_empty_definition'), findsOne);
        expect(harness.repository.queryCalls, hasLength(calls));
      },
    );

    testWidgets('a change while the answer loads cancels that request and '
        'shows only the second result', (tester) async {
      await pump(tester, _bySalesperson);
      final pending = <api.MeasureKey, Completer<ExploreResult>>{};
      harness.repository.queryHandler = (r) {
        final c = Completer<ExploreResult>();
        pending[r.measures.last] = c;
        return c.future;
      };

      await click(tester, 'explore_measure_orders');
      await tester.pump(kExploreRequestDebounce);
      await tester.pump();
      final first = lastRequest();
      expect(harness.repository.cancelledQueries, isNot(contains(first)));

      await click(tester, 'explore_measure_units_sold');
      await tester.pump();
      expect(harness.repository.cancelledQueries, contains(first));
      // What a cancelled request throws reaches nobody.
      pending[api.MeasureKey.orders]!.completeError(const AppError.network());
      await tester.pump(kExploreRequestDebounce);
      await tester.pump();
      expect(pending.keys, [api.MeasureKey.orders, api.MeasureKey.unitsSold]);
      expect(key('explore_error'), findsNothing);

      pending[api.MeasureKey.unitsSold]!.complete(_rows(['Segunda']));
      await tester.pumpAndSettle();
      expect(inTable(find.text('Segunda')), findsOne);
      expect(key('explore_error'), findsNothing);
    });
  });

  group('waiting for the last change (#560)', () {
    testWidgets('quick changes send one request, for the last definition; the '
        'panel and the address follow at once', (tester) async {
      final router = await pump(tester, _bySalesperson);
      final calls = harness.repository.queryCalls.length;

      for (final k in ['orders', 'units_sold', 'gross_margin']) {
        await click(tester, 'explore_measure_$k');
        expect(
          tester.widget<CheckboxListTile>(key('explore_measure_$k')).value,
          isTrue,
        );
        expect(location(router).queryParametersAll['m'], contains(k));
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(harness.repository.queryCalls, hasLength(calls));

      await tester.pumpAndSettle();
      expect(harness.repository.queryCalls, hasLength(calls + 1));
      expect(lastRequest().measures, [
        api.MeasureKey.netSales,
        api.MeasureKey.grossSales,
        api.MeasureKey.orders,
        api.MeasureKey.unitsSold,
        api.MeasureKey.grossMargin,
        // The margin's own coverage note.
        api.MeasureKey.costCoverage,
      ]);
    });

    testWidgets('opening an address sends its request without a wait', (
      tester,
    ) async {
      await pump(tester, _bySalesperson, settle: false);
      await tester.pump();
      await tester.pump();
      expect(harness.repository.queryCalls, hasLength(1));
    });

    testWidgets('another address during the wait loads at once and ends it', (
      tester,
    ) async {
      final router = await pump(tester, _bySalesperson);
      final calls = harness.repository.queryCalls.length;
      await click(tester, 'explore_measure_orders');

      router.go('$analyticsExplorePath?m=collected');
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(harness.repository.queryCalls, hasLength(calls + 1));
      expect(lastRequest().measures, [api.MeasureKey.collected]);

      await tester.pumpAndSettle();
      expect(harness.repository.queryCalls, hasLength(calls + 1));
    });

    testWidgets('a typed number waits only its own pause', (tester) async {
      await pump(tester, _bySalesperson);
      final calls = harness.repository.queryCalls.length;

      await tester.enterText(key('explore_top'), '5');
      await tester.pump(kExploreTypingDebounce);
      await tester.pump();
      expect(harness.repository.queryCalls, hasLength(calls + 1));
      expect(lastRequest().top, 5);
    });

    testWidgets('changing the view keeps the figures and asks nothing', (
      tester,
    ) async {
      await pump(tester, _bySalesperson);
      final calls = harness.repository.queryCalls.length;

      await tester.tap(key('explore_view_table'));
      await tester.pump();
      expect(key('explore_loading'), findsNothing);
      expect(inTable(find.text('Ana López')), findsOne);
      await tester.pumpAndSettle();
      expect(harness.repository.queryCalls, hasLength(calls));
    });

    testWidgets('leaving during the wait sends nothing and throws nothing', (
      tester,
    ) async {
      await pump(tester, _bySalesperson);
      final calls = harness.repository.queryCalls.length;
      await click(tester, 'explore_measure_orders');
      await unmount(tester);
      await tester.pump(kExploreRequestDebounce);
      expect(tester.takeException(), isNull);
      expect(harness.repository.queryCalls, hasLength(calls));
    });
  });

  group('address (US4)', () {
    testWidgets('panel changes rewrite the address; opening it rebuilds the '
        'same definition and result', (tester) async {
      final router = await pump(tester, '$analyticsExplorePath?m=net_sales');
      await tap(tester, 'explore_dimension_salesperson');
      await tap(tester, 'explore_comparison_lastYear');
      await tap(tester, 'explore_period_lastMonth');
      await tester.enterText(key('explore_top'), '7');
      await tester.pump(kExploreTypingDebounce);
      await tester.pumpAndSettle();
      await tap(tester, 'explore_others');

      final address = location(router);
      expect(address.queryParametersAll['d'], ['salesperson']);
      expect(address.queryParameters['vs'], 'ly');
      expect(address.queryParameters['period'], 'last-month');
      expect(address.queryParameters['top'], '7');
      expect(address.queryParameters['others'], '0');
      final request = lastRequest();

      await unmount(tester);
      final reopened = await pump(tester, address.toString());
      expect(lastRequest(), request);
      expect(location(reopened), address);
      expect(
        tester.widget<SwitchListTile>(key('explore_others')).value,
        isFalse,
      );
      expect(inTable(find.text('Ana López')), findsOne);
      expect(key('explore_note_dropped'), findsNothing);
      expect(key('explore_note_clamped'), findsNothing);
    });

    testWidgets('a measure and a dimension a sales-only user cannot see are '
        'dropped with the note; the rest loads', (tester) async {
      harness.repository.catalogResult = _salesOnlyCatalog();
      await pump(
        tester,
        '$analyticsExplorePath?m=net_sales&m=gross_margin'
        '&d=salesperson&d=warehouse',
        who: AnalyticsHarness.user(),
      );

      expect(
        find.text(
          'Se quitó de la definición lo que no puedes ver o ya no existe: '
          '1 medida, 1 agrupación.',
        ),
        findsOne,
      );
      expect(lastRequest().measures, [api.MeasureKey.netSales]);
      expect(lastRequest().dimensions, [api.DimensionKey.salesperson]);
      expect(key('explore_measure_gross_margin'), findsNothing);
      expect(inTable(find.text('Ana López')), findsOne);
    });

    testWidgets('a filter that cannot be used shows in the note (#536)', (
      tester,
    ) async {
      await pump(
        tester,
        '$analyticsExplorePath?m=net_sales&d=salesperson&f=bogus%3A1',
      );

      expect(
        find.descendant(
          of: key('explore_note_dropped'),
          matching: find.textContaining('1 filtro.'),
        ),
        findsOne,
      );
      expect(lastRequest().filters ?? const [], isEmpty);
    });

    testWidgets('a remembered definition that lost a filter says so, still '
        'after it reaches the address', (tester) async {
      final router = await pump(
        tester,
        analyticsExplorePath,
        initialPrefs: {
          'analytics.explore.${AnalyticsHarness.admin().userId}':
              '{"m":["net_sales"],"d":["salesperson"],"f":["bogus:1"]}',
        },
      );

      expect(location(router).queryParameters['m'], 'net_sales');
      expect(location(router).queryParameters['f'], isNull);
      expect(
        find.descendant(
          of: key('explore_note_dropped'),
          matching: find.textContaining('1 filtro.'),
        ),
        findsOne,
      );

      // Changing the definition by hand is the user's own doing.
      await tap(tester, 'explore_measure_orders');
      expect(key('explore_note_dropped'), findsNothing);
    });

    testWidgets('unknown keys and values are ignored silently', (tester) async {
      await pump(
        tester,
        '$analyticsExplorePath?m=net_sales&m=bogus&d=salesperson&d=bogus'
        '&sort=-bogus&zzz=1&g=fortnight',
      );

      expect(key('explore_note_dropped'), findsNothing);
      expect(lastRequest().measures, [api.MeasureKey.netSales]);
      expect(lastRequest().dimensions, [api.DimensionKey.salesperson]);
      expect(lastRequest().sort, isNull);
      expect(inTable(find.text('Ana López')), findsOne);
    });

    testWidgets('a period before 2025 and after today is clamped with the '
        'note', (tester) async {
      await pump(
        tester,
        '$analyticsExplorePath?m=net_sales'
        '&period=custom&from=2024-06-01&to=2027-02-01',
      );

      expect(key('explore_note_clamped'), findsOne);
      expect(lastRequest().start, api.Date(2025, 1, 1));
      expect(lastRequest().end, api.Date(2026, 12, 16));
    });

    testWidgets('a period wholly in the future is clamped to today', (
      tester,
    ) async {
      await pump(
        tester,
        '$analyticsExplorePath?m=net_sales'
        '&period=custom&from=2027-01-01&to=2027-02-01',
      );

      expect(key('explore_note_clamped'), findsOne);
      expect(lastRequest().start, api.Date(2026, 12, 16));
      expect(lastRequest().end, api.Date(2026, 12, 16));
    });

    group('the remembered definition', () {
      final remembered = {
        ExploreDefinitionStore.keyFor('analyst'): jsonEncode({
          'm': ['orders'],
          'd': ['facility'],
        }),
      };

      testWidgets('opens when the address has no measure, and is written to '
          'it', (tester) async {
        final router = await pump(
          tester,
          analyticsExplorePath,
          initialPrefs: remembered,
        );
        expect(lastRequest().measures, [api.MeasureKey.orders]);
        expect(lastRequest().dimensions, [api.DimensionKey.facility]);
        expect(location(router).queryParametersAll['m'], ['orders']);
        expect(location(router).queryParametersAll['d'], ['facility']);
      });

      testWidgets('is ignored when the address names a measure', (
        tester,
      ) async {
        await pump(
          tester,
          '$analyticsExplorePath?m=net_sales',
          initialPrefs: remembered,
        );
        expect(
          harness.repository.queryCalls.map((r) => r.measures.toList()),
          everyElement([api.MeasureKey.netSales]),
        );
      });
    });

    testWidgets("a scoped user's own branch is forced", (tester) async {
      await pump(
        tester,
        '$analyticsExplorePath?m=net_sales&facility=99',
        who: AnalyticsHarness.user(facilityId: 51),
      );

      expect(lastRequest().facility, 51);
      expect(key('explore_facility'), findsNothing);
      expect(find.textContaining('Sucursal 51'), findsOne);
      expect(find.textContaining('Sucursal 99'), findsNothing);
    });
  });

  testWidgets('Guardar vista sits beside Exportar and opens the dialog', (
    tester,
  ) async {
    await pump(tester, '$analyticsExplorePath?m=net_sales');
    expect(key('explore_save_view'), findsOne);
    await tap(tester, 'explore_save_view');
    expect(key('save_view_dialog'), findsOne);
  });
}
