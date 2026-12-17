import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/app/router/shell_safe_router.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/reports/reports_screen.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';

import '../unit/features/analytics/analytics_fixtures.dart';
import '../unit/features/analytics/fake_analytics_repository.dart';
import '../widget/features/analytics/analytics_harness.dart'
    show AnalyticsHarness;
import 'golden_harness.dart';

class _FixedAuthNotifier extends AuthNotifier {
  @override
  Future<AuthState> build() async =>
      AuthState.authenticated(token: 't', user: AnalyticsHarness.admin());
}

const _bySalesperson =
    '$analyticsExplorePath?m=net_sales&m=gross_sales&d=salesperson';

/// The fixture result with a local "as of", so the figure does not move
/// with the machine's time zone.
ExploreResult _salespersonResult() {
  final f = exploreResultFixture();
  return ExploreResult(
    asOf: DateTime(2026, 12, 16, 10),
    effectiveGrain: f.effectiveGrain,
    rows: f.rows,
    others: f.others,
    totals: f.totals,
  );
}

/// Net sales by weekday × hour, Monday to Sunday, 8 to 19.
ExploreResult _heatmapResult() => ExploreResult(
  asOf: DateTime(2026, 12, 16, 10),
  rows: [
    for (var weekday = 1; weekday <= 7; weekday++)
      for (var hour = 8; hour < 20; hour++)
        ExploreRow(
          keys: [
            RowKey(
              dimension: api.DimensionKey.weekday,
              value: '$weekday',
              label: '$weekday',
            ),
            RowKey(
              dimension: api.DimensionKey.hour,
              value: '$hour',
              label: '$hour',
            ),
          ],
          values: {'net_sales': '${(weekday * (hour - 7) % 13) * 1000}.00'},
        ),
  ],
  totals: const ExploreRow(values: {'net_sales': '100000.00'}),
);

/// Spec 086 T035 — Explorar (chart and table, table only, heatmap) and
/// Reportes, light and dark, compact (narrow) and expanded (wide), over a
/// router so the screens can write their address. Faked data, today fixed.
void main() {
  late FakeAnalyticsRepository repository;

  setUpAll(loadGoldenFonts);
  setUp(() => repository = FakeAnalyticsRepository());

  Future<void> matrix(
    WidgetTester tester,
    String name,
    String location,
    Widget Function(GoRouterState state) screen,
  ) => expectGoldenMatrix(
    tester,
    name,
    (brightness, width) {
      final router = ShellSafeGoRouter(
        initialLocation: location,
        routes: [
          GoRoute(
            path: Uri.parse(location).path,
            builder: (_, state) => Scaffold(body: screen(state)),
          ),
        ],
      );
      addTearDown(router.dispose);
      return Router.withConfig(
        key: ValueKey('$brightness$width'),
        config: router,
      );
    },
    overrides: [
      authProvider.overrideWith(_FixedAuthNotifier.new),
      analyticsRepositoryProvider.overrideWithValue(repository),
      analyticsTodayProvider.overrideWithValue(AnalyticsHarness.today),
      facilityDisplayNameProvider.overrideWith(
        (ref, id) async => 'Sucursal $id',
      ),
    ],
  );

  Widget explore(GoRouterState state) =>
      ExploreScreen(query: ListQuery.fromUri(state.uri));

  testWidgets('Explorar: chart and table', (tester) async {
    repository.queryResult = _salespersonResult();
    await matrix(tester, 'analytics_explore_chart', _bySalesperson, explore);
  });

  testWidgets('Explorar: table only', (tester) async {
    repository.queryResult = _salespersonResult();
    await matrix(
      tester,
      'analytics_explore_table',
      '$_bySalesperson&vista=tabla',
      explore,
    );
  });

  testWidgets('Explorar: heatmap', (tester) async {
    repository.queryResult = _heatmapResult();
    await matrix(
      tester,
      'analytics_explore_heatmap',
      '$analyticsExplorePath?m=net_sales&d=weekday&d=hour&vista=calor',
      explore,
    );
  });

  testWidgets('Reportes', (tester) async {
    await matrix(
      tester,
      'analytics_reports',
      analyticsReportsPath,
      (state) => ReportsScreen(query: ListQuery.fromUri(state.uri)),
    );
  });
}
