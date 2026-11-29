import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/email/email_recipients_controller.dart';
import 'package:mbe_ui/core/email/recipients.dart';
import 'package:mbe_ui/core/errors/app_error.dart';

const _contacts = [
  EmailContact(id: 11, name: 'Mariana Rivera', email: 'mariana@example.mx'),
  EmailContact(id: 12, name: 'Cuentas por pagar', email: 'cxp@example.mx'),
  EmailContact(id: 13, name: 'Sin correo', email: null),
  EmailContact(id: 14, name: 'Correo roto', email: 'no-es-un-correo'),
  EmailContact(id: 15, name: 'En blanco', email: '   '),
];

void main() {
  late ProviderContainer container;
  late EmailRecipientsController controller;

  EmailRecipientsState state() =>
      container.read(emailRecipientsControllerProvider('statement', 7));

  setUp(() {
    container = ProviderContainer(retry: (_, _) => null);
    addTearDown(container.dispose);
    container.listen(
      emailRecipientsControllerProvider('statement', 7),
      (_, _) {},
    );
    controller = container.read(
      emailRecipientsControllerProvider('statement', 7).notifier,
    );
  });

  group('seed', () {
    test('offers only contacts with an address the server would accept', () {
      controller.seed(_contacts);

      expect(state().chips.map((c) => c.address), [
        'mariana@example.mx',
        'cxp@example.mx',
      ]);
      expect(
        state().chips.every((c) => c.origin == RecipientOrigin.contact),
        isTrue,
      );
      expect(state().chips.map((c) => c.contactId), [11, 12]);
    });

    test('selects nothing: the user chooses', () {
      controller.seed(_contacts);

      expect(state().selected, isEmpty);
      expect(state().canSend, isFalse);
    });

    test('is safe to repeat and never removes or reselects', () {
      controller.seed(_contacts);
      controller.toggle('cxp@example.mx');
      controller.seed(_contacts);

      expect(state().chips, hasLength(2));
      expect(state().selected, {'cxp@example.mx'});
    });

    test('two contacts with one address show once', () {
      controller.seed(const [
        EmailContact(id: 1, name: 'A', email: 'dup@example.mx'),
        EmailContact(id: 2, name: 'B', email: 'DUP@example.mx'),
      ]);

      expect(state().chips, hasLength(1));
      expect(state().chips.single.contactId, 1);
    });

    test('contacts always come before typed addresses', () {
      controller.addTyped('typed@example.mx');
      controller.seed(_contacts);

      expect(state().chips.map((c) => c.origin), [
        RecipientOrigin.contact,
        RecipientOrigin.contact,
        RecipientOrigin.typed,
      ]);
    });
  });

  group('toggle', () {
    test('selects and deselects', () {
      controller.seed(_contacts);

      expect(
        controller.toggle('cxp@example.mx'),
        RecipientToggleResult.toggled,
      );
      expect(state().selected, {'cxp@example.mx'});
      expect(
        controller.toggle('cxp@example.mx'),
        RecipientToggleResult.toggled,
      );
      expect(state().selected, isEmpty);
    });

    test('ignores a chip that is not there', () {
      expect(
        controller.toggle('ghost@example.mx'),
        RecipientToggleResult.ignored,
      );
    });

    test('refuses an eleventh recipient', () {
      for (var i = 0; i < emailMaxRecipients + 1; i++) {
        controller.addTyped('r$i@example.mx');
      }
      // The eleventh typed address could not be selected, so it was refused.
      expect(state().selected, hasLength(emailMaxRecipients));
      expect(state().atLimit, isTrue);

      controller.addTyped('r10@example.mx');
      expect(state().selected, hasLength(emailMaxRecipients));
    });

    test('a deselect at the limit frees a place', () {
      for (var i = 0; i < emailMaxRecipients; i++) {
        controller.addTyped('r$i@example.mx');
      }
      expect(
        controller.addTyped('extra@example.mx'),
        AddTypedResult.limitReached,
      );

      controller.toggle('r0@example.mx');
      expect(controller.addTyped('extra@example.mx'), AddTypedResult.added);
      expect(state().selected, hasLength(emailMaxRecipients));
    });
  });

  group('addTyped', () {
    test('adds a selected typed chip', () {
      expect(controller.addTyped(' ana@example.mx '), AddTypedResult.added);

      expect(state().chips.single.origin, RecipientOrigin.typed);
      expect(state().chips.single.address, 'ana@example.mx');
      expect(state().selected, {'ana@example.mx'});
    });

    test('refuses an address the server would refuse', () {
      expect(controller.addTyped('ana@'), AddTypedResult.invalid);
      expect(controller.addTyped(''), AddTypedResult.invalid);
      expect(state().chips, isEmpty);
    });

    test('an address that matches a contact selects that contact, in any '
        'letter case', () {
      controller.seed(_contacts);

      expect(
        controller.addTyped('MARIANA@example.mx'),
        AddTypedResult.selectedExisting,
      );
      expect(state().chips, hasLength(2));
      expect(state().selected, {'mariana@example.mx'});
      expect(state().contactIds, [11]);
      expect(state().typedAddresses, isEmpty);
    });

    test('typing the same address twice is one chip', () {
      controller.addTyped('ana@example.mx');
      expect(
        controller.addTyped('Ana@Example.mx'),
        AddTypedResult.selectedExisting,
      );
      expect(state().chips, hasLength(1));
    });

    test('a typed chip stays when it is deselected', () {
      controller.addTyped('ana@example.mx');
      controller.toggle('ana@example.mx');

      expect(state().chips, hasLength(1));
      expect(state().selected, isEmpty);
    });
  });

  group('remove', () {
    test('takes a typed chip away, selected or not', () {
      controller.addTyped('ana@example.mx');
      controller.remove('ana@example.mx');

      expect(state().chips, isEmpty);
      expect(state().selected, isEmpty);
    });

    test('never removes a contact, which can only be unticked', () {
      controller.seed(_contacts);
      controller.remove('cxp@example.mx');

      expect(state().chips, hasLength(2));
    });
  });

  group('what is sent', () {
    test('contacts go by id and typed addresses by address, apart', () {
      controller.seed(_contacts);
      controller.toggle('mariana@example.mx');
      controller.addTyped('contador@example.mx');

      expect(state().contactIds, [11]);
      expect(state().typedAddresses, ['contador@example.mx']);
    });
  });

  group('send', () {
    test('nothing selected sends nothing', () async {
      var called = false;
      final result = await controller.send((_, _) async {
        called = true;
        return 1;
      });

      expect(result, isNull);
      expect(called, isFalse);
    });

    test('hands the call the picked ids and addresses and returns its '
        'result', () async {
      controller.seed(_contacts);
      controller.toggle('cxp@example.mx');
      controller.addTyped('contador@example.mx');

      List<int>? ids;
      List<String>? typed;
      final result = await controller.send((i, t) async {
        ids = i;
        typed = t;
        return 'ok';
      });

      expect(result, 'ok');
      expect(ids, [12]);
      expect(typed, ['contador@example.mx']);
      expect(state().sending, isFalse);
      expect(state().failure, isNull);
    });

    test('a refusal is kept for the banner, the selection survives, and a '
        'retry works', () async {
      controller.addTyped('a@example.mx');
      const refusal = AppError.server();

      final first = await controller.send<String>(
        (_, _) async => throw refusal,
      );
      expect(first, isNull);
      expect(state().failure, same(refusal));
      expect(state().selected, {'a@example.mx'});
      expect(state().sending, isFalse);

      final second = await controller.send((_, _) async => 'sent');
      expect(second, 'sent');
      expect(state().failure, isNull);
    });

    test('a second send while one is in flight sends nothing more', () async {
      controller.addTyped('a@example.mx');
      final gate = Completer<String>();
      var calls = 0;

      final first = controller.send((_, _) {
        calls++;
        return gate.future;
      });
      expect(state().sending, isTrue);
      final second = await controller.send((_, _) async {
        calls++;
        return 'again';
      });

      expect(second, isNull);
      gate.complete('done');
      expect(await first, 'done');
      expect(calls, 1);
    });

    test('nothing can change while it is sending', () async {
      controller.seed(_contacts);
      controller.toggle('cxp@example.mx');
      final gate = Completer<String>();
      final pending = controller.send((_, _) => gate.future);

      expect(
        controller.toggle('mariana@example.mx'),
        RecipientToggleResult.ignored,
      );
      expect(controller.addTyped('x@example.mx'), AddTypedResult.ignored);
      controller.remove('x@example.mx');
      expect(state().selected, {'cxp@example.mx'});

      gate.complete('done');
      await pending;
    });

    test('clearFailure drops the banner', () async {
      controller.addTyped('a@example.mx');
      await controller.send<String>(
        (_, _) async => throw const AppError.server(),
      );
      controller.clearFailure();

      expect(state().failure, isNull);
    });
  });

  test('two dialogs never share a selection', () {
    controller.addTyped('a@example.mx');
    container.listen(
      emailRecipientsControllerProvider('statement', 8),
      (_, _) {},
    );
    final other = container.read(
      emailRecipientsControllerProvider('statement', 8),
    );

    expect(other.chips, isEmpty);
    expect(other.selected, isEmpty);
  });
}
