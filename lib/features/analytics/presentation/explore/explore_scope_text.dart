import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Explorar's scope line (FR-012): the period, the comparison period,
/// [branch], the VAT treatment and the time the server computed [result]. The
/// result view shows it and the export dialog repeats it.
///
/// The dates are the server's: a balance at 2026-11-15 reads 2026-10-31
/// (spec 088 research R5), and only the server knows which period it compared
/// with (mbe-api#401). An answer without its period shows [definition]'s
/// against [today].
String exploreScopeText({
  required AppLocalizations l10n,
  required AppFormatters fmt,
  required ExploreDefinition definition,
  required DateTime today,
  required String branch,
  required ExploreResult result,
}) {
  String range(DateTime start, DateTime end) => start == end
      ? fmt.display.date(start)
      : l10n.dateRangeFilterRange(
          fmt.display.date(start),
          fmt.display.date(end),
        );
  final (start, end) = switch (result.served) {
    final served? => (served.start, served.end),
    null => DashboardChoice(period: definition.period).resolve(today),
  };
  return [
    range(start, end),
    if (result.compared case final compared?)
      l10n.analyticsExploreScopeComparison(range(compared.start, compared.end)),
    branch,
    definition.vatIncluded
        ? l10n.analyticsVatIncluded
        : l10n.analyticsVatExcluded,
    l10n.analyticsExploreScopeComputed(fmt.display.dateTime(result.asOf)),
  ].join(' · ');
}
