import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

  // SalesOrders (7) and AccountsReceivable (18) read: the collection
  // figures, the drill-down taps, Exportar… and the 360 column.
  final drillAndCollect = ReceivablesHarness.user(
    rights: const {
      SystemObject.accountsReceivable: 2,
      SystemObject.salesOrders: 2,
    },
  );
  const totalsKeys = [
    'receivables_totals_owed',
    'receivables_totals_overdue',
    'receivables_totals_current',
    'receivables_totals_1_30',
    'receivables_totals_31_60',
    'receivables_totals_61_90',
    'receivables_totals_90_plus',
  ];
  const collectionKeys = [
    'receivables_kpi_dso',
    'receivables_kpi_cei',
    'receivables_kpi_due',
    'receivables_kpi_due_collected',
    'receivables_kpi_credit_sales',
  ];

  // A phone is one vertical scroll (spec 088 US7), and the table, below
  // the facts, is built once it scrolls near the screen.
  Future<void> scrollToEndOnPhone(WidgetTester tester, Size surface) async {
    if (surface != phone) return;
    await tester.drag(
      key('receivables_compact_scroll'),
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();
  }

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
        await scrollToEndOnPhone(tester, surface);

        expect(tester.takeException(), isNull);
        expect(key('receivables_table'), findsOneWidget);
        expect(find.text(bigMoney), findsWidgets);
        expect(find.text('112.00 %'), findsOneWidget);
      });

      testWidgets('summary with the collection figures and the drill-down '
          '(spec 088 US7): no overflow, nothing clipped', (tester) async {
        useExtraLargeText(tester);
        final h = bigHarness();

        await h.pump(tester, who: drillAndCollect, surface: surface);

        expect(tester.takeException(), isNull);
        expect(key('receivables_export'), findsOneWidget);
        // Every figure on screen is laid out whole, on one line.
        for (final k in [...totalsKeys, ...collectionKeys]) {
          if (key(k).evaluate().isEmpty) continue;
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: key(k), matching: find.byType(RichText)),
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: k);
          expect(
            paragraph.size.width,
            moreOrLessEquals(paragraph.getMaxIntrinsicWidth(double.infinity)),
            reason: k,
          );
        }
        // A phone lists all twelve; a desktop shows the row and one page of
        // the card.
        for (final k in ['receivables_kpi_dso', 'receivables_kpi_cei']) {
          expect(key(k), findsOneWidget, reason: k);
        }
        if (surface == phone) {
          for (final k in [...totalsKeys, ...collectionKeys]) {
            expect(key(k), findsOneWidget, reason: k);
          }
          // One vertical scroll; the facts scroll away above the table.
          expectOneVerticalScroll(tester);
        }
        final dsoTop = tester.getTopLeft(key('receivables_kpi_dso')).dy;
        await scrollToEndOnPhone(tester, surface);
        expect(tester.takeException(), isNull);
        expect(key('receivables_table'), findsOneWidget);
        expect(key('receivables_360_7'), findsOneWidget);
        if (surface == phone) {
          // The facts moved up with the page (or off it), and the row is in
          // view.
          final dso = key('receivables_kpi_dso');
          if (dso.evaluate().isNotEmpty) {
            expect(tester.getTopLeft(dso).dy, lessThan(dsoTop));
          }
          expect(key('receivables_row_7').hitTestable(), findsOneWidget);
        }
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
