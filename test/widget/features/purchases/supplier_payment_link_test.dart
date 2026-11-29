import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_link.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_status_chip.dart';

import '../../../unit/features/purchases/supplier_payment_fixtures.dart';
import 'supplier_payments_harness.dart';

/// Spec 082 research R3, R4 (T013).
void main() {
  group('SupplierPaymentLink', () {
    testWidgets('is a link to the payment with Read on 21', (tester) async {
      final h = SupplierPaymentsHarness();
      h.stubPayment(payment());

      final router = await h.pump(
        tester,
        child: const SupplierPaymentLink(paymentId: 501),
      );

      expect(find.byKey(const Key('sp_link_501')), findsOneWidget);
      await tester.tap(find.byKey(const Key('sp_link_501')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/purchases/supplier-payments/501');
    });

    testWidgets('is plain text without Read on 21', (tester) async {
      final h = SupplierPaymentsHarness();

      await h.pump(
        tester,
        who: SupplierPaymentsHarness.user(paymentRights: 0),
        child: const SupplierPaymentLink(paymentId: 501),
      );

      expect(find.byKey(const Key('sp_link_501')), findsNothing);
      expect(find.text('501'), findsOneWidget);
    });
  });

  group('SupplierPaymentStatusChip', () {
    testWidgets('names both statuses', (tester) async {
      final h = SupplierPaymentsHarness();

      await h.pump(
        tester,
        child: const Column(
          children: [
            SupplierPaymentStatusChip(status: SupplierPaymentStatus.active),
            SupplierPaymentStatusChip(status: SupplierPaymentStatus.cancelled),
          ],
        ),
      );

      expect(find.text('Vigente'), findsOneWidget);
      expect(find.text('Cancelado'), findsOneWidget);
    });
  });
}
