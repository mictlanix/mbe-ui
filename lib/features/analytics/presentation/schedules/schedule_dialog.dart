import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/errors/localize_problem.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/form_error_banner.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/views/user_chips_field.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Opens the schedule editor: a new schedule on view [viewId] when
/// [schedule] is null, else an edit of it. Returns the saved schedule, or
/// null when cancelled.
Future<Schedule?> showScheduleDialog(
  BuildContext context, {
  required int viewId,
  required String viewName,
  required SavedViewKind? viewKind,
  Schedule? schedule,
}) => showResponsiveDialog<Schedule>(
  context,
  builder: (_) => ScheduleDialog(
    viewId: viewId,
    viewName: viewName,
    viewKind: viewKind,
    schedule: schedule,
  ),
);

/// Programar envío / Editar envío (spec 092 US4, contracts/ui-contract.md).
class ScheduleDialog extends ConsumerStatefulWidget {
  const ScheduleDialog({
    super.key,
    required this.viewId,
    required this.viewName,
    required this.viewKind,
    this.schedule,
  });

  final int viewId;
  final String viewName;
  final SavedViewKind? viewKind;
  final Schedule? schedule;

  @override
  ConsumerState<ScheduleDialog> createState() => _ScheduleDialogState();
}

class _ScheduleDialogState extends ConsumerState<ScheduleDialog> {
  late ScheduleDraft _draft;
  late final TextEditingController _subject;
  late final TextEditingController _monthDay;
  bool _busy = false;
  AppError? _error;
  String? _recipientError;
  Set<String> _refused = const {};

  bool get _isDashboard => widget.viewKind == SavedViewKind.dashboard;

  @override
  void initState() {
    super.initState();
    final s = widget.schedule;
    _draft = s != null
        ? ScheduleDraft.from(s)
        : ScheduleDraft(
            cadence: ScheduleCadence.weekly,
            weekdays: const [1],
            monthDay: 1,
            time: (hour: 8, minute: 0),
            format: ScheduleFormat.pdf,
            subject: widget.viewName,
          );
    _subject = TextEditingController(text: _draft.subject);
    _monthDay = TextEditingController(text: '${_draft.monthDay ?? ''}');
  }

  @override
  void dispose() {
    _subject.dispose();
    _monthDay.dispose();
    super.dispose();
  }

