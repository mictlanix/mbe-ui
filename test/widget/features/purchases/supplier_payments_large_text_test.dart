import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/supplier_repository.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';

import '../../../unit/features/purchases/supplier_payment_fixtures.dart';
import 'supplier_payments_harness.dart';

/// Spec 082 quickstart step 13 (constitution §V, §VI): at the largest text
/// level, on a desktop and on a phone, the list, the record dialog and the
/// detail do not overflow, and amounts and status are never cut.
void main() {
  const desktop = Size(1280, 800);
  const phone = Size(360, 800);
  const bigAmount = '1234567.89';
  const bigMoney = r'$1,234,567.89';

  void useExtraLargeText(WidgetTester tester) {
    tester.platformDispatcher.textScaleFactorTestValue =
        TextSizeLevel.extraLarge.factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  for (final (name, surface) in [('desktop', desktop), ('phone', phone)]) {
    group(name, () {
      testWidgets('list: no overflow, amount and status whole', (tester) async {
        useExtraLargeText(tester);
        final h = SupplierPaymentsHarness()
          ..serve([
            paymentSummary(
              amount: bigAmount,
              credit: bigAmount,
              applied: '0.00',
              supplierName:
                  'Comercializadora de Ferretería y Tornillería del '
                  'Norte de México',
              reference: 'REF-MUY-LARGA-0000000000001',
            ),
            paymentSummary(
              id: 502,
              status: SupplierPaymentStatus.cancelled,
              credit: '0.00',
              applied: '0.00',
            ),
          ]);

        await h.pump(tester, surface: surface);

        expect(tester.takeException(), isNull);
        expect(key('supplier_payments_table'), findsOneWidget);
        expect(find.text(bigMoney), findsWidgets);
        expect(find.text('Cancelado'), findsOneWidget);
        expect(find.text('Vigente'), findsOneWidget);
        expect(key('supplier_payments_new'), findsOneWidget);
      });

      testWidgets('detail: no overflow, amounts and the action area whole', (
        tester,
      ) async {
        useExtraLargeText(tester);
        final h = SupplierPaymentsHarness()..serve(const []);
        h.stubPayment(
          payment(
            head: paymentSummary(
              amount: bigAmount,
              credit: '600.00',
              applied: '1233967.89',
              supplierName:
                  'Comercializadora de Ferretería y Tornillería del Norte de '
                  'México',
              reference: 'REF-MUY-LARGA-0000000000001',
            ),
            applications: [
              application(amount: '1233967.89'),
              application(id: 9002, orderId: 11081, reversed: true),
            ],
          ),
        );

        await h.pump(
          tester,
          surface: surface,
          location: '/purchases/supplier-payments/501',
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.widget<Text>(key('supplier_payment_amount')).data,
          bigMoney,
        );
        expect(key('sp_apply'), findsOneWidget);
        expect(key('sp_cancel'), findsOneWidget);
        expect(key('sp_reverse_9001'), findsOneWidget);
        expect(find.text('Revertida'), findsOneWidget);
      });

      testWidgets('record dialog: no overflow with the orders block', (
        tester,
      ) async {
        useExtraLargeText(tester);
        final h = SupplierPaymentsHarness()..serve(const []);
        h.serveBalance(
          supplierBalance(
            orders: [
              balanceOrder(
                orderId: 11080,
                total: bigAmount,
                balance: bigAmount,
              ),
              balanceOrder(orderId: 11081, day: 5),
            ],
          ),
        );
        when(
          () => h.suppliers.list(
            search: any(named: 'search'),
            skip: any(named: 'skip'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer(
          (_) async => const SupplierListResult(
            items: [
              SupplierListItem(
                supplierId: 12,
                code: 'P-012',
                name: 'Ferretera del Norte',
              ),
            ],
            total: 1,
          ),
        );
        await h.pump(tester, surface: surface);
        await tester.tap(key('supplier_payments_new'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.descendant(
            of: key('sp_record_supplier'),
            matching: find.byType(TextField),
          ),
          'P-0',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('P-012 — Ferretera del Norte').last);
        await tester.pumpAndSettle();
        await tester.enterText(key('sp_record_amount'), bigAmount);
        await tester.pumpAndSettle();
        await tester.ensureVisible(key('sp_orders_fill'));
        await tester.tap(key('sp_orders_fill'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(key('sp_orders_footer'), findsOneWidget);
        expect(key('sp_record_submit'), findsOneWidget);
      });
    });
  }
}
