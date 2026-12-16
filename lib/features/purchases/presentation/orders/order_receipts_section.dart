import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/features/inventory/presentation/receipts/inventory_receipts_list_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/shared/inventory_document_status_chip.dart';
import 'package:mbe_ui/features/inventory/presentation/shared/inventory_name_cells.dart';
import 'package:mbe_ui/features/purchases/domain/entities/purchase_order.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// "Entradas": every entry receipt of the order, complementary and cancelled
/// ones included (spec 080 FR-022, mictlanix/mbe-api#355), one row each with
/// its number, state, warehouse, facility and line count. "Abrir" opens the
/// receipt's detail and needs InventoryReceipts (SystemObject 15) read;
/// without it the button is absent. Nothing for an order without receipts.
class OrderReceiptsSection extends ConsumerWidget {
  const OrderReceiptsSection({super.key, required this.receipts});

  final List<OrderReceipt> receipts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (receipts.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    // InventoryReceipts (15) read: the receipt detail's route gate.
    final canOpen = ref
        .watch(accessControlProvider)
        .can(SystemObject.inventoryReceipts, AccessRight.read);

    return Column(
      key: const Key('purchase_order_receipts'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sm,
      children: [
        Text(
          l10n.purchaseOrderReceiptsTitle,
          style: theme.textTheme.titleMedium,
        ),
        for (final receipt in receipts)
          // The count and Abrir sit at the end when they fit and wrap under
          // the receipt on a narrow window.
          Wrap(
            key: Key('purchase_order_receipt_${receipt.id}'),
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: spacing.md,
            children: [
              Wrap(
                spacing: spacing.md,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  RecordIdText(l10n.purchaseOrderReceiptItem('${receipt.id}')),
                  InventoryDocumentStatusChip(
                    key: Key('purchase_order_receipt_status_${receipt.id}'),
                    status: receipt.status,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: spacing.xs,
                    children: [
                      Flexible(
                        child: InventoryWarehouseName(
                          warehouseId: receipt.warehouseId,
                          name: receipt.warehouseName,
                        ),
                      ),
                      const Text('·'),
                      Flexible(
                        child: InventoryFacilityName(
                          facilityId: receipt.facilityId,
                          name: receipt.facilityName,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Wrap(
                spacing: spacing.md,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l10n.toPurchaseLineCount(receipt.lineCount)),
                  if (canOpen)
                    TextButton(
                      key: Key('purchase_order_receipt_open_${receipt.id}'),
                      onPressed: () =>
                          context.push('$inventoryReceiptsPath/${receipt.id}'),
                      child: Text(l10n.purchaseOrderReceiptOpen),
                    ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}
