import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/measure_detail.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/inventory/data/kardex_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/stock_analytics_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/stock_repository_impl.dart';
import 'package:mbe_ui/features/inventory/domain/entities/kardex.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';

/// Spec 087's Existencias and Kardex against a live mbe-api (task T031).
///
/// Read-only:
/// - as admin (`MBE_POS_*`), on its point-of-sale warehouse today: the
///   stock list's sums equal the KPI query, and each chip's count equals its
///   list's `total`;
/// - the kardex of the warehouse's product with the most movement documents
///   over the last 365 days: page 2 continues page 1's balance, every row's
///   balance is the previous one plus its quantity, and opening + units in −
///   units out (the movements detail's sums) = closing = today's on hand;
/// - a kardex start before the stock history is refused with
///   `analytics.before_history`, and so is a stock day before it;
/// - `qa071s` (`MBE_QA071S_*`) gets no value keys, `qa071k`
///   (`MBE_QA071K_*`) a kardex without `unit_cost`;
/// - Resumen de movimientos (SC-001): Explorar's `units_in` and `units_out`
///   by facility for last month equal the `movements` detail's sums for the
///   same facility and period;
/// - 071's product stock view still holds (its rows and totals), and its
///   on hand in the warehouse equals the analytics list's.
///
///   flutter test test/integration/stock_kardex_live_test.dart \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env
///
/// Fixtures are discovered at run time. A run without admin credentials is
/// skipped, like the other live tests; a missing no-cost account skips its
/// case.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPassword = String.fromEnvironment('MBE_POS_PASSWORD');
const _stockUser = String.fromEnvironment('MBE_QA071S_USERNAME');
const _stockPassword = String.fromEnvironment('MBE_QA071S_PASSWORD');
const _kardexUser = String.fromEnvironment('MBE_QA071K_USERNAME');
const _kardexPassword = String.fromEnvironment('MBE_QA071K_PASSWORD');
const _canRun = _adminUser != '' && _adminPassword != '';

/// The warehouse used when the admin has no point-of-sale warehouse
/// (quickstart.md step 0).
const _fallbackWarehouse = 7;

class _Step {
  _Step(this.name, this.status, this.detail);
  final String name;
  final String status; // PASS, FAIL, SKIP
  final String detail;
}

/// A step with nothing to check on this tenant; printed with [why].
class _Skip implements Exception {
  _Skip(this.why);
  final String why;
}

/// Keeps the raw JSON of the last response per route, so a key the server
/// left out can be told from one it sent as null.
class _RawCapture extends Interceptor {
  final last = <String, Map<String, dynamic>>{};

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler h) {
    final path = response.requestOptions.path;
    final data = response.data;
    final json = data is String
        ? jsonDecode(data)
        : (data is Map ? data.cast<String, dynamic>() : null);
    if (json is Map<String, dynamic>) {
      for (final route in const ['/analytics/detail', '/analytics/kardex']) {
        if (path.endsWith(route)) last[route] = json;
      }
    }
    h.next(response);
  }
}

class _Account {
  _Account(this.dio, this.capture, this.access, this.warehouseId);
  final Dio dio;
  final _RawCapture capture;
  final AccessControlService access;
  final int? warehouseId;

  late final stock = StockAnalyticsRepositoryImpl(dio);
  late final kardex = KardexRepositoryImpl(dio);
  late final analytics = AnalyticsRepositoryImpl(dio);
}

