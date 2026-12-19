import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_result_view.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// Spec 090 (T023): Explorar's commission cells open the commission lines
/// behind them for a user who holds Commissions (112).

const _tall = Size(1600, 2000);

api.AnalyticsFilter _drill(api.DimensionKey d, String v) => api.AnalyticsFilter(
  (b) => b
    ..dimension = d
    ..values.add(v),
);

ExploreRow _row(String value, String label, Map<String, String?> values) =>
    ExploreRow(
      keys: [
        RowKey(
          dimension: api.DimensionKey.label,
          value: value.isEmpty ? null : value,
          label: label,
        ),
      ],
      values: values,
      drill: [_drill(api.DimensionKey.label, value)],
    );

const _byLabel = ExploreDefinition(
  measures: [api.MeasureKey.commission],
  dimensions: [api.DimensionKey.label],
  comparison: ExploreComparison.none,
);

void main() {
  late AnalyticsHarness harness;
  late List<Uri> opened;

  setUp(() {
    harness = AnalyticsHarness();
    opened = [];
    harness.repository.queryResult = ExploreResult(
      asOf: DateTime(2026, 12, 16, 10),
      rows: [
        _row('3', 'FERRETERÍA', {
          'commission': '900.00',
          'commission_base': '9000.00',
          'commission_lines': '12',
        }),
        _row('', '(none)', {
          'commission': '100.00',
          'commission_base': '1000.00',
          'commission_lines': '2',
        }),
      ],
      totals: const ExploreRow(values: {'commission': '1000.00'}),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    ExploreDefinition definition = _byLabel,
    User? who,
  }) => harness.pumpRouter(
    tester,
    location: analyticsExplorePath,
    who:
        who ??
        AnalyticsHarness.user(
          rights: const {SystemObject.commissionsBySalesPerson: 2},
        ),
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
        builder: (_, state) {
          opened.add(state.uri);
          return const Text('Detalle');
        },
      ),
    ],
  );

  for (final measure in [
    api.MeasureKey.commission,
    api.MeasureKey.commissionBase,
    api.MeasureKey.commissionLines,
  ]) {
    testWidgets('a ${measure.name} cell opens the commission lines with the '
        'cell\'s keys', (tester) async {
      await pump(tester, definition: _byLabel.copyWith(measures: [measure]));

      await tester.tap(find.byKey(Key('explore_cell_0_${wireOf(measure)}')));
      await tester.pumpAndSettle();

      final uri = opened.single;
      expect(uri.path, analyticsDetailPath);
      expect(uri.queryParameters['kind'], 'commission_lines');
      expect(uri.queryParametersAll['f'], ['label:3']);
    });
  }

  testWidgets('the "none" label row does not tap', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('explore_cell_1_commission')));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
  });

  testWidgets('without Commissions (112) the cells do not tap', (tester) async {
    await pump(
      tester,
      who: AnalyticsHarness.user(rights: const {SystemObject.salesOrders: 2}),
    );

    await tester.tap(find.byKey(const Key('explore_cell_0_commission')));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
    expect(find.text('Detalle'), findsNothing);
  });
}
