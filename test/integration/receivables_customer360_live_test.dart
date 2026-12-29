import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_api_client/mbe_api_client.dart' show DateTimeToDate;

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/accounts/data/receivables_analytics_repository_impl.dart';
import 'package:mbe_ui/features/accounts/data/receivables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/receivables_detail_link.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';

/// Spec 088's receivables figures and Cliente 360 against a live mbe-api
/// (task T039).
///
/// Read-only:
/// - as admin (`MBE_POS_*`): the customer with the largest `receivable`
///   today; its receivables detail's `sums.amount` equals that `receivable`
///   (SC-002), and so does Cliente 360's aging balance;
/// - the collection repository returns DSO, CEI, due in period, due
///   collected and credit sales for the last complete month: the server
///   sends all five keys and the mapped figures equal them (DSO is null
///   when the month has no credit sales);
/// - the customer route's sections follow the account's rights: `qa083`
///   (`MBE_QA083_*`) gets aging and credit and no sales; `qa085sales`
///   (`MBE_QA085SALES_*`) gets sales and top products and no aging;
/// - `qa083` gets `auth.forbidden` from the receivables detail (no
///   SalesOrders 7);
/// - a receivable balance at a day before the history (the past month-end
///   query) is `analytics.before_history`. The customer route does not
///   refuse an early range: its aging is always today's;
/// - an unknown customer is `resource.not_found`;
/// - `qa083` naming another facility on the customer route is
///   `facility.other_facility`.
///
///   flutter test test/integration/receivables_customer360_live_test.dart \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env
///
/// Fixtures are discovered at run time. A run without admin credentials is
/// skipped, like the other live tests; a missing account skips its cases.
const _adminUser = String.fromEnvironment('MBE_POS_USERNAME');
const _adminPassword = String.fromEnvironment('MBE_POS_PASSWORD');
const _arUser = String.fromEnvironment('MBE_QA083_USERNAME');
const _arPassword = String.fromEnvironment('MBE_QA083_PASSWORD');
const _salesUser = String.fromEnvironment('MBE_QA085SALES_USERNAME');
const _salesPassword = String.fromEnvironment('MBE_QA085SALES_PASSWORD');
const _canRun = _adminUser != '' && _adminPassword != '';

/// A customer id no tenant has.
const _unknownCustomer = 999999999;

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

/// Keeps the raw JSON of the last customer route and query responses, to
/// tell a key the server left out from one it sent as null.
class _RawCapture extends Interceptor {
  Map<String, dynamic>? customer;
  Map<String, dynamic>? query;

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler h) {
    final path = response.requestOptions.path;
    final data = response.data;
    final json = data is String ? jsonDecode(data) : data;
    if (json is Map) {
      if (path.contains('/analytics/customers/')) {
        customer = json.cast<String, dynamic>();
      } else if (path.endsWith('/analytics/query')) {
        query = json.cast<String, dynamic>();
      }
    }
    h.next(response);
  }
}

class _Account {
  _Account(this.dio, this.capture, this.facilityId);
  final Dio dio;
  final _RawCapture capture;
  final int? facilityId;

  late final analytics = AnalyticsRepositoryImpl(dio);
  late final receivables = ReceivablesAnalyticsRepositoryImpl(dio);
  late final accounts = ReceivablesRepositoryImpl(dio);
}

Future<_Account> _signIn(String user, String password) async {
  final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
  final auth = AuthRepositoryImpl(dio);
  final token = await auth.login(username: user, password: password);
  dio.options.headers['Authorization'] = 'Bearer $token';
  final me = await auth.me();
  final capture = _RawCapture();
  dio.interceptors.add(capture);
  return _Account(dio, capture, me.settings?.facilityId);
}

String? _code(Object e) => e is AppError ? e.problem?.codeName : null;

Decimal _d(String? s) => s == null ? Decimal.zero : Decimal.parse(s);

