import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/reports/reports_screen.dart';

import 'analytics_harness.dart';

void main() {
  late AnalyticsHarness harness;
  // The drill-down is pushed, so the router's own location stays put.
  Uri? pushed;
  setUp(() {
    harness = AnalyticsHarness();
    pushed = null;
  });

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
        path: analyticsReportsPath,
        // The shell gives the screen its Scaffold.
        builder: (_, state) =>
            Scaffold(body: ReportsScreen(query: ListQuery.fromUri(state.uri))),
      ),
      GoRoute(
        path: analyticsExplorePath,
        builder: (_, _) => const Scaffold(body: Text('explorar')),
      ),
      GoRoute(
        path: analyticsDetailPath,
        builder: (_, state) {
          pushed = state.uri;
          return const Scaffold(body: Text('detalle'));
        },
      ),
    ],
  );

  testWidgets('admin sees the three groups', (tester) async {
    await pump(tester, analyticsReportsPath);

    expect(key('reports_group_ventas'), findsOne);
    expect(key('reports_group_productos'), findsOne);
    expect(key('reports_group_utilidad'), findsOne);
  });

  testWidgets('a report opens Explorar with its definition', (tester) async {
    final router = await pump(tester, analyticsReportsPath);

    await tester.tap(key('reports_item_sales_by_customer'));
    await tester.pumpAndSettle();

    final uri = router.routerDelegate.currentConfiguration.uri;
    expect(uri.path, analyticsExplorePath);
    expect(uri.queryParametersAll['m'], ['net_sales', 'orders']);
    expect(uri.queryParameters['d'], 'customer');
    expect(uri.queryParameters['top'], '25');
  });

  testWidgets('Partidas vendidas opens the lines drill-down for Este mes', (
    tester,
  ) async {
    await pump(tester, analyticsReportsPath);

    await tester.tap(key('reports_item_lines_sold'));
    await tester.pumpAndSettle();

    final uri = pushed!;
    expect(uri.path, analyticsDetailPath);
    expect(uri.queryParameters['kind'], 'lines');
    expect(uri.queryParameters['from'], '2026-12-01');
    expect(uri.queryParameters['to'], '2026-12-16');
  });

  testWidgets('a search with no match says so', (tester) async {
    await pump(tester, '$analyticsReportsPath?search=zzz');

    expect(key('reports_no_match'), findsOne);
    expect(find.text('Ningún reporte coincide con «zzz»'), findsOne);
  });

  testWidgets('the choice dialog enables Ver pedidos once one is set', (
    tester,
  ) async {
    await pump(tester, analyticsReportsPath);

    await tester.tap(key('reports_item_orders_of_customer_or_salesperson'));
    await tester.pumpAndSettle();

    expect(key('reports_choice_dialog'), findsOne);
    expect(key('reports_choice_customer'), findsOne);
    expect(key('reports_choice_salesperson'), findsOne);
    final confirm = find.descendant(
      of: key('reports_choice_confirm'),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      matchRoot: true,
    );
    expect(tester.widget<ButtonStyleButton>(confirm).onPressed, isNull);
  });
}
