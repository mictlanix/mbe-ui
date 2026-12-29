import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/customer360/customer360_screen.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/customer_repository.dart';

import '../../../golden/golden_harness.dart' show loadGoldenFonts;
import '../../../unit/features/analytics/customer360_fixtures.dart';
import 'analytics_harness.dart';

class _MockCustomerRepository extends Mock implements CustomerRepository {}

/// Spec 088 T037 (constitution §V, contracts/ui-contract.md "Cliente 360"
/// compact tier): Cliente 360 with every section, long names and large
/// figures, at the largest text size, at 390 × 844 and 1280 × 800. Nothing
/// overflows and no text outside a table is cut. Real fonts are loaded, as
/// in `analytics_detail_compact_test.dart`.
///
/// Truncated cells inside the tables, and the app-bar title, are accepted at
/// phone width (the tables scroll sideways inside themselves), so the cut
/// check skips them.
void main() {
  late AnalyticsHarness harness;

  setUpAll(loadGoldenFonts);

  setUp(() {
    harness = AnalyticsHarness();
    harness.repository
      ..customerResult = aCustomer360(
        lastPurchase: DateTime(2026, 12, 10),
        sales: const Customer360Sales(
          values: {
            'net_sales': '98765432.10',
            'refunds': '1234567.89',
            'collected': '87654321.00',
            'gross_margin': '-12345678.90',
            'margin_pct': '-0.1250',
            'cost_coverage': '0.0782',
          },
          change: {'net_sales': '-5432109.87'},
        ),
        topProducts: const Customer360TopProducts(
          items: [
            CustomerTopProduct(
              productId: 77,
              code: null,
              name:
                  'FC250282014TDC1 CONCRETO PREMEZCLADO F\'C 250 KG/CM2 '
                  'REVENIMIENTO 14 CM TAMAÑO MÁXIMO 20 MM',
              netSales: '45678901.23',
              units: '1234567.8900',
            ),
          ],
          others: '9876543.21',
          othersUnits: '98765.4321',
        ),
      )
      ..detailResult = DetailPage(
        asOf: DateTime(2026, 12, 16, 10),
        page: CatalogPage(
          items: [
            api.AnalyticsDetailItem(
              (b) => b
                ..kind = api.DetailKind.refunds
                ..id = 300
                ..folio = 'D-1234567'
                ..date = DateTime.utc(2026, 11, 3, 18)
                ..amount = '1234567.89',
            ),
          ],
          total: 1,
          pageIndex: 0,
          pageSize: kDetailPageSize,
        ),
        sums: const {'amount': '1234567.89'},
      );
  });

  Future<void> pump(
    WidgetTester tester,
    Size surface, {
    String code = 'C-000009',
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue =
        TextSizeLevel.extraLarge.factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final customers = _MockCustomerRepository();
    when(() => customers.get(customerId: 9)).thenAnswer(
      (_) async => Customer(
        customerId: 9,
        code: code,
        name: 'Ferretería El Clavo',
        creditLimit: '50000.00',
        creditDays: 30,
        priceList: const PriceListRef(id: 1, name: 'General'),
        status: EntityStatus.active,
      ),
    );
    await harness.pumpRouter(
      tester,
      location: '/analytics/customers/9',
      // Wide scope and every right: the branch button, every section.
      who: AnalyticsHarness.admin(facilityId: null),
      surface: surface,
      appTheme: true,
      extraOverrides: [customerRepositoryProvider.overrideWithValue(customers)],
      routes: [
        GoRoute(
          path: analyticsPath,
          builder: (_, _) => const Scaffold(body: Text('tablero')),
        ),
        GoRoute(
          path: '$analyticsCustomersPath/:customerId',
          builder: (context, state) => Customer360Screen(
            customerId: int.tryParse(state.pathParameters['customerId']!),
            query: ListQuery.fromUri(state.uri),
          ),
        ),
      ],
    );
    expect(tester.takeException(), isNull);
  }

  /// Every text outside the tables and the app bar shows whole.
  void expectNothingCut(WidgetTester tester) {
    final skipped = {
      const Key('customer360_title'),
      const Key('customer360_top_products_table'),
      const Key('customer360_refunds_table'),
    };
    bool inSkipped(Element e) {
      var found = false;
      e.visitAncestorElements((a) {
        found = skipped.contains(a.widget.key);
        return !found;
      });
      return found;
    }

    final cut = [
      for (final e in find.byType(RichText).evaluate())
        if (!inSkipped(e) &&
            (e.renderObject! as RenderParagraph).didExceedMaxLines)
          (e.widget as RichText).text.toPlainText(),
    ];
    expect(cut, isEmpty);
  }

  /// Scrolls the page until [k] is built and on screen.
  Future<void> reach(WidgetTester tester, String k) async {
    await tester.scrollUntilVisible(
      key(k),
      200,
      scrollable: find
          .descendant(
            of: key('customer360_scroll'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  for (final (tier, surface) in [
    ('phone', AnalyticsHarness.phone),
    ('desktop', AnalyticsHarness.desktop),
  ]) {
    testWidgets('$tier at the largest text size: every section lays out, '
        'nothing overflows and nothing is cut', (tester) async {
      await pump(tester, surface);

      expect(key('customer360_subline'), findsOne);
      expect(key('customer360_filters'), findsOne);
      expect(key('customer360_kpis'), findsOne);
      for (final section in [
        'customer360_credit',
        'customer360_aging',
        'customer360_top_products',
        'customer360_refunds_table',
      ]) {
        await reach(tester, section);
        expect(tester.takeException(), isNull, reason: section);
        expectNothingCut(tester);
      }
      // The page never scrolls sideways.
      expect(tester.getRect(find.byType(AppBar)).width, surface.width);
    });
  }

  testWidgets('phone: a long code and the credit days fit under the name, '
      'inside the bar (#561)', (tester) async {
    await pump(tester, AnalyticsHarness.phone, code: 'OLCA5580296428');

    final bar = tester.getRect(find.byType(AppBar));
    final name = tester.getRect(key('customer360_title'));
    final subline = tester.getRect(key('customer360_subline'));
    expect(name.top, greaterThanOrEqualTo(bar.top));
    expect(subline.top, greaterThanOrEqualTo(name.bottom));
    // Clear of the 3 px brand line.
    expect(subline.bottom, lessThan(bar.bottom - 3));
    expectNothingCut(tester);
    // The dates have a line of their own under the chips.
    expect(
      tester.getRect(key('customer360_scope')).top,
      greaterThanOrEqualTo(tester.getRect(key('customer360_filters')).bottom),
    );
  });

  testWidgets('phone: one column in order, the KPIs two by two, and the '
      'whole page scrolls as one', (tester) async {
    await pump(tester, AnalyticsHarness.phone);

    // The KPI cards are half the row each.
    final row = tester.getRect(key('customer360_kpis'));
    final netSales = tester.getRect(key('customer360_kpi_net_sales'));
    final refunds = tester.getRect(key('customer360_kpi_refunds'));
    expect(netSales.width, lessThan(row.width / 2));
    expect(refunds.top, netSales.top);
    expect(refunds.left, greaterThan(netSales.right));

    // One vertical scroll holds the bar and the sections: scrolling to the
    // refunds moves the filters bar off the top.
    final barTop = tester.getTopLeft(key('customer360_filters')).dy;
    await reach(tester, 'customer360_refunds_table');
    final filters = key('customer360_filters');
    if (filters.evaluate().isNotEmpty) {
      expect(tester.getTopLeft(filters).dy, lessThan(barTop));
    }

    // Crédito, Antigüedad, Productos, Devoluciones, top to bottom.
    await tester.drag(
      find
          .descendant(
            of: key('customer360_scroll'),
            matching: find.byType(Scrollable),
          )
          .first,
      const Offset(0, 20000),
    );
    await tester.pumpAndSettle();
    double top(String k) => tester.getTopLeft(key(k)).dy;
    expect(top('customer360_credit'), lessThan(top('customer360_aging')));
    expect(top('customer360_aging'), lessThan(top('customer360_top_products')));
    expect(
      top('customer360_top_products'),
      lessThan(top('customer360_refunds')),
    );
  });
}
