import 'package:flutter/material.dart';

import 'package:mbe_ui/core/branding/semantic_colors.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/features/purchases/domain/entities/purchase_order.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The sentences appended to a SnackBar for the request lines a write left
/// out, one per reason (FR-018, mictlanix/mbe-api#353); "" when none was.
String skippedLinesText(
  AppLocalizations l10n,
  List<SkippedRequestLine> skipped,
) {
  int count(SkippedLineReason reason) =>
      skipped.where((s) => s.reason == reason).length;
  final onLiveOrder = count(SkippedLineReason.onLiveOrder);
  final notApproved = count(SkippedLineReason.requestNotApproved);
  final notMarked = count(SkippedLineReason.notMarked);
  final other = count(SkippedLineReason.other);
  return [
    if (onLiveOrder > 0) l10n.purchaseOrderLeftOutSnack(onLiveOrder),
    if (notApproved > 0) l10n.purchaseOrderSkippedNotApprovedSnack(notApproved),
    if (notMarked > 0) l10n.purchaseOrderSkippedNotMarkedSnack(notMarked),
    if (other > 0) l10n.purchaseOrderSkippedOtherSnack(other),
  ].join();
}

/// A warning-toned band listing one line per zero-priced product (spec 080
/// FR-019, research R10), in the look of `RequestMinimumBand`, then one per
/// supplier mismatch the last write raised (mictlanix/mbe-api#353). Price 0
/// is computed by the UI; the mismatches are built from their code and
/// params, never from the server's English `detail`. Never blocking.
/// Nothing when both lists are empty.
class OrderWarningsBand extends StatelessWidget {
  const OrderWarningsBand({
    super.key,
    required this.zeroPriceLines,
    this.supplierMismatches = const [],
  });

  /// The lines whose price is 0 (`zeroPriceLines`).
  final List<PurchaseOrderLine> zeroPriceLines;

  /// The order's `supplierMismatches`: only the write that raised them
  /// carries them.
  final List<SupplierMismatch> supplierMismatches;

  @override
  Widget build(BuildContext context) {
    if (zeroPriceLines.isEmpty && supplierMismatches.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final color = theme.semanticColors.onWarningContainer;
    return Material(
      key: const Key('order_warnings_band'),
      color: theme.semanticColors.warningContainer,
      borderRadius: theme.shapes.mdRadius,
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing.sm,
          children: [
            Icon(Icons.warning_amber_outlined, color: color),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: spacing.xs,
                children: [
                  for (final line in zeroPriceLines)
                    Text(
                      l10n.purchaseOrderZeroPriceWarning(
                        line.productCode,
                        line.productName,
                      ),
                      style: TextStyle(color: color),
                    ),
                  for (final mismatch in supplierMismatches)
                    Text(switch (mismatch.productSupplierName) {
                      final supplier? =>
                        l10n.purchaseOrderSupplierMismatchWarning(
                          mismatch.productCode,
                          supplier,
                        ),
                      null => l10n.purchaseOrderSupplierMismatchWarningUnnamed(
                        mismatch.productCode,
                      ),
                    }, style: TextStyle(color: color)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
