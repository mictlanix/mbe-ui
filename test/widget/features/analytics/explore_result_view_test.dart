import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_result_view.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_table.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/customer_repository.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

const _tall = Size(1600, 4000);

const _bySalesperson = ExploreDefinition(
  measures: [api.MeasureKey.netSales, api.MeasureKey.grossSales],
  dimensions: [api.DimensionKey.salesperson],
);

ExploreResult _result({
  List<ExploreRow> rows = const [],
  Map<String, String?> totals = const {'net_sales': '10.00'},
  bool overlapping = false,
  api.Grain? grain,
}) => ExploreResult(
  asOf: DateTime(2026, 12, 16, 10, 42),
  effectiveGrain: grain,
  rows: rows,
  totals: ExploreRow(values: totals),
  overlapping: overlapping,
);

ExploreRow _row(String label, Map<String, String?> values) => ExploreRow(
  keys: [
    RowKey(dimension: api.DimensionKey.salesperson, value: label, label: label),
  ],
  values: values,
);

class _MockCustomerRepository extends Mock implements CustomerRepository {}

/// "Ventas por cliente" as a report that needs a customer (FR-018).
const _needsCustomer = ExploreDefinition(
  measures: [api.MeasureKey.netSales],
  dimensions: [api.DimensionKey.salesperson],
  needs: {NeedChoice.customer},
);

