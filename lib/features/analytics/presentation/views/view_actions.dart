import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/presentation/views/save_view_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Edits [view] and confirms with a snackbar; true when it was saved.
Future<bool> editSavedView(BuildContext context, SavedView view) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final saved = await showSaveViewDialog(
    context,
    mode: SaveViewMode.edit,
    view: view,
  );
  if (saved == null) return false;
  messenger.showSnackBar(SnackBar(content: Text(l10n.savedViewUpdated)));
  return true;
}

/// Saves a copy of [view] as the caller's own.
Future<void> copySavedView(BuildContext context, SavedView view) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final saved = await showSaveViewDialog(
    context,
    mode: SaveViewMode.copy,
    view: view,
  );
  if (saved != null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.savedViewSaved)));
  }
}

/// Asks, then deletes [view] and its schedules (spec 092 FR-006). The
/// question gives the schedule count when the schedule list is loaded. True
/// when the view is gone, including when it already was.
Future<bool> deleteSavedView(
  BuildContext context,
  WidgetRef ref,
  SavedView view,
) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final schedules = ref.read(schedulesProvider).value;
  final count = schedules?.where((s) => s.viewId == view.id).length;
  final confirmed = await showResponsiveDialog<bool>(
    context,
    builder: (dialogContext) => ResponsiveDialog(
      key: const Key('delete_view_dialog'),
      title: l10n.savedViewDeleteTitle,
      compactActionBelow: true,
      primaryAction: ResponsiveDialogAction(
        key: const Key('delete_view_confirm'),
        label: l10n.deleteButton,
        destructive: true,
        onPressed: () => Navigator.of(dialogContext).pop(true),
      ),
      secondaryAction: ResponsiveDialogAction(
        key: const Key('delete_view_cancel'),
        label: l10n.cancelButton,
        onPressed: () => Navigator.of(dialogContext).pop(false),
      ),
      body: Text(
        count == null || count == 0
            ? l10n.savedViewDeleteBody(view.name)
            : l10n.savedViewDeleteBodyCount(view.name, count),
      ),
    ),
  );
  if (confirmed != true) return false;
  try {
    await ref.read(savedViewsProvider.notifier).remove(view.id);
    messenger.showSnackBar(SnackBar(content: Text(l10n.savedViewDeleted)));
    return true;
  } on AppError catch (e) {
    if (e is NotFoundError) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.savedViewGone)));
      return true;
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.savedViewDeleteFailed)));
    return false;
  }
}
