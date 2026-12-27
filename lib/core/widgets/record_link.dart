import 'package:flutter/material.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/widgets/record_id_text.dart';

/// A record's number or folio that opens the record, in a table cell or a
/// line of text (#461): one look everywhere, so the copies stop drifting.
///
/// The hover/ink highlight hugs [label] with the same small gap on both
/// sides, and the label's leading edge stays where plain text would sit, so
/// it lines up with its column header. The caller keeps its own access rule:
/// where the user cannot open the record it shows plain text, not this.
class RecordLink extends StatelessWidget {
  const RecordLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.mono = false,
    this.color,
    this.labelKey,
    this.ellipsize = false,
  });

  final String label;
  final VoidCallback onPressed;

  /// Sets [label] in the mono `recordId` font ([RecordIdText.inherit]), size
  /// and link color unchanged.
  final bool mono;

  /// Overrides the link color (e.g. a reversed row's muted number).
  final Color? color;

  /// A key for the label's [Text], for screens whose tests find it.
  final Key? labelKey;

  /// Cuts a [label] that doesn't fit with "…", for a name (#566); the caller
  /// shows it whole in a tooltip. A number or folio is never cut.
  final bool ellipsize;

  @override
  Widget build(BuildContext context) {
    final gap = Theme.of(context).spacing.xxs;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final overflow = ellipsize ? TextOverflow.ellipsis : TextOverflow.visible;
    final text = mono
        ? RecordIdText.inherit(
            label,
            key: labelKey,
            color: color,
            maxLines: 1,
            overflow: overflow,
          )
        : Text(
            label,
            key: labelKey,
            style: color == null ? null : TextStyle(color: color),
            softWrap: false,
            overflow: overflow,
          );
    // The padding gives the highlight its even gap; the shift by that gap
    // puts the label back on the leading edge.
    return Transform.translate(
      offset: Offset(rtl ? gap : -gap, 0),
      child: TextButton(
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(horizontal: gap, vertical: gap / 2),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          // Density would change the padding and with it the shift.
          visualDensity: VisualDensity.standard,
        ),
        onPressed: onPressed,
        child: text,
      ),
    );
  }
}
