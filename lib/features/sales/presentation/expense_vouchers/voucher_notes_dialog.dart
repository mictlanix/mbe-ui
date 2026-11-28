import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_actions.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_refusal_banner.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The longest note a voucher takes.
const _commentMaxLength = 500;

/// "Notas del ticket" (spec 081 FR-007, research R8): edit draft
/// [voucherId]'s note, [comment] being the current one. A blank value clears
/// it. `true` once saved; a refusal shows inline and keeps the dialog open
/// and the text as typed.
///
/// The detail screen gates ✎ Notas on ExpenseTicket (82) update, on the
/// creator's own draft.
Future<bool> showVoucherNotesDialog(
  BuildContext context, {
  required int voucherId,
  String? comment,
}) async =>
    await showResponsiveDialog<bool>(
      context,
      builder: (_) => _NotesDialog(voucherId: voucherId, comment: comment),
    ) ??
    false;

class _NotesDialog extends ConsumerStatefulWidget {
  const _NotesDialog({required this.voucherId, required this.comment});

  final int voucherId;
  final String? comment;

  @override
  ConsumerState<_NotesDialog> createState() => _NotesDialogState();
}

class _NotesDialogState extends ConsumerState<_NotesDialog> {
  late final String _initial = widget.comment?.trim() ?? '';
  late final _notes = TextEditingController(text: _initial);
  bool _busy = false;
  AppError? _refusal;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  bool get _changed => _notes.text.trim() != _initial;

  bool get _canSave =>
      !_busy && _changed && _notes.text.trim().length <= _commentMaxLength;

  Future<void> _save() async {
    if (!_canSave) return;
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _refusal = null;
    });
    final error = await ref
        .read(expenseVoucherActionsProvider.notifier)
        .updateNotes(widget.voucherId, _notes.text.trim());
    if (!mounted) return;
    if (error == null) {
      navigator.pop(true);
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
      key: const Key('voucher_notes_dialog'),
      title: l10n.expenseVoucherNotesTitle,
      dismissible: !_busy,
      hasUnsavedChanges: () => _changed,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          TextField(
            key: const Key('voucher_notes_field'),
            controller: _notes,
            enabled: !_busy,
            maxLength: _commentMaxLength,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: l10n.expenseVoucherFieldNotes,
            ),
            onChanged: (_) => setState(() => _refusal = null),
          ),
          if (_refusal != null)
            VoucherRefusalBanner(
              key: const Key('voucher_notes_refusal'),
              error: _refusal!,
            ),
        ],
      ),
      secondaryAction: ResponsiveDialogAction(
        label: l10n.cancelButton,
        onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
      ),
      primaryAction: ResponsiveDialogAction(
        key: const Key('voucher_notes_submit'),
        label: l10n.saveButton,
        busy: _busy,
        onPressed: _canSave ? _save : null,
      ),
    );
  }
}
