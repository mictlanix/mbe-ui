import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/charts/kpi_sparkline.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_value_format.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/dashboard_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/series_chart_card.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// One family's section of Tablero (FR-009–FR-014): its heading, its KPI
/// tiles, then its chart cards, two per row at expanded width and up and one
/// below. While it loads it shows a placeholder; a failure shows the error
/// and a retry that reloads only this family.
///
/// A family whose answer has no KPIs and no series has no section, even when
/// it sent alerts: those go to the alerts area (research R3). Payables is
/// always so, and so is inventory without cost.
class FamilySection extends ConsumerWidget {
  const FamilySection({
    super.key,
    required this.family,
    required this.state,
    required this.onRetry,
  });

  final AnalyticsFamily family;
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
      body = _Figures(dashboard: dashboard);
    }

    return Column(
      key: Key('analytics_section_${family.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.fieldGapVertical,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        body,
      ],
    );
  }
}

class _Figures extends ConsumerWidget {
  const _Figures({required this.dashboard});

  final FamilyDashboard dashboard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = Theme.of(context).spacing;
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final units = ref.watch(measureUnitsProvider).value ?? const {};
    final twoUp = LayoutBreakpoints.isExpanded(context);
    final series = dashboard.series;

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
              // Not tappable in this spec (FR-015).
              tiles: [
                for (final kpi in dashboard.kpis)
                  _kpiTile(kpi, unitForKpi(kpi.key, units), fmt, l10n),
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
  ) => KpiTile(
    key: Key('analytics_kpi_${kpi.key}'),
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
