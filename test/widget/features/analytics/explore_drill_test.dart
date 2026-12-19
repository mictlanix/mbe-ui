import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_result_view.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

const _tall = Size(1600, 2000);

/// Net and gross sales by salesperson, branch 51, VAT included: the cells
/// map to different lists (orders, lines), so the row itself never taps.
const _bySalesperson = ExploreDefinition(
  measures: [api.MeasureKey.netSales, api.MeasureKey.grossSales],
  dimensions: [api.DimensionKey.salesperson],
  facility: 51,
  vatIncluded: true,
);

api.AnalyticsFilter _drill(api.DimensionKey d, String v) => api.AnalyticsFilter(
  (b) => b
    ..dimension = d
    ..values.add(v),
);

ExploreRow _row(
  api.DimensionKey d,
  String value,
  Map<String, String?> values,
) => ExploreRow(
  keys: [RowKey(dimension: d, value: value, label: 'Fila $value')],
  values: values,
  drill: [_drill(d, value)],
);

ExploreResult _result(List<ExploreRow> rows, Map<String, String?> totals) =>
    ExploreResult(
      asOf: DateTime(2026, 12, 16, 10),
      rows: rows,
      others: ExploreRow(values: totals),
      totals: ExploreRow(values: totals),
    );

/// Records every detail page opened, once per push.
class _Detail extends StatefulWidget {
  const _Detail(this.uri, this.opened);

  final Uri uri;
  final List<Uri> opened;

  @override
  State<_Detail> createState() => _DetailState();
}

class _DetailState extends State<_Detail> {
  @override
  void initState() {
    super.initState();
    widget.opened.add(widget.uri);
  }

  @override
  Widget build(BuildContext context) => const Text('Detalle');
}