Future<_Account> _signIn(String user, String password) async {
  final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
  final auth = AuthRepositoryImpl(dio);
  final token = await auth.login(username: user, password: password);
  dio.options.headers['Authorization'] = 'Bearer $token';
  final me = await auth.me();
  final capture = _RawCapture();
  dio.interceptors.add(capture);
  return _Account(
    dio,
    capture,
    AccessControlService(AuthState.authenticated(token: token, user: me)),
    me.settings?.pointSaleWarehouseId,
  );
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
    'Existencias and Kardex analytics against a live mbe-api (read-only)',
    () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yearAgo = DateTime(today.year, today.month, today.day - 364);
      const scope = WideAccountsScope();

      final admin = await _signIn(_adminUser, _adminPassword);
      final w = admin.warehouseId ?? _fallbackWarehouse;
      final query = StockAnalyticsQuery(warehouseId: w);
      final catalog = await admin.analytics.catalog();

      // ---- Existencias ----------------------------------------------------
      await step('admin W$w: list sums equal the KPI query', () async {
        final page = await admin.stock.list(query, today);
        final kpis = await admin.stock.kpis(query, today);
        expect(page.items, isNotEmpty, reason: 'W$w has no stock today');
        expect(page.items.every((p) => p.costVisible), isTrue);
        expect(page.sums['quantity'], isNotNull);
        expect(page.sumValue, isNotNull, reason: 'admin sees value');
        expect(_d(page.sums['quantity']), _d(kpis.onHand), reason: 'on hand');
        expect(_d(page.sumValue), _d(kpis.stockValue), reason: 'value');
        expect(
          _d(page.sums['suggested']),
          _d(kpis.suggestedQuantity),
          reason: 'suggested',
        );
        return '${page.total} pairs; quantity ${page.sums['quantity']}, '
            'value ${page.sumValue}, suggested ${page.sums['suggested']}; '
            'KPI on hand ${kpis.onHand}, value ${kpis.stockValue}, '
            'suggested ${kpis.suggestedQuantity}, coverage '
            '${kpis.costCoverage}, turnover W$w ${kpis.turnover}';
      });

      await step('admin W$w: each flagged view\'s rows carry its server flag '
          '(mbe-api#387)', () async {
        final notes = <String>[];
        for (final (view, flag) in [
          (StockView.stockOut, api.DetailFlag.stockOut),
          (StockView.reorder, api.DetailFlag.belowReorder),
          (StockView.slow, api.DetailFlag.slow),
        ]) {
          final page = await admin.stock.list(query.withView(view), today);
          for (final p in page.items) {
            expect(
              p.flags,
              contains(flag),
              reason: '${view.name} P${p.productId}',
            );
          }
          notes.add('${view.name} ${page.items.length}/${page.total}');
        }
        return notes.join('; ');
      });

      await step('admin W$w: the search narrows the list to matching '
          'products, and the new sorts answer (mbe-api#387)', () async {
        final all = await admin.stock.list(query, today);
        if (all.items.isEmpty) throw _Skip('W$w holds nothing');
        final word = all.items.first.productName.split(' ').first;
        final found = await admin.stock.list(query.withSearch(word), today);
        expect(found.total, greaterThan(0), reason: 'search "$word"');
        expect(found.total, lessThanOrEqualTo(all.total));
        final counted = await admin.stock.count(
          query.withSearch(word),
          StockView.all,
          today,
        );
        expect(counted, found.total, reason: 'the count follows the search');
        for (final sort in StockSort.values) {
          await admin.stock.list(query.withSort(sort), today);
        }
        return '"$word": ${found.total} of ${all.total}; '
            '${StockSort.values.length} sorts answered';
      });

      await step('admin W$w: each chip count equals its list total', () async {
        final notes = <String>[];
        for (final view in StockView.values) {
          final count = await admin.stock.count(query, view, today);
          final list = await admin.stock.list(query.withView(view), today);
          expect(count, list.total, reason: view.name);
          notes.add('${view.name} $count');
        }
        return notes.join(', ');
      });

      await step('admin: a stock day before the history is refused', () async {
        final before = query.withAsOf(
          kStockHistoryStart.subtract(const Duration(days: 1)),
        );
        expect(before.isBeforeHistory, isTrue);
        try {
          await admin.stock.list(before, today);
          fail('a stock day before ${kStockHistoryStart.toDate()} answered');
        } on AppError catch (e) {
          expect(_code(e), 'analytics.before_history');
          return 'earliest ${e.problem?.stringParam('earliest')}';
        }
      });

      // ---- Kardex ---------------------------------------------------------
      int? productId;
      await step('fixture: W$w product with the most movement documents '
          '(365 days)', () async {
        final def = ExploreDefinition(
          period: CustomPeriod(yearAgo, today),
          comparison: ExploreComparison.none,
          measures: const [api.MeasureKey.movementDocuments],
          dimensions: const [api.DimensionKey.product],
          filters: [
            ExploreFilter(dimension: api.DimensionKey.warehouse, value: '$w'),
          ],
          top: 5,
          sort: const ExploreSort(key: 'movement_documents', descending: true),
        );
        final result = await admin.analytics.query(
          def.toRequest(today, scope, catalog: catalog)!,
        );
        final top = result.rows
            .where((r) => r.keys.isNotEmpty && r.keys.single.value != null)
            .firstOrNull;
        if (top == null) throw _Skip('no movements in W$w');
        productId = int.parse(top.keys.single.value!);
        return 'P$productId "${top.keys.single.label}": '
            '${top.values['movement_documents']} documents';
      });

      if (productId == null) {
        steps.add(_Step('kardex cases', 'SKIP', 'no product with movements'));
      } else {
        final p = productId!;
        final year = KardexSelection(
          productId: p,
          warehouseId: w,
          from: yearAgo,
          to: today,
        );
        expect(year.state, KardexSelectionState.ready);
        KardexPage? page1;

        await step('kardex P$p W$w: rows run from the opening; page 2 '
            'continues page 1', () async {
          final k1 = page1 = await admin.kardex.page(year);
          var balance = _d(k1.opening);
          void walk(KardexPage k) {
            for (final r in k.rows) {
              balance += _d(r.quantity);
              expect(
                _d(r.balance),
                balance,
                reason: 'page ${k.pageIndex + 1} row ${r.reference}',
              );
            }
          }

          walk(k1);
          if (k1.total <= kardexPageSize) {
            throw _Skip('${k1.total} rows: one page only');
          }
          final k2 = await admin.kardex.page(year.copyWith(pageIndex: 1));
          expect(k2.opening, k1.opening);
          expect(k2.rows, isNotEmpty);
          walk(k2);
          return '${k1.total} rows; page 1 ends at ${k1.rows.last.balance}, '
              'page 2 starts ${k2.rows.first.quantity} → '
              '${k2.rows.first.balance}';
        });

        await step('kardex P$p W$w: opening + units in − units out = '
            'closing = on hand today', () async {
          final k = page1 ?? await admin.kardex.page(year);
          expect(
            _d(k.opening) + _d(k.unitsIn) - _d(k.unitsOut),
            _d(k.closing),
            reason:
                'opening ${k.opening} in ${k.unitsIn} out '
                '${k.unitsOut} closing ${k.closing}',
          );
          final pair = (await admin.stock.list(
            query.withProduct(p),
            today,
          )).items.single;
          expect(_d(k.closing), _d(pair.onHand), reason: 'closing vs on hand');
          expect(k.unitCost, isNotNull, reason: 'admin sees unit_cost');
          // mbe-api#387: values at today's unit cost.
          expect(k.openingValue, isNotNull, reason: 'admin sees values');
          expect(k.closingValue, isNotNull, reason: 'admin sees values');
          return '${k.opening} + ${k.unitsIn} − ${k.unitsOut} = '
              '${k.closing}; on hand ${pair.onHand}; unit cost ${k.unitCost}; '
              'values ${k.openingValue} → ${k.closingValue}';
        });

        await step('kardex: a start before the history is refused', () async {
          final before = year.copyWith(
            from: kStockHistoryStart.subtract(const Duration(days: 6)),
            to: kStockHistoryStart.add(const Duration(days: 20)),
          );
          expect(before.state, KardexSelectionState.beforeHistory);
          try {
            await admin.kardex.page(before);
            fail('a kardex from ${before.from.toDate()} answered');
          } on AppError catch (e) {
            expect(_code(e), 'analytics.before_history');
            return 'earliest ${e.problem?.stringParam('earliest')}';
          }
        });

        // ---- 071's product stock view, still in use ---------------------
        await step('product stock P$p: rows, totals, and W$w on hand equals '
            'the analytics list', () async {
          final ps = await StockRepositoryImpl(admin.dio).product(p);
          expect(ps.productId, p);
          var onHand = Decimal.zero;
          for (final r in ps.warehouses) {
            expect(r.productId, p);
            expect(r.available, r.onHand - r.reserved);
            onHand += r.onHand;
          }
          expect(ps.totals.onHand, onHand);
          // The product view leaves out a warehouse with nothing on hand.
          final row = ps.warehouses.where((r) => r.warehouseId == w);
          expect(row.length, lessThanOrEqualTo(1));
          final pair = (await admin.stock.list(
            query.withProduct(p),
            today,
          )).items.single;
          expect(
            row.firstOrNull?.onHand ?? Decimal.zero,
            _d(pair.onHand),
            reason: 'W$w on hand',
          );
          return '${ps.warehouses.length} warehouse(s), on hand '
              '${ps.totals.onHand}, ${ps.inTransit.length} in transit';
        });

        // ---- qa071k: no cost ---------------------------------------------
        if (_kardexUser == '') {
          steps.add(_Step('qa071k: no unit_cost', 'SKIP', 'MBE_QA071K_*'));
        } else {
          await step('qa071k: kardex without unit_cost or value', () async {
            final k = await _signIn(_kardexUser, _kardexPassword);
            var sel = year;
            if (k.warehouseId != null && k.warehouseId != w) {
              // Branch-scoped: a product with movements in its own warehouse.
              final result = await admin.analytics.query(
                ExploreDefinition(
                  period: CustomPeriod(yearAgo, today),
                  comparison: ExploreComparison.none,
                  measures: const [api.MeasureKey.movementDocuments],
                  dimensions: const [api.DimensionKey.product],
                  filters: [
                    ExploreFilter(
                      dimension: api.DimensionKey.warehouse,
                      value: '${k.warehouseId}',
                    ),
                  ],
                  top: 1,
                  sort: const ExploreSort(
                    key: 'movement_documents',
                    descending: true,
                  ),
                ).toRequest(today, scope, catalog: catalog)!,
              );
              final v = result.rows.firstOrNull?.keys.single.value;
              if (v == null) throw _Skip('no movements in W${k.warehouseId}');
              sel = year.copyWith(
                productId: () => int.parse(v),
                warehouseId: () => k.warehouseId,
              );
            }
            final page = await k.kardex.page(sel);
            final raw = k.capture.last['/analytics/kardex']!;
            expect(raw.containsKey('unit_cost'), isFalse);
            expect(page.unitCost, isNull);
            final rows = (raw['rows'] as List).cast<Map>();
            expect(rows.where((r) => r.containsKey('value')), isEmpty);
            return 'P${sel.productId} W${sel.warehouseId}: ${page.total} rows, '
                'keys ${raw.keys.toList()}';
          });
        }
      }

      // ---- qa071s: no cost -------------------------------------------------
      if (_stockUser == '') {
        steps.add(_Step('qa071s: no value keys', 'SKIP', 'MBE_QA071S_*'));
      } else {
        await step('qa071s: stock list without value keys', () async {
          final s = await _signIn(_stockUser, _stockPassword);
          final q = s.warehouseId == null
              ? const StockAnalyticsQuery(allWarehouses: true)
              : StockAnalyticsQuery(warehouseId: s.warehouseId);
          final page = await s.stock.list(q, today);
          final raw = s.capture.last['/analytics/detail']!;
          final sums = (raw['sums'] as Map? ?? const {}).keys.toList();
          expect(sums, isNot(contains('value')));
          expect(page.sumValue, isNull);
          final items = (raw['items'] as List).cast<Map>();
          for (final item in items) {
            final figures = (item['figures'] as Map?) ?? const {};
            expect(
              figures.containsKey('value'),
              isFalse,
              reason: 'P${item['product']}',
            );
            expect(item['cost'], isNull, reason: 'P${item['product']} cost');
          }
          expect(page.items.where((p) => p.costVisible), isEmpty);
          return 'W${s.warehouseId ?? 'todos'}: ${page.total} pairs, sums '
              '$sums';
        });
      }

      // ---- SC-001: Resumen de movimientos ---------------------------------
      await step('Resumen de movimientos: units in/out by facility for last '
          'month equal the movements detail', () async {
        const measures = [api.MeasureKey.unitsIn, api.MeasureKey.unitsOut];
        for (final m in measures) {
          if (catalog.measure(m) == null) throw _Skip('catalog lacks $m');
        }
        final def = ExploreDefinition(
          period: const PresetPeriod(PeriodPreset.lastMonth),
          comparison: ExploreComparison.none,
          measures: measures,
          dimensions: const [api.DimensionKey.facility],
        );
        final result = await admin.analytics.query(
          def.toRequest(today, scope, catalog: catalog)!,
        );
        final rows = result.rows.where((r) => r.keys.isNotEmpty).toList();
        if (rows.isEmpty) throw _Skip('no movements last month');
        final notes = <String>[];
        for (final row in rows) {
          final q = cellTarget(
            row,
            api.MeasureKey.unitsIn,
            def,
            admin.access,
            today: today,
          );
          expect(q, isNotNull, reason: 'row ${row.keys} not tappable');
          expect(q!.kind, api.DetailKind.movements);
          expect(
            cellTarget(
              row,
              api.MeasureKey.unitsOut,
              def,
              admin.access,
              today: today,
            ),
            q,
          );
          final page = await admin.analytics.detail(q);
          final label = row.keys.map((k) => k.label).join('/');
          for (final key in const ['units_in', 'units_out']) {
            final cell = row.values[key];
            final sum = page.sums[key];
            final note = '$label $key $cell vs $sum';
            expect(_d(sum), _d(cell), reason: note);
          }
          notes.add(
            '$label in ${row.values['units_in']} out '
            '${row.values['units_out']}',
          );
        }
        return notes.join('; ');
      });

      // ---- Report ---------------------------------------------------------
      final out = StringBuffer('\n== Existencias and Kardex live run ==\n');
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
