import 'package:flutter/material.dart';

import 'package:mbe_ui/core/widgets/record_id_text.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A document's folio in a list's Folio column (#337), the same on every
/// document that starts as a draft:
///
/// - its [serial], once it has one;
/// - while a draft, the draft marker (`edit_note`, "Borrador" on hover and to
///   screen readers) and its internal number, `#id`;
/// - cancelled before it ever got a folio, just `#id` (#334).
///
/// The marker replaces the word "Borrador", which wrapped the cell onto a
/// second line the row cut off; the Estado chip already names the status.
/// Detail titles keep "· Borrador #id".
class DocumentFolio extends StatelessWidget {
  const DocumentFolio({
    super.key,
    required this.id,
    required this.serial,
    required this.isDraft,
    this.textKey,
  });

  /// The document's internal number, shown while it has no [serial].
  final int id;

  final int? serial;

  final bool isDraft;

  /// The key of the folio's text, for tests and finders that read it.
  final Key? textKey;

  /// The Folio column's width at the normal text size: the marker and a
  /// seven-character number, plus the cell's padding. A folio is an
  /// identifier and is never cut (constitution §VI); the table scales this
  /// with the text size.
  static const columnWidth = 120.0;

  @override
  Widget build(BuildContext context) {
    final serial = this.serial;
    if (serial != null) {
      return RecordIdText('$serial', key: textKey, textAlign: TextAlign.end);
    }
    final number = RecordIdText('#$id', key: textKey, textAlign: TextAlign.end);
    if (!isDraft) return number;

    final draft = AppLocalizations.of(context)!.documentDraftMarker;
    return Tooltip(
      message: draft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Icon(
            Icons.edit_note,
            size: 18,
            semanticLabel: draft,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Flexible(child: number),
        ],
      ),
    );
  }
}
