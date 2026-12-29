import 'package:built_value/serializer.dart' show FullType;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/accounts/data/party_account_mapper.dart';
import 'package:mbe_ui/features/accounts/data/receivables_analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/data/analytics_mapper.dart';
import 'package:mbe_ui/features/analytics/data/customer360_mapper.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/domain/receivables_detail_link.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_dashboard_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/analytics_detail_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_result_view.dart';

import '../../../unit/features/accounts/collection_fixtures.dart';
import '../../../unit/features/accounts/receivables_fixtures.dart';
import '../../../unit/features/analytics/analytics_fixtures.dart';
import '../../../unit/features/analytics/customer360_fixtures.dart';
import '../accounts/receivables_harness.dart' show ReceivablesHarness;
import 'analytics_harness.dart';

/// #556 (mbe-api#414): a receivable month-end never recorded comes back as
/// null figures or an empty list with `analytics.history_missing`. Every
/// screen says so, and none reads it as "nobody owes anything". Cliente 360's
/// is in customer360_screen_test.dart.

final _october = DateTime(2026, 10, 31);
final _november = DateTime(2026, 11, 30);

const _warnings = [
  {
    'code': 'analytics.history_missing',
    'detail': 'SERVER TEXT',
    'params': {
      'month_ends': ['2026-10-31', '2026-11-30'],
    },
  },
];

const _text =
    'Sin saldos registrados al cierre de 2026-10-31, 2026-11-30. Lo que '
    'depende de esos saldos aparece vacío porque faltan datos, no porque no '
    'haya adeudos.';

T _wire<T>(Map<String, Object?> json) =>
    appSerializers.deserialize({
          ...json,
          'warnings': _warnings,
        }, specifiedType: FullType(T))!
        as T;

