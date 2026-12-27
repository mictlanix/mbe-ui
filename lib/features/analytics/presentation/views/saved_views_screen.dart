import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_action_icons.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/views/view_actions.dart';
import 'package:mbe_ui/features/analytics/presentation/views/view_labels.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The views list's page size (constitution §VI).
const kSavedViewsPageSize = 20;

/// The Propietario facet's address key and values.
const _ownerKey = 'owner';

enum SavedViewsOwner {
  mine('mine'),
  shared('shared');

  const SavedViewsOwner(this.wire);
  final String wire;

  static SavedViewsOwner? fromQuery(ListQuery q) {
    final v = q.facet(_ownerKey);
    for (final o in values) {
      if (o.wire == v) return o;
    }
    return null;
  }
}

/// The page of [views] that [query] shows: the owner facet applied, then
/// pages of 20 over the loaded list (the server does not page views). A page
/// past the end shows the last one.
CatalogPage<SavedView> savedViewsPage(
  List<SavedView> views,
  ListQuery query,
  String? userId,
) {
  final owner = SavedViewsOwner.fromQuery(query);
  final shown = [
    for (final v in views)
      if (owner == null ||
          (owner == SavedViewsOwner.mine) == (v.owner == userId))
        v,
  ];
  final last = shown.isEmpty ? 0 : (shown.length - 1) ~/ kSavedViewsPageSize;
  final index = query.pageIndex.clamp(0, last);
  return CatalogPage(
    items: shown
        .skip(index * kSavedViewsPageSize)
        .take(kSavedViewsPageSize)
        .toList(),
    total: shown.length,
    pageIndex: index,
    pageSize: kSavedViewsPageSize,
  );
}

/// Vistas guardadas (spec 092 US2): the caller's own views and those shared
/// with them. A row opens the view; the owner facet and the page live in the
/// address.
class SavedViewsScreen extends ConsumerWidget {
  const SavedViewsScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final userId = ref.watch(savedViewsUserIdProvider);
    final views = ref.watch(savedViewsProvider);
    final owner = SavedViewsOwner.fromQuery(query);

