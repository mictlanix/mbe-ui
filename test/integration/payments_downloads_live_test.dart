import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_api_client/mbe_api_client.dart' show DateTimeToDate;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/csv_download.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/payments_detail_link.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/payments_summary_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/payments_summary.dart';

/// Spec 089's Pagos summary, drill-down and CSV exports against a live
/// mbe-api (task T035).
///
/// Read-only apart from export jobs (the server keeps them 24 hours for
/// their owner):
/// - as admin (`MBE_POS_*`), for the period with payments the probe found
///   (March 2025, the admin's branch, or the last complete month): the
///   summary's totals equal a plain `payments`/`collected`/
///   `refunds_paid_out` query; each method row's `collected` detail has
///   `sums.amount` equal to its figure and `total` equal to its count; the
///   `paid_out` detail equals Reembolsos pagados;
/// - a CSV export of the payments detail (no flag) is ready with
///   `row_count` equal to the unflagged detail's `total`;
/// - `qa089downloads` (`MBE_QA089DL_*`, branch-scoped, 33 without 101):
///   asking for every branch answers for its own, so `branchOnly` is set;
/// - an unfiltered multi-day lines export by an account without 113 is
///   `auth.forbidden` (`MBE_QA085SALES_*`, if seeded).
///
///   flutter test test/integration/payments_downloads_live_test.dart \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env
///
/// Fixtures are discovered at run time. A run without admin credentials is
/// skipped, like the other live tests; a missing account skips its cases.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPassword = String.fromEnvironment('MBE_POS_PASSWORD');
const _dlUser = String.fromEnvironment('MBE_QA089DL_USERNAME');
const _dlPassword = String.fromEnvironment('MBE_QA089DL_PASSWORD');
const _salesUser = String.fromEnvironment('MBE_QA085SALES_USERNAME');
const _salesPassword = String.fromEnvironment('MBE_QA085SALES_PASSWORD');
const _canRun = _adminUser != '' && _adminPassword != '';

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
  _Account(this.dio, this.facilityId);
  final Dio dio;
  final int? facilityId;

  late final analytics = AnalyticsRepositoryImpl(dio);
  late final summary = PaymentsSummaryRepositoryImpl(dio);
  late final raw = api.AnalyticsApi(dio, appSerializers);
}

