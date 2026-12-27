import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_screen.dart';

import '../../../unit/features/analytics/fake_saved_views_repository.dart';
import '../../../unit/features/analytics/saved_views_fixtures.dart';
import 'analytics_harness.dart';

/// Spec 092 T020: Vistas guardadas.
void main() {
  late AnalyticsHarness harness;
  late FakeSavedViewsRepository fake;
  Uri? opened;

  setUp(() {
    harness = AnalyticsHarness();
    fake = FakeSavedViewsRepository(views: someSavedViews());
    opened = null;
  });

  Future<GoRouter> pump(
    WidgetTester tester, {
    String location = analyticsViewsPath,
  }) => harness.pumpRouter(
    tester,
    location: location,
    who: AnalyticsHarness.user(
      rights: AnalyticsHarness.none,
      administrator: true,
      userId: 'admin',
    ),
    extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
    routes: [
      GoRoute(
        path: analyticsViewsPath,
        builder: (_, state) => Scaffold(
          body: SavedViewsScreen(query: ListQuery.fromUri(state.uri)),
        ),
        routes: [
          GoRoute(
            path: ':viewId',
            builder: (_, state) {
              opened = state.uri;
              return const Text('opener');
            },
          ),
        ],
      ),
    ],
  );

  Uri location(GoRouter r) => r.routerDelegate.currentConfiguration.uri;

  Finder inTable(Finder f) =>
      find.descendant(of: key('views_table'), matching: f);

  testWidgets('the columns, "Yo" for own views and the owner otherwise', (
    tester,
  ) async {
    fake.views[0] = aSavedView(sharedWith: const ['otro']);
    await pump(tester);
    for (final h in ['Nombre', 'Tipo', 'Periodo', 'Propietario']) {
      expect(inTable(find.text(h)), findsOneWidget);
    }
    expect(inTable(find.text('Yo')), findsNWidgets(4));
    expect(inTable(find.text('otro')), findsOneWidget);
    expect(inTable(find.text('Reporte')), findsWidgets);
    expect(inTable(find.text('Mes pasado')), findsWidgets);
    expect(key('view_shared_1'), findsOneWidget);
    expect(key('view_shared_2'), findsNothing);
  });

  testWidgets('the owner facet both ways, with its badge and address', (
    tester,
  ) async {
    final router = await pump(tester);
    await tester.tap(key('views_filters'));
    await tester.pumpAndSettle();
    expect(key('views_owner_facet'), findsOneWidget);
    await tester.tap(key('views_owner_shared'));
    await tester.pumpAndSettle();
    expect(location(router).queryParameters['owner'], 'shared');
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
    expect(inTable(find.text('Yo')), findsNothing);
    expect(inTable(find.text('otro')), findsOneWidget);
    expect(find.text('1'), findsWidgets); // the badge

    await tester.tap(key('views_filters'));
    await tester.pumpAndSettle();
    await tester.tap(key('views_owner_mine'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
    expect(location(router).queryParameters['owner'], 'mine');
    expect(inTable(find.text('Yo')), findsNWidgets(4));
    expect(inTable(find.text('otro')), findsNothing);
  });

  testWidgets('pages of 20 over the loaded list, in the address', (
    tester,
  ) async {
    fake.views
      ..clear()
      ..addAll([
        for (var i = 1; i <= 25; i++) aSavedView(id: i, name: 'Vista $i'),
      ]);
    await pump(tester, location: '$analyticsViewsPath?page=2');
    expect(inTable(find.text('Vista 21')), findsOneWidget);
    expect(inTable(find.text('Vista 1')), findsNothing);
    expect(fake.callCount('listViews'), 1);

    final page = savedViewsPage(
      fake.views,
      const ListQuery(pageIndex: 9),
      'admin',
    );
    expect(page.pageIndex, 1);
    expect(page.items, hasLength(5));
  });

  testWidgets('no views reads the empty text', (tester) async {
    fake.views.clear();
    await pump(tester);
    expect(find.textContaining('Aún no tienes vistas guardadas'), findsOne);
  });

  testWidgets('a failed load shows the error and retry reloads', (
    tester,
  ) async {
    fake.failures['listViews'] = const AppError.server();
    await pump(tester);
    expect(find.text('Reintentar'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(inTable(find.text('Ventas del mes')), findsWidgets);
  });

  testWidgets('a row click opens the view', (tester) async {
    await pump(tester);
    await tester.tap(inTable(find.text('otro')));
    await tester.pumpAndSettle();
    expect(opened?.path, analyticsViewPath(5));
  });

  test('the owner facet reads only its two values', () {
    expect(
      SavedViewsOwner.fromQuery(ListQuery.fromUri(Uri.parse('/x?owner=otra'))),
      isNull,
    );
  });

  group('row actions (T023, T024)', () {
    int iconsIn(WidgetTester tester, Finder row) => find
        .descendant(of: row, matching: find.byType(IconButton))
        .evaluate()
        .length;

    testWidgets('own rows: Edit and one menu; a shared row: only the copy', (
      tester,
    ) async {
      await pump(tester);
      expect(key('view_edit_1'), findsOneWidget);
      expect(key('view_actions_1'), findsOneWidget);
      expect(key('view_edit_5'), findsNothing);
      expect(key('view_actions_5'), findsNothing);
      expect(key('view_copy_5'), findsOneWidget);

      await tester.tap(key('view_actions_1'));
      await tester.pumpAndSettle();
      expect(key('view_copy_1'), findsOneWidget);
      expect(key('view_delete_1'), findsOneWidget);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      // At most two icons on any row.
      for (final id in [1, 2, 3, 4, 5]) {
        final row = find.ancestor(
          of: find.byKey(Key(id == 5 ? 'view_copy_5' : 'view_edit_$id')),
          matching: find.byType(Row),
        );
        expect(iconsIn(tester, row.first), lessThanOrEqualTo(2));
      }
    });

    testWidgets('Edit sends only what changed', (tester) async {
      await pump(tester);
      await tester.tap(key('view_edit_1'));
      await tester.pumpAndSettle();
      expect(key('edit_view_dialog'), findsOneWidget);
      await tester.enterText(key('save_view_name'), 'Ventas de noviembre');
      await tester.tap(key('save_view_submit'));
      await tester.pumpAndSettle();
      expect(fake.viewUpdates.single, (1, 'Ventas de noviembre', null, null));
      expect(find.text('Vista actualizada'), findsOneWidget);
      expect(inTable(find.text('Ventas de noviembre')), findsOneWidget);
    });

    testWidgets('a shared view copies into an own view', (tester) async {
      await pump(tester);
      await tester.tap(key('view_copy_5'));
      await tester.pumpAndSettle();
      expect(key('copy_view_dialog'), findsOneWidget);
      final name = tester
          .widget<TextField>(key('save_view_name'))
          .controller!
          .text;
      expect(name, endsWith('(copia)'));
      await tester.tap(key('save_view_submit'));
      await tester.pumpAndSettle();
      final (kind, definition, draft) = fake.created.single;
      final source = someSavedViews().firstWhere((v) => v.id == 5);
      expect(kind, source.kind);
      expect(definition, source.definition);
      expect(draft.period, source.period);
      expect(fake.views.last.sharedWith, isEmpty);
    });

    testWidgets('a view that no longer opens is marked with the reason', (
      tester,
    ) async {
      fake.views
        ..clear()
        ..addAll([
          aSavedView(id: 1),
          aSavedView(id: 2, name: 'B', problem: 'analytics.view_invalid'),
          aSavedView(id: 3, name: 'C', problem: 'analytics.period_invalid'),
        ]);
      await pump(tester);
      expect(key('view_problem_1'), findsNothing);
      expect(
        tester.widget<Tooltip>(key('view_problem_2')).message,
        'La vista ya no se puede abrir: usa datos que cambiaron o ya no '
        'existen.',
      );
      expect(
        tester.widget<Tooltip>(key('view_problem_3')).message,
        'La vista ya no se puede abrir: su periodo no es válido.',
      );
    });

    testWidgets('a taken name on a copy shows under Nombre', (tester) async {
      fake.failures['createView'] = aRefusal(409, 'resource.already_exists');
      await pump(tester);
      await tester.tap(key('view_copy_5'));
      await tester.pumpAndSettle();
      await tester.tap(key('save_view_submit'));
      await tester.pumpAndSettle();
      expect(find.text('Ya tienes una vista con ese nombre'), findsOneWidget);
    });

    Future<void> openDelete(WidgetTester tester, int id) async {
      await tester.tap(key('view_actions_$id'));
      await tester.pumpAndSettle();
      await tester.tap(key('view_delete_$id'));
      await tester.pumpAndSettle();
    }

    testWidgets('delete asks, naming the view, then removes it', (
      tester,
    ) async {
      await pump(tester);
      await openDelete(tester, 1);
      expect(key('delete_view_dialog'), findsOneWidget);
      expect(find.textContaining('«Ventas del mes»'), findsOneWidget);
      expect(
        tester
            .widget<ResponsiveDialog>(key('delete_view_dialog'))
            .primaryAction
            .destructive,
        isTrue,
      );
      await tester.tap(key('delete_view_confirm'));
      await tester.pumpAndSettle();
      expect(fake.calls, contains('deleteView 1'));
      expect(find.text('Vista eliminada'), findsOneWidget);
      expect(inTable(find.text('Ventas del mes')), findsNothing);
    });

    testWidgets('the question counts the schedules when they are loaded', (
      tester,
    ) async {
      fake.schedules.addAll(someSchedules());
      await pump(tester);
      // Load the schedule list and keep it, as the schedules screen would.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(SavedViewsScreen)),
      );
      container.listen(schedulesProvider, (_, _) {});
      await container.read(schedulesProvider.future);
      await tester.pumpAndSettle();
      final count = someSchedules().where((s) => s.viewId == 1).length;
      await openDelete(tester, 1);
      expect(
        find.textContaining(count == 1 ? 'su envío programado' : '$count'),
        findsOneWidget,
      );
    });

    testWidgets('a view already gone reads so and the list refreshes', (
      tester,
    ) async {
      await pump(tester);
      fake.views.removeWhere((v) => v.id == 1);
      await openDelete(tester, 1);
      await tester.tap(key('delete_view_confirm'));
      await tester.pumpAndSettle();
      expect(find.text('La vista ya no existe'), findsOneWidget);
      expect(inTable(find.text('Ventas del mes')), findsNothing);
    });

    testWidgets('Programar envío creates a schedule on the view', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(key('view_actions_1'));
      await tester.pumpAndSettle();
      expect(key('view_schedule_5'), findsNothing);
      await tester.tap(key('view_schedule_1'));
      await tester.pumpAndSettle();
      expect(key('schedule_dialog'), findsOneWidget);
      await tester.tap(key('schedule_submit'));
      await tester.pumpAndSettle();
      expect(fake.createdSchedules.single.$1, 1);
      expect(find.text('Envío programado'), findsOneWidget);
    });
  });
}