  void _set(ScheduleDraft d) => setState(() => _draft = d);

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _draft.time.hour,
        minute: _draft.time.minute,
      ),
    );
    if (picked != null) {
      _set(_draft.copyWith(time: (hour: picked.hour, minute: picked.minute)));
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _recipientError = null;
      _refused = const {};
    });
    final notifier = ref.read(schedulesProvider.notifier);
    final s = widget.schedule;
    try {
      final draft = _draft.copyWith(subject: _draft.subject.trim());
      final Schedule saved;
      if (s == null) {
        saved = await notifier.create(widget.viewId, draft);
      } else {
        final changes = draft.changesFrom(s);
        saved = changes.isEmpty ? s : await notifier.edit(s.id, changes);
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            s == null ? l10n.scheduleCreated : l10n.scheduleUpdated,
          ),
        ),
      );
      if (mounted) navigator.pop(saved);
    } on AppError catch (e) {
      if (!mounted) return;
      final problem = e.problem;
      setState(() {
        if (problem?.codeName == 'analytics.recipient_ineligible') {
          final user = problem!.params['user'];
          _refused = {if (user is String) user};
          _recipientError = localizeProblem(
            problem,
            l10n,
            ref.read(formattersProvider),
          );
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
    final admin = ref.watch(accessControlProvider).isAdministrator;
    final problem = _draft.validate(isDashboard: _isDashboard);
    final formats = _isDashboard
        ? const [ScheduleFormat.pdf]
        : ScheduleFormat.values;
    final day = _draft.monthDay;

    return ResponsiveDialog(
      key: Key(
        widget.schedule == null ? 'schedule_dialog' : 'schedule_edit_dialog',
      ),
      title: widget.schedule == null
          ? l10n.scheduleCreateTitle
          : l10n.scheduleEditTitle,
      dismissible: !_busy,
      primaryAction: ResponsiveDialogAction(
        key: const Key('schedule_submit'),
        label: l10n.saveButton,
        busy: _busy,
        onPressed: problem == null ? _submit : null,
      ),
      secondaryAction: ResponsiveDialogAction(
        key: const Key('schedule_cancel'),
        label: l10n.cancelButton,
        onPressed: () => Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.md,
        children: [
          if (_error != null)
            FormErrorBanner(
              headline: l10n.scheduleSaveFailed,
              cause: _error,
              onDismiss: () => setState(() => _error = null),
            ),
          _Labelled(
            label: l10n.scheduleCadenceLabel,
            child: SegmentedButton<ScheduleCadence>(
              key: const Key('schedule_cadence'),
              segments: [
                for (final c in ScheduleCadence.values)
                  ButtonSegment(
                    value: c,
                    label: Text(scheduleCadenceLabel(l10n, c)),
                  ),
              ],
              selected: {_draft.cadence},
              onSelectionChanged: (s) =>
                  _set(_draft.copyWith(cadence: s.single)),
            ),
          ),
          if (_draft.cadence == ScheduleCadence.weekly)
            _Labelled(
              label: l10n.scheduleWeekdaysLabel,
              error: problem == ScheduleProblem.weekdayMissing
                  ? l10n.scheduleWeekdayRequired
                  : null,
              child: Wrap(
                spacing: spacing.sm,
                runSpacing: spacing.sm,
                children: [
                  for (var d = 1; d <= 7; d++)
                    FilterChip(
                      key: Key('schedule_weekday_$d'),
                      label: Text(weekdayShortLabel(l10n, d)),
                      selected: _draft.weekdays.contains(d),
                      onSelected: (on) => _set(
                        _draft.copyWith(
                          weekdays: on
                              ? ([..._draft.weekdays, d]..sort())
                              : [
                                  for (final w in _draft.weekdays)
                                    if (w != d) w,
                                ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (_draft.cadence == ScheduleCadence.monthly)
            TextField(
              key: const Key('schedule_month_day'),
              controller: _monthDay,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.scheduleMonthDayLabel,
                errorText: problem == ScheduleProblem.monthDayMissing
                    ? l10n.scheduleMonthDayInvalid
                    : null,
                helperText: day != null && day >= 29 && day <= 31
                    ? l10n.scheduleMonthDayCaption
                    : null,
              ),
              onChanged: (v) =>
                  _set(_draft.copyWith(monthDay: int.tryParse(v))),
            ),
          _Labelled(
            label: l10n.scheduleTimeLabel,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                key: const Key('schedule_time'),
                icon: const Icon(Icons.schedule),
                label: Text(scheduleTimeLabel(_draft.time)),
                onPressed: _pickTime,
              ),
            ),
          ),
          _Labelled(
            label: l10n.scheduleFormatLabel,
            child: SegmentedButton<ScheduleFormat>(
              key: const Key('schedule_format'),
              segments: [
                for (final f in formats)
                  ButtonSegment(value: f, label: Text(scheduleFormatLabel(f))),
              ],
              selected: {_draft.format},
              onSelectionChanged: (s) =>
                  _set(_draft.copyWith(format: s.single)),
            ),
          ),
          TextField(
            key: const Key('schedule_subject'),
            controller: _subject,
            decoration: InputDecoration(
              labelText: l10n.scheduleSubjectLabel,
              errorText: problem == ScheduleProblem.subjectMissing
                  ? l10n.scheduleSubjectRequired
                  : null,
            ),
            onChanged: (v) => _set(_draft.copyWith(subject: v)),
          ),
          if (admin)
            UserChipsField(
              label: l10n.scheduleRecipientsLabel,
              value: _draft.recipients,
              keyPrefix: 'schedule_recipient',
              errorText: _recipientError,
              flagged: _refused,
              onChanged: (v) => setState(() {
                _draft = _draft.copyWith(recipients: v);
                _refused = {
                  for (final r in _refused)
                    if (v.contains(r)) r,
                };
                if (_refused.isEmpty) _recipientError = null;
              }),
            )
          else
            _Labelled(
              label: l10n.scheduleRecipientsLabel,
              child: Text(
                l10n.scheduleRecipientsNone,
                key: const Key('schedule_recipients_none'),
              ),
            ),
          SwitchListTile(
            key: const Key('schedule_enabled'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.scheduleEnabledLabel),
            value: _draft.enabled,
            onChanged: (v) => _set(_draft.copyWith(enabled: v)),
          ),
        ],
      ),
    );
  }
}

/// A field label above a control that has none of its own.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child, this.error});

  final String label;
  final Widget child;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.sm,
      children: [
        Text(label, style: theme.textTheme.titleSmall),
        child,
        if (error != null)
          Text(
            error!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
      ],
    );
  }
}
