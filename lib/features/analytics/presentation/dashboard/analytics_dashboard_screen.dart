import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/data/dashboard_choice_store.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/saved_view_target.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/alerts_area.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_filter_sheet.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_period_chips.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/dashboard_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/family_section.dart';
import 'package:mbe_ui/features/analytics/presentation/views/save_view_button.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Tablero (spec 085 US1, contracts/ui-contract.md "Screen: Tablero"): the
/// alerts, then one section per tile family the user holds, each loading on
/// its own (research R4). Gated at the route by any tile family's read
/// right.
///
/// The shell's app bar carries the title; the reload sits at the start of
/// the screen's own toolbar row, as other shell screens' actions do.
///
/// The choice (period, comparison, branch) lives in the URL (research R5).
/// Every change is validated (FR-007), remembered for the signed-in user
/// and then navigated to. Opening `/analytics` with no query goes once to the
/// remembered choice's URL; a remembered branch the user can no longer pick,
/// or that the server refuses, falls back to every branch and is rewritten
/// (story 2 scenario 5).
class AnalyticsDashboardScreen extends ConsumerStatefulWidget {
  const AnalyticsDashboardScreen({super.key, required this.query});

  final ListQuery query;

  @override
  ConsumerState<AnalyticsDashboardScreen> createState() =>
      _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState
    extends ConsumerState<AnalyticsDashboardScreen> {
  /// Where the remembered choice sends a bare `/analytics`; nothing is
  /// requested until it is reached.
  String? _restoreTo;

  /// The refused branch is being dropped; set once per URL.
  bool _droppingRefusedFacility = false;

  @override
  void initState() {
    super.initState();
    if (!widget.query.isDefault) return;
    final store = ref.read(dashboardChoiceStoreProvider);
    final remembered = store.read();
    // Only a wide user chooses a branch: a scoped one's remembered branch is
    // stale, so it is dropped and the memory rewritten.
    final allowed = ref.read(accountsScopeProvider) is WideAccountsScope
        ? remembered
        : remembered.copyWith(facilityId: null);
    if (allowed != remembered) unawaited(store.write(allowed));
    final query = allowed.toQuery();
    if (!query.isFiltered) return;
    _restoreTo = query.toUri(analyticsPath).toString();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _restoreTo != null) context.go(_restoreTo!);
    });
  }

  @override
  void didUpdateWidget(AnalyticsDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      _restoreTo = null;
      _droppingRefusedFacility = false;
    }
  }

  /// Validates [next] (FR-007: a refused range leaves the choice as it is),
  /// remembers it and shows it.
  void _apply(DashboardChoice next) {
    final problem = next.validate();
    if (problem != null) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const Key('analytics_period_problem'),
          content: Text(switch (problem) {
            PeriodProblem.endBeforeStart => l10n.analyticsPeriodEndBeforeStart,
            PeriodProblem.tooLong => l10n.analyticsPeriodTooLong,
          }),
        ),
      );
      return;
    }
    unawaited(ref.read(dashboardChoiceStoreProvider).write(next));
    context.go(next.toQuery().toUri(analyticsPath).toString());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    if (_restoreTo != null && widget.query.isDefault) {
      return const SizedBox.shrink();
    }
    final choice = DashboardChoice.fromQuery(widget.query);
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
    final views = [
      for (final s in states.values)
        if (s.hasValue && !s.hasError) s.requireValue,
    ];
    final answered = [for (final v in views) v.dashboard];

    // The server refused the chosen branch: every branch was shown instead,
    // and the choice drops it (story 2 scenario 5).
    if (!_droppingRefusedFacility &&
        choice.facilityId != null &&
        views.any((v) => v.facilityRefused)) {
      _droppingRefusedFacility = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _apply(choice.copyWith(facilityId: null));
      });
    }
    final allEmpty =
        !states.values.any((s) => s.isLoading) &&
        answered.length == families.length &&
        answered.every((d) => d.isEmpty);
    // Merged in family order, then the server's order, never by arrival.
    final alerts = [for (final d in answered) ...d.alerts];
    final loading = states.values.any((s) => s.isLoading && !s.hasValue);

    final compact = LayoutBreakpoints.isCompact(context);
    final reloadButton = IconButton(
      key: const Key('analytics_reload'),
      icon: const Icon(Icons.refresh),
      tooltip: l10n.analyticsReload,
      onPressed: () => families.forEach(reload),
    );
    final periodChips = AnalyticsPeriodChips(
      period: choice.period,
      onChanged: (period) => _apply(choice.copyWith(period: period)),
    );
    final filtersButton = AnalyticsFiltersButton(
      choice: choice,
      onChanged: _apply,
    );
    final scopeLine = answered.isEmpty
        ? null
        : _ScopeLine(dashboard: answered.first, facilityId: request.facilityId);
    final saveButton = SaveViewButton(
      key: const Key('dashboard_save_view'),
      target: DashboardTarget.from(
        choice,
        scope: ref.watch(accountsScopeProvider),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (compact)
          // One row: these controls stay fixed, and on a phone the bar's
          // wrap took three (#512).
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.cardPadding,
              vertical: spacing.xs,
            ),
            child: Row(
              spacing: spacing.xs,
              children: [
                Expanded(child: periodChips),
                filtersButton,
                reloadButton,
              ],
            ),
          )
        else
          CatalogFilterBar(
            actions: [reloadButton],
            filters: [periodChips, filtersButton],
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
                  children: [
                    // Not in the toolbar above, which is full once the text
                    // is large (spec 092 FR-002).
                    if (compact)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: scopeLine ?? const SizedBox.shrink()),
                          saveButton,
                        ],
                      )
                    else if (scopeLine == null)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: saveButton,
                      )
                    else
                      // One row while both fit; the button drops under the
                      // line when they don't (#507).
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: spacing.sm,
                        runSpacing: spacing.xs,
                        children: [scopeLine, saveButton],
                      ),
                    SizedBox(height: spacing.sm),
                    if (allEmpty)
                      _NoData(request: request, families: families)
                    else ...[
                      AlertsArea(alerts: alerts, loading: loading),
                      for (final f in families)
                        Padding(
                          padding: EdgeInsets.only(top: spacing.sectionGap),
                          child: FamilySection(
                            family: f,
                            choice: choice,
                            state: states[f]!,
                            onRetry: () => reload(f),
                          ),
                        ),
                    ],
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

/// The period, the comparison dates and the `as_of` time the server applied,
/// from the first family that answered, and the branch (FR-008).
class _ScopeLine extends ConsumerWidget {
  const _ScopeLine({required this.dashboard, required this.facilityId});

  final FamilyDashboard dashboard;
  final int? facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(formattersProvider);
    String range(DateTime start, DateTime end) => start == end
        ? fmt.display.date(start)
        : l10n.dateRangeFilterRange(
            fmt.display.date(start),
            fmt.display.date(end),
          );
    final id = facilityId;
    final branch = id == null
        ? l10n.analyticsAllBranches
        : ref.watch(facilityDisplayNameProvider(id)).value ??
              entityRef(l10n, EntityKind.facility, id);
    return Text(
      l10n.analyticsScopeLine(
        range(dashboard.start, dashboard.end),
        range(dashboard.comparisonStart, dashboard.comparisonEnd),
        branch,
        fmt.display.dateTime(dashboard.asOf),
      ),
      key: const Key('analytics_scope_line'),
      style: theme.textTheme.bodyMedium,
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
