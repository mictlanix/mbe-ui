import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/email/email_recipients_dialog.dart';
import 'package:mbe_ui/core/email/recipients.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/features/accounts/data/payables_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// What the recipients dialog scopes its state by (see `showEmailRecipientsDialog`).
const _scope = 'payable-statement';

/// The supplier's contacts that the recipients dialog offers, or null when the
/// user may not read them (spec 084 FR-016, research R12).
///
/// Contacts live on the supplier record, so they need Read on Suppliers (3).
/// Without it, or when the record can't be read, the dialog says so and typed
/// addresses still work. A failure is not shown as "no contacts": that would
/// say something untrue.
Future<List<EmailContact>?> _contactsOf(WidgetRef ref, int supplierId) async {
  final canRead = ref
      .read(accessControlProvider)
      .can(SystemObject.suppliers, AccessRight.read);
  if (!canRead) return null;
  try {
    final supplier = await ref
        .read(supplierRepositoryProvider)
        .get(supplierId: supplierId);
    return [
      for (final c in supplier.contacts)
        EmailContact(id: c.contactId, name: c.name, email: c.email),
    ];
  } on AppError {
    return null;
  }
}

/// "Enviar por correo": opens the recipients dialog for [supplierId]'s
/// statement and, once it was sent, says to whom and when (FR-016, US4 #4).
///
/// Payables are company-wide and so is the statement, so there is no scope
/// note. A refusal (no mailer, mail server refused, a contact that changed)
/// shows in the dialog, which stays open for a retry.
Future<void> sendPayableStatementByEmail(
  BuildContext context,
  WidgetRef ref, {
  required int supplierId,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final fmt = ref.read(formattersProvider);

  final contacts = await _contactsOf(ref, supplierId);
  if (!context.mounted) return;

  final receipt = await showEmailRecipientsDialog<StatementEmailReceipt>(
    context,
    title: l10n.statementEmailTitle,
    scope: _scope,
    partyId: supplierId,
    contacts: contacts ?? const [],
    contactsAvailable: contacts != null,
    noContactsText: l10n.payableStatementEmailNoContacts,
    contactsUnavailableText: l10n.payableStatementEmailContactsUnavailable,
    send: (contactIds, typed) => ref
        .read(payablesRepositoryProvider)
        .emailStatement(
          supplierId: supplierId,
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
