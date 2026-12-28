import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/features/accounts/data/receivables_analytics_repository_impl.dart';
import 'package:mbe_ui/features/accounts/domain/accounts_filter.dart';
import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';

part 'collection_performance_provider.g.dart';

/// Whether the user holds the receivables analytics family: Read on
/// AccountsReceivable (18) or CustomerDebtReport (46). Without it the
/// collection figures are absent and [collectionPerformanceProvider] is
/// never watched.
bool canSeeCollection(AccessControlService access) =>
    heldFamilies(access).contains(AnalyticsFamily.receivables);

/// The collection provider's key for [filter]: its period, branch, agent
/// and customer only, so paging, sorting and "Solo vencidos" do not ask again.
CollectionKey collectionKeyOf(AccountsFilter filter) => CollectionKey(
  collectionPeriod: filter.collectionPeriod,
  facilityId: filter.facilityId,
  salesAgentId: filter.salesAgentId,
  customerId: filter.partyId,
);

/// Cuentas por cobrar's collection figures (spec 088 US1): one analytics query
/// per key, dropped when the screen leaves.
///
/// The branch follows the summary's rule (spec 083 research R6): a wide user's
/// own choice, a scoped user's facility always. The screen must not watch
/// this for [NoFacilityScope], nor without [canSeeCollection].
@riverpod
Future<CollectionPerformance> collectionPerformance(
  Ref ref,
  CollectionKey key,
) {
  if (!canSeeCollection(ref.watch(accessControlProvider))) {
    throw StateError('The collection figures need a receivables right');
  }
  final int? facilityId = switch (ref.watch(accountsScopeProvider)) {
    WideAccountsScope() => key.facilityId,
    ScopedAccountsScope(:final facilityId) => facilityId,
    NoFacilityScope() => throw StateError(
      'The collection figures must not load for a user with no facility',
    ),
  };
  return ref
      .watch(receivablesAnalyticsRepositoryProvider)
      .collection(
        key.collectionPeriod,
        ref.watch(analyticsTodayProvider),
        facilityId: facilityId,
        salesAgentId: key.salesAgentId,
        customerId: key.customerId,
      );
}
