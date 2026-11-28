import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/documents/data/document_source_impl.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/dio_client.dart';
import 'package:mbe_ui/features/auth/data/auth_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/expense_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/cash_session_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/expense_voucher_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';

/// Spec 081's repository calls against a live mbe-api (quickstart.md, task
/// T027). Always runs (read-only): the list with each filter parameter,
/// newest-first order, a get by id and the ticket bytes of a confirmed
/// voucher. With `MBE_WRITE=true`: create, two lines, a line edit, notes set
/// and cleared, a line removed, confirm, print, void with a reason; also
/// create then cancel; the 0 and 3-decimal amounts refused (422); and a
/// confirm with no lines refused with `expense_voucher.total_not_positive`.
///
///   flutter test test/integration/expense_vouchers_live_test.dart \
///     --dart-define-from-file=.env.settings --dart-define-from-file=.env \
///     [--dart-define=MBE_WRITE=true]
///
/// The write flow needs the account's current cash session to be `open`; it
/// is skipped otherwise. The test never opens or closes a session. Drafts it
/// creates are cancelled at the end; a confirmed voucher is voided. Run
/// writes only against dev.
///
/// A run without credentials is skipped, like the other live tests.
const _username = String.fromEnvironment('MBE_POS_USERNAME');
const _password = String.fromEnvironment('MBE_POS_PASSWORD');
const _write = bool.fromEnvironment('MBE_WRITE');
const _canRun = _username != '' && _password != '';

class _Step {
  _Step(this.name, this.ok, this.detail);
  final String name;
  final bool ok;
  final String detail;
}

String? _code(Object e) => e is AppError ? e.problem?.codeName : null;

bool _isPdf(List<int> bytes) =>
    bytes.length > 5 && String.fromCharCodes(bytes.take(5)) == '%PDF-';

