import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';

import '../accounts/receivables_fixtures.dart';
import 'analytics_fixtures.dart';

AnalyticsRepositoryImpl _repo(
  Future<ResponseBody> Function(RequestOptions options) handler,
) => AnalyticsRepositoryImpl(fakeDio(handler));

ResponseBody _problem(int status, String code) => okJson({
  'type': 'about:blank',
  'title': 'x',
  'status': status,
  'code': code,
  'params': <String, Object?>{},
}, status);

final _request = DashboardRequest(
  start: DateTime(2026, 12, 1),
  end: DateTime(2026, 12, 16),
  comparison: DashboardComparison.previousPeriod,
);

void main() {
  group('familyDashboard', () {
    test('sends the dates, the family and no If-None-Match', () async {
      final requests = <RequestOptions>[];
      final repo = _repo((o) async {
        requests.add(o);
        return okJson(dashboardResponseJson());
      });

      final d = await repo.familyDashboard(
        DashboardRequest(
          start: DateTime(2026, 12, 1),
          end: DateTime(2026, 12, 16),
          comparison: DashboardComparison.samePeriodLastYear,
          facilityId: 12,
        ),
        AnalyticsFamily.sales,
      );

      expect(d.family, AnalyticsFamily.sales);
      final r = requests.single;
      expect(r.method, 'GET');
      expect(r.path, '/api/v1/analytics/dashboard');
      expect(r.uri.queryParametersAll['start'], ['2026-12-01']);
      expect(r.uri.queryParametersAll['end'], ['2026-12-16']);
      expect(r.uri.queryParametersAll['facility'], ['12']);
      expect(r.uri.queryParametersAll['comparison'], ['same_period_last_year']);
      expect(r.uri.queryParametersAll['families'], ['sales']);
      // The generated client lists the header with a null value; nothing is sent.
      expect(r.headers['if-none-match'], isNull);
    });

    test('omits the facility when none is chosen', () async {
      late RequestOptions seen;
      final repo = _repo((o) async {
        seen = o;
        return okJson(dashboardResponseJson());
      });
      await repo.familyDashboard(_request, AnalyticsFamily.payables);
      expect(seen.uri.queryParametersAll.containsKey('facility'), isFalse);
      expect(seen.uri.queryParametersAll['families'], ['payables']);
      expect(seen.uri.queryParametersAll['comparison'], ['previous_period']);
    });

    test(
      'decimals stay strings and an unknown chart maps to unknown',
      () async {
        final repo = _repo(
          (_) async => okJson(dashboardResponseJson(chart: 'sankey')),
        );
        final d = await repo.familyDashboard(_request, AnalyticsFamily.sales);
        expect(d.kpis.first.value, '1204330.10');
        expect(d.kpis.last.comparison, isNull);
        expect(d.series.last.chart, ChartKind.unknown);
      },
    );

    test('a refused facility maps to an AppError with its code', () async {
      final repo = _repo((_) async => _problem(403, 'facility.other_facility'));
      await expectLater(
        repo.familyDashboard(_request, AnalyticsFamily.sales),
        throwsA(
          isA<AppError>().having(
            (e) => e.problem?.codeName,
            'code',
            'facility.other_facility',
          ),
        ),
      );
    });

    test('an invalid period maps to an AppError', () async {
      final repo = _repo(
        (_) async => _problem(422, 'analytics.period_invalid'),
      );
      await expectLater(
        repo.familyDashboard(_request, AnalyticsFamily.sales),
        throwsA(isA<AppError>()),
      );
    });

    test('a connection failure maps to a network AppError', () async {
      final repo = _repo(
        (o) async => throw DioException.connectionError(
          requestOptions: o,
          reason: 'down',
        ),
      );
      await expectLater(
        repo.familyDashboard(_request, AnalyticsFamily.sales),
        throwsA(isA<AppError>()),
      );
    });
  });

  group('measureUnits', () {
    test('maps the catalog', () async {
      final repo = _repo((o) async {
        expect(o.path, '/api/v1/analytics/catalog');
        return okJson(catalogResponseJson());
      });
      final units = await repo.measureUnits();
      expect(units['net_sales'], MeasureUnit.money);
      expect(units['on_hand'], MeasureUnit.unknown);
    });

    test('a refusal is an AppError, left to the caller', () async {
      final repo = _repo((_) async => _problem(403, 'auth.forbidden'));
      await expectLater(repo.measureUnits(), throwsA(isA<AppError>()));
    });
  });

  group('catalog', () {
    test('gets the catalog and maps it', () async {
      final requests = <RequestOptions>[];
      final repo = _repo((o) async {
        requests.add(o);
        return okJson(catalogFixtureJson());
      });
      final c = await repo.catalog();
      expect(requests.single.method, 'GET');
      expect(requests.single.path, '/api/v1/analytics/catalog');
      expect(requests.single.headers.containsKey('If-None-Match'), isFalse);
      expect(c.measures, hasLength(catalogFixture().measures.length));
    });

    test('measureUnits makes the one catalog call', () async {
      var calls = 0;
      final repo = _repo((_) async {
        calls++;
        return okJson(catalogFixtureJson());
      });
      final units = await repo.measureUnits();
      expect(calls, 1);
      expect(units['stock_value'], MeasureUnit.money);
      expect(units['days_of_cover'], MeasureUnit.days);
    });

    test('a refusal is an AppError', () async {
      final repo = _repo((_) async => _problem(403, 'auth.forbidden'));
      await expectLater(repo.catalog(), throwsA(isA<AppError>()));
    });

    // mbe-ui#537: the server adds measures before the app knows them.
    test('leaves out what this app does not know and keeps the rest', () async {
      // Decoded, so its lists and maps are the plain ones a response has.
      final json =
          jsonDecode(jsonEncode(catalogFixtureJson())) as Map<String, Object?>;
      final measures = (json['measures']! as List).cast<Map<String, Object?>>();
      final dimensions = (json['dimensions']! as List)
          .cast<Map<String, Object?>>();
      final netSales = measures.firstWhere((m) => m['key'] == 'net_sales');
      final date = dimensions.firstWhere((d) => d['key'] == 'date');
      netSales['dimensions'] = [
        'from_the_future',
        ...netSales['dimensions']! as List,
      ];
      date['grains'] = ['decade', ...date['grains']! as List];
      measures.insert(0, {...netSales, 'key': 'unheard_of'});
      dimensions.insert(0, {...date, 'key': 'from_the_future'});

      final c = await _repo((_) async => okJson(json)).catalog();

      final known = catalogFixture();
      expect(
        [for (final m in c.measures) m.key],
        [for (final m in known.measures) m.key],
      );
      expect(c.dimensions.keys, known.dimensions.keys);
      expect(
        c.measure(api.MeasureKey.netSales)!.dimensions,
        known.measure(api.MeasureKey.netSales)!.dimensions,
      );
      expect(
        c.dimensions[api.DimensionKey.date]!.grains,
        known.dimensions[api.DimensionKey.date]!.grains,
      );
    });

    test('an answer the app cannot read does not blame the server', () async {
      final repo = _repo((_) async => okJson({'measures': 3}));
      await expectLater(
        repo.catalog(),
        throwsA(isA<UnreadableResponseError>()),
      );
    });
  });

  group('query', () {
    final request = api.AnalyticsQueryRequest(
      (b) => b
        ..measures.addAll([api.MeasureKey.netSales, api.MeasureKey.grossSales])
        ..dimensions.add(api.DimensionKey.salesperson)
        ..start = api.Date(2026, 12, 1)
        ..end = api.Date(2026, 12, 16)
        ..comparison = api.AnalyticsQueryRequestComparisonEnum.previousPeriod
        ..top = 2,
    );

    test('posts the request and maps the answer', () async {
      RequestOptions? sent;
      final repo = _repo((o) async {
        sent = o;
        return okJson(queryResponseJson());
      });
      final result = await repo.query(request);
      expect(sent!.method, 'POST');
      expect(sent!.path, '/api/v1/analytics/query');
      final body =
          (sent!.data is String ? jsonDecode(sent!.data as String) : sent!.data)
              as Map<String, Object?>;
      expect(body['measures'], ['net_sales', 'gross_sales']);
      expect(body['dimensions'], ['salesperson']);
      expect(body['start'], '2026-12-01');
      expect(body['comparison'], 'previous_period');
      expect(body['top'], 2);
      expect(result, exploreResultFixture());
    });

    test(
      'cancelling ends the request before the server answers (#560)',
      () async {
        final sent = Completer<void>();
        final repo = _repo((_) {
          sent.complete();
          return Completer<ResponseBody>().future;
        });
        final cancelled = Completer<void>();
        final result = repo.query(request, cancelled: cancelled.future);
        final failed = expectLater(result, throwsA(isA<AppError>()));
        await sent.future;
        cancelled.complete();
        await failed;
      },
    );

    test('a refusal is an AppError carrying its code', () async {
      final repo = _repo(
        (_) async => _problem(422, 'analytics.too_many_dimensions'),
      );
      await expectLater(
        repo.query(request),
        throwsA(
          isA<AppError>().having(
            (e) => e.problem?.codeName,
            'code',
            'analytics.too_many_dimensions',
          ),
        ),
      );
    });
  });

  group('detail', () {
    test('posts the request with skip and limit and maps sums', () async {
      Map<String, Object?>? body;
      final repo = _repo((o) async {
        expect(o.method, 'POST');
        expect(o.path, '/api/v1/analytics/detail');
        body = o.data as Map<String, Object?>;
        return okJson(detailResponseJson());
      });

      final page = await repo.detail(detailQueryFixture(pageIndex: 2));

      expect(body!['kind'], 'orders');
      expect(body!['flag'], 'overdue');
      expect(body!['skip'], 40);
      expect(body!['limit'], 20);
      expect(page.page.pageIndex, 2);
      expect(page.page.total, 41);
      expect(page.sums.containsKey('cost'), isFalse);
    });

    test('cost stays absent without the right and present with it', () async {
      final without = await _repo(
        (_) async => okJson(detailResponseJson()),
      ).detail(detailQueryFixture());
      expect(without.sums.containsKey('cost'), isFalse);
      expect(without.showsMargin, isFalse);

      final with_ = await _repo(
        (_) async => okJson(detailResponseJson(cost: true)),
      ).detail(detailQueryFixture());
      expect(with_.sums.containsKey('cost'), isTrue);
      expect(with_.showsMargin, isTrue);
    });

    test('a validation failure maps to an AppError', () async {
      final repo = _repo((_) async => _problem(422, 'validation.failed'));
      await expectLater(
        repo.detail(detailQueryFixture()),
        throwsA(isA<AppError>()),
      );
    });
  });

  group('exports', () {
    test(
      'create posts the format and the detail, and names the file',
      () async {
        Map<String, Object?>? body;
        final repo = _repo((o) async {
          expect(o.path, '/api/v1/analytics/exports');
          body = o.data as Map<String, Object?>;
          return okJson(exportResponseJson(status: 'pending', rowCount: null));
        });

        final job = await repo.createExport(
          DetailExportSource(
            detailQueryFixture(
              alertKey: 'Pedidos a crédito vencidos',
            ).copyWith(flag: null),
          ),
          ExportFormat.xlsx,
        );

        expect(body!['format'], 'xlsx');
        expect((body!['detail']! as Map)['kind'], 'orders');
        expect(job.status, ExportJobStatus.pending);
        expect(
          job.filename,
          'pedidos-a-credito-vencidos_2026-12-01_2026-12-16.xlsx',
        );
        expect(job.title, 'Pedidos a crédito vencidos');
      },
    );

    test('a too-large PDF maps to an AppError', () async {
      final repo = _repo((_) async => _problem(422, 'analytics.pdf_too_large'));
      await expectLater(
        repo.createExport(
          DetailExportSource(detailQueryFixture()),
          ExportFormat.pdf,
        ),
        throwsA(isA<AppError>()),
      );
    });

    test('status maps the job; an expired one is an AppError', () async {
      final ok = _repo((o) async {
        expect(o.path, '/api/v1/analytics/exports/42');
        return okJson(exportResponseJson());
      });
      expect((await ok.exportStatus(42)).status, ExportJobStatus.ready);

      final gone = _repo(
        (_) async => _problem(410, 'analytics.export_expired'),
      );
      await expectLater(gone.exportStatus(42), throwsA(isA<AppError>()));
    });

    test('download returns the bytes', () async {
      final repo = _repo((o) async {
        expect(o.path, '/api/v1/analytics/exports/42/file');
        return ResponseBody.fromBytes(
          [1, 2, 3],
          200,
          headers: {
            Headers.contentTypeHeader: ['application/octet-stream'],
          },
        );
      });
      final bytes = await repo.downloadExport(42);
      expect(bytes, Uint8List.fromList([1, 2, 3]));
    });

    test('download of an unfinished export is an AppError', () async {
      final repo = _repo(
        (_) async => _problem(409, 'analytics.export_not_ready'),
      );
      await expectLater(repo.downloadExport(42), throwsA(isA<AppError>()));
    });
  });

  test('encoded detail request carries the filters', () async {
    Map<String, Object?>? body;
    final repo = _repo((o) async {
      body = o.data as Map<String, Object?>;
      return okJson(detailResponseJson());
    });
    await repo.detail(
      detailQueryFixture().copyWith(
        filters: [(dimension: api.DimensionKey.customer, value: '5')],
      ),
    );
    expect(jsonEncode(body!['filters']), contains('"customer"'));
  });
}
