import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';

import '../accounts/receivables_fixtures.dart';

SavedViewsRepositoryImpl _repo(
  Future<ResponseBody> Function(RequestOptions o) handler,
) => SavedViewsRepositoryImpl(fakeDio(handler));

Map<String, Object?> viewJson({
  int id = 4,
  String kind = 'query',
  Map<String, Object?>? definition,
  Map<String, Object?>? period,
  List<String> sharedWith = const [],
}) => {
  'analytics_view_id': id,
  'name': 'qa092 vista',
  'kind': kind,
  'owner': 'admin',
  'definition':
      definition ??
      {
        'measures': ['net_sales'],
        'dimensions': <String>[],
      },
  'period': period ?? {'key': 'last_month'},
  'shared_with': sharedWith,
  'presentation': null,
  'valid': true,
  'problem': null,
  'creation_time': '2026-12-20T10:00:00',
  'modification_time': '2026-12-20T10:30:00',
};

Map<String, Object?> scheduleJson({
  String time = '08:00:00',
  String cadence = 'weekly',
}) => {
  'analytics_schedule_id': 9,
  'analytics_view': 4,
  'view_name': 'qa092 vista',
  'owner': 'admin',
  'owner_name': null,
  'cadence': cadence,
  'weekdays': [1, 4],
  'month_day': null,
  'time_of_day': time,
  'format': 'xlsx',
  'subject': 'Ventas',
  'recipients': ['a'],
  'enabled': true,
  'next_run_time': '2026-12-21T08:00:00',
  'last_send': null,
  'creation_time': '2026-12-20T10:00:00',
  'modification_time': '2026-12-20T10:00:00',
};

ResponseBody _problem(
  int status,
  String code, [
  Map<String, Object?>? params,
]) => okJson({
  'type': 'about:blank',
  'title': 'x',
  'status': status,
  'code': code,
  'params': params ?? <String, Object?>{},
}, status);

