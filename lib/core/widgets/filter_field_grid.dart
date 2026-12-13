import 'package:flutter/material.dart';

import 'package:mbe_ui/core/design/design.dart';

/// A filter panel's fields (#406): two columns when there is room — the
/// filter dialog on medium and wider screens — and stacked otherwise, as in
/// the phone's bottom sheet. Fields pair up in order, left to right; a
/// [WideFilterField], and a field left without a partner, take a row of
/// their own.
class FilterFieldGrid extends StatelessWidget {
  const FilterFieldGrid({super.key, required this.children});

  /// The narrowest width at which the fields go side by side: two columns
  /// of about 250 px each.
  static const double twoColumnMinWidth = 520;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).spacing;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < twoColumnMinWidth) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.fieldGapVertical,
            children: children,
          );
        }
        final rows = <Widget>[];
        Widget? pending;
        void flush() {
          if (pending == null) return;
          // No partner: the field has the row to itself, rather than
          // squeezing into half of it beside an empty cell.
          rows.add(pending!);
          pending = null;
        }

        for (final child in children) {
          if (child is WideFilterField) {
            flush();
            rows.add(child);
          } else if (pending == null) {
            pending = child;
          } else {
            rows.add(_pair(spacing, pending!, child));
            pending = null;
          }
        }
        flush();
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing.fieldGapVertical,
          children: rows,
        );
      },
    );
  }

  Widget _pair(Spacing spacing, Widget start, Widget end) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: spacing.lg,
    children: [
      // Aligned, not stretched: a chip keeps its own width, as it does
      // stacked; a text field still takes the whole column.
      for (final cell in [start, end])
        Expanded(
          child: Align(alignment: AlignmentDirectional.topStart, child: cell),
        ),
    ],
  );
}

/// A [FilterFieldGrid] field that spans both columns: a picker whose names
/// run long, or a control too wide for half the dialog.
class WideFilterField extends StatelessWidget {
  const WideFilterField({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
