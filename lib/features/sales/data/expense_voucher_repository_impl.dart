import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:one_of/any_of.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/domain/repositories/expense_voucher_repository.dart';

final expenseVoucherRepositoryProvider = Provider<ExpenseVoucherRepository>(
  (ref) => ExpenseVoucherRepositoryImpl(ref.watch(dioProvider)),
);

/// `ExpenseVoucherRepository` backed by the generated `ExpenseVouchersApi`
/// (spec 081 research R4, R7 and R8).
class ExpenseVoucherRepositoryImpl implements ExpenseVoucherRepository {
  ExpenseVoucherRepositoryImpl(Dio dio)
    : _api = api.ExpenseVouchersApi(dio, appSerializers);

  final api.ExpenseVouchersApi _api;

  @override
  Future<ExpenseVoucherPage> list({
    ExpenseVoucherStatusFilter? status,
    int? facility,
    int? creator,
    DateTime? from,
    DateTime? to,
    required int skip,
    required int limit,
  }) async {
    try {
      final result = (await _api.listExpenseVouchersApiV1ExpenseVouchersGet(
        status: status?.name,
        facility: facility,
        creator: creator,
        from: from?.toDate(),
        to: to?.toDate(),
        skip: skip,
        limit: limit,
      )).data;
      if (result == null) throw const AppError.server();
      return ExpenseVoucherPage(
        items: result.items.map(_summary).toList(),
        total: result.total,
        pageIndex: skip ~/ limit,
        pageSize: limit,
      );
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<ExpenseVoucher> get(int id) => _voucher(
    () => _api.getExpenseVoucherApiV1ExpenseVouchersVoucherIdGet(voucherId: id),
  );

  @override
  Future<ExpenseVoucher> create() => _voucher(
    () => _api.createExpenseVoucherApiV1ExpenseVouchersPost(
      expenseVoucherCreate: api.ExpenseVoucherCreate(),
    ),
  );

  @override
  Future<ExpenseVoucher> updateNotes(int id, String? comment) => _voucher(
    () => _api.updateExpenseVoucherApiV1ExpenseVouchersVoucherIdPut(
      voucherId: id,
      // The generated update drops null, so a cleared note goes as "" (R8).
      expenseVoucherUpdate: api.ExpenseVoucherUpdate(
        (b) => b.comment = _sent(comment),
      ),
    ),
  );

  @override
  Future<ExpenseVoucher> addLine(
    int id, {
    required int expenseId,
    required Decimal amount,
    String? comment,
  }) => _voucher(
    () => _api.addExpenseVoucherLineApiV1ExpenseVouchersVoucherIdLinesPost(
      voucherId: id,
      expenseVoucherLineCreate: api.ExpenseVoucherLineCreate((b) {
        b.expense = expenseId;
        _setAmount1(b.amount, amount);
        b.comment = comment;
      }),
    ),
  );

  @override
  Future<ExpenseVoucher> updateLine(
    int id,
    int lineId, {
    int? expenseId,
    Decimal? amount,
    String? comment,
  }) => _voucher(
    () => _api
        .updateExpenseVoucherLineApiV1ExpenseVouchersVoucherIdLinesLineIdPut(
          voucherId: id,
          lineId: lineId,
          expenseVoucherLineUpdate: api.ExpenseVoucherLineUpdate((b) {
            b.expense = expenseId;
            if (amount != null) _setAmount2(b.amount, amount);
            b.comment = comment == null ? null : _sent(comment);
          }),
        ),
  );

  @override
  Future<ExpenseVoucher> removeLine(int id, int lineId) => _voucher(
    () => _api
        .removeExpenseVoucherLineApiV1ExpenseVouchersVoucherIdLinesLineIdDelete(
          voucherId: id,
          lineId: lineId,
        ),
  );

  @override
  Future<ExpenseVoucher> confirm(int id) => _voucher(
    () => _api.confirmExpenseVoucherApiV1ExpenseVouchersVoucherIdConfirmPost(
      voucherId: id,
    ),
  );

  @override
  Future<ExpenseVoucher> cancel(int id) => _voucher(
    () => _api.cancelExpenseVoucherApiV1ExpenseVouchersVoucherIdCancelPost(
      voucherId: id,
    ),
  );

  @override
  Future<ExpenseVoucher> voidVoucher(int id, String reason) => _voucher(
    () => _api.voidExpenseVoucherApiV1ExpenseVouchersVoucherIdVoidPost(
      voucherId: id,
      reversalRequest: api.ReversalRequest((b) => b.reason = reason.trim()),
    ),
  );

  Future<ExpenseVoucher> _voucher(
    Future<Response<api.ExpenseVoucherResponse>> Function() call,
  ) async {
    try {
      final result = (await call()).data;
      if (result == null) throw const AppError.server();
      return _toVoucher(result);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }
}

/// The wire carries amounts as decimal strings (`anyOf: [string, num]`): the
/// String arm, key `0`, as everywhere else (`wire_value_setters.dart`). The
/// create and update line bodies each have their own wrapper type.
void _setAmount1(api.Amount1Builder builder, Decimal value) {
  builder.anyOf = AnyOf2<String, num>(values: {0: value.toString()});
}

void _setAmount2(api.Amount2Builder builder, Decimal value) {
  builder.anyOf = AnyOf2<String, num>(values: {0: value.toString()});
}

/// A blank or absent note goes as "" so the server clears it (R8).
String _sent(String? comment) => (comment ?? '').trim().isEmpty ? '' : comment!;

/// `status` + `voided` into the four states. An unknown wire value is a
/// mapping error, never a guess; `paid` never occurs on a voucher.
ExpenseVoucherState _state(api.DocumentStatus status, bool voided) {
  if (status == api.DocumentStatus.draft) return ExpenseVoucherState.draft;
  if (status == api.DocumentStatus.completed) {
    return ExpenseVoucherState.confirmed;
  }
  if (status == api.DocumentStatus.cancelled) {
    return voided ? ExpenseVoucherState.voided : ExpenseVoucherState.cancelled;
  }
  throw AppError.server(
    message: 'Unexpected expense voucher status: ${status.name}',
  );
}

/// An unparseable decimal string is a mapping error.
Decimal _decimal(String value) {
  final parsed = Decimal.tryParse(value);
  if (parsed == null) {
    throw AppError.server(message: 'Unexpected decimal value: $value');
  }
  return parsed;
}

String? _note(String? comment) => (comment ?? '').isEmpty ? null : comment;

ExpenseVoucherSummary _summary(api.ExpenseVoucherSummary s) =>
    ExpenseVoucherSummary(
      id: s.expenseVoucherId,
      state: _state(s.status, s.voided),
      facilityId: s.facility,
      cashSessionId: s.cashSession,
      creatorId: s.creator,
      creatorName: s.creatorName,
      date: s.date,
      comment: _note(s.comment),
      total: _decimal(s.total),
      lineCount: s.lineCount,
    );

ExpenseVoucher _toVoucher(api.ExpenseVoucherResponse r) => ExpenseVoucher(
  id: r.expenseVoucherId,
  state: _state(r.status, r.voided),
  facilityId: r.facility,
  cashSessionId: r.cashSession,
  creatorId: r.creator,
  creatorName: r.creatorName,
  facilityName: r.facilityName,
  date: r.date,
  comment: _note(r.comment),
  total: _decimal(r.total),
  lineCount: r.lineCount,
  lines: r.lines?.map(_line).toList() ?? [],
);

ExpenseVoucherLine _line(api.ExpenseVoucherLine l) => ExpenseVoucherLine(
  id: l.expenseVoucherDetailId,
  expenseId: l.expense,
  expenseName: l.expenseName,
  amount: _decimal(l.amount),
  comment: _note(l.comment),
);

AppError _toAppError(DioException error) {
  final mapped = error.error;
  return mapped is AppError ? mapped : mapDioException(error);
}
