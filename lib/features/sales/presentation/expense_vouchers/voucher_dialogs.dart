import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_actions.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_refusal_banner.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

// The prompts the voucher detail screen opens (spec 081 research R9, R10,
// wireframes "Dialogs"). Each runs its own write, so a refusal shows inside
// the dialog and the dialog stays open (FR-016). The void (T019) and cancel
// (T024) prompts are added here, each as one more [_ActionDialog].

/// A prompt that asks, runs [run] on its primary action, and either closes
/// with `true` (after [onSuccess], when given) or keeps a refusal inline.
class _ActionDialog extends ConsumerStatefulWidget {
  const _ActionDialog({
    super.key,
    required this.title,
    required this.children,
    required this.actionLabel,
    required this.actionKey,
    required this.refusalKey,
    required this.run,
    this.onSuccess,
  });

  final String title;
  final List<Widget> children;
  final String actionLabel;
  final Key actionKey;
  final Key refusalKey;

  /// The write; the refusal it answers, or `null` when it went through.
  final Future<AppError?> Function(WidgetRef ref) run;

  /// Runs once the write went through, with the messenger captured before
  /// the dialog closed.
  final void Function(ScaffoldMessengerState messenger, AppLocalizations l10n)?
  onSuccess;

  @override
  ConsumerState<_ActionDialog> createState() => _ActionDialogState();
}

class _ActionDialogState extends ConsumerState<_ActionDialog> {
  bool _busy = false;
  AppError? _refusal;

  Future<void> _submit() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _refusal = null;
    });
    final error = await widget.run(ref);
    if (!mounted) return;
    if (error == null) {
      navigator.pop(true);
      widget.onSuccess?.call(messenger, l10n);
      return;
    }
    setState(() {
      _busy = false;
      _refusal = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return ResponsiveDialog(
      title: widget.title,
      dismissible: !_busy,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          ...widget.children,
          if (_refusal != null)
            VoucherRefusalBanner(key: widget.refusalKey, error: _refusal!),
        ],
      ),
      secondaryAction: ResponsiveDialogAction(
        label: l10n.expenseVoucherBackAction,
        onPressed: _busy ? null : () => Navigator.of(context).pop(false),
      ),
      primaryAction: ResponsiveDialogAction(
        key: widget.actionKey,
        label: widget.actionLabel,
        busy: _busy,
        onPressed: _busy ? null : _submit,
      ),
    );
  }
}

/// Asks before confirming [voucher], which can't be undone (FR-010): the
/// line count, the total, the session the expense lands in and that it can no
/// longer be edited. [moveNotice] (the availability's) is set when the draft
/// belongs to another session than the caller's: it then lands in `to` and
/// the prompt says it moves from `from`.
///
/// Confirming re-reads the caller's session first, so a stale one is refused
/// here and shown inline. On success the dialog closes with `true` and a
/// SnackBar says "Ticket confirmado". `false` when dismissed with Volver.
Future<bool> showConfirmVoucherDialog(
  BuildContext context,
  ExpenseVoucher voucher, {
  ({int from, int to})? moveNotice,
}) async =>
    await showResponsiveDialog<bool>(
      context,
      builder: (_) => _confirmDialog(voucher, moveNotice),
    ) ??
    false;

Widget _confirmDialog(ExpenseVoucher voucher, ({int from, int to})? move) =>
    Consumer(
      builder: (context, ref, _) {
        final l10n = AppLocalizations.of(context)!;
        final fmt = ref.watch(formattersProvider);
        return _ActionDialog(
          key: const Key('voucher_confirm_dialog'),
          title: l10n.expenseVoucherConfirmTitle('${voucher.id}'),
          actionLabel: l10n.expenseVoucherConfirmAction,
          actionKey: const Key('voucher_confirm_submit'),
          refusalKey: const Key('voucher_confirm_refusal'),
          run: (ref) => ref
              .read(expenseVoucherActionsProvider.notifier)
              .confirm(voucher.id),
          onSuccess: (messenger, l10n) => messenger.showSnackBar(
            SnackBar(content: Text(l10n.expenseVoucherConfirmedSnack)),
          ),
          children: [
            Text(
              l10n.expenseVoucherConfirmSummary(
                voucher.lines.length,
                fmt.display.currency(voucher.total.toString()),
              ),
              key: const Key('voucher_confirm_summary'),
            ),
            Text(
              l10n.expenseVoucherConfirmSession(
                '${move?.to ?? voucher.cashSessionId}',
              ),
              key: const Key('voucher_confirm_session'),
            ),
            if (move != null)
              Text(
                l10n.expenseVoucherConfirmMove('${move.from}', '${move.to}'),
                key: const Key('voucher_confirm_move'),
              ),
            Text(l10n.expenseVoucherConfirmIrreversible),
          ],
        );
      },
    );

/// Asks before removing [line] from draft [voucherId], naming the category
/// and the amount, then removes it. A refusal shows inline and keeps the
/// dialog open. `true` once removed, `false` on Volver.
Future<bool> showRemoveVoucherLineDialog(
  BuildContext context, {
  required int voucherId,
  required ExpenseVoucherLine line,
}) async =>
    await showResponsiveDialog<bool>(
      context,
      builder: (_) => Consumer(
        builder: (context, ref, _) {
          final l10n = AppLocalizations.of(context)!;
          final fmt = ref.watch(formattersProvider);
          return _ActionDialog(
            key: const Key('voucher_line_remove_dialog'),
            title: l10n.expenseVoucherRemoveTitle,
            actionLabel: l10n.expenseVoucherRemoveAction,
            actionKey: const Key('voucher_line_remove_submit'),
            refusalKey: const Key('voucher_line_remove_refusal'),
            run: (ref) => ref
                .read(expenseVoucherActionsProvider.notifier)
                .removeLine(voucherId, line.id),
            children: [
              Text(
                l10n.expenseVoucherRemoveBody(
                  line.expenseName ?? '#${line.expenseId}',
                  fmt.display.currency(line.amount.toString()),
                ),
                key: const Key('voucher_line_remove_body'),
              ),
            ],
          );
        },
      ),
    ) ??
    false;
