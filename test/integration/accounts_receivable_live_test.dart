import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/documents/data/document_source_impl.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/accounts/data/receivables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/customer_payment_repository_impl.dart';

/// Spec 083's calls against a live mbe-api (quickstart.md, task T031).
///
/// Always runs (read-only), as the admin `MBE_POS_*` account:
/// - the summary, with the server's invariants on every row (the five buckets
///   add up to owed, net is owed less credit) and the sort and overdue facets;
/// - one customer's account, with total less deductions less applied equal to
///   each order's balance, and the balances adding up to owed when every order
///   is in pesos;
/// - the statement, fetched through the document source as a real PDF.
///
/// With the scoped `MBE_QA083_*` account (Read on 18, no 101), as well: its
/// summary comes back scoped to its own facility, and naming another facility
/// is refused with `facility.other_facility` (SC-005).
///
/// With `MBE_WRITE=true`, as well:
/// - applies 0.01 of a payment to an order in its currency, checks the order's
///   balance dropped by 0.01, then reverses the application and checks it is
///   back (so a run leaves only a reversed application behind);
/// - when `MBE_TEST_EMAIL` is set and the server has a mailer, emails the
///   statement to that one typed address. Never to a customer contact: dev
///   contacts may be real people.
///
///   flutter test test/integration/accounts_receivable_live_test.dart \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env \
///     [--dart-define=MBE_WRITE=true]
///
/// A step that needs data the tenant doesn't have (no open order, no payment
/// with credit) is reported as SKIPPED with the reason, not as a failure.
/// A run without credentials is skipped, like the other live tests.
const _username = String.fromEnvironment('MBE_POS_USERNAME');
const _password = String.fromEnvironment('MBE_POS_PASSWORD');
const _testEmail = String.fromEnvironment('MBE_TEST_EMAIL');
const _scopedUser = String.fromEnvironment('MBE_QA083_USERNAME');
const _scopedPassword = String.fromEnvironment('MBE_QA083_PASSWORD');
const _write = bool.fromEnvironment('MBE_WRITE');
const _canRun = _username != '' && _password != '';

class _Step {
  _Step(this.name, this.ok, this.detail);
  final String name;
  final bool ok;
  final String detail;
}

String? _code(Object e) => e is AppError ? e.problem?.codeName : null;

final _cent = Decimal.parse('0.01');

