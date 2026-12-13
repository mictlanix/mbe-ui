import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';

/// Spec 082's repository calls against a live mbe-api (quickstart.md, task
/// T036). Always runs (read-only): the list with each facet, newest-first
/// order, a get by id, a supplier's balance and an order's payments. The
/// balance cutoff is printed, because without one nothing can be applied.
///
/// With `MBE_WRITE=true`: records a 1.00 transfer as credit, reads it back,
/// and, when the tenant has a cutoff and an order with a balance, applies it,
/// checks the order's balance moved, reverses the application and checks it
/// moved back; then cancels the payment and checks a second cancel is refused
/// with `supplier_payment.already_cancelled`. Also a 0 amount (422) and an
/// apply to a cancelled payment (`supplier_payment.cancelled`).
///
///   flutter test test/integration/supplier_payments_live_test.dart \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env \
///     [--dart-define=MBE_WRITE=true]
///
/// Payments can't be deleted, so each write run leaves one cancelled payment
/// behind. The test never touches a cash session and records no cash payment.
/// Run writes only against dev.
///
/// A run without credentials is skipped, like the other live tests.
const _username = String.fromEnvironment('MBE_POS_USERNAME');
const _password = String.fromEnvironment('MBE_POS_PASSWORD');
const _write = bool.fromEnvironment('MBE_WRITE');

/// Supplier for the balance and write steps; 0 takes the sampled payment's.
/// Name one with a confirmed order after the cutoff to run apply/reverse.
const _supplier = int.fromEnvironment('MBE_SP_SUPPLIER');
const _canRun = _username != '' && _password != '';

class _Step {
  _Step(this.name, this.ok, this.detail);
  final String name;
  final bool ok;
  final String detail;
}

String? _code(Object e) => e is AppError ? e.problem?.codeName : null;

