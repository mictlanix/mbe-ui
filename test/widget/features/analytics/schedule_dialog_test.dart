import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/domain/entities/schedule.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_dialog.dart';
import 'package:mbe_ui/features/auth/data/user_repository_impl.dart';
import 'package:mbe_ui/features/auth/domain/repositories/user_repository.dart';

import '../../../unit/features/analytics/fake_saved_views_repository.dart';
import '../../../unit/features/analytics/saved_views_fixtures.dart';
import 'analytics_harness.dart';

class _MockUsers extends Mock implements UserRepository {}

/// Spec 092 T026: the schedule editor.
void main() {
  late AnalyticsHarness harness;
  late FakeSavedViewsRepository fake;
  late _MockUsers users;
  Schedule? result;
  var closed = false;

  setUp(() {
    harness = AnalyticsHarness();
    fake = FakeSavedViewsRepository(views: someSavedViews());
    users = _MockUsers();
    when(
      () => users.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
      ),
    ).thenAnswer(
      (_) async => UserListResult(
        items: [
          for (final id in ['ana', 'beto'])
            UserSummary(
              userId: id,
              email: '$id@example.com',
              administrator: false,
              status: EntityStatus.active,
            ),
        ],
        total: 2,
      ),
    );
    result = null;
    closed = false;
  });

  Future<void> open(
    WidgetTester tester, {
    SavedViewKind kind = SavedViewKind.report,
    Schedule? schedule,
    bool admin = true,
  }) async {
    await harness.pumpChild(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: const Key('open'),
          onPressed: () async {
            result = await showScheduleDialog(
              context,
              viewId: 1,
              viewName: 'Ventas del mes',
              viewKind: kind,
              schedule: schedule,
            );
            closed = true;
          },
          child: const Text('open'),
        ),
      ),
      surface: const Size(1280, 1400),
      who: admin ? AnalyticsHarness.admin() : AnalyticsHarness.user(),
      extraOverrides: [
        savedViewsRepositoryProvider.overrideWithValue(fake),
        userRepositoryProvider.overrideWithValue(users),
      ],
    );
    await tester.tap(key('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  bool submitOn(WidgetTester tester) =>
      tester.widget<FilledButton>(key('schedule_submit')).onPressed != null;

  testWidgets('each cadence shows its own fields', (tester) async {
    await open(tester);
    // Weekly by default: the days.
    expect(key('schedule_weekday_1'), findsOneWidget);
    expect(key('schedule_month_day'), findsNothing);

    await tap(tester, find.text('Diario'));
    expect(key('schedule_weekday_1'), findsNothing);
    expect(key('schedule_month_day'), findsNothing);

    await tap(tester, find.text('Mensual'));
    expect(key('schedule_month_day'), findsOneWidget);
    expect(key('schedule_weekday_1'), findsNothing);
  });

  testWidgets('no day picked keeps Guardar off', (tester) async {
    await open(tester);
    await tap(tester, key('schedule_weekday_1'));
    expect(find.text('Elige al menos un día.'), findsOneWidget);
    expect(submitOn(tester), isFalse);
  });

  testWidgets('days 29 to 31 carry the shorter-month caption', (tester) async {
    await open(tester);
    await tap(tester, find.text('Mensual'));
    const caption = 'Si el mes es más corto, se envía el último día';
    for (final (day, shown) in [('28', false), ('29', true), ('31', true)]) {
      await tester.enterText(key('schedule_month_day'), day);
      await tester.pump();
      expect(find.text(caption), shown ? findsOneWidget : findsNothing);
    }
    await tester.enterText(key('schedule_month_day'), '32');
    await tester.pump();
    expect(find.text('Elige un día del 1 al 31.'), findsOneWidget);
    expect(submitOn(tester), isFalse);
  });

  testWidgets('a Tablero view offers PDF alone', (tester) async {
    await open(tester, kind: SavedViewKind.dashboard);
    expect(
      find.descendant(of: key('schedule_format'), matching: find.text('PDF')),
      findsOneWidget,
    );
    expect(find.text('XLSX'), findsNothing);
    expect(find.text('CSV'), findsNothing);
  });

  testWidgets('create sends every field, the subject defaulting to the '
      'view\'s name', (tester) async {
    await open(tester);
    await tap(tester, key('schedule_weekday_4'));
    await tap(tester, find.text('XLSX'));
    await tap(tester, key('schedule_submit'));
    final (viewId, draft) = fake.createdSchedules.single;
    expect(viewId, 1);
    expect(draft.cadence, ScheduleCadence.weekly);
    expect(draft.weekdays, [1, 4]);
    expect(draft.time, (hour: 8, minute: 0));
    expect(draft.format, ScheduleFormat.xlsx);
    expect(draft.subject, 'Ventas del mes');
    expect(draft.enabled, isTrue);
    expect(closed, isTrue);
    expect(result, isNotNull);
  });

  testWidgets('a recipient without access is marked and the dialog stays', (
    tester,
  ) async {
    fake.failures['createSchedule'] = aRefusal(
      422,
      'analytics.recipient_ineligible',
      {'user': 'ana', 'family': 'sales'},
    );
    await open(tester);
    await tester.enterText(find.byType(TextFormField), 'a');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tap(tester, find.text('ana'));
    await tap(tester, key('schedule_submit'));
    expect(key('schedule_dialog'), findsOneWidget);
    expect(closed, isFalse);
    expect(find.textContaining('ana no tiene acceso'), findsOneWidget);
    final chip = tester.widget<InputChip>(key('schedule_recipient_ana'));
    expect(chip.avatar, isNotNull);
  });

  testWidgets('without recipient rights the field reads "Sin destinatarios"', (
    tester,
  ) async {
    await open(tester, admin: false);
    expect(key('schedule_recipients_none'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('an edit sends only what changed', (tester) async {
    final s = aSchedule();
    fake.schedules.add(s);
    await open(tester, schedule: s);
    expect(key('schedule_edit_dialog'), findsOneWidget);
    await tap(tester, key('schedule_enabled'));
    await tap(tester, key('schedule_submit'));
    expect(
      fake.scheduleUpdates.single.$2,
      const ScheduleChanges(enabled: false),
    );
  });

  testWidgets('an unchanged edit sends nothing', (tester) async {
    final s = aSchedule();
    fake.schedules.add(s);
    await open(tester, schedule: s);
    await tap(tester, key('schedule_submit'));
    expect(fake.scheduleUpdates, isEmpty);
    expect(result, s);
  });
}
