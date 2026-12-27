import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/applied_filter_field.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_filter_sheet.dart';

import 'analytics_harness.dart';

void main() {
  late AnalyticsHarness h;
  late List<DashboardChoice> changes;

  setUp(() {
    h = AnalyticsHarness();
    changes = [];
  });

  /// The button over a route that reads its choice from the URL and, like
  /// the screen, goes to each new choice.
  Future<GoRouter> pump(
    WidgetTester tester, {
    String location = '/analytics',
    User? who,
  }) => h.pumpRouter(
    tester,
    who: who ?? AnalyticsHarness.admin(),
    location: location,
    routes: [
      GoRoute(
        path: '/analytics',
        builder: (context, state) => Scaffold(
          body: Center(
            child: AnalyticsFiltersButton(
              choice: DashboardChoice.fromQuery(ListQuery.fromUri(state.uri)),
              onChanged: (choice) {
                changes.add(choice);
                context.go(choice.toQuery().toUri('/analytics').toString());
              },
            ),
          ),
        ),
      ),
    ],
  );

  Badge badge(WidgetTester tester) => tester.widget<Badge>(
    find.ancestor(of: key('analytics_filters'), matching: find.byType(Badge)),
  );

  Future<void> open(WidgetTester tester) async {
    await tester.tap(key('analytics_filters'));
    await tester.pumpAndSettle();
  }

  group('the badge counts non-default comparison and branch', () {
    testWidgets('defaults: no badge', (tester) async {
      await pump(tester);
      expect(badge(tester).isLabelVisible, isFalse);
    });

    testWidgets('same period last year: 1', (tester) async {
      await pump(tester, location: '/analytics?vs=ly');
      expect(badge(tester).isLabelVisible, isTrue);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('last year and one branch, wide scope: 2', (tester) async {
      await pump(tester, location: '/analytics?vs=ly&facility=12');
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('the period is not counted: it has its own chips', (
      tester,
    ) async {
      await pump(tester, location: '/analytics?period=today');
      expect(badge(tester).isLabelVisible, isFalse);
    });

    testWidgets('a scoped user\'s branch is not counted: it is not a choice', (
      tester,
    ) async {
      await pump(
        tester,
        location: '/analytics?facility=12',
        who: AnalyticsHarness.user(),
      );
      expect(badge(tester).isLabelVisible, isFalse);
    });
  });

  testWidgets('the panel shows "Comparar con" as two chips, the current one '
      'selected, and picking the other reports it', (tester) async {
    await pump(tester);
    await open(tester);

    expect(find.text('Comparar con'), findsOneWidget);
    ChoiceChip chip(String k) => tester.widget<ChoiceChip>(key(k));
    expect(chip('analytics_compare_previous').selected, isTrue);
    expect(chip('analytics_compare_last_year').selected, isFalse);

    await tester.tap(key('analytics_compare_last_year'));
    await tester.pumpAndSettle();

    // The open panel follows the choice; nothing is reported until Aplicar.
    expect(changes, isEmpty);
    expect(chip('analytics_compare_last_year').selected, isTrue);
    expect(chip('analytics_compare_previous').selected, isFalse);

    await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
    await tester.pumpAndSettle();
    expect(changes.single.comparison, DashboardComparison.samePeriodLastYear);
  });

  testWidgets('a wide user gets the facility picker, "Todas" by default', (
    tester,
  ) async {
    await pump(tester);
    await open(tester);

    expect(key('analytics_filter_facility'), findsOneWidget);
    expect(
      find.descendant(
        of: key('analytics_filter_facility'),
        matching: find.text('Todas las sucursales'),
      ),
      findsOneWidget,
    );
    expect(key('analytics_filter_facility_all'), findsNothing);
    expect(key('analytics_filter_facility_fixed'), findsNothing);
  });

  testWidgets('a wide user with a branch sees its name and can go back to '
      'every branch', (tester) async {
    await pump(tester, location: '/analytics?facility=12');
    await open(tester);

    expect(
      find.descendant(
        of: key('analytics_filter_facility'),
        matching: find.text('Sucursal 12'),
      ),
      findsOneWidget,
    );
    await tester.tap(key('analytics_filter_facility_all'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
    await tester.pumpAndSettle();
    expect(changes.single.facilityId, isNull);
  });

  testWidgets('a wide user who can\'t read facilities sees a chosen branch '
      'read-only with a ✕ that removes it', (tester) async {
    await pump(
      tester,
      location: '/analytics?facility=12',
      who: AnalyticsHarness.user(rights: AnalyticsHarness.salesAllBranches),
    );
    await open(tester);

    expect(key('analytics_filter_facility'), findsNothing);
    expect(key('analytics_filter_facility_applied'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: key('analytics_filter_facility_applied'),
        matching: find.byIcon(Icons.close),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
    await tester.pumpAndSettle();
    expect(changes.single.facilityId, isNull);
  });

  testWidgets('a scoped user sees their own branch read-only, with no picker '
      'and no ✕', (tester) async {
    await pump(tester, who: AnalyticsHarness.user());
    await open(tester);

    expect(key('analytics_filter_facility'), findsNothing);
    final field = key('analytics_filter_facility_fixed');
    expect(field, findsOneWidget);
    expect(tester.widget<AppliedFilterField>(field).onRemove, isNull);
    expect(
      find.descendant(of: field, matching: find.text('Sucursal 51')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: field, matching: find.byIcon(Icons.close)),
      findsNothing,
    );
  });

  testWidgets('clear all restores the default comparison and branch and '
      'keeps the period', (tester) async {
    final router = await pump(
      tester,
      location: '/analytics?period=last-month&vs=ly&facility=12',
    );
    await open(tester);

    await tester.tap(key('filter_sheet_clear_all_button'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
    await tester.pumpAndSettle();
    expect(
      changes.single,
      const DashboardChoice(period: PresetPeriod(PeriodPreset.lastMonth)),
    );
    expect(
      router.routeInformationProvider.value.uri.toString(),
      '/analytics?period=last-month',
    );
    expect(badge(tester).isLabelVisible, isFalse);
  });
}
