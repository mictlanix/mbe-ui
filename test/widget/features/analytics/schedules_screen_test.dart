import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedules_screen.dart';

import '../../../unit/features/analytics/fake_saved_views_repository.dart';
import '../../../unit/features/analytics/saved_views_fixtures.dart';
import '../../../golden/golden_harness.dart' show loadGoldenFonts;
import 'analytics_harness.dart';

/// Spec 092 T025, T029: Envíos programados.
void main() {
  // Real widths: the test font is far wider than the app's.
  setUpAll(loadGoldenFonts);

  late AnalyticsHarness harness;
  late FakeSavedViewsRepository fake;
  Uri? opened;

  setUp(() {
    harness = AnalyticsHarness();
    fake = FakeSavedViewsRepository(
      views: someSavedViews(),
      schedules: someSchedules(),
    );
    opened = null;
  });

  Future<GoRouter> pump(
    WidgetTester tester, {
    String location = analyticsSchedulesPath,
    bool admin = true,
  }) => harness.pumpRouter(
    tester,
    location: location,
    who: AnalyticsHarness.user(
      rights: AnalyticsHarness.none,
      administrator: admin,
      userId: 'admin',
    ),
    extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
    routes: [
      GoRoute(
        path: analyticsSchedulesPath,
        builder: (_, state) => Scaffold(
          body: SchedulesScreen(query: ListQuery.fromUri(state.uri)),
        ),
        routes: [
          GoRoute(
            path: ':scheduleId',
            builder: (_, state) {
              opened = state.uri;
              return const Text('historial');
            },
          ),
        ],
      ),
    ],
  );

  Uri location(GoRouter r) => r.routerDelegate.currentConfiguration.uri;

  Finder inTable(Finder f) =>
      find.descendant(of: key('schedules_table'), matching: f);

  testWidgets('each "Cuándo" form, the format and the next run', (
    tester,
  ) async {
    await pump(tester);
    expect(inTable(find.byTooltip('Lun y jue · 08:00')), findsOneWidget);
    expect(inTable(find.text('Mensual · día 31 · 07:30')), findsOneWidget);
    expect(inTable(find.text('Diario · 07:30')), findsOneWidget);
    expect(inTable(find.text('PDF')), findsWidgets);
    expect(inTable(find.text('2026-12-21 08:00')), findsWidgets);
  });

  testWidgets('a paused send has no next date until it is resumed (#642)', (
    tester,
  ) async {
    fake.schedules.removeWhere((s) => s.id != 2);
    await pump(tester);
    expect(inTable(find.text('2026-12-21 08:00')), findsNothing);
    await tester.tap(key('schedule_enabled_2'));
    await tester.pumpAndSettle();
    expect(inTable(find.text('2026-12-21 08:00')), findsOneWidget);
  });

  testWidgets('an administrator reads the Propietario heading and the names '
      'whole, with the Edit icon in view (#644)', (tester) async {
    await harness.pumpChild(
      tester,
      const SizedBox(height: 800, child: SchedulesScreen(query: ListQuery())),
      // Beside the menu in a 1512 px window.
      surface: const Size(1272, 800),
      appTheme: true,
      who: AnalyticsHarness.user(
        rights: AnalyticsHarness.none,
        administrator: true,
        userId: 'admin',
      ),
      extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
    );
    for (final t in ['Propietario', 'Olga Torres', 'Formato', 'XLSX']) {
      final box = tester.renderObject<RenderParagraph>(
        find
            .descendant(
              of: inTable(find.text(t)).first,
              matching: find.byType(RichText),
            )
            .first,
      );
      expect(
        box.size.width + 0.01,
        greaterThanOrEqualTo(box.getMaxIntrinsicWidth(double.infinity)),
        reason: t,
      );
    }
    expect(key('schedule_edit_1').hitTestable(), findsOneWidget);
  });

  testWidgets('the recipient count with the names in a tooltip', (
    tester,
  ) async {
    await pump(tester);
    expect(tester.widget<Text>(key('schedule_recipients_1')).data, '1');
    expect(
      find.ancestor(
        of: key('schedule_recipients_1'),
        matching: find.byWidgetPredicate(
          (w) => w is Tooltip && w.message == 'qa085salesdetail',
        ),
      ),
      findsOneWidget,
    );
    // Without recipients it goes to the owner alone.
    expect(tester.widget<Text>(key('schedule_recipients_2')).data, '1');
    expect(
      find.byTooltip('Sin destinatarios: solo lo recibe el propietario (Yo).'),
      findsOneWidget,
    );
  });

  testWidgets('a view not in the caller\'s list reads by its name', (
    tester,
  ) async {
    fake.schedules.add(
      aSchedule(id: 9, viewId: 99, viewName: 'Ajena', owner: 'zoe'),
    );
    await pump(tester);
    expect(inTable(find.text('Ajena')), findsOneWidget);
    expect(inTable(find.text('zoe')), findsOneWidget); // no employee name
  });

  testWidgets(
    'the last send: its outcome, with the date and reason in the tooltip',
    (tester) async {
      await pump(tester);
      expect(
        find.descendant(
          of: key('schedule_last_3'),
          matching: find.text('Falló'),
        ),
        findsOneWidget,
      );
      expect(
        find.ancestor(
          of: key('schedule_last_3'),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Tooltip &&
                w.message!.startsWith('2026-12-20 07:30\n') &&
                w.message!.contains('archivo'),
          ),
        ),
        findsOneWidget,
      );
      expect(key('schedule_last_1'), findsNothing); // never sent
    },
  );

  testWidgets('the Activo facet: three states, badge and address', (
    tester,
  ) async {
    final router = await pump(tester);
    Future<void> pick(String k) async {
      await tester.tap(key('schedules_filters'));
      await tester.pumpAndSettle();
      expect(key('schedules_enabled_facet'), findsOneWidget);
      await tester.tap(key('schedules_active_$k'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();
    }

    await pick('no');
    expect(location(router).queryParameters['active'], 'no');
    expect(inTable(find.text('Mensual · día 31 · 07:30')), findsOneWidget);
    expect(inTable(find.byTooltip('Lun y jue · 08:00')), findsNothing);

    await pick('yes');
    expect(location(router).queryParameters['active'], 'yes');
    expect(inTable(find.text('Mensual · día 31 · 07:30')), findsNothing);
    expect(inTable(find.byTooltip('Lun y jue · 08:00')), findsOneWidget);

    await pick('all');
    expect(location(router).queryParameters.containsKey('active'), isFalse);
    expect(inTable(find.text('Mensual · día 31 · 07:30')), findsOneWidget);
  });

  testWidgets('pages of 20 over the loaded list', (tester) async {
    fake.schedules
      ..clear()
      ..addAll([
        for (var i = 1; i <= 23; i++) aSchedule(id: i, weekdays: [1 + i % 7]),
      ]);
    await pump(tester, location: '$analyticsSchedulesPath?page=2');
    expect(key('schedule_recipients_21'), findsOneWidget);
    expect(key('schedule_recipients_1'), findsNothing);
  });

  testWidgets('no schedules reads the empty text', (tester) async {
    fake.schedules.clear();
    await pump(tester);
    expect(find.textContaining('Aún no hay envíos programados'), findsOne);
  });

  testWidgets('a failed load shows retry, which reloads', (tester) async {
    fake.failures['listSchedules'] = const AppError.server();
    await pump(tester);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(key('schedules_table'), findsOneWidget);
  });

  testWidgets('the switch sends enabled alone, and only own rows have it', (
    tester,
  ) async {
    await pump(tester);
    expect(key('schedule_enabled_3'), findsNothing); // on another's view
    await tester.tap(key('schedule_enabled_1'));
    await tester.pumpAndSettle();
    expect(fake.scheduleUpdates.single, (
      1,
      const ScheduleChanges(enabled: false),
    ));
    expect(tester.widget<Switch>(key('schedule_enabled_1')).value, isFalse);
    expect(opened, isNull);
  });

  testWidgets('a row click opens the history', (tester) async {
    await pump(tester);
    await tester.tap(inTable(find.text('Diario · 07:30')));
    await tester.pumpAndSettle();
    expect(opened?.path, analyticsSchedulePath(3));
  });

  testWidgets('own rows have the Edit icon, which opens the editor and '
      'not the history', (tester) async {
    await pump(tester);
    expect(key('schedule_edit_3'), findsNothing); // another user's view
    await tester.tap(key('schedule_edit_1'));
    await tester.pumpAndSettle();
    expect(key('schedule_edit_dialog'), findsOneWidget);
    expect(opened, isNull);
  });

  group('owner rules (T030)', () {
    testWidgets('an administrator: Propietario, and actions on own only', (
      tester,
    ) async {
      await pump(tester);
      expect(inTable(find.text('Propietario')), findsOneWidget);
      expect(inTable(find.text('Yo')), findsNWidgets(2));
      expect(inTable(find.text('Olga Torres')), findsOneWidget);
      expect(key('schedule_edit_1'), findsOneWidget);
      expect(key('schedule_enabled_1'), findsOneWidget);
      expect(key('schedule_edit_3'), findsNothing);
      expect(key('schedule_enabled_3'), findsNothing);
      expect(key('schedule_status_3'), findsOneWidget);

      // The row click opens the history on others' schedules too.
      await tester.tap(key('schedule_status_3'));
      await tester.pumpAndSettle();
      expect(opened?.path, analyticsSchedulePath(3));
    });

    testWidgets('a non-administrator gets no Propietario column', (
      tester,
    ) async {
      fake.schedules.removeWhere((s) => s.id == 3);
      await pump(tester, admin: false);
      expect(inTable(find.text('Propietario')), findsNothing);
      expect(key('schedule_edit_1'), findsOneWidget);
      expect(key('schedule_enabled_2'), findsOneWidget);
    });
  });

  testWidgets('at 1280 px "Cuándo" and the Destinatarios heading are whole, '
      'and a long weekly send cuts its days, not its time (#567)', (
    tester,
  ) async {
    fake.schedules.add(aSchedule(id: 4, weekdays: const [1, 2, 3, 4, 5, 6, 7]));
    await pump(tester);

    bool whole(Finder text) {
      final box = tester.renderObject<RenderParagraph>(
        find.descendant(of: text, matching: find.byType(RichText)).first,
      );
      return box.size.width + 0.01 >= box.getMaxIntrinsicWidth(double.infinity);
    }

    for (final t in [
      'Mensual · día 31 · 07:30',
      'Diario · 07:30',
      'Lun y jue',
      'Destinatarios',
    ]) {
      expect(whole(inTable(find.text(t))), isTrue, reason: t);
    }
    const all = 'Lun, mar, mié, jue, vie, sáb y dom';
    expect(whole(inTable(find.text(all))), isFalse);
    expect(inTable(find.byTooltip('$all · 08:00')), findsOneWidget);
    for (final e in inTable(find.text(' · 08:00')).evaluate()) {
      expect(whole(find.byWidget(e.widget)), isTrue);
    }
  });

  testWidgets('beside the menu in a 1280 px window a user sees the whole row, '
      'its Edit icon included (#567)', (tester) async {
    await harness.pumpChild(
      tester,
      const SizedBox(height: 800, child: SchedulesScreen(query: ListQuery())),
      surface: const Size(1040, 800),
      appTheme: true,
      who: AnalyticsHarness.user(
        rights: AnalyticsHarness.none,
        userId: 'admin',
      ),
      extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
    );
    final table = tester.widget<PaginatedDataTable2>(
      find.byWidgetPredicate((w) => w is PaginatedDataTable2),
    );
    final card = tester.getRect(find.byWidget(table));
    expect(table.minWidth, lessThanOrEqualTo(card.width));
    expect(key('schedule_edit_1').hitTestable(), findsOneWidget);
  });
}
