import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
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

/// Spec 081 US1 (T017): a voucher's detail, own-draft editing and Confirmar.
void main() {
  late ExpenseVouchersHarness h;
  late MockExpenseRepository catalog;
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  setUp(() {
    h = ExpenseVouchersHarness();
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
    bool settle = true,
  }) async {
    when(() => h.vouchers.get(voucher.id)).thenAnswer((_) async => voucher);
    when(() => h.sessions.get(cashSessionId: voucher.cashSessionId)).thenAnswer(
      (_) async => voucherSessionClosed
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
      extraOverrides: [expenseRepositoryProvider.overrideWithValue(catalog)],
    );
  }

  /// Every control the later stories add, plus the draft's own.
  void expectNoControls() {
    for (final k in [
      'expense_voucher_actions',
      'expense_voucher_add_line',
      'expense_voucher_confirm',
      'expense_voucher_edit_notes',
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
    // Anular, Imprimir and Cancelar ticket belong to later stories.
    expect(find.text(l10n.expenseVoucherVoidAction), findsNothing);
    expect(find.text(l10n.expenseVoucherPrintAction), findsNothing);
    expect(find.text(l10n.expenseVoucherCancelAction), findsNothing);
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
      who: clerk(voucherRights: 15),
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
