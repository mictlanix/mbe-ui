import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_table.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import '../../../golden/golden_harness.dart' show loadGoldenFonts;
import 'analytics_harness.dart';

const _tall = Size(1600, 6000);

ExploreDefinition _definition({
  List<api.MeasureKey> measures = const [
    api.MeasureKey.netSales,
    api.MeasureKey.grossSales,
  ],
  ExploreComparison comparison = ExploreComparison.previous,
  bool showOthers = true,
}) => ExploreDefinition(
  measures: measures,
  dimensions: const [api.DimensionKey.salesperson],
  comparison: comparison,
  showOthers: showOthers,
);

/// [count] salesperson rows of net_sales, plus Otros and the totals.
ExploreResult _many(int count) => ExploreResult(
  asOf: DateTime(2026, 12, 16, 10),
  rows: [
    for (var i = 0; i < count; i++)
      ExploreRow(
        keys: [
          RowKey(
            dimension: api.DimensionKey.salesperson,
            value: '$i',
            label: 'Vendedor $i',
          ),
        ],
        values: {'net_sales': '${1000 + i}.00'},
      ),
  ],
  others: const ExploreRow(values: {'net_sales': '5.00'}),
  totals: const ExploreRow(values: {'net_sales': '99999.00'}),
);

String _text(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).data!;

