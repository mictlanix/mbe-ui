import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/widgets/catalog_entity_picker.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/core/widgets/info_banner.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart' show toAppError;
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart'
    show holdsCost, kStockHistoryStart;
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/domain/ready_reports.dart'
    show canPickNeed;
import 'package:mbe_ui/features/analytics/presentation/analytics_scope.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_chart.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_definition_button.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_scope_text.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_table.dart';
import 'package:mbe_ui/features/analytics/presentation/history_missing_note.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/employee_list_item.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier_list_item.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// Below this width, at the normal text size, the scope line goes under the
/// "Definición" button instead of beside it.
const _scopeRowMinWidth = 400.0;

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

/// Explorar's result area (contracts/ui-contract.md): the view tabs, the
/// scope line, the notes, then the chart and the table, or the state that
/// replaces them. It does not scroll; the screen around it does.
///
/// The request is built here from [definition] (synchronously, through
/// `ExploreDefinition.toRequest`, so a tab change never drops the cached
/// answer) and
/// answered through `exploreResultProvider`. While it waits or loads, a
/// spinner stands for the result: the last answer never shows under a newer
/// definition (#560).
class ExploreResultView extends ConsumerStatefulWidget {
  const ExploreResultView({
    super.key,
    required this.definition,
    required this.catalog,
    required this.onViewChanged,
    this.notes = const [],
    this.waiting = false,
    this.onViewUncosted,
    this.onDefinitionChanged,
  });

  final ExploreDefinition definition;
  final ExploreCatalog catalog;

  /// What the address asked for that was not honoured (research R3).
  final List<DefinitionNote> notes;

  /// More changes may follow: the request is not sent yet, and the result
  /// shows as loading (#560).
  final bool waiting;

  /// The user picked another tab; the screen writes it into the definition.
  final ValueChanged<ExploreView> onViewChanged;

  /// Replaces what the coverage note's link does. Without it the link pushes
  /// the uncosted lines over the definition's period, facility and filters,
  /// and shows only to a user who holds cost and may open lines (FR-013).
  final VoidCallback? onViewUncosted;

  /// The user met a need (FR-018): the definition with the picked filter
  /// added and the need cleared. Without it the picker does nothing.
  final ValueChanged<ExploreDefinition>? onDefinitionChanged;

  @override
  ConsumerState<ExploreResultView> createState() => _ExploreResultViewState();
}

