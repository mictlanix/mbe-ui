import 'package:freezed_annotation/freezed_annotation.dart';

part 'recipients.freezed.dart';

// The recipient chips and their rules, shared by every email dialog: the
// statement's (`email_recipients_dialog.dart`), the quote's and the purchase
// order's (mbe-ui#322). Each dialog keeps its own screen and wording.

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
/// Only the quote offers fiscal recipients (spec 053 FR-008).
enum RecipientOrigin { contact, fiscalRecipient, typed }

/// One selectable address in the dialog.
@freezed
abstract class RecipientChip with _$RecipientChip {
  const RecipientChip._();

  const factory RecipientChip({
    /// Trimmed, in the case it was entered or stored.
    required String address,

    /// The contact's or fiscal recipient's name; null for a typed address.
    required String? owner,
    required RecipientOrigin origin,

    /// The contact's id, for a dialog that sends contacts by id; null for a
    /// typed address and wherever the dialog sends addresses.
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

/// Why a toggle did or did not happen.
enum RecipientToggleResult {
  toggled,

  /// Selecting would be an eleventh recipient.
  limitReached,

  /// A send is in flight, or the chip does not exist.
  ignored,
}

/// What adding a typed address did.
enum AddTypedResult {
  /// A new chip, selected.
  added,

  /// The address was already a chip; it is selected now.
  selectedExisting,

  /// Not an address mbe-api would accept.
  invalid,

  /// Selecting would be an eleventh recipient.
  limitReached,

  /// A send is in flight.
  ignored,
}

/// Selects or deselects the chip with [key] among [chips]; an eleventh
/// selection is refused. [selected] is the new selection, the old one unless
/// the result is [RecipientToggleResult.toggled].
({RecipientToggleResult result, Set<String> selected}) toggleRecipient({
  required List<RecipientChip> chips,
  required Set<String> selected,
  required bool sending,
  required String key,
}) {
  if (sending || !chips.any((c) => c.key == key)) {
    return (result: RecipientToggleResult.ignored, selected: selected);
  }
  if (selected.contains(key)) {
    return (
      result: RecipientToggleResult.toggled,
      selected: {...selected}..remove(key),
    );
  }
  if (selected.length >= emailMaxRecipients) {
    return (result: RecipientToggleResult.limitReached, selected: selected);
  }
  return (result: RecipientToggleResult.toggled, selected: {...selected, key});
}

/// Adds [text] as a new typed chip, already selected, or, when it matches a
/// chip already shown (any letter case), selects that one instead. A typed
/// chip stays when it is deselected again. [chips] and [selected] are the new
/// ones, the old ones unless the result is [AddTypedResult.added] or
/// [AddTypedResult.selectedExisting].
({AddTypedResult result, List<RecipientChip> chips, Set<String> selected})
addTypedRecipient({
  required List<RecipientChip> chips,
  required Set<String> selected,
  required bool sending,
  required String text,
}) {
  ({AddTypedResult result, List<RecipientChip> chips, Set<String> selected})
  unchanged(AddTypedResult result) =>
      (result: result, chips: chips, selected: selected);

  if (sending) return unchanged(AddTypedResult.ignored);
  final address = text.trim();
  if (!isPlausibleEmail(address)) return unchanged(AddTypedResult.invalid);
  final key = address.toLowerCase();
  if (!selected.contains(key) && selected.length >= emailMaxRecipients) {
    return unchanged(AddTypedResult.limitReached);
  }
  if (chips.any((c) => c.key == key)) {
    return (
      result: AddTypedResult.selectedExisting,
      chips: chips,
      selected: {...selected, key},
    );
  }
  return (
    result: AddTypedResult.added,
    chips: [
      ...chips,
      RecipientChip(
        address: address,
        owner: null,
        origin: RecipientOrigin.typed,
      ),
    ],
    selected: {...selected, key},
  );
}
