import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/alerts_area.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/dashboard_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/family_section.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The first day of the server's stock history: inventory sends nothing for
/// a period before it (research R3).
final kStockHistoryStart = DateTime(2025, 2, 7);

/// Tablero (spec 085 US1, contracts/ui-contract.md "Screen: Tablero"): the
/// alerts, then one section per tile family the user holds, each loading on
/// its own (research R4). Gated at the route by any tile family's read
/// right.
///
/// The shell's app bar carries the title; the reload sits at the start of
/// the screen's own toolbar row, as other shell screens' actions do.
class AnalyticsDashboardScreen extends ConsumerWidget {
  const AnalyticsDashboardScreen({super.key, required this.query});

  final ListQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final choice = DashboardChoice.fromQuery(query);
    final request = ref.watch(dashboardRequestProvider(choice));
    final families = ref.watch(heldFamiliesProvider);

    // A scoped user with no facility has nothing to scope a request to, so
    // none is sent (research R6).
    if (request == null) {
      return Padding(
        padding: EdgeInsets.all(spacing.md),
        child: InfoBanner(
          key: const Key('analytics_no_facility'),
          message: l10n.analyticsNoFacility,
        ),
      );
    }

    final states = {
      for (final f in families)
        f: ref.watch(familyDashboardProvider((request, f))),
    };
    void reload(AnalyticsFamily f) =>
        ref.invalidate(familyDashboardProvider((request, f)));

    // A reloading family keeps its last answer on screen until the new one
    // arrives.
    final answered = [
      for (final s in states.values)
        if (s.hasValue && !s.hasError) s.requireValue.dashboard,
    ];
    final allEmpty =
        !states.values.any((s) => s.isLoading) &&
        answered.length == families.length &&
        answered.every((d) => d.isEmpty);
    // Merged in family order, then the server's order, never by arrival.
    final alerts = [for (final d in answered) ...d.alerts];
    final loading = states.values.any((s) => s.isLoading && !s.hasValue);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CatalogFilterBar(
          actions: [
            IconButton(
              key: const Key('analytics_reload'),
              icon: const Icon(Icons.refresh),
              tooltip: l10n.analyticsReload,
              onPressed: () => families.forEach(reload),
            ),
          ],
        ),
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  spacing.cardPadding,
                  spacing.xs,
                  spacing.cardPadding,
                  spacing.sectionGap,
                ),
                sliver: SliverList.list(
                  children: allEmpty
                      ? [_NoData(request: request, families: families)]
                      : [
                          AlertsArea(alerts: alerts, loading: loading),
                          for (final f in families)
                            Padding(
                              padding: EdgeInsets.only(top: spacing.sectionGap),
                              child: FamilySection(
                                family: f,
                                state: states[f]!,
                                onRetry: () => reload(f),
                              ),
                            ),
                        ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Every held family answered with nothing for this period.
class _NoData extends ConsumerWidget {
  const _NoData({required this.request, required this.families});

  final DashboardRequest request;
  final List<AnalyticsFamily> families;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    final beforeHistory =
        families.contains(AnalyticsFamily.inventory) &&
        request.start.isBefore(kStockHistoryStart);
    return Padding(
      key: const Key('analytics_no_data'),
      padding: EdgeInsets.symmetric(vertical: theme.spacing.xxl),
      child: Column(
        spacing: theme.spacing.xs,
        children: [
          Text(
            l10n.analyticsNoData,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (beforeHistory)
            Text(
              l10n.analyticsNoDataStockHistory(
                fmt.display.date(kStockHistoryStart),
              ),
              key: const Key('analytics_no_data_stock_history'),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}
