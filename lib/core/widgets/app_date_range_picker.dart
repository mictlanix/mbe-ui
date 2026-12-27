import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Flutter's `showDateRangePicker` with a header that fits a phone at every
/// text size (#483): both dates read in full and the save button is not cut.
/// Use it instead of `showDateRangePicker`.
Future<DateTimeRange?> showAppDateRangePicker({
  required BuildContext context,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTimeRange? initialDateRange,
}) => showDateRangePicker(
  context: context,
  firstDate: firstDate,
  lastDate: lastDate,
  initialDateRange: initialDateRange,
  builder: (context, child) => Theme(
    data: Theme.of(context).copyWith(datePickerTheme: _headerTheme(context)),
    child: child!,
  ),
);

/// What the header gives its two lines: 64 high, with a gap of 8 between them
/// and 16 below. Taller text squeezes the row of the save button above.
const _linesHeight = 64.0 - 8 - 16;

/// What the header keeps beside the dates: 72 before them, and the 48 wide
/// edit button with its 8 of padding on each side.
const _besideDates = 72.0 + 48 + 16;

DatePickerThemeData _headerTheme(BuildContext context) {
  final picker = DatePickerTheme.of(context);
  final defaults = DatePickerTheme.defaults(context);
  final scaler = MediaQuery.textScalerOf(context);
  // One line is exactly as tall as its font size.
  final help =
      (picker.rangePickerHeaderHelpStyle ??
              defaults.rangePickerHeaderHelpStyle!)
          .copyWith(height: 1);
  final headline =
      (picker.rangePickerHeaderHeadlineStyle ??
              defaults.rangePickerHeaderHeadlineStyle!)
          .copyWith(height: 1);

  final size = headline.fontSize!;
  final factor = [
    1.0,
    (MediaQuery.widthOf(context) - _besideDates) /
        _widestRange(context, headline, scaler),
    (_linesHeight - scaler.scale(help.fontSize!)) / scaler.scale(size),
  ].reduce(math.min);
  return picker.copyWith(
    rangePickerHeaderHelpStyle: help,
    rangePickerHeaderHeadlineStyle: headline.copyWith(fontSize: size * factor),
  );
}

/// The width of the longest range the header can show: two dates with their
/// years, in the widest month.
double _widestRange(BuildContext context, TextStyle style, TextScaler scaler) {
  final l10n = MaterialLocalizations.of(context);
  var widest = 0.0;
  for (var month = 1; month <= 12; month++) {
    final date = l10n.formatShortDate(DateTime(2028, month, 28));
    final painter = TextPainter(
      text: TextSpan(text: '$date – $date', style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    widest = math.max(widest, painter.width);
    painter.dispose();
  }
  return widest.ceilToDouble() + 1;
}
