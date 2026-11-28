import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/sales/presentation/expense_vouchers/voucher_notes_dialog.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import 'voucher_dialog_harness.dart';

/// Spec 081 T015, FR-007 and research R8: "Notas del ticket".
void main() {
  late VoucherDialogHarness h;
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  setUp(() => h = VoucherDialogHarness());

  Future<void> open(WidgetTester tester, {String? comment = 'Gasolina'}) =>
      h.pump(
        tester,
        (context) =>
            showVoucherNotesDialog(context, voucherId: 410, comment: comment),
      );

  FilledButton submit(WidgetTester tester) =>
      tester.widget<FilledButton>(key('voucher_notes_submit'));

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(key('voucher_notes_field'), text);
    await tester.pumpAndSettle();
  }

  testWidgets('is prefilled and Guardar waits for a change', (tester) async {
    await open(tester);

    expect(find.text(l10n.expenseVoucherNotesTitle), findsOneWidget);
    expect(
      tester.widget<TextField>(key('voucher_notes_field')).controller!.text,
      'Gasolina',
    );
    expect(submit(tester).onPressed, isNull);
  });

  testWidgets('saves the trimmed note and closes', (tester) async {
    await open(tester);

    await type(tester, '  Gasolina camioneta 3 ');
    await tester.tap(key('voucher_notes_submit'));
    await tester.pumpAndSettle();

    expect(h.actions.writes.single, [
      'updateNotes',
      410,
      'Gasolina camioneta 3',
    ]);
    expect(key('voucher_notes_dialog'), findsNothing);
    expect(h.result, isTrue);
  });

  testWidgets('a blank value clears the note', (tester) async {
    await open(tester);

    await type(tester, '   ');
    await tester.tap(key('voucher_notes_submit'));
    await tester.pumpAndSettle();

    expect(h.actions.writes.single, ['updateNotes', 410, '']);
    expect(h.result, isTrue);
  });

  testWidgets('a voucher with no note can take one', (tester) async {
    await open(tester, comment: null);

    expect(submit(tester).onPressed, isNull);
    await type(tester, 'Peaje');
    expect(submit(tester).onPressed, isNotNull);
  });

  testWidgets('takes at most 500 characters', (tester) async {
    await open(tester);

    await type(tester, 'x' * 501);

    expect(
      tester.widget<TextField>(key('voucher_notes_field')).controller!.text,
      hasLength(500),
    );
    expect(find.text('500/500'), findsOneWidget);
    expect(submit(tester).onPressed, isNotNull);
  });

  testWidgets('a refusal stays in the banner and keeps the note', (
    tester,
  ) async {
    h.actions.refusal = aVoucherRefusal(
      api.ErrorCode.expenseVoucherPeriodNotCashier,
      'expense_voucher.not_cashier',
    );
    await open(tester);

    await type(tester, 'Peaje');
    await tester.tap(key('voucher_notes_submit'));
    await tester.pumpAndSettle();

    expect(key('voucher_notes_dialog'), findsOneWidget);
    expect(key('voucher_notes_refusal'), findsOneWidget);
    expect(
      find.text('Solo quien hizo el ticket de gasto puede cambiarlo.'),
      findsOneWidget,
    );
    expect(find.textContaining('SERVER TEXT'), findsNothing);
    expect(
      tester.widget<TextField>(key('voucher_notes_field')).controller!.text,
      'Peaje',
    );
    expect(h.result, isNull);
  });
}
