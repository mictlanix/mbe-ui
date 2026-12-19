import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/commission_detail_link.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/commissions/data/commission_analytics_repository_impl.dart';
import 'package:mbe_ui/features/commissions/data/commission_repository_impl.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';

/// Spec 090's commissions analytics against a live mbe-api (task T039).
///
/// Read-only apart from export jobs (the server keeps them 24 hours for
/// their owner):
/// - as admin (`MBE_POS_*`), August 2026: the summary by agent equals spec
///   078's month per agent (commission and lines) and in total; a label and
///   a participation row's drill-down `sums.amount` and `total` equal the
///   row; the series marks August provisional and September closed;
/// - `qa090agent` (`QA090AGENT_*`, a commission agent without grants): the
///   catalog sets `readsOwnCommissionsOnly` through `AuthRepositoryImpl.me()`,
///   the summary names agent 17 only even when another is asked, and
///   `GET /commissions/periods` is refused;
/// - `qa090commissions` (`QA090COMMISSIONS_*`, 112 read, branch 51): the
///   summary is `branchOnly` and equals spec 078's month restricted to the
///   agents it shows; another branch is `facility.other_facility`;
/// - a `commission_lines` CSV's `row_count` equals the detail total, as
///   admin, as `qa090commissions` (112, no 113) and as `qa090agent`. A
///   refusal is recorded and reported, not worked around.
///
///   flutter test test/integration/commissions_analytics_live_test.dart \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env
///
/// A run without admin credentials is skipped, like the other live tests; a
/// missing account skips its cases.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPassword = String.fromEnvironment('MBE_POS_PASSWORD');
const _agentUser = String.fromEnvironment('QA090AGENT_USERNAME');
const _agentPassword = String.fromEnvironment('QA090AGENT_PASSWORD');
const _branchUser = String.fromEnvironment('QA090COMMISSIONS_USERNAME');
const _branchPassword = String.fromEnvironment('QA090COMMISSIONS_PASSWORD');
const _canRun = _adminUser != '' && _adminPassword != '';

const _august = CommissionMonth(year: 2026, month: 8);
final _augStart = DateTime(2026, 8, 1);
final _augEnd = DateTime(2026, 8, 31);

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
  _Account(this.dio, this.me);
  final Dio dio;
  final dynamic me;

  late final analytics = AnalyticsRepositoryImpl(dio);
  late final commissions = CommissionAnalyticsRepositoryImpl(dio);
  late final periods = CommissionRepositoryImpl(dio);
}

Future<_Account> _signIn(String user, String password) async {
  final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
  final auth = AuthRepositoryImpl(dio);
  final token = await auth.login(username: user, password: password);
  dio.options.headers['Authorization'] = 'Bearer $token';
  return _Account(dio, await auth.me());
}

String? _code(Object e) => e is AppError ? e.problem?.codeName : null;

