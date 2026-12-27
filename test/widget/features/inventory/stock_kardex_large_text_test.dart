import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';

import '../../../unit/features/inventory/kardex_fixtures.dart';
import '../../../unit/features/inventory/stock_fixtures.dart';
import 'inventory_harness.dart';

/// Spec 071 T025 (constitution §V, quickstart step 12): at the largest text
/// level, Existencias with long product names, the product view with its
/// totals and in-transit section, and the Kardex with its two strips and a
/// linked row must not overflow at a supported desktop width. The platform
/// scale stands in for the user's extra-large level, as in
/// `inventory_counts_large_text_test.dart`.
///
/// Spec 087 T030: Existencias (chips, KPIs with cost, the total strip) and
/// the Kardex (cards with cost) at the phone width and the desktop width.
void main() {
  const desktop = Size(1280, 800);
  const phone = Size(390, 844);

  setUpAll(() => registerFallbackValue(KardexSelection.initial()));

  void useExtraLargeText(WidgetTester tester) {
    tester.platformDispatcher.textScaleFactorTestValue =
        TextSizeLevel.extraLarge.factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  testWidgets('the product view with its totals, several warehouses and '
      'in-transit at the largest text level does not overflow', (tester) async {
    useExtraLargeText(tester);
    final harness = InventoryHarness();
    await harness.pumpProductStock(
      tester,
      aProductStock(
        warehouses: [
          aStockRow(warehouseId: 3, onHand: '12345.678', incoming: '5'),
          aStockRow(
            warehouseId: 4,
            onHand: '-98765.432',
            reserved: '1',
            available: '-98766.432',
          ),
          aStockRow(warehouseId: 5, onHand: '0', reserved: '0', available: '0'),
        ],
        inTransit: [
          anInTransitStock(),
          anInTransitStock(facilityId: 5, warehouseId: 11, onHand: '-3.5'),
        ],
      ),
      surface: desktop,
    );

    expect(key('product_stock_totals'), findsOneWidget);
    expect(key('product_stock_table'), findsOneWidget);
    expect(key('product_stock_in_transit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  /// Long names and codes, negative and large figures, an uncosted pair.
  List<StockPair> stockPairs() => [
    aStockPair(
      productCode: '0073073807780',
      productName: 'Cemento gris saco 50 kg uso general resistente al agua',
      onHand: '-98765.4320',
      reserved: '12345.6780',
      available: '-111111.1100',
      inTransit: '99999.9990',
      suggested: '12345.0000',
      value: '-9087654.32',
    ),
    aStockPair(
      productId: 8,
      productCode: '0147084008123',
      productName: 'Varilla corrugada 3/8 pulgada por 12 metros grado 42',
      available: '-1.0000',
      value: null,
      unitCost: null,
    ),
  ];

  InventoryHarness stockHarness() {
    final h = InventoryHarness()..today = DateTime(2026, 12, 17);
    when(
      () => h.warehouses.get(warehouseId: any(named: 'warehouseId')),
    ).thenAnswer(
      (i) async => aWarehouse(i.namedArguments[#warehouseId] as int),
    );
    h.stockAnalytics
      ..listResult = aStockAnalyticsPage(
        items: stockPairs(),
        sums: const {
          'quantity': '1159110.4251',
          'suggested': '101044.1604',
          'value': '96159998.60',
        },
      )
      ..countHandler = (_, view) async => 6963;
    return h;
  }

  for (final (name, surface) in [('phone', phone), ('desktop', desktop)]) {
    testWidgets('Existencias at the $name width with cost, chips, KPIs and '
        'the total strip at the largest text level does not overflow', (
      tester,
    ) async {
      useExtraLargeText(tester);
      final h = stockHarness();
      await h.pumpStock(
        tester,
        who: InventoryHarness.stockUser(cost: true),
        location: '/inventory/stock?warehouse=3',
        surface: surface,
      );

      expect(key('stock_views'), findsOneWidget);
      expect(key('stock_kpis'), findsOneWidget);
      expect(key('stock_kpi_turnover'), findsOneWidget);
      expect(key('stock_table'), findsOneWidget);
      expect(key('stock_total'), findsOneWidget);
      expect(key('stock_total_to_reorder'), findsOneWidget);
      // Each product code whole; the name gives way (#378).
      for (final code in ['0073073807780', '0147084008123']) {
        final paragraph = tester.renderObject<RenderParagraph>(find.text(code));
        expect(paragraph.didExceedMaxLines, isFalse, reason: code);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Kardex at the $name width with cost at the largest text '
        'level does not overflow', (tester) async {
      useExtraLargeText(tester);
      final h = InventoryHarness();
      when(() => h.kardex.page(any())).thenAnswer(
        (_) async => aKardexPage(
          opening: '-12345.6780',
          closing: '-11111.1110',
          unitsIn: '99999.9990',
          unitsOut: '98765.4320',
          unitCost: '123456.78',
          openingValue: '-1524234.56',
          closingValue: '-1371741.90',
          rows: [
            aKardexEntry(
              balanceValue: '-1524234.56',
              movementValue: '-1524234.56',
            ),
            aKardexEntry(
              documentId: 58,
              reference: 58,
              movementType: 8,
              quantity: '-12345.6780',
              balance: '-98765.4320',
              balanceValue: null,
            ),
            aKardexEntry(movementType: 10, documentId: null, reference: 4321),
          ],
        ),
      );
      await h.pumpKardex(
        tester,
        who: InventoryHarness.kardexUser().copyWith(
          privileges: [
            ...InventoryHarness.kardexUser().privileges,
            const Privilege(
              systemObject: SystemObject.grossProfitsByProduct,
              rawValue: 2,
            ),
          ],
        ),
        location:
            '/inventory/kardex?product=7&warehouse=3&from=2026-10-19&to=2026-11-17',
        surface: surface,
      );

      expect(key('kardex_summary'), findsOneWidget);
      expect(key('kardex_unit_cost'), findsOneWidget);
      expect(key('kardex_table'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
