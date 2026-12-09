import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/email/recipients.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/catalog/domain/entities/contact.dart';
import 'package:mbe_ui/features/catalog/domain/entities/taxpayer_recipient.dart';
import 'package:mbe_ui/features/sales/data/sales_quote_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/quote_email.dart';

part 'quote_email_controller.freezed.dart';
part 'quote_email_controller.g.dart';

/// Why the last send failed (spec 053 FR-013), localized in the UI layer.
enum QuoteEmailFailure {
  /// 409 — the quote is no longer confirmed.
  notSendable,

  /// 422 — mbe-api refused the recipient list.
  invalidRecipients,

  /// 502 — the mail server refused the message.
  mailRefused,

  /// 503 — mail is not configured.
  mailUnavailable,

  /// Anything else, including no response at all.
  other,
}

/// The cause behind [error], from the status mbe-api answered with.
QuoteEmailFailure quoteEmailFailureOf(AppError error) => switch (error) {
  ServerError(statusCode: 409) => QuoteEmailFailure.notSendable,
  ServerError(statusCode: 502) => QuoteEmailFailure.mailRefused,
  ServerError(statusCode: 503) => QuoteEmailFailure.mailUnavailable,
  ValidationError() => QuoteEmailFailure.invalidRecipients,
  _ => QuoteEmailFailure.other,
};

/// The email dialog's state (spec 053 data-model.md). Scoped to one dialog
/// instance — auto-disposed when it closes, so each opening starts with
/// nothing selected (FR-009).
@freezed
abstract class QuoteEmailState with _$QuoteEmailState {
  const QuoteEmailState._();

  const factory QuoteEmailState({
    /// Contacts, then fiscal recipients, then typed addresses (FR-008).
    @Default(<RecipientChip>[]) List<RecipientChip> chips,

    /// The [RecipientChip.key]s the quote will go to — exactly the recipients.
    @Default(<String>{}) Set<String> selected,
    @Default(false) bool sending,
    QuoteEmailFailure? failure,

    /// The error behind [failure], for the shared `ErrorBanner`.
    AppError? failureError,

    /// Latches on a 409, so closing the dialog tells the screen to refresh
    /// (FR-014).
    @Default(false) bool sawNotSendable,
  }) = _QuoteEmailState;

  bool get atLimit => selected.length >= emailMaxRecipients;

  bool get canSend =>
      !sending && selected.isNotEmpty && selected.length <= emailMaxRecipients;

  /// The addresses to send to, in chip order.
  List<String> get recipients => [
    for (final chip in chips)
      if (selected.contains(chip.key)) chip.address,
  ];
}

@riverpod
class QuoteEmailController extends _$QuoteEmailController {
  @override
  QuoteEmailState build(int quoteId) => const QuoteEmailState();

  /// Adds a chip for each contact and fiscal-recipient address not already
  /// shown. Safe to call again — after a reload or a retry — because it never
  /// removes a chip or changes the selection. An address held by both a
  /// contact and a fiscal recipient shows once, under the contact's name.
  ///
  /// An address mbe-api would refuse is not offered: selecting it could only
  /// fail the whole send.
  void seed({
    required List<Contact> contacts,
    required List<TaxpayerRecipient> taxpayers,
  }) {
    final known = {for (final chip in state.chips) chip.key};
    final added = <RecipientChip>[];

    void offer(String? raw, String owner, RecipientOrigin origin) {
      final address = raw?.trim() ?? '';
      if (!isPlausibleEmail(address)) return;
      if (!known.add(address.toLowerCase())) return;
      added.add(RecipientChip(address: address, owner: owner, origin: origin));
    }

    for (final contact in contacts) {
      offer(contact.email, contact.name, RecipientOrigin.contact);
    }
    for (final taxpayer in taxpayers) {
      offer(taxpayer.email, taxpayer.name, RecipientOrigin.fiscalRecipient);
    }
    if (added.isEmpty) return;

    List<RecipientChip> group(RecipientOrigin origin) => [
      ...state.chips.where((c) => c.origin == origin),
      ...added.where((c) => c.origin == origin),
    ];
    state = state.copyWith(
      chips: [
        ...group(RecipientOrigin.contact),
        ...group(RecipientOrigin.fiscalRecipient),
        ...group(RecipientOrigin.typed),
      ],
    );
  }

  /// Selects or deselects the chip with [key]; an eleventh selection is
  /// refused.
  RecipientToggleResult toggle(String key) {
    final r = toggleRecipient(
      chips: state.chips,
      selected: state.selected,
      sending: state.sending,
      key: key,
    );
    if (r.result == RecipientToggleResult.toggled) {
      state = state.copyWith(selected: r.selected);
    }
    return r.result;
  }

  /// Adds [text] as a new chip, already selected — or, when it matches a chip
  /// already shown (any letter case), selects that one instead (FR-009a).
  /// A typed chip stays when it is deselected again.
  AddTypedResult addTyped(String text) {
    final r = addTypedRecipient(
      chips: state.chips,
      selected: state.selected,
      sending: state.sending,
      text: text,
    );
    if (r.result == AddTypedResult.added ||
        r.result == AddTypedResult.selectedExisting) {
      state = state.copyWith(chips: r.chips, selected: r.selected);
    }
    return r.result;
  }

  /// Sends the quote to the selected chips. Returns the server's receipt, or
  /// `null` when nothing was sent — [QuoteEmailState.failure] says why. The
  /// selection is kept on failure so the user can retry.
  Future<QuoteEmailReceipt?> send() async {
    if (!state.canSend) return null;
    state = state.copyWith(sending: true, failure: null, failureError: null);
    try {
      final receipt = await ref
          .read(salesQuoteRepositoryProvider)
          .email(quoteId: quoteId, recipients: state.recipients);
      return receipt;
    } on AppError catch (e) {
      if (!ref.mounted) return null;
      final failure = quoteEmailFailureOf(e);
      state = state.copyWith(
        failure: failure,
        failureError: e,
        sawNotSendable:
            state.sawNotSendable || failure == QuoteEmailFailure.notSendable,
      );
      return null;
    } finally {
      if (ref.mounted) state = state.copyWith(sending: false);
    }
  }

  void clearFailure() =>
      state = state.copyWith(failure: null, failureError: null);
}
