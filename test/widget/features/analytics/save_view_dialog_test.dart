import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/saved_view_target.dart';
import 'package:mbe_ui/features/analytics/presentation/views/save_view_dialog.dart';

import '../../../unit/features/analytics/fake_saved_views_repository.dart';
import '../../../unit/features/analytics/saved_views_fixtures.dart';
import 'analytics_harness.dart';

/// Spec 092 T014: the save dialog, create mode.
void main() {
  late AnalyticsHarness harness;
  late FakeSavedViewsRepository fake;
  SavedView? result;
  var closed = false;

  setUp(() {
    harness = AnalyticsHarness();
    fake = FakeSavedViewsRepository();
    result = null;
    closed = false;
  });

  ReportTarget report(PeriodChoice period) => ReportTarget.from(
    ExploreDefinition(
      period: period,
      measures: const [api.MeasureKey.netSales],
    ),
    today: AnalyticsHarness.today,
    scope: const WideAccountsScope(),
  )!;

  Future<void> open(
    WidgetTester tester,
    SavedViewTarget target, {
    Size surface = AnalyticsHarness.desktop,
  }) async {
    await harness.pumpChild(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: const Key('open'),
          onPressed: () async {
            result = await showSaveViewDialog(
              context,
              mode: SaveViewMode.create,
              target: target,
            );
            closed = true;
          },
          child: const Text('open'),
        ),
      ),
      surface: surface,
      extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
    );
    await tester.tap(key('open'));
    await tester.pumpAndSettle();
  }

  String periodShown(WidgetTester tester) => tester
      .widget<DropdownButtonFormField<ViewPeriodKey>>(key('save_view_period'))
      .initialValue!
      .wire;

  testWidgets('defaults the period to the screen\'s preset', (tester) async {
    await open(tester, report(const PresetPeriod(PeriodPreset.lastMonth)));
    expect(key('save_view_dialog'), findsOneWidget);
    expect(periodShown(tester), 'last_month');
    expect(find.text('Mes pasado'), findsWidgets);
  });

  testWidgets('a custom range defaults to Fechas fijas with its dates', (
    tester,
  ) async {
    await open(
      tester,
      report(CustomPeriod(DateTime(2026, 11, 1), DateTime(2026, 11, 5))),
    );
    expect(periodShown(tester), 'fixed');
    expect(key('save_view_range'), findsOneWidget);
    expect(find.textContaining('2026-11-01'), findsOneWidget);
  });

  testWidgets('a name is required', (tester) async {
    await open(tester, report(const PresetPeriod(PeriodPreset.thisMonth)));
    bool canSave() =>
        tester.widget<FilledButton>(key('save_view_submit')).onPressed != null;
    String? error() =>
        tester.widget<TextField>(key('save_view_name')).decoration!.errorText;
    expect(canSave(), isFalse);
    expect(error(), isNull);

    await tester.enterText(key('save_view_name'), '   ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(canSave(), isFalse);
    expect(fake.created, isEmpty);

    await tester.enterText(key('save_view_name'), 'Ventas');
    await tester.pump();
    expect(canSave(), isTrue);
  });

  testWidgets('saving sends the target\'s definition, name and period', (
    tester,
  ) async {
    final target = report(const PresetPeriod(PeriodPreset.lastMonth));
    await open(tester, target);
    await tester.enterText(key('save_view_name'), '  qa092 ventas  ');
    await tester.pump();
    await tester.tap(key('save_view_submit'));
    await tester.pumpAndSettle();
    final (kind, definition, draft) = fake.created.single;
    expect(kind, SavedViewKind.report);
    expect(definition, target.definition);
    expect(draft.name, 'qa092 ventas');
    expect(draft.period.key, ViewPeriodKey.lastMonth);
    expect(closed, isTrue);
    expect(result!.name, 'qa092 ventas');
    expect(key('save_view_dialog'), findsNothing);
  });

  testWidgets('a new view says it is shared after saving', (tester) async {
    await open(tester, report(const PresetPeriod(PeriodPreset.lastMonth)));
    expect(key('save_view_share_later'), findsOneWidget);
    expect(find.text('Compartir con'), findsNothing);
  });

  testWidgets('a taken name shows under Nombre and keeps the dialog open', (
    tester,
  ) async {
    fake.failures['createView'] = aRefusal(409, 'resource.already_exists');
    await open(tester, report(const PresetPeriod(PeriodPreset.thisMonth)));
    await tester.enterText(key('save_view_name'), 'Repetida');
    await tester.pump();
    await tester.tap(key('save_view_submit'));
    await tester.pumpAndSettle();
    expect(find.text('Ya tienes una vista con ese nombre'), findsOneWidget);
    expect(key('save_view_dialog'), findsOneWidget);
    expect(closed, isFalse);

    // Typing again clears it, and the retry goes through.
    await tester.enterText(key('save_view_name'), 'Otra');
    await tester.pump();
    expect(find.text('Ya tienes una vista con ese nombre'), findsNothing);
    await tester.tap(key('save_view_submit'));
    await tester.pumpAndSettle();
    expect(closed, isTrue);
  });

  testWidgets('any other refusal is a banner with the localized message', (
    tester,
  ) async {
    fake.failures['createView'] = aRefusal(422, 'analytics.view_invalid', {
      'key': 'measures.0',
      'reason': 'Input should be',
    });
    await open(tester, report(const PresetPeriod(PeriodPreset.thisMonth)));
    await tester.enterText(key('save_view_name'), 'x');
    await tester.pump();
    await tester.tap(key('save_view_submit'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('La vista ya no es válida: medidas'),
      findsOneWidget,
    );
    expect(find.textContaining('Input should be'), findsNothing);
    expect(key('save_view_dialog'), findsOneWidget);
  });

  testWidgets('Guardar is off while the period is invalid', (tester) async {
    await open(tester, report(const PresetPeriod(PeriodPreset.thisMonth)));
    await tester.enterText(key('save_view_name'), 'x');
    await tester.pump();
    await tester.tap(key('save_view_period'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Últimos N días').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<FilledButton>(key('save_view_submit')).onPressed,
      isNull,
    );
    await tester.enterText(key('save_view_days'), '30');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(key('save_view_submit')).onPressed,
      isNotNull,
    );
  });

  testWidgets('Cancelar closes without saving', (tester) async {
    await open(tester, report(const PresetPeriod(PeriodPreset.thisMonth)));
    await tester.tap(key('save_view_cancel'));
    await tester.pumpAndSettle();
    expect(closed, isTrue);
    expect(result, isNull);
    expect(fake.created, isEmpty);
  });

  testWidgets('the dashboard target saves its comparison', (tester) async {
    final target = DashboardTarget.from(
      const DashboardChoice(comparison: DashboardComparison.samePeriodLastYear),
      scope: const WideAccountsScope(),
    )!;
    await open(tester, target);
    await tester.enterText(key('save_view_name'), 'Tablero');
    await tester.pump();
    await tester.tap(key('save_view_submit'));
    await tester.pumpAndSettle();
    expect(fake.created.single.$1, SavedViewKind.dashboard);
    expect(fake.created.single.$2['comparison'], 'same_period_last_year');
    expect(aSavedView().kind, SavedViewKind.report);
  });

  group('edit and copy (T023)', () {
    Future<void> openFor(
      WidgetTester tester,
      SaveViewMode mode,
      SavedView view, {
      bool admin = true,
    }) async {
      await harness.pumpChild(
        tester,
        Builder(
          builder: (context) => TextButton(
            key: const Key('open'),
            onPressed: () async {
              result = await showSaveViewDialog(
                context,
                mode: mode,
                view: view,
              );
              closed = true;
            },
            child: const Text('open'),
          ),
        ),
        who: admin
            ? AnalyticsHarness.user(
                rights: AnalyticsHarness.none,
                administrator: true,
                userId: 'admin',
              )
            : null,
        extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
      );
      await tester.tap(key('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('an edit with nothing changed sends nothing but the id', (
      tester,
    ) async {
      fake.views.add(aSavedView(sharedWith: const ['ana']));
      await openFor(tester, SaveViewMode.edit, fake.views.single);
      expect(key('save_view_share_ana'), findsOneWidget);
      await tester.tap(key('save_view_submit'));
      await tester.pumpAndSettle();
      expect(fake.viewUpdates.single, (1, null, null, null));
    });

    testWidgets('removing a shared user sends only the new list', (
      tester,
    ) async {
      fake.views.add(aSavedView(sharedWith: const ['ana', 'beto']));
      await openFor(tester, SaveViewMode.edit, fake.views.single);
      tester.widget<InputChip>(key('save_view_share_ana')).onDeleted!();
      await tester.pumpAndSettle();
      await tester.tap(key('save_view_submit'));
      await tester.pumpAndSettle();
      final (id, name, period, shared) = fake.viewUpdates.single;
      expect((id, name, period), (1, null, null));
      expect(shared, ['beto']);
    });

    testWidgets('a non-administrator shares an own view', (tester) async {
      fake.views.add(aSavedView(owner: 'analyst'));
      await openFor(tester, SaveViewMode.edit, fake.views.single, admin: false);
      expect(find.text('Compartir con'), findsOneWidget);
      expect(key('save_view_share_later'), findsNothing);
    });

    testWidgets('a copy offers no sharing and starts as "<name> (copia)"', (
      tester,
    ) async {
      fake.views.add(aSavedView(sharedWith: const ['ana']));
      await openFor(tester, SaveViewMode.copy, fake.views.single);
      expect(key('copy_view_dialog'), findsOneWidget);
      expect(find.text('Compartir con'), findsNothing);
      expect(find.text('Ventas del mes (copia)'), findsOneWidget);
    });

    testWidgets('a copy keeps the screen settings', (tester) async {
      fake.views.add(aSavedView(presentation: const {'show': 'table'}));
      await openFor(tester, SaveViewMode.copy, fake.views.single);
      await tester.tap(key('save_view_submit'));
      await tester.pumpAndSettle();
      expect(fake.presentations.single, {'show': 'table'});
    });
  });
}
