import 'package:decimal/decimal.dart';

import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';

/// Expense vouchers (spec 081), over the generated `ExpenseVouchersApi`. Every
/// method throws `AppError` on failure. Every write returns the full voucher.
abstract class ExpenseVoucherRepository {
  /// `GET /expense-vouchers`. [status] is a document status as the server
  /// knows it: draft, completed or cancelled (a voided voucher is a cancelled
  /// one, so the server has no separate filter). [creator] is an employee id.
  Future<ExpenseVoucherPage> list({
    ExpenseVoucherStatusFilter? status,
    int? facility,
    int? creator,
    DateTime? from,
    DateTime? to,
    required int skip,
    required int limit,
  });

  Future<ExpenseVoucher> get(int id);

  /// A new empty draft in the caller's open session.
  Future<ExpenseVoucher> create();

  /// A null or blank [comment] clears the note.
  Future<ExpenseVoucher> updateNotes(int id, String? comment);

  Future<ExpenseVoucher> addLine(
    int id, {
    required int expenseId,
    required Decimal amount,
    String? comment,
  });

  /// A blank [comment] clears the line's note.
  Future<ExpenseVoucher> updateLine(
    int id,
    int lineId, {
    int? expenseId,
    Decimal? amount,
    String? comment,
  });

  Future<ExpenseVoucher> removeLine(int id, int lineId);

  Future<ExpenseVoucher> confirm(int id);

  Future<ExpenseVoucher> cancel(int id);

  /// [reason] is trimmed before it is sent.
  Future<ExpenseVoucher> voidVoucher(int id, String reason);
}
