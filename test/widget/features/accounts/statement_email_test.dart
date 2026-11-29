import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/statement_email.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/contact.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/customer_repository.dart';

import 'receivables_harness.dart';

class _MockCustomerRepository extends Mock implements CustomerRepository {}

Customer _customer({List<Contact> contacts = const []}) => Customer(
  customerId: 7,
  code: 'C-7',
  name: 'Constructora Rivera',
  creditLimit: '85000.00',
  creditDays: 30,
  priceList: const PriceListRef(id: 1, name: 'Mostrador'),
  status: EntityStatus.active,
  contacts: contacts,
);

const _withEmail = Contact(
  contactId: 11,
  name: 'Mariana Rivera',
  email: 'mariana@example.mx',
);
const _other = Contact(
  contactId: 12,
  name: 'Cuentas por pagar',
  email: 'cxp@example.mx',
);
const _noEmail = Contact(contactId: 13, name: 'Sin correo');

const _scopedWithCustomers = {
  SystemObject.accountsReceivable: 2,
  SystemObject.customers: 2,
};

void main() {
  late ReceivablesHarness harness;
  late _MockCustomerRepository customers;

  setUp(() {
    harness = ReceivablesHarness();
    customers = _MockCustomerRepository();
  });

  Future<void> open(
    WidgetTester tester, {
    Map<SystemObject, int>? rights,
    bool administrator = false,
  }) async {
    await harness.pumpChild(
      tester,
      Consumer(
        builder: (context, ref, _) => FilledButton(
          key: const Key('open'),
          onPressed: () => sendStatementByEmail(context, ref, customerId: 7),
          child: const Text('enviar'),
        ),
      ),
      who: ReceivablesHarness.user(
        rights: rights ?? _scopedWithCustomers,
        administrator: administrator,
      ),
      surface: const Size(1400, 2000),
      extraOverrides: [customerRepositoryProvider.overrideWithValue(customers)],
    );
    await tester.tap(key('open'));
    await tester.pumpAndSettle();
  }

  void serve(Customer customer) => when(
    () => customers.get(customerId: any(named: 'customerId')),
  ).thenAnswer((_) async => customer);

  group('the contacts', () {
    testWidgets('a reader of Customers is offered the contacts that have an '
        'address', (tester) async {
      serve(_customer(contacts: [_withEmail, _other, _noEmail]));
      await open(tester);

      verify(() => customers.get(customerId: 7)).called(1);
      expect(find.text('Mariana Rivera · mariana@example.mx'), findsOneWidget);
      expect(find.text('Cuentas por pagar · cxp@example.mx'), findsOneWidget);
      expect(find.textContaining('Sin correo'), findsNothing);
    });

    testWidgets('a customer with none with an address says so', (tester) async {
      serve(_customer(contacts: [_noEmail]));
      await open(tester);

      expect(
        find.text('Este cliente no tiene contactos con correo.'),
        findsOneWidget,
      );
    });

    testWidgets('without Read on Customers nothing is fetched, the user is '
        'told, and typing still works', (tester) async {
      await open(tester, rights: const {SystemObject.accountsReceivable: 2});

      verifyNever(() => customers.get(customerId: any(named: 'customerId')));
      expect(
        find.text(
          'No tienes acceso a los contactos del cliente; escribe el correo.',
        ),
        findsOneWidget,
      );
      await tester.enterText(key('email_recipient_input'), 'a@example.mx');
      await tester.tap(key('email_recipient_add'));
      await tester.pump();
      expect(find.text('1 de 10 destinatarios'), findsOneWidget);
    });

    testWidgets('a customer that cannot be read is "unavailable", not '
        '"no contacts"', (tester) async {
      when(
        () => customers.get(customerId: any(named: 'customerId')),
      ).thenThrow(const AppError.network());
      await open(tester);

      expect(key('email_contacts_unavailable'), findsOneWidget);
      expect(key('email_no_contacts'), findsNothing);
    });
  });

  group('the scope note (FR-016)', () {
    testWidgets('a scoped user is told the statement covers every facility', (
      tester,
    ) async {
      serve(_customer(contacts: [_withEmail]));
      await open(tester);

      expect(key('email_notice'), findsOneWidget);
      expect(
        find.text(
          'Uso, disponible y el estado de cuenta consideran todas las '
          'sucursales.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a wide user, who sees every facility anyway, gets no note', (
      tester,
    ) async {
      serve(_customer(contacts: [_withEmail]));
      await open(tester, rights: const {}, administrator: true);

      expect(key('email_notice'), findsNothing);
    });
  });

  group('sending', () {
    testWidgets('sends the ticked contact by id and the typed address apart, '
        'then says to whom and when', (tester) async {
      serve(_customer(contacts: [_withEmail, _other]));
      await open(tester);
      await tester.tap(key('email_recipient_mariana@example.mx'));
      await tester.pump();
      await tester.enterText(
        key('email_recipient_input'),
        'contador@example.mx',
      );
      await tester.tap(key('email_recipient_add'));
      await tester.pump();

      await tester.tap(key('email_send'));
      await tester.pumpAndSettle();

      final call = harness.repository.emailCalls.single;
      expect(call.customerId, 7);
      expect(call.contacts, [11]);
      expect(call.to, ['contador@example.mx']);
      expect(key('email_recipients_dialog'), findsNothing);
      // The fake echoes the typed addresses back, at 2026-11-29 11:42.
      expect(
        find.textContaining('Enviado a contador@example.mx · 2026-11-29 11:42'),
        findsOneWidget,
      );
    });

    testWidgets('no mailer keeps the dialog open with the reason, and the '
        'recipients for a retry', (tester) async {
      serve(_customer(contacts: [_withEmail]));
      var attempts = 0;
      harness.repository.emailHandler = (_, ids, to) async {
        attempts++;
        if (attempts == 1) {
          throw AppError.server(
            problem: ApiProblem(
              codeName: 'email.not_configured',
              code: api.ErrorCode.emailPeriodNotConfigured,
              params: const {},
            ),
          );
        }
        return StatementEmailReceipt(
          recipients: ['mariana@example.mx'],
          sentAt: DateTime(2026, 11, 29, 12),
        );
      };
      await open(tester);
      await tester.tap(key('email_recipient_mariana@example.mx'));
      await tester.pump();

      await tester.tap(key('email_send'));
      await tester.pumpAndSettle();
      expect(
        find.text('El correo no está configurado en el servidor.'),
        findsOneWidget,
      );
      expect(key('email_recipients_dialog'), findsOneWidget);
      expect(find.textContaining('Enviado a'), findsNothing);

      await tester.tap(key('email_send'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(
        find.textContaining('Enviado a mariana@example.mx'),
        findsOneWidget,
      );
    });

    testWidgets('cancelling sends nothing and says nothing', (tester) async {
      serve(_customer(contacts: [_withEmail]));
      await open(tester);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(harness.repository.emailCalls, isEmpty);
      expect(find.textContaining('Enviado a'), findsNothing);
    });
  });
}
