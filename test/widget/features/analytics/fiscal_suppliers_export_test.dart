import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/data/fiscal_suppliers_repository_impl.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_suppliers_screen.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import '../../../unit/features/analytics/fake_fiscal_suppliers_repository.dart';
import 'analytics_harness.dart';

/// Spec 091 T026: Exportar… on the page.
void main() {
  late AnalyticsHarness harness;
  late FakeFiscalSuppliersRepository fake;

  setUp(() {
    harness = AnalyticsHarness();
    fake = FakeFiscalSuppliersRepository();
  });

  Future<void> pump(
    WidgetTester tester, {
    User? who,
    Size surface = const Size(1280, 2600),
  }) => harness.pumpRouter(
    tester,
    location: analyticsFiscalPath,
    who: who ?? AnalyticsHarness.admin(),
    surface: surface,
    extraOverrides: [fiscalSuppliersRepositoryProvider.overrideWithValue(fake)],
    routes: [
      GoRoute(
        path: analyticsFiscalPath,
        builder: (context, state) => Scaffold(
          body: FiscalSuppliersScreen(query: ListQuery.fromUri(state.uri)),
        ),
      ),
    ],
  );

  /// The kinds the page asked the server to list, for the counts.
  List<api.DetailKind> asked() => [
    for (final q in harness.repository.detailCalls) q.kind,
  ];

  User user(Map<SystemObject, int> rights) =>
      AnalyticsHarness.user(rights: rights);

  testWidgets('with both sections the button offers each list', (tester) async {
    await pump(tester);
    expect(key('fiscal_export'), findsOneWidget);

    await tester.tap(key('fiscal_export'));
    await tester.pumpAndSettle();
    expect(key('fiscal_export_invoices'), findsOneWidget);
    expect(key('fiscal_export_purchases'), findsOneWidget);
  });

  testWidgets('choosing Facturación exports the documents with every status '
      'named', (tester) async {
    await pump(tester);

    await tester.tap(key('fiscal_export'));
    await tester.pumpAndSettle();
    await tester.tap(key('fiscal_export_invoices'));
    await tester.pumpAndSettle();

    expect(key('analytics_export_choose'), findsOneWidget);
    final q = harness.repository.detailCalls.firstWhere(
      (q) => q.kind == api.DetailKind.invoices,
    );
    expect(q.start, DateTime(2026, 11));
    expect(q.end, DateTime(2026, 11, 30));
    expect(
      [
        for (final f in q.filters)
          if (f.dimension == api.DimensionKey.documentStatus) f.value,
      ],
      ['stamped', 'cancelled', 'pending'],
    );
  });

  testWidgets('choosing Compras exports the purchase lines under the '
      'section\'s filters', (tester) async {
    await pump(tester);

    await tester.tap(key('fiscal_export'));
    await tester.pumpAndSettle();
    await tester.tap(key('fiscal_export_purchases'));
    await tester.pumpAndSettle();

    expect(key('analytics_export_choose'), findsOneWidget);
    expect(asked(), contains(api.DetailKind.purchases));
  });

  testWidgets('with one section it opens that export directly', (tester) async {
    await pump(tester, who: user({SystemObject.fiscalDocuments: 2}));

    expect(key('fiscal_export_invoices'), findsNothing);
    await tester.tap(key('fiscal_export'));
    await tester.pumpAndSettle();
    expect(key('analytics_export_choose'), findsOneWidget);
    expect(asked(), isNot(contains(api.DetailKind.purchases)));
  });

  testWidgets('a purchases-only holder of 20 exports Compras directly', (
    tester,
  ) async {
    await pump(tester, who: user({SystemObject.purchasesOrders: 2}));

    await tester.tap(key('fiscal_export'));
    await tester.pumpAndSettle();
    expect(key('analytics_export_choose'), findsOneWidget);
    expect(asked(), [api.DetailKind.purchases]);
  });

  testWidgets('absent without the right to open the lists (48 and 75 '
      'alone)', (tester) async {
    await pump(
      tester,
      who: user({
        SystemObject.fiscalDocumentsReport: 2,
        SystemObject.productsBySupplierReport: 2,
      }),
    );
    expect(key('fiscal_export'), findsNothing);
  });

  testWidgets('an empty list turns the export off', (tester) async {
    harness.repository.detailResult = detailPageFixture(total: 0);
    await pump(tester, who: user({SystemObject.fiscalDocuments: 2}));

    await tester.tap(key('fiscal_export'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(key('analytics_export_choose'), findsNothing);
  });

  testWidgets('on a phone it is an icon', (tester) async {
    await pump(
      tester,
      who: user({SystemObject.fiscalDocuments: 2}),
      surface: const Size(390, 900),
    );
    expect(
      find.descendant(
        of: key('fiscal_export'),
        matching: find.byIcon(Icons.download_outlined),
      ),
      findsOneWidget,
    );
    expect(find.text('Exportar…'), findsNothing);
  });
}
