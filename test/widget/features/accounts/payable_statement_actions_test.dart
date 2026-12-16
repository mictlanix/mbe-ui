import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/documents/presentation/document_actions.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/contact.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/supplier_repository.dart';

import '../../../unit/features/accounts/payables_fixtures.dart';
import 'payables_harness.dart';

class _MockSupplierRepository extends Mock implements SupplierRepository {}

/// Every preview the screen asked for, answered without opening a dialog.
class _FakeDocumentActions extends DocumentActions {
  _FakeDocumentActions(super.ref, this.previews);

  final List<DocumentRef> previews;

  @override
  Future<void> preview(BuildContext context, DocumentRef ref) async =>
      previews.add(ref);
}

Supplier _supplier({List<Contact> contacts = const []}) => Supplier(
  supplierId: 318,
  code: 'P-318',
  name: 'Aceros del Bajío',
  creditLimit: '500000.00',
  creditDays: 30,
  contacts: contacts,
);

const _sales = Contact(
  contactId: 21,
  name: 'Ventas',
  email: 'ventas@example.mx',
);
const _collections = Contact(
  contactId: 22,
  name: 'Cobranza',
  email: 'cobranza@example.mx',
);
const _noEmail = Contact(contactId: 23, name: 'Sin correo');

const _payablesOnly = {SystemObject.accountsPayable: 2};
const _withSuppliers = {
  SystemObject.accountsPayable: 2,
  SystemObject.suppliers: 2,
};

