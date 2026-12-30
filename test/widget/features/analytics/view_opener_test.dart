import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/view_run.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/views/view_opener_screen.dart';

import '../../../unit/features/analytics/fake_saved_views_repository.dart';
import '../../../unit/features/analytics/saved_views_fixtures.dart';
import 'analytics_harness.dart';

/// Spec 092 T021: opening a saved view.
void main() {
  late AnalyticsHarness harness;
  late FakeSavedViewsRepository fake;
  Uri? landed;

  setUp(() {
    harness = AnalyticsHarness();
    fake = FakeSavedViewsRepository(views: someSavedViews());
    landed = null;
  });

  GoRoute target(String path) => GoRoute(
    path: path,
    builder: (_, state) {
      landed = state.uri;
      return const Text('target');
    },
  );

  /// Opens view [id] by its address; the list with null.
  Future<GoRouter> pump(WidgetTester tester, int? id) => harness.pumpRouter(
    tester,
    location: id == null ? analyticsViewsPath : analyticsViewPath(id),
    who: AnalyticsHarness.admin(),
    extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
    routes: [
      GoRoute(
        path: analyticsViewsPath,
        builder: (_, _) => const Text('lista'),
        routes: [
          GoRoute(
            path: ':viewId',
            builder: (_, state) => Scaffold(
              body: ViewOpenerScreen(
                viewId: int.parse(state.pathParameters['viewId']!),
              ),
            ),
          ),
        ],
      ),
      target(analyticsPath),
      target(analyticsExplorePath),
      target(analyticsDetailPath),
      target('$analyticsCustomersPath/:customerId'),
    ],
  );

  testWidgets('a report lands on Explorar with the run\'s dates', (
    tester,
  ) async {
    fake.runResult = ViewRun(
      query: appSerializers.deserializeWith(
        api.AnalyticsQueryRequest.serializer,
        {
          'measures': ['net_sales'],
          'start': '2026-11-01',
          'end': '2026-11-30',
        },
      ),
    );
    await pump(tester, 1);
    expect(landed?.path, analyticsExplorePath);
    expect(landed?.queryParameters['from'], '2026-11-01');
    expect(landed?.queryParameters['to'], '2026-11-30');
    expect(fake.calls, contains('runView 1'));
  });

  testWidgets('a dashboard lands on the Tablero without running it (#643)', (
    tester,
  ) async {
    await pump(tester, 2); // Esta semana
    expect(landed?.path, analyticsPath);
    final today = DateTime.parse(landed!.queryParameters['to']!);
    expect(
      DateTime.parse(landed!.queryParameters['from']!),
      DateTime(today.year, today.month, today.day - today.weekday + 1),
    );
    expect(fake.callCount('runView'), 0);
  });

  testWidgets('a detail lands on the drill-down with the run\'s dates', (
    tester,
  ) async {
    fake.runResult = ViewRun(
      start: DateTime(2026, 12, 10),
      end: DateTime(2026, 12, 16),
    );
    await pump(tester, 3);
    expect(landed?.path, analyticsDetailPath);
    expect(landed?.queryParameters['from'], '2026-12-10');
    expect(landed?.queryParameters['to'], '2026-12-16');
  });

  testWidgets(
    'a customer view lands on Cliente 360 without running it (#643)',
    (tester) async {
      await pump(tester, 4);
      expect(landed?.path, '$analyticsCustomersPath/1');
      expect(landed?.queryParameters['from'], '2026-11-01');
      expect(landed?.queryParameters['to'], '2026-11-05');
      expect(fake.callCount('runView'), 0);
    },
  );

  for (final (id, what) in [(3, 'a drill-down'), (4, 'Cliente 360')]) {
    testWidgets('$what opened from the list has the list under it (#646)', (
      tester,
    ) async {
      fake.runResult = ViewRun(
        start: DateTime(2026, 12, 10),
        end: DateTime(2026, 12, 16),
      );
      final router = await pump(tester, null);
      router.push<void>(analyticsViewPath(id));
      await tester.pumpAndSettle();
      expect(find.text('target'), findsOneWidget);
      // The phone's Back.
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('lista'), findsOneWidget);
      expect(router.canPop(), isFalse);
    });
  }

  for (final (id, what) in [(1, 'a report'), (2, 'a Tablero')]) {
    testWidgets('after $what, the menu returns to the list, and a view opens '
        'again', (tester) async {
      fake.runResult = ViewRun(
        query: appSerializers.deserializeWith(
          api.AnalyticsQueryRequest.serializer,
          {
            'measures': ['net_sales'],
            'start': '2026-11-01',
            'end': '2026-11-30',
          },
        ),
      );
      late StatefulNavigationShell shell;
      final router = await harness.pumpRouter(
        tester,
        location: analyticsViewsPath,
        who: AnalyticsHarness.admin(),
        extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, s) => Scaffold(body: shell = s),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: analyticsViewsPath,
                    builder: (_, _) => const Text('lista'),
                    routes: [
                      GoRoute(
                        path: ':viewId',
                        builder: (_, state) => ViewOpenerScreen(
                          viewId: int.parse(state.pathParameters['viewId']!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              StatefulShellBranch(routes: [target(analyticsExplorePath)]),
              StatefulShellBranch(routes: [target(analyticsPath)]),
            ],
          ),
        ],
      );
      for (var i = 0; i < 2; i++) {
        router.push<void>(analyticsViewPath(id));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('target'), findsOneWidget);
        shell.goBranch(0); // the menu entry
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('lista'), findsOneWidget);
        expect(key('view_opener_loading'), findsNothing);
      }
    });
  }

  testWidgets('a refusal stays with the localized reason and Volver', (
    tester,
  ) async {
    fake.failures['runView'] = aRefusal(422, 'analytics.view_invalid', {
      'key': 'measures.0',
      'reason': 'Input should be',
    });
    await pump(tester, 1);
    expect(landed, isNull);
    expect(find.textContaining('medidas'), findsWidgets);
    expect(find.textContaining('Input should be'), findsNothing);
    await tester.tap(key('view_opener_back'));
    await tester.pumpAndSettle();
    expect(find.text('lista'), findsOneWidget);
  });

  testWidgets('a cost refusal is shown, never a zero', (tester) async {
    fake.failures['runView'] = aRefusal(403, 'auth.forbidden');
    await pump(tester, 1);
    expect(landed, isNull);
    expect(key('view_opener_error'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('a view that no longer exists reads so, with Volver only', (
    tester,
  ) async {
    await pump(tester, 99);
    expect(find.text('La vista ya no existe'), findsOneWidget);
    expect(key('view_opener_back'), findsOneWidget);
    expect(landed, isNull);
  });

  testWidgets('a not-found run reads the same', (tester) async {
    fake.failures['runView'] = const AppError.notFound();
    await pump(tester, 1);
    expect(find.text('La vista ya no existe'), findsOneWidget);
  });

  testWidgets('the owner may edit or delete a refused view from here', (
    tester,
  ) async {
    // The harness's administrator signs in as 'analyst'.
    fake.views.add(aSavedView(id: 7, owner: 'analyst'));
    fake.failures['runView'] = aRefusal(422, 'analytics.view_invalid', {
      'key': 'measures.0',
    });
    await pump(tester, 7);
    expect(key('view_opener_edit'), findsOneWidget);
    await tester.tap(key('view_opener_delete'));
    await tester.pumpAndSettle();
    await tester.tap(key('delete_view_confirm'));
    await tester.pumpAndSettle();
    expect(fake.calls, contains('deleteView 7'));
    expect(find.text('lista'), findsOneWidget);
  });

  testWidgets('someone else\'s refused view offers only Volver', (
    tester,
  ) async {
    fake.failures['runView'] = aRefusal(403, 'auth.forbidden');
    await pump(tester, 5);
    expect(key('view_opener_back'), findsOneWidget);
    expect(key('view_opener_edit'), findsNothing);
    expect(key('view_opener_delete'), findsNothing);
  });
}
