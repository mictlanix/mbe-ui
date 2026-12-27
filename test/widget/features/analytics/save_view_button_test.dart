import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/accounts/presentation/receivables/accounts_scope.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/saved_view_target.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/views/save_view_button.dart';

import '../../../unit/features/analytics/fake_saved_views_repository.dart';
import 'analytics_harness.dart';

/// Spec 092 T015: the shared Guardar vista button.
void main() {
  late AnalyticsHarness harness;
  late FakeSavedViewsRepository fake;

  setUp(() {
    harness = AnalyticsHarness();
    fake = FakeSavedViewsRepository();
  });

  ReportTarget target() => ReportTarget.from(
    ExploreDefinition(
      period: const PresetPeriod(PeriodPreset.lastMonth),
      measures: const [api.MeasureKey.netSales],
    ),
    today: AnalyticsHarness.today,
    scope: const WideAccountsScope(),
  )!;

  Future<GoRouter> pump(WidgetTester tester, SavedViewTarget? t) =>
      harness.pumpRouter(
        tester,
        location: '/start',
        extraOverrides: [savedViewsRepositoryProvider.overrideWithValue(fake)],
        routes: [
          GoRoute(
            path: '/start',
            builder: (_, _) => Scaffold(
              body: SaveViewButton(key: const Key('the_button'), target: t),
            ),
          ),
          GoRoute(
            path: analyticsViewsPath,
            builder: (_, _) => const Scaffold(body: Text('Vistas')),
          ),
        ],
      );

  testWidgets('saves the target\'s definition and period, then offers Ver', (
    tester,
  ) async {
    final t = target();
    final router = await pump(tester, t);
    await tester.tap(key('the_button'));
    await tester.pumpAndSettle();
    await tester.enterText(key('save_view_name'), 'qa092 botón');
    await tester.pump();
    await tester.tap(key('save_view_submit'));
    await tester.pumpAndSettle();

    final (kind, definition, draft) = fake.created.single;
    expect(definition, t.definition);
    expect(kind, t.kind);
    expect(draft.period, t.period);
    expect(find.text('Vista guardada'), findsOneWidget);

    await tester.tap(find.text('Ver'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, analyticsViewsPath);
  });

  testWidgets('is absent, not disabled, with nothing to save', (tester) async {
    await pump(tester, null);
    expect(key('the_button'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.byType(IconButton), findsNothing);
    expect(find.text('Guardar vista'), findsNothing);
  });

  testWidgets('cancelling saves nothing and shows no snackbar', (tester) async {
    await pump(tester, target());
    await tester.tap(key('the_button'));
    await tester.pumpAndSettle();
    await tester.tap(key('save_view_cancel'));
    await tester.pumpAndSettle();
    expect(fake.created, isEmpty);
    expect(find.text('Vista guardada'), findsNothing);
  });

  testWidgets('the snackbar leaves on its own, Ver or not', (tester) async {
    await pump(tester, target());
    await tester.tap(key('the_button'));
    await tester.pumpAndSettle();
    await tester.enterText(key('save_view_name'), 'qa092 se va');
    await tester.pump();
    await tester.tap(key('save_view_submit'));
    await tester.pumpAndSettle();
    expect(find.text('Vista guardada'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Vista guardada'), findsNothing);
  });
}
