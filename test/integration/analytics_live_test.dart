import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/detail_providers.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';

/// Spec 085's calls against a live mbe-api (quickstart.md, task T036).
///
/// Read-only apart from one small XLSX export, for "Este mes" (the 1st of
/// this month to today, previous-period comparison):
/// - as admin (`MBE_POS_*`), every held family's dashboard answers (an empty
///   family is allowed);
/// - for admin, `qa085payments` (`MBE_QA085PAY_*`, 33 only) and
///   `qa085salesnocost` (`MBE_QA085SALES_*`, 34 only), `heldFamilies` against
///   what the server returns per family: a held family answers, one not held
///   is refused or empty (research R3's mirror);
/// - the no-cost account's sales KPIs carry no cost or margin figure;
/// - every admin alert with a `detail`: the detail's `total` equals the
///   alert's `count`, and its `amount` equals `sums.amount`, or `sums.value`
///   for a stock detail, which sums stock value rather than an amount (SC-005);
/// - a limited account's detail has no `cost` key in `sums` (SC-002); of the
///   limited accounts only `qa085salesdetail` (`MBE_QA085SALESDETAIL_*`, 34
///   and 7, no cost) may open one;
/// - one XLSX export of the admin detail with the fewest rows, polled to
///   `ready` and downloaded: non-empty bytes starting with 'PK'.
///
///   flutter test test/integration/analytics_live_test.dart \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env
///
/// A run without credentials is skipped, like the other live tests.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPassword = String.fromEnvironment('MBE_POS_PASSWORD');
const _payUser = String.fromEnvironment('MBE_QA085PAY_USERNAME');
const _payPassword = String.fromEnvironment('MBE_QA085PAY_PASSWORD');
const _salesUser = String.fromEnvironment('MBE_QA085SALES_USERNAME');
const _salesPassword = String.fromEnvironment('MBE_QA085SALES_PASSWORD');
const _salesDetailUser = String.fromEnvironment(
  'MBE_QA085SALESDETAIL_USERNAME',
);
const _salesDetailPassword = String.fromEnvironment(
  'MBE_QA085SALESDETAIL_PASSWORD',
);
const _canRun = _adminUser != '' && _adminPassword != '';

class _Step {
  _Step(this.name, this.ok, this.detail);
  final String name;
  final bool ok;
  final String detail;
}

/// A signed-in account: its repository and the app's own access check.
class _Account {
  _Account(this.label, this.repo, this.access);
  final String label;
  final AnalyticsRepositoryImpl repo;
  final AccessControlService access;
}

/// One family's answer for one account: the dashboard, or the refusal.
class _Answer {
  _Answer(this.dashboard, this.error);
  final FamilyDashboard? dashboard;
  final AppError? error;

  String get describe {
    if (error != null) return 'refused (${_code(error!) ?? error.runtimeType})';
    final d = dashboard!;
    return '${d.kpis.length} kpi, ${d.series.length} series, '
        '${d.alerts.length} alert';
  }
}

String? _code(Object e) => e is AppError ? e.problem?.codeName : null;

Future<_Account> _signIn(String label, String user, String password) async {
  final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
  final auth = AuthRepositoryImpl(dio);
  final token = await auth.login(username: user, password: password);
  dio.options.headers['Authorization'] = 'Bearer $token';
  final me = await auth.me();
  return _Account(
    label,
    AnalyticsRepositoryImpl(dio),
    AccessControlService(AuthState.authenticated(token: token, user: me)),
  );
}

