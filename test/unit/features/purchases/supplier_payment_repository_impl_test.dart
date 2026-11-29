import 'dart:convert';
import 'dart:typed_data';

import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';

const _jsonHeaders = {
  Headers.contentTypeHeader: [Headers.jsonContentType],
};

Map<String, Object?> _summaryJson({
  int id = 501,
  int? facility = 2,
  int? serial = 17,
  String status = 'completed',
  int? cashSession,
  String? reference = 'SPEI-889',
}) => {
  'supplier_payment_id': id,
  'facility': facility,
  'serial': serial,
  'status': status,
  'supplier': 12,
  'supplier_name': 'Ferretera del Norte',
  'amount': '1000.00',
  'method': 3,
  'date': '2026-11-20T10:30:00',
  'reference': reference,
  'comment': '',
  'cash_session': cashSession,
  'creator': 5,
  'applied': '400.00',
  'credit': '600.00',
};

Map<String, Object?> _paymentJson({Object? applications}) => {
  ..._summaryJson(),
  'applications': applications,
};

Map<String, Object?> _applicationJson({bool cancelled = false}) => {
  'purchase_order_payment_id': 9001,
  'purchase_order': 11080,
  'amount': '400.00',
  'applier': 5,
  'date': '2026-11-21T09:00:00',
  'cancelled': cancelled,
};

ResponseBody _ok(Object? body, [int code = 200]) =>
    ResponseBody.fromString(jsonEncode(body), code, headers: _jsonHeaders);

Object? _decoded(Object? data) => data is String ? jsonDecode(data) : data;

