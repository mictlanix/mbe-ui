import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_period_chips.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Writes [query] to the drill-down's address. The page was pushed over
/// Tablero, so it replaces itself rather than `go`, which would drop Tablero
/// from under it; back then still returns there, filters intact (as the
/// pushed Kardex does).
void goToDetail(BuildContext context, DetailQuery query) =>
    context.replace(query.toUri(analyticsDetailPath).toString());

/// The drill-down's badged filters button (constitution §VI): its panel holds
/// "Ordenar por" (research R12) and, when no alert defines the period,
/// "Periodo" (spec 086 research R10). The badge counts a sort other than the
/// default. A sort or period change goes back to the first page.
class AnalyticsDetailFiltersButton extends StatelessWidget {
  const AnalyticsDetailFiltersButton({super.key, required this.query});

  final DetailQuery query;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final active = query.sort == DetailSort.dateDesc ? 0 : 1;

    void sortBy(BuildContext context, DetailQuery current, DetailSort sort) =>
        goToDetail(context, current.copyWith(sort: sort, pageIndex: 0));

    return Badge.count(
      count: active,
      isLabelVisible: active > 0,
      child: IconButton.outlined(
        key: const Key('analytics_detail_filters'),
        icon: const Icon(Icons.tune),
        tooltip: l10n.filtersTooltip,
        onPressed: () => showCatalogFilterSheet(
          context,
          title: l10n.filtersButton,
          clearAllLabel: l10n.clearAllFilters,
          applyLabel: l10n.applyFilters,
          onClearAll: () => sortBy(context, query, DetailSort.dateDesc),
          // The sheet reads the address afresh, so a second change made
          // without closing it starts from the first.
          builder: (_) {
            final router = GoRouter.of(context);
            return ListenableBuilder(
              listenable: router.routerDelegate,
              builder: (context, _) {
                final current =
                    DetailQuery.fromUri(currentRouteUri(router)) ?? query;
                return AnalyticsDetailFiltersPanel(
                  sort: current.sort,
                  onChanged: (sort) => sortBy(context, current, sort),
                  start: current.start,
                  end: current.end,
                  // An alert defines its period, so it keeps it (085);
                  // receivables are a balance at one date (spec 088), not
                  // a period.
                  onPeriodChanged:
                      current.alertKey != null ||
                          current.kind == api.DetailKind.receivables
                      ? null
                      : (start, end) => goToDetail(
                          context,
                          current.copyWith(
                            start: start,
                            end: end,
                            pageIndex: 0,
                          ),
                        ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// "Periodo" when [onPeriodChanged] is given, then "Ordenar por": the six
/// server orders (research R12).
class AnalyticsDetailFiltersPanel extends StatelessWidget {
  const AnalyticsDetailFiltersPanel({
    super.key,
    required this.sort,
    required this.onChanged,
    this.start,
    this.end,
    this.onPeriodChanged,
  }) : assert(
         onPeriodChanged == null || (start != null && end != null),
         'the period section needs the current dates',
       );

  final DetailSort sort;
  final ValueChanged<DetailSort> onChanged;

  /// The drill-down's current dates, shown by the period section.
  final DateTime? start;
  final DateTime? end;

  /// Gets a valid new period's dates. Null hides the section.
  final void Function(DateTime start, DateTime end)? onPeriodChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final onPeriod = onPeriodChanged;
    return FilterFieldGrid(
      children: [
        if (onPeriod != null) ...[
          WideFilterField(
            child: Text(
              l10n.analyticsPeriodLabel,
              style: theme.textTheme.titleSmall,
            ),
          ),
          WideFilterField(
            child: _DetailPeriodSection(
              start: start!,
              end: end!,
              onChanged: onPeriod,
            ),
          ),
        ],
        WideFilterField(
          child: Text(l10n.analyticsSortBy, style: theme.textTheme.titleSmall),
        ),
        WideFilterField(
          child: RadioGroup<DetailSort>(
            groupValue: sort,
            onChanged: (value) {
              if (value != null) onChanged(value);
            },
            child: Column(
              children: [
                for (final s in DetailSort.general)
                  RadioListTile<DetailSort>(
                    key: Key('analytics_detail_sort_${s.name}'),
                    value: s,
                    contentPadding: EdgeInsets.zero,
                    title: Text(detailSortLabel(l10n, s)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Tablero's period chips over the drill-down's dates: the preset whose
/// dates they are is selected, any other range shows as "Personalizado". A
/// refused range (FR-007's rules and messages) stays here with its message,
/// inline because a snack bar would sit under the sheet.
class _DetailPeriodSection extends ConsumerStatefulWidget {
  const _DetailPeriodSection({
    required this.start,
    required this.end,
    required this.onChanged,
  });

  final DateTime start;
  final DateTime end;
  final void Function(DateTime start, DateTime end) onChanged;

  @override
  ConsumerState<_DetailPeriodSection> createState() =>
      _DetailPeriodSectionState();
}

class _DetailPeriodSectionState extends ConsumerState<_DetailPeriodSection> {
  PeriodProblem? _problem;

  void _choose(PeriodChoice period) {
    final choice = DashboardChoice(period: period);
    final problem = choice.validate();
    setState(() => _problem = problem);
    if (problem != null) return;
    final (start, end) = choice.resolve(ref.read(analyticsTodayProvider));
    widget.onChanged(start, end);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final today = ref.watch(analyticsTodayProvider);
    final range = (widget.start, widget.end);
    final period =
        PeriodPreset.values
            .map(PresetPeriod.new)
            .where((p) => DashboardChoice(period: p).resolve(today) == range)
            .firstOrNull ??
        CustomPeriod(widget.start, widget.end);
    final problem = _problem;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.xs,
      children: [
        AnalyticsPeriodChips(
          period: period,
          onChanged: _choose,
          keyPrefix: 'detail_period',
        ),
        if (problem != null)
          Text(
            switch (problem) {
              PeriodProblem.endBeforeStart =>
                l10n.analyticsPeriodEndBeforeStart,
              PeriodProblem.tooLong => l10n.analyticsPeriodTooLong,
            },
            key: const Key('detail_period_problem'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
      ],
    );
  }
}

String detailSortLabel(AppLocalizations l10n, DetailSort sort) =>
    switch (sort) {
      DetailSort.dateDesc => l10n.analyticsSortDateDesc,
      DetailSort.dateAsc => l10n.analyticsSortDateAsc,
      DetailSort.amountDesc => l10n.analyticsSortAmountDesc,
      DetailSort.amountAsc => l10n.analyticsSortAmountAsc,
      DetailSort.documentDesc => l10n.analyticsSortDocumentDesc,
      DetailSort.documentAsc => l10n.analyticsSortDocumentAsc,
      // Stock only, never offered in the drill-down sheet.
      _ => sort.wire,
    };
