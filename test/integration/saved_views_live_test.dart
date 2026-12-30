import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/saved_view_target.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/data/user_repository_impl.dart';

/// Spec 092's saved views and schedules against a live mbe-api (task T033).
///
/// Writes views and schedules named `qa092 live …` and deletes every one it
/// made, even when a step fails. As admin (`MBE_POS_*`):
/// - each kind saves, its stored definition equal to the target's;
/// - a report view run for Mes pasado gives the dates and totals a
///   hand-built query for that month gives;
/// - the refusals: a taken name (409), an invalid definition
///   (`analytics.view_invalid`), a Tablero schedule in XLSX
///   (`analytics.export_source_invalid`), an ineligible recipient
///   (`analytics.recipient_ineligible` with `user` and `family`);
/// - weekly and monthly-31 schedules carry a next run; a PATCH of `enabled`
///   sticks; a new schedule has no sends;
/// - `qa085salesdetail` is refused `GET /users`, lists a view admin shared
///   with it, cannot change it, and makes its own view and a schedule with
///   no recipients;
/// - deleting a view deletes its schedules;
/// - mbe-api#400: a detail run carries its dates, the screen settings come
///   back as saved, a schedule names its view and owner, and the recipient
///   lookup, open to `qa085salesdetail`, leaves out who may not receive the
///   view.
///
///   flutter test test/integration/saved_views_live_test.dart \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env
///
/// A run without admin credentials is skipped; a missing account skips its
/// cases.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPassword = String.fromEnvironment('MBE_POS_PASSWORD');
const _salesUser = String.fromEnvironment('MBE_QA085SALESDETAIL_USERNAME');
const _salesPassword = String.fromEnvironment('MBE_QA085SALESDETAIL_PASSWORD');
const _canRun = _adminUser != '' && _adminPassword != '';

/// The account without analytics rights the recipient check names.
const _noAccess = 'qanoaccess';

class _Step {
  _Step(this.name, this.status, this.detail);
  final String name;
  final String status; // PASS, FAIL, SKIP
  final String detail;
}

class _Skip implements Exception {
  _Skip(this.why);
  final String why;
}

class _Account {
  _Account(this.dio, this.userId);
  final Dio dio;
  final String userId;

  late final views = SavedViewsRepositoryImpl(dio);
  late final analytics = AnalyticsRepositoryImpl(dio);
  late final users = UserRepositoryImpl(dio);
}

Future<_Account> _signIn(String user, String password) async {
  final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
  final auth = AuthRepositoryImpl(dio);
  final token = await auth.login(username: user, password: password);
  dio.options.headers['Authorization'] = 'Bearer $token';
  final me = await auth.me();
  return _Account(dio, me.userId);
}

/// The HTTP status of a refusal, as the client types it.
int? _status(AppError? e) => switch (e) {
  ServerError(:final statusCode) => statusCode,
  NotFoundError() => 404,
  _ => null,
};

Future<AppError?> _refused(Future<Object?> Function() body) async {
  try {
    await body();
  } on AppError catch (e) {
    return e;
  }
  return null;
}