void main() {
  late AnalyticsHarness harness;

  setUp(() => harness = AnalyticsHarness());

  Future<AppFormatters> pump(
    WidgetTester tester,
    ExploreDefinition definition,
    ExploreResult result,
  ) async {
    await harness.pumpChild(
      tester,
      ExploreTable(
        definition: definition,
        result: result,
        catalog: catalogFixture(),
      ),
      surface: _tall,
    );
    return harness.container.read(formattersProvider);
  }

  testWidgets('shows the server figures by unit, an empty cell for a null, '
      'Sin agente for the empty salesperson, Otros and a Total row', (
    tester,
  ) async {
    final fmt = await pump(tester, _definition(), exploreResultFixture());

    expect(
      _text(tester, const Key('explore_cell_0_net_sales')),
      fmt.display.currency('600000.00'),
    );
    // Sent as null: empty, never zero.
    expect(_text(tester, const Key('explore_cell_1_gross_sales')), '');
    // The empty salesperson (spec 088 research R6).
    expect(find.text('Sin agente'), findsOneWidget);
    expect(find.text('(none)'), findsNothing);
    expect(find.text('Ana López'), findsOneWidget);
    expect(find.text('Otros'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(
      _text(tester, const Key('explore_cell_others_net_sales')),
      fmt.display.currency('200000.00'),
    );
    expect(
      _text(tester, const Key('explore_cell_total_net_sales')),
      fmt.display.currency('1200000.00'),
    );
    // Share, comparison and change (change_pct as a percentage, signed).
    expect(find.byTooltip('Ventas netas · % del total'), findsOneWidget);
    expect(find.byTooltip('Ventas netas · comparación'), findsOneWidget);
    expect(find.byTooltip('Ventas netas · cambio'), findsOneWidget);
    expect(find.text(fmt.display.percent('0.5000')), findsNWidgets(2));
    expect(find.text(fmt.display.currency('500000.00')), findsOneWidget);
    expect(find.text('+${fmt.display.percent('0.2000')}'), findsNWidgets(2));
  });

  testWidgets('without a comparison there are no comparison or change '
      'columns', (tester) async {
    await pump(
      tester,
      _definition(comparison: ExploreComparison.none),
      exploreResultFixture(comparison: false),
    );

    expect(find.byTooltip('Ventas netas · comparación'), findsNothing);
    expect(find.byTooltip('Ventas netas · cambio'), findsNothing);
    expect(find.byTooltip('Ventas netas · % del total'), findsOneWidget);
  });

  testWidgets('Otros is hidden when showOthers is off', (tester) async {
    await pump(tester, _definition(showOthers: false), exploreResultFixture());

    expect(find.text('Otros'), findsNothing);
    expect(
      find.byKey(const Key('explore_cell_others_net_sales')),
      findsNothing,
    );
    expect(find.text('Total'), findsOneWidget);
  });

  group('layout', () {
    setUpAll(loadGoldenFonts);

    /// One row and the totals over [dimensions], every measure in full.
    (ExploreDefinition, ExploreResult) answer(
      List<(api.DimensionKey, String)> dimensions,
      List<api.MeasureKey> measures, {
      ExploreComparison comparison = ExploreComparison.previous,
    }) {
      final values = {for (final m in measures) wireOf(m): '28552132.45'};
      final share = {for (final m in measures) wireOf(m): '0.5000'};
      return (
        ExploreDefinition(
          measures: measures,
          dimensions: [for (final (d, _) in dimensions) d],
          comparison: comparison,
        ),
        ExploreResult(
          asOf: DateTime(2026, 12, 16, 10),
          rows: [
            ExploreRow(
              keys: [
                for (final (d, label) in dimensions)
                  RowKey(dimension: d, value: label, label: label),
              ],
              values: values,
              share: share,
              comparison: values,
              changePct: share,
            ),
          ],
          totals: ExploreRow(values: values, share: share),
        ),
      );
    }

    Future<void> pumpAt(
      WidgetTester tester,
      (ExploreDefinition, ExploreResult) answer,
      Size surface, {
      double scale = 1,
    }) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await harness.pumpChild(
        tester,
        ExploreTable(
          definition: answer.$1,
          result: answer.$2,
          catalog: catalogFixture(),
        ),
        surface: surface,
        appTheme: true,
      );
      expect(tester.takeException(), isNull);
    }

    DataTable2 dataTable(WidgetTester tester) =>
        tester.widget<DataTable2>(find.byType(DataTable2));

    final twelve = [
      for (final m in catalogFixture().measures)
        if (m.unit == MeasureUnit.money) m.key,
    ].take(12).toList();
    const facility = (api.DimensionKey.facility, 'ZUMPANGO');

    for (final (name, surface, scale) in [
      ('desktop', AnalyticsHarness.desktop, 1.0),
      ('phone', AnalyticsHarness.phone, 1.0),
      ('phone, largest text', AnalyticsHarness.phone, 1.3),
    ]) {
      testWidgets('$name: with many measures the names keep their width and '
          'the last figure can be reached (#523)', (tester) async {
        final a = answer([facility], twelve);
        await pumpAt(tester, a, surface, scale: scale);

        final table = dataTable(tester);
        expect(table.fixedLeftColumns, 1);
        final names = table.columns.first as DataColumn2;
        expect(names.fixedWidth, isNotNull);
        expect(names.fixedWidth!, lessThanOrEqualTo(surface.width * 0.4));

        await tester.drag(
          find.byKey(Key('explore_cell_0_${wireOf(a.$1.measures.first)}')),
          const Offset(-20000, 0),
        );
        await tester.pumpAndSettle();
        // The last measure's change is the table's last column.
        final last = tester.getRect(find.text('cambio').last);
        expect(last.left, greaterThan(names.fixedWidth!));
        expect(last.right, lessThan(surface.width));
      });

      testWidgets('$name: each of a measure\'s headings says which figure it '
          'is, uncut (#521)', (tester) async {
        final a = answer([facility], twelve.take(2).toList());
        await pumpAt(tester, a, surface, scale: scale);

        for (final part in ['% del total', 'comparación', 'cambio']) {
          final texts = find.text(part);
          expect(texts, findsNWidgets(2), reason: part);
          for (final e
              in find
                  .descendant(of: texts, matching: find.byType(RichText))
                  .evaluate()) {
            final box = e.renderObject! as RenderParagraph;
            expect(box.didExceedMaxLines, isFalse, reason: part);
          }
        }
      });
    }

    testWidgets('grouped by date alone it fills its card, with Total in bold '
        '(#524)', (tester) async {
      await pumpAt(
        tester,
        answer(
          [(api.DimensionKey.date, '2026-11')],
          [api.MeasureKey.netSales],
          comparison: ExploreComparison.none,
        ),
        AnalyticsHarness.desktop,
      );

      final card = tester.getRect(find.byType(DataTable2));
      final cells = find.descendant(
        of: find.byType(DataTable2),
        matching: find.byType(Table),
      );
      expect(tester.getRect(cells.first).width, closeTo(card.width, 1));
      final total = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('Total'),
          matching: find.byType(RichText),
        ),
      );
      expect(total.text.style!.fontWeight, FontWeight.bold);
    });

    testWidgets('on a phone, short groupings all stay in view; long ones '
        'leave only the first (#542)', (tester) async {
      await pumpAt(
        tester,
        answer(
          [(api.DimensionKey.weekday, '1'), (api.DimensionKey.hour, '17:00')],
          [api.MeasureKey.netSales],
        ),
        AnalyticsHarness.phone,
      );
      expect(dataTable(tester).fixedLeftColumns, 2);

      await pumpAt(
        tester,
        answer(
          [
            (api.DimensionKey.product, 'VARILLA CORRUGADA DOBLADA 12 42 3/8'),
            (api.DimensionKey.salesperson, 'CHRISTIAN ALEJANDRO SALDAÑA'),
          ],
          [api.MeasureKey.netSales],
        ),
        AnalyticsHarness.phone,
      );
      expect(dataTable(tester).fixedLeftColumns, 1);
      // One figure fits whole beside it.
      final columns = dataTable(tester).columns.cast<DataColumn2>();
      expect(
        columns.first.fixedWidth! + columns[2].fixedWidth!,
        lessThan(AnalyticsHarness.phone.width),
      );
    });
  });

  testWidgets('a hidden measure and a measure the server never sent get no '
      'column', (tester) async {
    // gross_margin makes the request add cost_coverage hidden; the server
    // sent cost_coverage in the totals but no gross_margin (no cost right).
    await pump(
      tester,
      _definition(
        measures: const [api.MeasureKey.netSales, api.MeasureKey.grossMargin],
      ),
      exploreResultFixture(),
    );

    expect(find.byTooltip('Ventas netas'), findsOneWidget);
    expect(find.textContaining('Cobertura'), findsNothing);
    expect(find.textContaining('Utilidad bruta'), findsNothing);
    expect(
      find.byKey(const Key('explore_cell_total_cost_coverage')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('explore_cell_total_gross_margin')),
      findsNothing,
    );
  });

  testWidgets('a ratio change shows in percentage points', (tester) async {
    final fmt = await pump(
      tester,
      _definition(measures: const [api.MeasureKey.marginPct]),
      ExploreResult(
        asOf: DateTime(2026, 12, 16),
        rows: const [
          ExploreRow(
            keys: [
              RowKey(
                dimension: api.DimensionKey.salesperson,
                value: '7',
                label: 'Ana López',
              ),
            ],
            values: {'margin_pct': '0.3000'},
            comparison: {'margin_pct': '0.3110'},
            change: {'margin_pct': '-0.0110'},
            changePct: {'margin_pct': '-0.0354'},
          ),
        ],
        totals: const ExploreRow(
          values: {'margin_pct': '0.3000'},
          comparison: {'margin_pct': '0.3110'},
          change: {'margin_pct': '-0.0110'},
          changePct: {'margin_pct': '-0.0354'},
        ),
      ),
    );

    expect(
      find.text('-${fmt.display.percentPoints('-0.0110')} pts'),
      findsNWidgets(2),
    );
  });

  testWidgets('pages 50 received rows at a time, Total on every page and '
      'Otros on the last', (tester) async {
    await pump(tester, _definition(), _many(120));

    expect(find.byKey(const Key('explore_cell_0_net_sales')), findsOneWidget);
    expect(find.byKey(const Key('explore_cell_49_net_sales')), findsOneWidget);
    expect(find.byKey(const Key('explore_cell_50_net_sales')), findsNothing);
    expect(
      find.byKey(const Key('explore_cell_total_net_sales')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('explore_cell_others_net_sales')),
      findsNothing,
    );

    for (var page = 1; page <= 2; page++) {
      final next = find.byIcon(Icons.chevron_right);
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(
        find.byKey(Key('explore_cell_${page * 50}_net_sales')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('explore_cell_total_net_sales')),
        findsOneWidget,
      );
    }

    expect(find.byKey(const Key('explore_cell_119_net_sales')), findsOneWidget);
    expect(find.byKey(const Key('explore_cell_99_net_sales')), findsNothing);
    expect(
      find.byKey(const Key('explore_cell_others_net_sales')),
      findsOneWidget,
    );
  });

  testWidgets('the Total rows are not counted (#599)', (tester) async {
    await pump(tester, _definition(), _many(100));
    final info = MaterialLocalizations.of(
      tester.element(find.byType(ExploreTable)),
    );

    expect(
      find.text(info.pageRowsInfoTitle(1, 50, 101, false)),
      findsOneWidget,
    );
    for (var i = 0; i < 2; i++) {
      final next = find.byIcon(Icons.chevron_right);
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(
      find.text(info.pageRowsInfoTitle(101, 101, 101, false)),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('explore_cell_total_net_sales')),
      findsOneWidget,
    );
  });

  group('order without a sort or a Top (#601)', () {
    ExploreRow row(Map<api.DimensionKey, String> keys, String? value) =>
        ExploreRow(
          keys: [
            for (final MapEntry(:key, value: v) in keys.entries)
              RowKey(dimension: key, value: v, label: v),
          ],
          values: {'net_sales': value},
        );
    List<String> order(ExploreDefinition definition, List<ExploreRow> rows) => [
      for (final r in exploreRowsInOrder(
        definition,
        ExploreResult(
          asOf: DateTime(2026, 12, 16),
          rows: rows,
          totals: const ExploreRow(),
        ),
        api.MeasureKey.netSales,
      ))
        [for (final k in r.keys) k.value].join('/'),
    ];
    ExploreDefinition by(List<api.DimensionKey> dimensions) =>
        ExploreDefinition(
          measures: const [api.MeasureKey.netSales],
          dimensions: dimensions,
        );
    const customer = api.DimensionKey.customer;
    final rows = [
      row({customer: 'a'}, '9.00'),
      row({customer: 'b'}, null),
      row({customer: 'c'}, '10.00'),
      row({customer: 'd'}, '9.00'),
      row({customer: 'e'}, '-1.00'),
    ];

    test('largest first, ties as they came, no figure last', () {
      expect(order(by([customer]), rows), ['c', 'a', 'd', 'e', 'b']);
    });

    test('the user\'s order or Top stays', () {
      const asSent = ['a', 'b', 'c', 'd', 'e'];
      expect(order(by([customer]).copyWith(top: 5), rows), asSent);
      expect(
        order(
          by([customer]).copyWith(sort: ExploreSort.fromWire('customer')),
          rows,
        ),
        asSent,
      );
    });

    test('a grouping with its own order keeps it, and so do two groupings', () {
      const hour = api.DimensionKey.hour;
      const range = api.DimensionKey.agingBucket;
      expect(
        order(by([hour]), [
          row({hour: '8'}, '1.00'),
          row({hour: '9'}, '2.00'),
        ]),
        ['8', '9'],
      );
      expect(
        order(by([customer, range]), [
          row({customer: 'a', range: 'current'}, '1.00'),
          row({customer: 'a', range: '90+'}, '3.00'),
          row({customer: 'b', range: 'current'}, '2.00'),
        ]),
        ['a/current', 'a/90+', 'b/current'],
      );
    });
  });

  testWidgets('50 rows or fewer are not paged', (tester) async {
    await pump(tester, _definition(showOthers: false), _many(50));

    expect(find.byKey(const Key('explore_cell_49_net_sales')), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('a movement type row is named by its number, an unreadable one '
      'keeps the server label (spec 087 research R6)', (tester) async {
    RowKey type(String value) => RowKey(
      dimension: api.DimensionKey.movementType,
      value: value,
      label: value,
    );
    await pump(
      tester,
      const ExploreDefinition(
        measures: [api.MeasureKey.unitsIn],
        dimensions: [api.DimensionKey.movementType],
      ),
      ExploreResult(
        asOf: DateTime(2026, 12, 16),
        rows: [
          ExploreRow(keys: [type('12')], values: const {'units_in': '3.0000'}),
          ExploreRow(keys: [type('x9')], values: const {'units_in': '1.0000'}),
        ],
        totals: const ExploreRow(values: {'units_in': '4.0000'}),
      ),
    );

    expect(find.text('Conteo físico'), findsOneWidget);
    expect(find.text('12'), findsNothing);
    expect(find.text('x9'), findsOneWidget);
  });

  testWidgets('a dead-stock cell opens the stock list with the dead flag '
      '(spec 087 research R7)', (tester) async {
    Uri? opened;
    const definition = ExploreDefinition(
      measures: [api.MeasureKey.deadStockQuantity],
      dimensions: [api.DimensionKey.warehouse],
    );
    await harness.pumpRouter(
      tester,
      location: analyticsExplorePath,
      who: AnalyticsHarness.admin(),
      surface: _tall,
      routes: [
        GoRoute(
          path: analyticsExplorePath,
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(
              child: ExploreTable(
                definition: definition,
                catalog: catalogFixture(),
                result: ExploreResult(
                  asOf: DateTime(2026, 12, 16),
                  rows: [
                    ExploreRow(
                      keys: const [
                        RowKey(
                          dimension: api.DimensionKey.warehouse,
                          value: '3',
                          label: 'Matriz',
                        ),
                      ],
                      values: const {'dead_stock_quantity': '8.0000'},
                      drill: [
                        api.AnalyticsFilter(
                          (b) => b
                            ..dimension = api.DimensionKey.warehouse
                            ..values.add('3'),
                        ),
                      ],
                    ),
                  ],
                  totals: const ExploreRow(
                    values: {'dead_stock_quantity': '8.0000'},
                  ),
                ),
              ),
            ),
          ),
        ),
        GoRoute(
          path: analyticsDetailPath,
          builder: (_, state) {
            opened = state.uri;
            return const Scaffold(body: Text('Detalle'));
          },
        ),
      ],
    );

    await tester.tap(
      find.byKey(const Key('explore_cell_0_dead_stock_quantity')),
    );
    await tester.pumpAndSettle();

    expect(opened?.path, analyticsDetailPath);
    expect(opened?.queryParameters['kind'], 'stock');
    expect(opened?.queryParameters['flag'], 'dead');
    expect(opened?.queryParametersAll['f'], ['warehouse:3']);
  });

  group('names and headings (#566)', () {
    const long = 'TLAPALERIA  INSURGENTES (GUSTAVO GONZALEZ GARCIA )';

    Future<void> pumpNames(
      WidgetTester tester, {
      required Size surface,
      double scale = 1,
      List<api.MeasureKey> measures = const [api.MeasureKey.grossSales],
    }) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final values = {for (final m in measures) wireOf(m): '1234.00'};
      final share = {for (final m in measures) wireOf(m): '0.5000'};
      await harness.pumpChild(
        tester,
        ExploreTable(
          definition: ExploreDefinition(
            measures: measures,
            dimensions: const [api.DimensionKey.customer],
            comparison: ExploreComparison.none,
          ),
          result: ExploreResult(
            asOf: DateTime(2026, 12, 16, 10),
            rows: [
              ExploreRow(
                keys: const [
                  RowKey(
                    dimension: api.DimensionKey.customer,
                    value: '4',
                    label: long,
                  ),
                ],
                values: values,
                share: share,
              ),
            ],
            totals: ExploreRow(values: values, share: share),
          ),
          catalog: catalogFixture(),
        ),
        surface: surface,
        appTheme: true,
      );
      expect(tester.takeException(), isNull);
    }

    final many = [
      for (final m in catalogFixture().measures)
        if (m.unit == MeasureUnit.money) m.key,
    ].take(8).toList();

    for (final (surface, scale) in [
      (AnalyticsHarness.desktop, 1.0),
      (AnalyticsHarness.desktop, 1.3),
      (AnalyticsHarness.phone, 1.0),
      (AnalyticsHarness.phone, 1.3),
    ]) {
      testWidgets('a long customer name stays in its column at '
          '${surface.width.toInt()} × $scale', (tester) async {
        await pumpNames(tester, surface: surface, scale: scale, measures: many);
        final name = find.text(long);
        final figure = find.byKey(Key('explore_cell_0_${wireOf(many.first)}'));
        expect(
          tester.getRect(name).right,
          lessThanOrEqualTo(tester.getRect(figure).left),
        );
        expect(tester.widget<Text>(name).overflow, TextOverflow.ellipsis);
        expect(find.byTooltip(long), findsOneWidget);
        expect(
          find.byKey(const Key('explore_customer_360_4')).hitTestable(),
          findsOneWidget,
        );
      });
    }

    testWidgets(
      'with room to spare the share heading shows its measure whole',
      (tester) async {
        await pumpNames(tester, surface: AnalyticsHarness.desktop);
        final headings = find.descendant(
          of: find.text('Ventas brutas'),
          matching: find.byType(RichText),
        );
        expect(headings, findsNWidgets(2));
        for (final e in headings.evaluate()) {
          final box = e.renderObject! as RenderParagraph;
          expect(box.didExceedMaxLines, isFalse);
          expect(
            box.size.width + 0.01,
            greaterThanOrEqualTo(box.getMaxIntrinsicWidth(double.infinity)),
          );
        }
      },
    );
  });
}
