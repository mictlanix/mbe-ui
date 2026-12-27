import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_tracker.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// A PDF export holds at most this many rows (research R14); the server's
/// `analytics.pdf_too_large` says the same.
const kExportPdfMaxRows = 2000;

/// Opens the export dialog for [source] (spec 085 US4, 086 R15,
/// contracts/ui-contract.md "Dialog: Exportar"): a drill-down's list or an
/// Explorar result. [title] names the dialog and the notices (and a
/// drill-down's file); [total] is the row count and [scope] the scope line.
/// PDF is refused above [kExportPdfMaxRows] rows.
Future<void> showAnalyticsExportDialog(
  BuildContext context, {
  required ExportSource source,
  required String title,
  required int total,
  required String scope,
}) => showResponsiveDialog<void>(
  context,
  builder: (_) => AnalyticsExportDialog(
    source: source,
    title: title,
    total: total,
    scope: scope,
  ),
);

/// Choose a format, then preparing, ready or failed. The job lives in
/// [exportTrackerProvider], so closing and reopening the dialog from the
/// same source shows its current state.
class AnalyticsExportDialog extends ConsumerStatefulWidget {
  const AnalyticsExportDialog({
    super.key,
    required this.source,
    required this.title,
    required this.total,
    required this.scope,
  });

  final ExportSource source;
  final String title;
  final int total;
  final String scope;

  @override
  ConsumerState<AnalyticsExportDialog> createState() =>
      _AnalyticsExportDialogState();
}

class _AnalyticsExportDialogState extends ConsumerState<AnalyticsExportDialog> {
  late final ExportTracker _tracker;
  ExportFormat _format = ExportFormat.xlsx;
  bool _busy = false;
  AppError? _error;
  int? _openJobId;

  ExportSource get _source => widget.source;

  bool get _pdfOverLimit =>
      _format == ExportFormat.pdf && widget.total > kExportPdfMaxRows;

  @override
  void initState() {
    super.initState();
    _tracker = ref.read(exportTrackerProvider.notifier);
  }

  @override
  void dispose() {
    final id = _openJobId;
    if (id != null) _tracker.dialogClosed(id);
    super.dispose();
  }

