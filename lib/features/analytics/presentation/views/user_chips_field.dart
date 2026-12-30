import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Users chosen by id, as chips under a search picker (spec 092 FR-008):
/// "Compartir con" on a view and the recipients of a schedule. It offers only
/// the active users the server says may receive view [viewId] (mbe-api#400).
class UserChipsField extends ConsumerStatefulWidget {
  const UserChipsField({
    super.key,
    required this.viewId,
    required this.label,
    required this.value,
    required this.onChanged,
    this.offerMe = false,
    this.keyPrefix = 'user_chips',
    this.errorText,
    this.flagged = const {},
  });

  final int viewId;
  final String label;
  final List<String> value;
  final ValueChanged<List<String>> onChanged;

  /// Whether the signed-in user may choose themselves: yes for a send, no for
  /// sharing.
  final bool offerMe;

  /// The picker is `<prefix>_picker`, a chip `<prefix>_<userId>`.
  final String keyPrefix;
  final String? errorText;

  /// Users the server refused (a recipient without access): their chips
  /// are marked.
  final Set<String> flagged;

  @override
  ConsumerState<UserChipsField> createState() => _UserChipsFieldState();
}

class _UserChipsFieldState extends ConsumerState<UserChipsField> {
  /// The last search failed: said here, since the picker shows only options.
  bool _searchFailed = false;

  /// How many users were chosen: each choice makes a fresh picker, so its
  /// text clears.
  int _choices = 0;

  /// Around the picker, to reach its field. Not a stop itself.
  final _pickerFocus = FocusNode(canRequestFocus: false, skipTraversal: true);

  @override
  void dispose() {
    _pickerFocus.dispose();
    super.dispose();
  }

  void _choose(ViewRecipient user) {
    setState(() => _choices++);
    widget.onChanged([...widget.value, user.id]);
    // The fresh field takes the focus, ready for the next search; otherwise it
    // would go back to the field before this one (#640).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pickerFocus.traversalDescendants.firstOrNull?.requestFocus();
    });
  }

  Future<List<ViewRecipient>> _search(String text) async {
    final me = widget.offerMe ? null : ref.read(savedViewsUserIdProvider);
    var failed = false;
    var found = const <ViewRecipient>[];
    try {
      found = await ref
          .read(savedViewsRepositoryProvider)
          .listRecipients(widget.viewId, search: text.isEmpty ? null : text);
    } on AppError {
      failed = true;
    }
    if (mounted && failed != _searchFailed) {
      setState(() => _searchFailed = failed);
    }
    return [
      for (final u in found)
        if (u.id != me && !widget.value.contains(u.id)) u,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final value = widget.value;
    final flagged = widget.flagged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sm,
      children: [
        Focus(
          focusNode: _pickerFocus,
          child: CatalogEntityPicker<ViewRecipient>(
            key: ValueKey('${widget.keyPrefix}_picker_$_choices'),
            label: widget.label,
            errorText:
                widget.errorText ??
                (_searchFailed ? l10n.savedViewUserSearchFailed : null),
            displayStringForOption: (u) => u.id,
            optionSubtitle: (u) => u.name,
            optionIcon: Icons.person_outline,
            optionsBuilder: _search,
            onSelected: _choose,
          ),
        ),
        Text(l10n.savedViewUsersHint, style: theme.textTheme.bodySmall),
        if (value.isNotEmpty)
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              for (final id in value)
                InputChip(
                  key: Key('${widget.keyPrefix}_$id'),
                  label: Text(id),
                  avatar: flagged.contains(id)
                      ? Icon(
                          Icons.error_outline,
                          color: theme.colorScheme.error,
                        )
                      : null,
                  side: flagged.contains(id)
                      ? BorderSide(color: theme.colorScheme.error)
                      : null,
                  onDeleted: () => widget.onChanged([
                    for (final v in value)
                      if (v != id) v,
                  ]),
                ),
            ],
          ),
      ],
    );
  }
}
