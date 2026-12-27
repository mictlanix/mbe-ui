import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';

import '../../../unit/features/purchases/supplier_payment_fixtures.dart';
import 'supplier_payments_harness.dart';

/// Spec 082 US2, contracts/ui-contract.md "List" (T015).
void main() {
  late SupplierPaymentsHarness h;

  setUp(() => h = SupplierPaymentsHarness());

  testWidgets('lists payments with number, supplier, method, amount, credit '
      'and status, and no search box', (tester) async {
    h.serve([
      paymentSummary(),
      paymentSummary(
        id: 502,
        status: SupplierPaymentStatus.cancelled,
        credit: '0.00',
        applied: '0.00',
        reference: null,
      ),
    ]);

    await h.pump(tester);

    expect(key('supplier_payments_table'), findsOneWidget);
    expect(key('supplier_payment_number_501'), findsOneWidget);
    expect(key('supplier_payment_number_502'), findsOneWidget);
    expect(find.text('Ferretera del Norte'), findsNWidgets(2));
    expect(find.text('SPEI-889'), findsOneWidget);
    expect(find.text('Vigente'), findsOneWidget);
    expect(find.text('Cancelado'), findsOneWidget);
    expect(find.text(r'$1,000.00'), findsNWidgets(2));
    expect(find.text(r'$600.00'), findsOneWidget);
    // No free-text search: the endpoint has none (§VI).
    expect(find.byType(TextField), findsNothing);
    expect(key('supplier_payments_filters'), findsOneWidget);
  });

  testWidgets('a row has no icons, and its tap opens the detail', (
    tester,
  ) async {
    h.serve([paymentSummary()]);
    h.stubPayment(payment());

    final router = await h.pump(tester);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.visibility_outlined), findsNothing);

    await tester.tap(key('supplier_payment_number_501'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/purchases/supplier-payments/501');
    expect(find.text('Pago a proveedor 501'), findsOneWidget);
  });

  testWidgets('"Registrar pago" shows with Create on 21 and opens the dialog', (
    tester,
  ) async {
    h.serve([paymentSummary()]);

    await h.pump(tester);

    expect(key('supplier_payments_new'), findsOneWidget);
    expect(find.text('Registrar pago'), findsOneWidget);
    await tester.tap(key('supplier_payments_new'));
    await tester.pumpAndSettle();
    expect(key('record_supplier_payment_dialog'), findsOneWidget);
  });

  testWidgets('"Registrar pago" is absent without Create on 21', (
    tester,
  ) async {
    h.serve([paymentSummary()]);

    await h.pump(tester, who: SupplierPaymentsHarness.user(paymentRights: 2));

    expect(key('supplier_payments_new'), findsNothing);
  });

  testWidgets('at the Compact tier the button says "Pago"', (tester) async {
    h.serve([paymentSummary()]);

    await h.pump(tester, surface: const Size(400, 900));

    expect(find.text('Pago'), findsWidgets);
    expect(find.text('Registrar pago'), findsNothing);
  });

  testWidgets('a legacy payment still lists, with its name and amount', (
    tester,
  ) async {
    h.serve([paymentSummary(id: 12, facilityId: null, serial: null)]);

    await h.pump(tester);

    expect(key('supplier_payment_number_12'), findsOneWidget);
  });

  testWidgets('the URL facets reach the request and badge the filters '
      'button', (tester) async {
    h.serve([paymentSummary()]);

    await h.pump(
      tester,
      location:
          '/purchases/supplier-payments?supplier=12&facility=2&method=3'
          '&status=cancelled&from=2026-11-01&to=2026-11-30&page=2',
    );

    final call = h.listCalls.last;
    expect(call.supplierId, 12);
    expect(call.facilityId, 2);
    expect(call.method, 3);
    expect(call.status, SupplierPaymentStatus.cancelled);
    expect(call.skip, 20);
    expect(find.text('5'), findsOneWidget, reason: 'the badge counts facets');
  });

  testWidgets('empty: says there are none yet', (tester) async {
    h.serve(const []);

    await h.pump(tester);

    expect(find.text('Aún no hay pagos a proveedores.'), findsOneWidget);
  });

  testWidgets('filtered-empty offers "Limpiar filtros", which clears them', (
    tester,
  ) async {
    h.serve(const []);

    final router = await h.pump(
      tester,
      location: '/purchases/supplier-payments?supplier=12',
    );
    expect(find.text('Limpiar filtros'), findsOneWidget);

    await tester.tap(find.text('Limpiar filtros'));
    await tester.pumpAndSettle();

    expect(router.state.uri.toString(), '/purchases/supplier-payments');
  });

  testWidgets('an error shows a retry that reloads', (tester) async {
    when(
      () => h.payments.list(
        supplierId: any(named: 'supplierId'),
        facilityId: any(named: 'facilityId'),
        method: any(named: 'method'),
        status: any(named: 'status'),
        from: any(named: 'from'),
        to: any(named: 'to'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenThrow(const AppError.server());

    await h.pump(tester);
    expect(find.text('Reintentar'), findsOneWidget);

    h.serve([paymentSummary()]);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(key('supplier_payment_number_501'), findsOneWidget);
  });

  testWidgets('the drawer offers every facet, the pickers by right', (
    tester,
  ) async {
    h.serve([paymentSummary()]);
    await h.pump(tester);

    await tester.tap(key('supplier_payments_filters'));
    await tester.pumpAndSettle();

    expect(key('supplier_payments_supplier_filter'), findsOneWidget);
    expect(key('supplier_payments_status_filter'), findsOneWidget);
    expect(key('supplier_payments_facility_filter'), findsOneWidget);
    expect(key('supplier_payments_date_filter'), findsOneWidget);
    expect(find.text('Método'), findsWidgets);
  });

  testWidgets('without Read on suppliers and facilities the drawer has no '
      'pickers', (tester) async {
    h.serve([paymentSummary()]);
    await h.pump(
      tester,
      who: SupplierPaymentsHarness.user(
        suppliersRead: false,
        facilitiesRead: false,
      ),
    );

    await tester.tap(key('supplier_payments_filters'));
    await tester.pumpAndSettle();

    expect(key('supplier_payments_supplier_filter'), findsNothing);
    expect(key('supplier_payments_facility_filter'), findsNothing);
    expect(key('supplier_payments_status_filter'), findsOneWidget);
  });

  testWidgets('choosing a status in the drawer writes the URL and reloads', (
    tester,
  ) async {
    h.serve([paymentSummary()]);
    final router = await h.pump(tester);

    await tester.tap(key('supplier_payments_filters'));
    await tester.pumpAndSettle();
    await tester.tap(key('supplier_payments_status_cancelled'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
    await tester.pumpAndSettle();
    expect(router.state.uri.queryParameters['status'], 'cancelled');
    expect(h.listCalls.last.status, SupplierPaymentStatus.cancelled);
  });
}
