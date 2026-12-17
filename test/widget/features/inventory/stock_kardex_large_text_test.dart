import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/design/text_scale.dart';

import '../../../unit/features/inventory/stock_fixtures.dart';
import 'inventory_harness.dart';

/// Spec 071 T025 (constitution §V, quickstart step 12): at the largest text
/// level, Existencias with long product names, the product view with its
/// totals and in-transit section, and the Kardex with its two strips and a
/// linked row must not overflow at a supported desktop width. The platform
/// scale stands in for the user's extra-large level, as in
/// `inventory_counts_large_text_test.dart`.
void main() {
  const desktop = Size(1280, 800);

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
}
