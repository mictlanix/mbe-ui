import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/features/catalog/domain/entities/expense.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/expense_repository.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_line_dialog.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../../unit/features/sales/expense_vouchers/expense_voucher_fixtures.dart';
import 'voucher_dialog_harness.dart';

/// Spec 081 T014, FR-007, FR-008 and research R7: "Agregar gasto" and
/// "Editar gasto".
void main() {
  Decimal d(String s) => Decimal.parse(s);

  const fuel = Expense(expenseId: 3, name: 'Combustible', comment: 'Gasolina');
  const paper = Expense(expenseId: 7, name: 'Papeleria');
  const tolls = Expense(expenseId: 9, name: 'Peajes', comment: 'Caseta');

  late VoucherDialogHarness h;
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  setUp(() {
    h = VoucherDialogHarness();
    when(
      () => h.expenses.list(
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (i) async => ExpenseListResult(
        items: [
          for (final e in [fuel, paper, tolls])
            if (i.namedArguments[#search] == null ||
                e.name.toLowerCase().contains(
                  (i.namedArguments[#search] as String).toLowerCase(),
                ))
              e,
        ],
        total: 3,
      ),
    );
  });

  Future<void> openAdd(WidgetTester tester) => h.pump(
    tester,
    (context) => showExpenseLineDialog(context, voucherId: 410),
  );

  Future<void> openEdit(WidgetTester tester, ExpenseVoucherLine line) => h.pump(
    tester,
    (context) => showExpenseLineDialog(context, voucherId: 410, line: line),
  );

  String text(WidgetTester tester, String k) =>
      tester.widget<TextField>(key(k)).controller!.text;

  FilledButton submit(WidgetTester tester) =>
      tester.widget<FilledButton>(key('expense_line_submit'));

  Future<void> pick(WidgetTester tester, String search, String name) async {
    await tester.enterText(
      find.descendant(
        of: key('expense_line_expense'),
        matching: find.byType(TextField),
      ),
      search,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String k, String value) async {
    await tester.enterText(key(k), value);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(key('expense_line_submit'));
    await tester.pumpAndSettle();
  }

  group('add', () {
    testWidgets('starts empty with Agregar waiting for a category and an '
        'amount', (tester) async {
      await openAdd(tester);

      expect(find.text(l10n.expenseVoucherAddTitle), findsWidgets);
      expect(text(tester, 'expense_line_amount'), '');
      expect(submit(tester).onPressed, isNull);

      await type(tester, 'expense_line_amount', '350.00');
      expect(submit(tester).onPressed, isNull);

      await pick(tester, 'Comb', 'Combustible');
      expect(submit(tester).onPressed, isNotNull);
    });

    testWidgets("searches the catalog and sends the category, the amount and "
        'the note', (tester) async {
      await openAdd(tester);

      await pick(tester, 'Pape', 'Papeleria');
      await type(tester, 'expense_line_amount', '12.5');
      await type(tester, 'expense_line_note', '  Resma ');
      await save(tester);

      verify(
        () => h.expenses.list(
          search: 'Pape',
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).called(greaterThan(0));
      expect(h.actions.writes.single, ['addLine', 410, 7, d('12.5'), 'Resma']);
      expect(key('expense_line_dialog'), findsNothing);
      expect(h.result, isTrue);
    });

    testWidgets('an empty note goes as no note', (tester) async {
      await openAdd(tester);

      await pick(tester, 'Pape', 'Papeleria');
      await type(tester, 'expense_line_amount', '10');
      await save(tester);

      expect(h.actions.writes.single, ['addLine', 410, 7, d('10'), null]);
    });

    for (final bad in ['0', '1.234', '-5', 'abc']) {
      testWidgets('refuses an amount of $bad before any call', (tester) async {
        await openAdd(tester);

        await pick(tester, 'Pape', 'Papeleria');
        await type(tester, 'expense_line_amount', bad);

        expect(find.text(l10n.expenseVoucherAmountInvalid), findsOneWidget);
        expect(submit(tester).onPressed, isNull);
        await tester.tap(key('expense_line_submit'));
        await tester.pumpAndSettle();
        expect(h.actions.writes, isEmpty);
      });
    }

    testWidgets('a server refusal stays in the banner and keeps the input', (
      tester,
    ) async {
      h.actions.refusal = aVoucherRefusal(
        api.ErrorCode.expenseVoucherPeriodUnknownCategory,
        'expense_voucher.unknown_category',
      );
      await openAdd(tester);

      await pick(tester, 'Pape', 'Papeleria');
      await type(tester, 'expense_line_amount', '10');
      await save(tester);

      expect(key('expense_line_dialog'), findsOneWidget);
      expect(key('expense_line_refusal'), findsOneWidget);
      expect(find.text('El gasto elegido ya no existe.'), findsOneWidget);
      expect(find.textContaining('SERVER TEXT'), findsNothing);
      expect(text(tester, 'expense_line_amount'), '10');
      expect(submit(tester).onPressed, isNotNull);
      expect(h.result, isNull);
    });
  });

  group('note prefill (Open Question 9)', () {
    testWidgets("an empty note takes the category's comment", (tester) async {
      await openAdd(tester);

      await pick(tester, 'Comb', 'Combustible');

      expect(text(tester, 'expense_line_note'), 'Gasolina');
    });

    testWidgets('a note still equal to the previous category\'s comment '
        'follows the new category', (tester) async {
      await openAdd(tester);

      await pick(tester, 'Comb', 'Combustible');
      await pick(tester, 'Peaj', 'Peajes');

      expect(text(tester, 'expense_line_note'), 'Caseta');
    });

    testWidgets('a category with no comment clears an untouched prefill', (
      tester,
    ) async {
      await openAdd(tester);

      await pick(tester, 'Comb', 'Combustible');
      await pick(tester, 'Pape', 'Papeleria');

      expect(text(tester, 'expense_line_note'), '');
    });

    testWidgets('a note the user typed is left alone', (tester) async {
      await openAdd(tester);

      await type(tester, 'expense_line_note', 'Camioneta 3');
      await pick(tester, 'Comb', 'Combustible');

      expect(text(tester, 'expense_line_note'), 'Camioneta 3');
    });

    testWidgets('a prefill the user then edited is left alone', (tester) async {
      await openAdd(tester);

      await pick(tester, 'Comb', 'Combustible');
      await type(tester, 'expense_line_note', 'Gasolina camioneta 3');
      await pick(tester, 'Peaj', 'Peajes');

      expect(text(tester, 'expense_line_note'), 'Gasolina camioneta 3');
    });
  });

  testWidgets('the note takes at most 500 characters', (tester) async {
    await openAdd(tester);

    await type(tester, 'expense_line_note', 'x' * 501);

    expect(text(tester, 'expense_line_note'), hasLength(500));
    expect(find.text('500/500'), findsOneWidget);
  });

  group('edit', () {
    final line = aVoucherLine(
      id: 900,
      expenseId: 7,
      expenseName: 'Papeleria',
      amount: '150',
      comment: 'Resma',
    );

    testWidgets('is prefilled and Guardar waits for a change', (tester) async {
      await openEdit(tester, line);

      expect(find.text(l10n.expenseVoucherEditTitle), findsWidgets);
      expect(
        find.descendant(
          of: key('expense_line_expense'),
          matching: find.text('Papeleria'),
        ),
        findsOneWidget,
      );
      expect(text(tester, 'expense_line_amount'), '150.00');
      expect(text(tester, 'expense_line_note'), 'Resma');
      expect(submit(tester).onPressed, isNull);
    });

    testWidgets('changing only the amount sends only the amount', (
      tester,
    ) async {
      await openEdit(tester, line);

      await type(tester, 'expense_line_amount', '175.50');
      await save(tester);

      expect(h.actions.writes.single, [
        'updateLine',
        410,
        900,
        null,
        d('175.50'),
        null,
      ]);
      expect(h.result, isTrue);
    });

    testWidgets('changing only the category sends only the category and does '
        'not touch a note that was already there', (tester) async {
      await openEdit(tester, line);

      await pick(tester, 'Comb', 'Combustible');

      expect(text(tester, 'expense_line_note'), 'Resma');
      await save(tester);
      expect(h.actions.writes.single, ['updateLine', 410, 900, 3, null, null]);
    });

    testWidgets('clearing the note sends it cleared', (tester) async {
      await openEdit(tester, line);

      await type(tester, 'expense_line_note', '  ');
      await save(tester);

      expect(h.actions.writes.single, ['updateLine', 410, 900, null, null, '']);
    });

    testWidgets('an empty note takes the new category\'s comment', (
      tester,
    ) async {
      await openEdit(tester, aVoucherLine(comment: null));

      await pick(tester, 'Comb', 'Combustible');

      expect(text(tester, 'expense_line_note'), 'Gasolina');
    });

    testWidgets('refuses an amount of 1.234 before any call', (tester) async {
      await openEdit(tester, line);

      await type(tester, 'expense_line_amount', '1.234');

      expect(find.text(l10n.expenseVoucherAmountInvalid), findsOneWidget);
      expect(submit(tester).onPressed, isNull);
      expect(h.actions.writes, isEmpty);
    });

    testWidgets('a server refusal stays in the banner', (tester) async {
      h.actions.refusal = aVoucherRefusal(
        api.ErrorCode.expenseVoucherPeriodUnknownCategory,
        'expense_voucher.unknown_category',
      );
      await openEdit(tester, line);

      await type(tester, 'expense_line_amount', '200');
      await save(tester);

      expect(key('expense_line_refusal'), findsOneWidget);
      expect(text(tester, 'expense_line_amount'), '200');
      expect(h.result, isNull);
    });
  });
}
