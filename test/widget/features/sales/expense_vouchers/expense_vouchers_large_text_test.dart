import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/features/catalog/data/expense_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/expense.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/expense_repository.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../../unit/features/sales/expense_vouchers/expense_voucher_fixtures.dart';
import 'expense_vouchers_harness.dart';
import 'voucher_dialog_harness.dart' show MockExpenseRepository;

/// Spec 081 T026 (constitution §V, wireframes compact tiers): at a phone
/// width the list drops Fecha, Sucursal and Partidas, and at the largest text
/// level neither the list nor the detail overflows, the detail's action area
/// wraps with Confirmar last, and Total is never truncated.
void main() {
  const desktop = Size(1280, 800);
  const phone = Size(360, 800);
  const longName =
      'Combustible y mantenimiento de la camioneta de reparto número tres';
  const longNote =
      'Gasolina de la camioneta 3 para la ruta de entregas del norte, con '
      'factura y vale firmado por el chofer';

  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  void useExtraLargeText(WidgetTester tester) {
    tester.platformDispatcher.textScaleFactorTestValue =
        TextSizeLevel.extraLarge.factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  final rows = [
    aVoucherSummary(
      creatorName: 'Luis Alberto Pérez Hernández de la Cruz',
      total: '1234567.89',
      lineCount: 128,
    ),
    aVoucherSummary(
      id: 409,
      state: ExpenseVoucherState.confirmed,
      creatorName: null,
    ),
    aVoucherSummary(id: 408, state: ExpenseVoucherState.cancelled),
  ];

  group('list', () {
    testWidgets('a phone drops Fecha, Sucursal and Partidas', (tester) async {
      final h = ExpenseVouchersHarness()..serve(rows);
      await h.pump(
        tester,
        who: ExpenseVouchersHarness.user(administrator: true),
        surface: phone,
      );

      expect(key('expense_vouchers_table'), findsOneWidget);
      expect(find.text(l10n.expenseVoucherColDate), findsNothing);
      expect(find.text(l10n.expenseVoucherColFacility), findsNothing);
      expect(find.text(l10n.expenseVoucherColLines), findsNothing);
      expect(key('expense_voucher_lines_410'), findsNothing);
      expect(find.text(l10n.expenseVoucherColCreator), findsOneWidget);
      expect(find.text(l10n.expenseVoucherColStatus), findsOneWidget);
      expect(find.text(l10n.expenseVoucherColTotal), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a desktop keeps them', (tester) async {
      final h = ExpenseVouchersHarness()..serve(rows);
      await h.pump(
        tester,
        who: ExpenseVouchersHarness.user(administrator: true),
        surface: desktop,
      );

      expect(find.text(l10n.expenseVoucherColDate), findsOneWidget);
      expect(find.text(l10n.expenseVoucherColFacility), findsOneWidget);
      expect(find.text(l10n.expenseVoucherColLines), findsOneWidget);
    });

    for (final (width, surface) in [('desktop', desktop), ('phone', phone)]) {
      testWidgets('at the largest text level it does not overflow and shows '
          'the whole Total ($width)', (tester) async {
        useExtraLargeText(tester);
        final h = ExpenseVouchersHarness()..serve(rows);
        await h.pump(
          tester,
          who: ExpenseVouchersHarness.user(
            administrator: true,
            voucherRights: 15,
          ),
          surface: surface,
        );

        expect(key('expense_vouchers_table'), findsOneWidget);
        expect(key('expense_voucher_number_410'), findsOneWidget);
        final total = tester.widget<Text>(key('expense_voucher_total_410'));
        expect(total.softWrap, isFalse);
        expect(total.data, contains('1,234,567.89'));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('detail', () {
    final catalog = MockExpenseRepository();

    Future<void> open(
      WidgetTester tester,
      ExpenseVoucher voucher,
      Size surface,
    ) async {
      final h = ExpenseVouchersHarness();
      when(() => catalog.list(limit: any(named: 'limit'))).thenAnswer(
        (_) async => const ExpenseListResult(
          items: [Expense(expenseId: 7, name: 'Papeleria')],
          total: 1,
        ),
      );
      when(() => h.vouchers.get(voucher.id)).thenAnswer((_) async => voucher);
      when(
        () => h.sessions.get(cashSessionId: voucher.cashSessionId),
      ).thenAnswer((_) async => aCashSession(voucher.cashSessionId));
      await h.pump(
        tester,
        who: ExpenseVouchersHarness.user(
          voucherRights: 15,
          administrator: true,
        ),
        location: '/sales/expense-vouchers/${voucher.id}',
        surface: surface,
        realDetail: true,
        extraOverrides: [expenseRepositoryProvider.overrideWithValue(catalog)],
      );
    }

    final draft = aVoucher(
      creatorName: 'Luis Alberto Pérez Hernández de la Cruz',
      comment: longNote,
      lines: [
        aVoucherLine(
          expenseName: longName,
          comment: longNote,
          amount: '98765.43',
        ),
        aVoucherLine(id: 901, expenseName: 'Peajes', amount: '50.00'),
      ],
    );

    for (final (width, surface) in [('desktop', desktop), ('phone', phone)]) {
      testWidgets('an own draft at the largest text level does not overflow, '
          'wraps its actions with Confirmar last and shows the whole Total '
          '($width)', (tester) async {
        useExtraLargeText(tester);
        await open(tester, draft, surface);

        expect(key('expense_voucher_lines_table'), findsOneWidget);
        expect(key('expense_voucher_line_edit_900'), findsOneWidget);
        expect(key('expense_voucher_line_remove_901'), findsOneWidget);
        expect(key('expense_voucher_edit_notes'), findsOneWidget);
        expect(key('expense_voucher_cancel'), findsOneWidget);
        expect(key('expense_voucher_add_line'), findsOneWidget);
        expect(key('expense_voucher_confirm'), findsOneWidget);

        // Confirmar is the last action: after Agregar gasto in reading order.
        final add = tester.getTopLeft(key('expense_voucher_add_line'));
        final confirm = tester.getTopLeft(key('expense_voucher_confirm'));
        expect(
          confirm.dy > add.dy || (confirm.dy == add.dy && confirm.dx > add.dx),
          isTrue,
        );
        // Within the page: nothing is pushed past the right edge.
        expect(
          tester.getTopRight(key('expense_voucher_confirm')).dx,
          lessThanOrEqualTo(surface.width),
        );

        final total = tester.widget<Text>(key('expense_voucher_total'));
        expect(total.data, contains('98,815.43'));
        expect(total.overflow, isNot(TextOverflow.ellipsis));
        expect(tester.takeException(), isNull);
      });

      testWidgets('a confirmed voucher at the largest text level does not '
          'overflow ($width)', (tester) async {
        useExtraLargeText(tester);
        await open(
          tester,
          draft.copyWith(state: ExpenseVoucherState.confirmed),
          surface,
        );

        expect(key('expense_voucher_lines_table'), findsOneWidget);
        expect(key('expense_voucher_void'), findsOneWidget);
        expect(key('expense_voucher_print'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
