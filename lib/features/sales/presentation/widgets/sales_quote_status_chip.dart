import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/status_chip.dart';
import 'package:mbe_ui/features/sales/domain/entities/sale.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The localized name of a quote's [status] as the quotes list states it —
/// mirrors `pos_sale_status_chip.dart`'s own `posSaleStatusLabel`. `paid`
/// has no quote counterpart (a quote never reaches it — data-model.md §1);
/// this arm exists only so the switch stays exhaustive.
String salesQuoteStatusLabel(AppLocalizations l10n, SaleStatus status) =>
    switch (status) {
      SaleStatus.draft => l10n.salesQuoteStatusDraft,
      SaleStatus.completed => l10n.salesQuoteStatusCompleted,
      SaleStatus.paid => l10n.salesQuoteStatusCompleted,
      SaleStatus.cancelled => l10n.salesQuoteStatusCancelled,
    };

/// The quotes list's status column (spec 040 FR-035, FR-037). Deliberately
/// carries no notion of "expired" — [SalesQuoteExpiredMarker] renders that
/// as its own, separate widget, since expiry is orthogonal to status
/// (`Sale.hasExpired`) rather than one of its values.
class SalesQuoteStatusChip extends StatelessWidget {
  const SalesQuoteStatusChip({super.key, required this.status});

  final SaleStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = salesQuoteStatusLabel(l10n, status);

    return StatusChip<SaleStatus>(
      key: Key('sales_quote_status_chip_${status.name}'),
      value: status,
      label: label,
      // A quote has no payment step: a completed one is done (the paid label
      // folds into "completed").
      tone: switch (status) {
        SaleStatus.draft => StatusTone.neutral,
        SaleStatus.completed || SaleStatus.paid => StatusTone.success,
        SaleStatus.cancelled => StatusTone.error,
      },
      icon: status == SaleStatus.draft ? Icons.edit_note : null,
    );
  }
}

/// The expired marker (FR-024, FR-037) — a separate widget from
/// [SalesQuoteStatusChip] by construction, so "expired" can never be folded
/// into a status chip's own label or colour. Absent entirely when
/// [hasExpired] is `false`, rather than rendered blank.
class SalesQuoteExpiredMarker extends StatelessWidget {
  const SalesQuoteExpiredMarker({super.key, required this.hasExpired});

  final bool hasExpired;

  @override
  Widget build(BuildContext context) {
    if (!hasExpired) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    // A word with its icon, not a bare glyph (#299).
    return StatusChip<bool>(
      key: const Key('sales_quote_expired_marker'),
      value: true,
      label: l10n.salesQuoteExpiredBadge,
      tone: StatusTone.warning,
      icon: Icons.event_busy,
    );
  }
}
