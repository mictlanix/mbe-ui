import 'package:decimal/decimal.dart';

import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';

/// A summary for tests; override what the case is about.
ExpenseVoucherSummary aVoucherSummary({
  int id = 410,
  ExpenseVoucherState state = ExpenseVoucherState.draft,
  int facilityId = 2,
  int cashSessionId = 77,
  int creatorId = 5,
  String? creatorName = 'Ana Perez',
  DateTime? date,
  String? comment,
  String total = '150.00',
  int lineCount = 1,
}) => ExpenseVoucherSummary(
  id: id,
  state: state,
  facilityId: facilityId,
  cashSessionId: cashSessionId,
  creatorId: creatorId,
  creatorName: creatorName,
  date: date ?? DateTime(2026, 11, 28, 10, 15),
  comment: comment,
  total: Decimal.parse(total),
  lineCount: lineCount,
);

/// A line for tests; override what the case is about.
ExpenseVoucherLine aVoucherLine({
  int id = 900,
  int expenseId = 7,
  String? expenseName = 'Papeleria',
  String amount = '150.00',
  String? comment,
}) => ExpenseVoucherLine(
  id: id,
  expenseId: expenseId,
  expenseName: expenseName,
  amount: Decimal.parse(amount),
  comment: comment,
);

/// A voucher for tests; override what the case is about.
ExpenseVoucher aVoucher({
  int id = 410,
  ExpenseVoucherState state = ExpenseVoucherState.draft,
  int facilityId = 2,
  int cashSessionId = 77,
  int creatorId = 5,
  String? creatorName = 'Ana Perez',
  DateTime? date,
  String? comment,
  List<ExpenseVoucherLine>? lines,
}) {
  final items = lines ?? [aVoucherLine()];
  return ExpenseVoucher(
    id: id,
    state: state,
    facilityId: facilityId,
    cashSessionId: cashSessionId,
    creatorId: creatorId,
    creatorName: creatorName,
    date: date ?? DateTime(2026, 11, 28, 10, 15),
    comment: comment,
    total: items.fold(Decimal.zero, (sum, l) => sum + l.amount),
    lineCount: items.length,
    lines: items,
  );
}

/// A page of summaries for tests.
ExpenseVoucherPage aVoucherPage({
  List<ExpenseVoucherSummary>? items,
  int? total,
  int pageIndex = 0,
  int pageSize = 20,
}) {
  final rows = items ?? [aVoucherSummary()];
  return ExpenseVoucherPage(
    items: rows,
    total: total ?? rows.length,
    pageIndex: pageIndex,
    pageSize: pageSize,
  );
}
