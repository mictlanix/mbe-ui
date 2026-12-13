import 'package:data_table_2/data_table_2.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/documents/presentation/document_actions.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/catalog_action_icons.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart' show toAppError;
import 'package:mbe_ui/core/widgets/responsive_form_grid.dart';
import 'package:mbe_ui/features/catalog/data/expense_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_line_dialog.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_availability.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_detail_controller.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_status_chip.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_list_screen.dart'
    show expenseVouchersPath;
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_current_employee.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_dialogs.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_facility_name.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_notes_dialog.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_session_banner.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';

/// Whether the Expenses catalog has no entry, for Agregar gasto's disabled
/// reason (spec 081 edge case). One row is enough to know. A failed read
/// counts as not empty: the picker then shows what it can.
final _expensesCatalogEmptyProvider = FutureProvider.autoDispose<bool>((
  ref,
) async {
  try {
    final result = await ref.read(expenseRepositoryProvider).list(limit: 1);
    return result.items.isEmpty;
  } on Object {
    return false;
  }
});

/// One expense voucher (spec 081 contracts/ui-contract.md "Detail screen"):
/// the header facts, banners for an own draft, the lines, the total and the
/// action area. Gated by ExpenseTicket (82) read, at the route.
///
/// A full screen with its own address, because a voucher owns lines (§VI
/// document reading). `AppBar.actions` stays empty; every action is in the
/// body's action area. Each write runs in the dialog that asks for it, so a
/// refusal shows there and the detail reloads underneath after a stale one.
class ExpenseVoucherDetailScreen extends ConsumerWidget {
  /// [voucherId] is `null` for an address whose id isn't a number, which
  /// shows the not-found state instead of throwing.
  const ExpenseVoucherDetailScreen({super.key, required this.voucherId});

  final int? voucherId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final id = voucherId;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(
          leading: const RecordBackButton(fallback: expenseVouchersPath),
          title: Text(l10n.navExpenseVouchers),
        ),
        body: const _NotFound(),
      );
    }
    final detail = ref.watch(expenseVoucherDetailControllerProvider(id));

    return Scaffold(
      appBar: AppBar(
        leading: const RecordBackButton(fallback: expenseVouchersPath),
        title: Text(
          detail.hasValue
              ? l10n.expenseVoucherTitle('$id')
              : l10n.navExpenseVouchers,
        ),
      ),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _isNotFound(error)
            ? const _NotFound()
            : _LoadFailed(
                error: toAppError(error),
                onRetry: () =>
                    ref.invalidate(expenseVoucherDetailControllerProvider(id)),
              ),
        data: (detail) => _VoucherBody(detail: detail),
      ),
    );
  }
}

/// A 404, or a 403: another facility's voucher is hidden, not refused.
bool _isNotFound(Object error) =>
    error is NotFoundError || (error is ServerError && error.statusCode == 403);

