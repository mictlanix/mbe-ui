import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/compact_field.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/core/widgets/record_back_button.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/core/widgets/status_chip.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_value_format.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A send's reason in the user's language: the shared e-mail codes read as
/// a send's outcome (their app-wide text speaks to a contact picker), any
/// other code through `localizeProblem`.
String sendReasonLabel(AppLocalizations l10n, AppFormatters fmt, String? code) {
  if (code == null) return '';
  switch (code) {
    case 'email.no_recipients':
      return l10n.scheduleReasonNoRecipients;
    case 'email.too_many_recipients':
      return l10n.scheduleReasonTooManyRecipients;
  }
  final problem = ApiProblem.fromBody({'code': code});
  return (problem == null ? null : localizeProblem(problem, l10n, fmt)) ??
      l10n.scheduleReasonUnknown;
}

/// `/analytics/schedules/:scheduleId` (spec 092 US5): the schedule's facts
/// and its sends, newest first, paged by the server.
class ScheduleHistoryScreen extends ConsumerWidget {
  const ScheduleHistoryScreen({
    super.key,
    required this.scheduleId,
    required this.query,
  });

  final int scheduleId;
  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final rows = ref.watch(scheduleRowsProvider);
    final row = rows.value
        ?.where((r) => r.schedule.id == scheduleId)
        .firstOrNull;

    // The shell draws the title; the facts name the view (#641).
    const back = RecordBackButton(fallback: analyticsSchedulesPath);
    final Widget body;
    if (rows.hasError) {
      body = ListFailedView(
        error: toAppError(rows.error),
        retryLabel: l10n.retryButton,
        onRetry: () => ref.invalidate(schedulesProvider),
      );
    } else if (!rows.hasValue) {
      body = const Center(child: CircularProgressIndicator());
    } else if (row == null) {
      body = Center(
        child: Text(l10n.scheduleGone, key: const Key('schedule_history_gone')),
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.fieldGapVertical,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: spacing.sm,
              right: spacing.cardPadding,
              top: spacing.sm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: spacing.sm,
              children: [
                back,
                Expanded(child: _Header(row: row)),
              ],
            ),
          ),
          Expanded(
            child: _Sends(scheduleId: scheduleId, query: query),
          ),
        ],
      );
    }
    if (row != null && !rows.hasError) return body;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: spacing.sm, top: spacing.sm),
          child: back,
        ),
        Expanded(child: Center(child: body)),
      ],
    );
  }
}

/// The facts, and for the owner Eliminar (leading) and Editar (trailing).
class _Header extends ConsumerWidget {
  const _Header({required this.row});

  final ScheduleRow row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final fmt = ref.watch(formattersProvider);
    final s = row.schedule;
    final facts = FactStripRow(
      key: const Key('schedule_history_facts'),
      facts: [
        CompactField(label: l10n.schedulesColumnView, child: Text(s.viewName)),
        CompactField(
          label: l10n.schedulesColumnWhen,
          child: Text(scheduleWhenLabel(l10n, s)),
        ),
        CompactField(
          label: l10n.schedulesColumnFormat,
          child: Text(scheduleFormatLabel(s.format)),
        ),
        CompactField(
          label: l10n.schedulesColumnNextRun,
          child: Text(scheduleNextRunLabel(fmt, s)),
        ),
        CompactField(
          label: l10n.schedulesColumnActive,
          child: Text(s.enabled ? l10n.scheduleStateOn : l10n.scheduleStateOff),
        ),
      ],
      trailing: const SizedBox.shrink(),
    );
    if (!row.isMine) return facts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sm,
      children: [
        facts,
        Row(
          children: [
            TextButton.icon(
              key: const Key('schedule_delete'),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.deleteButton),
              onPressed: () => _delete(context, ref),
            ),
            const Spacer(),
            OutlinedButton.icon(
              key: const Key('schedule_history_edit'),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.editButton),
              onPressed: () => showScheduleDialog(
                context,
                viewId: s.viewId,
                viewName: s.viewName,
                viewKind: row.viewKind,
                schedule: s,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final confirmed = await showResponsiveDialog<bool>(
      context,
      builder: (dialogContext) => ResponsiveDialog(
        key: const Key('delete_schedule_dialog'),
        title: l10n.scheduleDeleteTitle,
        compactActionBelow: true,
        primaryAction: ResponsiveDialogAction(
          key: const Key('delete_schedule_confirm'),
          label: l10n.deleteButton,
          destructive: true,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
        secondaryAction: ResponsiveDialogAction(
          key: const Key('delete_schedule_cancel'),
          label: l10n.cancelButton,
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        body: Text(l10n.scheduleDeleteBody(row.schedule.viewName)),
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(schedulesProvider.notifier).remove(row.schedule.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.scheduleDeleted)));
      router.go(analyticsSchedulesPath);
    } on AppError catch (e) {
      if (e is NotFoundError) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.scheduleGone)));
        router.go(analyticsSchedulesPath);
        return;
      }
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.scheduleDeleteFailed)),
      );
    }
  }
}

