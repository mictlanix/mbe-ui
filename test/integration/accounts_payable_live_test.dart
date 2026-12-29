import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/documents/data/document_source_impl.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/accounts/data/payables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';

/// Spec 084's calls against a live mbe-api (quickstart.md, task T022).
///
/// Always runs (read-only), as the admin `MBE_POS_*` account:
/// - the summary, with its cutoff. Balances count only from mbe-api's
///   `supplier_balance_cutoff`, and no API sets it, so on a tenant without it
///   the summary is empty and says so: that is checked, and the steps that
///   need open orders are reported as SKIPPED with the reason;
/// - when there are rows, the server's invariants on every row (the five
///   buckets add up to owed, net is owed less credit) and the sort and overdue
///   facets, and each row's owed, credit and net against that supplier's
///   balance in Pagos a proveedores (SC-002);
/// - one supplier's account. A supplier with nothing open is an ordinary empty
///   account (a deep link before go-live), so the first supplier in the
///   catalog is read when no row exists;
/// - the statement, fetched through the document source as a real PDF.
///
/// With the rights-limited `MBE_QA084_*` account (Read on 19 alone), as well:
/// it reads the same company-wide summary, and the supplier-payments balance
/// is refused to it.
///
/// With `MBE_WRITE=true` and `MBE_TEST_EMAIL` set, as well: emails the
/// statement to that one typed address, if the server has a mailer. Never to
/// a supplier contact: dev contacts may be real people. Applying a payment is
/// not run live, because it needs a cutoff the tenant may not have and would
/// leave an application behind; it is covered by unit and widget tests.
///
///   flutter test test/integration/accounts_payable_live_test.dart \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env \
///     [--dart-define=MBE_WRITE=true]
///
/// A run without credentials is skipped, like the other live tests.
const _username = String.fromEnvironment('MBE_POS_USERNAME');
const _password = String.fromEnvironment('MBE_POS_PASSWORD');
const _testEmail = String.fromEnvironment('MBE_TEST_EMAIL');
const _limitedUser = String.fromEnvironment('MBE_QA084_USERNAME');
const _limitedPassword = String.fromEnvironment('MBE_QA084_PASSWORD');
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
  late PayablesRepositoryImpl payables;
  late SupplierPaymentRepositoryImpl supplierPayments;
  late SupplierRepositoryImpl suppliers;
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
    payables = PayablesRepositoryImpl(dio);
    supplierPayments = SupplierPaymentRepositoryImpl(dio);
    suppliers = SupplierRepositoryImpl(dio);
  });

  test(
    'Cuentas por pagar against a live mbe-api',
    () async {
      // ---- Read-only: the summary ----
      AccountsPage? page;
      await step('summary is company-wide and carries the cutoff', () async {
        page = await payables.list(
          sort: AccountsSort.owed,
          overdueOnly: false,
          skip: 0,
          limit: 50,
        );
        expect(page!.scope.allFacilities, isTrue);
        expect(page!.scope.facilityId, isNull);
        return 'cutoff ${page!.cutoff}, total ${page!.total}, '
            '${page!.items.length} row(s)';
      });
      final rows = page?.items ?? const <PartyAccountSummary>[];

      await step('before go-live nothing is listed', () async {
        if (page?.cutoff != null) return 'cutoff is set';
        expect(page!.items, isEmpty);
        expect(page!.total, 0);
        expect(page!.totals!.owed, Decimal.zero);
        return 'cutoff null: empty, as expected';
      });

      if (rows.isEmpty) {
        skipped(
          'row invariants, sorts, overdue and the supplier balance',
          'no supplier has an open purchase order (the tenant\'s cutoff is '
              '${page?.cutoff ?? 'not set'}; quickstart step 0)',
        );
      } else {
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
                reason: 'supplier ${r.partyId}',
              );
              expect(r.net, r.owed - r.credit, reason: 'supplier ${r.partyId}');
              if (r.creditLimit == null) {
                expect(r.utilization, isNull, reason: 'supplier ${r.partyId}');
              }
              expect(r.salesAgentId, isNull);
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

        await step('overdue only: every row is overdue', () async {
          final overdue = await payables.list(
            sort: AccountsSort.overdue,
            overdueOnly: true,
            skip: 0,
            limit: 50,
          );
          for (final r in overdue.items) {
            expect(r.overdue > _cent, isTrue, reason: 'supplier ${r.partyId}');
          }
          return 'total ${overdue.total}';
        });

        await step(
          'owed, credit and net equal the supplier balance in Pagos',
          () async {
            for (final r in rows.take(5)) {
              final balance = await supplierPayments.supplierBalance(r.partyId);
              expect(balance.owed, r.owed, reason: 'supplier ${r.partyId}');
              expect(balance.credit, r.credit, reason: 'supplier ${r.partyId}');
              expect(balance.net, r.net, reason: 'supplier ${r.partyId}');
            }
            return null;
          },
        );
      }

      // ---- Read-only: one account ----
      int? supplierId = rows.firstOrNull?.partyId;
      if (supplierId == null) {
        await step('first supplier of the catalog, for a deep link', () async {
          final list = await suppliers.list(limit: 1);
          supplierId = list.items.firstOrNull?.supplierId;
          return 'supplier $supplierId';
        });
      }
      final id = supplierId;
      PartyAccount? account;
      if (id == null) {
        skipped('account', 'the tenant has no supplier');
      } else {
        await step('account of that supplier', () async {
          account = await payables.account(supplierId: id);
          return '${account!.documents.length} order(s), '
              '${account!.payments.length} payment(s)';
        });
      }

      final acc = account;
      if (acc != null) {
        await step(
          'every order: total - deductions - applied = balance, no folio, no '
          'facility',
          () async {
            for (final d in acc.documents) {
              final computed = d.total - d.deductions - d.applied;
              final floored = computed < Decimal.zero ? Decimal.zero : computed;
              expect(
                (floored - d.balance).abs() <= _cent,
                isTrue,
                reason: 'order ${d.id}',
              );
              expect(d.balance > _cent, isTrue, reason: 'order ${d.id} open');
              expect(d.serial, isNull);
              expect(d.facilityId, isNull);
              if (d.dueDate == null) {
                expect(d.daysPastDue, 0, reason: 'order ${d.id}');
              }
            }
            return '${acc.documents.length} order(s) checked';
          },
        );

        // ---- Read-only: the statement ----
        await step('statement PDF through the document source', () async {
          final doc = await DocumentSourceImpl(dio).fetch(
            DocumentRef(
              kind: DocumentKind.supplierStatement,
              recordId: acc.summary.partyId,
              title: 'Estado de cuenta',
            ),
          );
          expect(doc.bytes.length, greaterThan(100));
          // The source refuses a non-PDF body, so this is a real PDF.
          expect(String.fromCharCodes(doc.bytes.take(4)), '%PDF');
          return '${doc.filename}, ${doc.bytes.length} bytes';
        });
      }

      // ---- Read-only: the rights-limited reader ----
      if (_limitedUser.isEmpty || _limitedPassword.isEmpty) {
        skipped(
          'rights-limited reader',
          'MBE_QA084_* is not set (tool/seed_test_accounts.py)',
        );
      } else {
        final limitedDio = Dio(BaseOptions(baseUrl: apiBaseUrl));
        final token = await AuthRepositoryImpl(
          limitedDio,
        ).login(username: _limitedUser, password: _limitedPassword);
        limitedDio.options.headers['Authorization'] = 'Bearer $token';

        await step(
          'rights-limited reader: the same company-wide view',
          () async {
            final mine = await PayablesRepositoryImpl(limitedDio).list(
              sort: AccountsSort.owed,
              overdueOnly: false,
              skip: 0,
              limit: 5,
            );
            expect(mine.scope.allFacilities, isTrue);
            expect(mine.total, page?.total);
            return 'total ${mine.total}, cutoff ${mine.cutoff}';
          },
        );

        await step(
          'rights-limited reader: Pagos a proveedores is refused',
          () async {
            try {
              await SupplierPaymentRepositoryImpl(
                limitedDio,
              ).supplierBalance(id ?? 1);
              fail('the supplier balance was not refused');
            } on AppError catch (e) {
              return 'refused: ${_code(e) ?? e.runtimeType}';
            }
          },
        );
      }

      // ---- Writes ----
      if (!_write) {
        skipped('email', 'MBE_WRITE is not set');
      } else if (acc == null) {
        skipped('email', 'no account to write to');
      } else if (_testEmail.isEmpty) {
        skipped('email', 'MBE_TEST_EMAIL is not set');
      } else {
        await step('email the statement to MBE_TEST_EMAIL only', () async {
          try {
            final receipt = await payables.emailStatement(
              supplierId: acc.summary.partyId,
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

      // ---- Report ----
      final out = StringBuffer('\n== Cuentas por pagar live run ==\n');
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