void main() {
  late AnalyticsHarness harness;
  late ValueNotifier<ExploreDefinition> definition;
  late List<ExploreView> picked;
  late List<ExploreDefinition> changed;
  late int uncostedTaps;

  setUp(() {
    harness = AnalyticsHarness();
    definition = ValueNotifier(_bySalesperson);
    picked = [];
    changed = [];
    uncostedTaps = 0;
  });

  Future<void> pump(
    WidgetTester tester, {
    ExploreDefinition? start,
    ExploreCatalog? catalog,
    List<DefinitionNote> notes = const [],
    bool link = false,
    bool settle = true,
    bool admin = false,
    List<Override> overrides = const [],
  }) async {
    if (start != null) definition.value = start;
    await harness.pumpChild(
      tester,
      ValueListenableBuilder(
        valueListenable: definition,
        builder: (_, d, _) => ExploreResultView(
          definition: d,
          catalog: catalog ?? catalogFixture(),
          notes: notes,
          onViewChanged: picked.add,
          onViewUncosted: link ? () => uncostedTaps++ : null,
          onDefinitionChanged: changed.add,
        ),
      ),
      who: admin ? AnalyticsHarness.admin() : null,
      extraOverrides: overrides,
      surface: _tall,
      settle: settle,
    );
  }

  group('states', () {
    testWidgets('no catalog measures: the message and no request', (
      tester,
    ) async {
      await pump(tester, catalog: const ExploreCatalog());

      expect(find.byKey(const Key('explore_no_measures')), findsOneWidget);
      expect(find.text('No tienes medidas disponibles'), findsOneWidget);
      expect(harness.repository.queryCalls, isEmpty);
    });

    testWidgets('no measure chosen: the message and no request', (
      tester,
    ) async {
      await pump(tester, start: const ExploreDefinition());

      expect(find.text('Elige al menos una medida'), findsOneWidget);
      expect(harness.repository.queryCalls, isEmpty);
    });

    testWidgets('first load shows a spinner, then the result', (tester) async {
      final answer = Completer<ExploreResult>();
      harness.repository.queryHandler = (_) => answer.future;
      await pump(tester, settle: false);

      expect(find.byKey(const Key('explore_loading')), findsOneWidget);
      expect(find.byType(ExploreTable), findsNothing);

      answer.complete(exploreResultFixture());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('explore_loading')), findsNothing);
      expect(find.text('Ana López'), findsWidgets);
    });

    testWidgets('a newer definition shows the spinner, never the previous '
        'figures, until its answer arrives (#560)', (tester) async {
      await pump(tester);
      expect(find.text('Ana López'), findsWidgets);

      final answer = Completer<ExploreResult>();
      harness.repository.queryHandler = (_) => answer.future;
      definition.value = _bySalesperson.copyWith(top: 5);
      await tester.pump();

      expect(find.byKey(const Key('explore_loading')), findsOneWidget);
      expect(find.byType(ExploreTable), findsNothing);
      expect(find.text('Ana López'), findsNothing);

      answer.complete(
        _result(
          rows: [
            _row('Beto Ruiz', {'net_sales': '5.00'}),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('explore_loading')), findsNothing);
      expect(find.text('Ana López'), findsNothing);
      expect(find.text('Beto Ruiz'), findsWidgets);
    });

    testWidgets('an empty result shows the message, not a table', (
      tester,
    ) async {
      harness.repository.queryResult = _result(totals: const {});
      await pump(tester);

      expect(find.text('Sin datos en el periodo'), findsOneWidget);
      expect(find.byType(ExploreTable), findsNothing);
      expect(find.byKey(const Key('explore_empty_history')), findsNothing);
    });

    testWidgets('an empty inventory result before the stock history says '
        'when it starts', (tester) async {
      harness.repository.queryResult = _result(totals: const {});
      await pump(
        tester,
        start: ExploreDefinition(
          measures: const [api.MeasureKey.onHand],
          dimensions: const [api.DimensionKey.product],
          period: CustomPeriod(DateTime(2025, 1, 10), DateTime(2025, 1, 31)),
        ),
      );

      expect(find.text('Sin datos en el periodo'), findsOneWidget);
      expect(find.byKey(const Key('explore_empty_history')), findsOneWidget);
    });

    testWidgets('without dimensions a total alone is not empty', (
      tester,
    ) async {
      harness.repository.queryResult = _result();
      await pump(
        tester,
        start: const ExploreDefinition(measures: [api.MeasureKey.netSales]),
      );

      expect(find.byKey(const Key('explore_empty_result')), findsNothing);
      expect(find.byType(ExploreTable), findsOneWidget);
    });

    testWidgets('an error shows the banner; Reintentar asks again with the '
        'same definition', (tester) async {
      var fail = true;
      harness.repository.queryHandler = (_) async {
        if (fail) throw const AppError.server();
        return exploreResultFixture();
      };
      await pump(tester);

      expect(find.byKey(const Key('explore_error')), findsOneWidget);
      expect(find.byType(ErrorBanner), findsOneWidget);
      expect(harness.repository.queryCalls, hasLength(1));

      fail = false;
      await tester.tap(find.byKey(const Key('explore_retry')));
      await tester.pumpAndSettle();

      expect(harness.repository.queryCalls, hasLength(2));
      expect(
        harness.repository.queryCalls.last,
        harness.repository.queryCalls.first,
      );
      expect(find.byType(ErrorBanner), findsNothing);
      expect(find.text('Ana López'), findsWidgets);
      expect(definition.value, _bySalesperson);
    });
  });

  group('tabs', () {
    testWidgets('one dimension: chart and table, no heatmap tab; Solo tabla '
        'reports the choice', (tester) async {
      await pump(tester);

      expect(find.byKey(const Key('explore_view_chartAndTable')), findsOne);
      expect(find.byKey(const Key('explore_view_heatmap')), findsNothing);
      expect(find.byKey(const Key('explore_no_chart')), findsNothing);
      expect(find.byKey(const Key('explore_chart')), findsOneWidget);
      expect(find.byType(ExploreTable), findsOneWidget);

      await tester.tap(find.byKey(const Key('explore_view_table')));
      expect(picked, [ExploreView.table]);
    });

    testWidgets('Solo tabla hides the chart', (tester) async {
      await pump(
        tester,
        start: _bySalesperson.copyWith(view: ExploreView.table),
      );

      expect(find.byKey(const Key('explore_chart')), findsNothing);
      expect(find.byType(ExploreTable), findsOneWidget);
    });

    testWidgets('weekday by hour with two measures says the heatmap needs one '
        '(#541)', (tester) async {
      harness.repository.queryResult = _result();
      await pump(
        tester,
        start: const ExploreDefinition(
          measures: [api.MeasureKey.netSales, api.MeasureKey.grossSales],
          dimensions: [api.DimensionKey.weekday, api.DimensionKey.hour],
        ),
      );
      expect(
        find.text('El mapa de calor necesita una sola medida.'),
        findsOneWidget,
      );
    });

    testWidgets('no chart fits: Gráfica y tabla is disabled with the reason '
        'and the table opens', (tester) async {
      harness.repository.queryResult = _result();
      await pump(
        tester,
        start: const ExploreDefinition(measures: [api.MeasureKey.netSales]),
      );

      expect(find.byKey(const Key('explore_no_chart')), findsOneWidget);
      expect(
        find.text('No hay una gráfica para esta combinación.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('explore_chart')), findsNothing);
      final button = tester.widget<SegmentedButton<ExploreView>>(
        find.byType(SegmentedButton<ExploreView>),
      );
      expect(button.selected, {ExploreView.table});
      expect(
        button.segments
            .firstWhere((s) => s.value == ExploreView.chartAndTable)
            .enabled,
        isFalse,
      );
      await tester.tap(find.byKey(const Key('explore_view_chartAndTable')));
      expect(picked, isEmpty);
    });

    testWidgets('weekday × hour offers Mapa de calor, which shows the '
        'heatmap alone', (tester) async {
      const heat = ExploreDefinition(
        measures: [api.MeasureKey.netSales],
        dimensions: [api.DimensionKey.weekday, api.DimensionKey.hour],
      );
      harness.repository.queryResult = _result(
        rows: const [
          ExploreRow(
            keys: [
              RowKey(
                dimension: api.DimensionKey.weekday,
                value: '1',
                label: 'Lunes',
              ),
              RowKey(dimension: api.DimensionKey.hour, value: '9', label: '9'),
            ],
            values: {'net_sales': '5.00'},
          ),
        ],
      );
      await pump(tester, start: heat);
      expect(find.byKey(const Key('explore_view_heatmap')), findsOneWidget);

      definition.value = heat.copyWith(view: ExploreView.heatmap);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('explore_chart')), findsOneWidget);
      expect(find.byType(ExploreTable), findsNothing);
    });
  });

  group('notes', () {
    testWidgets('cost coverage shows for Utilidad bruta alone, with no '
        'coverage column', (tester) async {
      harness.repository.queryResult = _result(
        rows: [
          _row('Ana', {'gross_margin': '30.00', 'cost_coverage': '0.9500'}),
        ],
        totals: const {'gross_margin': '30.00', 'cost_coverage': '0.9500'},
      );
      await pump(
        tester,
        start: const ExploreDefinition(
          measures: [api.MeasureKey.grossMargin],
          dimensions: [api.DimensionKey.salesperson],
        ),
        link: true,
      );
      final fmt = harness.container.read(formattersProvider);

      expect(
        harness.repository.queryCalls.single.measures,
        contains(api.MeasureKey.costCoverage),
      );
      expect(find.byKey(const Key('explore_note_coverage')), findsOneWidget);
      expect(
        find.text('Cobertura de costo: ${fmt.display.percent('0.9500')}.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('explore_cell_0_cost_coverage')),
        findsNothing,
      );

      await tester.tap(find.byKey(const Key('explore_note_coverage_link')));
      expect(uncostedTaps, 1);
    });

    testWidgets('no coverage note at full coverage, nor without a margin '
        'measure, nor a link without the callback', (tester) async {
      harness.repository.queryResult = _result(
        rows: [
          _row('Ana', {'gross_margin': '30.00'}),
        ],
        totals: const {'gross_margin': '30.00', 'cost_coverage': '1.0000'},
      );
      await pump(
        tester,
        start: const ExploreDefinition(
          measures: [api.MeasureKey.grossMargin],
          dimensions: [api.DimensionKey.salesperson],
        ),
      );
      expect(find.byKey(const Key('explore_note_coverage')), findsNothing);

      // net_sales only, though the totals carry a coverage below 1.
      harness.repository.queryResult = exploreResultFixture();
      definition.value = _bySalesperson;
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('explore_note_coverage')), findsNothing);
    });

    testWidgets('coverage note without the link callback has no link', (
      tester,
    ) async {
      harness.repository.queryResult = _result(
        rows: [
          _row('Ana', {'margin_pct': '0.30'}),
        ],
        totals: const {'margin_pct': '0.30', 'cost_coverage': '0.5000'},
      );
      await pump(
        tester,
        start: const ExploreDefinition(
          measures: [api.MeasureKey.marginPct],
          dimensions: [api.DimensionKey.salesperson],
        ),
      );
      expect(find.byKey(const Key('explore_note_coverage')), findsOneWidget);
      expect(find.byKey(const Key('explore_note_coverage_link')), findsNothing);
    });

    testWidgets('overlapping rows show the note', (tester) async {
      harness.repository.queryResult = exploreResultFixture(overlapping: true);
      await pump(tester);

      expect(find.byKey(const Key('explore_note_overlap')), findsOneWidget);
    });

    testWidgets('a raised grain shows the commissions note; the same grain '
        'does not', (tester) async {
      final byDay = ExploreDefinition(
        measures: const [api.MeasureKey.netSales],
        dimensions: const [api.DimensionKey.date],
        grain: api.Grain.day,
      );
      harness.repository.queryResult = _result(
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
        grain: api.Grain.month,
      );
      await pump(tester, start: byDay);
      expect(find.byKey(const Key('explore_note_grain')), findsOneWidget);
      expect(definition.value.grain, api.Grain.day);

      definition.value = byDay.copyWith(grain: api.Grain.month);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('explore_note_grain')), findsNothing);
    });

    testWidgets('no grain note without a date dimension', (tester) async {
      harness.repository.queryResult = exploreResultFixture(
        grain: api.Grain.day,
      );
      await pump(tester);
      expect(find.byKey(const Key('explore_note_grain')), findsNothing);
      expect(find.byKey(const Key('explore_note_overlap')), findsNothing);
    });

    testWidgets('dropped and clamped notes from the address', (tester) async {
      await pump(
        tester,
        notes: const [
          DefinitionNote.droppedMeasures(2),
          DefinitionNote.droppedDimensions(1),
          DefinitionNote.clampedPeriod(),
        ],
      );

      expect(
        find.text(
          'Se quitó de la definición lo que no puedes ver o ya no existe: '
          '2 medidas, 1 agrupación.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('explore_note_clamped')), findsOneWidget);
    });
  });

  group('scope line', () {
    testWidgets('period, comparison, all branches, VAT and as-of for a wide '
        'user', (tester) async {
      await pump(tester, admin: true);
      final fmt = harness.container.read(formattersProvider).display;

      expect(
        tester.widget<Text>(find.byKey(const Key('explore_scope'))).data,
        '${fmt.date(DateTime(2026, 12, 1))} – ${fmt.date(DateTime(2026, 12, 16))}'
        ' · vs ${fmt.date(DateTime(2026, 11, 1))} – '
        '${fmt.date(DateTime(2026, 11, 16))}'
        ' · Todas las sucursales · Sin IVA'
        ' · Calculado ${fmt.dateTime(DateTime.utc(2026, 12, 16, 10).toLocal())}',
      );
    });

    testWidgets('a scoped user sees their branch; the server\'s comparison '
        'dates, with VAT', (tester) async {
      await pump(
        tester,
        start: _bySalesperson.copyWith(
          comparison: ExploreComparison.lastYear,
          vatIncluded: true,
        ),
      );
      final fmt = harness.container.read(formattersProvider).display;
      final text = tester
          .widget<Text>(find.byKey(const Key('explore_scope')))
          .data!;

      expect(
        text,
        contains(
          'vs ${fmt.date(DateTime(2026, 11, 1))} – '
          '${fmt.date(DateTime(2026, 11, 16))}',
        ),
      );
      expect(text, contains('Sucursal 51'));
      expect(text, contains('Con IVA'));
    });

    testWidgets('no comparison leaves it out', (tester) async {
      harness.repository.queryResult = exploreResultFixture(comparison: false);
      await pump(
        tester,
        start: _bySalesperson.copyWith(comparison: ExploreComparison.none),
      );
      final text = tester
          .widget<Text>(find.byKey(const Key('explore_scope')))
          .data!;
      expect(text, isNot(contains('vs ')));
    });
  });

  group('the filters and the definition window (#562)', () {
    const filtered = ExploreDefinition(
      measures: [api.MeasureKey.netSales, api.MeasureKey.grossSales],
      dimensions: [api.DimensionKey.salesperson, api.DimensionKey.date],
      filters: [
        ExploreFilter(
          dimension: api.DimensionKey.customer,
          value: '45',
          label: 'Ferretería Azteca',
        ),
        // Its name can't be read: the default user has no Customers right.
        ExploreFilter(dimension: api.DimensionKey.customer, value: '46'),
        ExploreFilter(dimension: api.DimensionKey.brand, value: 'Fortaleza'),
      ],
      sort: ExploreSort(key: 'net_sales', descending: true),
      top: 20,
    );

    String text(WidgetTester tester, String name) =>
        tester.widget<Text>(find.byKey(Key('explore_definition_$name'))).data!;

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('explore_definition')));
      await tester.pumpAndSettle();
    }

    final window = find.byKey(const Key('explore_definition_window'));

    testWidgets('the line names every filter after the branch', (tester) async {
      await pump(tester, start: filtered);

      expect(
        tester.widget<Text>(find.byKey(const Key('explore_scope'))).data,
        contains(
          'Sucursal 51 · Ferretería Azteca · Cliente #46 · Fortaleza · Sin IVA',
        ),
      );
    });

    testWidgets('the window lists what is applied and a click outside closes '
        'it', (tester) async {
      harness.repository.queryResult = _result(
        rows: [
          _row('Ana López', {'net_sales': '5.00'}),
        ],
        grain: api.Grain.month,
      );
      await pump(tester, start: filtered);
      expect(window, findsNothing);
      await open(tester);

      expect(text(tester, 'measures'), 'Ventas netas, Ventas brutas');
      // The server's grain, not the one asked for.
      expect(text(tester, 'dimensions'), 'Vendedor, Fecha (Mes)');
      expect(
        text(tester, 'filters'),
        'Cliente: Ferretería Azteca, Cliente #46\nMarca: Fortaleza',
      );
      expect(text(tester, 'sort'), 'Ventas netas (descendente)');
      expect(text(tester, 'top'), 'Primeros 20 + Otros');

      await tester.tapAt(const Offset(1500, 3900));
      await tester.pumpAndSettle();
      expect(window, findsNothing);
    });

    testWidgets('what is not set has no row', (tester) async {
      await pump(
        tester,
        start: const ExploreDefinition(measures: [api.MeasureKey.netSales]),
      );
      await open(tester);

      expect(text(tester, 'measures'), 'Ventas netas');
      for (final name in ['dimensions', 'filters', 'sort', 'top']) {
        expect(find.byKey(Key('explore_definition_$name')), findsNothing);
      }
    });

    testWidgets('without Otros the limit stands alone', (tester) async {
      await pump(
        tester,
        start: _bySalesperson.copyWith(top: 5, showOthers: false),
      );
      await open(tester);
      expect(text(tester, 'top'), 'Primeros 5');
    });

    testWidgets('Enter opens it and Escape closes it', (tester) async {
      await pump(tester);
      Focus.of(
        tester.element(
          find.descendant(
            of: find.byKey(const Key('explore_definition')),
            matching: find.byType(Icon),
          ),
        ),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(window, findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(window, findsNothing);
    });

    testWidgets('Escape closes it after a click opened it', (tester) async {
      await pump(tester);
      await open(tester);
      expect(window, findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(window, findsNothing);
    });

    testWidgets('it goes away while another request loads', (tester) async {
      await pump(tester);
      await open(tester);

      harness.repository.queryHandler = (_) =>
          Completer<ExploreResult>().future;
      definition.value = _bySalesperson.copyWith(top: 5);
      await tester.pump();
      await tester.pump();

      expect(find.byKey(const Key('explore_definition')), findsNothing);
      expect(window, findsNothing);
    });
  });

  group('needs a choice (FR-018)', () {
    late _MockCustomerRepository customers;

    setUp(() {
      customers = _MockCustomerRepository();
      when(
        () => customers.list(
          search: any(named: 'search'),
          status: any(named: 'status'),
          priceList: any(named: 'priceList'),
          salesperson: any(named: 'salesperson'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => const CustomerPage(
          items: [
            CustomerListItem(
              customerId: 12,
              code: 'C-12',
              name: 'Ferretería Sol',
              creditLimit: '0',
              creditDays: 0,
              priceList: PriceListRef(id: 1, name: 'General'),
              status: EntityStatus.active,
            ),
          ],
          total: 1,
        ),
      );
    });

    testWidgets('an unmet need shows the message and picker, no request', (
      tester,
    ) async {
      await pump(
        tester,
        start: _needsCustomer,
        admin: true,
        overrides: [customerRepositoryProvider.overrideWithValue(customers)],
      );

      expect(find.byKey(const Key('explore_needs_choice')), findsOneWidget);
      expect(find.text('Este reporte necesita un cliente'), findsOneWidget);
      expect(find.byKey(const Key('explore_need_customer')), findsOneWidget);
      expect(find.byType(ExploreTable), findsNothing);
      expect(harness.repository.queryCalls, isEmpty);
    });

    testWidgets('without the picker right, the message alone', (tester) async {
      await pump(tester, start: _needsCustomer);

      expect(find.text('Este reporte necesita un cliente'), findsOneWidget);
      expect(find.byKey(const Key('explore_need_customer')), findsNothing);
      expect(harness.repository.queryCalls, isEmpty);
    });

    testWidgets('picking adds the named filter and clears the need', (
      tester,
    ) async {
      await pump(
        tester,
        start: _needsCustomer,
        admin: true,
        overrides: [customerRepositoryProvider.overrideWithValue(customers)],
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('explore_need_customer')),
          matching: find.byType(TextFormField),
        ),
        'f',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ferretería Sol').last);
      await tester.pumpAndSettle();

      expect(harness.repository.queryCalls, isEmpty);
      expect(changed, hasLength(1));
      expect(changed.single.needs, isEmpty);
      expect(changed.single.filters, const [
        ExploreFilter(
          dimension: api.DimensionKey.customer,
          value: '12',
          label: 'Ferretería Sol',
        ),
      ]);

      definition.value = changed.single;
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('explore_needs_choice')), findsNothing);
      expect(harness.repository.queryCalls, hasLength(1));
    });
  });
}
