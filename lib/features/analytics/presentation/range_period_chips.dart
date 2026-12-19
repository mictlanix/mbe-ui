import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// How far back "Personalizado" reaches, as in 085's `AnalyticsPeriodChips`,
/// so a range the server refuses (before its history, or too long) can be
/// picked and then shows the server's localized message.
const _pickerYearsBack = 10;

/// One preset chip: its key suffix, label and range.
typedef RangePreset = ({
  String key,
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
/// Tablero's. The chosen chip is read back from the dates, so the address
/// stays the only state.
class RangePeriodChips extends ConsumerWidget {
  const RangePeriodChips({
    super.key,
    required this.keyPrefix,
    required this.presets,
    required this.start,
    required this.end,
    required this.onChanged,
  });

  final String keyPrefix;
  final List<RangePreset> presets;
  final DateTime start;
  final DateTime end;

  /// Gets the new range unvalidated; the screen validates it.
  final void Function(DateTime start, DateTime end) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final today = ref.watch(analyticsTodayProvider);

    bool isRange(DateTime s, DateTime e) => start == s && end == e;
    // Two presets can be the same range (in December the last 12 months and
    // this year): only the first matching preset is selected.
    final selectedKey = presets
        .where((p) => isRange(p.start, p.end))
        .map((p) => p.key)
        .firstOrNull;
    final isPreset = selectedKey != null;

    final chips = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: spacing.xs,
      children: [
        for (final p in presets)
          ChoiceChip(
            key: Key('${keyPrefix}_${p.key}'),
            label: Text(p.label),
            selected: p.key == selectedKey,
            onSelected: (_) => onChanged(p.start, p.end),
          ),
        ChoiceChip(
          key: Key('${keyPrefix}_custom'),
          label: Text(l10n.analyticsPeriodCustom),
          selected: !isPreset,
          onSelected: (_) => _pickRange(context, today),
        ),
      ],
    );

    // As 085's chips: side by side in the bar's single row, scrolling
    // sideways in their own row when the bar wraps on a narrower screen.
    return LayoutBuilder(
      builder: (context, constraints) => constraints.hasBoundedWidth
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: chips,
            )
          : chips,
    );
  }

  Future<void> _pickRange(BuildContext context, DateTime today) async {
    final first = DateTime(today.year - _pickerYearsBack);
    final range = await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: today,
      initialDateRange:
          !start.isBefore(first) && !end.isAfter(today) && !end.isBefore(start)
          ? DateTimeRange(start: start, end: end)
          : null,
    );
    if (range != null) onChanged(range.start, range.end);
  }
}
