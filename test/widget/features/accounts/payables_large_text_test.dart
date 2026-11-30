import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/repositories/supplier_payment_repository.dart';

import '../../../unit/features/accounts/payables_fixtures.dart';
import 'payables_harness.dart';

class _MockSupplierPaymentRepository extends Mock
    implements SupplierPaymentRepository {}

/// Spec 084 quickstart step 10 (constitution §V, §VI): at the largest text
/// level, on a desktop and on a phone, the summary (cutoff band and totals),
/// the account, the apply dialog and the email dialog do not overflow, and
/// amounts and PO numbers are never cut.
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

  final admin = PayablesHarness.user(rights: const {}, administrator: true);
  const updater = {
    SystemObject.accountsPayable: 2,
    SystemObject.supplierPayment: 6,
  };

  PayablesHarness bigHarness() {
    final h = PayablesHarness();
    final summary = domainSupplierSummary(
      name: longName,
      owed: bigAmount,
      overdue: bigAmount,
      net: bigAmount,
      utilization: '1.12',
    );
    h.repository.pageResult = defaultPayablesPage(items: [summary]);
    h.repository.accountResult = domainSupplierAccount(
      summary: summary,
      documents: [
        domainOrder(id: 4120987, total: bigAmount, balance: bigAmount),
      ],
      payments: [
        domainSupplierPayment(amount: bigAmount, unapplied: bigAmount),
      ],
    );
    return h;
  }

  for (final (name, surface) in [('desktop', desktop), ('phone', phone)]) {
    group(name, () {
      testWidgets('summary: no overflow, the cutoff band and the amounts '
          'whole', (tester) async {
        useExtraLargeText(tester);
        final h = bigHarness();

        await h.pump(tester, who: admin, surface: surface);

        expect(tester.takeException(), isNull);
        expect(key('payables_cutoff'), findsOneWidget);
        expect(key('payables_table'), findsOneWidget);
        expect(find.text(bigMoney), findsWidgets);
        expect(find.text('112.00 %'), findsOneWidget);
      });

      testWidgets('summary before go-live: no overflow, the band readable', (
        tester,
      ) async {
        useExtraLargeText(tester);
        final h = PayablesHarness();
        h.repository.pageResult = defaultPayablesPage(
          items: const [],
          noCutoff: true,
        );

        await h.pump(tester, who: admin, surface: surface);

        expect(tester.takeException(), isNull);
        expect(key('payables_cutoff'), findsOneWidget);
      });

      testWidgets('account: no overflow, the amounts, the PO number and the '
          'statement actions whole', (tester) async {
        useExtraLargeText(tester);
        final h = bigHarness();

        await h.pumpAccount(tester, who: admin, surface: surface);

        expect(tester.takeException(), isNull);
        expect(find.text(bigMoney), findsWidgets);
        expect(find.text('4120987'), findsOneWidget);
        expect(key('payable_statement_view'), findsOneWidget);
        expect(key('payable_statement_email'), findsOneWidget);
        expect(key('payable_orders_table'), findsOneWidget);
      });

      testWidgets('apply dialog: no overflow, the amounts whole', (
        tester,
      ) async {
        useExtraLargeText(tester);
        final h = bigHarness();
        final supplierPayments = _MockSupplierPaymentRepository();

        await h.pumpAccount(
          tester,
          who: PayablesHarness.user(rights: updater),
          surface: surface,
          extraOverrides: [
            supplierPaymentRepositoryProvider.overrideWithValue(
              supplierPayments,
            ),
          ],
        );
        await tester.ensureVisible(key('payable_order_apply_4120987'));
        await tester.tap(key('payable_order_apply_4120987'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(key('apply_to_order_dialog'), findsOneWidget);
        expect(key('apply_to_order_submit'), findsOneWidget);
        expect(find.textContaining(bigMoney), findsWidgets);
      });

      testWidgets('email dialog: no overflow, Enviar in reach', (tester) async {
        useExtraLargeText(tester);
        final h = bigHarness();

        // A reader without Suppliers read: the dialog needs no contact fetch.
        await h.pumpAccount(
          tester,
          who: PayablesHarness.user(rights: updater),
          surface: surface,
        );
        await tester.ensureVisible(key('payable_statement_email'));
        await tester.tap(key('payable_statement_email'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(key('email_recipients_dialog'), findsOneWidget);
        expect(key('email_send'), findsOneWidget);
      });
    });
  }
}