void main() {
  late Dio dio;
  late ExpenseVoucherRepositoryImpl vouchers;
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
    vouchers = ExpenseVoucherRepositoryImpl(dio);
  });

  test(
    'Tickets de gasto against a live mbe-api',
    () async {
      // ---- Read-only ----
      ExpenseVoucherPage? firstPage;
      await step('list, no filter', () async {
        firstPage = await vouchers.list(skip: 0, limit: 20);
        return 'total ${firstPage!.total}, ${firstPage!.items.length} row(s)';
      });
      final rows = firstPage?.items ?? const <ExpenseVoucherSummary>[];

      await step('newest first', () async {
        for (var i = 1; i < rows.length; i++) {
          expect(
            rows[i - 1].date.isBefore(rows[i].date),
            isFalse,
            reason:
                'row ${rows[i - 1].id} (${rows[i - 1].date}) before '
                '${rows[i].id} (${rows[i].date})',
          );
        }
        return '${rows.length} row(s) checked';
      });

      for (final status in ExpenseVoucherStatusFilter.values) {
        await step('list, status=${status.name}', () async {
          final page = await vouchers.list(status: status, skip: 0, limit: 20);
          final states = page.items.map((r) => r.state).toSet();
          return 'total ${page.total}, states $states';
        });
      }

      if (rows.isEmpty) {
        skipped('list, facility/creator/from/to', 'no vouchers on the tenant');
      } else {
        final r = rows.first;
        await step('list, facility', () async {
          final page = await vouchers.list(
            facility: r.facilityId,
            skip: 0,
            limit: 20,
          );
          expect(page.items.every((x) => x.facilityId == r.facilityId), isTrue);
          return 'total ${page.total}';
        });
        await step('list, creator', () async {
          final page = await vouchers.list(
            creator: r.creatorId,
            skip: 0,
            limit: 20,
          );
          expect(page.items.every((x) => x.creatorId == r.creatorId), isTrue);
          return 'total ${page.total}';
        });
        await step('list, from/to', () async {
          final day = DateTime(r.date.year, r.date.month, r.date.day);
          final page = await vouchers.list(
            from: day,
            to: day,
            skip: 0,
            limit: 20,
          );
          expect(page.items.map((x) => x.id), contains(r.id));
          return 'total ${page.total} on ${r.date}';
        });
        await step('list, paging', () async {
          final page = await vouchers.list(skip: 0, limit: 1);
          expect(page.items.length, lessThanOrEqualTo(1));
          expect(page.total, firstPage!.total);
          return 'total ${page.total}';
        });
        await step('get by id', () async {
          final v = await vouchers.get(r.id);
          expect(v.id, r.id);
          expect(v.state, r.state);
          expect(v.total, r.total);
          expect(v.lines.length, r.lineCount);
          return '#${v.id} ${v.state.name} total ${v.total}';
        });
      }

      await step('ticket of a confirmed voucher: PDF bytes', () async {
        final page = await vouchers.list(
          status: ExpenseVoucherStatusFilter.completed,
          skip: 0,
          limit: 1,
        );
        if (page.items.isEmpty) {
          return 'SKIPPED: no confirmed voucher';
        }
        final doc = await DocumentSourceImpl(dio).fetch(
          DocumentRef(
            kind: DocumentKind.expenseVoucher,
            recordId: page.items.first.id,
            title: 't',
          ),
        );
        expect(_isPdf(doc.bytes), isTrue);
        return '#${page.items.first.id}: ${doc.bytes.length} bytes';
      });

      // ---- Write flow ----
      if (!_write) {
        skipped('write flow', 'MBE_WRITE=true not set (read-only run)');
      } else {
        final session = await CashSessionRepositoryImpl(dio).getCurrent();
        final cats = await ExpenseRepositoryImpl(dio).list(skip: 0, limit: 5);
        if (session.state != SessionState.open) {
          skipped(
            'write flow',
            'the account\'s current cash session is '
                '${session.state.name}, not open (the test never opens or '
                'closes one)',
          );
        } else if (cats.items.isEmpty) {
          skipped('write flow', 'no expense categories on the tenant');
        } else {
          final cat = cats.items.first.expenseId;
          final drafts = <int>[];
          int? confirmedId;
          Decimal d(String s) => Decimal.parse(s);
          Future<void> refused(
            String name,
            Future<Object?> Function() call, {
            String? code,
          }) => step(name, () async {
            try {
              await call();
            } on AppError catch (e) {
              if (code != null) expect(_code(e), code);
              return '${_code(e)} ${e.message}';
            }
            fail('expected a refusal');
          });

          int? id;
          await step('create', () async {
            final v = await vouchers.create();
            id = v.id;
            drafts.add(v.id);
            expect(v.state, ExpenseVoucherState.draft);
            expect(v.total, d('0'));
            expect(v.lines, isEmpty);
            return '#${v.id}';
          });

          if (id != null) {
            final vid = id!;
            await refused(
              'confirm with no lines refused',
              () => vouchers.confirm(vid),
              code: 'expense_voucher.total_not_positive',
            );
            await refused(
              'amount 0 refused',
              () => vouchers.addLine(vid, expenseId: cat, amount: d('0')),
            );
            await refused(
              'amount with 3 decimals refused',
              () => vouchers.addLine(vid, expenseId: cat, amount: d('1.234')),
            );

            ExpenseVoucher? v;
            await step('add two lines', () async {
              v = await vouchers.addLine(
                vid,
                expenseId: cat,
                amount: d('10.50'),
                comment: 'QA081 a',
              );
              v = await vouchers.addLine(vid, expenseId: cat, amount: d('4'));
              expect(v!.lines.length, 2);
              expect(v!.total, d('14.50'));
              return 'total ${v!.total}';
            });
            await step('edit a line', () async {
              final line = v!.lines.first;
              v = await vouchers.updateLine(
                vid,
                line.id,
                amount: d('20.00'),
                comment: '',
              );
              final edited = v!.lines.firstWhere((l) => l.id == line.id);
              expect(edited.amount, d('20'));
              expect(edited.comment, anyOf(isNull, isEmpty));
              expect(v!.total, d('24'));
              return 'total ${v!.total}';
            });
            await step('notes set then cleared', () async {
              v = await vouchers.updateNotes(vid, 'QA081 note');
              expect(v!.comment, 'QA081 note');
              v = await vouchers.updateNotes(vid, '');
              expect(v!.comment, anyOf(isNull, isEmpty));
              v = await vouchers.updateNotes(vid, 'QA081 again');
              v = await vouchers.updateNotes(vid, null);
              expect(v!.comment, anyOf(isNull, isEmpty));
              return 'cleared';
            });
            await step('remove a line', () async {
              v = await vouchers.removeLine(vid, v!.lines.last.id);
              expect(v!.lines.length, 1);
              expect(v!.total, d('20'));
              return 'total ${v!.total}';
            });
            await step('confirm', () async {
              v = await vouchers.confirm(vid);
              expect(v!.state, ExpenseVoucherState.confirmed);
              expect(v!.total, d('20'));
              confirmedId = vid;
              drafts.remove(vid);
              return 'confirmed';
            });
            await refused(
              'edit after confirm refused',
              () => vouchers.updateNotes(vid, 'x'),
              code: 'document.not_editable',
            );
            await step('print: PDF bytes', () async {
              final doc = await DocumentSourceImpl(dio).fetch(
                DocumentRef(
                  kind: DocumentKind.expenseVoucher,
                  recordId: vid,
                  title: 't',
                ),
              );
              expect(_isPdf(doc.bytes), isTrue);
              return '${doc.bytes.length} bytes';
            });
            await step('void with a reason', () async {
              v = await vouchers.voidVoucher(vid, 'QA081 prueba');
              expect(v!.state, ExpenseVoucherState.voided);
              confirmedId = null;
              return 'voided';
            });
          }

          await step('create then cancel', () async {
            final v = await vouchers.create();
            drafts.add(v.id);
            final c = await vouchers.cancel(v.id);
            expect(c.state, ExpenseVoucherState.cancelled);
            drafts.remove(v.id);
            return '#${v.id}';
          });

          // ---- Cleanup ----
          final left = <String>[];
          for (final draftId in drafts) {
            try {
              await vouchers.cancel(draftId);
            } on Object catch (e) {
              left.add('draft $draftId: $e');
            }
          }
          if (confirmedId != null) {
            try {
              await vouchers.voidVoucher(confirmedId!, 'QA081 cleanup');
            } on Object catch (e) {
              left.add('confirmed $confirmedId: $e');
            }
          }
          steps.add(_Step('cleanup', true, left.join(', ')));
        }
      }

      // ---- Report ----
      final out = StringBuffer('\n== Tickets de gasto live run ==\n');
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