/// Back to the list: pops when something is underneath, otherwise goes to
/// the list.
void _backToList(BuildContext context) =>
    backToList(context, expenseVouchersPath);

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Padding(
      padding: EdgeInsets.all(spacing.screenMargin),
      child: Column(
        key: const Key('expense_voucher_not_found'),
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.fieldGapVertical,
        children: [
          const ErrorBanner(error: AppError.notFound()),
          OutlinedButton(
            key: const Key('expense_voucher_back_to_list'),
            onPressed: () => _backToList(context),
            child: Text(l10n.expenseVoucherBackToList),
          ),
        ],
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.error, required this.onRetry});

  final AppError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Padding(
      padding: EdgeInsets.all(spacing.screenMargin),
      child: Column(
        key: const Key('expense_voucher_load_failed'),
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.fieldGapVertical,
        children: [
          ErrorBanner(error: error),
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              OutlinedButton(
                key: const Key('expense_voucher_back_to_list'),
                onPressed: () => _backToList(context),
                child: Text(l10n.expenseVoucherBackToList),
              ),
              FilledButton(
                key: const Key('expense_voucher_retry_button'),
                onPressed: onRetry,
                child: Text(l10n.retryButton),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The loaded voucher, as a column of sections: facts, banners, lines, total
/// and the action area.
class _VoucherBody extends ConsumerWidget {
  const _VoucherBody({required this.detail});

  final ExpenseVoucherDetail detail;

  ExpenseVoucher get _voucher => detail.voucher;

  Future<void> _editNotes(BuildContext context) => showVoucherNotesDialog(
    context,
    voucherId: _voucher.id,
    comment: _voucher.comment,
  );

  Future<void> _addLine(BuildContext context) =>
      showExpenseLineDialog(context, voucherId: _voucher.id);

  Future<void> _editLine(BuildContext context, ExpenseVoucherLine line) =>
      showExpenseLineDialog(context, voucherId: _voucher.id, line: line);

  Future<void> _removeLine(BuildContext context, ExpenseVoucherLine line) =>
      showRemoveVoucherLineDialog(context, voucherId: _voucher.id, line: line);

  Future<void> _confirm(
    BuildContext context,
    ({int from, int to})? moveNotice,
  ) => showConfirmVoucherDialog(context, _voucher, moveNotice: moveNotice);

  Future<void> _void(BuildContext context) =>
      showVoidVoucherDialog(context, _voucher);

  Future<void> _cancel(BuildContext context) =>
      showCancelVoucherDialog(context, _voucher);

  /// Opens the voucher's ticket in the shared preview (research R11).
  Future<void> _print(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ref
        .read(documentActionsProvider)
        .preview(
          context,
          DocumentRef(
            kind: DocumentKind.expenseVoucher,
            recordId: _voucher.id,
            title: l10n.expenseVoucherTitle('${_voucher.id}'),
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final voucher = _voucher;
    final access = ref.watch(accessControlProvider);
    final can = ExpenseVoucherAvailability.of(
      voucher: voucher,
      access: access,
      employeeId: ref.watch(currentEmployeeIdProvider),
      callerSession: detail.callerSession,
      voucherSession: detail.voucherSession,
    );

    // ExpenseTicket (82) read plus the document gate (FR-015).
    final canPrint =
        can.canPrint && canOpenDocument(access, DocumentKind.expenseVoucher);
    final blocked = can.confirmBlockedReason;
    final moveNotice = can.moveNotice;
    final callerSessionId = detail.callerSession?.session?.cashSessionId;

    return SingleChildScrollView(
      padding: EdgeInsets.all(spacing.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.sectionGap,
        children: [
          _HeaderFacts(
            detail: detail,
            showFacility: access.isAdministrator,
            onEditNotes: can.canEditDraft ? () => _editNotes(context) : null,
          ),
          // Only for an own draft: the availability sets these for no one
          // else.
          if (blocked == ExpenseVoucherConfirmBlock.noSession)
            const VoucherSessionBanner(
              kind: VoucherSessionBannerKind.noSession,
              forDraft: true,
            ),
          if (blocked == ExpenseVoucherConfirmBlock.staleSession)
            VoucherSessionBanner(
              kind: VoucherSessionBannerKind.stale,
              sessionId: callerSessionId,
              forDraft: true,
            ),
          if (moveNotice != null)
            VoucherSessionBanner(
              kind: VoucherSessionBannerKind.moves,
              sessionId: moveNotice.to,
              forDraft: true,
            ),
          _LinesSection(
            voucher: voucher,
            ownDraft: can.canEditDraft,
            // ✎ 🗑: ExpenseTicket (82) update, on the creator's own draft.
            onEditLine: can.canEditDraft
                ? (line) => _editLine(context, line)
                : null,
            onRemoveLine: can.canEditDraft
                ? (line) => _removeLine(context, line)
                : null,
          ),
          _TotalBand(voucher: voucher),
          // A closed session leaves a confirmed voucher with Imprimir only.
          if (can.canEditDraft || can.canVoid || can.canCancel || canPrint)
            _ActionArea(
              leading: [
                // ExpenseTicket (82) delete, on a confirmed voucher whose
                // session is open.
                if (can.canVoid)
                  _warningButton(
                    context,
                    const Key('expense_voucher_void'),
                    l10n.expenseVoucherVoidAction,
                    () => _void(context),
                  ),
                // ExpenseTicket (82) update, on the creator's own draft,
                // with or without a session.
                if (can.canCancel)
                  _warningButton(
                    context,
                    const Key('expense_voucher_cancel'),
                    l10n.expenseVoucherCancelAction,
                    () => _cancel(context),
                  ),
              ],
              showDraftControls: can.canEditDraft,
              onAddLine: can.canAddLine ? () => _addLine(context) : null,
              // Expenses (81) read, for the picker: the reason is shown
              // instead of the button when the user lacks it.
              addLineReadable: can.canAddLine,
              onConfirm: can.canConfirm
                  ? () => _confirm(context, moveNotice)
                  : null,
              confirmNeedsTotal: voucher.total <= Decimal.zero,
              onPrint: canPrint ? () => _print(context, ref) : null,
            ),
        ],
      ),
    );
  }
}

/// The action area: [leading] on the start edge, then Agregar gasto and
/// Confirmar on the end edge (ui-contract "Detail screen"). Every control
/// is a nullable callback, so an absent right means it is not in the tree.
/// Agregar gasto and Confirmar are the two that can be disabled, each with
/// its reason as a tooltip.
class _ActionArea extends ConsumerWidget {
  const _ActionArea({
    required this.leading,
    required this.showDraftControls,
    required this.onAddLine,
    required this.addLineReadable,
    required this.onConfirm,
    required this.confirmNeedsTotal,
    required this.onPrint,
  });

  final List<Widget> leading;

  /// Agregar gasto and Confirmar belong to an own draft only.
  final bool showDraftControls;
  final VoidCallback? onPrint;
  final VoidCallback? onAddLine;
  final bool addLineReadable;
  final VoidCallback? onConfirm;
  final bool confirmNeedsTotal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;

    // Expenses (81): without Read, no reason to look at the catalog.
    final catalogEmpty = addLineReadable
        ? ref.watch(_expensesCatalogEmptyProvider).value ?? false
        : false;
    final String? addDisabledReason = !addLineReadable
        ? l10n.expenseVoucherAddDisabledNoAccess
        : catalogEmpty
        ? l10n.expenseVoucherAddDisabledEmpty
        : null;

    return Row(
      key: const Key('expense_voucher_actions'),
      children: [
        Expanded(
          child: Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: leading,
          ),
        ),
        Flexible(
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              if (showDraftControls)
                _withReason(
                  addDisabledReason,
                  OutlinedButton.icon(
                    key: const Key('expense_voucher_add_line'),
                    onPressed: addDisabledReason == null ? onAddLine : null,
                    icon: Icon(CatalogAction.create.icon),
                    label: Text(l10n.expenseVoucherAddAction),
                  ),
                ),
              // ExpenseTicket (82) update plus a valid caller session. The
              // total must be above zero: disabled with the reason.
              if (onConfirm != null)
                _withReason(
                  confirmNeedsTotal
                      ? l10n.expenseVoucherConfirmDisabledTooltip
                      : null,
                  FilledButton(
                    key: const Key('expense_voucher_confirm'),
                    onPressed: confirmNeedsTotal ? null : onConfirm,
                    child: Text(l10n.expenseVoucherConfirmAction),
                  ),
                ),
              // ExpenseTicket (82) read and the document gate, on a
              // confirmed voucher; kept when its session is closed.
              if (onPrint != null)
                OutlinedButton.icon(
                  key: const Key('expense_voucher_print'),
                  onPressed: onPrint,
                  icon: const Icon(Icons.print_outlined),
                  label: Text(l10n.expenseVoucherPrintAction),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A warning-styled (tertiary, as the order warnings) action: Anular and
/// Cancelar ticket.
Widget _warningButton(
  BuildContext context,
  Key key,
  String label,
  VoidCallback onPressed,
) => OutlinedButton(
  key: key,
  onPressed: onPressed,
  style: OutlinedButton.styleFrom(
    foregroundColor: Theme.of(context).colorScheme.tertiary,
  ),
  child: Text(label),
);

/// [child] with [reason] as its tooltip, when there is one: why a control is
/// disabled.
Widget _withReason(String? reason, Widget child) =>
    reason == null ? child : Tooltip(message: reason, child: child);

/// The header (FR-005): Estado, Creó, Fecha, Sesión and, for administrators,
/// Sucursal on one strip; then the notes with ✎ when the draft is editable.
class _HeaderFacts extends ConsumerWidget {
  const _HeaderFacts({
    required this.detail,
    required this.showFacility,
    required this.onEditNotes,
  });

  final ExpenseVoucherDetail detail;
  final bool showFacility;

  /// `null` hides ✎ Notas.
  final VoidCallback? onEditNotes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final voucher = detail.voucher;
    final session = detail.voucherSession;
    final creator = voucher.creatorName;
    final comment = voucher.comment;

    // "Sesión N · drawer"; the number alone when the session read failed.
    final sessionText = session == null
        ? '${voucher.cashSessionId}'
        : l10n.expenseVoucherFactSession(
            '${voucher.cashSessionId}',
            session.cashDrawerName,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        FactStripRow(
          key: const Key('expense_voucher_facts'),
          facts: [
            CompactField(
              label: l10n.expenseVoucherFactStatus,
              child: ExpenseVoucherStatusChip(state: voucher.state),
            ),
            CompactField(
              label: l10n.expenseVoucherFactCreator,
              child: Text(
                creator == null || creator.isEmpty
                    ? emptyValuePlaceholder
                    : creator,
                key: const Key('expense_voucher_creator'),
              ),
            ),
            CompactField(
              label: l10n.expenseVoucherFactDate,
              child: Text(
                fmt.display.dateTime(voucher.date),
                key: const Key('expense_voucher_date'),
              ),
            ),
            CompactField(
              label: l10n.cashSessionViewTitle,
              child: Text(
                // The closed marker follows the voucher's own session.
                session?.end == null
                    ? sessionText
                    : '$sessionText ${l10n.expenseVoucherFactSessionClosed}',
                key: const Key('expense_voucher_session'),
              ),
            ),
            if (showFacility)
              CompactField(
                label: l10n.expenseVoucherFactFacility,
                child: VoucherFacilityName(
                  facilityId: voucher.facilityId,
                  name: voucher.facilityName,
                ),
              ),
          ],
          trailing: const SizedBox.shrink(),
        ),
        ResponsiveFormGrid(
          key: const Key('expense_voucher_detail_band'),
          spacing: spacing.fieldGapHorizontal,
          alignment: AlignmentDirectional.centerStart.resolve(
            Directionality.of(context),
          ),
          children: [
            FormGridChild(
              CompactField(
                label: l10n.expenseVoucherFactNotes,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        comment == null || comment.isEmpty
                            ? emptyValuePlaceholder
                            : comment,
                        key: const Key('expense_voucher_comment'),
                      ),
                    ),
                    if (onEditNotes != null)
                      IconButton(
                        key: const Key('expense_voucher_edit_notes'),
                        tooltip: l10n.expenseVoucherEditNotes,
                        onPressed: onEditNotes,
                        icon: Icon(CatalogAction.edit.icon),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The total, in every state (FR-009).
class _TotalBand extends ConsumerWidget {
  const _TotalBand({required this.voucher});

  final ExpenseVoucher voucher;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    return Align(
      key: const Key('expense_voucher_totals'),
      alignment: AlignmentDirectional.centerEnd,
      child: CompactField(
        label: l10n.expenseVoucherTotalLabel,
        child: Text(
          fmt.display.currency(voucher.total.toString()),
          key: const Key('expense_voucher_total'),
        ),
      ),
    );
  }
}

/// The lines: Gasto, Nota and Importe. On an own draft each row has ✎ and 🗑.
class _LinesSection extends ConsumerWidget {
  const _LinesSection({
    required this.voucher,
    required this.ownDraft,
    this.onEditLine,
    this.onRemoveLine,
  });

  final ExpenseVoucher voucher;

  /// The viewer's own editable draft: only then does an empty voucher ask
  /// for an expense; otherwise it just says it has none (#422).
  final bool ownDraft;

  /// Each `null` hides its row icon.
  final void Function(ExpenseVoucherLine line)? onEditLine;
  final void Function(ExpenseVoucherLine line)? onRemoveLine;

  List<Widget> _lineActions(AppLocalizations l10n, ExpenseVoucherLine line) {
    final onEdit = onEditLine;
    final onRemove = onRemoveLine;
    return buildCatalogRowActions(
      editTooltip: l10n.expenseVoucherLineEditTooltip,
      editKey: Key('expense_voucher_line_edit_${line.id}'),
      onEdit: onEdit == null ? null : () => onEdit(line),
      extraActions: [
        if (onRemove != null)
          CatalogRowAction(
            key: Key('expense_voucher_line_remove_${line.id}'),
            icon: Icons.delete_outline,
            tooltip: l10n.expenseVoucherLineRemoveTooltip,
            onPressed: () => onRemove(line),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final fmt = ref.watch(formattersProvider);
    final lines = voucher.lines;

    return Column(
      key: const Key('expense_voucher_lines'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sm,
      children: [
        Text(l10n.expenseVoucherColLines, style: theme.textTheme.titleMedium),
        if (lines.isEmpty)
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: spacing.lg),
              child: Text(
                ownDraft
                    ? l10n.expenseVoucherLinesEmpty
                    : l10n.expenseVoucherNoLines,
                key: const Key('expense_voucher_lines_empty'),
              ),
            ),
          )
        else
          DataTableView<ExpenseVoucherLine>(
            key: const Key('expense_voucher_lines_table'),
            shrinkWrap: true,
            margin: EdgeInsets.zero,
            rows: lines,
            rowActionsBuilder: onEditLine == null && onRemoveLine == null
                ? null
                : (context, line) => _lineActions(l10n, line),
            columns: [
              DataTableColumn.text(
                label: l10n.expenseVoucherLineColExpense,
                size: ColumnSize.M,
                text: (line) => line.expenseName ?? '#${line.expenseId}',
              ),
              DataTableColumn.text(
                label: l10n.expenseVoucherLineColNote,
                size: ColumnSize.L,
                text: (line) {
                  final note = line.comment;
                  return note == null || note.isEmpty
                      ? emptyValuePlaceholder
                      : note;
                },
              ),
              DataTableColumn(
                label: l10n.expenseVoucherLineColAmount,
                numeric: true,
                size: ColumnSize.S,
                cellBuilder: (context, line) => Text(
                  fmt.display.currency(line.amount.toString()),
                  key: Key('expense_voucher_line_amount_${line.id}'),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
