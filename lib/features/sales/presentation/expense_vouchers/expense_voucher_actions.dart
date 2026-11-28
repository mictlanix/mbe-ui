import 'package:decimal/decimal.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/sales/data/expense_voucher_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/domain/repositories/expense_voucher_repository.dart';
import 'package:mbe_ui/features/sales/presentation/cash_session_detail_controller.dart';
import 'package:mbe_ui/features/sales/presentation/current_session_controller.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_detail_controller.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_list_controller.dart';

part 'expense_voucher_actions.g.dart';

/// What `create` answers: the refusal, or the new voucher's id to navigate to.
typedef ExpenseVoucherOpened = ({AppError? error, int? id});

/// The refusals after which the voucher on screen is stale: someone else
/// confirmed, cancelled or voided it, the session closed, or a row lock is
/// held (spec 081 research R13, edge case: two tabs).
const _staleCodes = {
  api.ErrorCode.expenseVoucherPeriodNotCashier,
  api.ErrorCode.expenseVoucherPeriodNotConfirmed,
  api.ErrorCode.documentPeriodNotEditable,
  api.ErrorCode.cashSessionPeriodClosed,
  api.ErrorCode.cashSessionPeriodNotOpen,
  api.ErrorCode.lockPeriodBusy,
};

/// Whether [error] says the voucher on screen is stale. Keyed on the code,
/// never on the text.
bool isStaleVoucherRefusal(AppError error) =>
    _staleCodes.contains(error.problem?.code);

/// Every write on an expense voucher (spec 081 contracts/repository.md,
/// research R5 and R13).
///
/// Each method answers the [AppError] the server refused with, or `null` when
/// it went through, rather than throwing: the dialog or screen that asked
/// shows the refusal where the user is looking. On success the returned
/// voucher is put into its detail provider (when one is alive) and the
/// vouchers list is invalidated. `confirm` and `voidVoucher` also reload the
/// session's Cortes de caja detail, since they move its expected cash. A
/// stale refusal re-fetches the detail.
///
/// Keep-alive because a write outlives the dialog that started it.
@Riverpod(keepAlive: true)
class ExpenseVoucherActions extends _$ExpenseVoucherActions {
  @override
  void build() {}

  /// `POST /expense-vouchers`: a new draft in the caller's open session. The
  /// session is re-read first; without a valid one nothing is sent.
  Future<ExpenseVoucherOpened> create() async {
    final blocked = await _sessionBlock();
    if (blocked != null) return (error: blocked, id: null);
    final (:error, :voucher) = await _run(null, (r) => r.create());
    return (error: error, id: voucher?.id);
  }

  /// `PUT /expense-vouchers/{id}`. A blank [comment] clears the note.
  Future<AppError?> updateNotes(int id, String? comment) async =>
      (await _run(id, (r) => r.updateNotes(id, comment))).error;

  /// `POST /expense-vouchers/{id}/lines`.
  Future<AppError?> addLine(
    int id, {
    required int expenseId,
    required Decimal amount,
    String? comment,
  }) async => (await _run(
    id,
    (r) =>
        r.addLine(id, expenseId: expenseId, amount: amount, comment: comment),
  )).error;

  /// `PUT /expense-vouchers/{id}/lines/{lineId}`.
  Future<AppError?> updateLine(
    int id,
    int lineId, {
    int? expenseId,
    Decimal? amount,
    String? comment,
  }) async => (await _run(
    id,
    (r) => r.updateLine(
      id,
      lineId,
      expenseId: expenseId,
      amount: amount,
      comment: comment,
    ),
  )).error;

  /// `DELETE /expense-vouchers/{id}/lines/{lineId}`.
  Future<AppError?> removeLine(int id, int lineId) async =>
      (await _run(id, (r) => r.removeLine(id, lineId))).error;

  /// `POST /expense-vouchers/{id}/confirm`. The session is re-read first;
  /// without a valid one nothing is sent. The Cortes de caja detail reloaded
  /// is the response's session, the caller's current one, which can differ
  /// from the draft's.
  Future<AppError?> confirm(int id) async {
    final blocked = await _sessionBlock();
    if (blocked != null) return blocked;
    final (:error, :voucher) = await _run(id, (r) => r.confirm(id));
    if (voucher != null) _reloadSession(voucher);
    return error;
  }

  /// `POST /expense-vouchers/{id}/cancel`.
  Future<AppError?> cancel(int id) async =>
      (await _run(id, (r) => r.cancel(id))).error;

  /// `POST /expense-vouchers/{id}/void`. [reason] is trimmed by the
  /// repository.
  Future<AppError?> voidVoucher(int id, String reason) async {
    final (:error, :voucher) = await _run(id, (r) => r.voidVoucher(id, reason));
    if (voucher != null) _reloadSession(voucher);
    return error;
  }

  /// The session-required refusal when the caller has no valid session, or
  /// `null`. A failed re-read counts as not valid (research R5).
  Future<AppError?> _sessionBlock() async {
    try {
      final current = await ref.refresh(
        currentSessionControllerProvider.future,
      );
      if (current.isValid) return null;
    } on Object {
      // A failed read is a missing session.
    }
    return const AppError.validation(
      [],
      'cash_session.not_open',
      ApiProblem(
        codeName: 'cash_session.not_open',
        code: api.ErrorCode.cashSessionPeriodNotOpen,
      ),
    );
  }

  void _reloadSession(ExpenseVoucher voucher) => ref.invalidate(
    cashSessionDetailControllerProvider(voucher.cashSessionId),
  );

  /// The one write path. [id] is the voucher written to (`null` for create),
  /// refreshed after a stale refusal.
  Future<({AppError? error, ExpenseVoucher? voucher})> _run(
    int? id,
    Future<ExpenseVoucher> Function(ExpenseVoucherRepository r) write,
  ) async {
    final ExpenseVoucher voucher;
    try {
      voucher = await write(ref.read(expenseVoucherRepositoryProvider));
    } on AppError catch (error) {
      if (id != null && isStaleVoucherRefusal(error)) {
        final detail = expenseVoucherDetailControllerProvider(id);
        if (ref.exists(detail)) await ref.read(detail.notifier).refresh();
      }
      return (error: error, voucher: null);
    }
    final detail = expenseVoucherDetailControllerProvider(voucher.id);
    if (ref.exists(detail)) ref.read(detail.notifier).put(voucher);
    ref.invalidate(expenseVouchersListControllerProvider);
    return (error: null, voucher: voucher);
  }
}
