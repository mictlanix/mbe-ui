import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/email/recipients.dart';

void main() {
  group('isPlausibleEmail', () {
    test('accepts something@something.something', () {
      expect(isPlausibleEmail('ana@example.mx'), isTrue);
      expect(isPlausibleEmail('  ana.perez+cxc@mail.example.mx  '), isTrue);
    });

    test('refuses what mbe-api would refuse', () {
      for (final bad in [
        '',
        'ana',
        'ana@',
        '@example.mx',
        'ana@example',
        'ana@@example.mx',
        'ana @example.mx',
        'ana@exam ple.mx',
      ]) {
        expect(isPlausibleEmail(bad), isFalse, reason: bad);
      }
    });

    test('refuses an address longer than 254 characters', () {
      final long = '${'a' * 245}@example.mx';
      expect(long.length, greaterThan(254));
      expect(isPlausibleEmail(long), isFalse);
      expect(isPlausibleEmail('${'a' * 240}@example.mx'), isTrue);
    });
  });

  group('RecipientChip', () {
    test('its key ignores letter case, so two spellings are one chip', () {
      const a = RecipientChip(
        address: 'Ana@Example.mx',
        owner: null,
        origin: RecipientOrigin.typed,
      );
      const b = RecipientChip(
        address: 'ana@example.mx',
        owner: null,
        origin: RecipientOrigin.typed,
      );
      expect(a.key, b.key);
    });

    test('the label is "owner · address", or the address alone', () {
      const contact = RecipientChip(
        address: 'ana@example.mx',
        owner: 'Ana',
        origin: RecipientOrigin.contact,
        contactId: 3,
      );
      const typed = RecipientChip(
        address: 'ana@example.mx',
        owner: null,
        origin: RecipientOrigin.typed,
      );
      expect(contact.label, 'Ana · ana@example.mx');
      expect(typed.label, 'ana@example.mx');
    });
  });

  test('one email takes at most ten recipients', () {
    expect(emailMaxRecipients, 10);
  });
}
