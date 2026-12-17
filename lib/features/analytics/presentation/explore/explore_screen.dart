import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/layout/breakpoints.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/list_state_views.dart';
import 'package:mbe_ui/features/analytics/data/explore_definition_store.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_definition_panel.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_result_view.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The definition panel's column width on Medium and wider (research R18).
const kExplorePanelWidth = 320.0;

/// Explorar (spec 086 US1, contracts/ui-contract.md "ExploreScreen"). Gated
/// at the route by any measure family's read right.
///
/// The shell's app bar carries the title, as on Tablero; the screen's own
/// title row holds its actions. Below it, the definition panel sits in a
/// left column and the result fills the rest (research R18).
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

  @override
  void didUpdateWidget(ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) _writingAddress = false;
  }

  /// Remembers [next] and puts it in the address.
  void _apply(ExploreDefinition next) {
    setState(() => _shown = ExploreStart(definition: next));
    unawaited(ref.read(exploreDefinitionStoreProvider).write(next));
    context.replace(next.toQuery().toUri(analyticsExplorePath).toString());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final catalog = ref.watch(exploreCatalogProvider);
    final start = ref.watch(exploreDefinitionProvider(widget.query));
    if (start.hasValue && !start.isLoading) {
      final value = start.requireValue;
      if (!identical(value, _adopted)) _shown = _adopted = value;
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

    // Exportar… (T029) joins here.
    final actions = <Widget>[];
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

  /// A remembered or default definition goes into the address once, so the
  /// address can be shared (FR-021a). A definition with no measure has
  /// nothing to write.
  void _writeAddressOnce(ExploreStart? start) {
    if (_writingAddress || start == null) return;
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
      onChanged: _apply,
    );
    final result = ExploreResultView(
      definition: shown.definition,
      catalog: catalog,
      notes: shown.notes,
      onViewChanged: (v) => _apply(shown.definition.copyWith(view: v)),
      onDefinitionChanged: _apply,
    );
    final padding = EdgeInsets.all(spacing.cardPadding);

    // Compact stacks the panel above the result for now; T032 replaces this
    // with the summary button and the sheet.
    if (LayoutBreakpoints.isCompact(context)) {
      return SingleChildScrollView(
        key: const Key('explore_scroll'),
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing.sectionGap,
          children: [panel, result],
        ),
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
