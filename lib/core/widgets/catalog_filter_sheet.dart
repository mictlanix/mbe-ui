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
/// Filtering is applied live by [builder]'s controls, so most callers ignore
/// the result — dismissing the panel simply reveals the already-filtered list.
/// A caller whose controls edit a draft applies it only when the result is
/// `true`, the panel was closed with "Apply" (#535).
/// [onClearAll] is wired to the footer's "Clear all" action; the primary
/// "Apply" button just dismisses the panel.
Future<bool> showCatalogFilterSheet(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  required String clearAllLabel,
  required String applyLabel,
  VoidCallback? onClearAll,
}) async {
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
        onPressed: onClearAll,
        child: Text(clearAllLabel),
      ),
      FilledButton(
        key: const Key('filter_sheet_apply_button'),
        onPressed: () => Navigator.of(context).pop(true),
        child: Text(applyLabel),
      ),
    ],
  );

  if (MediaQuery.sizeOf(context).width < LayoutBreakpoints.compact) {
    final applied = await showAppSideSheet<bool>(
      context,
      title: title,
      builder: builder,
      footerBuilder: footer,
    );
    return applied ?? false;
  }
  final applied = await showDialog<bool>(
    context: context,
    // The root navigator, as `showAppSideSheet` explains: a live-apply
    // facet's `context.go` would otherwise tear the dialog down.
    useRootNavigator: true,
    builder: (context) => _FilterDialog(
      title: title,
      body: Builder(builder: builder),
      footer: Builder(builder: footer),
    ),
  );
  return applied ?? false;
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