void main() {
  late Dio dio;
  late ReceivablesRepositoryImpl receivables;
  late CustomerPaymentRepositoryImpl payments;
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
    dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
    final token = await AuthRepositoryImpl(
      dio,
    ).login(username: _username, password: _password);
    dio.options.headers['Authorization'] = 'Bearer $token';
    receivables = ReceivablesRepositoryImpl(dio);
    payments = CustomerPaymentRepositoryImpl(dio);
  });

  test(
    'Cuentas por cobrar against a live mbe-api',
    () async {
      // ---- Read-only: the summary ----
      ReceivablesPage? page;
      await step('summary, default sort', () async {
        page = await receivables.list(
          sort: AccountsSort.owed,
          overdueOnly: false,
          skip: 0,
          limit: 50,
        );
        return 'total ${page!.total}, ${page!.items.length} row(s), '
            'all facilities ${page!.scope.allFacilities}';
      });
      final rows = page?.items ?? const <PartyAccountSummary>[];

      await step(
        'every row: buckets add up to owed, net = owed - credit',
        () async {
          for (final r in rows) {
            final b = r.buckets;
            final sum =
                b.current +
                b.days1to30 +
                b.days31to60 +
                b.days61to90 +
                b.over90;
            expect(
              (sum - r.owed).abs() <= _cent,
              isTrue,
              reason: 'party ${r.partyId}',
            );
            expect(r.net, r.owed - r.credit, reason: 'party ${r.partyId}');
            if (r.creditLimit == null) {
              expect(r.utilization, isNull, reason: 'party ${r.partyId}');
            }
          }
          return '${rows.length} row(s) checked';
        },
      );

      await step('sorted by owed, largest first', () async {
        for (var i = 1; i < rows.length; i++) {
          expect(rows[i - 1].owed >= rows[i].owed, isTrue);
        }
        return null;
      });

      await step('sort by overdue, largest first', () async {
        final byOverdue = await receivables.list(
          sort: AccountsSort.overdue,
          overdueOnly: false,
          skip: 0,
          limit: 50,
        );
        final items = byOverdue.items;
        for (var i = 1; i < items.length; i++) {
          expect(items[i - 1].overdue >= items[i].overdue, isTrue);
        }
        return '${items.length} row(s)';
      });

      await step('overdue only: every row is overdue', () async {
        final overdue = await receivables.list(
          sort: AccountsSort.owed,
          overdueOnly: true,
          skip: 0,
          limit: 50,
        );
        for (final r in overdue.items) {
          expect(r.overdue > _cent, isTrue, reason: 'party ${r.partyId}');
        }
        return 'total ${overdue.total}';
      });

      // ---- Read-only: one account ----
      PartyAccount? account;
      if (rows.isEmpty) {
        skipped(
          'account',
          'no customer has an open credit order (quickstart step 0)',
        );
      } else {
        await step('account of the first customer', () async {
          account = await receivables.account(customerId: rows.first.partyId);
          return '${account!.documents.length} order(s), '
              '${account!.payments.length} payment(s)';
        });
      }

      final acc = account;
      if (acc != null) {
        await step(
          'every order: total - deductions - applied = balance',
          () async {
            for (final d in acc.documents) {
              final computed = d.total - d.deductions - d.applied;
              final floored = computed < Decimal.zero ? Decimal.zero : computed;
              expect(
                (floored - d.balance).abs() <= _cent,
                isTrue,
                reason: 'order ${d.id}',
              );
              expect(
                d.balance > _cent,
                isTrue,
                reason: 'order ${d.id} is open',
              );
            }
            return null;
          },
        );

        final allPesos = acc.documents.every((d) => d.currency == Currency.mxn);
        if (allPesos) {
          await step('the balances add up to owed (all in pesos)', () async {
            final sum = acc.documents.fold(
              Decimal.zero,
              (a, d) => a + d.balance,
            );
            expect((sum - acc.summary.owed).abs() <= _cent, isTrue);
            return 'owed ${acc.summary.owed}';
          });
        } else {
          skipped('balances add up to owed', 'an order is in another currency');
        }

        // ---- Read-only: the statement ----
        await step('statement PDF through the document source', () async {
          final doc = await DocumentSourceImpl(dio).fetch(
            DocumentRef(
              kind: DocumentKind.customerStatement,
              recordId: acc.summary.partyId,
              title: 'Estado de cuenta',
            ),
          );
          expect(doc.bytes.length, greaterThan(100));
          return '${doc.filename}, ${doc.bytes.length} bytes';
        });
      }

      // ---- Read-only: the scoped reader ----
      if (_scopedUser.isEmpty || _scopedPassword.isEmpty) {
        skipped(
          'scoped reader',
          'MBE_QA083_* is not set (tool/seed_test_accounts.py)',
        );
      } else {
        final scopedDio = Dio(BaseOptions(baseUrl: apiBaseUrl));
        final token = await AuthRepositoryImpl(
          scopedDio,
        ).login(username: _scopedUser, password: _scopedPassword);
        scopedDio.options.headers['Authorization'] = 'Bearer $token';
        final scoped = ReceivablesRepositoryImpl(scopedDio);
        int? ownFacility;

        await step('scoped reader: its own facility only', () async {
          final mine = await scoped.list(
            sort: AccountsSort.owed,
            overdueOnly: false,
            skip: 0,
            limit: 5,
          );
          expect(mine.scope.allFacilities, isFalse);
          ownFacility = mine.scope.facilityId;
          expect(ownFacility, isNotNull);
          return 'facility $ownFacility, total ${mine.total}';
        });

        await step('scoped reader: another facility is refused', () async {
          final other = (ownFacility ?? 0) + 1;
          try {
            await scoped.list(
              sort: AccountsSort.owed,
              overdueOnly: false,
              facilityId: other,
              skip: 0,
              limit: 5,
            );
            fail('facility $other was not refused');
          } on AppError catch (e) {
            expect(_code(e), 'facility.other_facility');
            return 'facility $other: ${_code(e)}';
          }
        });
      }

      // ---- Writes ----
      if (!_write) {
        skipped('apply and reverse', 'MBE_WRITE is not set');
        skipped('email', 'MBE_WRITE is not set');
      } else if (acc == null) {
        skipped('apply and reverse', 'no account to write to');
        skipped('email', 'no account to write to');
      } else {
        // The first customer may have no payment to apply, so look through
        // the first page for an order and a payment in the same currency.
        OpenDocument? order;
        ApplicablePayment? payment;
        PartyAccount target = acc;
        for (final row in rows.take(15)) {
          final candidate = row.partyId == acc.summary.partyId
              ? acc
              : await receivables.account(customerId: row.partyId);
          for (final d in candidate.documents) {
            final match = candidate.payments
                .where((p) => p.currency == d.currency && p.unapplied > _cent)
                .firstOrNull;
            if (match != null) {
              order = d;
              payment = match;
              target = candidate;
              break;
            }
          }
          if (order != null) break;
        }
        if (order == null || payment == null) {
          skipped(
            'apply and reverse',
            'none of the first 15 customers has a payment with credit in an '
                'open order\'s currency',
          );
        } else {
          final o = order;
          final p = payment;
          await step('apply 0.01 and the balance drops by 0.01', () async {
            await payments.applyPayment(
              customerPaymentId: p.id,
              salesOrder: o.id,
              amount: '0.01',
            );
            final after = await receivables.account(
              customerId: target.summary.partyId,
            );
            final moved = after.documents.firstWhere((d) => d.id == o.id);
            expect(moved.balance, o.balance - _cent);
            return 'order ${o.id}: ${o.balance} → ${moved.balance}';
          });

          await step('reverse it and the balance is back', () async {
            final applications = await payments.listForOrder(saleId: o.id);
            final mine = applications.lastWhere(
              (a) => a.customerPayment == p.id && !a.cancelled,
            );
            await payments.reverseApplication(
              customerPaymentId: p.id,
              applicationId: mine.id,
              reason: 'QA083 live test',
            );
            final after = await receivables.account(
              customerId: target.summary.partyId,
            );
            final back = after.documents.firstWhere((d) => d.id == o.id);
            expect(back.balance, o.balance);
            return 'order ${o.id}: ${back.balance}';
          });
        }

        if (_testEmail.isEmpty) {
          skipped('email', 'MBE_TEST_EMAIL is not set');
        } else {
          await step('email the statement to MBE_TEST_EMAIL only', () async {
            try {
              final receipt = await receivables.emailStatement(
                customerId: acc.summary.partyId,
                contactIds: const [],
                to: const [_testEmail],
              );
              expect(receipt.recipients, hasLength(1));
              return 'sent ${receipt.sentAt}';
            } on AppError catch (e) {
              if (_code(e) == 'email.not_configured') {
                return 'SKIPPED: the server has no mailer';
              }
              rethrow;
            }
          });
        }
      }

      // ---- Report ----
      final out = StringBuffer('\n== Cuentas por cobrar live run ==\n');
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
