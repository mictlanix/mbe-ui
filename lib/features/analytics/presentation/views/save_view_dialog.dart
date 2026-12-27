import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/form_error_banner.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/saved_view_target.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/views/user_chips_field.dart';
import 'package:mbe_ui/features/analytics/presentation/views/view_period_field.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// What the dialog does with the name and period (spec 092 contracts/
/// ui-contract.md "Guardar vista").
enum SaveViewMode {
  /// A new view from the screen on display ([SavedViewTarget]).
  create,

  /// Rename, or change the period of, one of the caller's own views.
  edit,

  /// A new view of the caller's own from an existing one: same kind,
  /// definition and period, named `<name> (copia)`.
  copy,
}

/// Opens the dialog and returns the saved view, or null when cancelled.
/// [target] makes a new view; [view] is the one to edit or copy.
Future<SavedView?> showSaveViewDialog(
  BuildContext context, {
  required SaveViewMode mode,
  SavedViewTarget? target,
  SavedView? view,
}) => showResponsiveDialog<SavedView>(
  context,
  builder: (_) => SaveViewDialog(mode: mode, target: target, view: view),
);

/// The save, edit and copy dialog.
class SaveViewDialog extends ConsumerStatefulWidget {
  const SaveViewDialog({super.key, required this.mode, this.target, this.view})
    : assert(
        mode == SaveViewMode.create ? target != null : view != null,
        'create needs a target; edit and copy need a view',
      );

  final SaveViewMode mode;
  final SavedViewTarget? target;
  final SavedView? view;

  @override
  ConsumerState<SaveViewDialog> createState() => _SaveViewDialogState();
}

class _SaveViewDialogState extends ConsumerState<SaveViewDialog> {
  late final TextEditingController _name;
  late ViewPeriod _period;
  late List<String> _shared;
  bool _busy = false;
  String? _nameError;
  AppError? _error;

  @override
  void initState() {
    super.initState();
    final view = widget.view;
    _period = widget.mode == SaveViewMode.create
        ? widget.target!.period
        : view!.period;
    // A copy starts unshared; an edit starts from who has it now.
    _shared = widget.mode == SaveViewMode.edit ? [...view!.sharedWith] : [];
    _name = TextEditingController(
      text: widget.mode == SaveViewMode.create ? '' : view!.name,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // "<name> (copia)" is in the user's language, so it is set once the
    // locale is known.
    if (widget.mode == SaveViewMode.copy && _name.text == widget.view!.name) {
      _name.text = AppLocalizations.of(
        context,
      )!.savedViewCopyName(widget.view!.name);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = l10n.savedViewNameRequired);
      return;
    }
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _nameError = null;
      _error = null;
    });
    final views = ref.read(savedViewsProvider.notifier);
    try {
      final SavedView saved;
      switch (widget.mode) {
        case SaveViewMode.create:
          final t = widget.target!;
          saved = await views.create(
            t.kind,
            t.definition,
            SavedViewDraft(name: name, period: _period),
            presentation: t.presentation,
          );
        case SaveViewMode.copy:
          final v = widget.view!;
          saved = await views.create(
            v.kind,
            v.definition,
            SavedViewDraft(name: name, period: _period),
            presentation: v.presentation,
          );
        case SaveViewMode.edit:
          final v = widget.view!;
          saved = await views.edit(
            v.id,
            name: name == v.name ? null : name,
            period: _period == v.period ? null : _period,
            sharedWith: listEquals(_shared, v.sharedWith) ? null : _shared,
          );
      }
      if (mounted) navigator.pop(saved);
    } on AppError catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.problem?.codeName == 'resource.already_exists') {
          _nameError = l10n.savedViewNameTaken;
        } else {
          _error = e;
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final (title, dialogKey) = switch (widget.mode) {
      SaveViewMode.create => (l10n.savedViewSaveButton, 'save_view_dialog'),
      SaveViewMode.edit => (l10n.savedViewEditTitle, 'edit_view_dialog'),
      SaveViewMode.copy => (l10n.savedViewCopyTitle, 'copy_view_dialog'),
    };
    return ResponsiveDialog(
      key: Key(dialogKey),
      title: title,
      dismissible: !_busy,
      primaryAction: ResponsiveDialogAction(
        key: const Key('save_view_submit'),
        label: l10n.saveButton,
        busy: _busy,
        onPressed: _period.validate() == null ? _submit : null,
      ),
      secondaryAction: ResponsiveDialogAction(
        key: const Key('save_view_cancel'),
        label: l10n.cancelButton,
        onPressed: () => Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            FormErrorBanner(
              headline: l10n.savedViewSaveFailed,
              cause: _error,
              onDismiss: () => setState(() => _error = null),
            ),
            SizedBox(height: spacing.md),
          ],
          TextField(
            key: const Key('save_view_name'),
            controller: _name,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.nameLabel,
              errorText: _nameError,
            ),
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
            onSubmitted: (_) => _period.validate() == null ? _submit() : null,
          ),
          SizedBox(height: spacing.md),
          ViewPeriodField(
            value: _period,
            onChanged: (p) => setState(() => _period = p),
          ),
          SizedBox(height: spacing.md),
          // A view has to exist before the server can say who may receive it.
          if (widget.mode != SaveViewMode.edit)
            Text(
              l10n.savedViewShareLater,
              key: const Key('save_view_share_later'),
              style: Theme.of(context).textTheme.bodySmall,
            )
          else
            UserChipsField(
              viewId: widget.view!.id,
              label: l10n.savedViewShareLabel,
              value: _shared,
              keyPrefix: 'save_view_share',
              onChanged: (v) => setState(() => _shared = v),
            ),
        ],
      ),
    );
  }
}
