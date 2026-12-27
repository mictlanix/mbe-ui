import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_action_icons.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/core/widgets/status_chip.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The schedules list's page size (constitution §VI).
const kSchedulesPageSize = 20;

const _activeKey = 'active';

/// The tri-state Activo facet: null is Todos.
bool? schedulesActiveFacet(ListQuery q) => switch (q.facet(_activeKey)) {
  'yes' => true,
  'no' => false,
  _ => null,
};

String? _activeWire(bool? v) => switch (v) {
  true => 'yes',
  false => 'no',
  null => null,
};

/// The page of [rows] that [query] shows, over the loaded list (the server
/// does not page schedules). A page past the end shows the last one.
CatalogPage<ScheduleRow> schedulesPage(
  List<ScheduleRow> rows,
  ListQuery query,
) {
  final active = schedulesActiveFacet(query);
  final shown = [
    for (final r in rows)
      if (active == null || r.schedule.enabled == active) r,
  ];
  final last = shown.isEmpty ? 0 : (shown.length - 1) ~/ kSchedulesPageSize;
  final index = query.pageIndex.clamp(0, last);
  return CatalogPage(
    items: shown
        .skip(index * kSchedulesPageSize)
        .take(kSchedulesPageSize)
        .toList(),
    total: shown.length,
    pageIndex: index,
    pageSize: kSchedulesPageSize,
  );
}

/// Envíos programados (spec 092 US4): every schedule the caller may see.
/// A row opens its send history; the owner's switch pauses and resumes it.
class SchedulesScreen extends ConsumerWidget {
  const SchedulesScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final rows = ref.watch(scheduleRowsProvider);
    final active = schedulesActiveFacet(query);
    final admin = ref.watch(accessControlProvider).isAdministrator;

