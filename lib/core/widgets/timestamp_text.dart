import 'package:flutter/material.dart';

import 'package:mbe_ui/core/design/design.dart';

/// A formatted date or date-time set in the mono `timestamp` role (spec 077
/// FR-019, #453): the date that is a whole value on its own, a field's value
/// or a fact's.
///
/// It styles text; it does not format it. Pass the string the formatters
/// built (`fmt.display.date(...)`). A date inside a sentence or sharing a line
/// with other text stays in that text's font, so no line switches font
/// midway.
class TimestampText extends StatelessWidget {
  const TimestampText(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : _inherit = false;

  /// For a value whose size, weight and color come from its surroundings
  /// (a `CompactField` value, a fact): only the font family changes to mono,
  /// so the date keeps the size of the values beside it.
  const TimestampText.inherit(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : _inherit = true;

  final String text;

  final bool _inherit;

  /// Overrides the inherited text color (e.g. a muted date).
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final roles = Theme.of(context).typeRoles;
    final style = _inherit
        ? DefaultTextStyle.of(
            context,
          ).style.copyWith(fontFamily: roles.timestamp.fontFamily)
        : roles.timestamp;
    return Text(
      text,
      style: color == null ? style : style.copyWith(color: color),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
