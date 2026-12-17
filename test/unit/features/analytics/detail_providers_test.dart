import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_providers.dart';

import '../accounts/receivables_fixtures.dart';
import 'analytics_fixtures.dart';

/// A container whose repository is the real one over a fake transport.
ProviderContainer _container(
  Future<ResponseBody> Function(RequestOptions options) handler,
) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      analyticsRepositoryProvider.overrideWithValue(
        AnalyticsRepositoryImpl(fakeDio(handler)),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('detailPageProvider', () {
    test('sends the query: skip = page x 20, limit 20, the sort', () async {
      Map<String, Object?>? body;
      final container = _container((o) async {
        body = o.data as Map<String, Object?>;
        return okJson(detailResponseJson());
      });
      final query = detailQueryFixture(
        pageIndex: 3,
      ).copyWith(sort: DetailSort.amountAsc, facilityId: 12);

      final page = await container.read(detailPageProvider(query).future);

      expect(body!['kind'], 'orders');
      expect(body!['flag'], 'overdue');
      expect(body!['start'], '2026-12-01');
      expect(body!['end'], '2026-12-16');
      expect(body!['facility'], 12);
      expect(body!['skip'], 60);
      expect(body!['limit'], 20);
      expect(body!['sort'], 'amount');
      expect(page.page.pageIndex, 3);
      expect(page.page.total, 41);
      expect(page.sums, {'amount': '5900.50'});
    });

    test('a failure is an AppError', () async {
      final container = _container(
        (_) async => okJson({
          'type': 'about:blank',
          'title': 'x',
          'status': 500,
          'code': 'internal.error',
          'params': <String, Object?>{},
        }, 500),
      );
      final query = detailQueryFixture();
      final sub = container.listen(detailPageProvider(query), (_, _) {});
      addTearDown(sub.close);

      await expectLater(
        container.read(detailPageProvider(query).future),
        throwsA(isA<AppError>()),
      );
      expect(container.read(detailPageProvider(query)).error, isA<AppError>());
    });
  });

  group('detailQueryForAlert', () {
    test('carries the alert key and its detail request', () {
      expect(detailQueryForAlert(alertWithDetail()), detailQueryFixture());
    });

    test('an alert without detail has no drill-down', () {
      expect(detailQueryForAlert(alertWithoutDetail), isNull);
    });

    test('round-trips every field through the alert request', () {
      final query = DetailQuery(
        alertKey: 'refund_rate',
        kind: api.DetailKind.refunds,
        flag: api.DetailFlag.belowCost,
        start: DateTime(2026, 1, 1),
        end: DateTime(2026, 12, 31),
        facilityId: 12,
        vat: api.VatTreatment.included,
        filters: [
          (dimension: api.DimensionKey.customer, value: '5'),
          (dimension: api.DimensionKey.label, value: '7'),
        ],
        sort: DetailSort.documentAsc,
      );
      final alert = AlertFigure(
        key: 'refund_rate',
        facilityId: 12,
        count: 3,
        detail: query.toRequest(),
      );

      expect(detailQueryForAlert(alert), query);
    });

    test('a filter with two values becomes two entries', () {
      final alert = AlertFigure(
        key: 'lines_below_cost',
        count: 1,
        detail: api.AnalyticsDetailRequest(
          (b) => b
            ..kind = api.DetailKind.lines
            ..start = api.Date(2026, 12, 1)
            ..end = api.Date(2026, 12, 16)
            ..filters.replace([
              api.AnalyticsFilter(
                (f) => f
                  ..dimension = api.DimensionKey.facility
                  ..values.replace(['1', '2']),
              ),
            ]),
        ),
      );

      final query = detailQueryForAlert(alert)!;
      expect(query.filters, [
        (dimension: api.DimensionKey.facility, value: '1'),
        (dimension: api.DimensionKey.facility, value: '2'),
      ]);
      expect(query.vat, api.VatTreatment.excluded);
      expect(query.sort, DetailSort.dateDesc);
      expect(query.pageIndex, 0);
      // Sent back as one filter with both values, as the alert had it.
      expect(query.toRequest().filters, alert.detail!.filters);
    });
  });
}
