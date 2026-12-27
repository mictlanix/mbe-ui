import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/domain/measure_detail.dart';
import 'package:mbe_ui/features/analytics/domain/ready_reports.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/family_section.dart'
    show dashboardExploreDefinition;
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';

/// Spec 086's Explorar and Reportes against a live mbe-api (task T034).
///
/// Read-only:
/// - as admin (`MBE_POS_*`), every Explorar entry of `kReadyReports` runs
///   over the last 180 days (this month may be empty; "Resumen de ventas por
///   mes" and the Clientes y cobranza reports keep their own periods: a
///   month-end balance, whole months for DSO and CEI), and the repository's
///   mapped result equals the raw JSON response: rows (matched by keys, as
///   aging ranges are reordered for display), cells, share, comparison,
///   change, change %, drill, Otros and totals (SC-002). A report that needs a customer or
///   salesperson gets the first value of an unfiltered query on that
///   dimension;
/// - a direct-sum measure's drill-down `sums` equal its row: `gross_sales`
///   by customer against the `lines` detail, `on_hand` and `stock_value` by
///   warehouse against the `stock` detail (SC-005);
/// - `qa085sales` (`MBE_QA085SALES_*`) has no sensitive measure and its
///   profit reports are not listed (SC-003);
/// - `qanoaccess` (`MBE_TEST_*`) gets an empty catalog or `auth.forbidden`.
///
///   flutter test test/integration/explore_live_test.dart \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env
///
/// A run without credentials is skipped, like the other live tests.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPassword = String.fromEnvironment('MBE_POS_PASSWORD');
const _salesUser = String.fromEnvironment('MBE_QA085SALES_USERNAME');
const _salesPassword = String.fromEnvironment('MBE_QA085SALES_PASSWORD');
const _noAccessUser = String.fromEnvironment('MBE_TEST_USERNAME');
const _noAccessPassword = String.fromEnvironment('MBE_TEST_PASSWORD');
const _canRun = _adminUser != '' && _adminPassword != '';

/// How many rows of a drill-down check are compared.
const _drillRows = 3;

class _Step {
  _Step(this.name, this.status, this.detail);
  final String name;
  final String status; // PASS, FAIL, SKIP
  final String detail;
}

class _Account {
  _Account(this.label, this.dio, this.repo, this.access);
  final String label;
  final Dio dio;
  final AnalyticsRepositoryImpl repo;
  final AccessControlService access;
}

Future<_Account> _signIn(String label, String user, String password) async {
  final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
  final auth = AuthRepositoryImpl(dio);
  final token = await auth.login(username: user, password: password);
  dio.options.headers['Authorization'] = 'Bearer $token';
  final me = await auth.me();
  return _Account(
    label,
    dio,
    AnalyticsRepositoryImpl(dio),
    AccessControlService(AuthState.authenticated(token: token, user: me)),
  );
}

/// Keeps the raw JSON of the last `POST /analytics/query` response, so the
/// repository's mapped result is compared with the very response it decoded
/// (a second request may differ: the server picks a label among products
/// whose brand differs only in case).
class _RawQueryCapture extends Interceptor {
  Map<String, dynamic>? last;

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler h) {
    if (response.requestOptions.path.endsWith('/analytics/query')) {
      final data = response.data;
      last = data is String
          ? jsonDecode(data) as Map<String, dynamic>
          : (data as Map).cast<String, dynamic>();
    }
    h.next(response);
  }
}

String? _str(Object? v) => v?.toString();

Map<String, String?> _strMap(Object? m) => {
  for (final e in (m as Map).entries) e.key as String: _str(e.value),
};

/// Every difference between the mapped [row] and the raw [json] row.
List<String> _rowDiffs(
  String where,
  ExploreRow row,
  Map<String, dynamic> json,
) {
  final out = <String>[];
  void cmp(String what, Object? got, Object? want) {
    if (got.toString() != want.toString()) {
      out.add('$where.$what: mapped $got, raw $want');
    }
  }

  final keys = (json['keys'] as List).cast<Map<String, dynamic>>();
  cmp(
    'keys',
    [for (final k in row.keys) '${wireOf(k.dimension)}=${k.value}/${k.label}'],
    [for (final k in keys) '${k['dimension']}=${k['value']}/${k['label']}'],
  );
  cmp('values', row.values, _strMap(json['values']));
  cmp('share', row.share, _strMap(json['share'] ?? const {}));
  for (final (what, got) in [
    ('comparison', row.comparison),
    ('change', row.change),
    ('change_pct', row.changePct),
  ]) {
    final raw = json[what];
    cmp(what, got, raw == null ? null : _strMap(raw));
  }
  final drill = (json['drill'] as List? ?? const []).cast<Map>();
  cmp(
    'drill',
    [for (final f in row.drill) '${wireOf(f.dimension)}:${f.values.toList()}'],
    [for (final f in drill) '${f['dimension']}:${f['values']}'],
  );
  return out;
}

