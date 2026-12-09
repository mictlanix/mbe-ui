import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mbe_ui/core/widgets/catalog_pagination.dart';

part 'expense_voucher.freezed.dart';

/// Where an expense voucher stands (spec 081 data-model). The server sends a
/// document status plus a `voided` flag; the four values here are derived from
/// the two so a cancelled draft and a voided voucher stay apart.
enum ExpenseVoucherState { draft, confirmed, cancelled, voided }

/// The server's `status` list filter values. A voided voucher is `cancelled`
/// there (it has no `voided` filter), so the drawer's one "Cancelado/Anulado"
/// choice is [cancelled] (spec 081 FR-004, research R4). The names are the
/// wire values.
enum ExpenseVoucherStatusFilter { draft, completed, cancelled }

/// One row of the vouchers list.
@freezed
abstract class ExpenseVoucherSummary with _$ExpenseVoucherSummary {
  const factory ExpenseVoucherSummary({
    /// The voucher number: global, with no serial.
    required int id,
    required ExpenseVoucherState state,
    required int facilityId,
    required int cashSessionId,

    /// An employee id.
    required int creatorId,
    String? creatorName,

    /// Creation time, then confirmation time.
    required DateTime date,
    String? comment,
    required Decimal total,
    required int lineCount,
  }) = _ExpenseVoucherSummary;
}

/// A page of vouchers.
typedef ExpenseVoucherPage = CatalogPage<ExpenseVoucherSummary>;

/// A line of a voucher.
@freezed
abstract class ExpenseVoucherLine with _$ExpenseVoucherLine {
  const factory ExpenseVoucherLine({
    required int id,
    required int expenseId,
    String? expenseName,

    /// Above 0, 2 decimals.
    required Decimal amount,
    String? comment,
  }) = _ExpenseVoucherLine;
}

/// A voucher with its lines.
@freezed
abstract class ExpenseVoucher with _$ExpenseVoucher {
  const factory ExpenseVoucher({
    required int id,
    required ExpenseVoucherState state,
    required int facilityId,
    required int cashSessionId,
    required int creatorId,
    String? creatorName,
    required DateTime date,
    String? comment,
    required Decimal total,
    required int lineCount,
    required List<ExpenseVoucherLine> lines,

    /// The server's joined facility name (mbe-api#374); null when none.
    String? facilityName,
  }) = _ExpenseVoucher;
}
