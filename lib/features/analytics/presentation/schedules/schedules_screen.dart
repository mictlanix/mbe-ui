import 'dart:math' as math;

import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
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
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_history_screen.dart'
    show SendOutcomeChip, sendOutcomeColumnWidth, sendReasonLabel;
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The schedules list's page size (constitution §VI).
const kSchedulesPageSize = 20;

const _activeKey = 'active';

/// Stands for any time when "Cuándo" is measured.
const _widestTime = '00:00';

/// A Material 3 [Switch] with its padding.
const _switchWidth = 60.0;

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
                onPressed: () => showCatalogFilterSheet<ListQuery>(
                  context,
                  title: l10n.filtersButton,
                  clearAllLabel: l10n.clearAllFilters,
                  applyLabel: l10n.applyFilters,
                  initial: query.copyWith(pageIndex: 0),
                  cleared: query
                      .withFacet(_activeKey, null)
                      .copyWith(pageIndex: 0),
                  onApply: go,
                  builder: (draft, onChanged) => _ActiveFacet(
                    value: schedulesActiveFacet(draft),
                    onChanged: (v) =>
                        onChanged(draft.withFacet(_activeKey, _activeWire(v))),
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
                  text: (r) => r.schedule.viewName,
                ),
                // Only an administrator sees others' schedules.
                if (admin)
                  DataTableColumn.text(
                    label: l10n.savedViewsColumnOwner,
                    // The heading and the names whole, up to a quarter of a
                    // wide screen (#644).
                    fixedWidth: math.max(
                      textColumnWidth(context, [
                        l10n.savedViewsColumnOwner,
                      ], style: tableHeadingStyle(context)),
                      nameColumnMinWidth(context, [
                        for (final r in page.items) _ownerLabel(l10n, r),
                      ]),
                    ),
                    text: (r) => _ownerLabel(l10n, r),
                  ),
                DataTableColumn(
                  label: l10n.schedulesColumnWhen,
                  // Fits any daily or monthly send whole; a weekly one with
                  // many days cuts its days, never its time (#567).
                  fixedWidth: textColumnWidth(context, [
                    l10n.schedulesWhenDaily(_widestTime),
                    l10n.schedulesWhenMonthly('30', _widestTime),
                  ]),
                  cellBuilder: (context, r) => _WhenCell(r.schedule),
                ),
                DataTableColumn.text(
                  label: l10n.schedulesColumnFormat,
                  size: ColumnSize.S,
                  text: (r) => scheduleFormatLabel(r.schedule.format),
                ),
                DataTableColumn(
                  label: l10n.schedulesColumnRecipients,
                  fixedWidth: textColumnWidth(context, [
                    l10n.schedulesColumnRecipients,
                  ], style: tableHeadingStyle(context)),
                  numeric: true,
                  cellBuilder: (context, r) {
                    final recipients = r.schedule.recipients;
                    // Without recipients the owner alone receives it.
                    return Tooltip(
                      message: recipients.isEmpty
                          ? l10n.schedulesRecipientsOwner(_ownerLabel(l10n, r))
                          : recipients.join(', '),
                      child: Text(
                        fmt.display.count(
                          recipients.isEmpty ? 1 : recipients.length,
                        ),
                        key: Key('schedule_recipients_${r.schedule.id}'),
                      ),
                    );
                  },
                ),
                DataTableColumn.timestamp(
                  label: l10n.schedulesColumnNextRun,
                  text: (r) => scheduleNextRunLabel(fmt, r.schedule),
                ),
                // The result of the last send; its date and a failure's reason
                // are in the tooltip, and the row opens the history.
                DataTableColumn(
                  label: l10n.schedulesColumnLastSend,
                  fixedWidth: sendOutcomeColumnWidth(context),
                  cellBuilder: (context, r) {
                    final last = r.schedule.lastSend;
                    if (last == null) return const Text(emptyValuePlaceholder);
                    return Tooltip(
                      message: [
                        fmt.display.dateTime(last.occurrence),
                        if (last.code != null)
                          sendReasonLabel(l10n, fmt, last.code),
                      ].join('\n'),
                      child: SendOutcomeChip(
                        key: Key('schedule_last_${r.schedule.id}'),
                        outcome: last.outcome,
                      ),
                    );
                  },
                ),
                DataTableColumn(
                  label: l10n.schedulesColumnActive,
                  // Only an administrator sees others' schedules, whose state
                  // is a chip; a switch needs less, so the row's Edit icon
                  // stays in view at 1280 px (#567).
                  fixedWidth: admin
                      ? statusColumnWidth(context, [
                          l10n.scheduleStateOn,
                          l10n.scheduleStateOff,
                        ])
                      : _switchWidth + textColumnWidth(context, const []),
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
                        viewName: r.schedule.viewName,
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

/// "Cuándo" in the row: whole, or with only the days of a weekly send cut.
class _WhenCell extends StatelessWidget {
  const _WhenCell(this.schedule);

  final Schedule schedule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = scheduleWhenLabel(l10n, schedule);
    if (schedule.cadence != ScheduleCadence.weekly) {
      return Tooltip(message: label, child: Text(label));
    }
    final (:days, :time) = scheduleWeeklyParts(l10n, schedule);
    return Tooltip(
      message: label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(days)),
          Text(time),
        ],
      ),
    );
  }
}

/// "Yo", or the owner's name, or their user id without one.
String _ownerLabel(AppLocalizations l10n, ScheduleRow r) => r.isMine
    ? l10n.savedViewsOwnerMe
    : r.schedule.ownerName ?? r.schedule.owner;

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
