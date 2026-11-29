import 'package:freezed_annotation/freezed_annotation.dart';

part 'recipients.freezed.dart';

// simplified: these types copy `RecipientChip`, `RecipientOrigin` and
// `isPlausibleEmail` from `features/sales/presentation/quotes/` and
// `features/sales`'s `quote_email.dart`, because `core/` cannot import a
// feature (constitution §I) and Clarification Q4 of spec 083 left the quote and
// purchase-order dialogs alone. mbe-ui#322 moves both onto this module and
// deletes the copies.

/// The most recipients one email takes, after duplicates (mbe-api's own limit).
const emailMaxRecipients = 10;

/// A contact's address the user can tick: the party's contact, by the id the
/// server wants back (`contacts`), with its name and address.
class EmailContact {
  const EmailContact({required this.id, required this.name, this.email});

  final int id;
  final String name;

  /// Null or blank when the contact has none: it is not offered.
  final String? email;
}

/// Where a recipient chip's address came from; also its order in the dialog.
enum RecipientOrigin { contact, typed }

/// One selectable address in the dialog.
@freezed
abstract class RecipientChip with _$RecipientChip {
  const RecipientChip._();

  const factory RecipientChip({
    /// Trimmed, in the case it was entered or stored.
    required String address,

    /// The contact's name; null for a typed address.
    required String? owner,
    required RecipientOrigin origin,

    /// The contact's id, which the server wants back; null for a typed address.
    int? contactId,
  }) = _RecipientChip;

  /// Identity and de-duplication: addresses differing only in letter case are
  /// one chip.
  String get key => address.toLowerCase();

  /// "owner · address", or the address alone when nobody owns it.
  String get label => owner == null ? address : '$owner · $address';
}

/// mbe-api's own pattern for a recipient: something, `@`, something, `.`,
/// something, no whitespace. Deliberately no stricter, so the client never
/// refuses an address the server would accept, or the reverse.
final _plausibleEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// The longest address mbe-api accepts.
const _maxEmailLength = 254;

/// Whether [value], once trimmed, is an address mbe-api would accept.
bool isPlausibleEmail(String value) {
  final address = value.trim();
  return address.length <= _maxEmailLength && _plausibleEmail.hasMatch(address);
}
