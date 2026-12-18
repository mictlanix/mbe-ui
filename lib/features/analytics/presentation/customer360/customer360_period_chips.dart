import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// How far back "Personalizado" reaches, as in 085's `AnalyticsPeriodChips`,
/// so a range the server refuses (before its history, or too long) can be
/// picked and then shows the server's localized message.
const _pickerYearsBack = 10;

/// Cliente 360's period, inline in the filter row (spec 088 research R7; the
/// recorded §VI exception it shares with 085's Tablero): Últimos 12 meses
/// (the default), Este año, Mes pasado and Personalizado, keyed
/// `customer360_period_<last12|year|lastMonth|custom>`.
///
/// Built like 085's `AnalyticsPeriodChips` (the same `ChoiceChip`s and
/// date-range picker, the same presets' dates through
/// `DashboardChoice.resolve`), which can't be reused as is: its presets are
/// Tablero's and have no "Últimos 12 meses". The chosen chip is read back
/// from the dates, so the address stays the only state.
class Customer360PeriodChips extends ConsumerWidget {
  const Customer360PeriodChips({
    super.key,
    required this.start,
    required this.end,
    required this.onChanged,
  });

  final DateTime start;
  final DateTime end;

  /// Gets the new range unvalidated; the screen validates it.
  final void Function(DateTime start, DateTime end) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final today = ref.watch(analyticsTodayProvider);

    final last12 = Customer360Query.defaultRange(today);
    final (yearStart, yearEnd) = const DashboardChoice(
      period: PresetPeriod(PeriodPreset.thisYear),
    ).resolve(today);
    final (monthStart, monthEnd) = const DashboardChoice(
      period: PresetPeriod(PeriodPreset.lastMonth),
    ).resolve(today);

    bool isRange(DateTime s, DateTime e) => start == s && end == e;
    final presets = [
      ('last12', l10n.customer360PeriodLast12, last12.start, last12.end),
      ('year', l10n.analyticsPeriodThisYear, yearStart, yearEnd),
      ('lastMonth', l10n.analyticsPeriodLastMonth, monthStart, monthEnd),
    ];
    // In December the last 12 months and this year are the same range:
    // only the first matching preset is selected.
    final selectedKey = presets
        .where((p) => isRange(p.$3, p.$4))
        .map((p) => p.$1)
        .firstOrNull;
    final isPreset = selectedKey != null;

    final chips = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: spacing.xs,
      children: [
        for (final (key, label, s, e) in presets)
          ChoiceChip(
            key: Key('customer360_period_$key'),
            label: Text(label),
            selected: key == selectedKey,
            onSelected: (_) => onChanged(s, e),
          ),
        ChoiceChip(
          key: const Key('customer360_period_custom'),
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
