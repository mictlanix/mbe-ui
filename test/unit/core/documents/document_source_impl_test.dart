import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/documents/data/document_source_impl.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/auth_interceptor.dart';
import 'package:mbe_ui/core/storage/token_storage.dart';

/// Drives the real generated print methods through a stubbed dio adapter, with
/// the real [AuthInterceptor] attached, so the byte-body error path is the one
/// production runs (spec 044 research R9, R15).
void main() {
  group('DocumentSourceImpl.fetch — success', () {
    test('returns the bytes exactly as the server sent them (FR-020)', () async {
      final bytes = _pdf([1, 2, 3, 250, 251, 252, 0, 255]);
      final source = _sourceWith(
        (options) async => _pdfResponse(bytes, filename: 'ticket-00000042.pdf'),
      );

      final document = await source.fetch(_ref(DocumentKind.saleTicket, 42));

      // Bytes above 0x7F are exactly what a UTF-8 decode would have corrupted.
      expect(document.bytes, orderedEquals(bytes));
    });

    test('requests the route for each kind', () async {
      final paths = <String>[];
      final source = _sourceWith((options) async {
        paths.add(options.path);
        return _pdfResponse(_pdf([1]), filename: 'x.pdf');
      });

      await source.fetch(_ref(DocumentKind.saleTicket, 42));
      await source.fetch(_ref(DocumentKind.salesOrder, 42));
      await source.fetch(_ref(DocumentKind.cashCut, 7));
      await source.fetch(_ref(DocumentKind.salesQuote, 42));
      await source.fetch(_ref(DocumentKind.customerPaymentTicket, 18342));
      await source.fetch(_ref(DocumentKind.customerRefundReceipt, 9601));

      expect(paths, [
        '/api/v1/sales-orders/42/ticket',
        '/api/v1/sales-orders/42/document',
        '/api/v1/cash-sessions/7/ticket',
        '/api/v1/sales-quotes/42/document',
        '/api/v1/customer-payments/18342/ticket',
        '/api/v1/customer-refunds/9601/ticket',
      ]);
    });

    test('delivery order documents use their routes (spec 064)', () async {
      final requests = <(String, Map<String, dynamic>)>[];
      final source = _sourceWith((options) async {
        requests.add((options.path, options.queryParameters));
        return _pdfResponse(_pdf([1]), filename: 'x.pdf');
      });

      await source.fetch(_ref(DocumentKind.deliveryTicket, 30242));
      await source.fetch(
        DocumentRef(
          kind: DocumentKind.deliveryTicket,
          recordId: 30242,
          title: 'title',
          warehouseId: 3,
        ),
      );
      await source.fetch(_ref(DocumentKind.deliveryOrderDocument, 30242));

      expect(requests[0].$1, '/api/v1/delivery-orders/30242/ticket');
      expect(requests[0].$2, isNot(contains('warehouse')));
      expect(requests[1].$1, '/api/v1/delivery-orders/30242/ticket');
      expect(requests[1].$2, {'warehouse': 3});
      expect(requests[2].$1, '/api/v1/delivery-orders/30242/document');
      expect(requests[2].$2, isNot(contains('warehouse')));
    });

    test('delivery order documents take the server\'s file name', () async {
      final source = _sourceWith(
        (options) async =>
            _pdfResponse(_pdf([1]), filename: 'entrega-00030242.pdf'),
      );

      final document = await source.fetch(
        _ref(DocumentKind.deliveryTicket, 30242),
      );

      expect(document.filename, 'entrega-00030242.pdf');
    });

    test('delivery order documents fall back to their padded names', () async {
      final source = _sourceWith((options) async => _pdfResponse(_pdf([1])));

      expect(
        (await source.fetch(_ref(DocumentKind.deliveryTicket, 12))).filename,
        'entrega-00000012.pdf',
      );
      expect(
        (await source.fetch(
          _ref(DocumentKind.deliveryOrderDocument, 12),
        )).filename,
        'orden-entrega-00000012.pdf',
      );
    });

    test('a delivery ticket that is not a PDF is a ServerError', () async {
      final source = _sourceWith(
        (options) async => ResponseBody.fromBytes(
          Uint8List.fromList(utf8.encode('<html>login</html>')),
          200,
          headers: _pdfHeaders(),
        ),
      );

      await expectLater(
        () => source.fetch(_ref(DocumentKind.deliveryTicket, 42)),
        throwsA(isA<ServerError>()),
      );
    });

    test('itinerary documents use their routes (spec 075)', () async {
      final paths = <String>[];
      final source = _sourceWith((options) async {
        paths.add(options.path);
        return _pdfResponse(_pdf([1]), filename: 'x.pdf');
      });

      await source.fetch(_ref(DocumentKind.itineraryTicket, 58));
      await source.fetch(_ref(DocumentKind.itineraryDeliveryNotes, 58));

      expect(paths, [
        '/api/v1/delivery-itineraries/58/ticket',
        '/api/v1/delivery-itineraries/58/delivery-notes',
      ]);
    });

    test(
      'itinerary documents take the server\'s name, else fall back',
      () async {
        var withHeader = true;
        final source = _sourceWith(
          (options) async => withHeader
              ? _pdfResponse(_pdf([1]), filename: 'itinerario-00000058.pdf')
              : _pdfResponse(_pdf([1])),
        );

        expect(
          (await source.fetch(_ref(DocumentKind.itineraryTicket, 58))).filename,
          'itinerario-00000058.pdf',
        );
        withHeader = false;
        expect(
          (await source.fetch(_ref(DocumentKind.itineraryTicket, 58))).filename,
          'itinerario-58.pdf',
        );
        expect(
          (await source.fetch(
            _ref(DocumentKind.itineraryDeliveryNotes, 58),
          )).filename,
          'notas-entrega-58.pdf',
        );
      },
    );

    test('an itinerary document is gated by Delivery Itineraries read', () {
      for (final kind in [
        DocumentKind.itineraryTicket,
        DocumentKind.itineraryDeliveryNotes,
      ]) {
        expect(kind.gateObject, SystemObject.deliveryItineraries);
        expect(kind.gateRight, AccessRight.read);
      }
    });

    test('an itinerary document that is not a PDF is a ServerError', () async {
      final source = _sourceWith(
        (options) async => ResponseBody.fromBytes(
          Uint8List.fromList(utf8.encode('<html>login</html>')),
          200,
          headers: _pdfHeaders(),
        ),
      );

      for (final kind in [
        DocumentKind.itineraryTicket,
        DocumentKind.itineraryDeliveryNotes,
      ]) {
        await expectLater(
          () => source.fetch(_ref(kind, 58)),
          throwsA(isA<ServerError>()),
        );
      }
    });

    test('a purchase order uses its route, the server\'s name and a padded '
        'fallback, gated by PurchasesOrders read (spec 080)', () async {
      final paths = <String>[];
      var withHeader = true;
      final source = _sourceWith((options) async {
        paths.add(options.path);
        return withHeader
            ? _pdfResponse(_pdf([1]), filename: 'OC-5531.pdf')
            : _pdfResponse(_pdf([1]));
      });

      expect(
        (await source.fetch(_ref(DocumentKind.purchaseOrder, 5531))).filename,
        'OC-5531.pdf',
      );
      withHeader = false;
      expect(
        (await source.fetch(_ref(DocumentKind.purchaseOrder, 5531))).filename,
        'orden-compra-00005531.pdf',
      );
      expect(paths.first, '/api/v1/purchase-orders/5531/document');
      expect(
        DocumentKind.purchaseOrder.gateObject,
        SystemObject.purchasesOrders,
      );
      expect(DocumentKind.purchaseOrder.gateRight, AccessRight.read);
    });

    test('a purchase quotation uses its route, the server\'s name and a '
        'padded fallback, gated by PurchasesOrders read (ui#310)', () async {
      final paths = <String>[];
      var withHeader = true;
      final source = _sourceWith((options) async {
        paths.add(options.path);
        return withHeader
            ? _pdfResponse(_pdf([1]), filename: 'SC-5531.pdf')
            : _pdfResponse(_pdf([1]));
      });

      expect(
        (await source.fetch(
          _ref(DocumentKind.purchaseQuotation, 5531),
        )).filename,
        'SC-5531.pdf',
      );
      withHeader = false;
      expect(
        (await source.fetch(
          _ref(DocumentKind.purchaseQuotation, 5531),
        )).filename,
        'solicitud-cotizacion-00005531.pdf',
      );
      expect(paths.first, '/api/v1/purchase-orders/5531/quotation');
      expect(
        DocumentKind.purchaseQuotation.gateObject,
        SystemObject.purchasesOrders,
      );
      expect(DocumentKind.purchaseQuotation.gateRight, AccessRight.read);
    });

    test('an expense voucher ticket uses its route, the server\'s name and a '
        'padded fallback, gated by ExpenseTicket read (spec 081)', () async {
      final paths = <String>[];
      var withHeader = true;
      final source = _sourceWith((options) async {
        paths.add(options.path);
        return withHeader
            ? _pdfResponse(_pdf([1]), filename: 'TG-10233.pdf')
            : _pdfResponse(_pdf([1]));
      });

      expect(
        (await source.fetch(_ref(DocumentKind.expenseVoucher, 10233))).filename,
        'TG-10233.pdf',
      );
      withHeader = false;
      expect(
        (await source.fetch(_ref(DocumentKind.expenseVoucher, 10233))).filename,
        'ticket-gasto-00010233.pdf',
      );
      expect(paths.first, '/api/v1/expense-vouchers/10233/ticket');
      expect(
        DocumentKind.expenseVoucher.gateObject,
        SystemObject.expenseTicket,
      );
      expect(DocumentKind.expenseVoucher.gateRight, AccessRight.read);
    });

    test('a customer statement is fetched as bytes from its route, with the '
        'server\'s name and a fallback, gated by AccountsReceivable read '
        '(spec 083)', () async {
      final requests = <RequestOptions>[];
      var withHeader = true;
      final bytes = _pdf([200, 201, 202, 0, 255]);
      final source = _sourceWith((options) async {
        requests.add(options);
        return withHeader
            ? _pdfResponse(bytes, filename: 'estado-de-cuenta-7.pdf')
            : _pdfResponse(bytes);
      });

      final named = await source.fetch(_ref(DocumentKind.customerStatement, 7));
      withHeader = false;
      final fallback = await source.fetch(
        _ref(DocumentKind.customerStatement, 7),
      );

      expect(requests.first.path, '/api/v1/accounts-receivable/7/statement');
      expect(requests.first.method, 'GET');
      expect(requests.first.responseType, ResponseType.bytes);
      // Bytes above 0x7F are what a UTF-8 decode would have corrupted.
      expect(named.bytes, orderedEquals(bytes));
      expect(named.filename, 'estado-de-cuenta-7.pdf');
      expect(fallback.filename, 'estado-de-cuenta-7.pdf');
      expect(
        DocumentKind.customerStatement.gateObject,
        SystemObject.accountsReceivable,
      );
      expect(DocumentKind.customerStatement.gateRight, AccessRight.read);
    });

    test('a supplier statement is fetched as bytes from its route, with the '
        'server\'s name and a fallback, gated by AccountsPayable read '
        '(spec 084)', () async {
      final requests = <RequestOptions>[];
      var withHeader = true;
      final bytes = _pdf([200, 201, 202, 0, 255]);
      final source = _sourceWith((options) async {
        requests.add(options);
        return withHeader
            ? _pdfResponse(bytes, filename: 'estado-de-cuenta-318.pdf')
            : _pdfResponse(bytes);
      });

      final named = await source.fetch(
        _ref(DocumentKind.supplierStatement, 318),
      );
      withHeader = false;
      final fallback = await source.fetch(
        _ref(DocumentKind.supplierStatement, 318),
      );

      expect(requests.first.path, '/api/v1/accounts-payable/318/statement');
      expect(requests.first.method, 'GET');
      expect(requests.first.responseType, ResponseType.bytes);
      expect(named.bytes, orderedEquals(bytes));
      expect(named.filename, 'estado-de-cuenta-318.pdf');
      expect(fallback.filename, 'estado-de-cuenta-318.pdf');
      expect(
        DocumentKind.supplierStatement.gateObject,
        SystemObject.accountsPayable,
      );
      expect(DocumentKind.supplierStatement.gateRight, AccessRight.read);
    });

    test('a supplier statement that is not a PDF is a ServerError, never '
        'shown', () async {
      final source = _sourceWith(
        (options) async => _pdfResponse(
          Uint8List.fromList(utf8.encode('<html>proxy login</html>')),
        ),
      );

      await expectLater(
        source.fetch(_ref(DocumentKind.supplierStatement, 318)),
        throwsA(isA<ServerError>()),
      );
    });

    test(
      'a statement that is not a PDF is a ServerError, never shown',
      () async {
        final source = _sourceWith(
          (options) async => _pdfResponse(
            Uint8List.fromList(utf8.encode('<html>proxy login</html>')),
          ),
        );

        await expectLater(
          source.fetch(_ref(DocumentKind.customerStatement, 7)),
          throwsA(isA<ServerError>()),
        );
      },
    );

    test(
      'a statement the server refuses keeps its code (403 facility)',
      () async {
        final source = _sourceWith(
          (options) async => ResponseBody.fromString(
            jsonEncode({
              'type': 'about:blank',
              'title': 'Forbidden',
              'status': 403,
              'code': 'facility.other_facility',
              'params': {'resource': 'receivable'},
            }),
            403,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          ),
        );

        await expectLater(
          source.fetch(_ref(DocumentKind.customerStatement, 7)),
          throwsA(
            isA<AppError>().having(
              (e) => e.problem?.code?.name,
              'code',
              'facilityPeriodOtherFacility',
            ),
          ),
        );
      },
    );

    test('a fiscal document PDF uses its route, the server\'s name and a '
        'padded-free fallback (spec 066)', () async {
      final paths = <String>[];
      final names = <String?>[];
      var withHeader = true;
      final source = _sourceWith((options) async {
        paths.add(options.path);
        return withHeader
            ? _pdfResponse(_pdf([1]), filename: 'GR-004776.pdf')
            : _pdfResponse(_pdf([1]));
      });

      names.add(
        (await source.fetch(_ref(DocumentKind.fiscalDocument, 7))).filename,
      );
      withHeader = false;
      names.add(
        (await source.fetch(_ref(DocumentKind.fiscalDocument, 7))).filename,
      );

      expect(paths, everyElement('/api/v1/fiscal-documents/7/pdf'));
      expect(names, ['GR-004776.pdf', 'factura-7.pdf']);
    });

    test('a fiscal document body that is not a PDF is a ServerError', () async {
      final source = _sourceWith(
        (options) async => ResponseBody.fromBytes(
          Uint8List.fromList(utf8.encode('<html>login</html>')),
          200,
          headers: _pdfHeaders(),
        ),
      );

      await expectLater(
        () => source.fetch(_ref(DocumentKind.fiscalDocument, 7)),
        throwsA(isA<ServerError>()),
      );
    });

    test('a 409 for an unstamped or old-version document keeps its code, so '
        'the preview can localize it (spec 066)', () async {
      for (final code in [
        'fiscal_document.not_stamped',
        'fiscal_document.version_not_printable',
        'fiscal_document.not_issued',
      ]) {
        final source = _sourceWith(
          (options) async => ResponseBody.fromBytes(
            Uint8List.fromList(
              utf8.encode(
                jsonEncode({
                  'detail': 'x',
                  'code': code,
                  'params': {'version': '3.3'},
                }),
              ),
            ),
            409,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          ),
        );

        await expectLater(
          () => source.fetch(_ref(DocumentKind.fiscalDocument, 7)),
          throwsA(
            isA<ServerError>()
                .having((e) => e.statusCode, 'statusCode', 409)
                .having((e) => e.problem?.codeName, 'code', code),
          ),
        );
      }
    });

    test('takes the file name from Content-Disposition', () async {
      final source = _sourceWith(
        (options) async =>
            _pdfResponse(_pdf([1]), filename: 'pedido-00001234.pdf'),
      );

      final document = await source.fetch(_ref(DocumentKind.salesOrder, 1234));

      expect(document.filename, 'pedido-00001234.pdf');
    });

    test(
      'falls back to the kind\'s padded name when the header is missing',
      () async {
        final source = _sourceWith((options) async => _pdfResponse(_pdf([1])));

        expect(
          (await source.fetch(_ref(DocumentKind.saleTicket, 42))).filename,
          'ticket-00000042.pdf',
        );
        expect(
          (await source.fetch(_ref(DocumentKind.salesOrder, 42))).filename,
          'pedido-00000042.pdf',
        );
        expect(
          (await source.fetch(_ref(DocumentKind.cashCut, 7))).filename,
          'corte-000007.pdf',
        );
        expect(
          (await source.fetch(_ref(DocumentKind.salesQuote, 123))).filename,
          'cotizacion-00000123.pdf',
        );
      },
    );

    test('takes a quote\'s file name from Content-Disposition', () async {
      final source = _sourceWith(
        (options) async =>
            _pdfResponse(_pdf([1]), filename: 'cotizacion-00000123.pdf'),
      );

      final document = await source.fetch(_ref(DocumentKind.salesQuote, 123));

      expect(document.filename, 'cotizacion-00000123.pdf');
    });

    test('falls back when the header carries no file name', () async {
      final source = _sourceWith(
        (options) async => _pdfResponse(_pdf([1]), disposition: 'inline'),
      );

      final document = await source.fetch(_ref(DocumentKind.cashCut, 7));

      expect(document.filename, 'corte-000007.pdf');
    });

    test('falls back to the payment ticket name when none is sent', () async {
      final source = _sourceWith(
        (options) async => _pdfResponse(_pdf([1]), disposition: 'inline'),
      );

      final document = await source.fetch(
        _ref(DocumentKind.customerPaymentTicket, 18342),
      );

      expect(document.filename, 'pago-00018342.pdf');
    });

    test('a refund receipt falls back to its padded name', () async {
      final source = _sourceWith((options) async => _pdfResponse(_pdf([1])));

      final document = await source.fetch(
        _ref(DocumentKind.customerRefundReceipt, 9601),
      );

      expect(document.filename, 'devolucion-00009601.pdf');
    });

    test('never lets a server-supplied name carry a path', () async {
      final source = _sourceWith(
        (options) async => _pdfResponse(
          _pdf([1]),
          disposition: 'inline; filename="../../etc/passwd"',
        ),
      );

      final document = await source.fetch(_ref(DocumentKind.saleTicket, 42));

      expect(document.filename, 'passwd');
    });
  });

  group('DocumentSourceImpl.fetch — a 200 that is not a PDF (FR-020)', () {
    test('a body that does not start with %PDF- is a ServerError', () async {
      final source = _sourceWith(
        (options) async => ResponseBody.fromBytes(
          Uint8List.fromList(utf8.encode('<html>login</html>')),
          200,
          headers: _pdfHeaders(),
        ),
      );

      await expectLater(
        () => source.fetch(_ref(DocumentKind.saleTicket, 42)),
        throwsA(isA<ServerError>()),
      );
    });

    test('a quote body that is not a PDF is a ServerError', () async {
      final source = _sourceWith(
        (options) async => ResponseBody.fromBytes(
          Uint8List.fromList(utf8.encode('<html>login</html>')),
          200,
          headers: _pdfHeaders(),
        ),
      );

      await expectLater(
        () => source.fetch(_ref(DocumentKind.salesQuote, 42)),
        throwsA(isA<ServerError>()),
      );
    });

    test('an empty body is a ServerError', () async {
      final source = _sourceWith(
        (options) async =>
            ResponseBody.fromBytes(Uint8List(0), 200, headers: _pdfHeaders()),
      );

      await expectLater(
        () => source.fetch(_ref(DocumentKind.saleTicket, 42)),
        throwsA(isA<ServerError>()),
      );
    });
  });

  group('DocumentSourceImpl.fetch — refusals keep the server\'s reason '
      '(FR-030, SC-005)', () {
    test('404 for a missing sales order', () async {
      final source = _sourceWith(
        (options) async => _jsonError(404, 'Sales order not found'),
      );

      await expectLater(
        () => source.fetch(_ref(DocumentKind.salesOrder, 9)),
        throwsA(
          isA<NotFoundError>().having(
            (e) => e.message,
            'message',
            'Sales order not found',
          ),
        ),
      );
    });

    test('404 for a missing cash session', () async {
      final source = _sourceWith(
        (options) async => _jsonError(404, 'Cash session not found'),
      );

      await expectLater(
        () => source.fetch(_ref(DocumentKind.cashCut, 9)),
        throwsA(
          isA<NotFoundError>().having(
            (e) => e.message,
            'message',
            'Cash session not found',
          ),
        ),
      );
    });

    test('409 for the cut of a session that is still open', () async {
      final source = _sourceWith(
        (options) async => _jsonError(409, 'Cash session is not closed'),
      );

      await expectLater(
        () => source.fetch(_ref(DocumentKind.cashCut, 7)),
        throwsA(
          isA<ServerError>()
              .having((e) => e.statusCode, 'statusCode', 409)
              .having(
                (e) => e.message,
                'message',
                'Cash session is not closed',
              ),
        ),
      );
    });

    test('404 for another facility\'s payment ticket', () async {
      final source = _sourceWith(
        (options) async => _jsonError(404, 'Payment not found'),
      );

      await expectLater(
        () => source.fetch(_ref(DocumentKind.customerPaymentTicket, 18342)),
        throwsA(
          isA<NotFoundError>().having(
            (e) => e.message,
            'message',
            'Payment not found',
          ),
        ),
      );
    });

    test('409 for a payment type that has no ticket names the type', () async {
      const detail =
          'A IMMEDIATE payment has no ticket; only CREDIT_PAYMENT and '
          'PAYMENT_IN_ADVANCE do';
      final source = _sourceWith((options) async => _jsonError(409, detail));

      await expectLater(
        () => source.fetch(_ref(DocumentKind.customerPaymentTicket, 18342)),
        throwsA(
          isA<ServerError>()
              .having((e) => e.statusCode, 'statusCode', 409)
              .having((e) => e.message, 'message', detail),
        ),
      );
    });

    test('a payment ticket body that is not a PDF is a ServerError', () async {
      final source = _sourceWith(
        (options) async => _pdfResponse(Uint8List.fromList([0x3C, 0x68])),
      );

      await expectLater(
        () => source.fetch(_ref(DocumentKind.customerPaymentTicket, 18342)),
        throwsA(isA<ServerError>()),
      );
    });

    test('a refund receipt body that is not a PDF is a ServerError', () async {
      final source = _sourceWith(
        (options) async => _pdfResponse(Uint8List.fromList([0x3C, 0x68])),
      );

      await expectLater(
        () => source.fetch(_ref(DocumentKind.customerRefundReceipt, 9601)),
        throwsA(isA<ServerError>()),
      );
    });

    test('403 for a user without the privilege', () async {
      final source = _sourceWith(
        (options) async => _jsonError(403, 'Insufficient privileges'),
      );

      await expectLater(
        () => source.fetch(_ref(DocumentKind.saleTicket, 42)),
        throwsA(
          isA<ServerError>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having((e) => e.message, 'message', 'Insufficient privileges'),
        ),
      );
    });

    test('a connection failure is a NetworkError', () async {
      final source = _sourceWith((options) async {
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'no route to host',
        );
      });

      await expectLater(
        () => source.fetch(_ref(DocumentKind.saleTicket, 42)),
        throwsA(isA<NetworkError>()),
      );
    });
  });
}