  /// Tells the tracker this dialog shows job [id], so it shows no notice.
  void _watching(int id) {
    if (_openJobId == id) return;
    final previous = _openJobId;
    if (previous != null) _tracker.dialogClosed(previous);
    _tracker.dialogOpened(id);
    _openJobId = id;
  }

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final source = _source;
      final created = await ref
          .read(analyticsRepositoryProvider)
          .createExport(source, _format);
      final job = created.copyWith(
        title: widget.title,
        filename: source.fileName(
          title: widget.title,
          format: _format,
          today: ref.read(analyticsTodayProvider),
        ),
      );
      if (!mounted) return;
      _watching(job.id);
      _tracker.start(job, source: source);
      // A small export is ready at once: download it without another tap
      // (FR-023, story 4 scenario 1).
      if (job.status == ExportJobStatus.ready) {
        if (await _tracker.download(job.id)) {
          _tracker.detach(source);
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.analyticsExportSaved)),
          );
          navigator.pop();
        }
      }
    } on AppError catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _download(ExportJob job) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // A cancelled save dialog says nothing and leaves this one open.
      if (await _tracker.download(job.id)) {
        _tracker.detach(_source);
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.analyticsExportSaved)),
        );
        navigator.pop();
      }
    } on AppError catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _again() {
    _tracker.detach(_source);
    setState(() => _error = null);
  }

  String _formatLabel(AppLocalizations l10n, ExportFormat f) => switch (f) {
    ExportFormat.xlsx => l10n.analyticsExportFormatXlsx,
    ExportFormat.pdf => l10n.analyticsExportFormatPdf,
    ExportFormat.csv => l10n.analyticsExportFormatCsv,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final close = MaterialLocalizations.of(context).closeButtonLabel;
    ref.watch(exportTrackerProvider);
    final job = _tracker.jobFor(_source);
    if (job != null) _watching(job.id);

    final ResponsiveDialogAction primary;
    final ResponsiveDialogAction? secondary;
    final Widget body;
    final error = _error;
    void pop() => Navigator.of(context).maybePop();

    if (error != null || job?.status == ExportJobStatus.failed) {
      body = _Failed(error: error);
      primary = ResponsiveDialogAction(
        key: const Key('analytics_export_again'),
        label: l10n.analyticsExportAgain,
        onPressed: _again,
      );
      secondary = ResponsiveDialogAction(label: close, onPressed: pop);
    } else if (job == null) {
      body = _choose(l10n);
      primary = ResponsiveDialogAction(
        key: const Key('analytics_export_confirm'),
        label: l10n.analyticsExport,
        busy: _busy,
        onPressed: _pdfOverLimit ? null : _confirm,
      );
      secondary = ResponsiveDialogAction(
        label: l10n.cancelButton,
        onPressed: pop,
      );
    } else if (job.status == ExportJobStatus.ready) {
      body = _Ready(job: job);
      primary = ResponsiveDialogAction(
        key: const Key('analytics_export_download'),
        label: l10n.analyticsExportDownload,
        busy: _busy,
        onPressed: () => _download(job),
      );
      secondary = ResponsiveDialogAction(label: close, onPressed: pop);
    } else {
      body = _Preparing(format: _formatLabel(l10n, job.format));
      primary = ResponsiveDialogAction(
        key: const Key('analytics_export_close'),
        label: close,
        onPressed: pop,
      );
      secondary = null;
    }

    return ResponsiveDialog(
      title: l10n.analyticsExportTitle(widget.title),
      primaryAction: primary,
      secondaryAction: secondary,
      body: body,
    );
  }

  Widget _choose(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final d = ref.watch(formattersProvider).display;
    return Column(
      key: const Key('analytics_export_choose'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        Text(switch (widget.source) {
          DetailExportSource(:final query) => l10n.analyticsExportSummary(
            d.count(widget.total),
            detailRowNoun(query.kind, query.flag),
            widget.scope,
          ),
          QueryExportSource() ||
          KardexExportSource() ||
          CustomerExportSource() => l10n.analyticsExportQuerySummary(
            d.count(widget.total),
            widget.scope,
          ),
        }),
        Text(l10n.analyticsExportFormat, style: theme.textTheme.titleSmall),
        Wrap(
          spacing: spacing.xs,
          runSpacing: spacing.xs,
          children: [
            for (final f in ExportFormat.values)
              ChoiceChip(
                key: Key('analytics_export_format_${f.name}'),
                label: Text(_formatLabel(l10n, f)),
                selected: _format == f,
                onSelected: _busy ? null : (_) => setState(() => _format = f),
              ),
          ],
        ),
        if (_pdfOverLimit)
          InfoBanner(
            key: const Key('analytics_export_pdf_limit'),
            message: l10n.analyticsExportPdfLimit(
              d.count(widget.total),
              d.count(kExportPdfMaxRows),
            ),
          ),
      ],
    );
  }
}

class _Preparing extends StatelessWidget {
  const _Preparing({required this.format});

  final String format;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    return Column(
      key: const Key('analytics_export_preparing'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        Text(l10n.analyticsExportPreparing(format)),
        const LinearProgressIndicator(),
        Text(l10n.analyticsExportPreparingHint),
      ],
    );
  }
}

class _Ready extends ConsumerWidget {
  const _Ready({required this.job});

  final ExportJob job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final d = ref.watch(formattersProvider).display;
    final rows = job.rowCount;
    final expiry = job.expiryTime;
    return Column(
      key: const Key('analytics_export_ready'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.xs,
      children: [
        if (rows != null) Text(l10n.analyticsExportReady(d.count(rows))),
        if (expiry != null)
          Text(
            l10n.analyticsExportAvailableUntil(d.dateTime(expiry.toLocal())),
          ),
      ],
    );
  }
}

/// The job failed, or a call was refused: the text comes from the error's
/// code (§III), else the generic failure.
class _Failed extends ConsumerWidget {
  const _Failed({required this.error});

  final AppError? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    return InfoBanner(
      key: const Key('analytics_export_failed'),
      message: error?.localizedMessage(l10n, fmt) ?? l10n.analyticsExportFailed,
    );
  }
}
