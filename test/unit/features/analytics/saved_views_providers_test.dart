import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/features/analytics/domain/entities/view_run.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';

import 'fake_saved_views_repository.dart';
import 'saved_views_fixtures.dart';

ProviderContainer _container(FakeSavedViewsRepository fake) {
  final c = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      savedViewsRepositoryProvider.overrideWithValue(fake),
      savedViewsUserIdProvider.overrideWithValue('admin'),
      analyticsTodayProvider.overrideWithValue(DateTime(2026, 12, 21)),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('a write refreshes the views', () async {
    final fake = FakeSavedViewsRepository(views: someSavedViews());
    final c = _container(fake);
    final sub = c.listen(savedViewsProvider, (_, _) {});
    addTearDown(sub.close);
    expect((await c.read(savedViewsProvider.future)), hasLength(5));

    await c.read(savedViewsProvider.notifier).create(
      SavedViewKind.report,
      {
        'measures': ['net_sales'],
      },
      const SavedViewDraft(
        name: 'qa092 nueva',
        period: ViewPeriod(key: ViewPeriodKey.today),
      ),
    );
    expect(await c.read(savedViewsProvider.future), hasLength(6));

    await c.read(savedViewsProvider.notifier).edit(1, name: 'otra');
    expect(
      (await c.read(
        savedViewsProvider.future,
      )).firstWhere((v) => v.id == 1).name,
      'otra',
    );
    expect(fake.viewUpdates.single, (1, 'otra', null, null));

    await c.read(savedViewsProvider.notifier).remove(1);
    expect(await c.read(savedViewsProvider.future), hasLength(5));
  });

  test('a failure is thrown as the AppError', () async {
    final fake = FakeSavedViewsRepository(views: someSavedViews())
      ..failures['createView'] = aRefusal(409, 'resource.already_exists');
    final c = _container(fake);
    c.listen(savedViewsProvider, (_, _) {});
    await c.read(savedViewsProvider.future);
    await expectLater(
      c
          .read(savedViewsProvider.notifier)
          .create(
            SavedViewKind.report,
            const {},
            const SavedViewDraft(
              name: 'x',
              period: ViewPeriod(key: ViewPeriodKey.today),
            ),
          ),
      throwsA(
        isA<AppError>().having(
          (e) => e.problem?.codeName,
          'code',
          'resource.already_exists',
        ),
      ),
    );
  });

  test('deleting a view refreshes the schedules too, even on a 404', () async {
    final fake = FakeSavedViewsRepository(
      views: someSavedViews(),
      schedules: someSchedules(),
    );
    final c = _container(fake);
    c.listen(savedViewsProvider, (_, _) {});
    c.listen(schedulesProvider, (_, _) {});
    expect(await c.read(schedulesProvider.future), hasLength(3));

    await c.read(savedViewsProvider.notifier).remove(1);
    expect(await c.read(schedulesProvider.future), hasLength(2));

    await expectLater(
      c.read(savedViewsProvider.notifier).remove(999),
      throwsA(isA<AppError>()),
    );
    // The failed delete still invalidated the list: it loads again.
    await c.read(schedulesProvider.future);
    expect(fake.callCount('listSchedules'), 3);
  });

  test(
    'schedule rows name the view and know which are the caller\'s',
    () async {
      final fake = FakeSavedViewsRepository(
        views: someSavedViews(),
        schedules: someSchedules(),
      );
      final c = _container(fake);
      final rows = await c.read(scheduleRowsProvider.future);
      expect(rows.map((r) => r.schedule.viewName), [
        'Ventas del mes',
        'Tablero semanal',
        'Compartida',
      ]);
      expect(rows.map((r) => r.isMine), [true, true, false]);
    },
  );

  test('a view that is not listed has no kind and is not mine', () async {
    final fake = FakeSavedViewsRepository(
      views: someSavedViews(),
      schedules: [aSchedule(id: 9, viewId: 777, owner: 'otro')],
    );
    final rows = await _container(fake).read(scheduleRowsProvider.future);
    expect(rows.single.viewKind, isNull);
    expect(rows.single.isMine, isFalse);
  });

  test('schedule writes refresh the list and send only changes', () async {
    final fake = FakeSavedViewsRepository(
      views: someSavedViews(),
      schedules: someSchedules(),
    );
    final c = _container(fake);
    c.listen(schedulesProvider, (_, _) {});
    await c.read(schedulesProvider.future);
    await c
        .read(schedulesProvider.notifier)
        .edit(1, const ScheduleChanges(enabled: false));
    expect(
      (await c.read(
        schedulesProvider.future,
      )).firstWhere((s) => s.id == 1).enabled,
      isFalse,
    );
    expect(
      fake.scheduleUpdates.single.$2,
      const ScheduleChanges(enabled: false),
    );
    await c.read(schedulesProvider.notifier).remove(1);
    expect(await c.read(schedulesProvider.future), hasLength(2));
  });

  test('sends come a page at a time', () async {
    final fake = FakeSavedViewsRepository(
      sends: {
        1: [for (var i = 0; i < 25; i++) aSend(id: i)],
      },
    );
    final c = _container(fake);
    expect(
      (await c.read(scheduleSendsProvider(1, 0).future)).items,
      hasLength(20),
    );
    final second = await c.read(scheduleSendsProvider(1, 1).future);
    expect(second.items, hasLength(5));
    expect(second.total, 25);
  });

  group('the opener', () {
    test('a view opens with the run\'s dates', () async {
      final fake = FakeSavedViewsRepository(views: someSavedViews())
        ..runResult = ViewRun(
          start: DateTime(2026, 12, 14),
          end: DateTime(2026, 12, 20),
        );
      final detail = await _container(fake).read(viewOpenerProvider(3).future);
      expect(detail.path, analyticsDetailPath);
      expect(detail.queryParameters['from'], '2026-12-14');
      expect(detail.queryParameters['to'], '2026-12-20');
    });

    test('a Tablero and a Cliente 360 open without a run (#643)', () async {
      final fake = FakeSavedViewsRepository(
        views: [
          aSavedView(
            id: 2,
            kind: SavedViewKind.dashboard,
            definition: {'comparison': 'same_period_last_year', 'facility': 3},
            period: ViewPeriod(
              key: ViewPeriodKey.fixed,
              start: DateTime(2026, 12, 14),
              end: DateTime(2026, 12, 20),
            ),
          ),
          ...someSavedViews().where((v) => v.id == 4),
        ],
      );
      final c = _container(fake);
      final uri = await c.read(viewOpenerProvider(2).future);
      expect(uri.path, analyticsPath);
      expect(uri.queryParameters['from'], '2026-12-14');
      expect(uri.queryParameters['to'], '2026-12-20');
      expect(uri.queryParameters['vs'], 'ly');
      expect(uri.queryParameters['facility'], '3');
      final customer = await c.read(viewOpenerProvider(4).future);
      expect(customer.path, '$analyticsCustomersPath/1');
      expect(customer.queryParameters['from'], '2026-11-01');
      expect(fake.callCount('runView'), 0);
    });

    test('one the server marks with a problem still runs, for its reason '
        '(#643)', () async {
      final fake = FakeSavedViewsRepository(
        views: [
          aSavedView(
            id: 2,
            kind: SavedViewKind.dashboard,
            problem: 'analytics.view_invalid',
          ),
        ],
      )..failures['runView'] = aRefusal(422, 'analytics.view_invalid');
      await expectLater(
        _container(fake).read(viewOpenerProvider(2).future),
        throwsA(isA<AppError>()),
      );
      expect(fake.callCount('runView'), 1);
    });

    test('a view that is not there is not found', () async {
      final fake = FakeSavedViewsRepository(views: someSavedViews());
      await expectLater(
        _container(fake).read(viewOpenerProvider(404).future),
        throwsA(isA<NotFoundError>()),
      );
      expect(fake.callCount('runView'), 0);
    });

    test('a refused run reaches the caller', () async {
      final fake = FakeSavedViewsRepository(views: someSavedViews())
        ..failures['runView'] = aRefusal(422, 'analytics.view_invalid');
      await expectLater(
        _container(fake).read(viewOpenerProvider(1).future),
        throwsA(isA<AppError>()),
      );
    });
  });
}
