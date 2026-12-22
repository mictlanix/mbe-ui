import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';
import 'package:mbe_ui/features/auth/data/user_repository_impl.dart';

/// Users chosen by id, as chips under a search picker (spec 092 FR-008):
/// "Compartir con" on a view and the recipients of a schedule. Active users
/// only, never the signed-in one.
///
/// Absent, not disabled, for anyone but an administrator.
// simplified: administrators only, mbe-api#400 point 3
class UserChipsField extends ConsumerWidget {
  const UserChipsField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.keyPrefix = 'user_chips',
    this.errorText,
    this.flagged = const {},
  });

  final String label;
  final List<String> value;
  final ValueChanged<List<String>> onChanged;

  /// The picker is `<prefix>_picker`, a chip `<prefix>_<userId>`.
  final String keyPrefix;
  final String? errorText;

  /// Users the server refused (a recipient without access): their chips
  /// are marked.
  final Set<String> flagged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(accessControlProvider).isAdministrator) {
      return const SizedBox.shrink();
    }
    final spacing = Theme.of(context).spacing;
    final me = ref.watch(savedViewsUserIdProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sm,
      children: [
        CatalogEntityPicker<UserSummary>(
          // A fresh picker after each choice, so its text clears.
          key: ValueKey('${keyPrefix}_picker_${value.length}'),
          label: label,
          errorText: errorText,
          displayStringForOption: (u) => u.userId,
          optionSubtitle: (u) => u.email,
          optionsBuilder: (search) async {
            final result = await ref
                .read(userRepositoryProvider)
                .list(
                  search: search.isEmpty ? null : search,
                  status: EntityStatus.active,
                );
            return [
              for (final u in result.items)
                if (u.userId != me && !value.contains(u.userId)) u,
            ];
          },
          onSelected: (u) => onChanged([...value, u.userId]),
        ),
        if (value.isNotEmpty)
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              for (final id in value)
                InputChip(
                  key: Key('${keyPrefix}_$id'),
                  label: Text(id),
                  avatar: flagged.contains(id)
                      ? Icon(
                          Icons.error_outline,
                          color: Theme.of(context).colorScheme.error,
                        )
                      : null,
                  side: flagged.contains(id)
                      ? BorderSide(color: Theme.of(context).colorScheme.error)
                      : null,
                  onDeleted: () => onChanged([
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
