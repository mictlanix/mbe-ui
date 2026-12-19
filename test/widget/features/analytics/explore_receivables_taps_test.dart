import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_result_view.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// Spec 088 US6 (T033, T034): receivables taps in Explorar, the customer
/// label's link to Cliente 360, and the "Sin agente" row.

const _tall = Size(1600, 2000);

/// SalesOrders (7) and Accounts receivable (18) read: the receivables
/// family, Cliente 360 and the receivables drill-down.
const _receivablesReader = {
  SystemObject.salesOrders: 2,
  SystemObject.accountsReceivable: 2,
};

api.AnalyticsFilter _drill(api.DimensionKey d, String v) => api.AnalyticsFilter(
  (b) => b
    ..dimension = d
    ..values.add(v),
);

/// A row keyed by [d] = [value]; an empty [value] is the server's "(none)"
/// row: a null key value and drill `[""]`.
ExploreRow _row(
  api.DimensionKey d,
  String value,
  String label,
  Map<String, String?> values,
) => ExploreRow(
  keys: [
    RowKey(dimension: d, value: value.isEmpty ? null : value, label: label),
  ],
  values: values,
  drill: [_drill(d, value)],
);

ExploreResult _result(List<ExploreRow> rows, Map<String, String?> totals) =>
    ExploreResult(
      asOf: DateTime(2026, 12, 16, 10),
      rows: rows,
      totals: ExploreRow(values: totals),
    );

const _overdueByAgent = ExploreDefinition(
  measures: [api.MeasureKey.receivableOverdue],
  dimensions: [api.DimensionKey.salesAgent],
  comparison: ExploreComparison.none,
);

const _byCustomer = ExploreDefinition(
  measures: [api.MeasureKey.receivable],
  dimensions: [api.DimensionKey.customer],
  comparison: ExploreComparison.none,
);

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
    Widget record(Uri uri, String text) {
      opened.add(uri);
      return Text(text);
    }

    await harness.pumpRouter(
      tester,
      location: analyticsExplorePath,
      who: who ?? AnalyticsHarness.user(rights: _receivablesReader),
      surface: _tall,
      routes: [
        GoRoute(
          path: analyticsExplorePath,
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(
              child: ExploreResultView(
                definition: definition.copyWith(view: ExploreView.table),
                catalog: catalogFixture(),
                onViewChanged: (_) {},
              ),
            ),
          ),
        ),
        GoRoute(
          path: analyticsDetailPath,
          builder: (_, state) => record(state.uri, 'Detalle'),
        ),
        GoRoute(
          path: '$analyticsCustomersPath/:customerId',
          builder: (_, state) => record(state.uri, 'Cliente 360'),
        ),
      ],
    );
  }

  group('by agent (T033, T034)', () {
    setUp(() {
      harness.repository.queryResult = _result(
        [
          _row(api.DimensionKey.salesAgent, '12', 'Ana López', {
            'receivable_overdue': '700.00',
          }),
          _row(api.DimensionKey.salesAgent, '', '(none)', {
            'receivable_overdue': '300.00',
          }),
        ],
        {'receivable_overdue': '1000.00'},
      );
    });

    testWidgets('tapping Vencido for an agent opens the receivables detail '
        'with the agent filter and the overdue flag', (tester) async {
      await pump(tester, _overdueByAgent);

      await tester.tap(
        find.byKey(const Key('explore_cell_0_receivable_overdue')),
      );
      await tester.pumpAndSettle();

      final uri = opened.single;
      expect(uri.path, analyticsDetailPath);
      expect(uri.queryParameters['kind'], 'receivables');
      expect(uri.queryParameters['flag'], 'overdue');
      expect(uri.queryParametersAll['f'], ['sales_agent:12']);
      expect(find.text('Detalle'), findsOneWidget);
    });

    testWidgets('the "(none)" agent reads Sin agente and opens the '
        'receivables without an agent (mbe-api#388)', (tester) async {
      await pump(tester, _overdueByAgent);

      expect(find.text('Sin agente'), findsOneWidget);
      expect(find.text('(none)'), findsNothing);
      expect(find.text('Sin valor'), findsNothing);
      await tester.tap(
        find.byKey(const Key('explore_cell_1_receivable_overdue')),
      );
      await tester.pumpAndSettle();
      final uri = opened.single;
      expect(uri.queryParameters['kind'], 'receivables');
      expect(uri.queryParametersAll['f'], ['sales_agent:']);
    });

    testWidgets('without SalesOrders (7) the cells do not tap', (tester) async {
      await pump(
        tester,
        _overdueByAgent,
        who: AnalyticsHarness.user(
          rights: const {SystemObject.accountsReceivable: 2},
        ),
      );

      await tester.tap(
        find.byKey(const Key('explore_cell_0_receivable_overdue')),
      );
      await tester.pumpAndSettle();
      expect(opened, isEmpty);
    });
  });

  group('customer link (T033)', () {
    setUp(() {
      harness.repository.queryResult = _result(
        [
          _row(api.DimensionKey.customer, '4', 'Constructora Rivera', {
            'receivable': '900.00',
          }),
        ],
        {'receivable': '900.00'},
      );
    });

    testWidgets('a customer name opens Cliente 360', (tester) async {
      await pump(tester, _byCustomer);

      await tester.tap(find.byKey(const Key('explore_customer_360_4')));
      await tester.pumpAndSettle();

      expect(opened.single.path, '$analyticsCustomersPath/4');
      expect(find.text('Cliente 360'), findsOneWidget);
    });

    testWidgets('Cliente 360 opens at the period and branch the server used '
        '(mbe-api#388)', (tester) async {
      harness.repository.queryResult = ExploreResult(
        asOf: DateTime(2026, 12, 16, 10),
        rows: [
          _row(api.DimensionKey.customer, '4', 'Constructora Rivera', {
            'receivable': '900.00',
          }),
        ],
        totals: const ExploreRow(values: {'receivable': '900.00'}),
        start: DateTime(2026, 11, 30),
        end: DateTime(2026, 11, 30),
      );
      await pump(tester, _byCustomer.copyWith(facility: 8));

      await tester.tap(find.byKey(const Key('explore_customer_360_4')));
      await tester.pumpAndSettle();

      expect(opened.single.queryParameters, {
        'desde': '2026-11-30',
        'hasta': '2026-11-30',
        'sucursal': '8',
      });
    });

    testWidgets('is absent without a sales or receivables right', (
      tester,
    ) async {
      await pump(
        tester,
        _byCustomer,
        who: AnalyticsHarness.user(rights: AnalyticsHarness.paymentsOnly),
      );

      expect(find.byKey(const Key('explore_customer_360_4')), findsNothing);
      expect(find.text('Constructora Rivera'), findsOneWidget);
    });

    testWidgets('a row not keyed by customer has no link', (tester) async {
      harness.repository.queryResult = _result(
        [
          _row(api.DimensionKey.salesAgent, '12', 'Ana López', {
            'receivable': '900.00',
          }),
        ],
        {'receivable': '900.00'},
      );
      await pump(
        tester,
        _byCustomer.copyWith(dimensions: const [api.DimensionKey.salesAgent]),
      );

      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith(
                'explore_customer_360_',
              ),
        ),
        findsNothing,
      );
    });
  });
}
