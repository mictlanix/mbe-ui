import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/charts/kpi_sparkline.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_value_format.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/dashboard_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/series_chart_card.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_providers.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// One family's section of Tablero (FR-009–FR-014): its heading, its KPI
/// tiles, then its chart cards, two per row at expanded width and up and one
/// below. While it loads it shows a placeholder; a failure shows the error
/// and a retry that reloads only this family.
///
/// A family whose answer has no KPIs and no series has no section, even when
/// it sent alerts: those go to the alerts area (research R3). Payables is
/// always so, and so is inventory without cost.
///
/// A KPI tile opens Explorar on its measure (FR-023, research R16).
class FamilySection extends ConsumerWidget {
  const FamilySection({
    super.key,
    required this.family,
    required this.choice,
    required this.state,
    required this.onRetry,
  });

  final AnalyticsFamily family;

  /// Tablero's choice, for the period, comparison and branch a KPI's
  /// Explorar link carries.
  final DashboardChoice choice;
  final AsyncValue<FamilyDashboardView> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final spacing = theme.spacing;
    final l10n = AppLocalizations.of(context)!;
    final title = familyLabel(l10n, family);
    final state = this.state;

    final Widget body;
    if (state.isLoading && !state.hasValue) {
      body = Padding(
        key: Key('analytics_section_loading_${family.name}'),
        padding: EdgeInsets.all(spacing.lg),
        child: const Center(child: CircularProgressIndicator()),
      );
    } else if (state.hasError && !state.isLoading) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.sm,
        children: [
          Text(l10n.analyticsSectionFailed(title)),
          ErrorBanner(error: toAppError(state.error)),
          TextButton(
            key: Key('analytics_section_retry_${family.name}'),
            onPressed: onRetry,
            child: Text(l10n.retryButton),
          ),
        ],
      );
    } else {
      final dashboard = state.requireValue.dashboard;
      if (!dashboard.hasSection) return const SizedBox.shrink();
      body = _Figures(dashboard: dashboard, choice: choice);
    }

    return Column(
      key: Key('analytics_section_${family.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        Text(title, style: theme.typeRoles.sectionHeading),
        body,
      ],
    );
  }
}

/// What a KPI tile opens in Explorar (research R16): the KPI's [drill] with
/// Tablero's period (a preset stays a preset), comparison and branch when
/// the drill's dates equal [choice]'s resolved period against [today];
/// otherwise the drill as the server sent it, a custom range of its own
/// dates (collected_today on a month, for one).
ExploreDefinition kpiExploreDefinition(
  ExploreDefinition drill,
  DashboardChoice choice,
  DateTime today,
) {
  final (start, end) = choice.resolve(today);
  final period = drill.period;
  if (period is! CustomPeriod || period.start != start || period.end != end) {
    return drill;
  }
  return drill.copyWith(
    period: choice.period,
    facility: choice.facilityId,
    comparison: switch (choice.comparison) {
      DashboardComparison.previousPeriod => ExploreComparison.previous,
      DashboardComparison.samePeriodLastYear => ExploreComparison.lastYear,
    },
  );
}

class _Figures extends ConsumerWidget {
  const _Figures({required this.dashboard, required this.choice});

  final FamilyDashboard dashboard;
  final DashboardChoice choice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = Theme.of(context).spacing;
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final units = ref.watch(measureUnitsProvider).value ?? const {};
    final twoUp = LayoutBreakpoints.isExpanded(context);
    final series = dashboard.series;
    final access = ref.watch(accessControlProvider);
    final catalog = ref.watch(exploreCatalogProvider).value;
    final today = ref.watch(analyticsTodayProvider);
    // Explorar's gate: any measure family's Read (system objects 34/35/36/
    // 40/41/47/51/52/53/55/61/62/63, 33/109, 67/32/99, 18/46, 19, 23/48, 112,
    // 20, 75).
    final explores = kMeasureFamilyReadPairs.any((p) => access.can(p.$1, p.$2));

    // The tile's tap: none without a drill, without Explorar's rights or
    // when the catalog does not offer the drill's measure.
    VoidCallback? onTap(KpiFigure kpi) {
      final drill = kpi.drill;
      if (drill == null || !explores || catalog == null) return null;
      if (!drill.measures.every((m) => catalog.measure(m) != null)) {
        return null;
      }
      final target = kpiExploreDefinition(drill, choice, today);
      // `go`: the shell keeps Tablero's branch and URL, so its choices are
      // unchanged on the way back (US5 scenario 3).
      return () =>
          context.go(target.toQuery().toUri(analyticsExplorePath).toString());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        if (dashboard.kpis.isNotEmpty)
          // Two per row at compact width (wireframes "Tablero" compact
          // tier): narrower than a measured tile, the figure scales down.
          LayoutBuilder(
            builder: (context, constraints) => KpiTileRow(
              tileWidth: LayoutBreakpoints.isCompact(context)
                  ? ((constraints.maxWidth - KpiTileRow.spacing) / 2)
                        .floorToDouble()
                  : null,
              tiles: [
                for (final kpi in dashboard.kpis)
                  _kpiTile(
                    kpi,
                    unitForKpi(kpi.key, units),
                    fmt,
                    l10n,
                    onTap(kpi),
                  ),
              ],
            ),
          ),
        if (twoUp)
          for (var i = 0; i < series.length; i += 2)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: spacing.fieldGapHorizontal,
              children: [
                Expanded(child: SeriesChartCard(series: series[i])),
                Expanded(
                  child: i + 1 < series.length
                      ? SeriesChartCard(series: series[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            )
        else
          for (final s in series) SeriesChartCard(series: s),
      ],
    );
  }

  KpiTile _kpiTile(
    KpiFigure kpi,
    MeasureUnit unit,
    AppFormatters fmt,
    AppLocalizations l10n,
    VoidCallback? onTap,
  ) => KpiTile(
    key: Key('analytics_kpi_${kpi.key}'),
    onTap: onTap,
    icon: kpiIcon(kpi.key),
    value: formatValue(fmt, l10n, unit, kpi.value),
    label: kpiLabel(l10n, kpi.key),
    change: kpiChange(fmt, l10n, unit, kpi),
    // Always drawn, empty or not, so tiles in a row stay level.
    sparkline: KpiSparkline(
      values: [for (final p in kpi.sparkline) plotValue(p.value)],
    ),
  );
}
