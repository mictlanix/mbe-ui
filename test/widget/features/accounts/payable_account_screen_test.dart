import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';

import '../../../unit/features/accounts/payables_fixtures.dart';
import 'payables_harness.dart';

AppError _supplierNotFound() => AppError.notFound(
  null,
  ApiProblem(
    codeName: 'resource.not_found',
    code: api.ErrorCode.resourcePeriodNotFound,
    params: const {'resource': 'supplier', 'id': 99},
  ),
);

void main() {
  late PayablesHarness harness;
  setUp(() => harness = PayablesHarness());

  String text(WidgetTester tester, String k) =>
      tester.widget<Text>(key(k)).data!;

  group('populated', () {
    testWidgets('shows the header, the open orders and the payments with '
        'credit, and no scope note', (tester) async {
      await harness.pumpAccount(tester, who: PayablesHarness.fullUser());

      expect(find.text('Aceros del Bajío'), findsWidgets);
      expect(text(tester, 'receivable_account_owed'), contains('640,000.00'));
      expect(text(tester, 'receivable_account_net'), contains('615,000.00'));
      expect(key('receivable_account_scope'), findsNothing);

      expect(find.text('Órdenes abiertas'), findsOneWidget);
      expect(key('payable_orders_table'), findsOneWidget);
      expect(key('payable_order_412'), findsOneWidget);
      expect(key('payable_order_431'), findsOneWidget);
      expect(key('payable_order_447'), findsOneWidget);

      expect(find.text('Pagos con saldo a favor'), findsOneWidget);
      expect(key('payable_payments_table'), findsOneWidget);
      expect(find.text('#212'), findsOneWidget);
      expect(harness.repository.accountCalls, [318]);
    });

    testWidgets('the orders come as the server sends them, and the one with '
        'no receipt says so', (tester) async {
      await harness.pumpAccount(tester, who: PayablesHarness.fullUser());

      expect(text(tester, 'payable_order_due_412'), '2027-02-14');
      expect(text(tester, 'payable_order_due_447'), 'Sin recepción');
      expect(text(tester, 'payable_order_days_447'), '0 (Al corriente)');
      expect(find.text('CEN-95, SUR-14'), findsOneWidget);
      expect(text(tester, 'payable_order_balance_431'), contains('220,000.00'));
    });

    testWidgets('the PO number is the bare id, as the Órdenes de compra list '
        'shows it', (tester) async {
      await harness.pumpAccount(tester, who: PayablesHarness.fullUser());

      expect(tester.widget<RecordIdText>(key('payable_order_412')).text, '412');
      expect(find.text('#412'), findsNothing);
    });
  });

  group('links by rights', () {
    testWidgets('with Read on purchase orders and supplier payments, the PO '
        'number and the payment open their screens', (tester) async {
      final router = await harness.pumpAccount(
        tester,
        who: PayablesHarness.fullUser(),
      );

      await tester.tap(key('payable_order_link_412'));
      await tester.pumpAndSettle();
      expect(currentRouteUri(router).path, '/purchases/orders/412');
      expect(key('order_stand_in'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      // The header's two rows of tiles (#476) put the payments below the fold.
      await tester.ensureVisible(find.text('#212'));
      await tester.tap(find.text('#212'));
      await tester.pumpAndSettle();
      expect(currentRouteUri(router).path, '/purchases/supplier-payments/212');
    });

    testWidgets('the rights-limited reader (19 alone) sees plain numbers, '
        'plain payments and no ⊕', (tester) async {
      final router = await harness.pumpAccount(tester);

      expect(key('payable_order_link_412'), findsNothing);
      expect(key('payable_order_412'), findsOneWidget);
      expect(key('payable_order_apply_412'), findsNothing);

      await tester.tap(find.text('#212'));
      await tester.pumpAndSettle();
      expect(currentRouteUri(router).path, '/purchases/payables/318');
    });
  });

  group('states', () {
    testWidgets('nothing open: the message, the header and the payments '
        'stay', (tester) async {
      harness.repository.accountResult = domainSupplierAccount(
        documents: const [],
        summary: domainSupplierSummary(
          owed: '0.00',
          overdue: '0.00',
          net: '-25000.00',
        ),
      );
      await harness.pumpAccount(tester);

      expect(find.text('Este proveedor no tiene órdenes abiertas.'), findsOne);
      expect(key('payable_orders_table'), findsNothing);
      expect(key('receivable_account_owed'), findsOneWidget);
      expect(find.text('#212'), findsOneWidget);
      expect(text(tester, 'receivable_account_net'), startsWith('-'));
    });

    testWidgets('no payment with credit says so', (tester) async {
      harness.repository.accountResult = domainSupplierAccount(
        payments: const [],
      );
      await harness.pumpAccount(tester);

      expect(find.text('Sin pagos con saldo a favor.'), findsOneWidget);
    });

    testWidgets('a missing supplier: the message and a way back', (
      tester,
    ) async {
      harness.repository.accountHandler = (_) async =>
          throw _supplierNotFound();
      final router = await harness.pumpAccount(tester, supplierId: '99');

      expect(key('payable_account_not_found'), findsOneWidget);
      expect(find.text('No se encontró el proveedor.'), findsOneWidget);

      await tester.tap(key('payable_account_back_to_list'));
      await tester.pumpAndSettle();
      expect(currentRouteUri(router).path, '/purchases/payables');
      expect(key('summary_stand_in'), findsOneWidget);
    });

    testWidgets('an address that is not a number is not found, and asks the '
        'server nothing', (tester) async {
      await harness.pumpAccount(tester, supplierId: 'abc');

      expect(key('payable_account_not_found'), findsOneWidget);
      expect(harness.repository.accountCalls, isEmpty);
    });

    testWidgets('an error offers Reintentar, and a retry loads the '
        'account', (tester) async {
      var calls = 0;
      harness.repository.accountHandler = (_) async {
        calls++;
        if (calls == 1) throw const AppError.network();
        return domainSupplierAccount();
      };
      await harness.pumpAccount(tester);

      expect(key('payable_account_load_failed'), findsOneWidget);
      expect(key('payable_orders_table'), findsNothing);

      await tester.tap(key('payable_account_retry_button'));
      await tester.pumpAndSettle();

      expect(key('payable_orders_table'), findsOneWidget);
    });

    testWidgets('loading shows a spinner', (tester) async {
      final pending = Completer<PartyAccount>();
      harness.repository.accountHandler = (_) => pending.future;
      await harness.pumpAccount(tester, settle: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      pending.complete(domainSupplierAccount());
      await tester.pumpAndSettle();
      expect(key('payable_orders_table'), findsOneWidget);
    });
  });

  testWidgets('the compact tier folds the header and keeps the order tiles', (
    tester,
  ) async {
    await harness.pumpAccount(tester, surface: const Size(400, 900));

    expect(tester.takeException(), isNull);
    expect(key('receivable_account_details_toggle'), findsOneWidget);
    expect(key('payable_order_412'), findsOneWidget);
    expect(key('payable_order_balance_412'), findsOneWidget);
  });
}