void main() {
  final steps = <_Step>[];

  Future<void> step(String name, Future<String?> Function() body) async {
    try {
      final note = await body();
      steps.add(_Step(name, true, note ?? ''));
    } on Object catch (e, st) {
      steps.add(_Step(name, false, '$e\n$st'));
    }
  }

  void skipped(String name, String why) =>
      steps.add(_Step(name, true, 'SKIPPED: $why'));

  test(
    'Análisis › Tablero against a live mbe-api',
    () async {
      final now = DateTime.now();
      final request = DashboardRequest(
        start: DateTime(now.year, now.month),
        end: DateTime(now.year, now.month, now.day),
        comparison: DashboardComparison.previousPeriod,
      );

      final accounts = <_Account>[
        await _signIn('admin', _adminUser, _adminPassword),
        if (_payUser != '')
          await _signIn('qa085payments', _payUser, _payPassword),
        if (_salesUser != '')
          await _signIn('qa085salesnocost', _salesUser, _salesPassword),
      ];
      if (_payUser == '') skipped('qa085payments', 'MBE_QA085PAY_* not set');
      if (_salesUser == '') {
        skipped('qa085salesnocost', 'MBE_QA085SALES_* not set');
      }

      // Every family for every account, so held and not-held both show.
      final answers = <String, Map<AnalyticsFamily, _Answer>>{};
      for (final a in accounts) {
        answers[a.label] = {
          for (final f in AnalyticsFamily.values)
            f: await a.repo
                .familyDashboard(request, f)
                .then<_Answer>((d) => _Answer(d, null))
                .catchError((Object e) => _Answer(null, e as AppError)),
        };
      }

      // ---- Admin: every family answers ----
      final admin = accounts.first;
      await step('admin: every held family answers', () async {
        final held = heldFamilies(admin.access);
        expect(held, AnalyticsFamily.values);
        final failed = [
          for (final f in held)
            if (answers['admin']![f]!.error != null) f.name,
        ];
        expect(failed, isEmpty, reason: 'families refused: $failed');
        return [
          for (final f in held) '${f.name}: ${answers['admin']![f]!.describe}',
        ].join('; ');
      });

      // Server facts: payables only `payables_overdue`, no KPIs or series.
      await step('admin: payables sends at most payables_overdue', () async {
        final d = answers['admin']![AnalyticsFamily.payables]!.dashboard!;
        expect(d.kpis, isEmpty);
        expect(d.series, isEmpty);
        expect(
          d.alerts.map((a) => a.key).toSet().difference({'payables_overdue'}),
          isEmpty,
        );
        return 'alerts ${d.alerts.map((a) => a.key).toList()}';
      });

      // ---- heldFamilies against the server, per account ----
      for (final a in accounts) {
        await step('${a.label}: heldFamilies matches the server', () async {
          final held = heldFamilies(a.access);
          final mismatches = <String>[];
          for (final f in AnalyticsFamily.values) {
            final ans = answers[a.label]![f]!;
            if (held.contains(f)) {
              if (ans.error != null) {
                mismatches.add('${f.name} held but ${ans.describe}');
              }
            } else if (ans.error == null && !ans.dashboard!.isEmpty) {
              mismatches.add('${f.name} not held but ${ans.describe}');
            }
          }
          expect(mismatches, isEmpty, reason: mismatches.join('; '));
          return 'held ${held.map((f) => f.name).toList()}, cost '
              '${holdsCost(a.access)}; '
              '${[for (final f in AnalyticsFamily.values) '${f.name}: ${answers[a.label]![f]!.describe}'].join('; ')}';
        });
      }

      final pay = accounts.where((a) => a.label == 'qa085payments').firstOrNull;
      if (pay != null) {
        await step('qa085payments: Cobranza tiles and nothing else', () async {
          expect(heldFamilies(pay.access), [AnalyticsFamily.payments]);
          expect(holdsCost(pay.access), isFalse);
          final withTiles = [
            for (final f in AnalyticsFamily.values)
              if (answers[pay.label]![f]!.dashboard?.hasSection ?? false)
                f.name,
          ];
          // An empty family is allowed, so Cobranza may have no tiles.
          expect(withTiles.toSet().difference({'payments'}), isEmpty);
          return 'families with tiles: $withTiles';
        });
      }

      final sales = accounts
          .where((a) => a.label == 'qa085salesnocost')
          .firstOrNull;
      if (sales != null) {
        await step('qa085salesnocost: sales without cost figures', () async {
          expect(heldFamilies(sales.access), [AnalyticsFamily.sales]);
          expect(holdsCost(sales.access), isFalse);
          final d = answers[sales.label]![AnalyticsFamily.sales]!.dashboard!;
          final adminKpis = answers['admin']![AnalyticsFamily.sales]!
              .dashboard!
              .kpis
              .map((k) => k.key)
              .toList();
          final keys = d.kpis.map((k) => k.key).toList();
          final costly = [
            for (final k in keys)
              if (k.contains('cost') || k.contains('margin')) k,
          ];
          expect(costly, isEmpty);
          return 'kpis $keys (admin: $adminKpis); alerts '
              '${d.alerts.map((a) => a.key).toList()}';
        });
      }

      // ---- Admin alerts: detail total = count, sums.amount = amount ----
      final adminAlerts = [
        for (final f in AnalyticsFamily.values)
          ...?answers['admin']![f]!.dashboard?.alerts,
      ].where((a) => a.detail != null).toList();
      final detailTotals = <AlertFigure, int>{};

      if (adminAlerts.isEmpty) {
        skipped('detail equals its alert', 'admin has no alert with a detail');
      }
      for (final alert in adminAlerts) {
        await step('detail of ${alert.key} equals the alert', () async {
          final page = await admin.repo.detail(detailQueryForAlert(alert)!);
          detailTotals[alert] = page.page.total;
          final sumKey = alert.detail!.kind == api.DetailKind.stock
              ? 'value'
              : 'amount';
          final sum = page.sums[sumKey];
          final note =
              'count ${alert.count} vs total ${page.page.total}; amount '
              '${alert.amount} vs sums.$sumKey $sum; sums '
              '${page.sums}';
          expect(page.page.total, alert.count, reason: note);
          // A count-only alert (stock_outs, below_reorder, uncosted_stock)
          // has no amount; its detail may still sum a stock value.
          if (alert.amount != null) {
            expect(sum, isNotNull, reason: note);
            expect(
              Decimal.parse(sum!),
              Decimal.parse(alert.amount!),
              reason: note,
            );
          }
          return note;
        });
      }

      // ---- A limited account's detail has no cost ----
      final salesDetail = _salesDetailUser == ''
          ? null
          : await _signIn(
              'qa085salesdetail',
              _salesDetailUser,
              _salesDetailPassword,
            );
      if (salesDetail == null) {
        skipped('qa085salesdetail', 'MBE_QA085SALESDETAIL_* not set');
      }
      final limited = [?pay, ?sales, ?salesDetail];
      final limitedAlerts = <(_Account, AlertFigure)>[
        for (final a in limited)
          for (final f in AnalyticsFamily.values)
            for (final alert
                in answers[a.label]?[f]?.dashboard?.alerts ??
                    const <AlertFigure>[])
              if (alert.detail != null) (a, alert),
      ];
      if (limited.isEmpty) {
        skipped('limited detail has no cost', 'no limited account set');
      } else {
        await step('limited account: detail sums have no cost', () async {
          // The limited accounts' own alerts first; then admin's details
          // read as each limited account, so a detail is tried even when the
          // limited dashboards fired no alert.
          final tries = <(_Account, AlertFigure)>[
            ...limitedAlerts,
            for (final a in limited)
              for (final alert in adminAlerts) (a, alert),
          ];
          final notes = <String>[];
          var read = 0;
          for (final (a, alert) in tries) {
            try {
              final page = await a.repo.detail(detailQueryForAlert(alert)!);
              read++;
              notes.add(
                '${a.label}/${alert.key}: total ${page.page.total}, sums '
                '${page.sums.keys.toList()}',
              );
              expect(
                page.sums.containsKey('cost'),
                isFalse,
                reason: notes.last,
              );
              expect(
                page.sums.containsKey('margin'),
                isFalse,
                reason: notes.last,
              );
            } on AppError catch (e) {
              notes.add(
                '${a.label}/${alert.key}: refused '
                '(${_code(e) ?? e.runtimeType})',
              );
            }
          }
          expect(
            read,
            greaterThan(0),
            reason:
                'no limited account could read any detail: '
                '${notes.join('; ')}',
          );
          return notes.join('; ');
        });
      }

      // ---- One small XLSX export ----
      final exportable = detailTotals.entries.where((e) => e.value > 0).toList()
        ..sort((a, b) => a.value.compareTo(b.value));
      if (exportable.isEmpty) {
        skipped('XLSX export', 'no admin detail with rows');
      } else {
        final alert = exportable.first.key;
        await step('XLSX export of ${alert.key} downloads', () async {
          var job = await admin.repo.createExport(
            DetailExportSource(detailQueryForAlert(alert)!),
            ExportFormat.xlsx,
          );
          final deadline = DateTime.now().add(const Duration(minutes: 2));
          while (job.status != ExportJobStatus.ready) {
            expect(job.status, isNot(ExportJobStatus.failed));
            if (DateTime.now().isAfter(deadline)) {
              fail('export ${job.id} still ${job.status.name} after 2 min');
            }
            await Future<void>.delayed(const Duration(seconds: 1));
            job = await admin.repo.exportStatus(job.id);
          }
          final bytes = await admin.repo.downloadExport(job.id);
          expect(bytes, isNotEmpty);
          expect(bytes.take(2).toList(), 'PK'.codeUnits);
          return 'export ${job.id}: ${exportable.first.value} detail rows, '
              'rowCount ${job.rowCount}, ${bytes.length} bytes, expires '
              '${job.expiryTime}';
        });
      }

      // ---- Report ----
      final out = StringBuffer('\n== Análisis live run ==\n');
      for (final s in steps) {
        out.writeln(
          '${s.ok ? 'PASS' : 'FAIL'}  ${s.name}'
          '${s.detail.isEmpty ? '' : '  [${s.detail.split('\n').first}]'}',
        );
      }
      // ignore: avoid_print
      print(out);
      final failed = steps.where((s) => !s.ok).toList();
      expect(
        failed,
        isEmpty,
        reason: [
          for (final f in failed) '${f.name}: ${f.detail}',
        ].join('\n---\n'),
      );
    },
    skip: _canRun ? null : 'needs --dart-define=MBE_POS_USERNAME/PASSWORD',
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