    void go(ListQuery q) => context.go(q.toUri(analyticsViewsPath).toString());
    void setOwner(SavedViewsOwner? o) =>
        go(query.withFacet(_ownerKey, o?.wire).copyWith(pageIndex: 0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        CatalogFilterBar(
          filters: [
            Badge.count(
              count: owner == null ? 0 : 1,
              isLabelVisible: owner != null,
              child: IconButton.outlined(
                key: const Key('views_filters'),
                icon: const Icon(Icons.tune),
                tooltip: l10n.filtersTooltip,
                onPressed: () => showCatalogFilterSheet(
                  context,
                  title: l10n.filtersButton,
                  clearAllLabel: l10n.clearAllFilters,
                  applyLabel: l10n.applyFilters,
                  onClearAll: () => setOwner(null),
                  builder: (_) => CurrentListQueryBuilder(
                    builder: (context, current) => _OwnerFacet(
                      value: SavedViewsOwner.fromQuery(current),
                      onChanged: (o) => context.go(
                        current
                            .withFacet(_ownerKey, o?.wire)
                            .copyWith(pageIndex: 0)
                            .toUri(analyticsViewsPath)
                            .toString(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Expanded(
          child: CatalogListStateView<SavedView>(
            state: views.whenData((all) => savedViewsPage(all, query, userId)),
            isFiltered: owner != null,
            emptyMessage: l10n.savedViewsEmpty,
            clearFiltersLabel: l10n.clearFiltersButton,
            onClearFilters: () => setOwner(null),
            retryLabel: l10n.retryButton,
            onRetry: () => ref.invalidate(savedViewsProvider),
            onData: (page) => DataTableView<SavedView>(
              key: const Key('views_table'),
              columns: [
                DataTableColumn(
                  label: l10n.columnName,
                  size: ColumnSize.L,
                  cellBuilder: (context, v) => _NameCell(view: v),
                ),
                DataTableColumn.text(
                  label: l10n.columnType,
                  size: ColumnSize.S,
                  text: (v) => savedViewKindLabel(l10n, v.kind),
                ),
                DataTableColumn.text(
                  label: l10n.savedViewsColumnPeriod,
                  text: (v) => viewPeriodLabel(l10n, fmt, v.period),
                ),
                DataTableColumn(
                  label: l10n.savedViewsColumnOwner,
                  cellBuilder: (context, v) =>
                      _OwnerCell(view: v, mine: v.owner == userId),
                ),
              ],
              rows: page.items,
              pagination: page,
              onPageChanged: (i) => go(query.copyWith(pageIndex: i)),
              rowActionsBuilder: (context, v) =>
                  savedViewRowActions(context, ref, v, mine: v.owner == userId),
              onRowTap: (v) => context.push(analyticsViewPath(v.id)),
            ),
          ),
        ),
      ],
    );
  }
}

/// A row's actions (research R16): the owner's Edit icon and one menu with
/// Programar envío, Guardar una copia and Eliminar; anyone else's only action, the copy,
/// shows as its own icon. Never more than two icons.
List<Widget> savedViewRowActions(
  BuildContext context,
  WidgetRef ref,
  SavedView v, {
  required bool mine,
}) {
  final l10n = AppLocalizations.of(context)!;
  final copy = CatalogRowAction(
    key: Key('view_copy_${v.id}'),
    icon: Icons.content_copy_outlined,
    tooltip: l10n.savedViewCopyTitle,
    onPressed: () => copySavedView(context, v),
  );
  final actions = buildCatalogRowActions(
    editTooltip: l10n.editActionTooltip,
    editKey: Key('view_edit_${v.id}'),
    onEdit: mine ? () => editSavedView(context, v) : null,
    moreActionsTooltip: l10n.moreActionsTooltip,
    extraActions: [
      if (mine)
        CatalogRowAction(
          key: Key('view_schedule_${v.id}'),
          icon: Icons.schedule_send_outlined,
          tooltip: l10n.scheduleCreateTitle,
          onPressed: () => showScheduleDialog(
            context,
            viewId: v.id,
            viewName: v.name,
            viewKind: v.kind,
          ),
        ),
      copy,
      if (mine)
        CatalogRowAction(
          key: Key('view_delete_${v.id}'),
          icon: Icons.delete_outline,
          tooltip: l10n.deleteActionTooltip,
          onPressed: () => deleteSavedView(context, ref, v),
        ),
    ],
  );
  return [
    for (final w in actions)
      w is PopupMenuButton
          ? KeyedSubtree(key: Key('view_actions_${v.id}'), child: w)
          : w,
  ];
}

/// The name, marked with the reason when the view would no longer open.
class _NameCell extends StatelessWidget {
  const _NameCell({required this.view});

  final SavedView view;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final problem = view.problem;
    final reason = problem == null
        ? null
        : viewProblemLabel(AppLocalizations.of(context)!, problem);
    return Row(
      spacing: theme.spacing.sm,
      children: [
        if (reason != null)
          Tooltip(
            key: Key('view_problem_${view.id}'),
            message: reason,
            child: Icon(
              Icons.error_outline,
              size: 18,
              color: theme.colorScheme.error,
              semanticLabel: reason,
            ),
          ),
        Flexible(
          child: Text(view.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

/// "Yo" or the owner's user id, and the "Compartida" mark on an own view
/// shared with others, on one line.
class _OwnerCell extends StatelessWidget {
  const _OwnerCell({required this.view, required this.mine});

  final SavedView view;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Row(
      spacing: spacing.sm,
      children: [
        Flexible(
          child: Text(
            mine ? l10n.savedViewsOwnerMe : view.owner,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        // An icon, not a chip: it fits the narrowest column (phone width).
        if (mine && view.sharedWith.isNotEmpty)
          Tooltip(
            key: Key('view_shared_${view.id}'),
            message: l10n.savedViewsSharedChip,
            child: Icon(
              Icons.people_outline,
              size: 18,
              semanticLabel: l10n.savedViewsSharedChip,
            ),
          ),
      ],
    );
  }
}

/// The sheet's one facet, Propietario.
class _OwnerFacet extends StatelessWidget {
  const _OwnerFacet({required this.value, required this.onChanged});

  final SavedViewsOwner? value;
  final ValueChanged<SavedViewsOwner?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.sm,
      children: [
        Text(l10n.savedViewsOwnerFacet, style: theme.textTheme.titleSmall),
        Wrap(
          key: const Key('views_owner_facet'),
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            ChoiceChip(
              key: const Key('views_owner_all'),
              label: Text(l10n.savedViewsOwnerAll),
              selected: value == null,
              onSelected: (_) => onChanged(null),
            ),
            for (final o in SavedViewsOwner.values)
              ChoiceChip(
                key: Key('views_owner_${o.wire}'),
                label: Text(switch (o) {
                  SavedViewsOwner.mine => l10n.savedViewsOwnerMine,
                  SavedViewsOwner.shared => l10n.savedViewsOwnerShared,
                }),
                selected: value == o,
                onSelected: (s) => onChanged(s ? o : null),
              ),
          ],
        ),
      ],
    );
  }
}
