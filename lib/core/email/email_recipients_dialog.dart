import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/email/email_recipients_controller.dart';
import 'package:mbe_ui/core/email/recipients.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/inline_error_text.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Opens the recipients dialog (spec 083 FR-015, research R15): the party's
/// [contacts] to tick, plus addresses the user types, 1 to
/// [emailMaxRecipients] in all. It returns what [send] returned once the email
/// went, or null when the user closed it first.
///
/// [send] gets the ticked contacts by id and the typed addresses apart, since
/// the server wants them as two lists. It is the caller's call: the dialog does
/// not know what is being sent, so the supplier statement (#80) can use it too.
///
/// A refusal from [send] shows in the dialog and keeps the selection for a
/// retry. [notice] is an optional line under the count; [contactsAvailable]
/// false means the user may not read the contacts at all, which the dialog says
/// with [contactsUnavailableText], and typed addresses still work.
Future<T?> showEmailRecipientsDialog<T>(
  BuildContext context, {
  required String title,
  required String scope,
  required int partyId,
  required List<EmailContact> contacts,
  required bool contactsAvailable,
  required String noContactsText,
  required String contactsUnavailableText,
  required Future<T> Function(List<int> contactIds, List<String> typedAddresses)
  send,
  String? notice,
}) => showResponsiveDialog<T>(
  context,
  builder: (_) => _RecipientsDialog<T>(
    title: title,
    scope: scope,
    partyId: partyId,
    contacts: contacts,
    contactsAvailable: contactsAvailable,
    noContactsText: noContactsText,
    contactsUnavailableText: contactsUnavailableText,
    notice: notice,
    send: send,
  ),
);

class _RecipientsDialog<T> extends ConsumerStatefulWidget {
  const _RecipientsDialog({
    required this.title,
    required this.scope,
    required this.partyId,
    required this.contacts,
    required this.contactsAvailable,
    required this.noContactsText,
    required this.contactsUnavailableText,
    required this.send,
    this.notice,
  });

  final String title;
  final String scope;
  final int partyId;
  final List<EmailContact> contacts;
  final bool contactsAvailable;
  final String noContactsText;
  final String contactsUnavailableText;
  final String? notice;
  final Future<T> Function(List<int> contactIds, List<String> typedAddresses)
  send;

  @override
  ConsumerState<_RecipientsDialog<T>> createState() =>
      _RecipientsDialogState<T>();
}

class _RecipientsDialogState<T> extends ConsumerState<_RecipientsDialog<T>> {
  final _input = TextEditingController();

  /// Why the last add or tick was refused, shown under the field.
  String? _inputError;

  EmailRecipientsController get _controller => ref.read(
    emailRecipientsControllerProvider(widget.scope, widget.partyId).notifier,
  );