/// The paged sends table.
class _Sends extends ConsumerWidget {
  const _Sends({required this.scheduleId, required this.query});

  final int scheduleId;
  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final page = ref.watch(scheduleSendsProvider(scheduleId, query.pageIndex));
    String names(List<String> ids) => ids.isEmpty ? '—' : ids.join(', ');

    return CatalogListStateView<ScheduleSend>(
      state: page.whenData(
        (p) => CatalogPage(
          items: p.items,
          total: p.total,
          pageIndex: query.pageIndex,
          pageSize: kSendsPageSize,
        ),
      ),
      isFiltered: false,
      emptyMessage: l10n.scheduleHistoryEmpty,
      clearFiltersLabel: l10n.clearFiltersButton,
      onClearFilters: () {},
      retryLabel: l10n.retryButton,
      onRetry: () =>
          ref.invalidate(scheduleSendsProvider(scheduleId, query.pageIndex)),
      onData: (p) => DataTableView<ScheduleSend>(
        key: const Key('schedule_history_table'),
        columns: [
          DataTableColumn.timestamp(
            label: l10n.scheduleHistoryColumnDate,
            text: (s) => fmt.display.dateTime(s.occurrence),
          ),
          DataTableColumn(
            label: l10n.scheduleHistoryColumnOutcome,
            fixedWidth: sendOutcomeColumnWidth(context),
            cellBuilder: (context, s) => SendOutcomeChip(
              key: Key('send_outcome_${s.id}'),
              outcome: s.outcome,
            ),
          ),
          DataTableColumn.text(
            label: l10n.scheduleHistoryColumnSentTo,
            text: (s) => names(s.sentTo),
          ),
          DataTableColumn.text(
            label: l10n.scheduleHistoryColumnDropped,
            size: ColumnSize.S,
            text: (s) => names(s.dropped),
          ),
          DataTableColumn.text(
            label: l10n.scheduleHistoryColumnSize,
            size: ColumnSize.S,
            numeric: true,
            text: (s) =>
                s.size == null ? '—' : formatFileSize(l10n, fmt, s.size!),
          ),
          DataTableColumn.text(
            label: l10n.scheduleHistoryColumnRows,
            size: ColumnSize.S,
            numeric: true,
            text: (s) =>
                s.rowCount == null ? '—' : fmt.display.count(s.rowCount!),
          ),
          DataTableColumn.text(
            label: l10n.scheduleHistoryColumnReason,
            size: ColumnSize.L,
            text: (s) => sendReasonLabel(l10n, fmt, s.code),
          ),
        ],
        rows: p.items,
        pagination: p,
        onPageChanged: (i) => context.go(
          query
              .copyWith(pageIndex: i)
              .toUri(analyticsSchedulePath(scheduleId))
              .toString(),
        ),
      ),
    );
  }
}

/// Enviado, Falló, Omitido, En curso. A send the server left running over
/// 10 minutes already arrives as failed.
class SendOutcomeChip extends StatelessWidget {
  const SendOutcomeChip({super.key, required this.outcome});

  final SendOutcomeKind outcome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StatusChip<SendOutcomeKind>(
      value: outcome,
      label: _outcomeLabel(l10n, outcome),
      tone: switch (outcome) {
        SendOutcomeKind.sent => StatusTone.success,
        SendOutcomeKind.failed => StatusTone.error,
        SendOutcomeKind.skipped => StatusTone.neutral,
        SendOutcomeKind.running => StatusTone.info,
      },
    );
  }
}

String _outcomeLabel(AppLocalizations l10n, SendOutcomeKind outcome) =>
    switch (outcome) {
      SendOutcomeKind.sent => l10n.scheduleOutcomeSent,
      SendOutcomeKind.failed => l10n.scheduleOutcomeFailed,
      SendOutcomeKind.skipped => l10n.scheduleOutcomeSkipped,
      SendOutcomeKind.running => l10n.scheduleOutcomeRunning,
    };

/// The width of a column of [SendOutcomeChip]s: no outcome is ever cut.
double sendOutcomeColumnWidth(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return statusColumnWidth(context, [
    for (final outcome in SendOutcomeKind.values) _outcomeLabel(l10n, outcome),
  ]);
}
