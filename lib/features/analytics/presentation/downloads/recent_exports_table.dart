import 'dart:async';

import 'package:data_table_2/data_table_2.dart' show ColumnSize;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/core/widgets/status_chip.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_tracker.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Exportaciones recientes (spec 089 US5, FR-012): the exports this session
/// started, from any screen, newest first, each with its file name, rows,
/// status and available-until time, and Descargar (ready) or Repetir
/// (expired or failed).
// simplified: this session's jobs only (085's tracker); switch to
// GET /analytics/exports when mbe-api lists the caller's exports
// (mictlanix/mbe-api#394).
class RecentExportsTable extends ConsumerWidget {
  const RecentExportsTable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final jobs = ref.watch(exportTrackerProvider).values.toList()
      ..sort((a, b) => b.id.compareTo(a.id));
    if (jobs.isEmpty) {
      final theme = Theme.of(context);
      // The table's inset, its theme margin (#620).
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.cardPadding),
        child: Text(
          l10n.analyticsDownloadsRecentEmpty,
          key: const Key('downloads_recent_empty'),
          style: theme.textTheme.bodyMedium,
        ),
      );
    }
    final now = DateTime.now();
    return DataTableView<ExportJob>(
      key: const Key('downloads_recent_table'),
      shrinkWrap: true,
      columns: [
        DataTableColumn<ExportJob>.text(
          label: l10n.analyticsDownloadsColFile,
          size: ColumnSize.L,
          text: (j) => j.filename,
        ),
        DataTableColumn<ExportJob>.fitted(
          label: l10n.analyticsDownloadsColRows,
          numeric: true,
          fitText: (j) => _rows(fmt, j),
          cellBuilder: (context, j) => Text(_rows(fmt, j)),
        ),
        DataTableColumn<ExportJob>(
          label: l10n.analyticsDownloadsColStatus,
          size: ColumnSize.S,
          cellBuilder: (context, j) {
            final status = exportDisplayStatus(j, now);
            return StatusChip<ExportDisplayStatus>(
              key: Key('downloads_recent_status_${j.id}'),
              value: status,
              label: exportDisplayStatusLabel(l10n, status),
              tone: switch (status) {
                ExportDisplayStatus.preparing => StatusTone.info,
                ExportDisplayStatus.ready => StatusTone.success,
                ExportDisplayStatus.expired => StatusTone.neutral,
                ExportDisplayStatus.failed => StatusTone.error,
              },
            );
          },
        ),
        DataTableColumn<ExportJob>.timestamp(
          label: l10n.analyticsDownloadsColUntil,
          text: (j) => fmt.display.dateTime(j.expiryTime?.toLocal()),
        ),
        DataTableColumn<ExportJob>(
          label: '',
          size: ColumnSize.S,
          cellBuilder: (context, j) => _JobAction(job: j, now: now),
        ),
      ],
      rows: jobs,
    );
  }
}

String _rows(AppFormatters fmt, ExportJob j) => switch (j.rowCount) {
  final n? => fmt.display.count(n),
  null => emptyValuePlaceholder,
};

/// The status's label in Exportaciones recientes.
String exportDisplayStatusLabel(
  AppLocalizations l10n,
  ExportDisplayStatus status,
) => switch (status) {
  ExportDisplayStatus.preparing => l10n.analyticsExportStatusPreparing,
  ExportDisplayStatus.ready => l10n.analyticsExportStatusReady,
  ExportDisplayStatus.expired => l10n.analyticsExportStatusExpired,
  ExportDisplayStatus.failed => l10n.analyticsExportStatusFailed,
};

/// Descargar for a ready job; Repetir for an expired or failed one whose
/// source the tracker still knows; nothing while it is being prepared.
class _JobAction extends ConsumerWidget {
  const _JobAction({required this.job, required this.now});

  final ExportJob job;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tracker = ref.read(exportTrackerProvider.notifier);
    switch (exportDisplayStatus(job, now)) {
      case ExportDisplayStatus.preparing:
        return const SizedBox.shrink();
      case ExportDisplayStatus.ready:
        return TextButton(
          key: Key('downloads_recent_download_${job.id}'),
          onPressed: () => unawaited(
            _run(context, ref, () async {
              if (await tracker.download(job.id)) {
                return l10n.analyticsExportSaved;
              }
              return null;
            }),
          ),
          child: Text(l10n.analyticsExportDownload),
        );
      case ExportDisplayStatus.expired || ExportDisplayStatus.failed:
        final source = tracker.sourceOf(job.id);
        if (source == null) return const SizedBox.shrink();
        return TextButton(
          key: Key('downloads_recent_repeat_${job.id}'),
          onPressed: () => unawaited(
            _run(
              context,
              ref,
              () => startCsvExport(
                ref,
                source: source,
                title: job.title,
                format: job.format,
                l10n: l10n,
              ),
            ),
          ),
          child: Text(l10n.analyticsDownloadsRepeat),
        );
    }
  }
}

/// Runs [action] and shows its message, or the localized message for a
/// refusal's code.
Future<void> _run(
  BuildContext context,
  WidgetRef ref,
  Future<String?> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  try {
    final message = await action();
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  } on AppError catch (e) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          e.userMessage(l10n, ref.read(formattersProvider)) ??
              l10n.analyticsExportFailed,
        ),
      ),
    );
  }
}

/// Starts [source]'s export in [format] and registers it with the tracker
/// (spec 089 research R7). A ready answer is saved at once and answers
/// "Archivo guardado."; a pending one answers that it is being prepared and
/// will appear under Exportaciones recientes. Throws `AppError`.
Future<String?> startCsvExport(
  WidgetRef ref, {
  required ExportSource source,
  required String title,
  required AppLocalizations l10n,
  ExportFormat format = ExportFormat.csv,
}) async {
  final tracker = ref.read(exportTrackerProvider.notifier);
  final created = await ref
      .read(analyticsRepositoryProvider)
      .createExport(source, format);
  final job = created.copyWith(
    title: title,
    filename: source.fileName(
      title: title,
      format: format,
      today: ref.read(analyticsTodayProvider),
    ),
  );
  tracker.start(job, source: source);
  if (job.status == ExportJobStatus.ready) {
    return await tracker.download(job.id) ? l10n.analyticsExportSaved : null;
  }
  return l10n.analyticsDownloadsPreparing;
}
