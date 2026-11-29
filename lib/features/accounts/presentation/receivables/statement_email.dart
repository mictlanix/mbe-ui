import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/email/email_recipients_dialog.dart';
import 'package:mbe_ui/core/email/recipients.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/features/accounts/data/receivables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// What the recipients dialog scopes its state by (see `showEmailRecipientsDialog`).
const _scope = 'statement';

/// The customer's contacts that the recipients dialog offers, or null when the
/// user may not read them (spec 083 FR-015, research R15).
///
/// Contacts live on the customer record, so they need Read on Customers (2).
/// Without it, or when the record can't be read, the dialog says so and typed
/// addresses still work. A failure is not shown as "no contacts": that would
/// say something untrue.
Future<List<EmailContact>?> _contactsOf(WidgetRef ref, int customerId) async {
  final canRead = ref
      .read(accessControlProvider)
      .can(SystemObject.customers, AccessRight.read);
  if (!canRead) return null;
  try {
    final customer = await ref
        .read(customerRepositoryProvider)
        .get(customerId: customerId);
    return [
      for (final c in customer.contacts)
        EmailContact(id: c.contactId, name: c.name, email: c.email),
    ];
  } on AppError {
    return null;
  }
}

/// "Enviar por correo": opens the recipients dialog for [customerId]'s
/// statement and, once it was sent, says to whom and when (FR-015, US4 #5).
///
/// A scoped user is told the statement covers every facility, not only theirs
/// (FR-016). A refusal (no mailer, mail server refused, a contact that changed)
/// shows in the dialog, which stays open for a retry.
Future<void> sendStatementByEmail(
  BuildContext context,
  WidgetRef ref, {
  required int customerId,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final fmt = ref.read(formattersProvider);
  final scoped = ref.read(accountsScopeProvider) is! WideAccountsScope;

  final contacts = await _contactsOf(ref, customerId);
  if (!context.mounted) return;

  final receipt = await showEmailRecipientsDialog<StatementEmailReceipt>(
    context,
    title: l10n.statementEmailTitle,
    scope: _scope,
    partyId: customerId,
    contacts: contacts ?? const [],
    contactsAvailable: contacts != null,
    noContactsText: l10n.statementEmailNoContacts,
    contactsUnavailableText: l10n.statementEmailContactsUnavailable,
    notice: scoped ? l10n.receivablesScopeNoteScoped : null,
    send: (contactIds, typed) => ref
        .read(receivablesRepositoryProvider)
        .emailStatement(
          customerId: customerId,
          contactIds: contactIds,
          to: typed,
        ),
  );
  if (receipt == null) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        l10n.statementEmailSent(
          receipt.recipients.join(', '),
          fmt.display.dateTime(receipt.sentAt),
        ),
      ),
    ),
  );
}
