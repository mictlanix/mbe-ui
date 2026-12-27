import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/entity_ref.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_sheet.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/data/explore_definition_store.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/domain/saved_view_target.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_definition_panel.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_result_view.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_scope_text.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/views/save_view_button.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The definition panel's column width on Medium and wider (research R18).
const kExplorePanelWidth = 320.0;

/// How long the request waits after the panel's last change, so a run of
/// quick clicks sends one (#560). The panel itself reacts at once.
const kExploreRequestDebounce = Duration(milliseconds: 600);

/// Explorar (spec 086 US1, contracts/ui-contract.md "ExploreScreen"). Gated
/// at the route by any measure family's read right.
///
/// The shell's app bar carries the title, as on Tablero; the screen's own
/// title row holds its actions. Below it, the definition panel sits in a
/// left column and the result fills the rest; on Compact the result fills
/// the screen and the title row's summary button opens the panel in a sheet
/// (research R18).
///
/// The definition lives in the URL (research R3). Every panel change is
/// remembered for the signed-in user and replaces the address, which
/// re-drives `exploreDefinitionProvider` and so the result (FR-008). An
/// address with no measure opens the remembered or default definition, which
/// is written to the address once so it can be shared (FR-021a).
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key, required this.query});

  final ListQuery query;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  /// The definition on screen. It is set at once on a change and kept while
  /// the new address decodes, so nothing flashes.
  ExploreStart? _shown;

  /// The provider's last answer taken into [_shown]. A change sets [_shown]
  /// before the address moves, so the old address's answer, still cached,
  /// must not be taken again.
  ExploreStart? _adopted;

  /// The remembered or default definition is being written to the address;
  /// set once per address.
  bool _writingAddress = false;

  /// The user's own change left no measure. Its address has no `m`, which
  /// on a fresh open means the remembered or default definition; here the
  /// empty definition stays on screen ("Elige al menos una medida") until a
  /// measure is chosen or an address with one arrives.
  bool _emptiedByUser = false;

  /// Runs while the result waits for the panel's last change (#560); null
  /// otherwise.
  Timer? _wait;

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) _writingAddress = false;
    if (widget.query.facetValues('m').isNotEmpty) _emptiedByUser = false;
  }

  /// Remembers [next] and puts it in the address. Its request goes out at
  /// once, or with [wait] after [kExploreRequestDebounce]. A change that asks
  /// the server for nothing new (the view, Otros) leaves the wait as it is.
  void _apply(ExploreDefinition next, {bool wait = false}) {
    _emptiedByUser = next.measures.isEmpty;
    if (_requestOf(next) != _requestOf(_shown?.definition)) {
      _stopWaiting();
      if (wait) {
        _wait = Timer(
          kExploreRequestDebounce,
          () => setState(() => _wait = null),
        );
      }
    }
    setState(() => _shown = ExploreStart(definition: next));
    unawaited(ref.read(exploreDefinitionStoreProvider).write(next));
    context.replace(next.toQuery().toUri(analyticsExplorePath).toString());
  }

  void _stopWaiting() {
    _wait?.cancel();
    _wait = null;
  }

  /// What [definition] asks the server, or null when it asks nothing.
  api.AnalyticsQueryRequest? _requestOf(ExploreDefinition? definition) {
    final catalog = ref.read(exploreCatalogProvider).value;
    if (definition == null || catalog == null || !definition.isRunnable) {
      return null;
    }
    return definition.toRequest(
      ref.read(analyticsTodayProvider),
      ref.read(accountsScopeProvider),
      catalog: catalog,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final catalog = ref.watch(exploreCatalogProvider);
    final start = ref.watch(exploreDefinitionProvider(widget.query));
    if (start.hasValue && !start.isLoading && !_emptiedByUser) {
      final value = start.requireValue;
      if (!identical(value, _adopted)) {
        _adopted = value;
        // Another address (a link, a saved view, going back) loads at once.
        if (_wait != null &&
            _requestOf(value.definition) != _requestOf(_shown?.definition)) {
          _stopWaiting();
        }
        // A remembered definition's note outlives its trip to the address,
        // which no longer has the filter that was dropped.
        final keepNotes =
            (_shown?.fromStore ?? false) &&
            _shown!.definition == value.definition &&
            value.notes.isEmpty;
        if (!keepNotes) _shown = value;
      }
    }

    final Widget body;
    final shown = _shown;
    if (catalog.hasError || start.hasError) {
      body = ListFailedView(
        error: toAppError(catalog.error ?? start.error),
        retryLabel: l10n.retryButton,
        onRetry: () => ref.invalidate(exploreCatalogProvider),
      );
    } else if (!catalog.hasValue || shown == null) {
      body = const Center(
        key: Key('explore_catalog_loading'),
        child: CircularProgressIndicator(),
      );
    } else {
      _writeAddressOnce(start.value);
      body = _layout(context, shown, catalog.requireValue);
    }

    final summary =
        LayoutBreakpoints.isCompact(context) &&
            catalog.hasValue &&
            shown != null
        ? Expanded(
            child: _SummaryButton(
              text: exploreSummaryText(
                l10n: l10n,
                fmt: ref.watch(formattersProvider),
                definition: shown.definition,
                catalog: catalog.requireValue,
              ),
              onPressed: () =>
                  _openSheet(l10n, shown.definition, catalog.requireValue),
            ),
          )
        : null;
    final actions = <Widget>[
      ?summary,
      if (catalog.hasValue && shown != null && shown.definition.isRunnable)
        Padding(
          padding: EdgeInsets.only(right: Theme.of(context).spacing.xs),
          child: SaveViewButton(
            key: const Key('explore_save_view'),
            target: ReportTarget.from(
              shown.definition,
              today: ref.watch(analyticsTodayProvider),
              scope: ref.watch(accountsScopeProvider),
            ),
          ),
        ),
      _ExportAction(
        onPressed: catalog.hasValue && shown != null
            ? _exportAction(l10n, shown.definition, catalog.requireValue)
            : null,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (actions.isNotEmpty)
          Padding(
            key: const Key('explore_title_row'),
            padding: EdgeInsets.fromLTRB(
              Theme.of(context).spacing.cardPadding,
              Theme.of(context).spacing.xs,
              Theme.of(context).spacing.cardPadding,
              0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: actions,
            ),
          ),
        Expanded(child: body),
      ],
    );
  }

  /// Opens the definition panel in a sheet (Compact, research R18). The
  /// panel edits a draft; Limpiar resets the draft to the default
  /// definition, and Aplicar applies the draft, all at once. Closing the
  /// sheet any other way discards it (#535).
  Future<void> _openSheet(
    AppLocalizations l10n,
    ExploreDefinition definition,
    ExploreCatalog catalog,
  ) async {
    final draft = ValueNotifier(definition);
    final applied = await showCatalogFilterSheet(
      context,
      title: l10n.analyticsExploreSummary,
      clearAllLabel: l10n.analyticsExploreClear,
      applyLabel: l10n.analyticsExploreApply,
      onClearAll: () => draft.value = defaultExploreDefinition(catalog),
      builder: (_) => ValueListenableBuilder(
        valueListenable: draft,
        builder: (_, value, _) => ExploreDefinitionPanel(
          definition: value,
          catalog: catalog,
          onChanged: (next) => draft.value = next,
        ),
      ),
    );
    final next = draft.value;
    draft.dispose();
    if (mounted && applied && next != definition) _apply(next);
  }

  /// Opens the export dialog for the result on screen (FR-022, research R15),
  /// or null while there is no result to export: no request, waiting, loading
  /// or failed, or a scoped user with no branch. The request is built as the result view builds it, so both
  /// watch the same `exploreResultProvider` member.
  VoidCallback? _exportAction(
    AppLocalizations l10n,
    ExploreDefinition definition,
    ExploreCatalog catalog,
  ) {
    if (!definition.isRunnable || _wait != null) return null;
    final today = ref.watch(analyticsTodayProvider);
    final request = definition.toRequest(
      today,
      ref.watch(accountsScopeProvider),
      catalog: catalog,
    );
    if (request == null) return null;
    final async = ref.watch(exploreResultProvider(request));
    if (!async.hasValue || async.isLoading || async.hasError) return null;
    final result = async.requireValue;
    return () {
      final id = request.facility;
      final branch = id == null
          ? l10n.analyticsAllBranches
          : ref.read(facilityDisplayNameProvider(id)).value ??
                entityRef(l10n, EntityKind.facility, id);
      showAnalyticsExportDialog(
        context,
        source: QueryExportSource(request),
        title: l10n.analyticsExploreTitle,
        // The file also holds "(others)" and the totals; the count is the
        // rows, as the PDF limit counts them.
        total: result.rows.length,
        scope: exploreScopeText(
          l10n: l10n,
          fmt: ref.read(formattersProvider),
          definition: definition,
          today: today,
          branch: branch,
          result: result,
        ),
      );
    };
  }

  /// A remembered or default definition goes into the address once, so the
  /// address can be shared (FR-021a). A definition with no measure has
  /// nothing to write.
  void _writeAddressOnce(ExploreStart? start) {
    if (_writingAddress || _emptiedByUser || start == null) return;
    if (widget.query.facetValues('m').isNotEmpty) return;
    if (start.definition.measures.isEmpty) return;
    _writingAddress = true;
    final to = start.definition
        .toQuery()
        .toUri(analyticsExplorePath)
        .toString();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.replace(to);
    });
  }

  Widget _layout(
    BuildContext context,
    ExploreStart shown,
    ExploreCatalog catalog,
  ) {
    final spacing = Theme.of(context).spacing;
    final panel = ExploreDefinitionPanel(
      definition: shown.definition,
      catalog: catalog,
      onChanged: (next) => _apply(next, wait: true),
      onTyped: _apply,
    );
    final result = ExploreResultView(
      definition: shown.definition,
      catalog: catalog,
      notes: shown.notes,
      waiting: _wait != null,
      onViewChanged: (v) => _apply(shown.definition.copyWith(view: v)),
      onDefinitionChanged: _apply,
    );
    final padding = EdgeInsets.all(spacing.cardPadding);

    // Compact: the result fills the screen; the definition opens in a sheet
    // from the summary button in the title row (research R18). The table
    // scrolls sideways inside itself, so the page never does.
    if (LayoutBreakpoints.isCompact(context)) {
      return SingleChildScrollView(
        key: const Key('explore_scroll'),
        padding: padding,
        child: result,
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: kExplorePanelWidth,
          child: SingleChildScrollView(
            key: const Key('explore_panel_scroll'),
            padding: padding,
            child: panel,
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: SingleChildScrollView(
            key: const Key('explore_result_scroll'),
            padding: padding,
            child: result,
          ),
        ),
      ],
    );
  }
}

