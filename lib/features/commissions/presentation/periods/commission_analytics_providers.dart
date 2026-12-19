import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:mbe_ui/features/commissions/data/commission_analytics_repository_impl.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';

part 'commission_analytics_providers.g.dart';

/// The month's figures for a grouping and an agent (spec 090 US1, US2): one
/// analytics query per key, dropped when the screen leaves. The month's
/// actions invalidate the family, as they do spec 078's month.
@riverpod
Future<CommissionSummary> commissionSummary(
  Ref ref,
  CommissionSummaryKey key,
) => ref.watch(commissionAnalyticsRepositoryProvider).summary(key);

/// The six months ending with the key's month (spec 090 US3).
@riverpod
Future<CommissionSeries> commissionSeries(Ref ref, CommissionSeriesKey key) =>
    ref.watch(commissionAnalyticsRepositoryProvider).series(key);
