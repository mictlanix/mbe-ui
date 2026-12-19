import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/commissions/data/commission_analytics_repository_impl.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';

import '../accounts/receivables_fixtures.dart' show fakeDio, okJson;
import 'commission_analytics_fixtures.dart';

CommissionAnalyticsRepositoryImpl _repo(
  Future<ResponseBody> Function(RequestOptions options) handler,
) => CommissionAnalyticsRepositoryImpl(fakeDio(handler));

CommissionSummaryKey _key({
  int? agentId,
  CommissionGroupBy groupBy = CommissionGroupBy.agent,
}) =>
    CommissionSummaryKey(month: august2026, agentId: agentId, groupBy: groupBy);

/// Spec 090 T008: the queries the month screen sends and how they map.
void main() {
  group('commissionSummaryRequest', () {
    test('three measures, the month, no facility and no comparison', () {
      final r = commissionSummaryRequest(_key());
      expect(r.measures.toList(), [
        api.MeasureKey.commission,
        api.MeasureKey.commissionBase,
        api.MeasureKey.commissionLines,
      ]);
      expect(r.start.toString(), '2026-08-01');
      expect(r.end.toString(), '2026-08-31');
      expect(r.facility, isNull);
      expect(r.comparison, isNull);
      expect(r.top, isNull);
      expect(r.filters?.toList() ?? [], isEmpty);
    });

    test('each grouping asks for its dimension', () {
      expect(commissionSummaryRequest(_key()).dimensions!.toList(), [
        api.DimensionKey.salesperson,
      ]);
      expect(
        commissionSummaryRequest(
          _key(groupBy: CommissionGroupBy.label),
        ).dimensions!.toList(),
        [api.DimensionKey.label],
      );
      expect(
        commissionSummaryRequest(
          _key(groupBy: CommissionGroupBy.participation),
        ).dimensions!.toList(),
        [api.DimensionKey.commissionParticipation],
      );
    });

    test('a chosen agent is the salesperson filter', () {
      final r = commissionSummaryRequest(_key(agentId: 17));
      expect(
        [
          for (final f in r.filters!)
            '${f.dimension.name}=${f.values.join(',')}',
        ],
        ['salesperson=17'],
      );
    });
  });

  group('commissionSeriesRequest', () {
    test('the commission by month and status over six months', () {
      final r = commissionSeriesRequest(
        const CommissionSeriesKey(month: august2026),
      );
      expect(r.measures.toList(), [api.MeasureKey.commission]);
      expect(r.dimensions!.toList(), [
        api.DimensionKey.date,
        api.DimensionKey.commissionStatus,
      ]);
      expect(r.grain, api.Grain.month);
      expect(r.start.toString(), '2026-03-01');
      expect(r.end.toString(), '2026-08-31');
    });

    test('an agent is the salesperson filter', () {
      final r = commissionSeriesRequest(
        const CommissionSeriesKey(month: august2026, agentId: 17),
      );
      expect(r.filters!.single.values.toList(), ['17']);
    });
  });

  group('summary over the wire', () {
    test('posts to the analytics query route with the request body', () async {
      final requests = <RequestOptions>[];
      final repo = _repo((o) async {
        requests.add(o);
        return okJson(commissionSummaryResponseJson());
      });

      await repo.summary(_key(agentId: 17));

      final r = requests.single;
      expect(r.method, 'POST');
      expect(r.path, '/api/v1/analytics/query');
      final body = r.data as Map<String, Object?>;
      expect(body['measures'], [
        'commission',
        'commission_base',
        'commission_lines',
      ]);
      expect(body['dimensions'], ['salesperson']);
      expect(body['start'], '2026-08-01');
      expect(body['end'], '2026-08-31');
      expect(body.containsKey('facility'), isFalse);
      expect(body.containsKey('comparison'), isFalse);
      expect(body['filters'], [
        {
          'dimension': 'salesperson',
          'values': ['17'],
        },
      ]);
    });

    test('maps totals and rows in the server order', () async {
      final repo = _repo((_) async => okJson(commissionSummaryResponseJson()));

      final s = await repo.summary(_key());

      expect(s, aSummaryByAgent());
      expect([for (final r in s.rows) r.value], ['17', '54', '76']);
      expect(s.lines, 941);
      expect(s.branchOnly, isFalse);
    });

    test('the (none) label row keeps a null value and the "" drill', () async {
      final repo = _repo(
        (_) async => okJson(
          commissionSummaryResponseJson(
            dimension: 'label',
            rows: [(null, '(none)', '0.00', '114556.50', '19')],
          ),
        ),
      );

      final s = await repo.summary(_key(groupBy: CommissionGroupBy.label));

      final row = s.rows.single;
      expect(row.value, isNull);
      expect(row.commission, '0.00');
      expect(row.drill, [(dimension: 'label', value: '')]);
    });

    test('a participation row drills by its wire dimension name', () async {
      final repo = _repo(
        (_) async => okJson(
          commissionSummaryResponseJson(
            dimension: 'commission_participation',
            rows: [('1', 'CLIENTE VITALICIO', '10.00', '100.00', '3')],
          ),
        ),
      );

      final s = await repo.summary(
        _key(groupBy: CommissionGroupBy.participation),
      );

      expect(s.rows.single.drill, [
        (dimension: 'commission_participation', value: '1'),
      ]);
    });

    test('a figure the server leaves null stays null, never zero', () async {
      final repo = _repo(
        (_) async => okJson(
          commissionSummaryResponseJson(
            rows: [('17', 'A', null, null, null)],
            totals: {
              'commission': null,
              'commission_base': null,
              'commission_lines': null,
            },
          ),
        ),
      );

      final s = await repo.summary(_key());

      expect(s.commission, isNull);
      expect(s.lines, isNull);
      expect(s.rows.single.commission, isNull);
      expect(s.rows.single.lines, isNull);
    });

    test('a facility in the echo of the query is branchOnly', () async {
      final repo = _repo(
        (_) async => okJson(commissionSummaryResponseJson(facility: 51)),
      );
      expect((await repo.summary(_key())).branchOnly, isTrue);
    });

    test('a refusal becomes a coded AppError', () async {
      final repo = _repo(
        (_) async => okJson({
          'type': 'about:blank',
          'title': 'Forbidden',
          'status': 403,
          'code': 'auth.forbidden',
          'params': <String, Object?>{},
        }, 403),
      );

      await expectLater(
        repo.summary(_key()),
        throwsA(
          isA<AppError>().having(
            (e) => e.problem?.code,
            'code',
            api.ErrorCode.authPeriodForbidden,
          ),
        ),
      );
    });

    test('a server failure becomes a server AppError', () async {
      final repo = _repo((_) async => okJson({'title': 'boom'}, 500));
      await expectLater(repo.summary(_key()), throwsA(isA<ServerError>()));
    });
  });

  group('series over the wire', () {
    test('places each row in its month slot and leaves a gap null', () async {
      final repo = _repo((_) async => okJson(commissionSeriesResponseJson()));

      final s = await repo.series(const CommissionSeriesKey(month: august2026));

      expect(s, aSeries());
      expect(s.slots[1], isNull);
      expect(s.slots[4]!.provisional, isTrue);
      expect(s.slots[2]!.provisional, isFalse);
    });

    test('a row outside the range is ignored', () async {
      final repo = _repo(
        (_) async => okJson(
          commissionSeriesResponseJson(
            rows: [
              ('2025-01-01', 'closed', '1.00'),
              ('2026-08-01', 'provisional', '2.00'),
            ],
          ),
        ),
      );

      final s = await repo.series(const CommissionSeriesKey(month: august2026));

      expect(
        s.slots.whereType<CommissionSeriesPoint>().single.commission,
        '2.00',
      );
    });

    test('a failure becomes an AppError', () async {
      final repo = _repo((_) async => okJson({'title': 'boom'}, 500));
      await expectLater(
        repo.series(const CommissionSeriesKey(month: august2026)),
        throwsA(isA<ServerError>()),
      );
    });
  });
}