void main() {
  group('views', () {
    test('list maps each view in the probe shape', () async {
      final repo = _repo((o) async {
        expect(o.method, 'GET');
        expect(o.path, '/api/v1/analytics/views');
        return okJson([
          viewJson(),
          viewJson(
            id: 5,
            kind: 'detail',
            definition: {'kind': 'orders'},
            period: {'key': 'last_n_days', 'days': 7},
            sharedWith: ['qa085salesdetail'],
          ),
          viewJson(
            id: 6,
            kind: 'customer',
            definition: {'customer': 1},
            period: {
              'key': 'fixed',
              'start': '2026-11-01',
              'end': '2026-11-05',
            },
          ),
        ]);
      });
      final views = await repo.listViews();
      expect(views.map((v) => v.kind), [
        SavedViewKind.report,
        SavedViewKind.detail,
        SavedViewKind.customer,
      ]);
      expect(views[0].definition['measures'], ['net_sales']);
      expect(views[0].period.key, ViewPeriodKey.lastMonth);
      expect(views[1].period.days, 7);
      expect(views[1].sharedWith, ['qa085salesdetail']);
      expect(views[2].definition, {'customer': 1});
      expect(views[2].period.start, DateTime(2026, 11, 1));
      expect(views[0].modifiedAt, DateTime(2026, 12, 20, 10, 30));
    });

    test('the screen settings and a broken view\'s reason', () async {
      final repo = _repo(
        (o) async => okJson([
          viewJson()..['presentation'] = {'show': 'table'},
          viewJson(id: 5)
            ..['valid'] = false
            ..['problem'] = 'analytics.period_invalid',
        ]),
      );
      final views = await repo.listViews();
      expect(views[0].presentation, {'show': 'table'});
      expect(views[0].problem, isNull);
      expect(views[1].presentation, isNull);
      expect(views[1].problem, 'analytics.period_invalid');
    });

    test('recipients are asked for the view and the text', () async {
      Map<String, Object?>? query;
      final repo = _repo((o) async {
        expect(o.path, '/api/v1/analytics/recipients');
        query = o.queryParameters;
        return okJson({
          'items': [
            {'user_id': 'ana', 'name': 'Ana Ruiz'},
            {'user_id': 'beto', 'name': null},
          ],
          'total': 2,
          'skip': 0,
          'limit': 20,
        });
      });
      expect(await repo.listRecipients(4, search: 'a'), [
        (id: 'ana', name: 'Ana Ruiz'),
        (id: 'beto', name: null),
      ]);
      expect(query!['view'], 4);
      expect(query!['search'], 'a');
    });

    test('create posts the kind, definition and period', () async {
      Map<String, Object?>? body;
      final repo = _repo((o) async {
        expect(o.method, 'POST');
        body = o.data as Map<String, Object?>;
        return okJson(viewJson(), 201);
      });
      final v = await repo.createView(
        SavedViewKind.report,
        {
          'measures': ['net_sales'],
          'dimensions': <String>[],
        },
        const SavedViewDraft(
          name: 'qa092 vista',
          period: ViewPeriod(key: ViewPeriodKey.lastNDays, days: 7),
        ),
        presentation: const {'show': 'table', 'others': '0'},
      );
      expect(v.id, 4);
      expect(body!['kind'], 'query');
      expect(body!['name'], 'qa092 vista');
      expect(body!['definition'], {
        'measures': ['net_sales'],
        'dimensions': <String>[],
      });
      expect(body!['period'], {'key': 'last_n_days', 'days': 7});
      expect(body!['presentation'], {'show': 'table', 'others': '0'});
    });

    test('a PATCH carries only the given fields', () async {
      Map<String, Object?>? body;
      String? method;
      final repo = _repo((o) async {
        method = o.method;
        body = o.data as Map<String, Object?>;
        return okJson(viewJson());
      });
      await repo.updateView(4, name: 'otro');
      expect(method, 'PATCH');
      expect(body, {'name': 'otro'});
    });

    test('delete calls DELETE and returns', () async {
      String? method, path;
      final repo = _repo((o) async {
        method = o.method;
        path = o.path;
        return ResponseBody.fromString('', 204);
      });
      await repo.deleteView(4);
      expect(method, 'DELETE');
      expect(path, '/api/v1/analytics/views/4');
    });

    test(
      '409, 422 and 404 reach the caller with their codes and params',
      () async {
        Future<AppError> refusal(ResponseBody b) async {
          final repo = _repo((_) async => b);
          try {
            await repo.updateView(4, name: 'x');
          } on AppError catch (e) {
            return e;
          }
          fail('expected an AppError');
        }

        expect(
          (await refusal(
            _problem(409, 'resource.already_exists'),
          )).problem?.codeName,
          'resource.already_exists',
        );
        final invalid = await refusal(
          _problem(422, 'analytics.view_invalid', {'key': 'measures'}),
        );
        expect(invalid.problem?.codeName, 'analytics.view_invalid');
        expect(invalid.problem?.params['key'], 'measures');
        expect(
          (await refusal(
            _problem(404, 'resource.not_found'),
          )).problem?.codeName,
          'resource.not_found',
        );
      },
    );
  });

  group('run reads the answer by the view kind', () {
    Map<String, Object?> request() => {
      'measures': ['net_sales'],
      'start': '2026-11-01',
      'end': '2026-11-30',
    };

    test('a customer answer gives its dates', () async {
      final repo = _repo(
        (o) async => okJson({
          'as_of': '2026-12-21T14:00:00',
          'customer': 1,
          'customer_name': 'x',
          'start': '2026-11-01',
          'end': '2026-11-30',
        }),
      );
      final run = await repo.runView(6, SavedViewKind.customer);
      expect(run.start, DateTime(2026, 11, 1));
      expect(run.end, DateTime(2026, 11, 30));
    });

    test('a detail answer keeps its dates', () async {
      final repo = _repo(
        (o) async => okJson({
          'as_of': '2026-12-21T14:00:00',
          'items': <Object?>[],
          'total': 0,
          'sums': <String, Object?>{},
          'start': '2026-11-01',
          'end': '2026-11-30',
        }),
      );
      final run = await repo.runView(5, SavedViewKind.detail);
      expect(run.start, DateTime(2026, 11));
      expect(run.end, DateTime(2026, 11, 30));
    });

    test('posts to the run route', () async {
      String? method, path;
      final repo = _repo((o) async {
        method = o.method;
        path = o.path;
        return okJson({
          'as_of': '2026-12-21T14:00:00',
          'items': <Object?>[],
          'total': 0,
          'sums': <String, Object?>{},
        });
      });
      await repo.runView(5, SavedViewKind.detail);
      expect(method, 'POST');
      expect(path, '/api/v1/analytics/views/5/run');
      expect(request()['start'], '2026-11-01');
    });
  });

  group('schedules', () {
    test('list parses the time and the fields', () async {
      final repo = _repo((o) async => okJson([scheduleJson()]));
      final s = (await repo.listSchedules()).single;
      expect(s.time, (hour: 8, minute: 0));
      expect(s.cadence, ScheduleCadence.weekly);
      expect(s.weekdays, [1, 4]);
      expect(s.format, ScheduleFormat.xlsx);
      expect(s.nextRunAt, DateTime(2026, 12, 21, 8));
      expect(s.viewId, 4);
      expect(s.viewName, 'qa092 vista');
      expect(s.owner, 'admin');
      expect(s.ownerName, isNull);
      expect(s.lastSend, isNull);
    });

    test('list reads the owner\'s name and the last send', () async {
      final repo = _repo(
        (o) async => okJson([
          scheduleJson()
            ..['owner_name'] = 'Ana Ruiz'
            ..['last_send'] = {
              'occurrence': '2026-12-18T08:00:00',
              'outcome': 'failed',
              'code': 'analytics.attachment_too_large',
            },
        ]),
      );
      final s = (await repo.listSchedules()).single;
      expect(s.ownerName, 'Ana Ruiz');
      expect(s.lastSend, (
        occurrence: DateTime(2026, 12, 18, 8),
        outcome: SendOutcomeKind.failed,
        code: 'analytics.attachment_too_large',
      ));
    });

    test('create sends every field with the view', () async {
      Map<String, Object?>? body;
      final repo = _repo((o) async {
        body = o.data as Map<String, Object?>;
        return okJson(scheduleJson(), 201);
      });
      await repo.createSchedule(
        4,
        const ScheduleDraft(
          cadence: ScheduleCadence.weekly,
          weekdays: [1, 4],
          time: (hour: 8, minute: 5),
          format: ScheduleFormat.xlsx,
          subject: 'Ventas',
        ),
      );
      expect(body!['analytics_view'], 4);
      expect(body!['cadence'], 'weekly');
      expect(body!['weekdays'], [1, 4]);
      expect(body!['time_of_day'], '08:05');
      expect(body!['format'], 'xlsx');
      expect(body!['subject'], 'Ventas');
      expect(body!['enabled'], true);
    });

    test('a PATCH carries only changes and never the view', () async {
      Map<String, Object?>? body;
      final repo = _repo((o) async {
        body = o.data as Map<String, Object?>;
        return okJson(scheduleJson());
      });
      await repo.updateSchedule(9, const ScheduleChanges(enabled: false));
      expect(body, {'enabled': false});
      expect(body!.containsKey('analytics_view'), isFalse);
    });

    test(
      'an ineligible recipient reaches the caller with user and family',
      () async {
        final repo = _repo(
          (_) async => _problem(422, 'analytics.recipient_ineligible', {
            'user': 'qanoaccess',
            'family': 'sales',
          }),
        );
        try {
          await repo.updateSchedule(
            9,
            const ScheduleChanges(recipients: ['q']),
          );
          fail('expected an AppError');
        } on AppError catch (e) {
          expect(e.problem?.params['user'], 'qanoaccess');
          expect(e.problem?.params['family'], 'sales');
        }
      },
    );

    test('sends page: outcome, code, lists and size', () async {
      Map<String, dynamic>? query;
      final repo = _repo((o) async {
        query = o.queryParameters;
        return okJson({
          'items': [
            {
              'analytics_send_id': 1,
              'occurrence': '2026-12-21T08:00:00',
              'started_at': '2026-12-21T08:00:01',
              'finished_at': '2026-12-21T08:00:09',
              'outcome': 'failed',
              'code': 'analytics.attachment_too_large',
              'sent_to': <String>[],
              'dropped': ['b'],
              'size': 4096,
              'row_count': 12,
            },
          ],
          'total': 21,
        });
      });
      final page = await repo.listSends(9, skip: 20);
      expect(query, containsPair('skip', 20));
      expect(query, containsPair('limit', 20));
      expect(page.total, 21);
      final s = page.items.single;
      expect(s.outcome, SendOutcomeKind.failed);
      expect(s.code, 'analytics.attachment_too_large');
      expect(s.dropped, ['b']);
      expect(s.size, 4096);
      expect(s.finishedAt, DateTime(2026, 12, 21, 8, 0, 9));
    });
  });
}
