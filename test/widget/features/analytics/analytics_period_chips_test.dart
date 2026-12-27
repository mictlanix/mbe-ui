import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/design/design.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_filter_sheet.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_period_chips.dart';

import 'analytics_harness.dart';

const _labels = [
  'Hoy',
  'Esta semana',
  'Este mes',
  'Mes pasado',
  'Este año',
  'Personalizado',
];

const _chipKeys = [
  'analytics_period_today',
  'analytics_period_thisWeek',
  'analytics_period_thisMonth',
  'analytics_period_lastMonth',
  'analytics_period_thisYear',
  'analytics_period_custom',
];

bool _selected(WidgetTester tester, String k) =>
    tester.widget<ChoiceChip>(key(k)).selected;

void main() {
  late AnalyticsHarness h;
  late List<PeriodChoice> changes;

  setUp(() {
    h = AnalyticsHarness();
    changes = [];
  });

  Future<void> pumpChips(
    WidgetTester tester,
    PeriodChoice period, {
    Size surface = AnalyticsHarness.desktop,
  }) => h.pumpChild(
    tester,
    AnalyticsPeriodChips(period: period, onChanged: changes.add),
    surface: surface,
  );

  testWidgets('one chip per preset and Personalizado, in order', (
    tester,
  ) async {
    await pumpChips(tester, const PresetPeriod(PeriodPreset.thisMonth));

    final lefts = [for (final k in _chipKeys) tester.getTopLeft(key(k)).dx];
    expect(lefts, [...lefts]..sort());
    for (final label in _labels) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('the chosen preset is the one selected chip', (tester) async {
    await pumpChips(tester, const PresetPeriod(PeriodPreset.lastMonth));

    for (final k in _chipKeys) {
      expect(
        _selected(tester, k),
        k == 'analytics_period_lastMonth',
        reason: k,
      );
    }
  });

  testWidgets('a custom range selects Personalizado only', (tester) async {
    await pumpChips(
      tester,
      CustomPeriod(DateTime(2026, 3, 1), DateTime(2026, 3, 31)),
    );

    for (final k in _chipKeys) {
      expect(_selected(tester, k), k == 'analytics_period_custom', reason: k);
    }
  });

  group('in a row narrower than the chips (#522)', () {
    bool inView(WidgetTester tester, String k) {
      final row = tester.getRect(key('analytics_period_scroll'));
      final chip = tester.getRect(key(k));
      return chip.left >= row.left - 0.01 && chip.right <= row.right + 0.01;
    }

    Future<void> pumpNarrow(WidgetTester tester, PeriodChoice period) async {
      await h.pumpChild(
        tester,
        Center(
          child: SizedBox(
            width: 260,
            child: AnalyticsPeriodChips(period: period, onChanged: changes.add),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final custom = CustomPeriod(DateTime(2026, 3, 1), DateTime(2026, 3, 31));

    testWidgets('the selected chip is in view when first shown', (
      tester,
    ) async {
      await pumpNarrow(tester, custom);
      expect(inView(tester, 'analytics_period_custom'), isTrue);
      expect(inView(tester, 'analytics_period_today'), isFalse);
    });

    testWidgets('it follows the period, and leaves a scroll by hand alone '
        'while the period stays', (tester) async {
      final period = ValueNotifier<PeriodChoice>(
        const PresetPeriod(PeriodPreset.today),
      );
      addTearDown(period.dispose);
      final rebuild = ValueNotifier(0);
      addTearDown(rebuild.dispose);
      await h.pumpChild(
        tester,
        Center(
          child: SizedBox(
            width: 260,
            child: ListenableBuilder(
              listenable: Listenable.merge([period, rebuild]),
              builder: (_, _) => AnalyticsPeriodChips(
                period: period.value,
                onChanged: changes.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(inView(tester, 'analytics_period_today'), isTrue);

      period.value = custom;
      await tester.pumpAndSettle();
      expect(inView(tester, 'analytics_period_custom'), isTrue);

      await tester.drag(key('analytics_period_scroll'), const Offset(2000, 0));
      await tester.pumpAndSettle();
      expect(inView(tester, 'analytics_period_today'), isTrue);
      rebuild.value++;
      await tester.pumpAndSettle();
      expect(inView(tester, 'analytics_period_today'), isTrue);
      expect(inView(tester, 'analytics_period_custom'), isFalse);
    });
  });

  testWidgets('tapping a preset reports it', (tester) async {
    await pumpChips(tester, const PresetPeriod(PeriodPreset.thisMonth));

    await tester.tap(key('analytics_period_thisYear'));
    await tester.pump();

    expect(changes, [const PresetPeriod(PeriodPreset.thisYear)]);
  });

  testWidgets('Personalizado opens the date-range picker on the current '
      'range and reports the range saved', (tester) async {
    await pumpChips(
      tester,
      CustomPeriod(DateTime(2026, 3, 1), DateTime(2026, 3, 31)),
    );

    await tester.tap(key('analytics_period_custom'));
    await tester.pumpAndSettle();
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    final dialog = tester.widget<DateRangePickerDialog>(
      find.byType(DateRangePickerDialog),
    );
    // Bounded like DateRangeFilterChip's: up to today.
    expect(dialog.lastDate, AnalyticsHarness.today);
    expect(dialog.firstDate, DateTime(2016));

    // Typed in the picker's input mode: 2026-04-02 to 2026-04-20.
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '02/04/2026');
    await tester.enterText(fields.at(1), '20/04/2026');
    final labels = MaterialLocalizations.of(
      tester.element(find.byType(DateRangePickerDialog)),
    );
    await tester.tap(find.text(labels.okButtonLabel));
    await tester.pumpAndSettle();

    expect(changes, [
      CustomPeriod(DateTime(2026, 4, 2), DateTime(2026, 4, 20)),
    ]);
  });

  testWidgets('cancelling the picker reports nothing', (tester) async {
    await pumpChips(tester, const PresetPeriod(PeriodPreset.thisMonth));

    await tester.tap(key('analytics_period_custom'));
    await tester.pumpAndSettle();
    final labels = MaterialLocalizations.of(
      tester.element(find.byType(DateRangePickerDialog)),
    );
    await tester.tap(find.byTooltip(labels.closeButtonTooltip));
    await tester.pumpAndSettle();

    expect(find.byType(DateRangePickerDialog), findsNothing);
    expect(changes, isEmpty);
  });

  testWidgets('at phone width the chips scroll sideways in their own row and '
      'every chip stays reachable', (tester) async {
    await pumpChips(
      tester,
      const PresetPeriod(PeriodPreset.thisMonth),
      surface: AnalyticsHarness.phone,
    );

    expect(key('analytics_period_scroll'), findsOneWidget);
    final tops = {for (final k in _chipKeys) tester.getTopLeft(key(k)).dy};
    expect(tops, hasLength(1), reason: 'one row');
    expect(tester.takeException(), isNull);

    await tester.dragUntilVisible(
      key('analytics_period_custom'),
      key('analytics_period_scroll'),
      const Offset(-100, 0),
    );
    final viewport = tester.getRect(key('analytics_period_scroll'));
    final custom = tester.getRect(key('analytics_period_custom'));
    expect(custom.left, greaterThanOrEqualTo(viewport.left));
    expect(custom.right, lessThanOrEqualTo(viewport.right));
    expect(key('analytics_period_custom').hitTestable(), findsOneWidget);
  });

  // §VI: a non-trivial control band asserts its insets and baselines by
  // measurement. The band is the screen's own: the reload, the chips and the
  // filters button in a CatalogFilterBar, under the real theme's tokens.
  group('the control band (constitution §VI)', () {
    final routes = [
      GoRoute(
        path: '/analytics',
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              CatalogFilterBar(
                actions: [
                  IconButton(
                    key: const Key('analytics_reload'),
                    icon: const Icon(Icons.refresh),
                    onPressed: () {},
                  ),
                ],
                filters: [
                  AnalyticsPeriodChips(
                    period: const PresetPeriod(PeriodPreset.thisMonth),
                    onChanged: (_) {},
                  ),
                  AnalyticsFiltersButton(
                    choice: const DashboardChoice(),
                    onChanged: (_) {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ];

    double baselineY(WidgetTester tester, Finder finder) {
      final box = tester.renderObject<RenderBox>(finder);
      return box.localToGlobal(Offset.zero).dy +
          box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
    }

    Future<double> pumpBand(WidgetTester tester, Size surface) async {
      await h.pumpRouter(
        tester,
        routes: routes,
        location: '/analytics',
        surface: surface,
        appTheme: true,
      );
      return Theme.of(tester.element(find.byType(CatalogFilterBar))).spacing.xs;
    }

    /// Every chip label, measured: one baseline for all of them.
    void expectOneChipBaseline(WidgetTester tester) {
      final baselines = {
        for (final label in _labels)
          baselineY(
            tester,
            find.descendant(
              of: find.byType(ChoiceChip),
              matching: find.text(label),
            ),
          ),
      };
      expect(baselines, hasLength(1), reason: '$baselines');
    }

    Rect controlsRect(WidgetTester tester) {
      var rect = tester.getRect(key('analytics_reload'));
      for (final k in [..._chipKeys, 'analytics_filters']) {
        rect = rect.expandToInclude(tester.getRect(key(k)));
      }
      return rect;
    }

    testWidgets('expanded: one row; the chips share a baseline, the filters '
        'button and the reload are centred on it, and the band\'s top and '
        'bottom insets are equal to the bar\'s spacing token', (tester) async {
      final xs = await pumpBand(tester, AnalyticsHarness.desktop);

      expect(key('analytics_period_scroll'), findsNothing);
      expectOneChipBaseline(tester);
      final chipCentre = tester.getCenter(key('analytics_period_today')).dy;
      expect(tester.getCenter(key('analytics_filters')).dy, chipCentre);
      expect(tester.getCenter(key('analytics_reload')).dy, chipCentre);

      final bar = tester.getRect(find.byType(CatalogFilterBar));
      final controls = controlsRect(tester);
      final top = controls.top - bar.top;
      final bottom = bar.bottom - controls.bottom;
      expect(top, bottom);
      expect(top, xs);
    });

    testWidgets('compact: the chips scroll in their own row with one baseline, '
        'the filters button sits on the next line, and the band\'s top and '
        'bottom insets are equal to the bar\'s spacing token', (tester) async {
      final xs = await pumpBand(tester, AnalyticsHarness.phone);

      expect(key('analytics_period_scroll'), findsOneWidget);
      expectOneChipBaseline(tester);
      final chips = tester.getRect(key('analytics_period_scroll'));
      final button = tester.getRect(key('analytics_filters'));
      expect(button.top, greaterThanOrEqualTo(chips.bottom));

      final bar = tester.getRect(find.byType(CatalogFilterBar));
      final controls = controlsRect(tester);
      final top = controls.top - bar.top;
      final bottom = bar.bottom - controls.bottom;
      expect(top, bottom);
      expect(top, xs);
      expect(tester.takeException(), isNull);
    });
  });
}
