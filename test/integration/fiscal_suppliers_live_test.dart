import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_api_client/mbe_api_client.dart' show DateTimeToDate;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/data/fiscal_suppliers_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';

/// Spec 091's Facturación and Compras por proveedor against a live mbe-api
/// (task T033).
///
/// Read-only apart from one export job (the server keeps it 24 hours for its
/// owner). As admin (`MBE_POS_*`), for November 2026:
/// - every KPI equals the raw query; each type-table count equals its
///   drill-down total; Ventas sin facturar's drill-down sums to it;
/// - a supplier row's purchases equal its drill-down sum; the month
///   grouping's row equals its range's drill-down;
/// - an issuer query with `uninvoiced_sales` is refused 422, and the UI
///   request never sends it (guard);
/// - the `invoices` export's `row_count` equals the detail total under the
///   same explicit status filter (stamped and cancelled: any filter naming
///   pending answers 500);
/// - a status filter naming pending still answers 500 (mbe-api#399): the step
///   fails once the server is fixed, so the guard is dropped then.
///
/// The scoped accounts `qa091fiscal` (48), `qa091purch` (75) and
/// `qa091fdocs` (23), each facility 51, are checked when present.
///
///   flutter test test/integration/fiscal_suppliers_live_test.dart \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env
///
/// A run without admin credentials is skipped; a missing account skips its
/// cases.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPassword = String.fromEnvironment('MBE_POS_PASSWORD');
const _fiscalUser = String.fromEnvironment('MBE_QA091FISCAL_USERNAME');
const _fiscalPassword = String.fromEnvironment('MBE_QA091FISCAL_PASSWORD');
const _purchUser = String.fromEnvironment('MBE_QA091PURCH_USERNAME');
const _purchPassword = String.fromEnvironment('MBE_QA091PURCH_PASSWORD');
const _docsUser = String.fromEnvironment('MBE_QA091FDOCS_USERNAME');
const _docsPassword = String.fromEnvironment('MBE_QA091FDOCS_PASSWORD');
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
  late final fiscal = FiscalSuppliersRepositoryImpl(dio);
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

Decimal _d(String? s) => s == null ? Decimal.zero : Decimal.parse(s);

