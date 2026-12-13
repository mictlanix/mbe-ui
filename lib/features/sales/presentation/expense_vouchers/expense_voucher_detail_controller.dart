import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/features/sales/data/cash_session_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/expense_voucher_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/cash_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/current_session_controller.dart';

part 'expense_voucher_detail_controller.freezed.dart';
part 'expense_voucher_detail_controller.g.dart';

/// What the detail screen needs to decide its controls (spec 081 research R6).
@freezed
abstract class ExpenseVoucherDetail with _$ExpenseVoucherDetail {
  const factory ExpenseVoucherDetail({
    required ExpenseVoucher voucher,

    /// The voucher's own session: closed when `end != null`. `null` when it
    /// could not be read.
    CashSession? voucherSession,

    /// The caller's current session, read for a draft only (a draft can move
    /// to it on confirm). `null` for any other state or when it could not be
    /// read.
    CurrentSession? callerSession,
  }) = _ExpenseVoucherDetail;
}

/// One voucher for its detail screen, keyed by id (spec 081 research R6). A
/// failed voucher read keeps the repository's `AppError`, so a 403 or 404 is
/// the screen's not-found case.
///
/// Writes go through `ExpenseVoucherActions`, which puts the voucher the
/// server returned straight into this provider.
@riverpod
class ExpenseVoucherDetailController extends _$ExpenseVoucherDetailController {
  @override
  Future<ExpenseVoucherDetail> build(int id) => _load(refreshCaller: false);

  /// Re-fetches everything, keeping the current detail on screen meanwhile.
  Future<void> refresh() async {
    state = await AsyncValue.guard(() => _load(refreshCaller: true));
  }

  /// Shows [voucher], the server's answer to a write, and reloads nothing
  /// else. A voucher that moved to another session (confirm posts it to the
  /// caller's current one) takes that session, already held, as its own
  /// (#421); a move anywhere else drops the held session.
  void put(ExpenseVoucher voucher) {
    final held = state.value;
    final callerSession = held?.callerSession?.session;
    state = AsyncData(
      ExpenseVoucherDetail(
        voucher: voucher,
        voucherSession: switch (voucher.cashSessionId) {
          final id when held?.voucherSession?.cashSessionId == id =>
            held?.voucherSession,
          final id when callerSession?.cashSessionId == id => callerSession,
          _ => null,
        },
        callerSession: held?.callerSession,
      ),
    );
  }

  Future<ExpenseVoucherDetail> _load({required bool refreshCaller}) async {
    final voucher = await ref.read(expenseVoucherRepositoryProvider).get(id);
    final results = await Future.wait<Object?>([
      _session(voucher.cashSessionId),
      if (voucher.state == ExpenseVoucherState.draft) _caller(refreshCaller),
    ]);
    return ExpenseVoucherDetail(
      voucher: voucher,
      voucherSession: results[0] as CashSession?,
      callerSession: results.length > 1 ? results[1] as CurrentSession? : null,
    );
  }

  // simplified: a failed session read (no Read on POS, network) leaves the
  // field null and the voucher is treated as having an open session, so void
  // stays offered and the server's cash_session.closed refusal explains. When
  // that binds, show a "session unavailable" hint.
  Future<CashSession?> _session(int cashSessionId) async {
    try {
      return await ref
          .read(cashSessionRepositoryProvider)
          .get(cashSessionId: cashSessionId);
    } on Object {
      return null;
    }
  }

  // simplified: a failed read of the caller's session leaves it null, which
  // the availability rules treat as no valid session (confirm blocked). When
  // that binds, tell the user the session could not be read.
  Future<CurrentSession?> _caller(bool refresh) async {
    try {
      return refresh
          ? await ref.refresh(currentSessionControllerProvider.future)
          : await ref.read(currentSessionControllerProvider.future);
    } on Object {
      return null;
    }
  }
}
