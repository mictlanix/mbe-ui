import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/status_chip.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A voucher state's localized name (spec 081). The labels are masculine, for
/// "ticket".
String expenseVoucherStateLabel(
  AppLocalizations l10n,
  ExpenseVoucherState state,
) => switch (state) {
  ExpenseVoucherState.draft => l10n.expenseVoucherStatusDraft,
  ExpenseVoucherState.confirmed => l10n.expenseVoucherStatusConfirmed,
  ExpenseVoucherState.cancelled => l10n.expenseVoucherStatusCancelled,
  ExpenseVoucherState.voided => l10n.expenseVoucherStatusVoided,
};

/// A state's tone: draft neutral, confirmed success, cancelled and voided
/// error. Voided carries its own icon so it is not told from cancelled by the
/// word alone (spec 081 FR-005).
StatusLook expenseVoucherStateLook(ExpenseVoucherState state) =>
    switch (state) {
      ExpenseVoucherState.draft => (StatusTone.neutral, Icons.edit_note),
      ExpenseVoucherState.confirmed => (StatusTone.success, null),
      ExpenseVoucherState.cancelled => (StatusTone.error, null),
      ExpenseVoucherState.voided => (StatusTone.error, Icons.block),
    };

/// The voucher's status chip, shared by the list and the detail screen.
class ExpenseVoucherStatusChip extends StatelessWidget {
  const ExpenseVoucherStatusChip({super.key, required this.state});

  final ExpenseVoucherState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (tone, icon) = expenseVoucherStateLook(state);
    return StatusChip<ExpenseVoucherState>(
      key: const Key('expense_voucher_status_chip'),
      value: state,
      label: expenseVoucherStateLabel(l10n, state),
      tone: tone,
      icon: icon,
    );
  }
}
