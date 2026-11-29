import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/email/recipients.dart';
import 'package:mbe_ui/core/errors/app_error.dart';

part 'email_recipients_controller.freezed.dart';
part 'email_recipients_controller.g.dart';

/// The recipients dialog's state. Scoped to one dialog instance: auto-disposed
/// when it closes, so each opening starts empty.
@freezed
abstract class EmailRecipientsState with _$EmailRecipientsState {
  const EmailRecipientsState._();

  const factory EmailRecipientsState({
    /// The party's contacts first, then the typed addresses.
    @Default(<RecipientChip>[]) List<RecipientChip> chips,

    /// The [RecipientChip.key]s the email will go to.
    @Default(<String>{}) Set<String> selected,
    @Default(false) bool sending,

    /// The server's refusal of the last send, for the banner.
    AppError? failure,
  }) = _EmailRecipientsState;

  bool get atLimit => selected.length >= emailMaxRecipients;

  bool get canSend =>
      !sending && selected.isNotEmpty && selected.length <= emailMaxRecipients;

  List<RecipientChip> get _picked => [
    for (final chip in chips)
      if (selected.contains(chip.key)) chip,
  ];

  /// The contacts to send to, by id, in chip order.
  List<int> get contactIds => [
    for (final chip in _picked)
      if (chip.contactId != null) chip.contactId!,
  ];

  /// The typed addresses to send to, in chip order.
  List<String> get typedAddresses => [
    for (final chip in _picked)
      if (chip.origin == RecipientOrigin.typed) chip.address,
  ];
}

/// Why a toggle did or did not happen.
enum RecipientToggleResult {
  toggled,

  /// Selecting would be an eleventh recipient.
  limitReached,

  /// A send is in flight, or the chip does not exist.
  ignored,
}

/// What [EmailRecipientsController.addTyped] did.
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

/// Chooses who an email goes to and sends it (spec 083 FR-015, research R15):
/// a party's contacts to tick, plus typed addresses. Keyed by [scope] (what is
/// being sent, e.g. `statement`) and [partyId], so two dialogs never share a
/// selection.
///
/// It does not know what is sent: [send] takes the call. That keeps this
/// reusable for the supplier statement (#80).
@riverpod
class EmailRecipientsController extends _$EmailRecipientsController {
  @override
  EmailRecipientsState build(String scope, int partyId) =>
      const EmailRecipientsState();

  /// Adds a chip for each contact with a plausible address not already shown,
  /// before any typed one. Safe to call again: it never removes a chip or
  /// changes the selection. An address mbe-api would refuse is not offered:
  /// selecting it could only fail the whole send.
  void seed(List<EmailContact> contacts) {
    final known = {for (final chip in state.chips) chip.key};
    final added = <RecipientChip>[];
    for (final contact in contacts) {
      final address = contact.email?.trim() ?? '';
      if (!isPlausibleEmail(address)) continue;
      if (!known.add(address.toLowerCase())) continue;
      added.add(
        RecipientChip(
          address: address,
          owner: contact.name,
          origin: RecipientOrigin.contact,
          contactId: contact.id,
        ),
      );
    }
    if (added.isEmpty) return;
    state = state.copyWith(
      chips: [
        ...state.chips.where((c) => c.origin == RecipientOrigin.contact),
        ...added,
        ...state.chips.where((c) => c.origin == RecipientOrigin.typed),
      ],
    );
  }

  /// Selects or deselects the chip with [key]; an eleventh selection is
  /// refused.
  RecipientToggleResult toggle(String key) {
    if (state.sending || !state.chips.any((c) => c.key == key)) {
      return RecipientToggleResult.ignored;
    }
    if (state.selected.contains(key)) {
      state = state.copyWith(selected: {...state.selected}..remove(key));
      return RecipientToggleResult.toggled;
    }
    if (state.atLimit) return RecipientToggleResult.limitReached;
    state = state.copyWith(selected: {...state.selected, key});
    return RecipientToggleResult.toggled;
  }

  /// Adds [text] as a new chip, already selected, or, when it matches a chip
  /// already shown (any letter case), selects that one instead. A typed chip
  /// stays when it is deselected again.
  AddTypedResult addTyped(String text) {
    if (state.sending) return AddTypedResult.ignored;
    final address = text.trim();
    if (!isPlausibleEmail(address)) return AddTypedResult.invalid;
    final key = address.toLowerCase();
    if (!state.selected.contains(key) && state.atLimit) {
      return AddTypedResult.limitReached;
    }
    if (state.chips.any((c) => c.key == key)) {
      state = state.copyWith(selected: {...state.selected, key});
      return AddTypedResult.selectedExisting;
    }
    state = state.copyWith(
      chips: [
        ...state.chips,
        RecipientChip(
          address: address,
          owner: null,
          origin: RecipientOrigin.typed,
        ),
      ],
      selected: {...state.selected, key},
    );
    return AddTypedResult.added;
  }

  /// Takes a typed chip away. A contact's chip cannot be removed, only
  /// unticked.
  void remove(String key) {
    if (state.sending) return;
    final chip = state.chips.where((c) => c.key == key).firstOrNull;
    if (chip == null || chip.origin != RecipientOrigin.typed) return;
    state = state.copyWith(
      chips: [...state.chips]..remove(chip),
      selected: {...state.selected}..remove(key),
    );
  }

  /// Runs [call] with the picked contact ids and typed addresses, and returns
  /// its result, or null when nothing was sent: [EmailRecipientsState.failure]
  /// says why. The selection is kept on failure so the user can retry. Does
  /// nothing while a send is in flight, so a double tap sends once.
  Future<T?> send<T>(
    Future<T> Function(List<int> contactIds, List<String> typedAddresses) call,
  ) async {
    if (!state.canSend) return null;
    final contactIds = state.contactIds;
    final typed = state.typedAddresses;
    state = state.copyWith(sending: true, failure: null);
    try {
      return await call(contactIds, typed);
    } on AppError catch (e) {
      if (!ref.mounted) return null;
      state = state.copyWith(failure: e);
      return null;
    } finally {
      if (ref.mounted) state = state.copyWith(sending: false);
    }
  }

  void clearFailure() => state = state.copyWith(failure: null);
}
