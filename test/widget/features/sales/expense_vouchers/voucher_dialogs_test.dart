import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_dialogs.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../../unit/features/sales/expense_vouchers/expense_voucher_fixtures.dart';
import 'voucher_dialog_harness.dart';

/// Spec 081 T016, FR-010 and research R9: the confirm and remove-line
/// prompts.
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
}
