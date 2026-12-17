import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart' show toAppError;
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_dashboard_screen.dart'
    show kStockHistoryStart;
import 'package:mbe_ui/features/analytics/presentation/explore/explore_chart.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_table.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The view the result opens on: the chosen one when the definition's shape
/// allows it, otherwise the table alone (research R6).
ExploreView _effectiveView(ExploreDefinition d) {
  final shape = d.chartShape;
  return switch (d.view) {
    ExploreView.heatmap when shape == ChartShape.heatmap => ExploreView.heatmap,
    ExploreView.table => ExploreView.table,
    _ =>
      shape == ChartShape.none ? ExploreView.table : ExploreView.chartAndTable,
  };
}

/// The previous period of the same length, or the same dates a year earlier
/// (Feb 29 → 28), as the server computes it (engine.py `comparison_period`).
(DateTime, DateTime) _comparisonPeriod(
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

/// Explorar's result area (contracts/ui-contract.md): the view tabs, the
/// scope line, the notes, then the chart and the table, or the state that
/// replaces them. It does not scroll; the screen around it does.
///
/// The request is built here from [definition] (as `exploreRequestProvider`
/// does, synchronously, so a tab change never drops the cached answer) and
/// answered through `exploreResultProvider`. While a newer request loads,
/// the last answer stays on screen with a progress bar (research R14).
class ExploreResultView extends ConsumerStatefulWidget {
  const ExploreResultView({
    super.key,
    required this.definition,
    required this.catalog,
    required this.onViewChanged,
    this.notes = const [],
    this.onViewUncosted,
  });

  final ExploreDefinition definition;
  final ExploreCatalog catalog;

  /// What the address asked for that was not honoured (research R3).
  final List<DefinitionNote> notes;

  /// The user picked another tab; the screen writes it into the definition.
  final ValueChanged<ExploreView> onViewChanged;

  /// Opens the uncosted lines from the coverage note (T026); without it the
  /// note has no link.
  final VoidCallback? onViewUncosted;

  @override
  ConsumerState<ExploreResultView> createState() => _ExploreResultViewState();
}

class _ExploreResultViewState extends ConsumerState<ExploreResultView> {
  /// The last answer shown and the definition it answered.
  (ExploreDefinition, ExploreResult)? _last;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final definition = widget.definition;

    final children = <Widget>[];
    final Widget? state;
    if (widget.catalog.measures.isEmpty) {
      state = _Message(
        key: const Key('explore_no_measures'),
        text: l10n.analyticsExploreNoMeasures,
      );
    } else if (definition.measures.isEmpty) {
      state = _Message(
        key: const Key('explore_empty_definition'),
        text: l10n.analyticsExploreEmptyDefinition,
      );
    } else {
      state = null;
    }

    final request = state == null && definition.isRunnable
        ? definition.toRequest(
            ref.watch(analyticsTodayProvider),
            ref.watch(accountsScopeProvider),
            catalog: widget.catalog,
          )
        : null;
    final async = request == null
        ? null
        : ref.watch(exploreResultProvider(request));
    if (async != null && async.hasValue && !async.isLoading) {
      _last = (definition, async.requireValue);
    }

    final notes = _definitionNotes(l10n);
    if (state != null) {
      return _column(spacing, [...notes, state]);
    }
    // simplified: an unmet need (T022) or a scoped user with no facility
    // sends no request and shows nothing yet.
    if (request == null || async == null) return _column(spacing, notes);

    children.add(_tabs(l10n, spacing));
    if (async.hasError && !async.isLoading) {
      children.addAll([
        ...notes,
        ErrorBanner(
          key: const Key('explore_error'),
          error: toAppError(async.error),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            key: const Key('explore_retry'),
            onPressed: () => ref.invalidate(exploreResultProvider(request)),
            child: Text(l10n.analyticsExploreRetry),
          ),
        ),
      ]);
      return _column(spacing, children);
    }

    final last = _last;
    if (last == null) {
      children.addAll([
        ...notes,
        Padding(
          key: const Key('explore_loading'),
          padding: EdgeInsets.all(spacing.lg),
          child: const Center(child: CircularProgressIndicator()),
        ),
      ]);
      return _column(spacing, children);
    }

    final (shownDefinition, result) = last;
    if (async.isLoading) {
      children.add(
        Row(
          key: const Key('explore_updating'),
          spacing: spacing.sm,
          children: [
            const Expanded(child: LinearProgressIndicator()),
            Text(l10n.analyticsExploreUpdating),
          ],
        ),
      );
    }
    children.add(
      _ScopeLine(definition: shownDefinition, request: request, result: result),
    );
    children.addAll(notes);
    children.addAll(_resultNotes(l10n, shownDefinition, result));
    if (_isEmpty(shownDefinition, result)) {
      children.add(_empty(l10n, shownDefinition));
      return _column(spacing, children);
    }
    final view = _effectiveView(definition);
    if (view != ExploreView.table) {
      children.add(
        ExploreChart(
          definition: shownDefinition,
          result: result,
          catalog: widget.catalog,
        ),
      );
    }
    if (view != ExploreView.heatmap) {
      children.add(
        ExploreTable(
          definition: shownDefinition,
          result: result,
          catalog: widget.catalog,
        ),
      );
    }
    return _column(spacing, children);
  }

  Widget _column(Spacing spacing, List<Widget> children) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: spacing.sm,
    children: children,
  );

  Widget _tabs(AppLocalizations l10n, Spacing spacing) {
    final shape = widget.definition.chartShape;
    final noChart = shape == ChartShape.none;
    return Wrap(
      spacing: spacing.sm,
      runSpacing: spacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<ExploreView>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: ExploreView.chartAndTable,
              enabled: !noChart,
              tooltip: noChart ? l10n.analyticsExploreNoChart : null,
              label: Text(
                l10n.analyticsExploreViewChartTable,
                key: const Key('explore_view_chartAndTable'),
              ),
            ),
            ButtonSegment(
              value: ExploreView.table,
              label: Text(
                l10n.analyticsExploreViewTable,
                key: const Key('explore_view_table'),
              ),
            ),
            if (shape == ChartShape.heatmap)
              ButtonSegment(
                value: ExploreView.heatmap,
                label: Text(
                  l10n.analyticsExploreViewHeatmap,
                  key: const Key('explore_view_heatmap'),
                ),
              ),
          ],
          selected: {_effectiveView(widget.definition)},
          onSelectionChanged: (s) => widget.onViewChanged(s.single),
        ),
        if (noChart)
          Text(
            l10n.analyticsExploreNoChart,
            key: const Key('explore_no_chart'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }

  /// The dropped and clamped notes from the address (research R3).
  List<Widget> _definitionNotes(AppLocalizations l10n) {
    final items = [
      for (final n in widget.notes)
        if (n is DroppedMeasures)
          l10n.analyticsExploreDroppedMeasures(n.count)
        else if (n is DroppedDimensions)
          l10n.analyticsExploreDroppedDimensions(n.count),
    ];
    return [
      if (items.isNotEmpty)
        InfoBanner(
          key: const Key('explore_note_dropped'),
          message: l10n.analyticsExploreNoteDropped(items.join(', ')),
        ),
      if (widget.notes.any((n) => n is ClampedPeriod))
        InfoBanner(
          key: const Key('explore_note_clamped'),
          message: l10n.analyticsExploreNoteClamped,
        ),
    ];
  }

  /// The notes the answer calls for (FR-013, research R13).
  List<Widget> _resultNotes(
    AppLocalizations l10n,
    ExploreDefinition definition,
    ExploreResult result,
  ) {
    final fmt = ref.watch(formattersProvider);
    final shown = exploreShownMeasures(definition, result, widget.catalog);
    final margin =
        shown.contains(api.MeasureKey.grossMargin) ||
        shown.contains(api.MeasureKey.marginPct);
    final coverage = result.coverage;
    final parsed = coverage == null ? null : Decimal.tryParse(coverage);
    final showCoverage = margin && parsed != null && parsed < Decimal.one;
    final grainRaised =
        definition.hasDate &&
        result.effectiveGrain != null &&
        result.effectiveGrain != definition.grain;
    return [
      if (result.overlapping)
        InfoBanner(
          key: const Key('explore_note_overlap'),
          message: l10n.analyticsExploreNoteOverlap,
        ),
      if (showCoverage)
        Column(
          key: const Key('explore_note_coverage'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InfoBanner(
              message: l10n.analyticsExploreNoteCoverage(
                fmt.display.percent(coverage),
              ),
            ),
            if (widget.onViewUncosted != null)
              TextButton(
                key: const Key('explore_note_coverage_link'),
                onPressed: widget.onViewUncosted,
                child: Text(l10n.analyticsExploreNoteCoverageLink),
              ),
          ],
        ),
      if (grainRaised)
        InfoBanner(
          key: const Key('explore_note_grain'),
          message: l10n.analyticsExploreNoteGrain,
        ),
    ];
  }

  /// No row and nothing in Otros; without dimensions, also no total figure.
  bool _isEmpty(ExploreDefinition definition, ExploreResult result) =>
      result.rows.isEmpty &&
      result.others == null &&
      (definition.dimensions.isNotEmpty ||
          result.totals.values.values.every((v) => v == null));

  Widget _empty(AppLocalizations l10n, ExploreDefinition definition) {
    final fmt = ref.watch(formattersProvider);
    final (start, _) = DashboardChoice(
      period: definition.period,
    ).resolve(ref.watch(analyticsTodayProvider));
    final beforeHistory =
        start.isBefore(kStockHistoryStart) &&
        definition.measures.any(
          (m) => widget.catalog.measure(m)?.family == api.Family.inventory,
        );
    return Padding(
      key: const Key('explore_empty_result'),
      padding: EdgeInsets.symmetric(vertical: Theme.of(context).spacing.xxl),
      child: Column(
        spacing: Theme.of(context).spacing.xs,
        children: [
          Text(
            l10n.analyticsExploreEmptyResult,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (beforeHistory)
            Text(
              l10n.analyticsNoDataStockHistory(
                fmt.display.date(kStockHistoryStart),
              ),
              key: const Key('explore_empty_history'),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}

/// A centered message standing for the result.
class _Message extends StatelessWidget {
  const _Message({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: theme.spacing.xxl),
      child: Text(
        text,
        style: theme.textTheme.titleMedium,
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// The period, the comparison period, the branch, the VAT treatment and the
/// time the server computed the answer (FR-012).
class _ScopeLine extends ConsumerWidget {
  const _ScopeLine({
    required this.definition,
    required this.request,
    required this.result,
  });

  final ExploreDefinition definition;
  final api.AnalyticsQueryRequest request;
  final ExploreResult result;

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
    final (start, end) = DashboardChoice(
      period: definition.period,
    ).resolve(ref.watch(analyticsTodayProvider));
    final id = request.facility;
    final branch = id == null
        ? l10n.analyticsAllBranches
        : ref.watch(facilityDisplayNameProvider(id)).value ??
              entityRef(l10n, EntityKind.facility, id);
    final (cmpStart, cmpEnd) = _comparisonPeriod(
      start,
      end,
      definition.comparison,
    );
    final parts = [
      range(start, end),
      if (definition.comparison != ExploreComparison.none)
        l10n.analyticsExploreScopeComparison(range(cmpStart, cmpEnd)),
      branch,
      definition.vatIncluded
          ? l10n.analyticsVatIncluded
          : l10n.analyticsVatExcluded,
      l10n.analyticsExploreScopeComputed(fmt.display.dateTime(result.asOf)),
    ];
    return Text(
      parts.join(' · '),
      key: const Key('explore_scope'),
      style: theme.textTheme.bodyMedium,
    );
  }
}
