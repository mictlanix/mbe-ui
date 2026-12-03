import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/documents/domain/document_source.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/network/dio_client.dart';

final documentSourceProvider = Provider<DocumentSource>((ref) {
  return DocumentSourceImpl(ref.watch(dioProvider));
});

/// `DocumentSource` backed by the three generated print methods mbe-api#231
/// added (spec 044 contracts/consumed-endpoints.md), plus the quote document
/// mbe-api spec 024 added (spec 053 contracts/consumed-endpoints.md E1), plus
/// the payment ticket mbe-api#272 added (spec 055 research R4), plus the refund
/// receipt mbe-api#287 added (spec 057 research R10), plus the delivery order
/// ticket and Letter document mbe-api spec 026 added (spec 064 research R1),
/// plus the fiscal document PDF mbe-api spec 020 added (spec 066 research R9),
/// plus the itinerary ticket and delivery notes mbe-api spec 026 added (spec
/// 075 research R11), plus the purchase order document (spec 080 research
/// R13), plus the customer statement (spec 083 research R13) and the supplier
/// statement (spec 084 research R12).
///
/// A PDF has no DTO, so there is no mapping: the bytes are returned exactly as
/// the server sent them (FR-020). The generated methods already ask dio for
/// `ResponseType.bytes`, which is why no raw-dio bypass is needed
/// (`generated_client_bytes_test.dart` guards that), with one exception: the
/// statements, which mbe-api declares as JSON (mbe-api#364) and are fetched
/// with dio directly until that is fixed.
class DocumentSourceImpl implements DocumentSource {
  DocumentSourceImpl(Dio dio)
    : _dio = dio,
      _salesOrders = api.SalesOrdersApi(dio, appSerializers),
      _cashSessions = api.CashSessionsApi(dio, appSerializers),
      _salesQuotes = api.SalesQuotesApi(dio, appSerializers),
      _customerPayments = api.CustomerPaymentsApi(dio, appSerializers),
      _customerRefunds = api.CustomerRefundsApi(dio, appSerializers),
      _deliveryOrders = api.DeliveryOrdersApi(dio, appSerializers),
      _fiscalDocuments = api.FiscalDocumentsApi(dio, appSerializers),
      _itineraries = api.DeliveryItinerariesApi(dio, appSerializers),
      _purchaseOrders = api.PurchaseOrdersApi(dio, appSerializers),
      _expenseVouchers = api.ExpenseVouchersApi(dio, appSerializers);

  final Dio _dio;
  final api.SalesOrdersApi _salesOrders;
  final api.CashSessionsApi _cashSessions;
  final api.SalesQuotesApi _salesQuotes;
  final api.CustomerPaymentsApi _customerPayments;
  final api.CustomerRefundsApi _customerRefunds;
  final api.DeliveryOrdersApi _deliveryOrders;
  final api.FiscalDocumentsApi _fiscalDocuments;
  final api.DeliveryItinerariesApi _itineraries;
  final api.PurchaseOrdersApi _purchaseOrders;
  final api.ExpenseVouchersApi _expenseVouchers;

