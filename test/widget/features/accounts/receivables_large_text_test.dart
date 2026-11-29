import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_editor_controller.dart';

import '../../../unit/features/accounts/fake_payment_editor.dart';
import '../../../unit/features/accounts/fake_receivables_repository.dart';
import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

/// Spec 083 quickstart step 12 (constitution §V, §VI): at the largest text
/// level, on a desktop and on a phone, the summary, the account, the apply
/// dialog and the email dialog do not overflow, and amounts are never cut.
void main() {
  const desktop = Size(1280, 800);
  const phone = Size(360, 800);
  const bigAmount = '1234567.89';
  const bigMoney = r'$1,234,567.89';
  const longName =
      'Comercializadora de Materiales para la Construcción del Norte de '
      'México';

  void useExtraLargeText(WidgetTester tester) {
    tester.platformDispatcher.textScaleFactorTestValue =
        TextSizeLevel.extraLarge.factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  final admin = ReceivablesHarness.user(rights: const {}, administrator: true);
  const updater = {
    SystemObject.accountsReceivable: 2,
    SystemObject.customerPayments: 6,
  };

  ReceivablesHarness bigHarness() {
    final h = ReceivablesHarness();
    final summary = domainSummary(
      name: longName,
      owed: bigAmount,
      overdue: bigAmount,
      net: bigAmount,
      utilization: '1.12',
    );
    h.repository.pageResult = defaultPage(items: [summary]);
    h.repository.accountResult = domainAccount(
      summary: summary,
      documents: [
        domainDocument(total: bigAmount, applied: '0.00', balance: bigAmount),
      ],
      payments: [domainPayment(amount: bigAmount, unapplied: bigAmount)],
    );
    return h;
  }

  for (final (name, surface) in [('desktop', desktop), ('phone', phone)]) {
    group(name, () {
      testWidgets('summary: no overflow, the amounts whole', (tester) async {
        useExtraLargeText(tester);
        final h = bigHarness();

        await h.pump(tester, who: admin, surface: surface);

        expect(tester.takeException(), isNull);
        expect(key('receivables_table'), findsOneWidget);
        expect(find.text(bigMoney), findsWidgets);
        expect(find.text('112.00 %'), findsOneWidget);
      });

      testWidgets('account: no overflow, the amounts and the statement '
          'actions whole', (tester) async {
        useExtraLargeText(tester);
        final h = bigHarness();

        await h.pumpAccount(tester, who: admin, surface: surface);

        expect(tester.takeException(), isNull);
        expect(find.text(bigMoney), findsWidgets);
        expect(key('receivable_statement_view'), findsOneWidget);
        expect(key('receivable_statement_email'), findsOneWidget);
        expect(key('receivable_orders_table'), findsOneWidget);
      });

      testWidgets('apply dialog: no overflow, the amounts whole', (
        tester,
      ) async {
        useExtraLargeText(tester);
        final h = bigHarness();

        await h.pumpAccount(
          tester,
          who: ReceivablesHarness.user(rights: updater),
          surface: surface,
          extraOverrides: [
            paymentEditorProvider.overrideWith(() => FakePaymentEditor([])),
          ],
        );
        await tester.ensureVisible(key('receivable_apply_881'));
        await tester.tap(key('receivable_apply_881'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(key('apply_to_order_dialog'), findsOneWidget);
        expect(key('apply_to_order_submit'), findsOneWidget);
        expect(find.textContaining(bigMoney), findsWidgets);
      });

      testWidgets('email dialog: no overflow, Enviar in reach', (tester) async {
        useExtraLargeText(tester);
        final h = bigHarness();

        // A reader without Customers read: the dialog needs no contact fetch.
        await h.pumpAccount(
          tester,
          who: ReceivablesHarness.user(rights: updater),
          surface: surface,
        );
        await tester.ensureVisible(key('receivable_statement_email'));
        await tester.tap(key('receivable_statement_email'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(key('email_recipients_dialog'), findsOneWidget);
        expect(key('email_send'), findsOneWidget);
      });
    });
  }
}
