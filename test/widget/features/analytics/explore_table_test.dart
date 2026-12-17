import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_table.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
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
      'Sin valor, Otros and a Total row', (tester) async {
    final fmt = await pump(tester, _definition(), exploreResultFixture());

    expect(
      _text(tester, const Key('explore_cell_0_net_sales')),
      fmt.display.currency('600000.00'),
    );
    // Sent as null: empty, never zero.
    expect(_text(tester, const Key('explore_cell_1_gross_sales')), '');
    expect(find.text('Sin valor'), findsOneWidget);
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
    expect(find.text('Ventas netas · % del total'), findsOneWidget);
    expect(find.text('Ventas netas · comparación'), findsOneWidget);
    expect(find.text('Ventas netas · cambio'), findsOneWidget);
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

    expect(find.text('Ventas netas · comparación'), findsNothing);
    expect(find.text('Ventas netas · cambio'), findsNothing);
    expect(find.text('Ventas netas · % del total'), findsOneWidget);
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

    expect(find.text('Ventas netas'), findsOneWidget);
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

  testWidgets('50 rows or fewer are not paged', (tester) async {
    await pump(tester, _definition(showOthers: false), _many(50));

    expect(find.byKey(const Key('explore_cell_49_net_sales')), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });
}