/// Every difference between [result] and the raw response [json] (SC-002).
List<String> _resultDiffs(ExploreResult result, Map<String, dynamic> json) {
  final rows = (json['rows'] as List).cast<Map<String, dynamic>>();
  final out = <String>[];
  if (result.rows.length != rows.length) {
    out.add('row count: mapped ${result.rows.length}, raw ${rows.length}');
  }
  // Aging and due ranges are reordered for display (orderRangeRows), so a
  // row is compared with the raw row of the same keys.
  final byKeys = {
    for (final r in rows)
      [
        for (final k in (r['keys'] as List).cast<Map>())
          '${k['dimension']}=${k['value']}',
      ].join('|'): r,
  };
  for (var i = 0; i < result.rows.length; i++) {
    final row = result.rows[i];
    final key = [
      for (final k in row.keys) '${wireOf(k.dimension)}=${k.value}',
    ].join('|');
    final raw = byKeys[key];
    if (raw == null) {
      out.add('rows[$i]: no raw row keyed $key');
    } else {
      out.addAll(_rowDiffs('rows[$i]', row, raw));
    }
  }
  final others = json['others'] as Map<String, dynamic>?;
  if ((others == null) != (result.others == null)) {
    out.add('others: mapped ${result.others != null}, raw ${others != null}');
  } else if (others != null) {
    out.addAll(_rowDiffs('others', result.others!, others));
  }
  out.addAll(
    _rowDiffs('totals', result.totals, json['totals'] as Map<String, dynamic>),
  );
  if (result.overlapping != (json['overlapping'] ?? false)) {
    out.add(
      'overlapping: mapped ${result.overlapping}, raw '
      '${json['overlapping']}',
    );
  }
  return out;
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
    'Análisis › Explorar and Reportes against a live mbe-api',
    () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final window = CustomPeriod(
        DateTime(today.year, today.month, today.day - 179),
        today,
      );
      const scope = WideAccountsScope();

      final admin = await _signIn('admin', _adminUser, _adminPassword);
      final capture = _RawQueryCapture();
      admin.dio.interceptors.add(capture);
      final catalog = await admin.repo.catalog();

      /// Runs [def] as admin; the mapped result and the raw JSON.
      Future<(ExploreResult, Map<String, dynamic>)> run(
        ExploreDefinition def,
      ) async {
        final request = def.toRequest(today, scope, catalog: catalog)!;
        capture.last = null;
        final result = await admin.repo.query(request);
        return (result, capture.last!);
      }

      // ---- SC-002: every Explorar entry of kReadyReports ----
      for (final report in kReadyReports) {
        final target = report.target;
        if (target is! ExploreTarget) continue;
        await step('report ${report.id} equals the server', () async {
          var def = target.definition(today);
          if (report.group != ReportGroup.cobranza &&
              (def.period is! PresetPeriod ||
                  (def.period as PresetPeriod).preset !=
                      PeriodPreset.thisYear)) {
            def = def.copyWith(period: window);
          }
          if (!def.measures.every((m) => catalog.measure(m) != null)) {
            throw _Skip('admin catalog lacks a measure of ${def.measures}');
          }
          final picked = <String>[];
          for (final need in def.needs) {
            final (probe, _) = await run(
              ExploreDefinition(
                period: def.period,
                measures: [api.MeasureKey.netSales],
                dimensions: [need.dimension],
                top: 1,
                sort: const ExploreSort(key: 'net_sales', descending: true),
              ),
            );
            final value = probe.rows
                .map((r) => r.keys.single.value)
                .whereType<String>()
                .firstOrNull;
            if (value == null) {
              throw _Skip('no ${need.urlValue} with sales in the period');
            }
            picked.add('${need.urlValue}=$value');
            def = def.copyWith(
              filters: [
                ...def.filters,
                ExploreFilter(dimension: need.dimension, value: value),
              ],
            );
          }
          expect(def.isRunnable, isTrue);
          final (result, raw) = await run(def);
          if (result.rows.isEmpty) {
            throw _Skip('no rows in the period');
          }
          final diffs = _resultDiffs(result, raw);
          expect(diffs, isEmpty, reason: diffs.join('\n'));
          return '${result.rows.length} rows, grain ${def.hasDate ? wireOf(def.grain) : '-'} → '
              '${(raw['definition'] as Map?)?['grain']}, first keys '
              '${result.rows.take(3).map((r) => r.keys.map((k) => k.value).join('|')).toList()}, others '
              '${result.others != null}, totals ${result.totals.values}'
              '${picked.isEmpty ? '' : ', $picked'}';
        });
      }

      // ---- SC-005: drill-down sums equal the row ----
      Future<void> drillCheck(
        String name,
        ExploreDefinition def,
        Map<api.MeasureKey, String> sumKeys,
      ) => step(name, () async {
        for (final m in sumKeys.keys) {
          expect(kMeasureDetail[m]?.reconciles, isTrue, reason: '$m');
          if (catalog.measure(m) == null) {
            throw _Skip('admin catalog lacks $m');
          }
        }
        final (result, _) = await run(def);
        final rows = result.rows
            .where((r) => r.keys.isNotEmpty)
            .take(_drillRows)
            .toList();
        if (rows.isEmpty) throw _Skip('no rows in the period');
        final notes = <String>[];
        for (final row in rows) {
          final q = cellTarget(
            row,
            sumKeys.keys.first,
            def,
            admin.access,
            today: today,
            grain: result.effectiveGrain,
          );
          expect(q, isNotNull, reason: 'row ${row.keys} not tappable');
          for (final m in sumKeys.keys.skip(1)) {
            expect(
              cellTarget(
                row,
                m,
                def,
                admin.access,
                today: today,
                grain: result.effectiveGrain,
              ),
              q,
              reason: '$m opens a different list',
            );
          }
          final page = await admin.repo.detail(q!);
          for (final MapEntry(key: m, value: sumKey) in sumKeys.entries) {
            final cell = row.values[wireOf(m)];
            final sum = page.sums[sumKey];
            final note =
                '${row.keys.map((k) => k.label).join('/')}: ${wireOf(m)} '
                '$cell vs sums.$sumKey $sum';
            notes.add(note);
            expect(cell, isNotNull, reason: note);
            expect(sum, isNotNull, reason: note);
            expect(Decimal.parse(sum!), Decimal.parse(cell!), reason: note);
          }
        }
        return notes.join('; ');
      });

      final autumn = CustomPeriod(
        DateTime(2026, 10, 15),
        DateTime(2026, 11, 20),
      );
      await drillCheck(
        'gross_sales by month: each month opens its own dates',
        ExploreDefinition(
          period: autumn,
          measures: const [api.MeasureKey.grossSales],
          dimensions: const [api.DimensionKey.date],
          grain: api.Grain.month,
          comparison: ExploreComparison.none,
        ),
        const {api.MeasureKey.grossSales: 'amount'},
      );
      // ---- #511: a Tablero chart opens Explorar with the same figures ----
      for (final preset in [PeriodPreset.lastMonth, PeriodPreset.thisYear]) {
        final choice = DashboardChoice(period: PresetPeriod(preset));
        for (final family in AnalyticsFamily.values) {
          await step('charts of ${family.name}, ${preset.urlValue}', () async {
            final dashboard = await admin.repo.familyDashboard(
              choice.toRequest(today),
              family,
            );
            if (dashboard.series.isEmpty) throw _Skip('no charts');
            final diffs = <String>[];
            for (final s in dashboard.series) {
              // Through the address, as the button does.
              final (def, notes) = ExploreDefinition.fromQuery(
                dashboardExploreDefinition(s.drill!, choice, today).toQuery(),
                catalog,
                today,
              );
              if (notes.isNotEmpty) diffs.add('${s.key}: notes $notes');
              final (result, _) = await run(def);
              String id(Iterable<String?> values) => values.join('|');
              final got = {
                for (final r in result.rows)
                  id(r.keys.map((k) => k.value)): r.values,
              };
              for (final row in s.data.rows) {
                final at = id(row.keys.map((k) => k.value));
                for (final m in s.data.measures) {
                  if (got[at]?[m] != row.values[m]) {
                    diffs.add(
                      '${s.key} $at $m: chart ${row.values[m]}, '
                      'Explorar ${got[at]?[m]}',
                    );
                  }
                }
              }
              for (final m in s.data.measures) {
                final chart = (
                  s.data.others?.values[m],
                  s.data.totals.values[m],
                );
                final explore = (
                  result.others?.values[m],
                  result.totals.values[m],
                );
                if (chart != explore) {
                  diffs.add('${s.key} others/totals $m: $chart, $explore');
                }
              }
            }
            expect(diffs, isEmpty, reason: diffs.take(20).join('\n'));
            return [
              for (final s in dashboard.series)
                '${s.key} ${s.data.rows.length} rows',
            ].join(', ');
          });
        }
      }

      await step('a drill-down says its cost coverage, and an empty one is '
          'read (#543)', () async {
        final notes = <String>[];
        for (final kind in [
          api.DetailKind.orders,
          api.DetailKind.lines,
          api.DetailKind.refunds,
        ]) {
          // January 1, 2026: no sales.
          final day = DateTime(2026);
          final empty = await admin.repo.detail(
            DetailQuery(kind: kind, start: day, end: day),
          );
          expect(empty.page.total, 0, reason: '$kind');
          final page = await admin.repo.detail(
            DetailQuery(
              kind: kind,
              start: DateTime(2026, 12, 1),
              end: DateTime(2026, 12, 26),
            ),
          );
          expect(page.sums['cost_coverage'], isNotNull, reason: '$kind');
          notes.add('${kind.name} ${page.partialCostCoverage}');
        }
        return notes.join(', ');
      });

      await step('by day: every date has a row, and the comparison dates '
          'come with the answer (#533)', () async {
        final (result, _) = await run(
          ExploreDefinition(
            period: autumn,
            measures: const [api.MeasureKey.grossSales],
            dimensions: const [api.DimensionKey.date],
            grain: api.Grain.day,
          ),
        );
        expect(result.rows, hasLength(37));
        expect(result.compared, isNotNull);
        return '${result.rows.length} rows, compared with ${result.compared}';
      });
      await drillCheck(
        'gross_sales by customer: lines sums equal the row',
        ExploreDefinition(
          period: window,
          comparison: ExploreComparison.none,
          measures: const [api.MeasureKey.grossSales],
          dimensions: const [api.DimensionKey.customer],
          sort: const ExploreSort(key: 'gross_sales', descending: true),
        ),
        const {api.MeasureKey.grossSales: 'amount'},
      );
      await drillCheck(
        'on_hand / stock_value by warehouse: stock sums equal the row',
        ExploreDefinition(
          period: CustomPeriod(today, today),
          comparison: ExploreComparison.none,
          measures: const [api.MeasureKey.onHand, api.MeasureKey.stockValue],
          dimensions: const [api.DimensionKey.warehouse],
        ),
        const {
          api.MeasureKey.onHand: 'quantity',
          api.MeasureKey.stockValue: 'value',
        },
      );

      // ---- SC-003: qa085sales sees no cost ----
      if (_salesUser == '') {
        steps.add(
          _Step('qa085sales: no cost', 'SKIP', 'MBE_QA085SALES_* not set'),
        );
      } else {
        await step(
          'qa085sales: no sensitive measure, no profit report',
          () async {
            final sales = await _signIn(
              'qa085sales',
              _salesUser,
              _salesPassword,
            );
            final ExploreCatalog c = await sales.repo.catalog();
            final sensitive = [
              for (final m in c.measures)
                if (m.sensitive) wireOf(m.key),
            ];
            expect(sensitive, isEmpty);
            final profitListed = [
              for (final r in kReadyReports)
                if (r.group == ReportGroup.utilidad &&
                    r.id.startsWith('profit_') &&
                    r.listed(c, sales.access))
                  r.id,
            ];
            expect(profitListed, isEmpty);
            final listed = [
              for (final r in kReadyReports)
                if (r.listed(c, sales.access)) r.id,
            ];
            return '${c.measures.length} measures '
                '${c.measures.map((m) => wireOf(m.key)).toList()}; listed '
                '$listed';
          },
        );
      }

      // ---- qanoaccess: empty catalog or auth.forbidden ----
      if (_noAccessUser == '') {
        steps.add(_Step('qanoaccess', 'SKIP', 'MBE_TEST_* not set'));
      } else {
        await step('qanoaccess: empty catalog or auth.forbidden', () async {
          final none = await _signIn(
            'qanoaccess',
            _noAccessUser,
            _noAccessPassword,
          );
          try {
            final c = await none.repo.catalog();
            expect(c.isEmpty, isTrue, reason: '${c.measures.length} measures');
            return 'empty catalog';
          } on AppError catch (e) {
            expect(e.problem?.codeName, 'auth.forbidden');
            return 'refused (auth.forbidden)';
          }
        });
      }

      // ---- Report ----
      final out = StringBuffer('\n== Explorar live run ==\n');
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
    timeout: const Timeout(Duration(minutes: 5)),
  );
}

/// A step with nothing to check on this tenant; printed with [why].
class _Skip implements Exception {
  _Skip(this.why);
  final String why;
}
