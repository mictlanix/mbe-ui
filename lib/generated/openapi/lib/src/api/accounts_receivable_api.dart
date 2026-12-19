//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'dart:typed_data';
import 'package:mbe_api_client/src/api_util.dart';
import 'package:mbe_api_client/src/model/accounts_summary_response.dart';
import 'package:mbe_api_client/src/model/date.dart';
import 'package:mbe_api_client/src/model/party_detail.dart';
import 'package:mbe_api_client/src/model/problem.dart';
import 'package:mbe_api_client/src/model/statement_email_request.dart';
import 'package:mbe_api_client/src/model/statement_email_response.dart';

class AccountsReceivableApi {
  final Dio _dio;

  final Serializers _serializers;

  const AccountsReceivableApi(this._dio, this._serializers);

  /// Email Statement
  /// Email the statement to the customer&#39;s contacts and typed addresses, and record the send on the customer (FR-024).
  ///
  /// Parameters:
  /// * [customerId]
  /// * [statementEmailRequest]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [StatementEmailResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<StatementEmailResponse>>
  emailStatementApiV1AccountsReceivableCustomerIdStatementEmailPost({
    required int customerId,
    required StatementEmailRequest statementEmailRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/accounts-receivable/{customer_id}/statement/email'
        .replaceAll(
          '{'
          r'customer_id'
          '}',
          encodeQueryParameter(
            _serializers,
            customerId,
            const FullType(int),
          ).toString(),
        );
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{...?headers},
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {'type': 'oauth2', 'name': 'OAuth2PasswordBearer'},
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(StatementEmailRequest);
      _bodyData = _serializers.serialize(
        statementEmailRequest,
        specifiedType: _type,
      );
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _options.compose(_dio.options, _path),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    StatementEmailResponse? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null
          ? null
          : _serializers.deserialize(
                  rawResponse,
                  specifiedType: const FullType(StatementEmailResponse),
                )
                as StatementEmailResponse;
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<StatementEmailResponse>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Get Account Receivable
  /// The customer&#39;s open orders in scope, and the payments that can be applied to them.  Another facility&#39;s payments are PaymentsEditor (100) territory, as on &#x60;GET /customer-payments&#x60; (#271), whether or not the caller holds SearchCreditsFromAllStores.
  ///
  /// Parameters:
  /// * [customerId]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [PartyDetail] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PartyDetail>>
  getAccountReceivableApiV1AccountsReceivableCustomerIdGet({
    required int customerId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/accounts-receivable/{customer_id}'.replaceAll(
      '{'
      r'customer_id'
      '}',
      encodeQueryParameter(
        _serializers,
        customerId,
        const FullType(int),
      ).toString(),
    );
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{...?headers},
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {'type': 'oauth2', 'name': 'OAuth2PasswordBearer'},
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    PartyDetail? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null
          ? null
          : _serializers.deserialize(
                  rawResponse,
                  specifiedType: const FullType(PartyDetail),
                )
                as PartyDetail;
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PartyDetail>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// List Accounts Receivable
  ///
  ///
  /// Parameters:
  /// * [party] - One customer
  /// * [overdue] - Only customers with something overdue
  /// * [facility] - Needs SearchCreditsFromAllStores (101)
  /// * [salesAgent]
  /// * [sort]
  /// * [skip]
  /// * [limit]
  /// * [asOf] - The balances at the end of this day, as `POST /analytics/query` reads a receivable: today (or a later day) is live; an earlier day reads the stored month-end on or before it, which the response's `as_of` names. A month-end before 2025-01-31 is `analytics.before_history`.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AccountsSummaryResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AccountsSummaryResponse>>
  listAccountsReceivableApiV1AccountsReceivableGet({
    int? party,
    bool? overdue = false,
    int? facility,
    int? salesAgent,
    String? sort = 'owed',
    int? skip = 0,
    int? limit = 50,
    Date? asOf,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/accounts-receivable';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{...?headers},
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {'type': 'oauth2', 'name': 'OAuth2PasswordBearer'},
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (party != null)
        r'party': encodeQueryParameter(
          _serializers,
          party,
          const FullType(int),
        ),
      if (overdue != null)
        r'overdue': encodeQueryParameter(
          _serializers,
          overdue,
          const FullType(bool),
        ),
      if (facility != null)
        r'facility': encodeQueryParameter(
          _serializers,
          facility,
          const FullType(int),
        ),
      if (salesAgent != null)
        r'sales_agent': encodeQueryParameter(
          _serializers,
          salesAgent,
          const FullType(int),
        ),
      if (sort != null)
        r'sort': encodeQueryParameter(
          _serializers,
          sort,
          const FullType(String),
        ),
      if (skip != null)
        r'skip': encodeQueryParameter(_serializers, skip, const FullType(int)),
      if (limit != null)
        r'limit': encodeQueryParameter(
          _serializers,
          limit,
          const FullType(int),
        ),
      if (asOf != null)
        r'as_of': encodeQueryParameter(
          _serializers,
          asOf,
          const FullType(Date),
        ),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AccountsSummaryResponse? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null
          ? null
          : _serializers.deserialize(
                  rawResponse,
                  specifiedType: const FullType(AccountsSummaryResponse),
                )
                as AccountsSummaryResponse;
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AccountsSummaryResponse>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Print Statement
  /// The customer&#39;s account statement as a PDF, covering every facility (FR-023, FR-025).
  ///
  /// Parameters:
  /// * [customerId]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Uint8List] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Uint8List>>
  printStatementApiV1AccountsReceivableCustomerIdStatementGet({
    required int customerId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/accounts-receivable/{customer_id}/statement'
        .replaceAll(
          '{'
          r'customer_id'
          '}',
          encodeQueryParameter(
            _serializers,
            customerId,
            const FullType(int),
          ).toString(),
        );
    final _options = Options(
      method: r'GET',
      responseType: ResponseType.bytes,
      headers: <String, dynamic>{...?headers},
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {'type': 'oauth2', 'name': 'OAuth2PasswordBearer'},
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    Uint8List? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : rawResponse as Uint8List;
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Uint8List>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }
}
