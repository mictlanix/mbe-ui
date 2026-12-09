import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/inventory/domain/entities/inventory_document_status.dart';
import 'package:mbe_ui/features/inventory/domain/entities/inventory_transfer.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/features/inventory/inventory_count_fixtures.dart';
import '../../../unit/features/inventory/inventory_issue_fixtures.dart';
import '../../../unit/features/inventory/inventory_receipt_fixtures.dart';
import '../../../unit/features/inventory/inventory_transfer_fixtures.dart';
import 'inventory_harness.dart';

/// #376: a document past draft with no lines says so, instead of showing a
/// header-only Partidas table; a draft keeps its how-to-add instructions.
void main() {
  late InventoryHarness h;
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  setUp(() => h = InventoryHarness());

  Finder key(String k) => find.byKey(Key(k));

  void expectNoLines(String prefix) {
    expect(key('${prefix}_lines_empty'), findsOneWidget);
    expect(find.text(l10n.inventoryDocumentNoLines), findsOneWidget);
    expect(key('${prefix}_lines_table'), findsNothing);
  }

  testWidgets('a cancelled transfer with no lines', (tester) async {
    await h.pumpTransfer(
      tester,
      aTransfer(status: InventoryTransferStatus.cancelled, lines: const []),
    );
    expectNoLines('inventory_transfer');
  });

  testWidgets('a cancelled receipt with no lines', (tester) async {
    await h.pumpReceipt(
      tester,
      aReceipt(status: InventoryDocumentStatus.cancelled, lines: const []),
    );
    expectNoLines('inventory_receipt');
  });

  testWidgets('a cancelled issue with no lines', (tester) async {
    await h.pumpIssue(
      tester,
      anIssue(status: InventoryDocumentStatus.cancelled, lines: const []),
    );
    expectNoLines('inventory_issue');
  });

  testWidgets('a cancelled count with no lines', (tester) async {
    await h.pumpCount(
      tester,
      aCount(status: InventoryDocumentStatus.cancelled, lines: const []),
    );
    expectNoLines('inventory_count');
  });

  testWidgets('a draft keeps its instructions', (tester) async {
    await h.pumpTransfer(tester, aTransfer(lines: const []));
    expect(find.text(l10n.inventoryTransferLinesEmpty), findsOneWidget);
    expect(find.text(l10n.inventoryDocumentNoLines), findsNothing);
  });
}
