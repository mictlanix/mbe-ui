import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/data/fiscal_suppliers_repository_impl.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_suppliers_screen.dart';

import '../../../golden/golden_harness.dart' show loadGoldenFonts;
import '../../../unit/features/analytics/fake_fiscal_suppliers_repository.dart';
import '../../../unit/features/analytics/fiscal_suppliers_fixtures.dart';
import 'analytics_harness.dart';

/// Spec 091 T031 (constitution §V, mbe-ui#458): Fiscal y proveedores at the
/// phone width (360) and at the largest text size. Nothing overflows, no
/// amount is ellipsized, the page is one vertical scroll and the filters
/// sheet opens. Real fonts are loaded, as in the other large-text tests.
void main() {
  late AnalyticsHarness harness;
  late FakeFiscalSuppliersRepository fake;

  setUpAll(loadGoldenFonts);

  setUp(() {
    harness = AnalyticsHarness();
    fake = FakeFiscalSuppliersRepository();
  });

  Future<void> pump(WidgetTester tester, Size surface, {double? scale}) async {
    tester.platformDispatcher.textScaleFactorTestValue =
        scale ?? TextSizeLevel.extraLarge.factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await harness.pumpRouter(
      tester,
      location: analyticsFiscalPath,
      who: AnalyticsHarness.admin(),
      surface: surface,
      appTheme: true,
      extraOverrides: [
        fiscalSuppliersRepositoryProvider.overrideWithValue(fake),
      ],
      routes: [
        GoRoute(
          path: analyticsFiscalPath,
          builder: (_, state) => Scaffold(
            body: FiscalSuppliersScreen(query: ListQuery.fromUri(state.uri)),
          ),
        ),
      ],
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  /// Texts that were cut, outside the app bar.
  List<String> cutTexts() => [
    for (final e in find.byType(RichText).evaluate())
      if ((e.renderObject! as RenderParagraph).didExceedMaxLines)
        (e.widget as RichText).text.toPlainText(),
  ];

  Finder scrollable() => find
      .descendant(
        of: find.byKey(const Key('fiscal_scroll')),
        matching: find.byType(Scrollable),
      )
      .first;

  const small = Size(360, 780);

  for (final (name, surface, scale) in [
    ('phone, normal text', small, 1.0),
    ('phone, largest text', small, TextSizeLevel.extraLarge.factor),
    ('desktop, largest text', AnalyticsHarness.desktop, null),
  ]) {
    testWidgets('$name: nothing overflows and no amount is cut', (
      tester,
    ) async {
      await pump(tester, surface, scale: scale);

      for (final k in [
        'fiscal_kpis',
        'fiscal_types',
        'fiscal_purchases_table',
      ]) {
        final f = key(k);
        if (f.evaluate().isEmpty) {
          await tester.scrollUntilVisible(f, 300, scrollable: scrollable());
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: k);
      }
      // Names may wrap or be capped at a column; an amount never is.
      expect(
        cutTexts().where((t) => RegExp(r'^[\$\d,.\-% ]+$').hasMatch(t)),
        isEmpty,
      );
    });
  }

  testWidgets('phone, largest text: a long supplier name does not push the '
      'figures off the screen', (tester) async {
    fake.purchasesResult = aPurchasesTable(
      salePrice: true,
      spread: true,
      rows: [
        aPurchasesRow(
          label: 'DISTRIBUIDORA DE MATERIALES PARA CONSTRUCCIÓN DEL CENTRO',
          salePrice: true,
          spread: true,
        ),
      ],
    );
    await pump(tester, small);
    await tester.scrollUntilVisible(
      key('fiscal_purchases_table'),
      300,
      scrollable: scrollable(),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(key('fiscal_purchases_row_86')).width,
      lessThan(small.width * 0.4),
    );
  });

  testWidgets('phone, largest text: the filters sheet opens', (tester) async {
    await pump(tester, small);
    await tester.tap(key('fiscal_filters'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(key('fiscal_issuer'), findsOneWidget);
  });

  testWidgets('phone: the KPIs sit two by two, inside the screen, and the '
      'tables stay inside the width', (tester) async {
    await pump(tester, small, scale: 1.0);

    final a = tester.getRect(key('fiscal_kpi_invoiced'));
    final b = tester.getRect(key('fiscal_kpi_invoices'));
    final c = tester.getRect(key('fiscal_kpi_output_vat'));
    expect(a.top, b.top, reason: 'two in a row');
    expect(c.top, greaterThan(a.top), reason: 'the third starts a new row');
    expect(b.right, lessThanOrEqualTo(small.width));

    for (final k in ['fiscal_types', 'fiscal_purchases_table']) {
      if (key(k).evaluate().isEmpty) {
        await tester.scrollUntilVisible(key(k), 300, scrollable: scrollable());
      }
      final r = tester.getRect(key(k));
      expect(r.left, greaterThanOrEqualTo(0), reason: k);
      expect(r.right, lessThanOrEqualTo(small.width), reason: k);
    }
  });
}
