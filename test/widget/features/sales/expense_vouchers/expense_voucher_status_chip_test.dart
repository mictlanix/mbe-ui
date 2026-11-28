import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/status_chip.dart';
import 'package:mbe_ui/features/sales/domain/entities/expense_voucher.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_status_chip.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('es', 'MX'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: Center(child: child)),
);

const _spanish = {
  ExpenseVoucherState.draft: 'Borrador',
  ExpenseVoucherState.confirmed: 'Confirmado',
  ExpenseVoucherState.cancelled: 'Cancelado',
  ExpenseVoucherState.voided: 'Anulado',
};

/// Spec 081.
void main() {
  for (final state in ExpenseVoucherState.values) {
    testWidgets('${state.name} renders its Spanish label and an icon', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(ExpenseVoucherStatusChip(state: state)));
      await tester.pumpAndSettle();

      expect(find.byType(StatusChip<ExpenseVoucherState>), findsOneWidget);
      expect(find.text(_spanish[state]!), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(StatusChip<ExpenseVoucherState>),
          matching: find.byType(Icon),
        ),
        findsOneWidget,
      );
    });
  }

  test('voided is told apart from cancelled by more than its label', () {
    final cancelled = expenseVoucherStateLook(ExpenseVoucherState.cancelled);
    final voided = expenseVoucherStateLook(ExpenseVoucherState.voided);
    expect(voided.$1, cancelled.$1);
    expect(voided.$2, isNot(cancelled.$2));
  });
}