void main() {
  test('list sends every filter, the paging and the dates as dates, and maps '
      'the page', () async {
    final requests = <RequestOptions>[];
    final repository = _repositoryWith((options) async {
      requests.add(options);
      return _ok({
        'items': [
          _summaryJson(),
          _summaryJson(id: 12, facility: null, serial: null),
          _summaryJson(id: 502, status: 'cancelled'),
        ],
        'total': 41,
      });
    });

    final page = await repository.list(
      supplierId: 12,
      facilityId: 2,
      method: 3,
      status: SupplierPaymentStatus.cancelled,
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 30),
      skip: 40,
      limit: 20,
    );

    expect(requests.single.queryParameters, {
      'supplier': 12,
      'facility': 2,
      'method': 3,
      'status': 'cancelled',
      'from': '2026-11-01',
      'to': '2026-11-30',
      'skip': 40,
      'limit': 20,
    });
    expect(page.total, 41);
    expect(page.pageIndex, 2);
    expect(page.items.first.amount, Decimal.parse('1000.00'));
    expect(page.items.first.credit, Decimal.parse('600.00'));
    expect(page.items.first.supplierName, 'Ferretera del Norte');
    expect(page.items.first.date, DateTime(2026, 11, 20, 10, 30));
    expect(page.items[1].isLegacy, isTrue);
    expect(page.items[2].status, SupplierPaymentStatus.cancelled);
    expect(page.items.first.comment, isNull, reason: 'a blank note is none');
  });

  test('list sends no filter by default', () async {
    final requests = <RequestOptions>[];
    final repository = _repositoryWith((options) async {
      requests.add(options);
      return _ok({'items': <Object?>[], 'total': 0});
    });

    await repository.list(skip: 0, limit: 20);

    expect(requests.single.queryParameters, {'skip': 0, 'limit': 20});
  });

  test('get maps the payment, its applications and the cash session', () async {
    final repository = _repositoryWith((options) async {
      expect(options.method, 'GET');
      expect(options.path, endsWith('/supplier-payments/501'));
      return _ok({
        ..._paymentJson(
          applications: [_applicationJson(), _applicationJson(cancelled: true)],
        ),
        'cash_session': 77,
      });
    });

    final payment = await repository.get(501);

    expect(payment.id, 501);
    expect(payment.head.isCash, isTrue);
    expect(payment.head.cashSessionId, 77);
    expect(payment.applications, hasLength(2));
    expect(payment.applications.first.orderId, 11080);
    expect(payment.applications.first.amount, Decimal.parse('400.00'));
    expect(payment.applications.last.reversed, isTrue);
    expect(payment.liveApplications, hasLength(1));
  });

  test('get maps a payment with no applications to an empty list', () async {
    final repository = _repositoryWith(
      (options) async => _ok(_paymentJson(applications: null)),
    );

    expect((await repository.get(501)).applications, isEmpty);
  });

  test('create sends the amount as a string, the method as its wire number '
      'and the applications in order', () async {
    late RequestOptions request;
    final repository = _repositoryWith((options) async {
      request = options;
      return _ok(_paymentJson(applications: [_applicationJson()]), 201);
    });

    await repository.create(
      supplierId: 12,
      amount: Decimal.parse('1000.50'),
      method: 28,
      date: DateTime(2026, 11, 20, 10, 30),
      reference: ' SPEI-889 ',
      comment: '',
      applications: [
        (orderId: 11080, amount: Decimal.parse('400')),
        (orderId: 11081, amount: Decimal.parse('250.25')),
      ],
    );

    expect(request.method, 'POST');
    expect(request.path, endsWith('/supplier-payments'));
    final body = _decoded(request.data)! as Map<String, Object?>;
    expect(body['supplier'], 12);
    expect(body['amount'], '1000.5');
    expect(body['method'], 28);
    expect(body['reference'], 'SPEI-889');
    expect(body.containsKey('comment'), isFalse, reason: 'blank goes unset');
    expect(body.containsKey('facility'), isFalse);
    expect(body['applications'], [
      {'purchase_order': 11080, 'amount': '400'},
      {'purchase_order': 11081, 'amount': '250.25'},
    ]);
  });

  test('create omits the date and the facility when none is given, as for '
      'cash', () async {
    late RequestOptions request;
    final repository = _repositoryWith((options) async {
      request = options;
      return _ok(_paymentJson(applications: null), 201);
    });

    await repository.create(
      supplierId: 12,
      amount: Decimal.parse('50'),
      method: 1,
    );

    final body = _decoded(request.data)! as Map<String, Object?>;
    expect(body.containsKey('date'), isFalse);
    expect(body.containsKey('facility'), isFalse);
    // The generated serializer may send an empty list; the server treats it
    // as no applications.
    expect((body['applications'] as List?) ?? const [], isEmpty);
  });

  test('create sends the facility an administrator named', () async {
    late RequestOptions request;
    final repository = _repositoryWith((options) async {
      request = options;
      return _ok(_paymentJson(applications: null), 201);
    });

    await repository.create(
      supplierId: 12,
      amount: Decimal.parse('50'),
      method: 3,
      facilityId: 4,
    );

    expect((_decoded(request.data)! as Map<String, Object?>)['facility'], 4);
  });

  test('apply posts the applications to the payment', () async {
    late RequestOptions request;
    final repository = _repositoryWith((options) async {
      request = options;
      return _ok(_paymentJson(applications: [_applicationJson()]));
    });

    await repository.apply(501, [
      (orderId: 11080, amount: Decimal.parse('400')),
    ]);

    expect(request.method, 'POST');
    expect(request.path, endsWith('/supplier-payments/501/applications'));
    expect(_decoded(request.data), {
      'applications': [
        {'purchase_order': 11080, 'amount': '400'},
      ],
    });
  });

  test('reverse posts the trimmed reason to the application', () async {
    late RequestOptions request;
    final repository = _repositoryWith((options) async {
      request = options;
      return _ok(
        _paymentJson(applications: [_applicationJson(cancelled: true)]),
      );
    });

    final payment = await repository.reverse(
      501,
      9001,
      reason: '  Orden equivocada ',
    );

    expect(
      request.path,
      endsWith('/supplier-payments/501/applications/9001/reverse'),
    );
    expect(_decoded(request.data), {'reason': 'Orden equivocada'});
    expect(payment.applications.single.reversed, isTrue);
  });

  test('cancel posts the trimmed reason', () async {
    late RequestOptions request;
    final repository = _repositoryWith((options) async {
      request = options;
      return _ok({..._paymentJson(applications: null), 'status': 'cancelled'});
    });

    final payment = await repository.cancel(501, reason: ' Duplicado ');

    expect(request.path, endsWith('/supplier-payments/501/cancel'));
    expect(_decoded(request.data), {'reason': 'Duplicado'});
    expect(payment.head.status, SupplierPaymentStatus.cancelled);
  });

  test('supplierBalance maps the figures, the orders and the payments, and a '
      'null cutoff', () async {
    final repository = _repositoryWith((options) async {
      expect(options.path, endsWith('/supplier-payments/suppliers/12/balance'));
      return _ok({
        'supplier': 12,
        'supplier_name': 'Ferretera del Norte',
        'cutoff': null,
        'owed': '1740.00',
        'credit': '600.00',
        'net': '1140.00',
        'orders': [
          {
            'purchase_order_id': 11080,
            'confirmed': '2026-11-03T08:00:00',
            'total': '1160.00',
            'applied': '0.00',
            'balance': '1160.00',
          },
        ],
        'payments': [
          {
            'supplier_payment_id': 501,
            'facility': 2,
            'serial': 17,
            'date': '2026-11-20T10:30:00',
            'amount': '1000.00',
            'credit': '600.00',
          },
        ],
      });
    });

    final balance = await repository.supplierBalance(12);

    expect(balance.cutoff, isNull);
    expect(balance.owed, Decimal.parse('1740.00'));
    expect(balance.net, Decimal.parse('1140.00'));
    expect(balance.orders.single.orderId, 11080);
    expect(balance.orders.single.balance, Decimal.parse('1160.00'));
    expect(balance.payments.single.paymentId, 501);
    expect(balance.payments.single.credit, Decimal.parse('600.00'));
  });

  test(
    'orderPayments maps a counting order and one that does not count',
    () async {
      final repository = _repositoryWith((options) async {
        expect(options.path, endsWith('/purchase-orders/11080/payments'));
        return _ok({
          'purchase_order_id': 11080,
          'supplier': 12,
          'status': 'completed',
          'counts': true,
          'total': '1160.00',
          'applied': '400.00',
          'balance': '760.00',
          'applications': [
            {..._applicationJson(), 'supplier_payment': 501, 'serial': 17},
          ],
        });
      });

      final order = await repository.orderPayments(11080);

      expect(order.counts, isTrue);
      expect(order.balance, Decimal.parse('760.00'));
      expect(order.applications.single.paymentId, 501);
      expect(order.applications.single.paymentSerial, 17);

      final notCounting = _repositoryWith(
        (options) async => _ok({
          'purchase_order_id': 11080,
          'supplier': 12,
          'status': 'completed',
          'counts': false,
          'total': '1160.00',
          'applied': '0.00',
          'balance': null,
          'applications': null,
        }),
      );
      final other = await notCounting.orderPayments(11080);
      expect(other.counts, isFalse);
      expect(other.balance, isNull);
      expect(other.applications, isEmpty);
    },
  );

  test('a server refusal becomes an AppError carrying its code', () async {
    final repository = _repositoryWith(
      (options) async => _ok({
        'type': 'about:blank',
        'title': 'Conflict',
        'status': 409,
        'code': 'supplier_payment.already_cancelled',
      }, 409),
    );

    await expectLater(
      repository.cancel(501, reason: 'x'),
      throwsA(
        isA<AppError>().having(
          (e) => e.problem?.code,
          'code',
          api.ErrorCode.supplierPaymentPeriodAlreadyCancelled,
        ),
      ),
    );
  });

  test('an unparseable decimal is a mapping error', () async {
    final repository = _repositoryWith(
      (options) async =>
          _ok({..._paymentJson(applications: null), 'amount': 'abc'}),
    );

    await expectLater(repository.get(501), throwsA(isA<AppError>()));
  });
}

SupplierPaymentRepositoryImpl _repositoryWith(
  Future<ResponseBody> Function(RequestOptions options) handler,
) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = _FakeHttpClientAdapter(handler);
  return SupplierPaymentRepositoryImpl(dio);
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