void main() {
  final steps = <_Step>[];

  Future<void> step(String name, Future<String?> Function() body) async {
    try {
      final note = await body();
      steps.add(_Step(name, 'PASS', note ?? ''));
    } on _Skip catch (s) {
      steps.add(_Step(name, 'SKIP', s.why));
    } on Object catch (e, st) {
      steps.add(_Step(name, 'FAIL', '$e\n$st'));
    }
  }

  test(
    'Vistas guardadas y envíos programados against a live mbe-api',
    () async {
      final admin = await _signIn(_adminUser, _adminPassword);
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final made = <(_Account, int)>[];
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      const wide = WideAccountsScope();

      Future<SavedView> save(
        _Account who,
        SavedViewTarget t,
        String name, {
        List<String> sharedWith = const [],
      }) async {
        final v = await who.views.createView(
          t.kind,
          t.definition,
          SavedViewDraft(name: 'qa092 live $name $stamp', period: t.period),
          presentation: t.presentation,
        );
        made.add((who, v.id));
        return sharedWith.isEmpty
            ? v
            : who.views.updateView(v.id, sharedWith: sharedWith);
      }

      final report = ReportTarget.from(
        const ExploreDefinition(
          period: PresetPeriod(PeriodPreset.lastMonth),
          measures: [api.MeasureKey.netSales],
        ),
        today: today,
        scope: wide,
      )!;

      try {
        // ---- Saving ------------------------------------------------------
        late SavedView reportView;
        late SavedView dashboardView;
        late SavedView detailView;
        await step('each kind saves its target\'s definition', () async {
          final targets = <String, SavedViewTarget>{
            'report': report,
            'dashboard': DashboardTarget.from(
              const DashboardChoice(
                period: PresetPeriod(PeriodPreset.thisMonth),
              ),
              scope: wide,
            )!,
            'detail': DetailTarget.from(
              DetailQuery(
                kind: api.DetailKind.orders,
                start: today.subtract(const Duration(days: 6)),
                end: today,
              ),
              scope: wide,
              today: today,
            )!,
            'customer': CustomerTarget.from(
              Customer360Query(
                customerId: 1,
                start: DateTime(today.year - 1, today.month, today.day + 1),
                end: today,
              ),
              scope: wide,
              today: today,
            )!,
          };
          final saved = <String, SavedView>{};
          for (final MapEntry(key: name, value: t) in targets.entries) {
            saved[name] = await save(admin, t, name);
          }
          final listed = {
            for (final v in await admin.views.listViews()) v.id: v,
          };
          for (final MapEntry(key: name, value: t) in targets.entries) {
            final v = listed[saved[name]!.id]!;
            expect(v.kind, t.kind, reason: name);
            for (final MapEntry(:key, :value) in t.definition.entries) {
              expect(v.definition[key], value, reason: '$name.$key');
            }
            expect(v.period.key, t.period.key, reason: name);
          }
          reportView = saved['report']!;
          dashboardView = saved['dashboard']!;
          detailView = saved['detail']!;
          return [
            for (final e in saved.entries)
              '${e.key} ${e.value.period.key.wire}',
          ].join(', ');
        });

        await step(
          'a report run for Mes pasado matches a hand-built query',
          () async {
            final run = await admin.views.runView(
              reportView.id,
              reportView.kind,
            );
            final q = run.query!;
            final firstOfThis = DateTime(today.year, today.month);
            final start = DateTime(today.year, today.month - 1);
            final end = firstOfThis.subtract(const Duration(days: 1));
            expect(
              (q.start, q.end),
              (
                api.Date(start.year, start.month, start.day),
                api.Date(end.year, end.month, end.day),
              ),
            );
            final byRun = await admin.analytics.query(q);
            final byHand = await admin.analytics.query(
              ExploreDefinition(
                period: CustomPeriod(start, end),
                measures: const [api.MeasureKey.netSales],
              ).toRequest(today, wide)!,
            );
            expect(
              byRun.totals.values['net_sales'],
              byHand.totals.values['net_sales'],
            );
            return '${q.start}..${q.end}, '
                'net_sales ${byRun.totals.values['net_sales']}';
          },
        );

        await step('a detail run carries its dates (mbe-api#400)', () async {
          final run = await admin.views.runView(detailView.id, detailView.kind);
          expect(run.start, today.subtract(const Duration(days: 6)));
          expect(run.end, today);
          return '${run.start}..${run.end}';
        });

        await step(
          'the app\'s dates for each period are the server\'s (#643)',
          () async {
            final keys = [
              for (final k in ViewPeriodKey.values)
                if (k != ViewPeriodKey.fixed) k,
            ];
            for (final key in keys) {
              final period = ViewPeriod(
                key: key,
                days: key == ViewPeriodKey.lastNDays ? 30 : null,
              );
              await admin.views.updateView(reportView.id, period: period);
              final run = await admin.views.runView(
                reportView.id,
                reportView.kind,
              );
              expect(
                (run.start, run.end),
                period.resolve(today),
                reason: key.wire,
              );
            }
            return '${keys.length} periods';
          },
        );

        await step('the screen settings come back as saved', () async {
          final t = ReportTarget.from(
            const ExploreDefinition(
              period: PresetPeriod(PeriodPreset.lastMonth),
              measures: [api.MeasureKey.netSales],
              dimensions: [api.DimensionKey.facility],
              view: ExploreView.table,
              showOthers: false,
            ),
            today: today,
            scope: wide,
          )!;
          final v = await save(admin, t, 'settings');
          final renamed = await admin.views.updateView(
            v.id,
            name: 'qa092 live settings 2 $stamp',
          );
          expect(renamed.presentation, {'show': 'table', 'others': '0'});
          expect(renamed.problem, isNull);
          final uri = SavedViewTarget.openUri(
            renamed,
            await admin.views.runView(v.id, v.kind),
            today,
          );
          expect(uri.queryParameters['show'], 'table');
          expect(uri.queryParameters['others'], '0');
          return '$uri';
        });

        // ---- Refusals ----------------------------------------------------
        await step('a taken name is refused 409', () async {
          final e = await _refused(
            () => admin.views.createView(
              report.kind,
              report.definition,
              SavedViewDraft(name: reportView.name, period: report.period),
            ),
          );
          expect(e?.problem?.codeName, 'resource.already_exists');
          return null;
        });

        await step('an invalid definition is analytics.view_invalid', () async {
          final e = await _refused(
            () => admin.views.createView(
              SavedViewKind.report,
              {
                'measures': ['not_a_measure'],
              },
              SavedViewDraft(
                name: 'qa092 live invalid $stamp',
                period: report.period,
              ),
            ),
          );
          expect(e?.problem?.codeName, 'analytics.view_invalid');
          return '${e?.problem?.params['key']}';
        });

        ScheduleDraft draft({
          ScheduleCadence cadence = ScheduleCadence.weekly,
          ScheduleFormat format = ScheduleFormat.pdf,
          List<String> recipients = const [],
        }) => ScheduleDraft(
          cadence: cadence,
          weekdays: cadence == ScheduleCadence.weekly ? const [1, 4] : const [],
          monthDay: cadence == ScheduleCadence.monthly ? 31 : null,
          time: (hour: 8, minute: 0),
          format: format,
          subject: 'qa092 live $stamp',
          recipients: recipients,
          enabled: false,
        );

        await step('a Tablero schedule in XLSX is refused', () async {
          final e = await _refused(
            () => admin.views.createSchedule(
              dashboardView.id,
              draft(format: ScheduleFormat.xlsx),
            ),
          );
          expect(e?.problem?.codeName, 'analytics.export_source_invalid');
          return null;
        });

        await step(
          'an ineligible recipient names the user and family',
          () async {
            final e = await _refused(
              () => admin.views.createSchedule(
                reportView.id,
                draft(recipients: const [_noAccess]),
              ),
            );
            if (e?.problem?.codeName == 'analytics.recipient_unknown' ||
                _status(e) == 404) {
              throw _Skip('$_noAccess is absent');
            }
            expect(e?.problem?.codeName, 'analytics.recipient_ineligible');
            expect(e?.problem?.params['user'], _noAccess);
            expect(e?.problem?.params['family'], isNotNull);
            return '${e?.problem?.params['family']}';
          },
        );

        // ---- Schedules ---------------------------------------------------
        await step(
          'weekly and monthly-31 schedules; enabled sticks; no sends',
          () async {
            final weekly = await admin.views.createSchedule(
              reportView.id,
              draft(),
            );
            final monthly = await admin.views.createSchedule(
              reportView.id,
              draft(cadence: ScheduleCadence.monthly),
            );
            expect(monthly.monthDay, 31);
            await admin.views.updateSchedule(
              weekly.id,
              const ScheduleChanges(enabled: true),
            );
            final listed = {
              for (final s in await admin.views.listSchedules()) s.id: s,
            };
            expect(listed[weekly.id]!.enabled, isTrue);
            expect(listed[monthly.id]!.enabled, isFalse);
            final sends = await admin.views.listSends(weekly.id);
            expect(sends.total, 0);
            expect(listed[weekly.id]!.lastSend, isNull);
            expect(listed[weekly.id]!.viewName, reportView.name);
            expect(listed[weekly.id]!.owner, admin.userId);
            await admin.views.updateSchedule(
              weekly.id,
              const ScheduleChanges(enabled: false),
            );
            return 'weekly next ${listed[weekly.id]!.nextRunAt}, '
                'monthly next ${listed[monthly.id]!.nextRunAt}';
          },
        );

        await step('deleting a view deletes its schedules', () async {
          final v = await save(admin, report, 'delete');
          final s = await admin.views.createSchedule(v.id, draft());
          await admin.views.deleteView(v.id);
          made.removeWhere((m) => m.$2 == v.id);
          final ids = {for (final x in await admin.views.listSchedules()) x.id};
          expect(ids, isNot(contains(s.id)));
          return null;
        });

        // ---- A non-administrator ----------------------------------------
        final sales = _salesUser == '' || _salesPassword == ''
            ? null
            : await _signIn(_salesUser, _salesPassword);
        await step('qa085salesdetail: no user list, a shared view to open '
            'but not change, its own view and schedule', () async {
          if (sales == null) throw _Skip('qa085salesdetail is absent');
          final users = await _refused(() => sales.users.list());
          expect(_status(users), 403);
          final shared = await save(
            admin,
            report,
            'shared',
            sharedWith: [sales.userId],
          );
          final theirs = {for (final v in await sales.views.listViews()) v.id};
          expect(theirs, contains(shared.id));
          final patch = await _refused(
            () => sales.views.updateView(shared.id, name: 'qa092 x $stamp'),
          );
          expect(patch, isNotNull);
          final own = await save(sales, report, 'own');
          final s = await sales.views.createSchedule(own.id, draft());
          expect(s.recipients, isEmpty);
          final offered = await sales.views.listRecipients(own.id);
          final ids = {for (final u in offered) u.id};
          expect(ids, isNotEmpty);
          final none = await sales.views.listRecipients(
            own.id,
            search: _noAccess,
          );
          expect(none, isEmpty);
          // Admin sees whose schedule it is.
          final seen = (await admin.views.listSchedules()).firstWhere(
            (x) => x.id == s.id,
          );
          expect(seen.owner, sales.userId);
          expect(seen.viewName, own.name);
          return 'PATCH refused ${_status(patch)}';
        });
      } finally {
        for (final (who, id) in made.reversed) {
          await _refused(() => who.views.deleteView(id));
        }
      }

      // ---- Report ---------------------------------------------------------
      final out = StringBuffer('\n== Saved views live run ==\n');
      for (final s in steps) {
        out.writeln(
          '${s.status.padRight(4)}  ${s.name}'
          '${s.detail.isEmpty ? '' : '  [${s.detail.split('\n').first}]'}',
        );
      }
      out.writeln(
        'pass ${steps.where((s) => s.status == 'PASS').length}, '
        'skip ${steps.where((s) => s.status == 'SKIP').length}, '
        'fail ${steps.where((s) => s.status == 'FAIL').length}',
      );
      // ignore: avoid_print
      print(out);
      final failed = steps.where((s) => s.status == 'FAIL').toList();
      expect(
        failed,
        isEmpty,
        reason: [
          for (final f in failed) '${f.name}: ${f.detail}',
        ].join('\n---\n'),
      );
    },
    skip: _canRun ? null : 'needs --dart-define=MBE_POS_USERNAME/PASSWORD',
    timeout: const Timeout(Duration(minutes: 10)),
  );
}
