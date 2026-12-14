import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/catalog/data/expense_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/expense.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/domain/expense_voucher_amount.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_actions.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_refusal_banner.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The longest note a line takes.
const _commentMaxLength = 500;

/// "Agregar gasto" / "Editar gasto" (spec 081 FR-007 and FR-008, research
/// R7): one dialog for both. With [line] null it adds a line to draft
/// [voucherId]; with a [line] it edits that line, sending only what changed.
/// `true` once saved; a refusal shows inline and keeps the dialog open and the
/// input as typed.
///
/// Picking a category fills Nota only when it is empty or still holds the
/// previous category's comment, so a note the user typed is never replaced
/// (wireframe Open Question 9). The amount is checked client-side with
/// `validateVoucherAmount` before any call.
///
/// The detail screen gates it on ExpenseTicket (82) update, on the creator's
/// own draft, and on Expenses (81) read for the picker.
Future<bool> showExpenseLineDialog(
  BuildContext context, {
  required int voucherId,
  ExpenseVoucherLine? line,
}) async =>
    await showResponsiveDialog<bool>(
      context,
      builder: (_) => _LineDialog(voucherId: voucherId, line: line),
    ) ??
    false;

class _LineDialog extends ConsumerStatefulWidget {
  const _LineDialog({required this.voucherId, required this.line});

  final int voucherId;
  final ExpenseVoucherLine? line;

  @override
  ConsumerState<_LineDialog> createState() => _LineDialogState();
}

class _LineDialogState extends ConsumerState<_LineDialog> {
  late final String _initialAmount = widget.line == null
      ? ''
      : ref.read(formattersProvider).field.price('${widget.line!.amount}');
  late final String _initialNote = widget.line?.comment ?? '';
  late final _amount = TextEditingController(text: _initialAmount);
  late final _note = TextEditingController(text: _initialNote);

  /// The category the user picked; `null` keeps the line's (or, on add, none).
  Expense? _picked;
  bool _busy = false;
  AppError? _refusal;

  bool get _isEdit => widget.line != null;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Decimal? get _amountValue => validateVoucherAmount(_amount.text);

  bool get _amountEntered => _amount.text.trim().isNotEmpty;

  /// The new category, when it differs from the line's.
  int? get _expenseChange {
    final picked = _picked?.expenseId;
    return picked == null || picked == widget.line?.expenseId ? null : picked;
  }

  bool get _amountChanged =>
      _amount.text != _initialAmount && _amountValue != widget.line?.amount;

  bool get _noteChanged => _note.text.trim() != _initialNote.trim();

  bool _hasUnsavedChanges() =>
      _picked != null || _amount.text != _initialAmount || _noteChanged;

  bool get _canSave {
    if (_busy || _amountValue == null) return false;
    if (_note.text.trim().length > _commentMaxLength) return false;
    return _isEdit
        ? (_expenseChange != null || _amountChanged || _noteChanged)
        : _picked != null;
  }

  /// Picking [expense] fills Nota when it is empty or still the previous
  /// category's comment (Open Question 9).
  void _pick(Expense expense) {
    final previous = _picked?.comment ?? '';
    if (_note.text.isEmpty || _note.text == previous) {
      _note.text = expense.comment ?? '';
    }
    setState(() {
      _picked = expense;
      _refusal = null;
    });
  }

  Future<void> _save() async {
    if (!_canSave) return;
    final navigator = Navigator.of(context);
    final actions = ref.read(expenseVoucherActionsProvider.notifier);
    final amount = _amountValue!;
    final note = _note.text.trim();
    setState(() {
      _busy = true;
      _refusal = null;
    });
    final line = widget.line;
    final error = line == null
        ? await actions.addLine(
            widget.voucherId,
            expenseId: _picked!.expenseId,
            amount: amount,
            comment: note.isEmpty ? null : note,
          )
        : await actions.updateLine(
            widget.voucherId,
            line.id,
            expenseId: _expenseChange,
            amount: _amountChanged ? amount : null,
            // A cleared note goes as '' (research R8).
            comment: _noteChanged ? note : null,
          );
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
      key: const Key('expense_line_dialog'),
      title: _isEdit
          ? l10n.expenseVoucherEditTitle
          : l10n.expenseVoucherAddTitle,
      dismissible: !_busy,
      hasUnsavedChanges: _hasUnsavedChanges,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          CatalogEntityPicker<Expense>(
            key: const Key('expense_line_expense'),
            label: l10n.expenseVoucherFieldExpense,
            enabled: !_busy,
            displayStringForOption: (e) => e.name,
            optionsBuilder: (search) async {
              final query = search.trim();
              final page = await ref
                  .read(expenseRepositoryProvider)
                  .list(search: query.isEmpty ? null : query);
              return page.items;
            },
            onSelected: _pick,
            initialDisplayText:
                _picked?.name ??
                (_isEdit
                    ? widget.line!.expenseName ??
                          entityRef(
                            l10n,
                            EntityKind.expense,
                            widget.line!.expenseId,
                          )
                    : null),
          ),
          TextField(
            key: const Key('expense_line_amount'),
            controller: _amount,
            enabled: !_busy,
            textAlign: TextAlign.end,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.expenseVoucherFieldAmount,
              errorText: _amountEntered && _amountValue == null
                  ? l10n.expenseVoucherAmountInvalid
                  : null,
            ),
            onChanged: (_) => setState(() => _refusal = null),
          ),
          TextField(
            key: const Key('expense_line_note'),
            controller: _note,
            enabled: !_busy,
            maxLength: _commentMaxLength,
            decoration: InputDecoration(
              labelText: l10n.expenseVoucherFieldNote,
            ),
            onChanged: (_) => setState(() => _refusal = null),
          ),
          if (_refusal != null)
            VoucherRefusalBanner(
              key: const Key('expense_line_refusal'),
              error: _refusal!,
            ),
        ],
      ),
      secondaryAction: ResponsiveDialogAction(
        label: l10n.cancelButton,
        onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
      ),
      primaryAction: ResponsiveDialogAction(
        key: const Key('expense_line_submit'),
        label: _isEdit ? l10n.saveButton : l10n.expenseVoucherAddButton,
        busy: _busy,
        onPressed: _canSave ? _save : null,
      ),
    );
  }
}
