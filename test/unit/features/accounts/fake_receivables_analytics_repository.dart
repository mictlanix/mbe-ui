import 'package:mbe_ui/features/accounts/domain/entities/collection_performance.dart';
import 'package:mbe_ui/features/accounts/domain/repositories/receivables_analytics_repository.dart';

import 'collection_fixtures.dart';

/// A scriptable [ReceivablesAnalyticsRepository]. Set [collectionResult], or
/// [collectionHandler] to throw or branch; every call is recorded.
class FakeReceivablesAnalyticsRepository
    implements ReceivablesAnalyticsRepository {
  CollectionPerformance collectionResult = aCollectionPerformance();

  Future<CollectionPerformance> Function(CollectionKey key)? collectionHandler;

  final collectionCalls = <CollectionKey>[];

  @override
  Future<CollectionPerformance> collection(
    CollectionPeriod period,
    DateTime today, {
    int? facilityId,
    int? salesAgentId,
    int? customerId,
  }) async {
    final key = CollectionKey(
      collectionPeriod: period,
      facilityId: facilityId,
      salesAgentId: salesAgentId,
      customerId: customerId,
    );
    collectionCalls.add(key);
    final handler = collectionHandler;
    return handler != null ? handler(key) : collectionResult;
  }
}
