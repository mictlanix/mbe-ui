import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/widgets/app_date_range_picker.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/range_period.dart';
import 'package:mbe_ui/features/analytics/presentation/period_chip_row.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// How far back "Personalizado" reaches, as in 085's `AnalyticsPeriodChips`,
/// so a range the server refuses (before its history, or too long) can be
/// picked and then shows the server's localized message.
const _pickerYearsBack = 10;

/// One preset chip: its period, label and range.
typedef RangePreset = ({
  RangePeriod key,
  String label,
  DateTime start,
  DateTime end,
});

/// A period chosen by chips, inline in a filter row (spec 088 research R7,
/// spec 091 R3; the recorded §VI exception it shares with 085's Tablero):
/// the given presets and Personalizado, keyed `<keyPrefix>_<preset key>` and
/// `<keyPrefix>_custom`.
///
/// Built like 085's `AnalyticsPeriodChips` (the same `ChoiceChip`s and
/// date-range picker), which can't be reused as is: its presets are
/// Tablero's. The chosen chip is read back from the dates; [chosen] tells
/// apart two presets that are the same dates (#564). The address stays the
/// only state.
class RangePeriodChips extends ConsumerWidget {
  const RangePeriodChips({
    super.key,
    required this.keyPrefix,
    required this.presets,
    required this.start,
    required this.end,
    this.chosen,
    required this.onChanged,
  });

  final String keyPrefix;
  final List<RangePreset> presets;
  final DateTime start;
  final DateTime end;

  /// The preset the user pressed, when the dates alone would select another.
  /// Ignored once its range is no longer [start] to [end].
  final RangePeriod? chosen;

  /// Gets the new range unvalidated; the screen validates it. The third value
  /// is the next [chosen].
  final void Function(DateTime start, DateTime end, RangePeriod? chosen)
  onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final today = ref.watch(analyticsTodayProvider);

    bool isRange(DateTime s, DateTime e) => start == s && end == e;
    // Two presets can be the same range (in December the last 12 months and
    // this year): the first is selected unless the user pressed the other.
    RangePeriod? firstOf(DateTime s, DateTime e) => presets
        .where((p) => p.start == s && p.end == e)
        .map((p) => p.key)
        .firstOrNull;
    final selectedKey =
        presets.any((p) => p.key == chosen && isRange(p.start, p.end))
        ? chosen
        : firstOf(start, end);
    final isPreset = selectedKey != null;

    return PeriodChipRow(
      chips: [
        for (final p in presets)
          (
            key: Key('${keyPrefix}_${p.key.name}'),
            label: p.label,
            selected: p.key == selectedKey,
            onSelected: () => onChanged(
              p.start,
              p.end,
              firstOf(p.start, p.end) == p.key ? null : p.key,
            ),
          ),
        (
          key: Key('${keyPrefix}_custom'),
          label: l10n.analyticsPeriodCustom,
          selected: !isPreset,
          onSelected: () => _pickRange(context, today),
        ),
      ],
    );
  }

  Future<void> _pickRange(BuildContext context, DateTime today) async {
    final first = DateTime(today.year - _pickerYearsBack);
    final range = await showAppDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: today,
      initialDateRange:
          !start.isBefore(first) && !end.isAfter(today) && !end.isBefore(start)
          ? DateTimeRange(start: start, end: end)
          : null,
    );
    if (range != null) onChanged(range.start, range.end, null);
  }
}
