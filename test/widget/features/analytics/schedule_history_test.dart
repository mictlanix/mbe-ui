import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/responsive_dialog.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_history_screen.dart';

import '../../../unit/features/analytics/fake_saved_views_repository.dart';
import '../../../unit/features/analytics/saved_views_fixtures.dart';
import 'analytics_harness.dart';

/// Spec 092 T028, T027: a schedule's send history and its actions.
void main() {
  late AnalyticsHarness harness;
  late FakeSavedViewsRepository fake;

  setUp(() {
    harness = AnalyticsHarness();
    fake = FakeSavedViewsRepository(
      views: someSavedViews(),
      schedules: someSchedules(),
      sends: {1: someSends()},
    );
  });

  Future<GoRouter> pump(WidgetTester tester, {String? location}) =>
      harness.pumpRouter(
        tester,
        location: location ?? analyticsSchedulePath(1),
        who: AnalyticsHarness.user(
          rights: AnalyticsHarness.none,
          administrator: true,
          userId: 'admin',
        ),
        extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
        routes: [
          GoRoute(
            path: analyticsSchedulesPath,
            builder: (_, _) => const Scaffold(body: Text('lista')),
            routes: [
              GoRoute(
                path: ':scheduleId',
                // The shell's title bar.
                builder: (_, state) => Scaffold(
                  appBar: AppBar(title: const Text('Envíos programados')),
                  body: ScheduleHistoryScreen(
                    scheduleId: int.parse(state.pathParameters['scheduleId']!),
                    query: ListQuery.fromUri(state.uri),
                  ),
                ),
              ),
            ],
          ),
        ],
      );

  Finder inTable(Finder f) =>
      find.descendant(of: key('schedule_history_table'), matching: f);

  testWidgets('the header facts', (tester) async {
    await pump(tester);
    final facts = key('schedule_history_facts');
    for (final t in ['Lun y jue · 08:00', 'XLSX', '2026-12-21 08:00']) {
      expect(
        find.descendant(of: facts, matching: find.text(t)),
        findsOneWidget,
      );
    }
  });

  testWidgets('one title bar, with space under it, and an arrow back to the '
      'list (#641)', (tester) async {
    await pump(tester);
    expect(find.byType(AppBar), findsOneWidget);
    final bar = tester.getRect(find.byType(AppBar));
    expect(
      tester.getRect(key('schedule_history_facts')).top,
      greaterThan(bar.bottom),
    );
    await tester.tap(key('record_back_button'));
    await tester.pumpAndSettle();
    expect(find.text('lista'), findsOneWidget);
  });

  testWidgets('a schedule that is gone keeps the arrow back (#641)', (
    tester,
  ) async {
    await pump(tester, location: analyticsSchedulePath(42));
    await tester.tap(key('record_back_button'));
    await tester.pumpAndSettle();
    expect(find.text('lista'), findsOneWidget);
  });

  testWidgets('a paused send has no next date (#642)', (tester) async {
    await pump(tester, location: analyticsSchedulePath(2));
    final facts = key('schedule_history_facts');
    expect(
      find.descendant(of: facts, matching: find.text('—')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: facts, matching: find.text('2026-12-21 08:00')),
      findsNothing,
    );
  });

  testWidgets('each outcome with its columns and localized reasons', (
    tester,
  ) async {
    await pump(tester);
    expect(inTable(find.text('Enviado')), findsOneWidget);
    expect(inTable(find.text('Falló')), findsOneWidget);
    expect(inTable(find.text('Omitido')), findsOneWidget);
    expect(inTable(find.text('En curso')), findsOneWidget);
    // The shared e-mail code reads as a send's outcome.
    expect(inTable(find.text('No había destinatarios.')), findsOneWidget);
    expect(
      inTable(find.textContaining('El archivo pasó el límite')),
      findsOneWidget,
    );
    expect(inTable(find.textContaining('analytics.')), findsNothing);
    expect(inTable(find.text('qanoaccess')), findsOneWidget); // dropped
    expect(inTable(find.text('—')), findsWidgets); // no dropped, no size
    expect(inTable(find.text('44 KB')), findsOneWidget);
    expect(inTable(find.text('120')), findsOneWidget);
  });

  testWidgets('pages through the server, 20 at a time', (tester) async {
    fake.sends[1] = [for (var i = 30; i >= 1; i--) aSend(id: i)];
    await pump(tester, location: '${analyticsSchedulePath(1)}?page=2');
    expect(fake.calls, contains('listSends 1 20'));
    expect(find.byKey(const Key('send_outcome_10')), findsOneWidget);
    expect(find.byKey(const Key('send_outcome_30')), findsNothing);
  });

  testWidgets('a schedule never run reads so', (tester) async {
    fake.sends.clear();
    await pump(tester);
    expect(find.text('Este envío aún no se ha ejecutado'), findsOneWidget);
  });

  testWidgets('a failed load retries', (tester) async {
    fake.failures['listSends'] = const AppError.server();
    await pump(tester);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(key('schedule_history_table'), findsOneWidget);
  });

  testWidgets('a schedule not in the list reads as gone', (tester) async {
    await pump(tester, location: analyticsSchedulePath(42));
    expect(find.text('El envío programado ya no existe'), findsOneWidget);
  });

  testWidgets('only the owner has Eliminar and Editar', (tester) async {
    await pump(tester, location: analyticsSchedulePath(3)); // on view 5
    expect(key('schedule_delete'), findsNothing);
    expect(key('schedule_history_edit'), findsNothing);
  });

  testWidgets('Editar opens the editor', (tester) async {
    await pump(tester);
    await tester.tap(key('schedule_history_edit'));
    await tester.pumpAndSettle();
    expect(key('schedule_edit_dialog'), findsOneWidget);
  });

  testWidgets('Eliminar confirms, deletes and returns to the list', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(key('schedule_delete'));
    await tester.pumpAndSettle();
    expect(find.textContaining('También se borra su historial'), findsOne);
    expect(
      tester
          .widget<ResponsiveDialog>(key('delete_schedule_dialog'))
          .primaryAction
          .destructive,
      isTrue,
    );
    await tester.tap(key('delete_schedule_confirm'));
    await tester.pumpAndSettle();
    expect(fake.calls, contains('deleteSchedule 1'));
    expect(find.text('lista'), findsOneWidget);
    expect(find.text('Envío eliminado'), findsOneWidget);
  });

  testWidgets('a schedule already gone on delete reads so', (tester) async {
    await pump(tester);
    fake.schedules.removeWhere((s) => s.id == 1);
    await tester.tap(key('schedule_delete'));
    await tester.pumpAndSettle();
    await tester.tap(key('delete_schedule_confirm'));
    await tester.pumpAndSettle();
    expect(find.text('El envío programado ya no existe'), findsOneWidget);
    expect(find.text('lista'), findsOneWidget);
  });
}
