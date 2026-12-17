import 'dart:async';

import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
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

  /// What the address asked for that was not honoured (research R3); empty
  /// for a remembered or default definition.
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
  if (stored != null && stored.measures.isNotEmpty) {
    return ExploreStart(definition: stored, fromStore: true);
  }
  return ExploreStart(definition: defaultExploreDefinition(catalog));
}

/// [definition] as a server request, scoped to the user's branches as
/// Tablero is (`accountsScopeProvider`, research R6). Null when it cannot run
/// (no measure, an unmet need) or for a scoped user with no facility.
@riverpod
Future<api.AnalyticsQueryRequest?> exploreRequest(
  Ref ref,
  ExploreDefinition definition,
) async {
  if (!definition.isRunnable) return null;
  final catalog = await ref.watch(exploreCatalogProvider.future);
  return definition.toRequest(
    ref.watch(analyticsTodayProvider),
    ref.watch(accountsScopeProvider),
    catalog: catalog,
  );
}

/// The server's answer for one request (research R14). Auto-dispose and keyed
/// by the request: the screen watches only the current key, so a superseded
/// request's member is disposed and its late answer is never observed.
@riverpod
Future<ExploreResult> exploreResult(
  Ref ref,
  api.AnalyticsQueryRequest request,
) => ref.watch(analyticsRepositoryProvider).query(request);

/// How long typed fields (top N, stock days) wait before applying (R14).
const kExploreDebounce = Duration(milliseconds: 400);

/// Runs the last action given to [call] once [delay] has passed with no
/// newer call (research R14). Owned by a widget's state; [dispose] it there.
class Debouncer {
  Debouncer({this.delay = kExploreDebounce});

  final Duration delay;
  Timer? _timer;
  void Function()? _action;

  /// Whether an action is waiting.
  bool get isPending => _timer?.isActive ?? false;

  /// Schedules [action], replacing any waiting one.
  void call(void Function() action) {
    _timer?.cancel();
    _action = action;
    _timer = Timer(delay, _run);
  }

  /// Runs the waiting action now, if any (for example on submit).
  void flush() {
    if (isPending) _run();
  }

  /// Drops the waiting action.
  void cancel() {
    _timer?.cancel();
    _action = null;
  }

  void dispose() => cancel();

  void _run() {
    _timer?.cancel();
    final action = _action;
    _action = null;
    action?.call();
  }
}