  @override
  Future<RenderedDocument> fetch(DocumentRef ref) async {
    try {
      final response = await switch (ref.kind) {
        DocumentKind.saleTicket =>
          _salesOrders
              .printSalesOrderTicketApiV1SalesOrdersSalesOrderIdTicketGet(
                salesOrderId: ref.recordId,
              ),
        DocumentKind.salesOrder =>
          _salesOrders
              .printSalesOrderDocumentApiV1SalesOrdersSalesOrderIdDocumentGet(
                salesOrderId: ref.recordId,
              ),
        DocumentKind.cashCut =>
          _cashSessions
              .printCashSessionCutApiV1CashSessionsCashSessionIdTicketGet(
                cashSessionId: ref.recordId,
              ),
        DocumentKind.salesQuote =>
          _salesQuotes
              .printSalesQuoteDocumentApiV1SalesQuotesSalesQuoteIdDocumentGet(
                salesQuoteId: ref.recordId,
              ),
        DocumentKind.customerPaymentTicket =>
          _customerPayments
              .printCustomerPaymentTicketApiV1CustomerPaymentsCustomerPaymentIdTicketGet(
                customerPaymentId: ref.recordId,
              ),
        DocumentKind.customerRefundReceipt =>
          _customerRefunds
              .printCustomerRefundTicketApiV1CustomerRefundsCustomerRefundIdTicketGet(
                customerRefundId: ref.recordId,
              ),
        DocumentKind.deliveryTicket =>
          _deliveryOrders
              .printDeliveryOrderTicketApiV1DeliveryOrdersDeliveryOrderIdTicketGet(
                deliveryOrderId: ref.recordId,
                warehouse: ref.warehouseId,
              ),
        DocumentKind.deliveryOrderDocument =>
          _deliveryOrders
              .printDeliveryOrderDocumentApiV1DeliveryOrdersDeliveryOrderIdDocumentGet(
                deliveryOrderId: ref.recordId,
              ),
        DocumentKind.fiscalDocument =>
          _fiscalDocuments
              .printFiscalDocumentApiV1FiscalDocumentsFiscalDocumentIdPdfGet(
                fiscalDocumentId: ref.recordId,
              ),
        DocumentKind.itineraryTicket =>
          _itineraries
              .printItineraryTicketApiV1DeliveryItinerariesItineraryIdTicketGet(
                itineraryId: ref.recordId,
              ),
        DocumentKind.itineraryDeliveryNotes =>
          _itineraries
              .printDeliveryNotesApiV1DeliveryItinerariesItineraryIdDeliveryNotesGet(
                itineraryId: ref.recordId,
              ),
        DocumentKind.purchaseOrder =>
          _purchaseOrders
              .printPurchaseOrderDocumentApiV1PurchaseOrdersOrderIdDocumentGet(
                orderId: ref.recordId,
              ),
        DocumentKind.purchaseQuotation =>
          _purchaseOrders
              .printPurchaseOrderQuotationApiV1PurchaseOrdersOrderIdQuotationGet(
                orderId: ref.recordId,
              ),
        DocumentKind.expenseVoucher =>
          _expenseVouchers
              .printExpenseVoucherApiV1ExpenseVouchersVoucherIdTicketGet(
                voucherId: ref.recordId,
              ),
        // simplified: mbe-api declares this route's 200 as JSON (it lacks
        // `response_class=Response, responses=PDF_RESPONSE`), so the generated
        // method is typed `JsonObject` and would decode the PDF as text. Fetch
        // the bytes directly, with the same body and error handling as the
        // rest. Once mbe-api#364 ships and the client is regenerated, switch to
        // the generated `AccountsReceivableApi` statement method and delete
        // this branch (and `_dio`).
        DocumentKind.customerStatement => _dio.get<Uint8List>(
          '/api/v1/accounts-receivable/${ref.recordId}/statement',
          options: Options(responseType: ResponseType.bytes),
        ),
        // simplified: the supplier statement has the same gap (mbe-api#364),
        // so it is fetched the same way. Switch it to the generated
        // `AccountsPayableApi` statement method with the customer one, and
        // delete both branches (and `_dio`).
        DocumentKind.supplierStatement => _dio.get<Uint8List>(
          '/api/v1/accounts-payable/${ref.recordId}/statement',
          options: Options(responseType: ResponseType.bytes),
        ),
      };

      // A 200 that is not a PDF (an HTML login page from a proxy, an empty
      // body) must never reach a viewer or a printer (FR-020).
      final bytes = response.data;
      if (bytes == null || !_looksLikePdf(bytes)) {
        throw const AppError.server();
      }

      return RenderedDocument(
        bytes: bytes,
        filename:
            _filenameFrom(response.headers) ??
            ref.kind.fallbackFilename(ref.recordId),
      );
    } on DioException catch (e) {
      throw _toAppError(e);
    }
  }
}

/// `%PDF-` — the four-byte-plus-dash signature every PDF starts with.
bool _looksLikePdf(Uint8List bytes) =>
    bytes.length >= 5 &&
    bytes[0] == 0x25 &&
    bytes[1] == 0x50 &&
    bytes[2] == 0x44 &&
    bytes[3] == 0x46 &&
    bytes[4] == 0x2D;

final _quotedFilename = RegExp(r'filename="([^"]*)"', caseSensitive: false);
final _bareFilename = RegExp(r'filename=([^;\s]+)', caseSensitive: false);

/// The `filename` of a `Content-Disposition` header, reduced to its last path
/// segment so a server-supplied name can never carry a directory (research
/// R10). `null` when there is no usable name, so the caller falls back.
String? _filenameFrom(Headers headers) {
  final disposition = headers.value('content-disposition');
  if (disposition == null) return null;
  final match =
      _quotedFilename.firstMatch(disposition) ??
      _bareFilename.firstMatch(disposition);
  final raw = match?.group(1)?.trim();
  if (raw == null || raw.isEmpty) return null;
  final name = raw.split(RegExp(r'[\\/]')).last.trim();
  return name.isEmpty ? null : name;
}

/// The interceptor has already attached the mapped [AppError]; fall back to
/// mapping here for callers that run without it (integration tests).
AppError _toAppError(DioException error) {
  final mapped = error.error;
  return mapped is AppError ? mapped : mapDioException(error);
}
