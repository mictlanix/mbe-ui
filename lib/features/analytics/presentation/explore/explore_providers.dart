import 'dart:async';

import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/data/explore_definition_store.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';

part 'explore_providers.g.dart';

/// The analytics catalog, read once per session (research R4). It serves
/// Tablero's units, the Explorar panel and the Reportes listing. A catalog
/// the server refuses (`auth.forbidden`) is empty.
@Riverpod(keepAlive: true)
Future<ExploreCatalog> exploreCatalog(Ref ref) async {
  ref.watch(sessionKeyProvider);
  try {
    return await ref.watch(analyticsRepositoryProvider).catalog();
  } on AppError catch (e) {
    if (e.problem?.code == api.ErrorCode.authPeriodForbidden) {
      return const ExploreCatalog();
    }
    rethrow;
  }
}

/// The definition Explorar opens with, and where it came from.
class ExploreStart {
  const ExploreStart({
    required this.definition,
    this.notes = const [],
    this.fromStore = false,
  });

  final ExploreDefinition definition;

  /// What the address asked for that was not honoured (research R3); for a
  /// remembered definition, only the filters it lost.
  final List<DefinitionNote> notes;

  /// The address carried no measure and the remembered definition was used
  /// (FR-021a). The screen writes it to the address.
  final bool fromStore;
}

/// The starting definition when nothing is in the address or remembered
/// (FR-021a): Ventas netas by month, Este mes against the previous period; or
/// the catalog's first measure for a user without it, by month only when
/// that measure accepts `date`. An empty catalog gives no measure.
ExploreDefinition defaultExploreDefinition(ExploreCatalog catalog) {
  final measure =
      catalog.measure(api.MeasureKey.netSales) ?? catalog.measures.firstOrNull;
  if (measure == null) return const ExploreDefinition();
  final byDate =
      catalog.dimensions.containsKey(api.DimensionKey.date) &&
      measure.dimensions.contains(api.DimensionKey.date);
  return ExploreDefinition(
    measures: [measure.key],
    dimensions: [if (byDate) api.DimensionKey.date],
  );
}

/// The route's [query] decoded against the catalog (research R3). An address
/// with no `m` opens the remembered definition (FR-021a), when it still has a
/// measure the catalog offers, and otherwise [defaultExploreDefinition].
@riverpod
Future<ExploreStart> exploreDefinition(Ref ref, ListQuery query) async {
  final catalog = await ref.watch(exploreCatalogProvider.future);
  final today = ref.watch(analyticsTodayProvider);
  if (query.facetValues('m').isNotEmpty) {
    final (definition, notes) = ExploreDefinition.fromQuery(
      query,
      catalog,
      today,
    );
    return ExploreStart(definition: definition, notes: notes);
  }
  final stored = ref.watch(exploreDefinitionStoreProvider).read(catalog, today);
  if (stored case (
    final definition,
    final notes,
  ) when definition.measures.isNotEmpty) {
    return ExploreStart(definition: definition, notes: notes, fromStore: true);
  }
  return ExploreStart(definition: defaultExploreDefinition(catalog));
}

/// The server's answer for one request (research R14). Auto-dispose and keyed
/// by the request: the screen watches only the current key, so a superseded
/// request's member is disposed, which cancels it (#560), and its late answer
/// is never observed.
@riverpod
Future<ExploreResult> exploreResult(
  Ref ref,
  api.AnalyticsQueryRequest request,
) {
  final cancelled = Completer<void>();
  ref.onDispose(cancelled.complete);
  return ref
      .watch(analyticsRepositoryProvider)
      .query(request, cancelled: cancelled.future);
}
