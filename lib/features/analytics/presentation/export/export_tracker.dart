import 'dart:async';

import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';
import 'package:mbe_ui/core/files/file_saver.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/notifications/app_messenger.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

part 'export_tracker.g.dart';

/// Polls every 2 s for the first 20 s, then every 5 s (research R14).
const kExportFastPoll = Duration(seconds: 2);
const kExportFastPhase = Duration(seconds: 20);
const kExportSlowPoll = Duration(seconds: 5);

/// After this long the server reads a running job as failed, so polling
/// stops and the job is marked failed here too.
const kExportPollLimit = Duration(minutes: 10);

/// How long the "file ready" notice stays (contracts/ui-contract.md).
const kExportNoticeDuration = Duration(seconds: 10);

/// The exports this session started, by id (spec 085 US4, research R14).
///
/// A job still pending or running is polled until it is ready, failed, gone
/// (404/410: removed as expired) or [kExportPollLimit] passes. When it ends
/// with no export dialog open for it, a `SnackBar` through
/// [appMessengerKeyProvider] says so (FR-025a). Signing out or in again
/// cancels every timer and forgets every job.
@Riverpod(keepAlive: true)
class ExportTracker extends _$ExportTracker {
  final _timers = <int, Timer>{};
  final _openDialogs = <int>{};
  final _sources = <ExportSource, int>{};

  /// Every job's source, kept after [detach] so Descargas CSV can repeat a
  /// downloaded job once it expires (spec 089 research R7).
  final _jobSources = <int, ExportSource>{};

  @override
  Map<int, ExportJob> build() {
    ref.watch(sessionKeyProvider);
    _reset();
    ref.onDispose(_reset);
    return const {};
  }

  void _reset() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _openDialogs.clear();
    _sources.clear();
    _jobSources.clear();
  }

  /// Registers [job], started from [source] if given, and polls it while it
  /// is pending or running.
  void start(ExportJob job, {ExportSource? source}) {
    if (source != null) {
      _sources[source] = job.id;
      _jobSources[job.id] = source;
    }
    state = {...state, job.id: job};
    if (_inProgress(job)) _schedule(job.id, Duration.zero);
  }

  /// The job last started from [source], while the tracker still has it.
  ExportJob? jobFor(ExportSource source) {
    final id = _sources[source];
    return id == null ? null : state[id];
  }

  /// The source job [jobId] was started from, so Repetir can start it
  /// again; null for an unknown job or one started without a source.
  ExportSource? sourceOf(int jobId) => _jobSources[jobId];

  /// Forgets that [source] started a job, so its dialog starts afresh.
  void detach(ExportSource source) => _sources.remove(source);

  /// An export dialog shows job [id]: no notice while it is open.
  void dialogOpened(int id) => _openDialogs.add(id);

  void dialogClosed(int id) => _openDialogs.remove(id);

  /// Downloads job [id] and saves it under its file name. Answers whether a
  /// file was saved (`false`: the user cancelled the save dialog); a saved
  /// job is marked downloaded, so no later notice repeats. Throws `AppError`.
  Future<bool> download(int id) async {
    final job = state[id];
    if (job == null) return false;
    final bytes = await ref
        .read(analyticsRepositoryProvider)
        .downloadExport(id);
    final saved = await ref
        .read(fileSaverProvider)
        .save(bytes: bytes, filename: job.filename);
    if (!ref.mounted) return saved;
    final current = state[id];
    if (saved && current != null) {
      state = {...state, id: current.copyWith(downloaded: true)};
    }
    return saved;
  }

  static bool _inProgress(ExportJob job) =>
      job.status == ExportJobStatus.pending ||
      job.status == ExportJobStatus.running;

  void _schedule(int id, Duration elapsed) {
    final delay = elapsed < kExportFastPhase
        ? kExportFastPoll
        : kExportSlowPoll;
    _timers[id] = Timer(delay, () => _poll(id, elapsed + delay));
  }

  Future<void> _poll(int id, Duration elapsed) async {
    _timers.remove(id);
    final known = state[id];
    if (known == null) return;
    final ExportJob fresh;
    try {
      final answer = await ref
          .read(analyticsRepositoryProvider)
          .exportStatus(id);
      // The status call has no title or file name: keep ours.
      fresh = answer.copyWith(title: known.title, filename: known.filename);
    } on AppError catch (e) {
      if (!ref.mounted || !state.containsKey(id)) return;
      if (e is NotFoundError || (e is ServerError && e.statusCode == 410)) {
        _remove(id);
        return;
      }
      // Any other failure (a dropped connection) is retried on the cadence.
      _continue(known, elapsed);
      return;
    }
    // Signed out, or a new session, while the call was in flight.
    if (!ref.mounted || !state.containsKey(id)) return;
    state = {...state, id: fresh};
    if (_inProgress(fresh)) {
      _continue(fresh, elapsed);
    } else {
      _notify(fresh);
    }
  }

  /// Polls again, or gives up as failed once [kExportPollLimit] has passed.
  void _continue(ExportJob job, Duration elapsed) {
    if (elapsed < kExportPollLimit) {
      _schedule(job.id, elapsed);
      return;
    }
    final failed = job.copyWith(status: ExportJobStatus.failed);
    state = {...state, job.id: failed};
    _notify(failed);
  }

  void _remove(int id) {
    _sources.removeWhere((_, jobId) => jobId == id);
    _jobSources.remove(id);
    state = {...state}..remove(id);
  }

  void _notify(ExportJob job) {
    if (_openDialogs.contains(job.id) || job.downloaded) return;
    final messenger = ref.read(appMessengerKeyProvider).currentState;
    if (messenger == null) return;
    final l10n = AppLocalizations.of(messenger.context);
    if (l10n == null) return;
    final key = Key('analytics_export_notice_${job.id}');
    messenger.showSnackBar(
      job.status == ExportJobStatus.ready
          ? SnackBar(
              key: key,
              content: Text(l10n.analyticsExportNoticeReady(job.title)),
              duration: kExportNoticeDuration,
              // A SnackBar with an action otherwise stays until dismissed.
              persist: false,
              action: SnackBarAction(
                key: const Key('analytics_export_notice_download'),
                label: l10n.analyticsExportDownload,
                onPressed: () => unawaited(_downloadFromNotice(job.id)),
              ),
            )
          : SnackBar(
              key: key,
              content: Text(l10n.analyticsExportNoticeFailed(job.title)),
            ),
    );
  }

  /// The notice's action. A failure says so through the same messenger, in
  /// the user's language from the error's code.
  Future<void> _downloadFromNotice(int id) async {
    final messenger = ref.read(appMessengerKeyProvider).currentState;
    final l10n = messenger == null
        ? null
        : AppLocalizations.of(messenger.context);
    try {
      await download(id);
    } on AppError catch (e) {
      if (!ref.mounted) return;
      final job = state[id];
      if (messenger == null || l10n == null || job == null) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.userMessage(l10n, ref.read(formattersProvider)) ??
                l10n.analyticsExportNoticeFailed(job.title),
          ),
        ),
      );
    }
  }
}
