import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/filter_value_name.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// [definition]'s filters as the scope line names them. Watches the names, so
/// call it from a build.
List<String> exploreFilterTexts(
  AppLocalizations l10n,
  WidgetRef ref,
  ExploreDefinition definition,
) => [
  for (final f in definition.filters)
    filterScopeText(
      l10n,
      ref,
      f.dimension,
      f.value,
      name: f.label,
      commissions: definition.onlyCommissions,
    ),
];

/// Explorar's scope line (FR-012): the period, the comparison period,
/// [branch], the [filters] by name (#562), the VAT
/// treatment where it matters (#597) and the time the server computed [result]. The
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
  required ExploreCatalog catalog,
  required DateTime today,
  required String branch,
  required List<String> filters,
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
    ...filters,
    ?_vatText(l10n, definition, catalog),
    l10n.analyticsExploreScopeComputed(fmt.display.dateTime(result.asOf)),
  ].join(' · ');
}

/// "Sin IVA" or "Con IVA", or null when no chosen measure changes with it.
/// Beside another amount that it does not change (Ventas a crédito always has
/// VAT), it names the ones it does: "Sin IVA (Ventas netas)".
String? _vatText(
  AppLocalizations l10n,
  ExploreDefinition definition,
  ExploreCatalog catalog,
) {
  final chosen = [for (final m in definition.measures) ?catalog.measure(m)];
  final affected = chosen.where((m) => m.vatAffected);
  if (affected.isEmpty) return null;
  final vat = definition.vatIncluded
      ? l10n.analyticsVatIncluded
      : l10n.analyticsVatExcluded;
  final mixed = chosen.any(
    (m) => !m.vatAffected && m.unit == MeasureUnit.money,
  );
  if (!mixed) return vat;
  return l10n.analyticsExploreScopeVatOf(
    vat,
    [
      for (final m in affected)
        measureLabel(l10n, wireOf(m.key), m.fallbackLabel),
    ].join(', '),
  );
}