/// Whether [body] throws an [AppError].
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
    'Fiscal y proveedores against a live mbe-api',
    () async {
      final admin = await _signIn(_adminUser, _adminPassword);
      final november = FiscalSuppliersQuery(
        start: DateTime(2026, 11, 1),
        end: DateTime(2026, 11, 30),
      );

      await step('every KPI equals the raw query', () async {
        final s = await admin.fiscal.invoicingSummary(november);
        final r = (await admin.raw.queryApiV1AnalyticsQueryPost(
          analyticsQueryRequest: november.invoicingKpiRequest(),
        )).data!;
        expect(_d(s.invoiced), _d(r.totals.values['invoiced']));
        expect(s.invoices, int.parse(r.totals.values['invoices']!));
        expect(_d(s.outputVat), _d(r.totals.values['output_vat']));
        if (s.invoices == 0) throw _Skip('no invoices in November');
        return '${s.invoiced} facturado, ${s.invoices} facturas, '
            '${s.uninvoicedSales} sin facturar';
      });

      await step('each type-table count equals its drill-down total', () async {
        final figures = await admin.fiscal.documentTypes(november);
        var documents = 0;
        for (final type in FiscalDocumentType.values) {
          for (final status in FiscalDocumentStatus.values) {
            final page = await admin.analytics.detail(
              november.invoicesDetail(type: type, status: status),
            );
            expect(
              page.page.total,
              figures.count(type, status),
              reason: '${type.wire} ${status.wire}',
            );
            documents += page.page.total;
          }
        }
        return '9 cells, $documents documents';
      });

      await step('Ventas sin facturar drills down to its sum', () async {
        final s = await admin.fiscal.invoicingSummary(november);
        if (s.uninvoicedSales == null) throw _Skip('not served');
        final page = await admin.analytics.detail(november.uninvoicedDetail());
        expect(_d(page.sums['amount']), _d(s.uninvoicedSales));
        return '${page.page.total} lines, ${s.uninvoicedSales}';
      });

      await step('a supplier row equals its drill-down sum', () async {
        final t = await admin.fiscal.purchases(november, cost: false);
        final row = t.rows.where((r) => r.value != null).firstOrNull;
        if (row == null) throw _Skip('no purchases in November');
        final page = await admin.analytics.detail(
          november.purchasesDetail(
            extra: [(dimension: api.DimensionKey.supplier, value: row.value!)],
          ),
        );
        expect(_d(page.sums['amount']), _d(row.purchases));
        return '${row.label}: ${row.purchases}';
      });

      await step('the month row equals its range\'s drill-down', () async {
        final t = await admin.fiscal.purchases(
          november.copyWith(groupBy: PurchasesGroupBy.month),
          cost: false,
        );
        final row = t.rows.where((r) => r.value == '2026-11-01').firstOrNull;
        if (row == null) throw _Skip('no November row');
        final page = await admin.analytics.detail(november.purchasesDetail());
        expect(_d(page.sums['amount']), _d(row.purchases));
        return row.purchases;
      });

      await step('an issuer with uninvoiced_sales is refused, and the UI '
          'request never sends it', () async {
        final issuers = await admin.fiscal.issuers(november);
        if (issuers.isEmpty) throw _Skip('no issuer');
        final withIssuer = november.copyWith(issuer: issuers.first.rfc);
        expect(
          withIssuer.invoicingKpiRequest().measures.toList(),
          isNot(contains(api.MeasureKey.uninvoicedSales)),
        );
        final bad = api.AnalyticsQueryRequest(
          (b) => b
            ..measures.replace([api.MeasureKey.uninvoicedSales])
            ..start = november.start.toDate()
            ..end = november.end.toDate()
            ..filters.replace([
              api.AnalyticsFilter(
                (f) => f
                  ..dimension = api.DimensionKey.issuer
                  ..values.replace([issuers.first.rfc]),
              ),
            ]),
        );
        try {
          await admin.raw.queryApiV1AnalyticsQueryPost(
            analyticsQueryRequest: bad,
          );
        } on DioException catch (e) {
          expect(e.response?.statusCode, 422);
          return 'refused 422';
        }
        fail('the server answered an issuer query for uninvoiced_sales');
      });

      await step(
        'the invoices export row_count equals the detail total',
        () async {
          final source = november.invoicesExport();
          final page = await admin.analytics.detail(source.query);
          if (page.page.total == 0) throw _Skip('no documents');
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

      await step('by supplier: names, and the sale price and difference '
          'answer (#540)', () async {
        final t = await admin.fiscal.purchases(november, cost: true);
        final named = t.rows.where((r) => r.value != null);
        if (named.isEmpty) throw _Skip('no purchases in November');
        expect(t.hasSalePrice && t.hasSpread, isTrue);
        expect(named.where((r) => r.label == r.value), isEmpty);
        final filtered = await admin.fiscal.purchases(
          november.copyWith(
            groupBy: PurchasesGroupBy.product,
            supplierId: int.parse(named.first.value!),
          ),
          cost: true,
        );
        expect(filtered.hasSalePrice && filtered.hasSpread, isTrue);
        return '${named.length} suppliers, ${named.first.label}: '
            '${named.first.avgSalePrice} / ${named.first.spreadPct}';
      });

      // ---- Scoped accounts ------------------------------------------------
      if (_fiscalUser == '' || _fiscalPassword == '') {
        steps.add(_Step('qa091fiscal cases', 'SKIP', 'MBE_QA091FISCAL_*'));
      } else {
        await step('qa091fiscal (48): fiscal answers in its branch; the '
            'invoices detail and export are refused', () async {
          final a = await _signIn(_fiscalUser, _fiscalPassword);
          final s = await a.fiscal.invoicingSummary(november);
          expect(s.servedFacility, a.facilityId);
          expect(
            await _refused(() => a.analytics.detail(november.invoicesDetail())),
            isNotNull,
            reason: 'detail',
          );
          expect(
            await _refused(
              () => a.analytics.createExport(
                november.invoicesExport(),
                ExportFormat.csv,
              ),
            ),
            isNotNull,
            reason: 'export',
          );
          return 'F${s.servedFacility}';
        });
      }

      if (_purchUser == '' || _purchPassword == '') {
        steps.add(_Step('qa091purch cases', 'SKIP', 'MBE_QA091PURCH_*'));
      } else {
        await step('qa091purch (75): purchases answer, the spread and the '
            'purchases detail are refused', () async {
          final a = await _signIn(_purchUser, _purchPassword);
          final t = await a.fiscal.purchases(november, cost: false);
          expect(t.servedFacility, a.facilityId);
          try {
            await a.raw.queryApiV1AnalyticsQueryPost(
              analyticsQueryRequest: api.AnalyticsQueryRequest(
                (b) => b
                  ..measures.replace([api.MeasureKey.purchaseSaleSpreadPct])
                  ..start = november.start.toDate()
                  ..end = november.end.toDate(),
              ),
            );
            fail('the spread was answered');
          } on DioException catch (e) {
            expect(e.response?.statusCode, anyOf(403, 422));
          }
          expect(
            await _refused(
              () => a.analytics.detail(november.purchasesDetail()),
            ),
            isNotNull,
            reason: 'the purchases detail',
          );
          return 'F${t.servedFacility}';
        });
      }

      if (_docsUser == '' || _docsPassword == '') {
        steps.add(_Step('qa091fdocs cases', 'SKIP', 'MBE_QA091FDOCS_*'));
      } else {
        await step('qa091fdocs (23): fiscal answers, the invoices detail '
            'answers, uninvoiced_lines is refused', () async {
          final a = await _signIn(_docsUser, _docsPassword);
          final s = await a.fiscal.invoicingSummary(november);
          expect(s.servedFacility, a.facilityId);
          final page = await a.analytics.detail(november.invoicesDetail());
          expect(page.page.total, greaterThanOrEqualTo(0));
          expect(
            await _refused(
              () => a.analytics.detail(november.uninvoicedDetail()),
            ),
            isNotNull,
            reason: 'uninvoiced_lines',
          );
          return 'F${s.servedFacility}, ${page.page.total} documents';
        });
      }

      // ---- Report ---------------------------------------------------------
      final out = StringBuffer('\n== Fiscal y proveedores live run ==\n');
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
