import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The previous period of the same length, or the same dates a year earlier
/// (Feb 29 → 28), as the server computes it (engine.py `comparison_period`).
(DateTime, DateTime) exploreComparisonPeriod(
  DateTime start,
  DateTime end,
  ExploreComparison comparison,
) {
  if (comparison == ExploreComparison.previous) {
    final length = end.difference(start).inDays;
    final previousEnd = DateTime(start.year, start.month, start.day - 1);
    return (
      DateTime(previousEnd.year, previousEnd.month, previousEnd.day - length),
      previousEnd,
    );
  }
  DateTime yearEarlier(DateTime d) => d.month == 2 && d.day == 29
      ? DateTime(d.year - 1, 2, 28)
      : DateTime(d.year - 1, d.month, d.day);
  return (yearEarlier(start), yearEarlier(end));
}

/// Explorar's scope line (FR-012): the period, the comparison period,
/// [branch], the VAT treatment and [asOf], the time the server computed the
/// answer. The result view shows it and the export dialog repeats it.
///
/// The period is the server's [served] dates when the answer carries them
/// (a balance at 2026-11-15 reads 2026-10-31, spec 088 research R5),
/// otherwise [definition]'s against [today].
String exploreScopeText({
  required AppLocalizations l10n,
  required AppFormatters fmt,
  required ExploreDefinition definition,
  required DateTime today,
  required String branch,
  required DateTime asOf,
  ({DateTime start, DateTime end})? served,
}) {
  String range(DateTime start, DateTime end) => start == end
      ? fmt.display.date(start)
      : l10n.dateRangeFilterRange(
          fmt.display.date(start),
          fmt.display.date(end),
        );
  final (start, end) = served != null
      ? (served.start, served.end)
      : DashboardChoice(period: definition.period).resolve(today);
  final (cmpStart, cmpEnd) = exploreComparisonPeriod(
    start,
    end,
    definition.comparison,
  );
  return [
    range(start, end),
    if (definition.comparison != ExploreComparison.none)
      l10n.analyticsExploreScopeComparison(range(cmpStart, cmpEnd)),
    branch,
    definition.vatIncluded
        ? l10n.analyticsVatIncluded
        : l10n.analyticsVatExcluded,
    l10n.analyticsExploreScopeComputed(fmt.display.dateTime(asOf)),
  ].join(' · ');
}
