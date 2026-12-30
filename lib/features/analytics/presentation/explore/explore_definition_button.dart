import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_labels.dart';
import 'package:mbe_ui/features/analytics/presentation/filter_value_name.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The definition window's widest, in logical pixels.
const _maxWidth = 480.0;

/// "Definición" beside the result's scope line (#562): a small read-only
/// window with the measures, groupings, filters, order and row limit of the
/// result on screen. What is not set has no row.
class ExploreDefinitionButton extends ConsumerStatefulWidget {
  const ExploreDefinitionButton({
    super.key,
    required this.definition,
    required this.catalog,
    this.grain,
  });

  final ExploreDefinition definition;
  final ExploreCatalog catalog;

  /// The date grain the server answered with, when it sent one.
  final api.Grain? grain;

  @override
  ConsumerState<ExploreDefinitionButton> createState() =>
      _ExploreDefinitionButtonState();
}

class _ExploreDefinitionButtonState
    extends ConsumerState<ExploreDefinitionButton> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  /// A click doesn't focus the button, and Escape closes the window only from
  /// the focused button: the window itself has nothing to focus.
  void _toggle(MenuController controller) {
    if (controller.isOpen) {
      controller.close();
    } else {
      _focusNode.requestFocus();
      controller.open();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ExploreDefinitionButton(:definition, :catalog, :grain) = widget;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = theme.spacing;

    String measure(api.MeasureKey m) =>
        measureLabel(l10n, wireOf(m), catalog.measure(m)?.fallbackLabel);
    String dimension(api.DimensionKey d) =>
        dimensionLabel(l10n, wireOf(d), catalog.dimensions[d]?.fallbackLabel);

    final filters = <api.DimensionKey, List<String>>{};
    for (final f in definition.filters) {
      (filters[f.dimension] ??= []).add(
        filterValueText(
          l10n,
          ref,
          f.dimension,
          f.value,
          name: f.label,
          commissions: definition.onlyCommissions,
        ),
      );
    }
    final sort = definition.sort;
    final sortName = sort == null
        ? null
        : definition.measures
                  .where((m) => wireOf(m) == sort.key)
                  .map(measure)
                  .firstOrNull ??
              definition.dimensions
                  .where((d) => wireOf(d) == sort.key)
                  .map(dimension)
                  .firstOrNull ??
              sort.key;
    final top = definition.top;

    final rows = [
      (
        'measures',
        l10n.analyticsExploreMeasures,
        definition.measures.map(measure).join(', '),
      ),
      if (definition.dimensions.isNotEmpty)
        (
          'dimensions',
          l10n.analyticsExploreGroupBy,
          [
            for (final d in definition.dimensions)
              d == api.DimensionKey.date
                  ? '${dimension(d)} (${grainLabel(l10n, grain ?? definition.grain)})'
                  : dimension(d),
          ].join(', '),
        ),
      if (filters.isNotEmpty)
        (
          'filters',
          l10n.analyticsExploreFilters,
          [
            for (final MapEntry(:key, :value) in filters.entries)
              '${dimension(key)}: ${value.join(', ')}',
          ].join('\n'),
        ),
      if (sort != null)
        (
          'sort',
          l10n.analyticsExploreSortBy,
          sort.descending
              ? l10n.analyticsExploreSortDescending(sortName!)
              : l10n.analyticsExploreSortAscending(sortName!),
        ),
      if (top != null)
        (
          'top',
          l10n.analyticsExploreShow,
          definition.showOthers
              ? l10n.analyticsExploreDefinitionTopOthers(top)
              : l10n.analyticsExploreDefinitionTop(top),
        ),
    ];

    return MenuAnchor(
      childFocusNode: _focusNode,
      builder: (_, controller, _) => TextButton.icon(
        key: const Key('explore_definition'),
        icon: const Icon(Icons.tune),
        label: Text(l10n.analyticsExploreSummary),
        focusNode: _focusNode,
        onPressed: () => _toggle(controller),
      ),
      menuChildren: [
        ConstrainedBox(
          key: const Key('explore_definition_window'),
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.md,
              vertical: spacing.xs,
            ),
            child: Table(
              columnWidths: const {
                0: IntrinsicColumnWidth(),
                // As wide as its text, wrapping at the window's widest.
                1: IntrinsicColumnWidth(flex: 1),
              },
              children: [
                for (final (name, label, value) in rows)
                  TableRow(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          top: spacing.xs,
                          bottom: spacing.xs,
                          right: spacing.md,
                        ),
                        child: Text(
                          label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: spacing.xs),
                        child: Text(
                          value,
                          key: Key('explore_definition_$name'),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
