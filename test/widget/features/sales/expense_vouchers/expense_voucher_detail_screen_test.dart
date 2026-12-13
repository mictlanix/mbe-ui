import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/documents/presentation/document_actions.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/catalog/data/expense_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/expense.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/expense_repository.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../../unit/features/sales/expense_vouchers/expense_voucher_fixtures.dart';
import 'expense_vouchers_harness.dart';
import 'voucher_dialog_harness.dart'
    show MockExpenseRepository, aVoucherRefusal;

/// Every preview the screen asked for, answered without opening a dialog.
class _FakeDocumentActions extends DocumentActions {
  _FakeDocumentActions(super.ref, this.previews);

  final List<DocumentRef> previews;

  @override
  Future<void> preview(BuildContext context, DocumentRef ref) async =>
      previews.add(ref);
}

/// Spec 081 US1 (T017), US2 (T020), US4 (T023), US5 (T025): a voucher's
/// detail, own-draft editing, Confirmar, Anular, Imprimir and Cancelar.
void main() {
  late ExpenseVouchersHarness h;
  late MockExpenseRepository catalog;
  late AppLocalizations l10n;
  late List<DocumentRef> previews;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  setUp(() {
    h = ExpenseVouchersHarness();
    previews = [];
    catalog = MockExpenseRepository();
    when(() => catalog.list(limit: any(named: 'limit'))).thenAnswer(
      (_) async => const ExpenseListResult(
        items: [Expense(expenseId: 7, name: 'Papeleria')],
        total: 1,
      ),
    );
  });

  /// Employee 5, with [voucherRights] on 82 (read + update by default) and
  /// [expenseRights] on Expenses (81).
  User clerk({
    int voucherRights = 6,
    int expenseRights = 2,
    bool administrator = false,
  }) => User(
    userId: 'clerk',
    email: 'clerk@example.com',
    employeeId: 5,
    administrator: administrator,
    status: EntityStatus.active,
    sessionVersion: 1,
    privileges: [
      Privilege(
        systemObject: SystemObject.expenseTicket,
        rawValue: voucherRights,
      ),
      if (expenseRights != 0)
        Privilege(systemObject: SystemObject.expenses, rawValue: expenseRights),
    ],
  );

  /// Serves [voucher] (and its session) and pumps its detail screen.
  Future<void> open(
    WidgetTester tester,
    ExpenseVoucher voucher, {
    User? who,
    CurrentSession? caller,
    bool voucherSessionClosed = false,
    bool voucherSessionUnreadable = false,
    bool settle = true,
  }) async {
    when(() => h.vouchers.get(voucher.id)).thenAnswer((_) async => voucher);
    when(() => h.sessions.get(cashSessionId: voucher.cashSessionId)).thenAnswer(
      (_) async => voucherSessionUnreadable
          ? throw const AppError.network()
          : voucherSessionClosed
          ? aCashSession(
              voucher.cashSessionId,
            ).copyWith(end: DateTime(2026, 11, 28, 18))
          : aCashSession(voucher.cashSessionId),
    );
    await h.pump(
      tester,
      who: who ?? clerk(),
      session: caller,
      location: '/sales/expense-vouchers/${voucher.id}',
      realDetail: true,
      settle: settle,
      extraOverrides: [
        expenseRepositoryProvider.overrideWithValue(catalog),
        documentActionsProvider.overrideWith(
          (ref) => _FakeDocumentActions(ref, previews),
        ),
      ],
    );
  }

  /// Every control the later stories add, plus the draft's own.
  void expectNoControls() {
    for (final k in [
      'expense_voucher_actions',
      'expense_voucher_add_line',
      'expense_voucher_confirm',
      'expense_voucher_edit_notes',
      'expense_voucher_void',
      'expense_voucher_cancel',
      'expense_voucher_print',
    ]) {
      expect(key(k), findsNothing, reason: k);
    }
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
  }

  testWidgets('an own draft shows its title, facts, lines, total and '
      'controls', (tester) async {
    await open(
      tester,
      aVoucher(
        comment: 'Caja chica',
        lines: [
          aVoucherLine(comment: 'Resma carta'),
          aVoucherLine(id: 901, expenseName: 'Peajes', amount: '50.00'),
        ],
      ),
    );

    expect(find.text(l10n.expenseVoucherTitle('410')), findsOneWidget);
    expect(find.text('Borrador'), findsOneWidget);
    expect(find.text('Ana Perez'), findsOneWidget);
    expect(find.text('Sesión 77 · Caja 1'), findsOneWidget);
    expect(find.textContaining('(cerrada)'), findsNothing);
    expect(find.text('Caja chica'), findsOneWidget);
    expect(find.text('Papeleria'), findsOneWidget);
    expect(find.text('Resma carta'), findsOneWidget);
    expect(find.text('Peajes'), findsOneWidget);
    expect(key('expense_voucher_total'), findsOneWidget);
    expect(
      tester.widget<Text>(key('expense_voucher_total')).data,
      contains('200.00'),
    );
    // Not an administrator: no Sucursal fact.
    expect(find.text(l10n.expenseVoucherFactFacility), findsNothing);
    expect(key('expense_voucher_edit_notes'), findsOneWidget);
    expect(key('expense_voucher_line_edit_900'), findsOneWidget);
    expect(key('expense_voucher_line_remove_901'), findsOneWidget);
    expect(key('expense_voucher_add_line'), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(key('expense_voucher_add_line')).onPressed,
      isNotNull,
    );
    expect(
      tester.widget<FilledButton>(key('expense_voucher_confirm')).onPressed,
      isNotNull,
    );
    expect(key('voucher_session_banner'), findsNothing);
    // A draft can be cancelled, not voided or printed.
    expect(key('expense_voucher_cancel'), findsOneWidget);
    expect(key('expense_voucher_void'), findsNothing);
    expect(key('expense_voucher_print'), findsNothing);
  });

  testWidgets('an administrator sees the facility', (tester) async {
    await open(tester, aVoucher(), who: clerk(administrator: true));

    expect(find.text(l10n.expenseVoucherFactFacility), findsOneWidget);
    expect(find.text('Sucursal 2'), findsOneWidget);
  });

  testWidgets('a failed session read leaves the number alone', (tester) async {
    final voucher = aVoucher();
    when(() => h.vouchers.get(410)).thenAnswer((_) async => voucher);
    when(
      () => h.sessions.get(cashSessionId: 77),
    ).thenThrow(const AppError.network());
    await h.pump(
      tester,
      who: clerk(),
      location: '/sales/expense-vouchers/410',
      realDetail: true,
      extraOverrides: [expenseRepositoryProvider.overrideWithValue(catalog)],
    );

    expect(tester.widget<Text>(key('expense_voucher_session')).data, '77');
  });

  testWidgets('a draft from another session says it moves on confirm', (
    tester,
  ) async {
    await open(tester, aVoucher(cashSessionId: 70), voucherSessionClosed: true);

    expect(key('voucher_session_banner'), findsOneWidget);
    expect(
      find.text(l10n.expenseVoucherBannerDraftMoves('77')),
      findsOneWidget,
    );
    expect(find.textContaining('(cerrada)'), findsOneWidget);
    expect(key('expense_voucher_confirm'), findsOneWidget);
  });

  testWidgets('an own draft with no valid session keeps editing, loses '
      'Confirmar and shows the banner', (tester) async {
    await open(
      tester,
      aVoucher(),
      caller: const CurrentSession(state: SessionState.none),
    );

    expect(find.text(l10n.expenseVoucherBannerDraftNoSession), findsOneWidget);
    expect(key('expense_voucher_confirm'), findsNothing);
    expect(key('expense_voucher_edit_notes'), findsOneWidget);
    expect(key('expense_voucher_line_edit_900'), findsOneWidget);
    expect(key('expense_voucher_add_line'), findsOneWidget);
  });

  testWidgets('a stale session shows its banner with a link', (tester) async {
    await open(
      tester,
      aVoucher(),
      caller: CurrentSession(
        state: SessionState.stale,
        session: aCashSession(60),
      ),
    );

    expect(
      find.text(l10n.expenseVoucherBannerDraftStaleSession('60')),
      findsOneWidget,
    );
    expect(key('expense_voucher_confirm'), findsNothing);
    expect(key('expense_voucher_edit_notes'), findsOneWidget);

    await tester.tap(key('voucher_session_banner_view'));
    await tester.pumpAndSettle();
    expect(find.text('session 60'), findsOneWidget);
  });

  testWidgets('a new draft with no lines shows the empty text and a disabled '
      'Confirmar with its tooltip', (tester) async {
    await open(tester, aVoucher(lines: const []));

    expect(find.text(l10n.expenseVoucherLinesEmpty), findsOneWidget);
    expect(
      tester.widget<FilledButton>(key('expense_voucher_confirm')).onPressed,
      isNull,
    );
    expect(
      find.byTooltip(l10n.expenseVoucherConfirmDisabledTooltip),
      findsOneWidget,
    );
    expect(
      tester.widget<Text>(key('expense_voucher_total')).data,
      contains('0.00'),
    );
  });

  testWidgets('a zero total disables Confirmar even with lines', (
    tester,
  ) async {
    await open(tester, aVoucher(lines: [aVoucherLine(amount: '0.00')]));

    expect(
      tester.widget<FilledButton>(key('expense_voucher_confirm')).onPressed,
      isNull,
    );
  });

  testWidgets('a cancelled voucher with no lines says so, without asking for '
      'an expense (#422)', (tester) async {
    await open(
      tester,
      aVoucher(state: ExpenseVoucherState.cancelled, lines: const []),
    );

    expect(find.text(l10n.expenseVoucherNoLines), findsOneWidget);
    expect(find.text(l10n.expenseVoucherLinesEmpty), findsNothing);
  });

  testWidgets("someone else's empty draft says it has no lines (#422)", (
    tester,
  ) async {
    await open(tester, aVoucher(creatorId: 9, lines: const []));

    expect(find.text(l10n.expenseVoucherNoLines), findsOneWidget);
    expect(find.text(l10n.expenseVoucherLinesEmpty), findsNothing);
  });

  testWidgets("someone else's draft has no controls", (tester) async {
    await open(tester, aVoucher(creatorId: 9));

    expect(find.text('Papeleria'), findsOneWidget);
    expect(key('expense_voucher_total'), findsOneWidget);
    expectNoControls();
    expect(key('voucher_session_banner'), findsNothing);
  });

  testWidgets('a confirmed voucher is read-only', (tester) async {
    await open(
      tester,
      aVoucher(state: ExpenseVoucherState.confirmed),
      who: clerk(voucherRights: 4),
    );

    expect(find.text('Confirmado'), findsOneWidget);
    expect(find.text('Papeleria'), findsOneWidget);
    expect(key('expense_voucher_total'), findsOneWidget);
    expectNoControls();
  });

  testWidgets('without Update on 82 there are no controls', (tester) async {
    await open(tester, aVoucher(), who: clerk(voucherRights: 2));

    expect(find.text('Papeleria'), findsOneWidget);
    expectNoControls();
    expect(key('voucher_session_banner'), findsNothing);
  });

  testWidgets('without Read on Expenses, Agregar gasto is disabled with the '
      'reason', (tester) async {
    await open(tester, aVoucher(), who: clerk(expenseRights: 0));

    expect(
      tester.widget<OutlinedButton>(key('expense_voucher_add_line')).onPressed,
      isNull,
    );
    expect(
      find.byTooltip(l10n.expenseVoucherAddDisabledNoAccess),
      findsOneWidget,
    );
    expect(key('expense_voucher_line_edit_900'), findsOneWidget);
    verifyNever(() => catalog.list(limit: any(named: 'limit')));
  });

  testWidgets('an empty Expenses catalog disables Agregar gasto with the '
      'reason', (tester) async {
    when(
      () => catalog.list(limit: any(named: 'limit')),
    ).thenAnswer((_) async => const ExpenseListResult(items: [], total: 0));
    await open(tester, aVoucher());

    expect(
      tester.widget<OutlinedButton>(key('expense_voucher_add_line')).onPressed,
      isNull,
    );
    expect(find.byTooltip(l10n.expenseVoucherAddDisabledEmpty), findsOneWidget);
  });

  testWidgets('Agregar gasto opens the line dialog', (tester) async {
    await open(tester, aVoucher());

    await tester.tap(key('expense_voucher_add_line'));
    await tester.pumpAndSettle();

    expect(key('expense_line_dialog'), findsOneWidget);
  });

  testWidgets('Confirmar opens the confirm prompt', (tester) async {
    await open(tester, aVoucher());

    await tester.tap(key('expense_voucher_confirm'));
    await tester.pumpAndSettle();

    expect(key('voucher_confirm_dialog'), findsOneWidget);
  });

  testWidgets('a stale refusal stays in the dialog and reloads the voucher', (
    tester,
  ) async {
    await open(tester, aVoucher());
    when(() => h.vouchers.updateNotes(410, any())).thenThrow(
      aVoucherRefusal(
        api.ErrorCode.documentPeriodNotEditable,
        'document.not_editable',
      ),
    );

    await tester.tap(key('expense_voucher_edit_notes'));
    await tester.pumpAndSettle();
    await tester.enterText(key('voucher_notes_field'), 'Nueva nota');
    await tester.pump();
    await tester.tap(key('voucher_notes_submit'));
    await tester.pumpAndSettle();

    expect(key('voucher_notes_refusal'), findsOneWidget);
    expect(find.textContaining('SERVER TEXT'), findsNothing);
    // Loaded once on open, once after the stale refusal.
    verify(() => h.vouchers.get(410)).called(2);
  });

  group('void and the closed session (T020)', () {
    final confirmed = aVoucher(state: ExpenseVoucherState.confirmed);
    final voided = aVoucher(state: ExpenseVoucherState.voided);

    testWidgets('Anular is shown on a confirmed voucher with an open '
        'session', (tester) async {
      await open(tester, confirmed, who: clerk(voucherRights: 15));

      expect(key('expense_voucher_void'), findsOneWidget);
      expect(key('expense_voucher_add_line'), findsNothing);
      expect(key('expense_voucher_confirm'), findsNothing);
    });

    testWidgets('Anular is absent without Delete on 82', (tester) async {
      await open(tester, confirmed, who: clerk(voucherRights: 7));

      expect(key('expense_voucher_void'), findsNothing);
    });

    testWidgets('a closed session shows (cerrada) and no Anular', (
      tester,
    ) async {
      await open(
        tester,
        confirmed,
        who: clerk(voucherRights: 15),
        voucherSessionClosed: true,
      );

      expect(
        find.textContaining(l10n.expenseVoucherFactSessionClosed),
        findsOneWidget,
      );
      expect(key('expense_voucher_void'), findsNothing);
      expect(key('expense_voucher_cancel'), findsNothing);
    });

    testWidgets('an unreadable session still offers Anular', (tester) async {
      await open(
        tester,
        confirmed,
        who: clerk(voucherRights: 15),
        voucherSessionUnreadable: true,
      );

      expect(key('expense_voucher_void'), findsOneWidget);
    });

    testWidgets('a stale caller session still offers Anular', (tester) async {
      await open(
        tester,
        confirmed,
        who: clerk(voucherRights: 15),
        caller: const CurrentSession(state: SessionState.stale),
      );

      expect(key('expense_voucher_void'), findsOneWidget);
    });

    testWidgets("someone else's confirmed voucher can be voided with Delete, "
        'and needs no session of its own', (tester) async {
      await open(
        tester,
        aVoucher(state: ExpenseVoucherState.confirmed, creatorId: 9),
        who: clerk(voucherRights: 15),
        caller: const CurrentSession(state: SessionState.none),
      );

      expect(key('expense_voucher_void'), findsOneWidget);
    });

    testWidgets('a voided voucher shows Anulado and no actions', (
      tester,
    ) async {
      await open(tester, voided, who: clerk(voucherRights: 4 | 8));

      expect(find.text('Anulado'), findsOneWidget);
      expectNoControls();
    });

    testWidgets('a cancelled voucher has no Anular', (tester) async {
      await open(
        tester,
        aVoucher(state: ExpenseVoucherState.cancelled),
        who: clerk(voucherRights: 15),
      );

      expect(find.text('Cancelado'), findsOneWidget);
      expectNoControls();
    });

    testWidgets('the full void flow ends on an Anulado voucher', (
      tester,
    ) async {
      await open(tester, confirmed, who: clerk(voucherRights: 15));
      when(
        () => h.vouchers.voidVoucher(410, 'Error de captura'),
      ).thenAnswer((_) async => aVoucher(state: ExpenseVoucherState.voided));

      await tester.tap(key('expense_voucher_void'));
      await tester.pumpAndSettle();
      await tester.enterText(key('voucher_void_reason'), 'Error de captura');
      await tester.pump();
      await tester.tap(key('voucher_void_submit'));
      await tester.pumpAndSettle();

      verify(() => h.vouchers.voidVoucher(410, 'Error de captura')).called(1);
      expect(key('voucher_void_dialog'), findsNothing);
      expect(find.text('Ticket anulado'), findsOneWidget);
      expect(find.text('Anulado'), findsOneWidget);
      expect(key('expense_voucher_void'), findsNothing);
    });

    testWidgets('a cash_session.closed refusal shows in the dialog, reloads '
        'the voucher and then drops Anular', (tester) async {
      await open(tester, confirmed, who: clerk(voucherRights: 15));
      when(() => h.vouchers.voidVoucher(410, any())).thenThrow(
        aVoucherRefusal(
          api.ErrorCode.cashSessionPeriodClosed,
          'cash_session.closed',
        ),
      );
      // The session closed meanwhile: the reload reads it closed.
      when(() => h.sessions.get(cashSessionId: 77)).thenAnswer(
        (_) async => aCashSession(77).copyWith(end: DateTime(2026, 11, 28, 18)),
      );

      await tester.tap(key('expense_voucher_void'));
      await tester.pumpAndSettle();
      await tester.enterText(key('voucher_void_reason'), 'Error');
      await tester.pump();
      await tester.tap(key('voucher_void_submit'));
      await tester.pumpAndSettle();

      expect(key('voucher_void_refusal'), findsOneWidget);
      verify(() => h.vouchers.get(410)).called(2);

      await tester.tap(find.text(l10n.expenseVoucherBackAction));
      await tester.pumpAndSettle();
      expect(key('expense_voucher_void'), findsNothing);
      expect(
        find.textContaining(l10n.expenseVoucherFactSessionClosed),
        findsOneWidget,
      );
    });
  });

  group('print (T023)', () {
    final confirmed = aVoucher(state: ExpenseVoucherState.confirmed);

    testWidgets('Imprimir is shown for a confirmed voucher with an open '
        'session', (tester) async {
      await open(tester, confirmed);

      expect(key('expense_voucher_print'), findsOneWidget);
      expect(key('expense_voucher_void'), findsNothing);
    });

    testWidgets('Imprimir is kept when the session is closed', (tester) async {
      await open(tester, confirmed, voucherSessionClosed: true);

      expect(key('expense_voucher_print'), findsOneWidget);
    });

    for (final state in [
      ExpenseVoucherState.draft,
      ExpenseVoucherState.cancelled,
      ExpenseVoucherState.voided,
    ]) {
      testWidgets('Imprimir is absent on a ${state.name} voucher', (
        tester,
      ) async {
        await open(
          tester,
          aVoucher(state: state),
          who: clerk(voucherRights: 15),
        );

        expect(key('expense_voucher_print'), findsNothing);
      });
    }

    testWidgets('Imprimir is absent without Read on 82', (tester) async {
      await open(tester, confirmed, who: clerk(voucherRights: 4));

      expect(key('expense_voucher_print'), findsNothing);
    });

    testWidgets('Imprimir previews the voucher ticket', (tester) async {
      await open(tester, confirmed);

      await tester.tap(key('expense_voucher_print'));
      await tester.pumpAndSettle();

      expect(previews, hasLength(1));
      expect(previews.single.kind, DocumentKind.expenseVoucher);
      expect(previews.single.recordId, 410);
      expect(previews.single.title, l10n.expenseVoucherTitle('410'));
    });
  });

  group('cancel (T025)', () {
    for (final (name, caller) in [
      ('a valid', null),
      ('a stale', const CurrentSession(state: SessionState.stale)),
      ('no', const CurrentSession(state: SessionState.none)),
    ]) {
      testWidgets('Cancelar ticket is shown for an own draft with $name '
          'session', (tester) async {
        await open(tester, aVoucher(), caller: caller);

        expect(key('expense_voucher_cancel'), findsOneWidget);
      });
    }

    testWidgets("Cancelar ticket is absent on someone else's draft", (
      tester,
    ) async {
      await open(tester, aVoucher(creatorId: 9));

      expect(key('expense_voucher_cancel'), findsNothing);
    });

    testWidgets('Cancelar ticket is absent without Update on 82', (
      tester,
    ) async {
      await open(tester, aVoucher(), who: clerk(voucherRights: 2));

      expect(key('expense_voucher_cancel'), findsNothing);
    });

    for (final state in [
      ExpenseVoucherState.confirmed,
      ExpenseVoucherState.cancelled,
      ExpenseVoucherState.voided,
    ]) {
      testWidgets('Cancelar ticket is absent on a ${state.name} voucher', (
        tester,
      ) async {
        await open(
          tester,
          aVoucher(state: state),
          who: clerk(voucherRights: 15),
        );

        expect(key('expense_voucher_cancel'), findsNothing);
      });
    }

    testWidgets('the flow ends on a Cancelado voucher with no actions', (
      tester,
    ) async {
      await open(tester, aVoucher());
      when(
        () => h.vouchers.cancel(410),
      ).thenAnswer((_) async => aVoucher(state: ExpenseVoucherState.cancelled));

      await tester.tap(key('expense_voucher_cancel'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.expenseVoucherCancelTitle('410')), findsOneWidget);
      await tester.tap(key('voucher_cancel_submit'));
      await tester.pumpAndSettle();

      verify(() => h.vouchers.cancel(410)).called(1);
      expect(find.text('Cancelado'), findsOneWidget);
      expectNoControls();
    });

    testWidgets('the list entry shows Cancelado after returning', (
      tester,
    ) async {
      final draft = aVoucher();
      h.serve([aVoucherSummary()]);
      when(() => h.vouchers.get(410)).thenAnswer((_) async => draft);
      when(
        () => h.sessions.get(cashSessionId: 77),
      ).thenAnswer((_) async => aCashSession(77));
      final router = await h.pump(
        tester,
        who: clerk(),
        realDetail: true,
        extraOverrides: [expenseRepositoryProvider.overrideWithValue(catalog)],
      );
      await tester.tap(find.text('410'));
      await tester.pumpAndSettle();
      when(
        () => h.vouchers.cancel(410),
      ).thenAnswer((_) async => aVoucher(state: ExpenseVoucherState.cancelled));
      h.serve([aVoucherSummary(state: ExpenseVoucherState.cancelled)]);

      await tester.tap(key('expense_voucher_cancel'));
      await tester.pumpAndSettle();
      await tester.tap(key('voucher_cancel_submit'));
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();

      expect(find.text('Cancelado'), findsOneWidget);
    });
  });

  testWidgets('shows a progress indicator while loading', (tester) async {
    final pending = Completer<ExpenseVoucher>();
    when(() => h.vouchers.get(410)).thenAnswer((_) => pending.future);
    await h.pump(
      tester,
      who: clerk(),
      location: '/sales/expense-vouchers/410',
      realDetail: true,
      settle: false,
      extraOverrides: [expenseRepositoryProvider.overrideWithValue(catalog)],
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(l10n.navExpenseVouchers), findsOneWidget);

    pending.complete(aVoucher());
    when(
      () => h.sessions.get(cashSessionId: 77),
    ).thenAnswer((_) async => aCashSession(77));
    await tester.pumpAndSettle();
    expect(find.text(l10n.expenseVoucherTitle('410')), findsOneWidget);
  });

  testWidgets('a 404 shows the not-found state with a way back', (
    tester,
  ) async {
    when(() => h.vouchers.get(410)).thenThrow(const AppError.notFound());
    await h.pump(
      tester,
      who: clerk(),
      location: '/sales/expense-vouchers/410',
      realDetail: true,
    );

    expect(key('expense_voucher_not_found'), findsOneWidget);
    await tester.tap(key('expense_voucher_back_to_list'));
    await tester.pumpAndSettle();
    expect(key('expense_voucher_not_found'), findsNothing);
  });

  testWidgets('a 403 is the same not-found state', (tester) async {
    when(
      () => h.vouchers.get(410),
    ).thenThrow(const AppError.server(statusCode: 403, message: 'forbidden'));
    await h.pump(
      tester,
      who: clerk(),
      location: '/sales/expense-vouchers/410',
      realDetail: true,
    );

    expect(key('expense_voucher_not_found'), findsOneWidget);
  });

  testWidgets('an address that is not a number is not found', (tester) async {
    await h.pump(
      tester,
      who: clerk(),
      location: '/sales/expense-vouchers/abc',
      realDetail: true,
    );

    expect(key('expense_voucher_not_found'), findsOneWidget);
    verifyNever(() => h.vouchers.get(any()));
  });

  testWidgets('another failure offers a retry', (tester) async {
    var calls = 0;
    when(() => h.vouchers.get(410)).thenAnswer((_) async {
      if (calls++ == 0) throw const AppError.network();
      return aVoucher();
    });
    when(
      () => h.sessions.get(cashSessionId: 77),
    ).thenAnswer((_) async => aCashSession(77));
    await h.pump(
      tester,
      who: clerk(),
      location: '/sales/expense-vouchers/410',
      realDetail: true,
      extraOverrides: [expenseRepositoryProvider.overrideWithValue(catalog)],
    );

    expect(key('expense_voucher_load_failed'), findsOneWidget);
    await tester.tap(key('expense_voucher_retry_button'));
    await tester.pumpAndSettle();
    expect(find.text('Papeleria'), findsOneWidget);
  });
}
