import 'package:flutter/material.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/app_side_sheet.dart';

/// The widest the filter dialog gets (#406).
const double kFilterDialogMaxWidth = 640;

/// Opens the catalog filter panel (research.md §1; constitution §VI): a
/// centred modal dialog at most [kFilterDialogMaxWidth] wide from
/// `LayoutBreakpoints.compact` up, and a modal bottom sheet below it (#406;
/// it was a 360 px side sheet on wide screens, spec 027 research.md R6, too
/// narrow for a product picker's long names). Lay the panel's fields out
/// with `FilterFieldGrid` so the dialog shows them in two columns.
///
/// The panel edits a draft (#571): [builder] shows it and reports each change
/// through its `onChanged`, and nothing outside the panel moves until
/// "Apply", which hands the draft to [onApply] in one go. Closing the panel
/// any other way discards the draft, and an unchanged one is not applied.
/// "Clear all" sets the draft to [cleared].
///
/// For a list, [initial] is its query on the first page, so a new filter
/// starts there while applying nothing keeps the current page.
Future<void> showCatalogFilterSheet<T>(
  BuildContext context, {
  required String title,
  required String clearAllLabel,
  required String applyLabel,
  required T initial,
  required T cleared,
  required ValueChanged<T> onApply,
  required Widget Function(T draft, ValueChanged<T> onChanged) builder,
}) async {
  var draft = initial;
  // Bumped by "Clear all" so every field starts over: a text field keeps
  // what was typed when only its initial value changes.
  var generation = 0;
  void Function(VoidCallback fn)? rebuild;
  final body = StatefulBuilder(
    builder: (context, setState) {
      rebuild = setState;
      return KeyedSubtree(
        key: ValueKey(generation),
        child: builder(draft, (next) => setState(() => draft = next)),
      );
    },
  );

  Widget footer(BuildContext context) => OverflowBar(
    // `OverflowBar`, not `Row` + `Spacer`: at the 336 px this row got
    // inside the old 360 px side sheet (and on a narrow phone still can), a longer translation of either label
    // (e.g. es-MX's "Limpiar filtros", 15 chars vs "Clear all") can
    // overflow combined with the other button — discovered via spec 027's
    // own filter-drawer test, the first to open this footer under a real
    // (non-hardcoded) locale string rather than a hardcoded literal. A
    // `Spacer` can only shrink itself to zero; it can't shrink the
    // buttons, and giving them `Flexible` flex shares equal to the
    // `Spacer`'s pulled "Apply" away from the trailing edge even when
    // both fit comfortably. `OverflowBar` lays out exactly like the
    // original `Row` (`alignment: spaceBetween` keeps the two buttons
    // pinned to their edges) whenever they fit, and falls back to a
    // stacked column — no text ever truncated — only when they do not.
    alignment: MainAxisAlignment.spaceBetween,
    overflowAlignment: OverflowBarAlignment.end,
    overflowSpacing: 8,
    children: [
      TextButton(
        key: const Key('filter_sheet_clear_all_button'),
        onPressed: () => rebuild?.call(() {
          draft = cleared;
          generation++;
        }),
        child: Text(clearAllLabel),
      ),
      FilledButton(
        key: const Key('filter_sheet_apply_button'),
        onPressed: () => Navigator.of(context).pop(true),
        child: Text(applyLabel),
      ),
    ],
  );

  final applied = MediaQuery.sizeOf(context).width < LayoutBreakpoints.compact
      ? await showAppSideSheet<bool>(
          context,
          title: title,
          builder: (_) => body,
          footerBuilder: footer,
        )
      : await showDialog<bool>(
          context: context,
          // The root navigator, as `showAppSideSheet` uses.
          useRootNavigator: true,
          builder: (context) => _FilterDialog(
            title: title,
            body: body,
            footer: Builder(builder: footer),
          ),
        );
  if (applied == true && draft != initial && context.mounted) onApply(draft);
}

/// The filter panel as a centred dialog: title and close control, the
/// fields scrolling under them, Clear all and Apply pinned below.
class _FilterDialog extends StatelessWidget {
  const _FilterDialog({
    required this.title,
    required this.body,
    required this.footer,
  });

  final String title;
  final Widget body;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kFilterDialogMaxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                spacing.lg,
                spacing.md,
                spacing.xs,
                spacing.none,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(title, style: theme.textTheme.headlineSmall),
                  ),
                  IconButton(
                    key: const Key('filter_sheet_close_button'),
                    icon: const Icon(Icons.close),
                    tooltip: MaterialLocalizations.of(context).closeButtonLabel,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  spacing.lg,
                  spacing.md,
                  spacing.lg,
                  spacing.md,
                ),
                child: body,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.md,
                spacing.xs,
                spacing.lg,
                spacing.md,
              ),
              child: footer,
            ),
          ],
        ),
      ),
    );
  }
}
