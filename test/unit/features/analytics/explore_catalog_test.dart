import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';

CatalogMeasure _m(
  api.MeasureKey key,
  api.Family family,
  Set<api.DimensionKey> dimensions,
) => CatalogMeasure(
  key: key,
  fallbackLabel: key.name,
  unit: MeasureUnit.money,
  family: family,
  dimensions: dimensions,
);

void main() {
  final catalog = ExploreCatalog(
    measures: [
      _m(api.MeasureKey.netSales, api.Family.sales, {
        api.DimensionKey.date,
        api.DimensionKey.product,
        api.DimensionKey.customer,
      }),
      _m(api.MeasureKey.collected, api.Family.payments, {
        api.DimensionKey.date,
        api.DimensionKey.customer,
      }),
      _m(api.MeasureKey.grossSales, api.Family.sales, {api.DimensionKey.date}),
    ],
  );

  test('applies is true only for a dimension the measure lists', () {
    expect(
      catalog.applies(api.MeasureKey.netSales, api.DimensionKey.product),
      isTrue,
    );
    expect(
      catalog.applies(api.MeasureKey.collected, api.DimensionKey.product),
      isFalse,
    );
    expect(
      catalog.applies(api.MeasureKey.units, api.DimensionKey.date),
      isFalse,
    );
  });

  test('disabledReason names the first chosen measure that rejects', () {
    expect(
      catalog.disabledReason(api.DimensionKey.product, [
        api.MeasureKey.netSales,
        api.MeasureKey.collected,
        api.MeasureKey.grossSales,
      ]),
      api.MeasureKey.collected,
    );
    expect(
      catalog.disabledReason(api.DimensionKey.product, [
        api.MeasureKey.grossSales,
        api.MeasureKey.collected,
      ]),
      api.MeasureKey.grossSales,
    );
  });

  test('disabledReason is null when all accept, or nothing is chosen', () {
    expect(
      catalog.disabledReason(api.DimensionKey.date, [
        api.MeasureKey.netSales,
        api.MeasureKey.collected,
      ]),
      isNull,
    );
    expect(catalog.disabledReason(api.DimensionKey.product, []), isNull);
  });

  test('disabledReason ignores a measure the catalog lacks', () {
    expect(
      catalog.disabledReason(api.DimensionKey.date, [api.MeasureKey.units]),
      isNull,
    );
  });

  test('measuresByFamily groups in catalog order', () {
    final grouped = catalog.measuresByFamily;
    expect(grouped.keys, [api.Family.sales, api.Family.payments]);
    expect(grouped[api.Family.sales]!.map((m) => m.key), [
      api.MeasureKey.netSales,
      api.MeasureKey.grossSales,
    ]);
  });

  test('an empty catalog is empty', () {
    expect(const ExploreCatalog().isEmpty, isTrue);
    expect(const ExploreCatalog().measuresByFamily, isEmpty);
  });

  test('kMeasureFamilyReadPairs equals the pairs derived from the maps', () {
    expect(kMeasureFamilyReadPairs, [
      for (final objects in kFamilyObjects.values)
        for (final o in objects) (o, AccessRight.read),
      for (final objects in kExploreOnlyFamilyObjects.values)
        for (final o in objects) (o, AccessRight.read),
    ]);
  });

  test('the explore-only families are commissions 112 and purchases 20/75', () {
    expect(
      {
        for (final e in kExploreOnlyFamilyObjects.entries)
          e.key: e.value.map((o) => o.value).toList(),
      },
      {
        api.Family.commissions: [112],
        api.Family.purchases: [20, 75],
      },
    );
  });
}