void main() {
  group('the mapped month-ends', () {
    final both = [_october, _november];

    test('from every answer that can carry the warning', () {
      expect(
        mapPage(
          _wire<api.AccountsSummaryResponse>(pageJson()),
        ).missingMonthEnds,
        both,
      );
      expect(
        mapExploreResult(
          _wire<api.AnalyticsQueryResponse>(queryResponseJson()),
        ).missingMonthEnds,
        both,
      );
      expect(
        mapCollectionPerformance(
          _wire<api.AnalyticsQueryResponse>(collectionResponseJson()),
        ).missingMonthEnds,
        both,
      );
      expect(
        mapFamilyDashboard(
          AnalyticsFamily.receivables,
          _wire<api.AnalyticsDashboardResponse>(dashboardResponseJson()),
        ).missingMonthEnds,
        both,
      );
      expect(
        mapDetailPage(
          _wire<api.AnalyticsDetailResponse>(receivablesDetailResponseJson()),
          pageIndex: 0,
        ).missingMonthEnds,
        both,
      );
      expect(
        mapCustomer360(
          _wire<api.AnalyticsCustomerResponse>(customer360Json()),
        ).missingMonthEnds,
        both,
      );
    });

    test('Cuentas por cobrar\'s null totals are no totals, not an error or 0 '
        '(#607)', () {
      final page = mapPage(
        _wire<api.AccountsSummaryResponse>({
          ...pageJson(items: [], total: 0),
          'totals': {'owed': null, 'overdue': null, 'buckets': null},
        }),
      );

      expect(page.totals, isNull);
      expect(page.items, isEmpty);
      expect(page.missingMonthEnds, both);
    });
  });

  void expectNote(String k) => expect(
    find.descendant(of: key(k), matching: find.text(_text)),
    findsOneWidget,
  );

  group('Cuentas por cobrar', () {
    late ReceivablesHarness harness;
    setUp(() => harness = ReceivablesHarness());

    for (final surface in const [Size(1400, 1000), Size(390, 844)]) {
      testWidgets('an unrecorded month-end shows the note, not the empty list '
          '(${surface.width.toInt()})', (tester) async {
        harness.repository.pageResult = harness.repository.pageResult.copyWith(
          items: [],
          total: 0,
          totals: null,
          asOf: _november,
          missingMonthEnds: [_october, _november],
        );
        await harness.pump(
          tester,
          location: '/sales/receivables?as-of=2026-11-30',
          surface: surface,
        );

        expectNote('receivables_history_missing');
        expect(find.text('No hay cuentas por cobrar abiertas.'), findsNothing);
        expect(key('receivables_totals'), findsNothing);
        expect(find.text('Reintentar'), findsNothing);
      });
    }

    testWidgets('one behind the collection figures shows the note over the '
        'list', (tester) async {
      harness.analytics.collectionResult = aCollectionPerformance().copyWith(
        missingMonthEnds: [_october, _november],
      );
      await harness.pump(tester);

      expectNote('receivables_history_missing');
      expect(key('receivables_table'), findsOneWidget);
    });

    testWidgets('no note without the warning', (tester) async {
      await harness.pump(tester);
      expect(key('receivables_history_missing'), findsNothing);
    });
  });

  group('analytics', () {
    late AnalyticsHarness harness;
    setUp(() => harness = AnalyticsHarness());

    Future<void> pump(WidgetTester tester, String location) =>
        harness.pumpRouter(
          tester,
          location: location,
          who: AnalyticsHarness.admin(),
          surface: const Size(1280, 4000),
          routes: [
            GoRoute(
              path: analyticsPath,
              builder: (_, state) => Scaffold(
                body: AnalyticsDashboardScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ),
            GoRoute(
              path: analyticsDetailPath,
              builder: (_, state) =>
                  AnalyticsDetailScreen(query: DetailQuery.fromUri(state.uri)),
            ),
          ],
        );

    testWidgets('Tablero: only the section that reads it', (tester) async {
      harness.repository.dashboardHandler = (_, family) async {
        final base = familyDashboardFixture(family);
        return FamilyDashboard(
          family: family,
          asOf: base.asOf,
          start: base.start,
          end: base.end,
          comparisonStart: base.comparisonStart,
          comparisonEnd: base.comparisonEnd,
          kpis: base.kpis,
          missingMonthEnds: family == AnalyticsFamily.receivables
              ? [_october, _november]
              : const [],
        );
      };
      await pump(tester, analyticsPath);

      expectNote('analytics_history_missing_receivables');
      expect(key('analytics_history_missing_sales'), findsNothing);
    });

    testWidgets('the receivables drill-down: the note instead of an empty '
        'list', (tester) async {
      harness.repository.receivablesDetailResult = DetailPage(
        asOf: _november,
        page: const CatalogPage(
          items: [],
          total: 0,
          pageIndex: 0,
          pageSize: kDetailPageSize,
        ),
        sums: const {'amount': '0.00'},
        missingMonthEnds: [_october, _november],
      );
      await pump(tester, receivablesDetailLocation(asOf: _november));

      expectNote('analytics_detail_history_missing');
      expect(key('analytics_detail_sums'), findsNothing);
      expect(
        find.text('No hay documentos a esta fecha con estos filtros.'),
        findsNothing,
      );
    });

    for (final (name, rows) in [
      (
        'with rows',
        [
          const ExploreRow(values: {'receivable': null}),
        ],
      ),
      ('empty', const <ExploreRow>[]),
    ]) {
      testWidgets('Explorar $name: the note, and no "sin resultados"', (
        tester,
      ) async {
        harness.repository.queryResult = ExploreResult(
          asOf: _november,
          start: _november,
          end: _november,
          rows: rows,
          totals: const ExploreRow(values: {'receivable': null}),
          missingMonthEnds: [_october, _november],
        );
        await harness.pumpChild(
          tester,
          ExploreResultView(
            definition: const ExploreDefinition(
              measures: [api.MeasureKey.receivable],
            ),
            catalog: catalogFixture(),
            onViewChanged: (_) {},
          ),
          who: AnalyticsHarness.admin(),
          surface: const Size(1600, 4000),
        );

        expectNote('explore_history_missing');
        expect(key('explore_empty_result'), findsNothing);
      });
    }
  });
}