/// The customer with the largest `receivable` at [today], optionally in
/// [facilityId]: (id, label, receivable).
Future<(int, String?, String?)?> _topDebtor(
  _Account admin,
  DateTime today, {
  int? facilityId,
}) async {
  final result = await admin.analytics.query(
    api.AnalyticsQueryRequest(
      (b) => b
        ..measures.replace([api.MeasureKey.receivable])
        ..dimensions.replace([api.DimensionKey.customer])
        ..start = today.toDate()
        ..end = today.toDate()
        ..facility = facilityId
        ..sort = '-receivable'
        ..top = 5,
    ),
  );
  final row = result.rows
      .where((r) => r.keys.isNotEmpty && r.keys.single.value != null)
      .firstOrNull;
  if (row == null) return null;
  return (
    int.parse(row.keys.single.value!),
    row.keys.single.label,
    row.values['receivable'],
  );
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
    'Receivables and Cliente 360 against a live mbe-api (read-only)',
    () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final range = Customer360Query.defaultRange(today);

      final admin = await _signIn(_adminUser, _adminPassword);

      // ---- Admin: SC-002 ------------------------------------------------
      (int, String?, String?)? top;
      await step(
        'fixture: customer with the largest receivable today',
        () async {
          top = await _topDebtor(admin, today);
          if (top == null) throw _Skip('no receivables today');
          return 'C${top!.$1} "${top!.$2}": ${top!.$3}';
        },
      );

      if (top == null) {
        steps.add(_Step('admin reconciliation', 'SKIP', 'no customer'));
      } else {
        final (id, _, receivable) = top!;
        await step('admin C$id: receivables detail sums.amount equals '
            'receivable', () async {
          final page = await admin.analytics.detail(
            receivablesDetailQuery(asOf: today, customerId: id),
          );
          expect(page.sums['amount'], isNotNull, reason: 'sums ${page.sums}');
          expect(_d(page.sums['amount']), _d(receivable));
          return 'amount ${page.sums['amount']} vs receivable $receivable '
              '(${page.page.total} orders)';
        });

        await step('admin C$id: Cliente 360 aging balance equals '
            'receivable', () async {
          final c = await admin.analytics.customer(
            Customer360Query(
              customerId: id,
              start: range.start,
              end: range.end,
            ),
          );
          expect(c.customerId, id);
          expect(c.aging, isNotNull, reason: 'admin sees aging');
          expect(c.sales, isNotNull, reason: 'admin sees sales');
          expect(c.topProducts, isNotNull, reason: 'admin sees top products');
          expect(_d(c.aging!.receivable), _d(receivable));
          var ranges = Decimal.zero;
          for (final v in c.aging!.ranges.values) {
            ranges += _d(v);
          }
          expect(ranges, _d(c.aging!.receivable), reason: 'ranges sum');
          return 'aging ${c.aging!.receivable} = ranges $ranges; '
              'ranges ${c.aging!.ranges.map((k, v) => MapEntry(k.wire, v))}; '
              'credit ${c.creditLimit} util ${c.creditUtilization}';
        });
      }

      // ---- mbe-api#388 -----------------------------------------------------
      final monthEnd = DateTime(today.year, today.month, 0);
      if (top != null) {
        final id = top!.$1;
        await step('admin C$id: Cliente 360 ending at the last month-end '
            'reads its balance there, with the new fields', () async {
          final c = await admin.analytics.customer(
            Customer360Query(
              customerId: id,
              start: DateTime(monthEnd.year - 1, monthEnd.month, 1),
              end: monthEnd,
            ),
          );
          final raw = admin.capture.customer!;
          expect(c.aging!.day, monthEnd, reason: 'aging day');
          expect(c.owedCompany, isNotNull, reason: 'owed_company');
          expect(raw.containsKey('days_between_orders'), isTrue);
          for (final p in c.topProducts!.items) {
            expect(p.units, isNotNull, reason: 'units of ${p.name}');
          }
          return 'day ${c.aging!.day.toDate()} balance ${c.aging!.receivable}, '
              'owed company ${c.owedCompany}, every '
              '${c.daysBetweenOrders} days, top units '
              '${c.topProducts!.items.map((p) => p.units).take(3).toList()}';
        });
      }

      await step('admin: Cuentas por cobrar at a day of this month reads the '
          'last month-end', () async {
        final day = DateTime(today.year, today.month, 1);
        if (!day.isBefore(today)) {
          throw _Skip('the 1st: no past day this month');
        }
        final page = await admin.accounts.list(
          sort: AccountsSort.owed,
          overdueOnly: false,
          asOf: day,
          skip: 0,
          limit: 5,
        );
        expect(page.asOf, monthEnd, reason: 'as_of');
        return 'as_of ${page.asOf?.toDate()}: ${page.total} customers, owed '
            '${page.totals?.owed}';
      });

      await step('admin: the "(none)" agent row\'s drill [""] lists its '
          'receivables', () async {
        final result = await admin.analytics.query(
          api.AnalyticsQueryRequest(
            (b) => b
              ..measures.replace([
                api.MeasureKey.receivable,
                api.MeasureKey.openOrders,
              ])
              ..dimensions.replace([api.DimensionKey.salesAgent])
              ..start = today.toDate()
              ..end = today.toDate(),
          ),
        );
        final none = result.rows
            .where((r) => r.keys.single.value == null)
            .firstOrNull;
        if (none == null) throw _Skip('every receivable has an agent');
        final page = await admin.analytics.detail(
          DetailQuery(
            kind: api.DetailKind.receivables,
            start: today,
            end: today,
            filters: const [
              (dimension: api.DimensionKey.salesAgent, value: ''),
            ],
          ),
        );
        expect(page.page.total, int.parse(none.values['open_orders']!));
        expect(_d(page.sums['amount']), _d(none.values['receivable']));
        return '${page.page.total} orders, ${page.sums['amount']}';
      });

      // ---- Collection -----------------------------------------------------
      await step('collection: the five figures for the last complete '
          'month', () async {
        const period = CollectionPeriod.lastMonth();
        final want = period.range(today);
        final c = await admin.receivables.collection(period, today);
        expect(c.start, want.start);
        expect(c.end, want.end);
        final raw = (admin.capture.query!['totals'] as Map)['values'] as Map;
        for (final (name, v) in [
          ('dso', c.dso),
          ('cei', c.cei),
          ('due_in_period', c.dueInPeriod),
          ('due_collected', c.dueCollected),
          ('credit_sales', c.creditSales),
        ]) {
          expect(raw.containsKey(name), isTrue, reason: '$name sent');
          expect(v, raw[name]?.toString(), reason: name);
        }
        if (c.dso == null) {
          expect(_d(c.creditSales), Decimal.zero, reason: 'null DSO');
        }
        return '${want.start.toDate()}..${want.end.toDate()}: dso ${c.dso} '
            '(${c.dsoChange}), cei ${c.cei} (${c.ceiChange}), due '
            '${c.dueInPeriod}, collected ${c.dueCollected}, credit sales '
            '${c.creditSales}';
      });

      await step('collection: narrowed to one customer (#594)', () async {
        const period = CollectionPeriod.lastMonth();
        final row = (await admin.accounts.list(
          facilityId: null,
          skip: 0,
          limit: 1,
          overdueOnly: false,
          sort: AccountsSort.owed,
        )).items.first;
        final c = await admin.receivables.collection(
          period,
          today,
          customerId: row.partyId,
        );
        final all = await admin.receivables.collection(period, today);
        expect(_d(c.dueInPeriod), lessThanOrEqualTo(_d(all.dueInPeriod)));
        return 'due ${c.dueInPeriod} of ${all.dueInPeriod}';
      });

      // ---- Refusals -------------------------------------------------------
      await step('a receivable balance before the history is '
          'refused', () async {
        final day = DateTime(2024, 12, 31);
        try {
          await admin.analytics.query(
            api.AnalyticsQueryRequest(
              (b) => b
                ..measures.replace([api.MeasureKey.receivable])
                ..start = day.toDate()
                ..end = day.toDate(),
            ),
          );
          fail('a receivable at ${day.toDate()} answered');
        } on AppError catch (e) {
          expect(_code(e), 'analytics.before_history');
          return 'earliest ${e.problem?.stringParam('earliest')}';
        }
      });

      await step('an unknown customer is not found', () async {
        try {
          await admin.analytics.customer(
            Customer360Query(
              customerId: _unknownCustomer,
              start: range.start,
              end: range.end,
            ),
          );
          fail('customer $_unknownCustomer answered');
        } on AppError catch (e) {
          expect(_code(e), 'resource.not_found');
          return _code(e);
        }
      });

      // ---- qa083: receivables reader, no sales ---------------------------
      if (_arUser == '') {
        steps.add(_Step('qa083 cases', 'SKIP', 'MBE_QA083_*'));
      } else {
        final ar = await _signIn(_arUser, _arPassword);
        (int, String?, String?)? mine;
        await step('fixture: qa083 facility ${ar.facilityId}: customer with '
            'the largest receivable', () async {
          if (ar.facilityId == null) throw _Skip('qa083 has no facility');
          mine = await _topDebtor(admin, today, facilityId: ar.facilityId);
          if (mine == null) throw _Skip('no receivables in F${ar.facilityId}');
          return 'C${mine!.$1} "${mine!.$2}": ${mine!.$3}';
        });

        if (mine != null) {
          final id = mine!.$1;
          await step('qa083 C$id: aging and credit, no sales', () async {
            final c = await ar.analytics.customer(
              Customer360Query(
                customerId: id,
                start: range.start,
                end: range.end,
              ),
            );
            final raw = ar.capture.customer!;
            expect(c.aging, isNotNull, reason: 'aging');
            expect(c.sales, isNull, reason: 'sales');
            expect(c.topProducts, isNull, reason: 'top products');
            expect(raw['credit_limit'], isNotNull, reason: 'credit_limit');
            expect(_d(c.aging!.receivable), _d(mine!.$3), reason: 'balance');
            return 'keys ${raw.keys.toList()}; aging ${c.aging!.receivable}, '
                'credit ${c.creditLimit} util ${c.creditUtilization}';
          });

          await step('qa083: the receivables detail is forbidden', () async {
            try {
              await ar.analytics.detail(
                receivablesDetailQuery(asOf: today, customerId: id),
              );
              fail('the detail answered');
            } on AppError catch (e) {
              expect(_code(e), 'auth.forbidden');
              return _code(e);
            }
          });

          await step('qa083: another facility on the customer route is '
              'refused', () async {
            final other = ar.facilityId! + 1;
            try {
              await ar.analytics.customer(
                Customer360Query(
                  customerId: id,
                  start: range.start,
                  end: range.end,
                  facilityId: other,
                ),
              );
              fail('facility $other answered');
            } on AppError catch (e) {
              expect(_code(e), 'facility.other_facility');
              return 'F$other: ${_code(e)}';
            }
          });
        }

        // ---- qa085sales: sales, no aging --------------------------------
        if (_salesUser == '') {
          steps.add(_Step('qa085sales cases', 'SKIP', 'MBE_QA085SALES_*'));
        } else {
          await step('qa085sales: sales and top products, no aging', () async {
            final s = await _signIn(_salesUser, _salesPassword);
            final id = mine?.$1 ?? top?.$1;
            if (id == null) throw _Skip('no customer');
            final c = await s.analytics.customer(
              Customer360Query(
                customerId: id,
                start: range.start,
                end: range.end,
              ),
            );
            final raw = s.capture.customer!;
            expect(c.sales, isNotNull, reason: 'sales');
            expect(c.topProducts, isNotNull, reason: 'top products');
            expect(c.aging, isNull, reason: 'aging');
            return 'C$id keys ${raw.keys.toList()}; net sales '
                '${c.sales!.netSales}, ${c.topProducts!.items.length} '
                'products, margin shown ${c.sales!.hasMargin}';
          });
        }
      }

      // ---- Report ---------------------------------------------------------
      final out = StringBuffer(
        '\n== Receivables and Cliente 360 live run ==\n',
      );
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
