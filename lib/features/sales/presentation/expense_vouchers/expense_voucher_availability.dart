import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/sales/domain/entities/cash_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';

/// Why Confirmar is not offered on an own draft that the user may otherwise
/// confirm (spec 081 R5): the caller's cash session is missing or stale. The
/// screen turns it into the matching banner.
enum ExpenseVoucherConfirmBlock { noSession, staleSession }

/// The state of the list's Nuevo ticket (spec 081 FR-002, FR-006).
enum CreateVoucherAvailability {
  /// No Create right on 82: the button is absent.
  absent,

  /// Shown but disabled: the caller has no cash session.
  noSession,

  /// Shown but disabled: the caller's session is stale (opened before today).
  staleSession,

  /// Shown and enabled.
  enabled,
}

/// Nuevo ticket: Create on ExpenseTicket (82) is the right; a valid
/// ([CurrentSession.isValid]) session is the state.
CreateVoucherAvailability canCreateVoucher(
  AccessControlService access,
  CurrentSession? session,
) {
  if (!access.can(SystemObject.expenseTicket, AccessRight.create)) {
    return CreateVoucherAvailability.absent;
  }
  if (session != null && session.isValid) {
    return CreateVoucherAvailability.enabled;
  }
  return session?.state == SessionState.stale
      ? CreateVoucherAvailability.staleSession
      : CreateVoucherAvailability.noSession;
}

/// What the user may do with one expense voucher (spec 081 data-model
/// "Action availability"). Pure: it needs the voucher, the user's rights and
/// the two cash sessions.
///
/// A missing right means the control is absent, never disabled (§IV).
/// System objects: ExpenseTicket = 82, Expenses = 81. Administrators pass
/// through [AccessControlService.can]; the creator rule still applies to them.
class ExpenseVoucherAvailability {
  const ExpenseVoucherAvailability._({
    required this.canEditDraft,
    required this.canAddLine,
    required this.canConfirm,
    required this.canCancel,
    required this.canVoid,
    required this.canPrint,
    required this.confirmBlockedReason,
    required this.moveNotice,
  });

  /// [employeeId] is the signed-in employee (null: not the creator).
  /// [callerSession] is only needed for an own draft. [voucherSession] is
  /// the voucher's own session; null means the read failed or has not
  /// happened, which counts as open.
  factory ExpenseVoucherAvailability.of({
    required ExpenseVoucher voucher,
    required AccessControlService access,
    required int? employeeId,
    CurrentSession? callerSession,
    CashSession? voucherSession,
  }) {
    final isDraft = voucher.state == ExpenseVoucherState.draft;
    final isConfirmed = voucher.state == ExpenseVoucherState.confirmed;
    final isCreator = employeeId != null && voucher.creatorId == employeeId;
    bool can(SystemObject o, AccessRight r) => access.can(o, r);

    // Own draft with Update on 82: edit, cancel and (state allowing) confirm.
    // Neither needs a session; a stale caller session blocks only confirm.
    final ownDraft =
        isDraft &&
        isCreator &&
        can(SystemObject.expenseTicket, AccessRight.update);
    final sessionValid = callerSession?.isValid ?? false;
    final canConfirm = ownDraft && sessionValid;

    ExpenseVoucherConfirmBlock? blocked;
    if (ownDraft && !sessionValid) {
      blocked = callerSession?.state == SessionState.stale
          ? ExpenseVoucherConfirmBlock.staleSession
          : ExpenseVoucherConfirmBlock.noSession;
    }

    final callerSessionId = callerSession?.session?.cashSessionId;
    final moveNotice =
        canConfirm &&
            callerSessionId != null &&
            callerSessionId != voucher.cashSessionId
        ? (from: voucher.cashSessionId, to: callerSessionId)
        : null;

    // simplified: a failed session read leaves void offered; the server's
    // cash_session.closed refusal explains.
    final voucherSessionOpen =
        voucherSession == null || voucherSession.end == null;

    return ExpenseVoucherAvailability._(
      canEditDraft: ownDraft,
      canAddLine: ownDraft && can(SystemObject.expenses, AccessRight.read),
      canConfirm: canConfirm,
      canCancel: ownDraft,
      canVoid:
          isConfirmed &&
          voucherSessionOpen &&
          can(SystemObject.expenseTicket, AccessRight.delete),
      // The screen adds the canOpenDocument check (DocumentKind).
      canPrint:
          isConfirmed && can(SystemObject.expenseTicket, AccessRight.read),
      confirmBlockedReason: blocked,
      moveNotice: moveNotice,
    );
  }

  /// Notas (✎) and a line's ✎ 🗑: an own draft with Update on 82.
  final bool canEditDraft;

  /// Agregar gasto: [canEditDraft] and Read on Expenses (81, its picker).
  final bool canAddLine;

  /// Confirmar: [canEditDraft] and a valid caller session. The total > 0 rule
  /// is state: the screen disables the button with a tooltip.
  final bool canConfirm;

  /// Cancelar ticket: an own draft with Update on 82, no session needed.
  final bool canCancel;

  /// Anular ticket: Delete on 82, on a confirmed voucher whose session is
  /// open (stale counts as open).
  final bool canVoid;

  /// Imprimir: Read on 82, on a confirmed voucher.
  final bool canPrint;

  /// Set only when the user could confirm but for the caller's session.
  final ExpenseVoucherConfirmBlock? confirmBlockedReason;

  /// Set when the draft's session differs from the caller's valid one: it
  /// moves from `from` to `to` on confirm.
  final ({int from, int to})? moveNotice;

  /// Whether the screen shows no editing controls at all.
  bool get isReadOnly => !canEditDraft;
}
