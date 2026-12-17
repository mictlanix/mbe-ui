import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The earliest date "Personalizado" offers: far enough back that a range
/// over the five-year limit can be picked and is then refused with its
/// message (FR-007), rather than silently unreachable.
const _pickerYearsBack = 10;

/// Tablero's period, inline in the filter row (FR-003, research R7; a
/// recorded §VI exception): a `ChoiceChip` per preset and "Personalizado",
/// which opens the date-range picker. [onChanged] gets the new period
/// unvalidated; the screen validates it (FR-007).
///
/// In a row with unbounded width (the filter bar's single row) the chips sit
/// side by side; given a width (the bar's compact wrap), they scroll
/// sideways in their own row.
class AnalyticsPeriodChips extends ConsumerWidget {
  const AnalyticsPeriodChips({
    super.key,
    required this.period,
    required this.onChanged,
    this.keyPrefix = 'analytics_period',
  });

  final PeriodChoice period;
  final ValueChanged<PeriodChoice> onChanged;

  /// Starts each chip's key (`<prefix>_<preset>`, `<prefix>_custom`), so
  /// the drill-down's copy has keys of its own.
  final String keyPrefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final today = ref.watch(analyticsTodayProvider);

    String label(PeriodPreset preset) => switch (preset) {
      PeriodPreset.today => l10n.analyticsPeriodToday,
      PeriodPreset.thisWeek => l10n.analyticsPeriodThisWeek,
      PeriodPreset.thisMonth => l10n.analyticsPeriodThisMonth,
      PeriodPreset.lastMonth => l10n.analyticsPeriodLastMonth,
      PeriodPreset.thisYear => l10n.analyticsPeriodThisYear,
    };

    final chips = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: spacing.xs,
      children: [
        for (final preset in PeriodPreset.values)
          ChoiceChip(
            key: Key('${keyPrefix}_${preset.name}'),
            label: Text(label(preset)),
            selected: period == PresetPeriod(preset),
            onSelected: (_) => onChanged(PresetPeriod(preset)),
          ),
        ChoiceChip(
          key: Key('${keyPrefix}_custom'),
          label: Text(l10n.analyticsPeriodCustom),
          selected: period is CustomPeriod,
          onSelected: (_) => _pickRange(context, today),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) => constraints.hasBoundedWidth
          ? SingleChildScrollView(
              key: Key('${keyPrefix}_scroll'),
              scrollDirection: Axis.horizontal,
              child: chips,
            )
          : chips,
    );
  }

  /// The picker, bounded like `DateRangeFilterChip`'s: up to today, opening
  /// on the current custom range.
  Future<void> _pickRange(BuildContext context, DateTime today) async {
    final first = DateTime(today.year - _pickerYearsBack);
    final p = period;
    final range = await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: today,
      initialDateRange:
          p is CustomPeriod &&
              !p.start.isBefore(first) &&
              !p.end.isAfter(today) &&
              !p.end.isBefore(p.start)
          ? DateTimeRange(start: p.start, end: p.end)
          : null,
    );
    if (range != null) onChanged(CustomPeriod(range.start, range.end));
  }
}