class _ExploreResultViewState extends ConsumerState<ExploreResultView> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = Theme.of(context).spacing;
    final definition = widget.definition;

    final children = <Widget>[];
    final unmet = definition.needs
        .where(
          (n) => !definition.filters.any((f) => f.dimension == n.dimension),
        )
        .firstOrNull;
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
    } else if (unmet != null) {
      state = _needChoice(l10n, spacing, unmet);
    } else {
      state = null;
    }

    final request = state == null && definition.isRunnable
        ? definition.toRequest(
            ref.watch(analyticsTodayProvider),
            ref.watch(analyticsScopeProvider(definition.onlyCommissions)),
            catalog: widget.catalog,
          )
        : null;
    final async = request == null || widget.waiting
        ? null
        : ref.watch(exploreResultProvider(request));

    final notes = _definitionNotes(l10n);
    if (state != null) {
      return _column(spacing, [...notes, state]);
    }
    // simplified: a scoped user with no facility sends no request and shows
    // nothing yet.
    if (request == null) return _column(spacing, notes);

    children.add(_tabs(l10n, spacing));
    if (async == null || async.isLoading) {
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
    if (async.hasError) {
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

    final result = async.requireValue;
    children.add(
      _ScopeLine(
        definition: definition,
        catalog: widget.catalog,
        request: request,
        result: result,
      ),
    );
    children.addAll(notes);
    children.addAll(_resultNotes(l10n, definition, result));
    if (_isEmpty(definition, result)) {
      // The note already says why there is nothing (#556).
      if (result.missingMonthEnds.isEmpty) {
        children.add(_empty(l10n, definition));
      }
      return _column(spacing, children);
    }
    final view = _effectiveView(definition);
    if (view != ExploreView.table) {
      children.add(
        ExploreChart(
          definition: definition,
          result: result,
          catalog: widget.catalog,
        ),
      );
    }
    if (view != ExploreView.heatmap) {
      children.add(
        ExploreTable(
          definition: definition,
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

  /// "Este reporte necesita …" with the picker for [need] inline (FR-018);
  /// the picker shows only with its right (083's rule). Picking adds the
  /// filter with its name and clears the need.
  Widget _needChoice(AppLocalizations l10n, Spacing spacing, NeedChoice need) {
    final d = need.dimension;
    final label = dimensionLabel(
      l10n,
      wireOf(d),
      widget.catalog.dimensions[d]?.fallbackLabel,
    );
    void pick(String value, String name) {
      final definition = widget.definition;
      widget.onDefinitionChanged?.call(
        definition.copyWith(
          filters: [
            ...definition.filters,
            ExploreFilter(dimension: d, value: value, label: name),
          ],
          needs: {...definition.needs}..remove(need),
        ),
      );
    }

    final pickerKey = Key('explore_need_${need.urlValue}');
    final Widget? picker = !canPickNeed(ref.watch(accessControlProvider), need)
        ? null
        : switch (need) {
            NeedChoice.customer => CatalogEntityPicker<CustomerListItem>(
              key: pickerKey,
              label: label,
              displayStringForOption: (c) => c.name,
              optionsBuilder: (search) async =>
                  (await ref
                          .read(customerRepositoryProvider)
                          .list(search: search.isEmpty ? null : search))
                      .items,
              onSelected: (c) => pick('${c.customerId}', c.name),
            ),
            NeedChoice.salesperson => CatalogEntityPicker<EmployeeListItem>(
              key: pickerKey,
              label: label,
              displayStringForOption: (e) => e.fullName,
              optionsBuilder: (search) async =>
                  (await ref
                          .read(employeeRepositoryProvider)
                          .list(
                            search: search.isEmpty ? null : search,
                            salesPerson: true,
                          ))
                      .items,
              onSelected: (e) => pick('${e.employeeId}', e.fullName),
            ),
            NeedChoice.supplier => CatalogEntityPicker<SupplierListItem>(
              key: pickerKey,
              label: label,
              displayStringForOption: (s) => '${s.code} — ${s.name}',
              optionsBuilder: (search) async =>
                  (await ref
                          .read(supplierRepositoryProvider)
                          .list(search: search.isEmpty ? null : search))
                      .items,
              onSelected: (s) => pick('${s.supplierId}', s.name),
            ),
          };
    return Column(
      key: const Key('explore_needs_choice'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sm,
      children: [
        _Message(
          text: l10n.analyticsExploreNeedsChoice(switch (need) {
            NeedChoice.customer => l10n.analyticsExploreNeedCustomer,
            NeedChoice.salesperson => l10n.analyticsExploreNeedSalesperson,
            NeedChoice.supplier => l10n.analyticsExploreNeedSupplier,
          }),
        ),
        ?picker,
      ],
    );
  }

  Widget _tabs(AppLocalizations l10n, Spacing spacing) {
    final shape = widget.definition.chartShape;
    final noChart = shape == ChartShape.none;
    final noChartText = widget.definition.heatmapNeedsOneMeasure
        ? l10n.analyticsExploreHeatmapOneMeasure
        : l10n.analyticsExploreNoChart;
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
              tooltip: noChart ? noChartText : null,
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
            noChartText,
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
          l10n.analyticsExploreDroppedDimensions(n.count)
        else if (n is DroppedFilters)
          l10n.analyticsExploreDroppedFilters(n.count),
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
    final onViewUncosted = widget.onViewUncosted ?? _uncostedLines(definition);
    final grainRaised =
        definition.hasDate &&
        result.effectiveGrain != null &&
        result.effectiveGrain != definition.grain;
    // Spec 088 research R5: 2025's month-end balances may read low. The end
    // is the server's when it sent one, else the definition's.
    final end =
        result.end ??
        DashboardChoice(
          period: definition.period,
        ).resolve(ref.watch(analyticsTodayProvider)).$2;
    final receivablesBalance = definition.measures.any((m) {
      final measure = widget.catalog.measure(m);
      return measure != null &&
          measure.isBalance &&
          measure.family == api.Family.receivables;
    });
    return [
      if (result.missingMonthEnds.isNotEmpty)
        HistoryMissingNote(
          key: const Key('explore_history_missing'),
          monthEnds: result.missingMonthEnds,
        ),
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
            if (onViewUncosted != null)
              TextButton(
                key: const Key('explore_note_coverage_link'),
                onPressed: onViewUncosted,
                child: Text(l10n.analyticsExploreNoteCoverageLink),
              ),
          ],
        ),
      if (grainRaised)
        InfoBanner(
          key: const Key('explore_note_grain'),
          message: l10n.analyticsExploreNoteGrain,
        ),
      if (receivablesBalance && end.year == 2025)
        InfoBanner(
          key: const Key('explore_receivables_2025_note'),
          message: l10n.analyticsExploreReceivables2025Note,
        ),
    ];
  }

  /// Pushes the lines sold without cost over [definition]'s period, facility
  /// and filters; null when the user lacks cost or may not open lines.
  VoidCallback? _uncostedLines(ExploreDefinition definition) {
    final access = ref.watch(accessControlProvider);
    if (!holdsCost(access) || !canOpenDetail(access, api.DetailKind.lines)) {
      return null;
    }
    final (start, end) = DashboardChoice(
      period: definition.period,
    ).resolve(ref.watch(analyticsTodayProvider));
    final query = DetailQuery(
      kind: api.DetailKind.lines,
      flag: api.DetailFlag.withoutCost,
      start: start,
      end: end,
      facilityId: definition.facility,
      vat: definition.vatIncluded
          ? api.VatTreatment.included
          : api.VatTreatment.excluded,
      filters: [
        for (final f in definition.filters)
          (dimension: f.dimension, value: f.value),
      ],
    );
    return () => context.push(query.toUri(analyticsDetailPath).toString());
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

/// The period, the comparison period, the branch, the filters, the VAT
/// treatment and the time the server computed the answer (FR-012), after the
/// "Definición" button (#562). A phone has no button: the one at the top of
/// the screen already says and opens the definition.
class _ScopeLine extends ConsumerWidget {
  const _ScopeLine({
    required this.definition,
    required this.catalog,
    required this.request,
    required this.result,
  });

  final ExploreDefinition definition;
  final ExploreCatalog catalog;
  final api.AnalyticsQueryRequest request;
  final ExploreResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final id = request.facility;
    final branch = id == null
        ? l10n.analyticsAllBranches
        : ref.watch(facilityDisplayNameProvider(id)).value ??
              entityRef(l10n, EntityKind.facility, id);
    final text = Text(
      exploreScopeText(
        l10n: l10n,
        fmt: ref.watch(formattersProvider),
        definition: definition,
        catalog: catalog,
        today: ref.watch(analyticsTodayProvider),
        branch: branch,
        filters: exploreFilterTexts(l10n, ref, definition),
        result: result,
      ),
      key: const Key('explore_scope'),
      style: theme.textTheme.bodyMedium,
    );
    if (LayoutBreakpoints.isCompact(context)) return text;
    final button = ExploreDefinitionButton(
      definition: definition,
      catalog: catalog,
      grain: result.effectiveGrain,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // Beside the button the line needs room for a few words.
        final stacked =
            constraints.maxWidth <
            MediaQuery.textScalerOf(context).scale(_scopeRowMinWidth);
        return stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [button, text],
              )
            : Row(
                spacing: theme.spacing.xs,
                children: [
                  button,
                  Expanded(child: text),
                ],
              );
      },
    );
  }
}
