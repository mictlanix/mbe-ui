import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_scope.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_filter_section.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_result_view.dart';
import 'package:mbe_ui/features/catalog/data/label_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/label_item.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_settings.dart';
import 'package:mbe_ui/features/commissions/presentation/shared/commission_lookups.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

const _commission = api.MeasureKey.commission;
const _sales = api.MeasureKey.netSales;

final _catalog = ExploreCatalog(
  measures: [
    for (final (key, family) in [
      (_commission, api.Family.commissions),
      (_sales, api.Family.sales),
    ])
      CatalogMeasure(
        key: key,
        fallbackLabel: key.name,
        unit: catalogFixture().measure(_sales)!.unit,
        family: family,
        dimensions: const {api.DimensionKey.label},
      ),
  ],
  dimensions: const {
    api.DimensionKey.label: CatalogDimension(
      key: api.DimensionKey.label,
      fallbackLabel: 'Label',
    ),
  },
);

/// A reader of Commissions (112) limited to branch 51: Explorar asks for
/// every branch's commissions (#627) and names the commission labels (#626).
void main() {
  late AnalyticsHarness harness;
  setUp(() => harness = AnalyticsHarness());

  final reader = AnalyticsHarness.user(
    rights: const {
      SystemObject.commissionsBySalesPerson: 2,
      SystemObject.salesByCustomer: 2,
      SystemObject.labels: 2,
    },
  );

  group('the branch', () {
    Future<AccountsScope> scope(
      WidgetTester tester,
      User who, {
      required bool only,
    }) async {
      await harness.pumpChild(tester, const SizedBox(), who: who);
      return harness.container.read(analyticsScopeProvider(only));
    }

    testWidgets('every one for commissions alone, their own beside another '
        'measure', (tester) async {
      expect(await scope(tester, reader, only: true), isA<WideAccountsScope>());
      expect(
        await scope(tester, reader, only: false),
        isA<ScopedAccountsScope>(),
      );
    });

    testWidgets('their own without 112', (tester) async {
      expect(
        await scope(tester, AnalyticsHarness.user(), only: true),
        isA<ScopedAccountsScope>(),
      );
    });

    for (final (measures, facility) in [
      (const [_commission], null),
      (const [_commission, _sales], 51),
      (const [_sales], 51),
    ]) {
      testWidgets('${measures.map((m) => m.name)} asks for $facility', (
        tester,
      ) async {
        harness.repository.queryResult = exploreResultFixture();
        await harness.pumpChild(
          tester,
          ExploreResultView(
            definition: ExploreDefinition(
              measures: measures,
              comparison: ExploreComparison.none,
              view: ExploreView.table,
            ),
            catalog: _catalog,
            onViewChanged: (_) {},
          ),
          who: reader,
        );

        expect(harness.repository.queryCalls.single.facility, facility);
      });
    }
  });

  group('the label filter', () {
    for (final (measure, name) in [
      (_commission, 'CONCRETOS'),
      (_sales, 'PLOMERIA'),
    ]) {
      testWidgets('${measure.name}: label 1 is $name, in the filter and the '
          'picker', (tester) async {
        ExploreDefinition? changed;
        Future<void> pump(List<ExploreFilter> filters) => harness.pumpChild(
          tester,
          ExploreFilterSection(
            definition: ExploreDefinition(
              measures: [measure],
              filters: filters,
            ),
            catalog: _catalog,
            onChanged: (d) => changed = d,
          ),
          who: reader,
          extraOverrides: [
            commissionLabelsProvider.overrideWith(
              (_) async => [
                CommissionLabel(id: 1, name: 'CONCRETOS', rate: Decimal.zero),
              ],
            ),
            allLabelsProvider.overrideWith(
              (_) async => const [LabelItem(labelId: 1, name: 'PLOMERIA')],
            ),
          ],
        );

        await pump(const [
          ExploreFilter(dimension: api.DimensionKey.label, value: '1'),
        ]);
        expect(find.text(name), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await pump(const []);
        await tester.tap(find.byKey(const Key('explore_filter_label_add')));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilterChip, name));
        expect(changed!.filters.single.value, '1');
        expect(changed!.filters.single.label, name);
      });
    }
  });
}
