import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/range_period.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/presentation/range_period_chips.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Cliente 360's period (spec 088 research R7): Últimos 12 meses (the
/// default), Este año, Mes pasado and Personalizado, keyed
/// `customer360_period_<last12|year|lastMonth|custom>`. The chips themselves
/// are [RangePeriodChips], shared with spec 091's page.
class Customer360PeriodChips extends ConsumerWidget {
  const Customer360PeriodChips({
    super.key,
    required this.start,
    required this.end,
    this.chosen,
    required this.onChanged,
  });

  final DateTime start;
  final DateTime end;

  /// See [RangePeriodChips.chosen].
  final RangePeriod? chosen;

  /// Gets the new range unvalidated; the screen validates it.
  final void Function(DateTime start, DateTime end, RangePeriod? chosen)
  onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final today = ref.watch(analyticsTodayProvider);

    final last12 = Customer360Query.defaultRange(today);
    final (yearStart, yearEnd) = const DashboardChoice(
      period: PresetPeriod(PeriodPreset.thisYear),
    ).resolve(today);
    final (monthStart, monthEnd) = const DashboardChoice(
      period: PresetPeriod(PeriodPreset.lastMonth),
    ).resolve(today);

    return RangePeriodChips(
      keyPrefix: 'customer360_period',
      start: start,
      end: end,
      chosen: chosen,
      onChanged: onChanged,
      presets: [
        (
          key: RangePeriod.last12,
          label: l10n.customer360PeriodLast12,
          start: last12.start,
          end: last12.end,
        ),
        (
          key: RangePeriod.year,
          label: l10n.analyticsPeriodThisYear,
          start: yearStart,
          end: yearEnd,
        ),
        (
          key: RangePeriod.lastMonth,
          label: l10n.analyticsPeriodLastMonth,
          start: monthStart,
          end: monthEnd,
        ),
      ],
    );
  }
}