/// The definition in one line (`explore_summary`): the measures, "por" and
/// the dimensions, the period and the comparison (contracts/ui-contract.md).
String exploreSummaryText({
  required AppLocalizations l10n,
  required AppFormatters fmt,
  required ExploreDefinition definition,
  required ExploreCatalog catalog,
}) {
  final measures = [
    for (final m in definition.measures)
      measureLabel(l10n, wireOf(m), catalog.measure(m)?.fallbackLabel),
  ].join(', ');
  final dimensions = [
    for (final d in definition.dimensions)
      dimensionLabel(l10n, wireOf(d), catalog.dimensions[d]?.fallbackLabel),
  ].join(', ');
  final period = switch (definition.period) {
    PresetPeriod(:final preset) => switch (preset) {
      PeriodPreset.today => l10n.analyticsPeriodToday,
      PeriodPreset.thisWeek => l10n.analyticsPeriodThisWeek,
      PeriodPreset.thisMonth => l10n.analyticsPeriodThisMonth,
      PeriodPreset.lastMonth => l10n.analyticsPeriodLastMonth,
      PeriodPreset.thisYear => l10n.analyticsPeriodThisYear,
    },
    CustomPeriod(:final start, :final end) => l10n.dateRangeFilterRange(
      fmt.display.date(start),
      fmt.display.date(end),
    ),
  };
  return [
    if (measures.isEmpty)
      l10n.analyticsExploreSummary
    else if (dimensions.isEmpty)
      measures
    else
      l10n.analyticsExploreSummaryBy(measures, dimensions),
    period,
    if (definition.comparison != ExploreComparison.none)
      l10n.analyticsExploreScopeComparison(switch (definition.comparison) {
        ExploreComparison.lastYear => l10n.analyticsCompareLastYear,
        _ => l10n.analyticsComparePrevious,
      }),
  ].join(' · ');
}

/// The Compact summary button: [text] cut to one line, in full in the
/// tooltip; it opens the definition sheet.
class _SummaryButton extends StatelessWidget {
  const _SummaryButton({required this.text, required this.onPressed});

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: text,
    child: TextButton.icon(
      key: const Key('explore_summary'),
      style: TextButton.styleFrom(alignment: AlignmentDirectional.centerStart),
      icon: const Icon(Icons.tune),
      label: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
      onPressed: onPressed,
    ),
  );
}

/// Exportar (`explore_export`): a tonal button on Expanded, an icon button
/// otherwise, as on 085's drill-down.
class _ExportAction extends StatelessWidget {
  const _ExportAction({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const key = Key('explore_export');
    if (!LayoutBreakpoints.isExpanded(context)) {
      return IconButton(
        key: key,
        icon: const Icon(Icons.download_outlined),
        tooltip: l10n.analyticsExport,
        onPressed: onPressed,
      );
    }
    return FilledButton.tonalIcon(
      key: key,
      icon: const Icon(Icons.download_outlined),
      label: Text(l10n.analyticsExport),
      onPressed: onPressed,
    );
  }
}
