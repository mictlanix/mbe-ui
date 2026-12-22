import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/features/analytics/domain/saved_view_target.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/views/save_view_dialog.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// "Guardar vista" (spec 092 FR-002): the button each of the four screens
/// shows next to its export. It opens the save dialog for [target], and after
/// a save offers "Ver" in a snackbar. With no [target] (nothing to save) it
/// is absent, never disabled. The caller gives it its screen's key.
class SaveViewButton extends StatelessWidget {
  const SaveViewButton({
    super.key,
    required this.target,
    this.iconOnly = false,
  });

  final SavedViewTarget? target;

  /// For a toolbar with no room for the label (the Tablero's period chips).
  final bool iconOnly;

  Future<void> _save(BuildContext context, SavedViewTarget target) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.maybeOf(context);
    final saved = await showSaveViewDialog(
      context,
      mode: SaveViewMode.create,
      target: target,
    );
    if (saved == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.savedViewSaved),
        // A SnackBar with an action otherwise stays until dismissed, and
        // every later message waits behind it.
        persist: false,
        action: SnackBarAction(
          label: l10n.savedViewSeeAction,
          onPressed: () => router?.go(analyticsViewsPath),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = target;
    if (t == null) return const SizedBox.shrink();
    final label = AppLocalizations.of(context)!.savedViewSaveButton;
    // As Exportar: a labelled button on Expanded, an icon below it.
    if (iconOnly || !LayoutBreakpoints.isExpanded(context)) {
      return IconButton(
        icon: const Icon(Icons.bookmark_add_outlined),
        tooltip: label,
        onPressed: () => _save(context, t),
      );
    }
    return OutlinedButton.icon(
      icon: const Icon(Icons.bookmark_add_outlined),
      label: Text(label),
      onPressed: () => _save(context, t),
    );
  }
}