Future<_Account> _signIn(String user, String password) async {
  final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
  final auth = AuthRepositoryImpl(dio);
  final token = await auth.login(username: user, password: password);
  dio.options.headers['Authorization'] = 'Bearer $token';
  final me = await auth.me();
  return _Account(dio, me.settings?.facilityId);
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
    'Payments summary and CSV downloads against a live mbe-api',
    () async {
      final admin = await _signIn(_adminUser, _adminPassword);
      final now = DateTime.now();
      final lastMonthStart = DateTime(now.year, now.month - 1, 1);
      final lastMonthEnd = DateTime(now.year, now.month, 0);

      // The period: March 2025 in the admin's branch has hundreds of
      // payments on the dev tenant; elsewhere, the last complete month.
      PaymentsSummaryKey? key;
      PaymentsSummary? summary;
      for (final candidate in [
        PaymentsSummaryKey(
          start: DateTime(2025, 3, 1),
          end: DateTime(2025, 3, 31),
          facilityId: admin.facilityId,
        ),
        PaymentsSummaryKey(start: lastMonthStart, end: lastMonthEnd),
      ]) {
        final s = await admin.summary.summary(candidate);
        if ((s.payments ?? 0) > 0) {
          key = candidate;
          summary = s;
          break;
        }
      }

      await step('admin summary totals equal a plain query', () async {
        final k = key;
        final s = summary;
        if (k == null || s == null) throw _Skip('no payments found');
        final r = (await admin.raw.queryApiV1AnalyticsQueryPost(
          analyticsQueryRequest: api.AnalyticsQueryRequest(
            (b) => b
              ..measures.replace([
                api.MeasureKey.payments,
                api.MeasureKey.collected,
                api.MeasureKey.refundsPaidOut,
              ])
              ..start = k.start.toDate()
              ..end = k.end.toDate()
              ..facility = k.facilityId,
          ),
        )).data!;
        expect(s.payments, int.parse(r.totals.values['payments']!));
        expect(_d(s.collected), _d(r.totals.values['collected']));
        expect(_d(s.refundsPaidOut), _d(r.totals.values['refunds_paid_out']));
        return '${k.start}–${k.end} F${k.facilityId}: ${s.payments} pagos, '
            '${s.collected} cobrado';
      });

      await step('each method row reconciles with its drill-down', () async {
        final k = key;
        final s = summary;
        if (k == null || s == null) throw _Skip('no payments found');
        var checked = 0;
        for (final row in s.rows) {
          if (row.value.isEmpty || _d(row.collected) == Decimal.zero) continue;
          final q = paymentsDetailQuery(
            start: k.start,
            end: k.end,
            facilityId: k.facilityId,
            flag: api.DetailFlag.collected,
            row: (dimension: api.DimensionKey.paymentMethod, value: row.value),
          )!;
          final page = await admin.analytics.detail(q);
          expect(_d(page.sums['amount']), _d(row.collected), reason: row.value);
          expect(page.page.total, row.payments, reason: row.value);
          checked++;
        }
        if (checked == 0) throw _Skip('no non-zero method row');
        return '$checked rows';
      });

      await step('paid_out detail equals Reembolsos pagados', () async {
        final k = key;
        final s = summary;
        if (k == null || s == null) throw _Skip('no payments found');
        final page = await admin.analytics.detail(
          paymentsDetailQuery(
            start: k.start,
            end: k.end,
            facilityId: k.facilityId,
            flag: api.DetailFlag.paidOut,
          )!,
        );
        expect(_d(page.sums['amount']), _d(s.refundsPaidOut));
        return '${s.refundsPaidOut}';
      });

      await step('the Pagos CSV is ready with the detail total', () async {
        // One month at most, so the export is small and ready at once.
        final range = DownloadsRange(
          start: lastMonthStart,
          end: lastMonthEnd,
          facilityId: admin.facilityId,
        );
        final source = CsvFile.pagos.source(range);
        final page = await admin.analytics.detail(source.query);
        if (page.page.total == 0) throw _Skip('no payments last month');
        if (page.page.total > 10000) throw _Skip('over 10,000 rows');
        final job = await admin.analytics.createExport(
          source,
          ExportFormat.csv,
        );
        expect(job.status, ExportJobStatus.ready);
        expect(job.rowCount, page.page.total);
        // The unflagged export also matches Pagos' own source.
        expect(
          paymentsExportSource(
            start: range.start,
            end: range.end,
            facilityId: range.facilityId,
          ).query,
          source.query,
        );
        return '${job.rowCount} rows';
      });

      if (_dlUser == '' || _dlPassword == '') {
        steps.add(_Step('qa089downloads cases', 'SKIP', 'MBE_QA089DL_*'));
      } else {
        await step(
          'qa089downloads: every branch answers for its own',
          () async {
            final dl = await _signIn(_dlUser, _dlPassword);
            if (dl.facilityId == null) throw _Skip('no facility');
            final s = await dl.summary.summary(
              PaymentsSummaryKey(
                start: DateTime(2025, 3, 1),
                end: DateTime(2025, 3, 31),
                by: SummaryBy.facility,
              ),
            );
            expect(s.branchOnly, isTrue);
            expect(s.rows.map((r) => r.value).toSet(), {'${dl.facilityId}'});
            return 'F${dl.facilityId}';
          },
        );
      }

      if (_salesUser == '' || _salesPassword == '') {
        steps.add(_Step('no-113 refusal', 'SKIP', 'MBE_QA085SALES_*'));
      } else {
        await step('a bulk lines export without 113 is refused', () async {
          final sales = await _signIn(_salesUser, _salesPassword);
          try {
            await sales.analytics.createExport(
              CsvFile.ventas.source(
                DownloadsRange(start: lastMonthStart, end: lastMonthEnd),
              ),
              ExportFormat.csv,
            );
          } on AppError catch (e) {
            expect(_code(e), 'auth.forbidden');
            return 'auth.forbidden';
          }
          fail('the export was not refused');
        });
      }

      // ---- Report ---------------------------------------------------------
      final out = StringBuffer('\n== Payments and CSV downloads live run ==\n');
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
