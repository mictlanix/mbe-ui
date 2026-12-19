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

/// Spec 089 (T017): Explorar's payments cells open the payments drill-down
/// with the cell's keys, for a user who holds CustomerPayments (8).

const _tall = Size(1600, 2000);

/// CustomerPayments (8) and ReceivedPayments (33) read: the payments
/// family and the payments drill-down.
const _paymentsReader = {
  SystemObject.customerPayments: 2,
  SystemObject.receivedPayments: 2,
};

api.AnalyticsFilter _drill(api.DimensionKey d, String v) => api.AnalyticsFilter(
  (b) => b
    ..dimension = d
    ..values.add(v),
);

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

const _collectedByMethod = ExploreDefinition(
  measures: [api.MeasureKey.collected],
  dimensions: [api.DimensionKey.paymentMethod],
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
        _row(api.DimensionKey.paymentMethod, '1', 'Efectivo', {
          'collected': '900.00',
        }),
        _row(api.DimensionKey.paymentMethod, '', '(none)', {
          'collected': '100.00',
        }),
      ],
      totals: const ExploreRow(values: {'collected': '1000.00'}),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    ExploreDefinition definition = _collectedByMethod,
    User? who,
  }) => harness.pumpRouter(
    tester,
    location: analyticsExplorePath,
    who: who ?? AnalyticsHarness.user(rights: _paymentsReader),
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

  testWidgets('a Cobrado cell opens the payments detail with the cell\'s '
      'keys and the collected flag', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('explore_cell_0_collected')));
    await tester.pumpAndSettle();

    final uri = opened.single;
    expect(uri.path, analyticsDetailPath);
    expect(uri.queryParameters['kind'], 'payments');
    expect(uri.queryParameters['flag'], 'collected');
    expect(uri.queryParametersAll['f'], ['payment_method:1']);
    expect(find.text('Detalle'), findsOneWidget);
  });

  testWidgets('the "none" method row does not tap', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('explore_cell_1_collected')));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
  });

  testWidgets('Reembolsos pagados opens the paid_out flag', (tester) async {
    harness.repository.queryResult = ExploreResult(
      asOf: DateTime(2026, 12, 16, 10),
      rows: [
        _row(api.DimensionKey.paymentMethod, '4', 'Tarjeta', {
          'refunds_paid_out': '50.00',
        }),
      ],
      totals: const ExploreRow(values: {'refunds_paid_out': '50.00'}),
    );
    await pump(
      tester,
      definition: _collectedByMethod.copyWith(
        measures: const [api.MeasureKey.refundsPaidOut],
      ),
    );

    await tester.tap(find.byKey(const Key('explore_cell_0_refunds_paid_out')));
    await tester.pumpAndSettle();

    final uri = opened.single;
    expect(uri.queryParameters['kind'], 'payments');
    expect(uri.queryParameters['flag'], 'paid_out');
    expect(uri.queryParametersAll['f'], ['payment_method:4']);
  });

  testWidgets('without CustomerPayments (8) the cells do not tap', (
    tester,
  ) async {
    await pump(
      tester,
      who: AnalyticsHarness.user(rights: AnalyticsHarness.paymentsOnly),
    );

    await tester.tap(find.byKey(const Key('explore_cell_0_collected')));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
    expect(find.text('Detalle'), findsNothing);
  });
}