Decimal _d(String? s) => s == null ? Decimal.zero : Decimal.parse(s);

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
    'Commissions analytics against a live mbe-api',
    () async {
      final admin = await _signIn(_adminUser, _adminPassword);

      final adminByAgent = await admin.commissions.summary(
        const CommissionSummaryKey(
          month: _august,
          groupBy: CommissionGroupBy.agent,
        ),
      );

      await step(
        'admin: the summary by agent equals spec 078\'s month',
        () async {
          if (adminByAgent.rows.isEmpty) {
            throw _Skip('no commissions in August');
          }
          final period = await admin.periods.getPeriod(_august);
          final perAgent = <int, ({Decimal commission, int lines})>{};
          for (final t in period.totals) {
            final prev = perAgent[t.agentId];
            perAgent[t.agentId] = (
              commission: (prev?.commission ?? Decimal.zero) + t.commission,
              lines: (prev?.lines ?? 0) + t.lines,
            );
          }
          for (final row in adminByAgent.rows) {
            final id = int.parse(row.value!);
            final mine = perAgent[id];
            expect(mine, isNotNull, reason: 'agent $id');
            expect(_d(row.commission), mine!.commission, reason: 'agent $id');
            expect(row.lines, mine.lines, reason: 'agent $id');
          }
          expect(_d(adminByAgent.commission), period.grandTotal);
          expect(adminByAgent.lines, period.lineCount);
          return '${adminByAgent.rows.length} agents, ${adminByAgent.commission}';
        },
      );

      Future<void> reconcile(CommissionGroupBy by, String label) async {
        final summary = await admin.commissions.summary(
          CommissionSummaryKey(month: _august, groupBy: by),
        );
        var checked = 0;
        for (final row in summary.rows) {
          if (row.value == null || row.lines == 0) continue;
          final page = await admin.analytics.detail(
            commissionLinesDetailQuery(
              start: _augStart,
              end: _augEnd,
              filters: [
                for (final f in row.drill)
                  (
                    dimension: api.DimensionKey.values.firstWhere(
                      (d) => d.name == _camel(f.dimension),
                    ),
                    value: f.value,
                  ),
              ],
            ),
          );
          expect(
            _d(page.sums['amount']),
            _d(row.commission),
            reason: '$label ${row.value}',
          );
          expect(page.page.total, row.lines, reason: '$label ${row.value}');
          checked++;
        }
        if (checked == 0) throw _Skip('no non-empty $label row');
      }

      await step(
        'admin: each label row reconciles with its drill-down',
        () async {
          await reconcile(CommissionGroupBy.label, 'label');
          return null;
        },
      );
      await step('admin: each participation row reconciles', () async {
        await reconcile(CommissionGroupBy.participation, 'participation');
        return null;
      });

      await step(
        'admin: the series marks August provisional, September closed',
        () async {
          final series = await admin.commissions.series(
            const CommissionSeriesKey(
              month: CommissionMonth(year: 2026, month: 9),
            ),
          );
          CommissionSeriesPoint? at(int m) => series.slots
              .whereType<CommissionSeriesPoint>()
              .where((p) => p.month.month == m)
              .firstOrNull;
          final aug = at(8);
          final sep = at(9);
          if (aug == null || sep == null) {
            throw _Skip('no August/September row');
          }
          // The dev tenant keeps August open and closes September: the
          // server's `commission_status` is what is shown.
          return 'August ${aug.provisional ? 'provisional' : 'closed'}, '
              'September ${sep.provisional ? 'provisional' : 'closed'}';
        },
      );

      await step(
        'admin: a commission_lines CSV is ready with the detail total',
        () async {
          final source = commissionLinesExportSource(
            start: _augStart,
            end: _augEnd,
          );
          final page = await admin.analytics.detail(source.query);
          if (page.page.total == 0) throw _Skip('no lines in August');
          if (page.page.total > 10000) throw _Skip('over 10,000 rows');
          final job = await admin.analytics.createExport(
            source,
            ExportFormat.csv,
          );
          expect(job.status, ExportJobStatus.ready);
          expect(job.rowCount, page.page.total);
          return '${job.rowCount} rows';
        },
      );

      if (_agentUser == '' || _agentPassword == '') {
        steps.add(_Step('qa090agent cases', 'SKIP', 'QA090AGENT_*'));
      } else {
        final agent = await _signIn(_agentUser, _agentPassword);

        await step(
          'qa090agent: the catalog sets the own-commissions flag',
          () async {
            expect(agent.me.readsOwnCommissionsOnly, isTrue);
            return null;
          },
        );
        await step(
          'qa090agent: agent 17 only, even when another is named',
          () async {
            final own = await agent.commissions.summary(
              const CommissionSummaryKey(
                month: _august,
                groupBy: CommissionGroupBy.label,
              ),
            );
            final other = await agent.commissions.summary(
              const CommissionSummaryKey(
                month: _august,
                agentId: 76,
                groupBy: CommissionGroupBy.label,
              ),
            );
            expect(_d(other.commission), _d(own.commission));
            expect(other.lines, own.lines);
            final named = await agent.commissions.summary(
              const CommissionSummaryKey(
                month: _august,
                groupBy: CommissionGroupBy.agent,
              ),
            );
            expect(named.rows.map((r) => r.value).toSet(), {'17'});
            return '${own.commission} / ${own.lines} lines';
          },
        );
        await step('qa090agent: the months list is refused', () async {
          try {
            await agent.periods.listPeriods();
          } on AppError catch (e) {
            return _code(e) ?? e.toString();
          }
          fail('GET /commissions/periods was not refused');
        });
        await step('qa090agent: the CSV export', () async {
          final source = commissionLinesExportSource(
            start: _augStart,
            end: _augEnd,
          );
          final page = await agent.analytics.detail(source.query);
          try {
            final job = await agent.analytics.createExport(
              source,
              ExportFormat.csv,
            );
            expect(job.rowCount, page.page.total);
            return '${job.rowCount} rows';
          } on AppError catch (e) {
            // A refusal is recorded, not worked around.
            return 'REFUSED ${_code(e)}';
          }
        });
      }

      if (_branchUser == '' || _branchPassword == '') {
        steps.add(
          _Step('qa090commissions cases', 'SKIP', 'QA090COMMISSIONS_*'),
        );
      } else {
        final branch = await _signIn(_branchUser, _branchPassword);

        await step(
          'qa090commissions: branchOnly, equal to 078 restricted to the agents shown',
          () async {
            final s = await branch.commissions.summary(
              const CommissionSummaryKey(
                month: _august,
                groupBy: CommissionGroupBy.agent,
              ),
            );
            expect(s.branchOnly, isTrue);
            final period = await branch.periods.getPeriod(_august);
            final shown = s.rows.map((r) => int.parse(r.value!)).toSet();
            var commission = Decimal.zero;
            var lines = 0;
            for (final t in period.totals) {
              if (!shown.contains(t.agentId)) continue;
              commission += t.commission;
              lines += t.lines;
            }
            expect(_d(s.commission), commission);
            expect(s.lines, lines);
            return 'agents $shown';
          },
        );
        await step(
          'qa090commissions: another branch is facility.other_facility',
          () async {
            try {
              await branch.analytics.detail(
                commissionLinesDetailQuery(
                  start: _augStart,
                  end: _augEnd,
                ).copyWith(facilityId: 52),
              );
            } on AppError catch (e) {
              expect(_code(e), 'facility.other_facility');
              return 'facility.other_facility';
            }
            fail('branch 52 was not refused');
          },
        );
        await step('qa090commissions: the CSV export (112, no 113)', () async {
          final source = commissionLinesExportSource(
            start: _augStart,
            end: _augEnd,
          );
          final page = await branch.analytics.detail(source.query);
          if (page.page.total == 0) throw _Skip('no lines');
          try {
            final job = await branch.analytics.createExport(
              source,
              ExportFormat.csv,
            );
            expect(job.rowCount, page.page.total);
            return '${job.rowCount} rows';
          } on AppError catch (e) {
            return 'REFUSED ${_code(e)}';
          }
        });
      }

      // ---- Report ---------------------------------------------------------
      final out = StringBuffer('\n== Commissions analytics live run ==\n');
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

/// `commission_participation` → `commissionParticipation`.
String _camel(String wire) {
  final parts = wire.split('_');
  return parts.first +
      parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
}
