import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_api_client/mbe_api_client.dart' show DateTimeToDate;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/accounts/data/party_account_mapper.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/domain/repositories/receivables_repository.dart';

final receivablesRepositoryProvider = Provider<ReceivablesRepository>(
  (ref) => ReceivablesRepositoryImpl(ref.watch(dioProvider)),
);

/// `ReceivablesRepository` backed by the generated `AccountsReceivableApi`
/// (spec 083 contracts/repository.md).
class ReceivablesRepositoryImpl implements ReceivablesRepository {
  ReceivablesRepositoryImpl(Dio dio)
    : _api = api.AccountsReceivableApi(dio, appSerializers);

  final api.AccountsReceivableApi _api;

  /// The server's own ceiling on `limit`.
  static const maxLimit = 200;

  @override
  Future<AccountsPage> list({
    required AccountsSort sort,
    required bool overdueOnly,
    int? partyId,
    int? salesAgentId,
    int? facilityId,
    DateTime? asOf,
    required int skip,
    required int limit,
  }) async {
    try {
      final result = (await _api.listAccountsReceivableApiV1AccountsReceivableGet(
        asOf: asOf?.toDate(),
        party: partyId,
        // Off is omitted, not sent: the server's default is "every customer".
        overdue: overdueOnly ? true : null,
        facility: facilityId,
        salesAgent: salesAgentId,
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
  Future<PartyAccount> account({required int customerId}) async {
    try {
      final result =
          (await _api.getAccountReceivableApiV1AccountsReceivableCustomerIdGet(
            customerId: customerId,
          )).data;
      if (result == null) throw const AppError.server();
      return mapAccount(result);
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }

  @override
  Future<StatementEmailReceipt> emailStatement({
    required int customerId,
    required List<int> contactIds,
    required List<String> to,
  }) async {
    try {
      final result =
          (await _api
                  .emailStatementApiV1AccountsReceivableCustomerIdStatementEmailPost(
                    customerId: customerId,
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
