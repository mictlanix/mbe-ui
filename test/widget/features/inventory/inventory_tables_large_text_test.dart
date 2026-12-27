import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/features/inventory/domain/entities/inventory_document_status.dart';
import 'package:mbe_ui/features/inventory/domain/entities/inventory_transfer.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/features/inventory/inventory_receipt_fixtures.dart';
import '../../../unit/features/inventory/inventory_transfer_fixtures.dart';
import '../../../unit/features/inventory/stock_fixtures.dart';
import 'inventory_harness.dart';

/// #330, #337, #340: at the largest text size, inventory tables keep every
/// cell on one line inside its row, and never cut a status chip.
void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  void useExtraLargeText(WidgetTester tester) {
    tester.platformDispatcher.textScaleFactorTestValue =
        TextSizeLevel.extraLarge.factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  RenderParagraph paragraphOf(WidgetTester tester, Finder text) =>
      tester.renderObject<RenderParagraph>(
        find.descendant(of: text, matching: find.byType(RichText)).first,
      );

  /// The text is laid out whole: as wide as it wants to be, on one line.
  void expectWhole(WidgetTester tester, String text) {
    final paragraph = paragraphOf(tester, find.text(text).first);
    expect(
      paragraph.size.width,
      greaterThanOrEqualTo(paragraph.getMaxIntrinsicWidth(double.infinity) - 1),
      reason: '"$text" is cut',
    );
  }

  testWidgets('Entradas: every folio and status chip reads whole', (
    tester,
  ) async {
    useExtraLargeText(tester);
    final h = InventoryHarness()
      ..serve([
        aReceiptSummary(),
        aReceiptSummary(
          id: 320,
          serial: 1043,
          status: InventoryDocumentStatus.completed,
        ),
        aReceiptSummary(id: 321, status: InventoryDocumentStatus.cancelled),
      ]);
    await h.pump(tester, surface: const Size(1500, 900));

    expect(tester.takeException(), isNull);
    // The draft's folio is one line and whole: the marker and "#318", not
    // "Borrador #318" cut in half by the row (#337).
    expectWhole(tester, '#318');
    expectWhole(tester, '#321');
    expectWhole(tester, '1043');
    expectWhole(tester, l10n.inventoryDocumentStatusDraft);
    expectWhole(tester, l10n.inventoryDocumentStatusCompleted);
    expectWhole(tester, l10n.inventoryDocumentStatusCancelled);
  });

  testWidgets('Traspasos: "En tránsito" reads whole', (tester) async {
    useExtraLargeText(tester);
    final h = InventoryHarness()
      ..serveTransfers([
        aTransferSummary(),
        aTransferSummary(
          id: 320,
          serial: 1043,
          status: InventoryTransferStatus.inTransit,
        ),
      ]);
    await h.pumpTransfers(tester, surface: const Size(1500, 900));

    expect(tester.takeException(), isNull);
    final chip = find.descendant(
      of: find.byKey(const Key('inventory_transfers_table')),
      matching: find.text(l10n.inventoryTransferStatusInTransit),
    );
    final paragraph = paragraphOf(tester, chip);
    expect(
      paragraph.size.width,
      greaterThanOrEqualTo(paragraph.getMaxIntrinsicWidth(double.infinity) - 1),
    );
  });

  testWidgets('Existencias: a long product name is one line inside its row, '
      'with the full name on hover', (tester) async {
    useExtraLargeText(tester);
    const name = 'MANGO DE REPUESTO PARA HACHA TRUPER CON ACABADO BARNIZADO';
    final h = InventoryHarness();
    h.stockAnalytics.listResult = aStockAnalyticsPage(
      items: [aStockPair(productName: name)],
    );
    await h.pumpStock(tester, location: '/inventory/stock?warehouse=3');

    expect(tester.takeException(), isNull);
    final paragraph = paragraphOf(tester, find.text(name));
    expect(paragraph.maxLines, 1);
    expect(find.byTooltip(name), findsOneWidget);
    // The row is tall enough for the one line at this text size.
    final row = tester.getRect(find.text(name));
    final table = tester.getRect(find.byKey(const Key('stock_table')));
    expect(row.bottom, lessThanOrEqualTo(table.bottom));
    expect(paragraph.size.height, lessThanOrEqualTo(44 * 1.3));
  });
}
