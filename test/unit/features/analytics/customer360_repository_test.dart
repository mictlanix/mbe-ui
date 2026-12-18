import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';

import '../accounts/receivables_fixtures.dart';
import 'customer360_fixtures.dart';

AnalyticsRepositoryImpl _repo(
  Future<ResponseBody> Function(RequestOptions options) handler,
) => AnalyticsRepositoryImpl(fakeDio(handler));

final _query = Customer360Query(
  customerId: 9,
  start: DateTime(2026, 1, 1),
  end: DateTime(2026, 12, 18),
);

void main() {
  test('GETs the customer route with the range and the branch', () async {
    final requests = <RequestOptions>[];
    final repo = _repo((o) async {
      requests.add(o);
      return okJson(customer360Json());
    });

    final c = await repo.customer(_query.copyWith(facilityId: 4));

    final r = requests.single;
    expect(r.method, 'GET');
    expect(r.path, '/api/v1/analytics/customers/9');
    expect(r.uri.queryParametersAll['start'], ['2026-01-01']);
    expect(r.uri.queryParametersAll['end'], ['2026-12-18']);
    expect(r.uri.queryParametersAll['facility'], ['4']);
    expect(r.headers.containsKey('If-None-Match'), isFalse);
    expect(c.customerName, 'Ferretería El Clavo');
    expect(c.sales!.netSales, '125000.50');
  });

  test('leaves the branch out when there is none', () async {
    final requests = <RequestOptions>[];
    final repo = _repo((o) async {
      requests.add(o);
      return okJson(customer360Json());
    });
    await repo.customer(_query);
    expect(
      requests.single.uri.queryParametersAll.containsKey('facility'),
      isFalse,
    );
  });

  test('resource.not_found becomes a coded AppError', () async {
    final repo = _repo(
      (_) async => okJson({
        'type': 'about:blank',
        'title': 'Not found',
        'status': 404,
        'code': 'resource.not_found',
        'params': {'resource': 'customer'},
      }, 404),
    );
    await expectLater(
      repo.customer(_query),
      throwsA(
        isA<AppError>().having(
          (e) => e.problem?.code,
          'code',
          api.ErrorCode.resourcePeriodNotFound,
        ),
      ),
    );
  });
}
