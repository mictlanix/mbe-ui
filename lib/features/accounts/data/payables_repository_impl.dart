import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/accounts/data/party_account_mapper.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/domain/repositories/payables_repository.dart';

final payablesRepositoryProvider = Provider<PayablesRepository>(
  (ref) => PayablesRepositoryImpl(ref.watch(dioProvider)),
);

/// `PayablesRepository` backed by the generated `AccountsPayableApi` (spec 084
/// contracts/repository.md). It mirrors `ReceivablesRepositoryImpl` without
/// the facility and sales-agent parameters, which this side never sends.
class PayablesRepositoryImpl implements PayablesRepository {
  PayablesRepositoryImpl(Dio dio)
    : _api = api.AccountsPayableApi(dio, appSerializers);

  final api.AccountsPayableApi _api;

  /// The server's own ceiling on `limit`.
  static const maxLimit = 200;

  @override
  Future<AccountsPage> list({
    required AccountsSort sort,
    required bool overdueOnly,
    int? partyId,
    required int skip,
    required int limit,
  }) async {
    try {
      final result = (await _api.listAccountsPayableApiV1AccountsPayableGet(
        party: partyId,
        // Off is omitted, not sent: the server's default is "every supplier".
        overdue: overdueOnly ? true : null,
        sort: sort.name,
        skip: skip,
        limit: limit > maxLimit ? maxLimit : limit,
      )).data;
      if (result == null) throw const AppError.server();
      return mapPage(result);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<PartyAccount> account({required int supplierId}) async {
    try {
      final result =
          (await _api.getAccountPayableApiV1AccountsPayableSupplierIdGet(
            supplierId: supplierId,
          )).data;
      if (result == null) throw const AppError.server();
      return mapAccount(result);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<StatementEmailReceipt> emailStatement({
    required int supplierId,
    required List<int> contactIds,
    required List<String> to,
  }) async {
    try {
      final result =
          (await _api
                  .emailStatementApiV1AccountsPayableSupplierIdStatementEmailPost(
                    supplierId: supplierId,
                    statementEmailRequest: api.StatementEmailRequest(
                      (b) => b
                        ..contacts = BuiltList<int>(contactIds).toBuilder()
                        ..to = BuiltList<String>(to).toBuilder(),
                    ),
                  ))
              .data;
      if (result == null) throw const AppError.server();
      return mapEmailReceipt(result);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }
}

AppError _toAppError(DioException error) {
  final mapped = error.error;
  return mapped is AppError ? mapped : mapDioException(error);
}
