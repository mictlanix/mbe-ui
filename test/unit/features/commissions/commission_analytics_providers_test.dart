import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/features/commissions/data/commission_analytics_repository_impl.dart';
import 'package:mbe_ui/features/commissions/data/commission_repository_impl.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_analytics.dart';
import 'package:mbe_ui/features/commissions/presentation/periods/commission_analytics_providers.dart';
import 'package:mbe_ui/features/commissions/presentation/periods/commission_period_actions.dart';

import '../../../widget/features/commissions/commission_harness.dart';
import 'commission_analytics_fixtures.dart';
import 'commission_fixtures.dart';
import 'fake_commission_analytics_repository.dart';

/// Spec 090 T010: the month's analytics providers.
void main() {
  late FakeCommissionAnalyticsRepository fake;
  late MockCommissionRepository repo;
  late ProviderContainer container;
  const key = CommissionSummaryKey(month: august2026);
  const seriesKey = CommissionSeriesKey(month: august2026);

  setUp(() {
    fake = FakeCommissionAnalyticsRepository();
    repo = MockCommissionRepository();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        commissionAnalyticsRepositoryProvider.overrideWithValue(fake),
        commissionRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);
  });

  test('a key returns the repository summary', () async {
    final s = await container.read(commissionSummaryProvider(key).future);
    expect(s, aSummaryByAgent());
    expect(fake.summaryCalls, [key]);
  });

  test('the grouping is part of the key', () async {
    const byLabel = CommissionSummaryKey(
      month: august2026,
      groupBy: CommissionGroupBy.label,
    );
    expect(
      await container.read(commissionSummaryProvider(byLabel).future),
      aSummaryByLabel(),
    );
  });

  test('a key returns the repository series', () async {
    final s = await container.read(commissionSeriesProvider(seriesKey).future);
    expect(s, aSeries());
  });

  test('a close, reopen or pay refetches the summary and the series', () async {
    when(
      () => repo.closePeriod(august2026),
    ).thenAnswer((_) async => aPeriodSummary());
    container.listen(commissionSummaryProvider(key), (_, _) {});
    container.listen(commissionSeriesProvider(seriesKey), (_, _) {});
    await container.read(commissionSummaryProvider(key).future);
    await container.read(commissionSeriesProvider(seriesKey).future);
    expect((fake.summaryCalls.length, fake.seriesCalls.length), (1, 1));

    await container
        .read(commissionPeriodActionsProvider.notifier)
        .close(august2026);
    await container.read(commissionSummaryProvider(key).future);
    await container.read(commissionSeriesProvider(seriesKey).future);

    expect((fake.summaryCalls.length, fake.seriesCalls.length), (2, 2));
  });
}