void main() {
  late AnalyticsHarness harness;
  late List<Uri> opened;

  setUp(() {
    harness = AnalyticsHarness();
    opened = [];
  });

  Future<void> pump(
    WidgetTester tester,
    ExploreDefinition definition, {
    User? who,
  }) async {
    await harness.pumpRouter(
      tester,
      location: analyticsExplorePath,
      who: who ?? AnalyticsHarness.admin(),
      surface: _tall,
      routes: [
        GoRoute(
          path: analyticsExplorePath,
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(
              child: ExploreResultView(
                // The table alone: the chart repeats the row labels.
                definition: definition.copyWith(view: ExploreView.table),
                catalog: catalogFixture(),
                onViewChanged: (_) {},
              ),
            ),
          ),
        ),
        GoRoute(
          path: analyticsDetailPath,
          builder: (_, state) => _Detail(state.uri, opened),
        ),
      ],
    );
  }

  Future<void> tapKey(WidgetTester tester, String k) async {
    await tester.tap(key(k));
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    GoRouter.of(tester.element(find.text('Detalle'))).pop();
    await tester.pumpAndSettle();
  }

  testWidgets('a Ventas brutas cell opens the lines of the row, with the '
      'period, branch and VAT; the Ventas netas cell opens orders', (
    tester,
  ) async {
    await pump(tester, _bySalesperson);

    await tapKey(tester, 'explore_cell_0_gross_sales');
    final lines = opened.single;
    expect(lines.path, analyticsDetailPath);
    expect(lines.queryParameters['kind'], 'lines');
    expect(lines.queryParametersAll['f'], ['salesperson:7']);
    expect(lines.queryParameters['from'], '2026-12-01');
    expect(lines.queryParameters['to'], '2026-12-16');
    expect(lines.queryParameters['facility'], '51');
    expect(lines.queryParameters['vat'], 'included');

    await back(tester);
    await tapKey(tester, 'explore_cell_0_net_sales');
    expect(opened, hasLength(2));
    expect(opened.last.queryParameters['kind'], 'orders');
    expect(opened.last.queryParametersAll['f'], ['salesperson:7']);
  });

  testWidgets('cells that disagree leave the row itself inert', (tester) async {
    await pump(tester, _bySalesperson);

    await tester.tap(find.text('Ana López'));
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
  });

  testWidgets('grouped by product, an orders cell opens lines', (tester) async {
    harness.repository.queryResult = _result(
      [
        _row(api.DimensionKey.product, '9', {'orders': '4'}),
      ],
      {'orders': '4'},
    );
    await pump(
      tester,
      const ExploreDefinition(
        measures: [api.MeasureKey.orders],
        dimensions: [api.DimensionKey.product],
      ),
    );

    await tapKey(tester, 'explore_cell_0_orders');
    expect(opened.single.queryParameters['kind'], 'lines');
    expect(opened.single.queryParametersAll['f'], ['product:9']);
  });

  testWidgets('a Devoluciones cell opens refunds', (tester) async {
    harness.repository.queryResult = _result(
      [
        _row(api.DimensionKey.salesperson, '7', {
          'refunds': '50.00',
          'gross_sales': '900.00',
        }),
      ],
      {'refunds': '50.00', 'gross_sales': '900.00'},
    );
    await pump(
      tester,
      const ExploreDefinition(
        measures: [api.MeasureKey.refunds, api.MeasureKey.grossSales],
        dimensions: [api.DimensionKey.salesperson],
      ),
    );

    await tapKey(tester, 'explore_cell_0_refunds');
    expect(opened.single.queryParameters['kind'], 'refunds');
  });

  testWidgets('a row whose cells agree opens anywhere, and a cell tap opens '
      'once', (tester) async {
    harness.repository.queryResult = _result(
      [
        _row(api.DimensionKey.salesperson, '7', {
          'gross_sales': '900.00',
          'units_sold': '12',
        }),
      ],
      {'gross_sales': '900.00', 'units_sold': '12'},
    );
    await pump(
      tester,
      const ExploreDefinition(
        measures: [api.MeasureKey.grossSales, api.MeasureKey.unitsSold],
        dimensions: [api.DimensionKey.salesperson],
      ),
    );

    await tester.tap(find.text('Fila 7'));
    await tester.pumpAndSettle();
    expect(opened.single.queryParameters['kind'], 'lines');
    expect(opened.single.queryParametersAll['f'], ['salesperson:7']);

    await back(tester);
    await tapKey(tester, 'explore_cell_0_units_sold');
    expect(opened, hasLength(2));
    expect(find.text('Detalle'), findsOneWidget);
  });

  testWidgets('a row of only unmapped measures is inert', (tester) async {
    harness.repository.queryResult = _result(
      [
        _row(api.DimensionKey.salesperson, '7', {'credit_sales': '300.00'}),
      ],
      {'credit_sales': '300.00'},
    );
    await pump(
      tester,
      const ExploreDefinition(
        measures: [api.MeasureKey.creditSales],
        dimensions: [api.DimensionKey.salesperson],
      ),
    );

    expect(
      find.ancestor(
        of: key('explore_cell_0_credit_sales'),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
    await tapKey(tester, 'explore_cell_0_credit_sales');
    await tester.tap(find.text('Fila 7'));
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('Otros and Total are inert, even when the rows tap', (
    tester,
  ) async {
    harness.repository.queryResult = _result(
      [
        _row(api.DimensionKey.salesperson, '7', {
          'gross_sales': '900.00',
          'units_sold': '12',
        }),
      ],
      {'gross_sales': '900.00', 'units_sold': '12'},
    );
    await pump(
      tester,
      const ExploreDefinition(
        measures: [api.MeasureKey.grossSales, api.MeasureKey.unitsSold],
        dimensions: [api.DimensionKey.salesperson],
      ),
    );

    for (final k in [
      'explore_cell_others_gross_sales',
      'explore_cell_total_gross_sales',
    ]) {
      expect(
        find.ancestor(of: key(k), matching: find.byType(InkWell)),
        findsNothing,
        reason: k,
      );
      await tapKey(tester, k);
    }
    await tester.tap(find.text('Otros'));
    await tester.tap(find.text('Total'));
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
  });

  testWidgets('without SalesOrders READ, sales cells do not tap', (
    tester,
  ) async {
    await pump(tester, _bySalesperson, who: AnalyticsHarness.user());

    await tapKey(tester, 'explore_cell_0_gross_sales');
    await tapKey(tester, 'explore_cell_0_net_sales');
    await tester.tap(find.text('Ana López'));
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
  });

  group('cost coverage link', () {
    const byMargin = ExploreDefinition(
      measures: [api.MeasureKey.grossMargin],
      dimensions: [api.DimensionKey.salesperson],
      facility: 51,
      filters: [ExploreFilter(dimension: api.DimensionKey.brand, value: '3')],
    );

    setUp(() {
      harness.repository.queryResult = _result(
        [
          _row(api.DimensionKey.salesperson, '7', {
            'gross_margin': '30.00',
            'cost_coverage': '0.9500',
          }),
        ],
        {'gross_margin': '30.00', 'cost_coverage': '0.9500'},
      );
    });

    testWidgets('opens the uncosted lines over the definition', (tester) async {
      await pump(tester, byMargin);

      await tapKey(tester, 'explore_note_coverage_link');
      final uri = opened.single;
      expect(uri.queryParameters['kind'], 'lines');
      expect(uri.queryParameters['flag'], 'without_cost');
      expect(uri.queryParametersAll['f'], ['brand:3']);
      expect(uri.queryParameters['from'], '2026-12-01');
      expect(uri.queryParameters['to'], '2026-12-16');
      expect(uri.queryParameters['facility'], '51');
    });

    testWidgets('is absent without the right to open lines', (tester) async {
      await pump(tester, byMargin, who: AnalyticsHarness.user());

      expect(key('explore_note_coverage_link'), findsNothing);
    });
  });
}
