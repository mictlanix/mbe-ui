import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/filter_field_grid.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Writes [query] to the drill-down's address. The page was pushed over
/// Tablero, so it replaces itself rather than `go`, which would drop Tablero
/// from under it; back then still returns there, filters intact (as the
/// pushed Kardex does).
void goToDetail(BuildContext context, DetailQuery query) =>
    context.replace(query.toUri(analyticsDetailPath).toString());

/// The drill-down's badged filters button (constitution §VI): its panel holds
/// only "Ordenar por" (research R12). The badge counts a sort other than the
/// default. A sort change goes back to the first page.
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
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// "Ordenar por": the six server orders (research R12).
class AnalyticsDetailFiltersPanel extends StatelessWidget {
  const AnalyticsDetailFiltersPanel({
    super.key,
    required this.sort,
    required this.onChanged,
  });

  final DetailSort sort;
  final ValueChanged<DetailSort> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return FilterFieldGrid(
      children: [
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
                for (final s in DetailSort.values)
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

String detailSortLabel(AppLocalizations l10n, DetailSort sort) =>
    switch (sort) {
      DetailSort.dateDesc => l10n.analyticsSortDateDesc,
      DetailSort.dateAsc => l10n.analyticsSortDateAsc,
      DetailSort.amountDesc => l10n.analyticsSortAmountDesc,
      DetailSort.amountAsc => l10n.analyticsSortAmountAsc,
      DetailSort.documentDesc => l10n.analyticsSortDocumentDesc,
      DetailSort.documentAsc => l10n.analyticsSortDocumentAsc,
    };
