import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/documents/domain/document_kind.dart';
import 'package:mbe_ui/core/documents/domain/document_ref.dart';
import 'package:mbe_ui/core/documents/presentation/document_actions.dart';

import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

/// Every preview the screen asked for, answered without opening a dialog.
class _FakeDocumentActions extends DocumentActions {
  _FakeDocumentActions(super.ref, this.previews);

  final List<DocumentRef> previews;

  @override
  Future<void> preview(BuildContext context, DocumentRef ref) async =>
      previews.add(ref);
}

void main() {
  late ReceivablesHarness harness;
  late List<DocumentRef> previews;

  setUp(() {
    harness = ReceivablesHarness();
    previews = [];
  });

  Future<void> pump(
    WidgetTester tester, {
    Map<SystemObject, int> rights = const {SystemObject.accountsReceivable: 2},
    bool administrator = false,
    Size surface = const Size(1400, 1000),
  }) => harness.pumpAccount(
    tester,
    who: ReceivablesHarness.user(rights: rights, administrator: administrator),
    surface: surface,
    extraOverrides: [
      documentActionsProvider.overrideWith(
        (ref) => _FakeDocumentActions(ref, previews),
      ),
    ],
  );

  testWidgets('both statement actions are offered to a reader of 18 alone', (
    tester,
  ) async {
    await pump(tester);

    expect(key('receivable_statement_view'), findsOneWidget);
    expect(key('receivable_statement_email'), findsOneWidget);
    expect(find.text('Estado de cuenta'), findsOneWidget);
    expect(find.text('Enviar por correo'), findsOneWidget);
  });

  testWidgets('they sit in the header, not the app bar', (tester) async {
    await pump(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: key('receivable_statement_view'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: key('receivable_account_actions'),
        matching: key('receivable_statement_view'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Estado de cuenta previews the customer\'s statement', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(key('receivable_statement_view'));
    await tester.pumpAndSettle();

    final ref = previews.single;
    expect(ref.kind, DocumentKind.customerStatement);
    expect(ref.recordId, 7);
    expect(ref.title, 'Estado de cuenta · Constructora Rivera');
  });

  testWidgets('Enviar por correo opens the recipients dialog with the scope '
      'note for a scoped user', (tester) async {
    await pump(tester);

    await tester.tap(key('receivable_statement_email'));
    await tester.pumpAndSettle();

    expect(key('email_recipients_dialog'), findsOneWidget);
    expect(find.text('Enviar estado de cuenta'), findsOneWidget);
    // No Customers read: the contacts are unavailable, typing still works.
    expect(key('email_contacts_unavailable'), findsOneWidget);
    expect(key('email_notice'), findsOneWidget);
  });

  testWidgets('a sent statement says to whom and when', (tester) async {
    await pump(tester, surface: const Size(1400, 2000));
    await tester.tap(key('receivable_statement_email'));
    await tester.pumpAndSettle();

    await tester.enterText(key('email_recipient_input'), 'yo@example.mx');
    await tester.pump();
    await tester.tap(key('email_send'));
    await tester.pumpAndSettle();

    expect(harness.repository.emailCalls.single.to, ['yo@example.mx']);
    expect(find.textContaining('Enviado a yo@example.mx'), findsOneWidget);
  });

  testWidgets('with nothing open the statement actions are still there', (
    tester,
  ) async {
    harness.repository.accountResult = domainAccount(documents: const []);
    await pump(tester);

    expect(key('receivable_orders_empty'), findsOneWidget);
    expect(key('receivable_statement_view'), findsOneWidget);
    expect(key('receivable_statement_email'), findsOneWidget);
  });

  testWidgets('at phone width the actions stay in view while the details are '
      'folded', (tester) async {
    await pump(tester, surface: const Size(400, 900));

    expect(tester.takeException(), isNull);
    expect(key('receivable_account_details'), findsNothing);
    expect(key('receivable_statement_view'), findsOneWidget);
    expect(key('receivable_statement_email'), findsOneWidget);
  });
}
