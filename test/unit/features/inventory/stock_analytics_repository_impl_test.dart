import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/inventory/data/stock_analytics_repository_impl.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';

import 'stock_fixtures.dart';

const _jsonHeaders = {
  Headers.contentTypeHeader: [Headers.jsonContentType],
};

final _today = DateTime(2026, 12, 17);

void main() {
  group('list', () {
    test('posts kind stock for one day with the warehouse, the flag, the '
        'sort and the page', () async {
      final requests = <RequestOptions>[];
      final repository = _repositoryWith((options) async {
        requests.add(options);
        return _ok(stockDetailJson());
      });

      await repository.list(
        const StockAnalyticsQuery(
          warehouseId: 7,
          productId: 18829,
          view: StockView.reorder,
          sort: StockSort.onHandDesc,
          pageIndex: 2,
        ),
        _today,
      );

      final r = requests.single;
      expect(r.method, 'POST');
      expect(r.path, '/api/v1/analytics/detail');
      final body = r.data as Map<String, Object?>;
      expect(body['kind'], 'stock');
      expect(body['start'], '2026-12-17');
      expect(body['end'], '2026-12-17');
      expect(body['flag'], 'below_reorder');
      expect(body['sort'], '-amount');
      expect(body['skip'], 100);
      expect(body['limit'], 50);
      expect(body['filters'], [
        {
          'dimension': 'warehouse',
          'values': ['7'],
        },
        {
          'dimension': 'product',
          'values': ['18829'],
        },
      ]);
    });

    test(
      'maps the page: total, sums and the items\' figures as strings',
      () async {
        final repository = _repositoryWith((_) async => _ok(stockDetailJson()));

        final page = await repository.list(const StockAnalyticsQuery(), _today);

        expect(page.total, 6963);
        expect(page.pageIndex, 0);
        expect(page.page.pageSize, 50);
        expect(page.sums, {
          'quantity': '159110.4251',
          'suggested': '1044.1604',
          'value': '6159998.60',
        });
        expect(page.sumValue, '6159998.60');
        final item = page.items.first;
        expect(item.productId, 7);
        expect(item.productCode, 'A-100');
        expect(item.warehouseId, 3);
        expect(item.facilityId, 2);
        expect(item.onHand, '10.0000');
        expect(item.reserved, '2.0000');
        expect(item.available, '8.0000');
        expect(item.inTransit, '0.0000');
        expect(item.velocity, '1.5000');
        expect(item.cover, '6.0000');
        expect(item.reorderPoint, '5.0000');
        expect(item.suggested, '0.0000');
        expect(item.lastMovement, DateTime(2026, 12, 10, 9, 30));
        expect(item.value, '92.00');
        expect(item.unitCost, '9.20');
      },
    );

    test(
      'an uncosted item has a null value, which is not an absent one',
      () async {
        final repository = _repositoryWith((_) async => _ok(stockDetailJson()));

        final page = await repository.list(const StockAnalyticsQuery(), _today);

        final uncosted = page.items[1];
        expect(uncosted.costVisible, isTrue);
        expect(uncosted.value, isNull);
        expect(uncosted.unitCost, isNull);
      },
    );

    test('without the cost privilege the cost keys are absent', () async {
      final repository = _repositoryWith(
        (_) async => _ok(stockDetailJson(withCost: false)),
      );

      final page = await repository.list(const StockAnalyticsQuery(), _today);

      expect(page.sumValue, isNull);
      expect(page.sums.containsKey('value'), isFalse);
      for (final item in page.items) {
        expect(item.costVisible, isFalse);
        expect(item.value, isNull);
        expect(item.unitCost, isNull);
      }
    });

    test('a past day has null reserved, available and last movement', () async {
      final repository = _repositoryWith((_) async => _ok(stockDetailJson()));

      final page = await repository.list(const StockAnalyticsQuery(), _today);

      final past = page.items.last;
      expect(past.reserved, isNull);
      expect(past.available, isNull);
      expect(past.lastMovement, isNull);
    });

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
          repository.list(
            StockAnalyticsQuery(asOf: DateTime(2025, 1, 1)),
            _today,
          ),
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
  });

  group('count', () {
    test('asks one row with the view\'s flag, whatever the page', () async {
      final requests = <RequestOptions>[];
      final repository = _repositoryWith((options) async {
        requests.add(options);
        return _ok(stockDetailJson(total: 79));
      });

      final n = await repository.count(
        const StockAnalyticsQuery(warehouseId: 7, pageIndex: 3),
        StockView.reorder,
        _today,
      );

      expect(n, 79);
      final body = requests.single.data as Map<String, Object?>;
      expect(body['flag'], 'below_reorder');
      expect(body['limit'], 1);
      expect(body['skip'], 0);
    });

    test('the Todo count sends no flag', () async {
      final requests = <RequestOptions>[];
      final repository = _repositoryWith((options) async {
        requests.add(options);
        return _ok(stockDetailJson());
      });

      await repository.count(
        const StockAnalyticsQuery(),
        StockView.all,
        _today,
      );

      expect((requests.single.data as Map).containsKey('flag'), isFalse);
    });
  });

  group('kpis', () {
    final stock = stockKpiResponseJson({
      'stock_value': '6159998.60',
      'stock_cost_coverage': '0.9589',
      'on_hand': '159110.4251',
      'suggested_quantity': '1044.1604',
    });
    final turnover = stockKpiResponseJson({'turnover': '2.1332'});

    test('all warehouses is one request with the five measures', () async {
      final requests = <RequestOptions>[];
      final repository = _repositoryWith((options) async {
        requests.add(options);
        return _ok(
          stockKpiResponseJson({
            'stock_value': '6159998.60',
            'stock_cost_coverage': '0.9589',
            'on_hand': '159110.4251',
            'suggested_quantity': '1044.1604',
            'turnover': '2.1332',
          }),
        );
      });

      final kpis = await repository.kpis(
        const StockAnalyticsQuery(allWarehouses: true),
        _today,
        facilityForTurnover: null,
      );

      expect(requests, hasLength(1));
      expect(requests.single.path, '/api/v1/analytics/query');
      final body = requests.single.data as Map<String, Object?>;
      expect(body['measures'], [
        'stock_value',
        'stock_cost_coverage',
        'on_hand',
        'suggested_quantity',
        'turnover',
      ]);
      expect(body['start'], '2025-12-17');
      expect(body['end'], '2026-12-17');
      expect(body.containsKey('facility'), isFalse);
      expect((body['filters'] as List), isEmpty);
      expect(kpis.stockValue, '6159998.60');
      expect(kpis.costCoverage, '0.9589');
      expect(kpis.onHand, '159110.4251');
      expect(kpis.suggestedQuantity, '1044.1604');
      expect(kpis.turnover, '2.1332');
    });

    test('one warehouse is two requests: stock by warehouse, turnover by '
        'branch', () async {
      final requests = <RequestOptions>[];
      final repository = _repositoryWith((options) async {
        requests.add(options);
        final measures = (options.data as Map)['measures'] as List;
        return _ok(measures.contains('turnover') ? turnover : stock);
      });

      final kpis = await repository.kpis(
        const StockAnalyticsQuery(warehouseId: 7),
        _today,
        facilityForTurnover: 8,
      );

      expect(requests, hasLength(2));
      final bodies = [for (final r in requests) r.data as Map<String, Object?>];
      final stockBody = bodies.firstWhere(
        (b) => !(b['measures'] as List).contains('turnover'),
      );
      final turnoverBody = bodies.firstWhere(
        (b) => (b['measures'] as List).contains('turnover'),
      );
      expect(stockBody['filters'], [
        {
          'dimension': 'warehouse',
          'values': ['7'],
        },
      ]);
      expect(stockBody.containsKey('facility'), isFalse);
      expect(turnoverBody['facility'], 8);
      expect((turnoverBody['filters'] as List), isEmpty);
      expect(kpis.stockValue, '6159998.60');
      expect(kpis.turnover, '2.1332');
    });

    test('a null figure stays null', () async {
      final repository = _repositoryWith(
        (_) async => _ok(
          stockKpiResponseJson({
            'stock_value': null,
            'stock_cost_coverage': null,
            'on_hand': '0.0000',
            'suggested_quantity': '0.0000',
            'turnover': null,
          }),
        ),
      );
      final kpis = await repository.kpis(
        const StockAnalyticsQuery(allWarehouses: true),
        _today,
        facilityForTurnover: null,
      );
      expect(kpis.stockValue, isNull);
      expect(kpis.turnover, isNull);
      expect(kpis.onHand, '0.0000');
    });

    test('a refusal becomes a coded AppError', () async {
      final repository = _repositoryWith(
        (_) async => _problem(403, 'auth.forbidden', {'required': <Object>[]}),
      );
      await expectLater(
        repository.kpis(
          const StockAnalyticsQuery(),
          _today,
          facilityForTurnover: null,
        ),
        throwsA(
          isA<AppError>().having(
            (e) => e.problem?.code,
            'code',
            api.ErrorCode.authPeriodForbidden,
          ),
        ),
      );
    });
  });
}

ResponseBody _ok(Object body) =>
    ResponseBody.fromString(jsonEncode(body), 200, headers: _jsonHeaders);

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

StockAnalyticsRepositoryImpl _repositoryWith(
  Future<ResponseBody> Function(RequestOptions options) handler,
) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = _FakeHttpClientAdapter(handler);
  return StockAnalyticsRepositoryImpl(dio);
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
