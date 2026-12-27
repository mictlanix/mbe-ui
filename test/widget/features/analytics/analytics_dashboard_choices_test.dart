import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_dashboard_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_period_chips.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

final _routes = [
  GoRoute(
    path: '/analytics',
    builder: (context, state) => Scaffold(
      body: AnalyticsDashboardScreen(query: ListQuery.fromUri(state.uri)),
    ),
  ),
];

String _remembered(DashboardChoice choice) => jsonEncode(choice.toJson());

const _key = 'analytics.dashboard.analyst';

void main() {
  late AnalyticsHarness h;
  late GoRouter router;

  setUp(() => h = AnalyticsHarness());

  Future<void> pump(
    WidgetTester tester, {
    User? who,
    String location = '/analytics',
    Map<String, Object> initialPrefs = const {},
  }) async {
    router = await h.pumpRouter(
      tester,
      routes: _routes,
      location: location,
      who: who ?? AnalyticsHarness.admin(),
      initialPrefs: initialPrefs,
      surface: const Size(1280, 4000),
    );
  }

  String location() => router.routeInformationProvider.value.uri.toString();

  DashboardChoice? stored() {
    final raw = h.prefs.getString(_key);
    return raw == null ? null : DashboardChoice.fromJson(jsonDecode(raw));
  }

  /// Hands the chips a period directly: the picker itself never returns an
  /// end before its start, so this is how an invalid range reaches the
  /// screen's validation.
  Future<void> choosePeriod(WidgetTester tester, PeriodChoice period) async {
    tester
        .widget<AnalyticsPeriodChips>(find.byType(AnalyticsPeriodChips))
        .onChanged(period);
    await tester.pumpAndSettle();
  }

  testWidgets('a preset tap reloads every section for its dates, updates the '
      'URL and is remembered', (tester) async {
    await pump(tester);
    h.repository.dashboardCalls.clear();

    await tester.tap(key('analytics_period_lastMonth'));
    await tester.pumpAndSettle();

    expect(location(), '/analytics?period=last-month');
    expect({
      for (final c in h.repository.dashboardCalls) c.family,
    }, AnalyticsFamily.values.toSet());
    for (final c in h.repository.dashboardCalls) {
      expect(c.request.start, DateTime(2026, 11, 1));
      expect(c.request.end, DateTime(2026, 11, 30));
    }
    expect(
      tester.widget<ChoiceChip>(key('analytics_period_lastMonth')).selected,
      isTrue,
    );
    expect(
      stored(),
      const DashboardChoice(period: PresetPeriod(PeriodPreset.lastMonth)),
    );
  });

  testWidgets('the scope line shows the server\'s period and comparison '
      'dates, the branch and the as-of time', (tester) async {
    await pump(tester);

    final line = tester.widget<Text>(key('analytics_scope_line')).data!;
    expect(
      line,
      startsWith('2026-12-01 – 2026-12-16 vs 2026-11-15 – 2026-11-30'),
    );
    expect(line, contains('· Todas las sucursales ·'));
    expect(line, contains('· Al 2026-12-16'));
  });

  testWidgets('a custom range ending before its start is refused with the '
      'message, and the choice is unchanged', (tester) async {
    await pump(tester, location: '/analytics?period=today');
    h.repository.dashboardCalls.clear();

    await choosePeriod(
      tester,
      CustomPeriod(DateTime(2026, 5, 10), DateTime(2026, 5, 1)),
    );

    expect(
      find.text('La fecha final es anterior a la inicial.'),
      findsOneWidget,
    );
    expect(location(), '/analytics?period=today');
    expect(h.repository.dashboardCalls, isEmpty);
    expect(stored(), isNull);
  });

  testWidgets('a range over five years is refused with the message, and the '
      'choice is unchanged', (tester) async {
    await pump(tester, location: '/analytics?period=today');
    h.repository.dashboardCalls.clear();

    await choosePeriod(
      tester,
      CustomPeriod(DateTime(2018, 1, 1), DateTime(2026, 12, 1)),
    );

    expect(
      find.text('El periodo no puede pasar de cinco años.'),
      findsOneWidget,
    );
    expect(location(), '/analytics?period=today');
    expect(h.repository.dashboardCalls, isEmpty);
    expect(stored(), isNull);
  });

  testWidgets('a valid custom range is shown and remembered as its dates', (
    tester,
  ) async {
    await pump(tester);

    await choosePeriod(
      tester,
      CustomPeriod(DateTime(2026, 3, 1), DateTime(2026, 3, 31)),
    );

    expect(
      location(),
      '/analytics?period=custom&from=2026-03-01&to=2026-03-31',
    );
    expect(
      stored()!.period,
      CustomPeriod(DateTime(2026, 3, 1), DateTime(2026, 3, 31)),
    );
  });

  testWidgets('the remembered choice is restored on reopen, and only it is '
      'requested', (tester) async {
    await pump(
      tester,
      initialPrefs: {
        _key: _remembered(
          const DashboardChoice(
            period: PresetPeriod(PeriodPreset.lastMonth),
            comparison: DashboardComparison.samePeriodLastYear,
            facilityId: 12,
          ),
        ),
      },
    );

    expect(location(), '/analytics?period=last-month&vs=ly&facility=12');
    expect(h.repository.dashboardCalls, isNotEmpty);
    for (final c in h.repository.dashboardCalls) {
      expect(c.request.start, DateTime(2026, 11, 1));
      expect(c.request.comparison, DashboardComparison.samePeriodLastYear);
      expect(c.request.facilityId, 12);
    }
  });

  testWidgets('nothing remembered stays on the defaults', (tester) async {
    await pump(tester);

    expect(location(), '/analytics');
    expect(h.repository.dashboardCalls.first.request.start, DateTime(2026, 12));
  });

  testWidgets('a restored branch the server refuses falls back to every '
      'branch and the choice is rewritten', (tester) async {
    h.repository.dashboardHandler = (request, family) async {
      if (request.facilityId == 99) {
        throw AppError.server(
          problem: ApiProblem(
            codeName: 'facility.other_facility',
            code: api.ErrorCode.facilityPeriodOtherFacility,
            params: const {},
          ),
        );
      }
      return familyDashboardFixture(family);
    };
    await pump(
      tester,
      initialPrefs: {
        _key: _remembered(
          const DashboardChoice(
            period: PresetPeriod(PeriodPreset.thisYear),
            facilityId: 99,
          ),
        ),
      },
    );

    expect(location(), '/analytics?period=this-year');
    expect(
      stored(),
      const DashboardChoice(period: PresetPeriod(PeriodPreset.thisYear)),
    );
    expect(
      tester.widget<Text>(key('analytics_scope_line')).data,
      contains('Todas las sucursales'),
    );
  });

  testWidgets('a restored branch a scoped user can no longer pick is dropped '
      'and the choice is rewritten', (tester) async {
    await pump(
      tester,
      who: AnalyticsHarness.user(),
      initialPrefs: {
        _key: _remembered(
          const DashboardChoice(
            period: PresetPeriod(PeriodPreset.today),
            facilityId: 12,
          ),
        ),
      },
    );

    expect(location(), '/analytics?period=today');
    expect(
      stored(),
      const DashboardChoice(period: PresetPeriod(PeriodPreset.today)),
    );
  });

  testWidgets('a scoped user\'s branch is fixed to their own, whatever the '
      'URL says', (tester) async {
    await pump(
      tester,
      who: AnalyticsHarness.user(),
      location: '/analytics?facility=99',
    );

    expect(h.repository.dashboardCalls, isNotEmpty);
    for (final c in h.repository.dashboardCalls) {
      expect(c.request.facilityId, 51);
    }
    expect(
      tester.widget<Text>(key('analytics_scope_line')).data,
      contains('· Sucursal 51 ·'),
    );
  });

  testWidgets('a second user gets their own choice, never the first one\'s', (
    tester,
  ) async {
    final prefs = {
      _key: _remembered(
        const DashboardChoice(period: PresetPeriod(PeriodPreset.today)),
      ),
      'analytics.dashboard.other': _remembered(
        const DashboardChoice(period: PresetPeriod(PeriodPreset.thisWeek)),
      ),
    };

    await pump(
      tester,
      who: AnalyticsHarness.user(userId: 'other'),
      initialPrefs: prefs,
    );
    expect(location(), '/analytics?period=this-week');

    await tester.tap(key('analytics_period_thisYear'));
    await tester.pumpAndSettle();
    expect(
      stored(),
      const DashboardChoice(period: PresetPeriod(PeriodPreset.today)),
      reason: 'the first user\'s memory is untouched',
    );
  });

  testWidgets('a user with nothing remembered gets the defaults even when '
      'another user has a choice', (tester) async {
    await pump(
      tester,
      who: AnalyticsHarness.user(userId: 'third'),
      initialPrefs: {
        _key: _remembered(
          const DashboardChoice(period: PresetPeriod(PeriodPreset.today)),
        ),
      },
    );

    expect(location(), '/analytics');
  });
}
