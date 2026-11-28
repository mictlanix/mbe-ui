import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_dialogs.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../../unit/features/sales/expense_vouchers/expense_voucher_fixtures.dart';
import 'voucher_dialog_harness.dart';

/// Spec 081 T016, T019, T024, FR-010 and research R9, R10: the confirm,
/// remove-line, void and cancel prompts.
void main() {
  late VoucherDialogHarness h;
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  setUp(() => h = VoucherDialogHarness());

  final twoLines = aVoucher(
    lines: [
      aVoucherLine(amount: '350.00'),
      aVoucherLine(id: 901, expenseName: 'Peajes', amount: '830.00'),
    ],
  );

  Text textOf(WidgetTester tester, String k) => tester.widget<Text>(key(k));

  Future<void> tapAndSettle(WidgetTester tester, String k) async {
    await tester.tap(key(k));
    await tester.pumpAndSettle();
  }

  group('confirm', () {
    Future<void> open(
      WidgetTester tester,
      ExpenseVoucher voucher, {
      ({int from, int to})? move,
    }) => h.pump(
      tester,
      (context) => showConfirmVoucherDialog(context, voucher, moveNotice: move),
    );

    testWidgets('shows the line count, the total and the session it lands '
        'in, and says it cannot be edited after', (tester) async {
      await open(tester, twoLines);

      expect(find.text(l10n.expenseVoucherConfirmTitle('410')), findsOneWidget);
      expect(
        textOf(tester, 'voucher_confirm_summary').data,
        l10n.expenseVoucherConfirmSummary(2, r'$1,180.00'),
      );
      expect(
        textOf(tester, 'voucher_confirm_session').data,
        l10n.expenseVoucherConfirmSession('77'),
      );
      expect(key('voucher_confirm_move'), findsNothing);
      expect(find.text(l10n.expenseVoucherConfirmIrreversible), findsOneWidget);
    });

    testWidgets('says the draft moves sessions when it does, and names the '
        'session it lands in', (tester) async {
      await open(tester, twoLines, move: (from: 77, to: 81));

      expect(
        textOf(tester, 'voucher_confirm_move').data,
        'Pasará de la sesión 77 a tu sesión actual 81.',
      );
      expect(
        textOf(tester, 'voucher_confirm_session').data,
        l10n.expenseVoucherConfirmSession('81'),
      );
    });

    testWidgets('Volver changes nothing', (tester) async {
      await open(tester, twoLines);

      await tester.tap(find.text(l10n.expenseVoucherBackAction));
      await tester.pumpAndSettle();

      expect(h.actions.writes, isEmpty);
      expect(key('voucher_confirm_dialog'), findsNothing);
      expect(h.result, isFalse);
    });

    testWidgets('confirms, closes and shows "Ticket confirmado"', (
      tester,
    ) async {
      await open(tester, twoLines);

      await tapAndSettle(tester, 'voucher_confirm_submit');

      expect(h.actions.writes.single, ['confirm', 410]);
      expect(key('voucher_confirm_dialog'), findsNothing);
      expect(h.result, isTrue);
      expect(find.text('Ticket confirmado'), findsOneWidget);
    });

    testWidgets('a refusal stays in the dialog, with no snack bar', (
      tester,
    ) async {
      h.actions.refusal = aVoucherRefusal(
        api.ErrorCode.cashSessionPeriodNotOpen,
        'cash_session.not_open',
      );
      await open(tester, twoLines);

      await tapAndSettle(tester, 'voucher_confirm_submit');

      expect(key('voucher_confirm_dialog'), findsOneWidget);
      expect(key('voucher_confirm_refusal'), findsOneWidget);
      expect(find.textContaining('SERVER TEXT'), findsNothing);
      expect(find.text('Ticket confirmado'), findsNothing);
      expect(h.result, isNull);

      // It can be tried again once the refusal's cause is gone.
      h.actions.refusal = null;
      await tapAndSettle(tester, 'voucher_confirm_submit');
      expect(h.actions.writes, hasLength(2));
      expect(h.result, isTrue);
    });
  });

  group('remove line', () {
    final line = aVoucherLine(id: 901, expenseName: 'Peajes', amount: '830.00');

    Future<void> open(WidgetTester tester) => h.pump(
      tester,
      (context) =>
          showRemoveVoucherLineDialog(context, voucherId: 410, line: line),
    );

    testWidgets('names the category and the amount', (tester) async {
      await open(tester);

      expect(find.text(l10n.expenseVoucherRemoveTitle), findsOneWidget);
      expect(
        textOf(tester, 'voucher_line_remove_body').data,
        l10n.expenseVoucherRemoveBody('Peajes', r'$830.00'),
      );
    });

    testWidgets('Volver changes nothing', (tester) async {
      await open(tester);

      await tester.tap(find.text(l10n.expenseVoucherBackAction));
      await tester.pumpAndSettle();

      expect(h.actions.writes, isEmpty);
      expect(h.result, isFalse);
    });

    testWidgets('removes the line and closes', (tester) async {
      await open(tester);

      await tapAndSettle(tester, 'voucher_line_remove_submit');

      expect(h.actions.writes.single, ['removeLine', 410, 901]);
      expect(key('voucher_line_remove_dialog'), findsNothing);
      expect(h.result, isTrue);
    });

    testWidgets('a refusal stays in the dialog', (tester) async {
      h.actions.refusal = aVoucherRefusal(
        api.ErrorCode.documentPeriodNotEditable,
        'document.not_editable',
      );
      await open(tester);

      await tapAndSettle(tester, 'voucher_line_remove_submit');

      expect(key('voucher_line_remove_dialog'), findsOneWidget);
      expect(key('voucher_line_remove_refusal'), findsOneWidget);
      expect(find.textContaining('SERVER TEXT'), findsNothing);
      expect(h.result, isNull);
    });
  });

  group('void', () {
    final confirmed = aVoucher(
      state: ExpenseVoucherState.confirmed,
      lines: [
        aVoucherLine(amount: '350.00'),
        aVoucherLine(id: 901, expenseName: 'Peajes', amount: '830.00'),
      ],
    );

    Future<void> open(WidgetTester tester) =>
        h.pump(tester, (context) => showVoidVoucherDialog(context, confirmed));

    bool submitEnabled(WidgetTester tester) =>
        tester
            .widget<ButtonStyleButton>(key('voucher_void_submit'))
            .onPressed !=
        null;

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(key('voucher_void_reason'), text);
      await tester.pump();
    }

    testWidgets('shows the summary and the expected-cash notice', (
      tester,
    ) async {
      await open(tester);

      expect(find.text(l10n.expenseVoucherVoidTitle('410')), findsOneWidget);
      expect(
        textOf(tester, 'voucher_void_summary').data,
        l10n.expenseVoucherVoidSummary(2, r'$1,180.00', '77'),
      );
      expect(find.text(l10n.expenseVoucherVoidBody), findsOneWidget);
      expect(find.text('0 / 500'), findsOneWidget);
    });

    testWidgets('is disabled while the reason is empty or only spaces', (
      tester,
    ) async {
      await open(tester);
      expect(submitEnabled(tester), isFalse);

      await type(tester, '   ');
      expect(submitEnabled(tester), isFalse);
      expect(h.actions.writes, isEmpty);

      await type(tester, ' Error de captura ');
      expect(submitEnabled(tester), isTrue);
    });

    testWidgets('accepts 500 characters and refuses 501', (tester) async {
      await open(tester);

      await type(tester, 'a' * 500);
      expect(submitEnabled(tester), isTrue);
      expect(find.text('500 / 500'), findsOneWidget);

      await type(tester, 'a' * 501);
      expect(submitEnabled(tester), isFalse);
      expect(find.text('501 / 500'), findsOneWidget);
    });

    testWidgets('voids, closes and shows "Ticket anulado"', (tester) async {
      await open(tester);

      await type(tester, 'Error de captura');
      await tapAndSettle(tester, 'voucher_void_submit');

      expect(h.actions.writes.single, ['voidVoucher', 410, 'Error de captura']);
      expect(key('voucher_void_dialog'), findsNothing);
      expect(h.result, isTrue);
      expect(find.text('Ticket anulado'), findsOneWidget);
    });

    for (final (code, name) in [
      (api.ErrorCode.cashSessionPeriodClosed, 'cash_session.closed'),
      (
        api.ErrorCode.expenseVoucherPeriodNotConfirmed,
        'expense_voucher.not_confirmed',
      ),
    ]) {
      testWidgets('a $name refusal stays in the dialog and keeps the reason', (
        tester,
      ) async {
        h.actions.refusal = aVoucherRefusal(code, name);
        await open(tester);

        await type(tester, 'Error de captura');
        await tapAndSettle(tester, 'voucher_void_submit');

        expect(key('voucher_void_dialog'), findsOneWidget);
        expect(key('voucher_void_refusal'), findsOneWidget);
        expect(find.textContaining('SERVER TEXT'), findsNothing);
        expect(find.text('Error de captura'), findsOneWidget);
        expect(find.text('Ticket anulado'), findsNothing);
        expect(h.result, isNull);
      });
    }
  });

  group('cancel', () {
    final draft = aVoucher();

    Future<void> open(WidgetTester tester) =>
        h.pump(tester, (context) => showCancelVoucherDialog(context, draft));

    testWidgets('titles the ticket and asks no reason', (tester) async {
      await open(tester);

      expect(find.text(l10n.expenseVoucherCancelTitle('410')), findsOneWidget);
      expect(find.text(l10n.expenseVoucherCancelBody), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('Volver changes nothing', (tester) async {
      await open(tester);

      await tester.tap(find.text(l10n.expenseVoucherBackAction));
      await tester.pumpAndSettle();

      expect(h.actions.writes, isEmpty);
      expect(key('voucher_cancel_dialog'), findsNothing);
      expect(h.result, isFalse);
    });

    testWidgets('cancels and closes', (tester) async {
      await open(tester);

      await tapAndSettle(tester, 'voucher_cancel_submit');

      expect(h.actions.writes.single, ['cancel', 410]);
      expect(key('voucher_cancel_dialog'), findsNothing);
      expect(h.result, isTrue);
    });

    testWidgets('a document.not_editable refusal stays in the dialog', (
      tester,
    ) async {
      h.actions.refusal = aVoucherRefusal(
        api.ErrorCode.documentPeriodNotEditable,
        'document.not_editable',
      );
      await open(tester);

      await tapAndSettle(tester, 'voucher_cancel_submit');

      expect(key('voucher_cancel_dialog'), findsOneWidget);
      expect(key('voucher_cancel_refusal'), findsOneWidget);
      expect(find.textContaining('SERVER TEXT'), findsNothing);
      expect(h.result, isNull);
    });
  });
}