  @override
  void initState() {
    super.initState();
    // Seeding changes provider state, which may not happen while the tree is
    // building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.seed(widget.contacts);
    });
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// Adds the typed address, or says why not. True when there is nothing left
  /// to fix (the field was empty or the address went in).
  bool _add() {
    final l10n = AppLocalizations.of(context)!;
    final text = _input.text.trim();
    if (text.isEmpty) return true;
    switch (_controller.addTyped(text)) {
      case AddTypedResult.added || AddTypedResult.selectedExisting:
        setState(() => _inputError = null);
        _input.clear();
        return true;
      case AddTypedResult.invalid:
        setState(() => _inputError = l10n.emailRecipientsInvalid);
        return false;
      case AddTypedResult.limitReached:
        setState(
          () => _inputError = l10n.emailRecipientsTooMany(emailMaxRecipients),
        );
        return false;
      case AddTypedResult.ignored:
        return false;
    }
  }

  void _toggle(String key) {
    final l10n = AppLocalizations.of(context)!;
    final result = _controller.toggle(key);
    setState(
      () => _inputError = result == RecipientToggleResult.limitReached
          ? l10n.emailRecipientsTooMany(emailMaxRecipients)
          : null,
    );
  }

  Future<void> _send() async {
    // An address typed but not yet added goes with the rest.
    if (!_add()) return;
    final navigator = Navigator.of(context);
    final result = await _controller.send(widget.send);
    if (!mounted || result == null) return;
    navigator.pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final state = ref.watch(
      emailRecipientsControllerProvider(widget.scope, widget.partyId),
    );
    final contactChips = [
      for (final c in state.chips)
        if (c.origin == RecipientOrigin.contact) c,
    ];
    final typedChips = [
      for (final c in state.chips)
        if (c.origin == RecipientOrigin.typed) c,
    ];
    // A valid address sitting in the field counts: Enviar adds it.
    final pending = isPlausibleEmail(_input.text);
    final canSend = state.canSend || (pending && !state.sending);

    Widget chip(RecipientChip c, {bool removable = false}) => FilterChip(
      key: Key('email_recipient_${c.key}'),
      label: Text(c.label, overflow: TextOverflow.ellipsis),
      selected: state.selected.contains(c.key),
      onSelected: state.sending ? null : (_) => _toggle(c.key),
      onDeleted: removable && !state.sending
          ? () => _controller.remove(c.key)
          : null,
    );

    return ResponsiveDialog(
      key: const Key('email_recipients_dialog'),
      title: widget.title,
      maxWidth: 560,
      dismissible: !state.sending,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          Text(l10n.emailRecipientsContacts, style: theme.textTheme.titleSmall),
          if (!widget.contactsAvailable)
            Text(
              widget.contactsUnavailableText,
              key: const Key('email_contacts_unavailable'),
            )
          else if (contactChips.isEmpty)
            Text(widget.noContactsText, key: const Key('email_no_contacts'))
          else
            Wrap(
              spacing: spacing.sm,
              runSpacing: spacing.sm,
              children: [for (final c in contactChips) chip(c)],
            ),
          Text(l10n.emailRecipientsTyped, style: theme.textTheme.titleSmall),
          if (typedChips.isNotEmpty)
            Wrap(
              spacing: spacing.sm,
              runSpacing: spacing.sm,
              children: [for (final c in typedChips) chip(c, removable: true)],
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.sm,
            children: [
              Expanded(
                child: TextField(
                  key: const Key('email_recipient_input'),
                  controller: _input,
                  enabled: !state.sending,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: l10n.emailRecipientsTypedHint,
                  ),
                  onChanged: (_) => setState(() => _inputError = null),
                  onSubmitted: (_) => _add(),
                ),
              ),
              TextButton(
                key: const Key('email_recipient_add'),
                onPressed: state.sending ? null : _add,
                child: Text(l10n.emailRecipientsAdd),
              ),
            ],
          ),
          if (_inputError != null)
            InlineErrorText(_inputError!, key: const Key('email_input_error')),
          Text(
            l10n.emailRecipientsCount(
              state.selected.length,
              emailMaxRecipients,
            ),
            key: const Key('email_recipient_count'),
            style: theme.textTheme.bodySmall,
          ),
          if (state.selected.isEmpty && !pending)
            Text(
              l10n.emailRecipientsNone,
              key: const Key('email_recipients_none'),
              style: theme.textTheme.bodySmall,
            ),
          if (widget.notice != null)
            InfoBanner(key: const Key('email_notice'), message: widget.notice!),
          if (state.failure != null)
            ErrorBanner(
              key: const Key('email_failure'),
              error: state.failure!,
              onDismiss: _controller.clearFailure,
            ),
        ],
      ),
      secondaryAction: ResponsiveDialogAction(
        label: l10n.cancelButton,
        onPressed: state.sending ? null : () => Navigator.of(context).pop(),
      ),
      primaryAction: ResponsiveDialogAction(
        key: const Key('email_send'),
        label: l10n.emailRecipientsSend,
        busy: state.sending,
        onPressed: canSend ? _send : null,
      ),
    );
  }
}
