import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/data/receivables_analytics_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';

import 'collection_fixtures.dart';
import 'receivables_fixtures.dart';

ReceivablesAnalyticsRepositoryImpl _repo(
  Future<ResponseBody> Function(RequestOptions options) handler,
) => ReceivablesAnalyticsRepositoryImpl(fakeDio(handler));

final _today = DateTime(2026, 12, 18);

void main() {
  test('posts the five measures, no dimensions, previous period', () async {
    final requests = <RequestOptions>[];
    final repo = _repo((o) async {
      requests.add(o);
      return okJson(collectionResponseJson());
    });

    await repo.collection(const CollectionPeriod.lastMonth(), _today);

    final r = requests.single;
    expect(r.method, 'POST');
    expect(r.path, '/api/v1/analytics/query');
    final body = r.data as Map<String, Object?>;
    expect(body['measures'], [
      'dso',
      'cei',
      'due_in_period',
      'due_collected',
      'credit_sales',
    ]);
    expect(body['start'], '2026-11-01');
    expect(body['end'], '2026-11-30');
    expect(body['comparison'], 'previous_period');
    expect(body['dimensions'], anyOf(isNull, isEmpty));
    expect(body.containsKey('facility'), isFalse);
    expect(body['filters'], anyOf(isNull, isEmpty));
  });

  test(
    'sends the branch, the agent and customer (#594) filters, and the period range',
    () async {
      final requests = <RequestOptions>[];
      final repo = _repo((o) async {
        requests.add(o);
        return okJson(collectionResponseJson());
      });

      await repo.collection(
        const CollectionPeriod.thisMonth(),
        _today,
        facilityId: 4,
        salesAgentId: 12,
        customerId: 4,
      );

      final body = requests.single.data as Map<String, Object?>;
      expect(body['facility'], 4);
      expect(body['start'], '2026-12-01');
      expect(body['end'], '2026-12-18');
      expect(body['filters'], [
        {
          'dimension': 'sales_agent',
          'values': ['12'],
        },
        {
          'dimension': 'customer',
          'values': ['4'],
        },
      ]);
    },
  );

  test(
    'maps the figures, the changes and the range as the server sent',
    () async {
      final repo = _repo((_) async => okJson(collectionResponseJson()));

      final p = await repo.collection(
        const CollectionPeriod.lastMonth(),
        _today,
      );

      expect(p, aCollectionPerformance());
    },
  );

  test('a null DSO stays null and its change may be absent', () async {
    final repo = _repo(
      (_) async => okJson(
        collectionResponseJson(
          totals: {
            'dso': null,
            'cei': '0.8420',
            'due_in_period': '200000.00',
            'due_collected': '168400.00',
            'credit_sales': '0.00',
          },
          change: {'cei': '0.0310'},
        ),
      ),
    );

    final p = await repo.collection(const CollectionPeriod.lastMonth(), _today);

    expect(p, aCollectionWithoutDso());
    expect(p.dso, isNull);
    expect(p.dsoChange, isNull);
  });

  test('without a previous period there are no changes', () async {
    final repo = _repo(
      (_) async => okJson(collectionResponseJson(change: null)),
    );

    final p = await repo.collection(const CollectionPeriod.lastMonth(), _today);

    expect(p.dsoChange, isNull);
    expect(p.ceiChange, isNull);
    expect(p.dso, '41.2500');
  });

  test('a refusal becomes a coded AppError', () async {
    final repo = _repo(
      (_) async => okJson({
        'type': 'about:blank',
        'title': 'Forbidden',
        'status': 403,
        'code': 'facility.other_facility',
        'params': <String, Object?>{},
      }, 403),
    );

    await expectLater(
      repo.collection(
        const CollectionPeriod.lastMonth(),
        _today,
        facilityId: 9,
      ),
      throwsA(
        isA<AppError>().having(
          (e) => e.problem?.code,
          'code',
          api.ErrorCode.facilityPeriodOtherFacility,
        ),
      ),
    );
  });
}