void main() {
  late PayablesHarness harness;
  late _MockSupplierRepository suppliers;
  late List<DocumentRef> previews;

  setUp(() {
    harness = PayablesHarness();
    suppliers = _MockSupplierRepository();
    previews = [];
  });

  Future<void> pump(
    WidgetTester tester, {
    Map<SystemObject, int> rights = _payablesOnly,
    Size surface = const Size(1400, 2000),
  }) => harness.pumpAccount(
    tester,
    who: PayablesHarness.user(rights: rights),
    surface: surface,
    extraOverrides: [
      supplierRepositoryProvider.overrideWithValue(suppliers),
      documentActionsProvider.overrideWith(
        (ref) => _FakeDocumentActions(ref, previews),
      ),
    ],
  );

  void serve(Supplier supplier) => when(
    () => suppliers.get(supplierId: any(named: 'supplierId')),
  ).thenAnswer((_) async => supplier);

  Future<void> openEmail(WidgetTester tester) async {
    await tester.tap(key('payable_statement_email'));
    await tester.pumpAndSettle();
  }

  group('the actions', () {
    testWidgets('both are offered to a reader of 19 alone, in the header '
        'and not the app bar', (tester) async {
      await pump(tester);

      expect(key('payable_statement_view'), findsOneWidget);
      expect(key('payable_statement_email'), findsOneWidget);
      expect(find.text('Estado de cuenta'), findsOneWidget);
      expect(find.text('Enviar por correo'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: key('payable_statement_view'),
        ),
        findsNothing,
      );
    });

    testWidgets('with nothing open they are still there', (tester) async {
      harness.repository.accountResult = domainSupplierAccount(
        documents: const [],
      );
      await pump(tester);

      expect(key('payable_orders_empty'), findsOneWidget);
      expect(key('payable_statement_view'), findsOneWidget);
      expect(key('payable_statement_email'), findsOneWidget);
    });

    testWidgets('at phone width they stay in view while the details are '
        'folded', (tester) async {
      await pump(tester, surface: const Size(400, 900));

      expect(tester.takeException(), isNull);
      expect(key('receivable_account_details'), findsNothing);
      expect(key('payable_statement_view'), findsOneWidget);
      expect(key('payable_statement_email'), findsOneWidget);
    });

    testWidgets('Estado de cuenta previews the supplier\'s statement, by the '
        'supplier id', (tester) async {
      await pump(tester);

      await tester.tap(key('payable_statement_view'));
      await tester.pumpAndSettle();

      final ref = previews.single;
      expect(ref.kind, DocumentKind.supplierStatement);
      expect(ref.recordId, 318);
      expect(ref.title, 'Estado de cuenta · Aceros del Bajío');
    });
  });

  group('the contacts', () {
    testWidgets('a reader of Suppliers is offered the contacts that have an '
        'address, and no scope note', (tester) async {
      serve(_supplier(contacts: [_sales, _collections, _noEmail]));
      await pump(tester, rights: _withSuppliers);
      await openEmail(tester);

      verify(() => suppliers.get(supplierId: 318)).called(1);
      expect(key('email_recipients_dialog'), findsOneWidget);
      expect(find.text('Enviar estado de cuenta'), findsOneWidget);
      expect(find.text('Ventas · ventas@example.mx'), findsOneWidget);
      expect(find.text('Cobranza · cobranza@example.mx'), findsOneWidget);
      expect(find.textContaining('Sin correo'), findsNothing);
      expect(key('email_notice'), findsNothing);
    });

    testWidgets('a supplier with none with an address says so, and typing '
        'still works', (tester) async {
      serve(_supplier(contacts: [_noEmail]));
      await pump(tester, rights: _withSuppliers);
      await openEmail(tester);

      expect(
        find.text(
          'El proveedor no tiene contactos con correo. Escribe una dirección.',
        ),
        findsOneWidget,
      );
      expect(key('email_recipient_input'), findsOneWidget);
    });

    testWidgets('without Read on Suppliers nothing is fetched, the user is '
        'told, and typing still works', (tester) async {
      await pump(tester);
      await openEmail(tester);

      verifyNever(() => suppliers.get(supplierId: any(named: 'supplierId')));
      expect(key('email_contacts_unavailable'), findsOneWidget);
      expect(
        find.text(
          'Los contactos del proveedor no están disponibles. Escribe una '
          'dirección.',
        ),
        findsOneWidget,
      );
      expect(key('email_recipient_input'), findsOneWidget);
    });

    testWidgets('a supplier that cannot be read is "unavailable", not "no '
        'contacts"', (tester) async {
      when(
        () => suppliers.get(supplierId: any(named: 'supplierId')),
      ).thenThrow(const AppError.network());
      await pump(tester, rights: _withSuppliers);
      await openEmail(tester);

      expect(key('email_contacts_unavailable'), findsOneWidget);
      expect(key('email_no_contacts'), findsNothing);
    });
  });

  group('validation', () {
    testWidgets('Enviar is off with no recipient', (tester) async {
      serve(_supplier(contacts: [_sales]));
      await pump(tester, rights: _withSuppliers);
      await openEmail(tester);

      expect(tester.widget<FilledButton>(key('email_send')).onPressed, isNull);
      expect(find.text('Elige al menos un destinatario.'), findsOneWidget);
    });

    testWidgets('an invalid address is refused, and an 11th recipient too', (
      tester,
    ) async {
      await pump(tester);
      await openEmail(tester);

      await tester.enterText(key('email_recipient_input'), 'no-es-correo');
      await tester.tap(key('email_recipient_add'));
      await tester.pump();
      expect(find.text('Correo no válido.'), findsOneWidget);

      for (var i = 1; i <= 11; i++) {
        await tester.enterText(key('email_recipient_input'), 'a$i@example.mx');
        await tester.tap(key('email_recipient_add'));
        await tester.pump();
      }
      expect(find.text('Máximo 10 destinatarios.'), findsOneWidget);
      expect(find.text('10 de 10 destinatarios'), findsOneWidget);
    });
  });

  group('sending', () {
    testWidgets('sends the ticked contact by id and the typed address apart, '
        'then says to whom and when', (tester) async {
      serve(_supplier(contacts: [_sales, _collections]));
      await pump(tester, rights: _withSuppliers);
      await openEmail(tester);
      await tester.tap(key('email_recipient_ventas@example.mx'));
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
      expect(call.supplierId, 318);
      expect(call.contacts, [21]);
      expect(call.to, ['contador@example.mx']);
      expect(key('email_recipients_dialog'), findsNothing);
      // The fake echoes the typed addresses back, at 2027-02-01 11:42.
      expect(
        find.textContaining('Enviado a contador@example.mx · 2027-02-01 11:42'),
        findsOneWidget,
      );
    });

    testWidgets('no mailer keeps the dialog open with the reason, and the '
        'recipients for a retry', (tester) async {
      serve(_supplier(contacts: [_sales]));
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
          recipients: ['ventas@example.mx'],
          sentAt: DateTime(2027, 2, 1, 12),
        );
      };
      await pump(tester, rights: _withSuppliers);
      await openEmail(tester);
      await tester.tap(key('email_recipient_ventas@example.mx'));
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
        find.textContaining('Enviado a ventas@example.mx'),
        findsOneWidget,
      );
    });

    testWidgets('cancelling sends nothing and says nothing', (tester) async {
      serve(_supplier(contacts: [_sales]));
      await pump(tester, rights: _withSuppliers);
      await openEmail(tester);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(harness.repository.emailCalls, isEmpty);
      expect(find.textContaining('Enviado a'), findsNothing);
    });
  });
}