DocumentRef _ref(DocumentKind kind, int id) =>
    DocumentRef(kind: kind, recordId: id, title: 'title');

/// A minimal body that starts as a PDF does, with [tail] after the header.
Uint8List _pdf(List<int> tail) =>
    Uint8List.fromList([...utf8.encode('%PDF-1.7\n'), ...tail]);

Map<String, List<String>> _pdfHeaders({String? disposition}) => {
  Headers.contentTypeHeader: ['application/pdf'],
  if (disposition != null) 'content-disposition': [disposition],
};

ResponseBody _pdfResponse(
  Uint8List bytes, {
  String? filename,
  String? disposition,
}) => ResponseBody.fromBytes(
  bytes,
  200,
  headers: _pdfHeaders(
    disposition:
        disposition ??
        (filename == null ? null : 'inline; filename="$filename"'),
  ),
);

ResponseBody _jsonError(int status, String detail) => ResponseBody.fromBytes(
  Uint8List.fromList(utf8.encode(jsonEncode({'detail': detail}))),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

DocumentSourceImpl _sourceWith(
  Future<ResponseBody> Function(RequestOptions options) handler,
) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = _FakeHttpClientAdapter(handler)
    ..interceptors.add(AuthInterceptor(_NoTokenStorage()));
  return DocumentSourceImpl(dio);
}

class _NoTokenStorage extends TokenStorage {
  @override
  Future<String?> read() async => null;
}

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _handler(options);

  @override
  void close({bool force = false}) {}
}