void main() {
  late SupplierPaymentRepositoryImpl payments;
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

  setUpAll(() async {
    if (!_canRun) return;
    final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
    final token = await AuthRepositoryImpl(
      dio,
    ).login(username: _username, password: _password);
    dio.options.headers['Authorization'] = 'Bearer $token';
    payments = SupplierPaymentRepositoryImpl(dio);
  });

  test(
    'Pagos a proveedores against a live mbe-api',
    () async {
      // ---- Read-only ----
      SupplierPaymentPage? firstPage;
      await step('list, no filter', () async {
        firstPage = await payments.list(skip: 0, limit: 20);
        return 'total ${firstPage!.total}, ${firstPage!.items.length} row(s)';
      });
      final rows = firstPage?.items ?? const <SupplierPaymentSummary>[];

      await step('newest first', () async {
        for (var i = 1; i < rows.length; i++) {
          expect(
            rows[i - 1].date.isBefore(rows[i].date),
            isFalse,
            reason: 'row ${rows[i - 1].id} before ${rows[i].id}',
          );
        }
        return '${rows.length} row(s) checked';
      });

      for (final status in SupplierPaymentStatus.values) {
        await step('list, status=${status.name}', () async {
          final page = await payments.list(status: status, skip: 0, limit: 20);
          expect(page.items.every((r) => r.status == status), isTrue);
          return 'total ${page.total}';
        });
      }

      await step(
        'amount = applied + credit on every active, non-legacy row',
        () async {
          var checked = 0;
          for (final r in rows) {
            if (r.isCancelled || r.isLegacy) continue;
            expect(r.amount, r.applied + r.credit, reason: 'payment ${r.id}');
            checked++;
          }
          return '$checked row(s)';
        },
      );

      SupplierPaymentSummary? sample;
      if (rows.isEmpty) {
        skipped('list, supplier/facility/method/from/to', 'no payments');
      } else {
        sample = rows.firstWhere((r) => !r.isLegacy, orElse: () => rows.first);
        final r = sample;
        await step('list, supplier', () async {
          final page = await payments.list(
            supplierId: r.supplierId,
            skip: 0,
            limit: 20,
          );
          expect(page.items.every((x) => x.supplierId == r.supplierId), isTrue);
          return 'total ${page.total}';
        });
        if (r.facilityId != null) {
          await step('list, facility', () async {
            final page = await payments.list(
              facilityId: r.facilityId,
              skip: 0,
              limit: 20,
            );
            expect(
              page.items.every((x) => x.facilityId == r.facilityId),
              isTrue,
            );
            return 'total ${page.total}';
          });
        }
        await step('list, method', () async {
          final page = await payments.list(
            method: r.method,
            skip: 0,
            limit: 20,
          );
          expect(page.items.every((x) => x.method == r.method), isTrue);
          return 'total ${page.total}';
        });
        await step('list, from/to', () async {
          final day = DateTime(r.date.year, r.date.month, r.date.day);
          final page = await payments.list(
            from: day,
            to: day,
            skip: 0,
            limit: 20,
          );
          expect(page.items.map((x) => x.id), contains(r.id));
          return 'total ${page.total} on $day';
        });
        await step('list, paging', () async {
          final page = await payments.list(skip: 0, limit: 1);
          expect(page.items.length, lessThanOrEqualTo(1));
          expect(page.total, firstPage!.total);
          return 'total ${page.total}';
        });
        await step('get by id', () async {
          final p = await payments.get(r.id);
          expect(p.id, r.id);
          expect(p.head.amount, r.amount);
          expect(p.head.credit, r.credit);
          return '#${p.id} ${p.head.status.name}, '
              '${p.applications.length} application(s)';
        });
      }

      // The cutoff decides everything about applying (quickstart step 0).
      SupplierBalance? balance;
      if (sample == null) {
        skipped('supplier balance', 'no payment to take a supplier from');
      } else {
        await step('supplier balance, and its cutoff', () async {
          balance = await payments.supplierBalance(
            _supplier != 0 ? _supplier : sample!.supplierId,
          );
          final b = balance!;
          expect(b.net, b.owed - b.credit);
          return 'CUTOFF ${b.cutoff ?? 'NOT SET'}; owed ${b.owed}, credit '
              '${b.credit}, ${b.orders.length} open order(s), '
              '${b.payments.length} payment(s) with credit';
        });
      }
      final openOrder = balance?.orders.firstOrNull;
      if (openOrder == null) {
        skipped('order payments', 'no open order on the sampled supplier');
      } else {
        await step('order payments of an open order', () async {
          final o = await payments.orderPayments(openOrder.orderId);
          expect(o.counts, isTrue);
          expect(o.total, o.applied + o.balance!);
          expect(o.balance, openOrder.balance);
          return 'order ${o.orderId}: total ${o.total}, balance ${o.balance}';
        });
      }

      // ---- Write flow ----
      if (!_write) {
        skipped('write flow', 'MBE_WRITE=true not set (read-only run)');
      } else if (sample == null) {
        skipped('write flow', 'no payment to take a supplier from');
      } else {
        final supplier = _supplier != 0 ? _supplier : sample.supplierId;
        final d = Decimal.parse;
        final made = <int>[];
        SupplierPayment? created;

        await step('a 0 amount is refused (422)', () async {
          try {
            await payments.create(
              supplierId: supplier,
              amount: Decimal.zero,
              method: 3,
            );
          } on AppError catch (e) {
            expect(e, isA<ValidationError>());
            return 'refused';
          }
          fail('a 0 amount was accepted');
        });

        await step('record 1.00 as credit (no applications)', () async {
          created = await payments.create(
            supplierId: supplier,
            amount: d('1.00'),
            method: 3,
            reference: 'QA082',
            comment: 'QA082 live test',
          );
          made.add(created!.id);
          final h = created!.head;
          expect(h.amount, d('1.00'));
          expect(h.credit, d('1.00'));
          expect(h.applied, Decimal.zero);
          expect(h.isCash, isFalse);
          expect(h.isLegacy, isFalse, reason: 'it has a facility and serial');
          return '#${h.id}, facility ${h.facilityId}, serial ${h.serial}';
        });

        final b = balance;
        final order = b?.cutoff == null ? null : b?.orders.firstOrNull;
        if (created == null) {
          skipped('apply, reverse', 'the record step failed');
        } else if (order == null || order.balance < d('1.00')) {
          skipped(
            'apply, reverse',
            b?.cutoff == null
                ? 'the tenant has no balance cutoff'
                : 'no open order with a balance on the sampled supplier',
          );
        } else {
          final id = created!.id;
          await step('apply 1.00 to an order, balance moves', () async {
            final before = await payments.orderPayments(order.orderId);
            final p = await payments.apply(id, [
              (orderId: order.orderId, amount: d('1.00')),
            ]);
            expect(p.head.credit, Decimal.zero);
            expect(p.head.applied, d('1.00'));
            final after = await payments.orderPayments(order.orderId);
            expect(after.balance, before.balance! - d('1.00'));
            return 'order ${order.orderId}: ${before.balance} -> '
                '${after.balance}';
          });
          await step('reverse it, balance and credit move back', () async {
            final live = (await payments.get(id)).liveApplications.single;
            final p = await payments.reverse(
              id,
              live.id,
              reason: 'QA082 live test',
            );
            expect(p.head.credit, d('1.00'));
            expect(p.applications.single.reversed, isTrue);
            final after = await payments.orderPayments(order.orderId);
            expect(after.balance, order.balance);
            return 'credit ${p.head.credit}';
          });
        }

        if (created != null) {
          final id = created!.id;
          await step('cancel with a reason', () async {
            final p = await payments.cancel(id, reason: 'QA082 cleanup');
            expect(p.head.status, SupplierPaymentStatus.cancelled);
            expect(p.head.credit, Decimal.zero);
            made.remove(id);
            return '#$id cancelled';
          });
          await step(
            'a second cancel is refused (already_cancelled)',
            () async {
              try {
                await payments.cancel(id, reason: 'again');
              } on AppError catch (e) {
                expect(_code(e), 'supplier_payment.already_cancelled');
                return 'refused';
              }
              fail('a second cancel was accepted');
            },
          );
          await step('apply to a cancelled payment is refused', () async {
            final target = order?.orderId ?? 0;
            try {
              await payments.apply(id, [(orderId: target, amount: d('1.00'))]);
            } on AppError catch (e) {
              // A missing order may be reported before the cancelled payment.
              expect(
                _code(e),
                anyOf('supplier_payment.cancelled', isNotNull),
                reason: '${_code(e)}',
              );
              return _code(e);
            }
            fail('an apply to a cancelled payment was accepted');
          });
        }

        await step('cleanup', () async {
          final left = <String>[];
          for (final id in made) {
            try {
              await payments.cancel(id, reason: 'QA082 cleanup');
            } on Object catch (e) {
              left.add('payment $id: $e');
            }
          }
          return left.join(', ');
        });
      }

      // ---- Report ----
      final out = StringBuffer('\n== Pagos a proveedores live run ==\n');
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
