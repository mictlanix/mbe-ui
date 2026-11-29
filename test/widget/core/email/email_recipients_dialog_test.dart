import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/email/email_recipients_dialog.dart';
import 'package:mbe_ui/core/email/recipients.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

class _FixedAuthNotifier extends AuthNotifier {
  @override
  Future<AuthState> build() async => const AuthState.authenticated(
    token: 't',
    user: User(
      userId: 'u',
      email: 'u@example.com',
      administrator: true,
      status: EntityStatus.active,
      sessionVersion: 1,
      privileges: [],
    ),
  );
}

const _contacts = [
  EmailContact(id: 11, name: 'Mariana Rivera', email: 'mariana@example.mx'),
  EmailContact(id: 12, name: 'Cuentas por pagar', email: 'cxp@example.mx'),
  EmailContact(id: 13, name: 'Sin correo'),
  EmailContact(id: 14, name: 'Correo roto', email: 'roto'),
];

Finder key(String k) => find.byKey(Key(k));

void main() {
  ({List<int> ids, List<String> typed})? sent;
  var sends = 0;
  Object? closedWith;
  var closed = false;
  Future<String> Function(List<int>, List<String>)? sendOverride;

  setUp(() {
    sent = null;
    sends = 0;
    closedWith = null;
    closed = false;
    sendOverride = null;
  });

  Future<void> open(
    WidgetTester tester, {
    List<EmailContact> contacts = _contacts,
    bool contactsAvailable = true,
    String? notice,
  }) async {
    // Tall enough that ten chips never push a control out of reach.
    tester.view.physicalSize = const Size(1400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authProvider.overrideWith(_FixedAuthNotifier.new),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authProvider.future);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('es', 'MX'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => FilledButton(
                key: const Key('open'),
                onPressed: () async {
                  closedWith = await showEmailRecipientsDialog<String>(
                    context,
                    title: 'Enviar estado de cuenta',
                    scope: 'statement',
                    partyId: 7,
                    contacts: contacts,
                    contactsAvailable: contactsAvailable,
                    noContactsText:
                        'Este cliente no tiene contactos con correo.',
                    contactsUnavailableText:
                        'No tienes acceso a los contactos del cliente; escribe el correo.',
                    notice: notice,
                    send: (ids, typed) {
                      sends++;
                      sent = (ids: ids, typed: typed);
                      return sendOverride?.call(ids, typed) ??
                          Future.value('enviado');
                    },
                  );
                  closed = true;
                },
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(key('open'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(key('email_recipient_input'), text);
    await tester.pump();
  }

  Future<void> add(WidgetTester tester, String text) async {
    await type(tester, text);
    await tester.tap(key('email_recipient_add'));
    await tester.pump();
  }

  FilledButton sendButton(WidgetTester tester) =>
      tester.widget<FilledButton>(key('email_send'));

  String count(WidgetTester tester) =>
      tester.widget<Text>(key('email_recipient_count')).data!;

  group('the contacts', () {
    testWidgets('lists those with an address the server would accept', (
      tester,
    ) async {
      await open(tester);

      expect(find.text('Mariana Rivera · mariana@example.mx'), findsOneWidget);
      expect(find.text('Cuentas por pagar · cxp@example.mx'), findsOneWidget);
      expect(find.textContaining('Sin correo'), findsNothing);
      expect(find.textContaining('Correo roto'), findsNothing);
    });

    testWidgets('start unticked: the user chooses', (tester) async {
      await open(tester);

      expect(count(tester), '0 de 10 destinatarios');
      expect(sendButton(tester).onPressed, isNull);
      expect(find.text('Elige al menos un destinatario.'), findsOneWidget);
    });

    testWidgets('ticking one counts it and enables Enviar', (tester) async {
      await open(tester);

      await tester.tap(key('email_recipient_mariana@example.mx'));
      await tester.pump();

      expect(count(tester), '1 de 10 destinatarios');
      expect(sendButton(tester).onPressed, isNotNull);
      expect(find.text('Elige al menos un destinatario.'), findsNothing);
    });

    testWidgets('a customer with none says so, and typing still works', (
      tester,
    ) async {
      await open(tester, contacts: const []);

      expect(
        find.text('Este cliente no tiene contactos con correo.'),
        findsOneWidget,
      );
      await add(tester, 'a@example.mx');
      expect(count(tester), '1 de 10 destinatarios');
    });

    testWidgets('a user who may not read them is told, and typing still '
        'works', (tester) async {
      await open(tester, contactsAvailable: false);

      expect(key('email_contacts_unavailable'), findsOneWidget);
      expect(key('email_no_contacts'), findsNothing);
      expect(find.textContaining('Mariana'), findsNothing);
      await add(tester, 'a@example.mx');
      expect(count(tester), '1 de 10 destinatarios');
    });
  });

  group('typed addresses', () {
    testWidgets('Agregar adds a selected chip and clears the field', (
      tester,
    ) async {
      await open(tester);

      await add(tester, ' contador@example.mx ');

      expect(find.text('contador@example.mx'), findsOneWidget);
      expect(count(tester), '1 de 10 destinatarios');
      expect(
        tester.widget<TextField>(key('email_recipient_input')).controller!.text,
        isEmpty,
      );
    });

    testWidgets('Enter adds it too', (tester) async {
      await open(tester);

      await type(tester, 'contador@example.mx');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(count(tester), '1 de 10 destinatarios');
    });

    testWidgets('an invalid address is refused with a reason, and no chip', (
      tester,
    ) async {
      await open(tester);

      await add(tester, 'contador@');

      expect(find.text('Correo no válido.'), findsOneWidget);
      expect(count(tester), '0 de 10 destinatarios');
    });

    testWidgets('typing again clears the reason', (tester) async {
      await open(tester);
      await add(tester, 'contador@');
      expect(key('email_input_error'), findsOneWidget);

      await type(tester, 'contador@e');

      expect(key('email_input_error'), findsNothing);
    });

    testWidgets('an address that is a contact\'s ticks that contact', (
      tester,
    ) async {
      await open(tester);

      await add(tester, 'MARIANA@example.mx');

      expect(count(tester), '1 de 10 destinatarios');
      expect(find.text('MARIANA@example.mx'), findsNothing);
    });

    testWidgets('a typed chip can be removed', (tester) async {
      await open(tester);
      await add(tester, 'contador@example.mx');

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();

      expect(find.text('contador@example.mx'), findsNothing);
      expect(count(tester), '0 de 10 destinatarios');
    });
  });

  group('the limit of ten', () {
    testWidgets('an eleventh typed address is refused with the reason', (
      tester,
    ) async {
      await open(tester, contacts: const []);
      for (var i = 0; i < 10; i++) {
        await add(tester, 'r$i@example.mx');
      }
      expect(count(tester), '10 de 10 destinatarios');

      await add(tester, 'extra@example.mx');

      expect(find.text('Máximo 10 destinatarios.'), findsOneWidget);
      expect(count(tester), '10 de 10 destinatarios');
    });

    testWidgets('an eleventh contact tick is refused with the reason', (
      tester,
    ) async {
      await open(tester);
      for (var i = 0; i < 9; i++) {
        await add(tester, 'r$i@example.mx');
      }
      await tester.tap(key('email_recipient_mariana@example.mx'));
      await tester.pump();
      expect(count(tester), '10 de 10 destinatarios');

      await tester.tap(key('email_recipient_cxp@example.mx'));
      await tester.pump();

      expect(find.text('Máximo 10 destinatarios.'), findsOneWidget);
      expect(count(tester), '10 de 10 destinatarios');
    });
  });

  group('sending', () {
    testWidgets('hands over contacts by id and typed addresses apart, then '
        'closes with the result', (tester) async {
      await open(tester);
      await tester.tap(key('email_recipient_mariana@example.mx'));
      await tester.pump();
      await add(tester, 'contador@example.mx');

      await tester.tap(key('email_send'));
      await tester.pumpAndSettle();

      expect(sent?.ids, [11]);
      expect(sent?.typed, ['contador@example.mx']);
      expect(closed, isTrue);
      expect(closedWith, 'enviado');
      expect(key('email_recipients_dialog'), findsNothing);
    });

    testWidgets('an address typed but not added goes too, and Enviar is '
        'enabled for it', (tester) async {
      await open(tester);

      await type(tester, 'contador@example.mx');
      expect(sendButton(tester).onPressed, isNotNull);
      await tester.tap(key('email_send'));
      await tester.pumpAndSettle();

      expect(sent?.typed, ['contador@example.mx']);
      expect(closedWith, 'enviado');
    });

    testWidgets('a half-typed invalid address blocks the send with a '
        'reason', (tester) async {
      await open(tester);
      await tester.tap(key('email_recipient_mariana@example.mx'));
      await tester.pump();

      await type(tester, 'roto@');
      await tester.tap(key('email_send'));
      await tester.pump();

      expect(find.text('Correo no válido.'), findsOneWidget);
      expect(sends, 0);
      expect(closed, isFalse);
    });

    testWidgets('a second tap while it is sending sends nothing more', (
      tester,
    ) async {
      final gate = Completer<String>();
      sendOverride = (_, _) => gate.future;
      await open(tester);
      await tester.tap(key('email_recipient_mariana@example.mx'));
      await tester.pump();

      await tester.tap(key('email_send'));
      await tester.pump();
      expect(sendButton(tester).onPressed, isNull);
      await tester.tap(key('email_send'), warnIfMissed: false);
      await tester.pump();
      expect(sends, 1);
      expect(key('email_recipients_dialog'), findsOneWidget);

      gate.complete('enviado');
      await tester.pumpAndSettle();
      expect(sends, 1);
      expect(closedWith, 'enviado');
    });

    testWidgets('a refusal reads in Spanish, keeps the dialog and the '
        'selection, and a retry works', (tester) async {
      var attempt = 0;
      sendOverride = (_, _) async {
        attempt++;
        if (attempt == 1) {
          throw AppError.server(
            problem: ApiProblem(
              codeName: 'email.not_configured',
              code: api.ErrorCode.emailPeriodNotConfigured,
              params: const {},
            ),
          );
        }
        return 'enviado';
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
      expect(closed, isFalse);
      expect(count(tester), '1 de 10 destinatarios');

      await tester.tap(key('email_send'));
      await tester.pumpAndSettle();

      expect(sends, 2);
      expect(closedWith, 'enviado');
    });

    testWidgets('a mail server refusal reads in Spanish too', (tester) async {
      sendOverride = (_, _) async => throw AppError.server(
        problem: ApiProblem(
          codeName: 'email.send_failed',
          code: api.ErrorCode.emailPeriodSendFailed,
          params: const {},
        ),
      );
      await open(tester);
      await tester.tap(key('email_recipient_mariana@example.mx'));
      await tester.pump();

      await tester.tap(key('email_send'));
      await tester.pumpAndSettle();

      expect(
        find.text('No se pudo enviar el correo. Inténtalo de nuevo más tarde.'),
        findsOneWidget,
      );
      expect(closed, isFalse);
    });

    testWidgets('Cancelar closes it with nothing sent', (tester) async {
      await open(tester);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(closed, isTrue);
      expect(closedWith, isNull);
      expect(sends, 0);
    });
  });

  testWidgets('the notice, when given, shows under the count', (tester) async {
    await open(tester, notice: 'Incluye todas las sucursales.');

    expect(key('email_notice'), findsOneWidget);
    expect(find.text('Incluye todas las sucursales.'), findsOneWidget);
  });

  testWidgets('without a notice there is no banner', (tester) async {
    await open(tester);

    expect(key('email_notice'), findsNothing);
  });

  testWidgets('it stays readable at phone width', (tester) async {
    await open(tester);
    tester.view.physicalSize = const Size(360, 800);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(key('email_send'), findsOneWidget);
  });
}
