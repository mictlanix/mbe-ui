import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_scope_text.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// The IVA part of the scope line shows only where it matters (#597).
void main() {
  testWidgets('only when a measure changes with it, named beside an amount '
      'that does not', (tester) async {
    final harness = AnalyticsHarness();
    await harness.pumpChild(tester, const SizedBox());
    final l10n = AppLocalizations.of(
      tester.element(find.byType(SizedBox).last),
    )!;
    String scope(List<api.MeasureKey> measures, {bool vat = false}) =>
        exploreScopeText(
          l10n: l10n,
          fmt: harness.container.read(formattersProvider),
          definition: ExploreDefinition(measures: measures, vatIncluded: vat),
          catalog: catalogFixture(),
          today: DateTime(2026, 12, 16),
          branch: 'X',
          filters: const [],
          result: exploreResultFixture(),
        );

    expect(scope([api.MeasureKey.receivable]), isNot(contains('IVA')));
    expect(scope([api.MeasureKey.netSales]), contains('· Sin IVA ·'));
    expect(
      scope([api.MeasureKey.netSales], vat: true),
      contains('· Con IVA ·'),
    );
    // A count beside it is no amount to misread.
    expect(
      scope([api.MeasureKey.netSales, api.MeasureKey.orders]),
      contains('· Sin IVA ·'),
    );
    expect(
      scope([api.MeasureKey.netSales, api.MeasureKey.receivable]),
      contains('· Sin IVA (Ventas netas) ·'),
    );
  });
}
