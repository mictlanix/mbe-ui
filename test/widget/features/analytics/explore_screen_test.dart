import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_screen.dart';

import 'analytics_harness.dart';

void main() {
  late AnalyticsHarness harness;
  setUp(() => harness = AnalyticsHarness());

  Future<GoRouter> pump(
    WidgetTester tester,
    String location, {
    Size surface = const Size(1280, 2400),
  }) => harness.pumpRouter(
    tester,
    location: location,
    who: AnalyticsHarness.admin(),
    surface: surface,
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
}