    void go(ListQuery q) =>
        context.go(q.toUri(analyticsSchedulesPath).toString());
    void setActive(bool? v) =>
        go(query.withFacet(_activeKey, _activeWire(v)).copyWith(pageIndex: 0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        CatalogFilterBar(
          filters: [
            Badge.count(
              count: active == null ? 0 : 1,
              isLabelVisible: active != null,
              child: IconButton.outlined(
                key: const Key('schedules_filters'),
                icon: const Icon(Icons.tune),
                tooltip: l10n.filtersTooltip,
                onPressed: () => showCatalogFilterSheet(
                  context,
                  title: l10n.filtersButton,
                  clearAllLabel: l10n.clearAllFilters,
                  applyLabel: l10n.applyFilters,
                  onClearAll: () => setActive(null),
                  builder: (_) => CurrentListQueryBuilder(
                    builder: (context, current) => _ActiveFacet(
                      value: schedulesActiveFacet(current),
                      onChanged: (v) => context.go(
                        current
                            .withFacet(_activeKey, _activeWire(v))
                            .copyWith(pageIndex: 0)
                            .toUri(analyticsSchedulesPath)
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
          child: CatalogListStateView<ScheduleRow>(
            state: rows.whenData((all) => schedulesPage(all, query)),
            isFiltered: active != null,
            emptyMessage: l10n.schedulesEmpty,
            clearFiltersLabel: l10n.clearFiltersButton,
            onClearFilters: () => setActive(null),
            retryLabel: l10n.retryButton,
            onRetry: () {
              ref.invalidate(savedViewsProvider);
              ref.invalidate(schedulesProvider);
            },
            onData: (page) => DataTableView<ScheduleRow>(
              key: const Key('schedules_table'),
              columns: [
                DataTableColumn.text(
                  label: l10n.schedulesColumnView,
                  size: ColumnSize.L,
                  // simplified: mbe-api#400 point 2
                  text: (r) =>
                      r.viewName ??
                      l10n.schedulesViewFallback('${r.schedule.viewId}'),
                ),
                // Only an administrator sees others' schedules.
                if (admin)
                  DataTableColumn.text(
                    label: l10n.savedViewsColumnOwner,
                    size: ColumnSize.S,
                    // simplified: mbe-api#400 point 2
                    text: (r) => r.isMine
                        ? l10n.savedViewsOwnerMe
                        : l10n.schedulesOwnerOther,
                  ),
                DataTableColumn.text(
                  label: l10n.schedulesColumnWhen,
                  text: (r) => scheduleWhenLabel(l10n, r.schedule),
                ),
                DataTableColumn.text(
                  label: l10n.schedulesColumnFormat,
                  size: ColumnSize.S,
                  text: (r) => scheduleFormatLabel(r.schedule.format),
                ),
                DataTableColumn(
                  label: l10n.schedulesColumnRecipients,
                  size: ColumnSize.S,
                  numeric: true,
                  cellBuilder: (context, r) {
                    final count = Text(
                      fmt.display.count(r.schedule.recipients.length),
                      key: Key('schedule_recipients_${r.schedule.id}'),
                    );
                    return r.schedule.recipients.isEmpty
                        ? count
                        : Tooltip(
                            message: r.schedule.recipients.join(', '),
                            child: count,
                          );
                  },
                ),
                DataTableColumn.timestamp(
                  label: l10n.schedulesColumnNextRun,
                  text: (r) => fmt.display.dateTime(r.schedule.nextRunAt),
                ),
                DataTableColumn(
                  label: l10n.schedulesColumnActive,
                  size: ColumnSize.S,
                  cellBuilder: (context, r) => r.isMine
                      ? _EnabledSwitch(row: r)
                      : StatusChip<bool>(
                          key: Key('schedule_status_${r.schedule.id}'),
                          value: r.schedule.enabled,
                          label: r.schedule.enabled
                              ? l10n.scheduleStateOn
                              : l10n.scheduleStateOff,
                          tone: r.schedule.enabled
                              ? StatusTone.success
                              : StatusTone.neutral,
                        ),
                ),
              ],
              rows: page.items,
              pagination: page,
              onPageChanged: (i) => go(query.copyWith(pageIndex: i)),
              // The owner's Edit icon; the row has no menu (research R16).
              rowActionsBuilder: (context, r) => buildCatalogRowActions(
                editTooltip: l10n.editActionTooltip,
                editKey: Key('schedule_edit_${r.schedule.id}'),
                onEdit: r.isMine
                    ? () => showScheduleDialog(
                        context,
                        viewId: r.schedule.viewId,
                        viewName: r.viewName ?? '',
                        viewKind: r.viewKind,
                        schedule: r.schedule,
                      )
                    : null,
              ),
              onRowTap: (r) =>
                  context.push(analyticsSchedulePath(r.schedule.id)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Pauses or resumes one of the caller's schedules: sends `enabled` alone.
class _EnabledSwitch extends ConsumerStatefulWidget {
  const _EnabledSwitch({required this.row});

  final ScheduleRow row;

  @override
  ConsumerState<_EnabledSwitch> createState() => _EnabledSwitchState();
}

class _EnabledSwitchState extends ConsumerState<_EnabledSwitch> {
  bool _busy = false;

  Future<void> _set(bool enabled) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(schedulesProvider.notifier)
          .edit(widget.row.schedule.id, ScheduleChanges(enabled: enabled));
    } on AppError catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e is NotFoundError ? l10n.scheduleGone : l10n.scheduleSaveFailed,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.row.schedule;
    return Switch(
      key: Key('schedule_enabled_${s.id}'),
      value: s.enabled,
      onChanged: _busy ? null : _set,
    );
  }
}

/// The sheet's one facet, Activo: Todos, Activos, Pausados.
class _ActiveFacet extends StatelessWidget {
  const _ActiveFacet({required this.value, required this.onChanged});

  final bool? value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    ChoiceChip chip(String k, String label, bool? v) => ChoiceChip(
      key: Key('schedules_active_$k'),
      label: Text(label),
      selected: value == v,
      onSelected: (s) => onChanged(s ? v : null),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.sm,
      children: [
        Text(l10n.schedulesActiveFacet, style: theme.textTheme.titleSmall),
        Wrap(
          key: const Key('schedules_enabled_facet'),
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            chip('all', l10n.schedulesActiveAll, null),
            chip('yes', l10n.schedulesActiveOn, true),
            chip('no', l10n.schedulesActiveOff, false),
          ],
        ),
      ],
    );
  }
}
