import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_history_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedules_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/views/save_view_dialog.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_screen.dart';

import '../../../golden/golden_harness.dart' show loadGoldenFonts;
import '../../../unit/features/analytics/fake_saved_views_repository.dart';
import '../../../unit/features/analytics/saved_views_fixtures.dart';
import 'analytics_harness.dart';

/// Spec 092 T031: the views and schedules screens and dialogs at phone width
/// (360 × 740) and the app's largest text size, with real fonts (the
/// app offers no larger scale than [TextSizeLevel.extraLarge]). Nothing overflows, no
/// label outside a table is cut, the dialogs are full-screen sheets.
void main() {
  const phone = Size(360, 740);
  late AnalyticsHarness harness;
  late FakeSavedViewsRepository fake;

  setUpAll(loadGoldenFonts);

  setUp(() {
    harness = AnalyticsHarness();
    fake = FakeSavedViewsRepository(
      views: [
        ...someSavedViews(),
        aSavedView(
          id: 6,
          name: 'Ventas netas por sucursal y categoría del último trimestre',
          sharedWith: const ['ana'],
        ),
      ],
      schedules: someSchedules(),
      sends: {1: someSends()},
    );
  });

  Future<void> pump(WidgetTester tester, String location) async {
    tester.platformDispatcher.textScaleFactorTestValue =
        TextSizeLevel.extraLarge.factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await harness.pumpRouter(
      tester,
      location: location,
      who: AnalyticsHarness.user(
        rights: AnalyticsHarness.none,
        administrator: true,
        userId: 'admin',
      ),
      surface: phone,
      appTheme: true,
      extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
      routes: [
        GoRoute(
          path: analyticsViewsPath,
          builder: (_, state) => Scaffold(
            body: SavedViewsScreen(query: ListQuery.fromUri(state.uri)),
          ),
        ),
        GoRoute(
          path: analyticsSchedulesPath,
          builder: (_, state) => Scaffold(
            body: SchedulesScreen(query: ListQuery.fromUri(state.uri)),
          ),
          routes: [
            GoRoute(
              path: ':scheduleId',
              builder: (_, state) => ScheduleHistoryScreen(
                scheduleId: int.parse(state.pathParameters['scheduleId']!),
                query: ListQuery.fromUri(state.uri),
              ),
            ),
          ],
        ),
      ],
    );
    expect(tester.takeException(), isNull);
  }

  /// Every text outside [tables] shows whole.
  void expectNothingCut(WidgetTester tester, Set<Key> tables) {
    bool inTable(Element e) {
      var found = false;
      e.visitAncestorElements((a) {
        found = tables.contains(a.widget.key) || a.widget is AppBar;
        return !found;
      });
      return found;
    }

    final cut = [
      for (final e in find.byType(RichText).evaluate())
        if (!inTable(e) &&
            (e.renderObject! as RenderParagraph).didExceedMaxLines)
          (e.widget as RichText).text.toPlainText(),
    ];
    expect(cut, isEmpty);
  }

  testWidgets('Vistas guardadas', (tester) async {
    await pump(tester, analyticsViewsPath);
    expect(key('views_table'), findsOne);
    expectNothingCut(tester, {const Key('views_table')});
  });

  testWidgets('Envíos programados', (tester) async {
    await pump(tester, analyticsSchedulesPath);
    expect(key('schedules_table'), findsOne);
    expectNothingCut(tester, {const Key('schedules_table')});
  });

  testWidgets('the send history', (tester) async {
    await pump(tester, analyticsSchedulePath(1));
    expect(key('schedule_history_table'), findsOne);
    expectNothingCut(tester, {const Key('schedule_history_table')});
  });

  testWidgets('the save dialog is a full-screen sheet', (tester) async {
    await pump(tester, analyticsViewsPath);
    final context = tester.element(find.byType(SavedViewsScreen));
    showSaveViewDialog(
      context,
      mode: SaveViewMode.edit,
      view: fake.views.firstWhere((v) => v.id == 6),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Dialog), findsOne);
    expect(tester.getSize(find.byType(Dialog)), phone);
    expectNothingCut(tester, {const Key('views_table')});
  });

  for (final kind in [SavedViewKind.report, SavedViewKind.dashboard]) {
    testWidgets('the schedule editor (${kind.name}) is a full-screen sheet', (
      tester,
    ) async {
      await pump(tester, analyticsSchedulesPath);
      final context = tester.element(find.byType(SchedulesScreen));
      showScheduleDialog(
        context,
        viewId: 1,
        viewName: 'Ventas del mes',
        viewKind: kind,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(Dialog)), phone);
      expectNothingCut(tester, {const Key('schedules_table')});
      // One vertical scroll: the editor's fields scroll as one.
      await tester.tap(find.text('Mensual'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('schedule_month_day')), '31');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
