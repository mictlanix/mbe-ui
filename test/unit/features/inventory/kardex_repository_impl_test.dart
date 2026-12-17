import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/inventory/data/kardex_repository_impl.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';

import 'kardex_fixtures.dart';

const _jsonHeaders = {
  Headers.contentTypeHeader: [Headers.jsonContentType],
};

final _selection = KardexSelection(
  productId: 7,
  warehouseId: 3,
  from: DateTime(2026, 10, 19),
  to: DateTime(2026, 11, 17),
);

void main() {
  group('page', () {
    test('sends the product, the warehouse, the dates and the page', () async {
      final requests = <RequestOptions>[];
      final repository = _repositoryWith((options) async {
        requests.add(options);
        return _ok(kardexResponseJson());
      });

      await repository.page(_selection.copyWith(pageIndex: 1));

      expect(requests.single.method, 'GET');
      expect(requests.single.path, '/api/v1/analytics/kardex');
      expect(requests.single.queryParameters.map((k, v) => MapEntry(k, '$v')), {
        'product': '7',
        'warehouse': '3',
        'start': '2026-10-19',
        'end': '2026-11-17',
        'skip': '50',
        'limit': '50',
      });
    });

    test('maps the header, the quantities and the row count', () async {
      final repository = _repositoryWith(
        (_) async => _ok(kardexResponseJson(total: 439)),
      );

      final page = await repository.page(_selection);

      expect(page.warehouseName, 'Almacén 3');
      expect(page.opening, '10.0000');
      expect(page.closing, '15.0000');
      expect(page.total, 439);
      expect(page.pageIndex, 0);
      expect(page.unitCost, '9.20');
    });

    test('a row keeps its type, its document, a signed quantity and its '
        'running value as strings', () async {
      final repository = _repositoryWith(
        (_) async => _ok(
          kardexResponseJson(
            rows: [
              kardexRowJson(),
              kardexRowJson(
                movementType: 1,
                documentId: null,
                reference: 0,
                quantity: '-3.0000',
                balance: '-2.0000',
                value: null,
              ),
            ],
          ),
        ),
      );

      final rows = (await repository.page(_selection)).rows;

      expect(rows[0].date, DateTime(2026, 11, 10, 9, 30));
      expect(rows[0].movementType, 4);
      expect(rows[0].documentId, 57);
      expect(rows[0].reference, 57);
      expect(rows[0].quantity, '5.0000');
      expect(rows[0].balance, '15.0000');
      expect(rows[0].balanceValue, '138.00');
      expect(rows[1].movementType, 1);
      expect(rows[1].documentId, isNull);
      expect(rows[1].quantity, '-3.0000');
      expect(rows[1].balance, '-2.0000');
      // Uncosted: null, not zero.
      expect(rows[1].balanceValue, isNull);
    });

    test('an uncosted product has a null unit cost', () async {
      final repository = _repositoryWith(
        (_) async => _ok(kardexResponseJson(unitCost: null)),
      );
      expect((await repository.page(_selection)).unitCost, isNull);
    });

    test(
      'without the cost privilege no value is sent and none is mapped',
      () async {
        final repository = _repositoryWith(
          (_) async => _ok(kardexResponseJson(withCost: false)),
        );
        final page = await repository.page(_selection);
        expect(page.unitCost, isNull);
        expect(page.rows.single.balanceValue, isNull);
      },
    );

    test(
      'before_history becomes a coded AppError that keeps earliest',
      () async {
        final repository = _repositoryWith(
          (_) async => _problem(422, 'analytics.before_history', {
            'history': 'stock',
            'requested': '2025-01-01',
            'earliest': '2025-02-07',
          }),
        );

        await expectLater(
          repository.page(_selection),
          throwsA(
            isA<AppError>()
                .having(
                  (e) => e.problem?.code,
                  'code',
                  api.ErrorCode.analyticsPeriodBeforeHistory,
                )
                .having(
                  (e) => e.problem?.params['earliest'],
                  'earliest',
                  '2025-02-07',
                ),
          ),
        );
      },
    );

    test('another branch\'s warehouse is a coded 403', () async {
      final repository = _repositoryWith(
        (_) async =>
            _problem(403, 'facility.other_facility', {'resource': 'warehouse'}),
      );
      await expectLater(
        repository.page(_selection),
        throwsA(
          isA<AppError>().having(
            (e) => e.problem?.code,
            'code',
            api.ErrorCode.facilityPeriodOtherFacility,
          ),
        ),
      );
    });
  });

  group('totals', () {
    test('asks the movements detail for one row over the same range', () async {
      final requests = <RequestOptions>[];
      final repository = _repositoryWith((options) async {
        requests.add(options);
        return _ok(movementsDetailJson());
      });

      await repository.totals(_selection.copyWith(pageIndex: 3));

      final r = requests.single;
      expect(r.method, 'POST');
      expect(r.path, '/api/v1/analytics/detail');
      final body = r.data as Map<String, Object?>;
      expect(body['kind'], 'movements');
      expect(body['start'], '2026-10-19');
      expect(body['end'], '2026-11-17');
      expect(body['skip'], 0);
      expect(body['limit'], 1);
      expect(body['filters'], [
        {
          'dimension': 'product',
          'values': ['7'],
        },
        {
          'dimension': 'warehouse',
          'values': ['3'],
        },
      ]);
    });

    test('maps the sums in and out as strings', () async {
      final repository = _repositoryWith(
        (_) async => _ok(
          movementsDetailJson(unitsIn: '124929.0000', unitsOut: '125000.0000'),
        ),
      );
      final totals = await repository.totals(_selection);
      expect(totals.unitsIn, '124929.0000');
      expect(totals.unitsOut, '125000.0000');
    });

    test('a sum the server leaves out stays null', () async {
      final repository = _repositoryWith(
        (_) async => _ok({
          'as_of': '2026-12-17T10:00:00Z',
          'items': <Object>[],
          'total': 0,
          'sums': <String, String>{},
        }),
      );
      final totals = await repository.totals(_selection);
      expect(totals.unitsIn, isNull);
      expect(totals.unitsOut, isNull);
    });
  });
}

ResponseBody _problem(int status, String code, Map<String, Object?> params) =>
    ResponseBody.fromString(
      jsonEncode({
        'type': 'about:blank',
        'title': 'x',
        'status': status,
        'code': code,
        'params': params,
      }),
      status,
      headers: _jsonHeaders,
    );

ResponseBody _ok(Object body) =>
    ResponseBody.fromString(jsonEncode(body), 200, headers: _jsonHeaders);

KardexRepositoryImpl _repositoryWith(
  Future<ResponseBody> Function(RequestOptions options) handler,
) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = _FakeHttpClientAdapter(handler);
  return KardexRepositoryImpl(dio);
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
