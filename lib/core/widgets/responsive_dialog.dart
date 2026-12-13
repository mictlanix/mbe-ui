import 'package:flutter/material.dart';

import 'package:mbe_ui/core/branding/semantic_colors.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/app_side_sheet.dart'
    show confirmDiscardChanges;

/// One of a [ResponsiveDialog]'s two actions.
class ResponsiveDialogAction {
  const ResponsiveDialogAction({
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.destructive = false,
    this.key,
  });

  final String label;

  /// `null` disables the action.
  final VoidCallback? onPressed;

  /// Shows a spinner before [label] and disables the action, so a second tap
  /// cannot start the same work twice.
  final bool busy;

  /// Styles the action as the product's other destructive actions (an
  /// outlined button in the error colour), such as rejecting an order.
  final bool destructive;

  final Key? key;
}

/// A form dialog that is a regular dialog on wide screens and fills the
/// screen on a phone (spec 053 FR-015b) — `DocumentPreviewDialog`'s own
/// wide/compact switch, generalised so the next form dialog does not copy it.
///
/// Wide: a title, a scrollable [body] and a trailing action row,
/// `[secondaryAction] [primaryAction]`. Compact: a top bar with the close
/// control (leading), the title and the primary action (trailing), over a
/// scrollable body. [secondaryAction] is not shown on compact — the close
/// control takes its place. A confirmation sets [compactActionBelow] to
/// move the primary action under its text instead, which leaves the title
/// the whole bar.
///
/// While [dismissible] is false (work in flight), the dialog cannot be left:
/// back, Escape and a tap on the barrier all do nothing — `PopScope` blocks
/// the pop each of them asks for — and the close control and the secondary
/// action are disabled.
class ResponsiveDialog extends StatelessWidget {
  const ResponsiveDialog({
    super.key,
    required this.title,
    required this.body,
    required this.primaryAction,
    this.secondaryAction,
    this.dismissible = true,
    this.maxWidth = 560,
    this.hasUnsavedChanges,
    this.compactActionBelow = false,
  });

  final String title;

  /// Scrolled by the dialog; callers must not wrap it in a scroll view.
  final Widget body;
  final ResponsiveDialogAction primaryAction;
  final ResponsiveDialogAction? secondaryAction;
  final bool dismissible;

  /// The widest the dialog gets on a wide screen.
  final double maxWidth;

  /// Whether the user has edited something. While it answers `true`, leaving
  /// by back, Escape, the barrier or the compact close control asks "discard
  /// changes?" first (spec 066). A caller's own Cancel button should use
  /// `Navigator.maybePop` so it asks too. `null` never asks.
  final bool Function()? hasUnsavedChanges;

  /// On compact, puts the primary action as a full-width button under
  /// [body] instead of in the top bar. For short confirmations, whose titles
  /// end in the folio being acted on (#330). Forms keep it in the bar.
  final bool compactActionBelow;

  @override
  Widget build(BuildContext context) {
    final compact = LayoutBreakpoints.isCompact(context);
    return PopScope(
      canPop: dismissible && !(hasUnsavedChanges?.call() ?? false),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || !dismissible) return;
        if (await confirmDiscardChanges(context) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: compact
          ? Dialog.fullscreen(child: _compact(context))
          : Dialog(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: _wide(context),
              ),
            ),
    );
  }

  Widget _wide(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final secondary = secondaryAction;

    return Padding(
      padding: EdgeInsets.all(spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            key: const Key('responsive_dialog_title'),
            style: theme.textTheme.headlineSmall,
          ),
          SizedBox(height: spacing.md),
          Flexible(child: SingleChildScrollView(child: body)),
          SizedBox(height: spacing.lg),
          // One row while both fit; stacked, primary last, when a long label
          // or a large text size doesn't (constitution §VI: never overflow).
          OverflowBar(
            alignment: MainAxisAlignment.end,
            overflowAlignment: OverflowBarAlignment.end,
            spacing: spacing.xs,
            overflowSpacing: spacing.xs,
            children: [
              if (secondary != null)
                TextButton(
                  key: secondary.key,
                  onPressed: dismissible ? secondary.onPressed : null,
                  child: Text(secondary.label),
                ),
              _primaryButton(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _compact(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.spacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.xs,
            vertical: spacing.xs,
          ),
          child: Row(
            children: [
              IconButton(
                key: const Key('responsive_dialog_close'),
                icon: const Icon(Icons.close),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: dismissible
                    ? () => Navigator.of(context).maybePop()
                    : null,
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: spacing.xs),
                  child: Text(
                    title,
                    key: const Key('responsive_dialog_title'),
                    style: theme.textTheme.titleLarge,
                    // No line limit: a title often ends in the record's
                    // folio, which a phone at a large text size cut off even
                    // with two lines (#330).
                  ),
                ),
              ),
              if (!compactActionBelow)
                TextButton(
                  key: primaryAction.key,
                  style: primaryAction.destructive
                      ? TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                        )
                      : null,
                  onPressed: primaryAction.busy
                      ? null
                      : primaryAction.onPressed,
                  child: _label(context, primaryAction),
                ),
            ],
          ),
        ),
        // The compact header is not an AppBar, so it draws the brand rule
        // itself (spec 077 FR-017): 3px in the accent color.
        Container(
          key: const Key('responsive_dialog_header_rule'),
          height: 3,
          color: theme.semanticColors.accent,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(spacing.md),
            child: compactActionBelow
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      body,
                      SizedBox(height: spacing.lg),
                      _primaryButton(context),
                    ],
                  )
                : body,
          ),
        ),
      ],
    );
  }

  /// The primary action as a button of its own: filled, or outlined in the
  /// error colour when [ResponsiveDialogAction.destructive].
  Widget _primaryButton(BuildContext context) {
    final action = primaryAction;
    final onPressed = action.busy ? null : action.onPressed;
    if (!action.destructive) {
      return FilledButton(
        key: action.key,
        onPressed: onPressed,
        child: _label(context, action),
      );
    }
    final error = Theme.of(context).colorScheme.error;
    return OutlinedButton(
      key: action.key,
      // The red border only while it can fire: a disabled button keeps the
      // theme's muted one rather than advertising danger.
      style: OutlinedButton.styleFrom(
        foregroundColor: error,
        side: onPressed == null ? null : BorderSide(color: error),
      ),
      onPressed: onPressed,
      child: _label(context, action),
    );
  }

  Widget _label(BuildContext context, ResponsiveDialogAction action) {
    if (!action.busy) return Text(action.label);
    final spacing = Theme.of(context).spacing;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox.square(
          dimension: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        SizedBox(width: spacing.xs),
        Text(action.label),
      ],
    );
  }
}

/// Opens a [ResponsiveDialog] built by [builder].
///
/// [barrierDismissible] only governs a tap on the barrier while the dialog is
/// itself dismissible; once a [ResponsiveDialog] sets `dismissible: false` its
/// `PopScope` blocks the barrier's pop too.
Future<T?> showResponsiveDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: builder,
  );
}
