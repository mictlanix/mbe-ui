import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';

import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

const _scoped = {
  SystemObject.accountsReceivable: 2,
  SystemObject.customerPayments: 6,
};

void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  Future<GoRouter> pumpAdmin(
    WidgetTester tester, {
    String customerId = '7',
    Size surface = const Size(1400, 1000),
    bool settle = true,
  }) => harness.pumpAccount(
    tester,
    customerId: customerId,
    who: ReceivablesHarness.user(rights: const {}, administrator: true),
    surface: surface,
    settle: settle,
  );

  testWidgets('shows the header, the open orders and the payments to apply', (
    tester,
  ) async {
    await pumpAdmin(tester);

    // The customer's name is the title.
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Constructora Rivera'),
      ),
      findsOneWidget,
    );
    expect(key('receivable_account_figures'), findsOneWidget);
    expect(find.text('Pedidos abiertos'), findsOneWidget);
    expect(key('receivable_orders_table'), findsOneWidget);
    expect(find.text('CEN-881'), findsOneWidget);
    expect(find.text('Pagos por aplicar'), findsOneWidget);
    expect(key('receivable_payments_table'), findsOneWidget);
    expect(find.text('#4410'), findsOneWidget);
    expect(harness.repository.accountCalls, [7]);
  });

  testWidgets('the app bar carries no actions', (tester) async {
    await pumpAdmin(tester);

    final bar = tester.widget<AppBar>(find.byType(AppBar));
    expect(bar.actions ?? const <Widget>[], isEmpty);
  });

  testWidgets('a scoped user is told the figures include every facility, and '
      'cannot name the salesperson or open the order', (tester) async {
    await harness.pumpAccount(
      tester,
      who: ReceivablesHarness.user(rights: _scoped),
    );

    expect(
      find.text(
        'Uso, disponible y el estado de cuenta consideran todas las '
        'sucursales.',
      ),
      findsOneWidget,
    );
    expect(find.text('—'), findsWidgets);
    expect(key('receivable_order_link_881'), findsNothing);
  });

  testWidgets('with nothing open the orders say so and the rest stays', (
    tester,
  ) async {
    harness.repository.accountResult = domainAccount(documents: const []);
    await pumpAdmin(tester);

    expect(
      find.text('Este cliente no tiene pedidos abiertos en tu alcance.'),
      findsOneWidget,
    );
    expect(key('receivable_orders_table'), findsNothing);
    expect(key('receivable_account_figures'), findsOneWidget);
    expect(key('receivable_payments_table'), findsOneWidget);
  });

  testWidgets('no payment to apply says so', (tester) async {
    harness.repository.accountResult = domainAccount(payments: const []);
    await pumpAdmin(tester);

    expect(find.text('Sin pagos por aplicar.'), findsOneWidget);
    expect(key('receivable_payments_table'), findsNothing);
  });

  testWidgets('a payment row opens the payment, for a reader of payments', (
    tester,
  ) async {
    final router = await pumpAdmin(tester);

    // The header's two rows of tiles (#476) put the payments below the fold.
    await tester.ensureVisible(find.text('#4410'));
    await tester.tap(find.text('#4410'));
    await tester.pumpAndSettle();

    expect(currentRouteUri(router).path, '/sales/payments/4410');
  });

  group('failures', () {
    testWidgets('an unknown customer says so, and Back goes to the summary', (
      tester,
    ) async {
      harness.repository.accountHandler = (_) async =>
          throw const AppError.notFound();
      final router = await pumpAdmin(tester, customerId: '99');

      expect(key('receivable_account_not_found'), findsOneWidget);
      expect(find.text('Cliente no encontrado.'), findsOneWidget);

      await tester.tap(key('receivable_account_back_to_list'));
      await tester.pumpAndSettle();

      expect(currentRouteUri(router).path, '/sales/receivables');
      expect(key('summary_stand_in'), findsOneWidget);
    });

    testWidgets('an address that is not a number is not found, with no '
        'request', (tester) async {
      await pumpAdmin(tester, customerId: 'abc');

      expect(key('receivable_account_not_found'), findsOneWidget);
      expect(harness.repository.accountCalls, isEmpty);
    });

    testWidgets('a load failure offers Back and Reintentar, and a retry '
        'loads it', (tester) async {
      var calls = 0;
      harness.repository.accountHandler = (_) async {
        calls++;
        if (calls == 1) throw const AppError.network();
        return domainAccount();
      };
      await pumpAdmin(tester);

      expect(key('receivable_account_load_failed'), findsOneWidget);
      expect(key('receivable_account_back_to_list'), findsOneWidget);

      await tester.tap(key('receivable_account_retry_button'));
      await tester.pumpAndSettle();

      expect(key('receivable_account_figures'), findsOneWidget);
    });

    testWidgets('a facility refusal reads in Spanish from its code', (
      tester,
    ) async {
      harness.repository.accountHandler = (_) async => throw AppError.server(
        problem: ApiProblem(
          codeName: 'facility.other_facility',
          code: api.ErrorCode.facilityPeriodOtherFacility,
          params: const {'resource': 'receivable'},
        ),
      );
      await pumpAdmin(tester);

      expect(
        find.text(
          'Esta cuenta por cobrar pertenece a otra sucursal, y no tienes '
          'acceso a otras sucursales.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('while loading it shows progress, then the account', (
      tester,
    ) async {
      final pending = Completer<PartyAccount>();
      harness.repository.accountHandler = (_) => pending.future;
      await pumpAdmin(tester, settle: false);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      pending.complete(domainAccount());
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(key('receivable_account_figures'), findsOneWidget);
    });
  });

  testWidgets('the compact tier folds the details and still shows the '
      'orders', (tester) async {
    await pumpAdmin(tester, surface: const Size(400, 900));

    expect(tester.takeException(), isNull);
    expect(key('receivable_account_details'), findsNothing);
    expect(find.text('Más detalles'), findsOneWidget);
    expect(key('receivable_orders_table'), findsOneWidget);
  });
}
