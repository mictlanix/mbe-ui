import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/charts/heatmap_chart.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_dashboard_screen.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import '../../../golden/golden_harness.dart' show loadGoldenFonts;
import 'analytics_harness.dart';

/// Spec 085 T034 (wireframes "Tablero" compact tier, constitution §V, §VI):
/// Tablero at 390 × 844 and at 1280 × 800, both at the largest text size.
final _routes = [
  GoRoute(
    path: '/analytics',
    builder: (context, state) => Scaffold(
      body: AnalyticsDashboardScreen(query: ListQuery.fromUri(state.uri)),
    ),
  ),
];

SeriesRow _row(String label, String value, {List<SeriesKey>? keys}) =>
    SeriesRow(
      keys:
          keys ??
          [
            SeriesKey(
              dimension: api.DimensionKey.facility,
              value: label,
              label: label,
            ),
          ],
      values: {'net_sales': value},
      share: {'net_sales': '0.2500'},
    );

/// A full sales answer: four tiles with large figures, a line, a bar, a
/// donut and the heatmap, and three alerts.
FamilyDashboard _sales() {
  final base = familyDashboardFixture(AnalyticsFamily.sales);
  KpiFigure kpi(String key, String value, {String change = '104330.10'}) =>
      KpiFigure(
        key: key,
        value: value,
        comparison: '1100000.00',
        change: change,
        changePct: '0.0948',
        sparkline: [
          (date: DateTime(2026, 12, 1), value: '10.50'),
          (date: DateTime(2026, 12, 2), value: '12.00'),
        ],
      );
  // A bar label gets up to half its chart; the test font's glyphs are
  // wider than any real font's, so the names are short.
  const long = 'Centro';
  final drill = ExploreDefinition(
    period: CustomPeriod(base.start, base.end),
    measures: const [api.MeasureKey.netSales],
    dimensions: const [api.DimensionKey.date],
  );
  return FamilyDashboard(
    family: AnalyticsFamily.sales,
    asOf: base.asOf,
    start: base.start,
    end: base.end,
    comparisonStart: base.comparisonStart,
    comparisonEnd: base.comparisonEnd,
    kpis: [
      kpi('net_sales', '123456789.10'),
      kpi('margin_pct', '0.2530', change: '-0.0110'),
      kpi('orders', '123456'),
      kpi('average_ticket', '98765.43'),
    ],
    series: [
      SeriesFigure(
        key: 'sales_over_time',
        chart: ChartKind.line,
        drill: drill,
        data: SeriesData(
          measures: const ['net_sales'],
          rows: [
            for (var d = 1; d <= 16; d++)
              _row(
                '$d dic',
                '${d * 1000}.00',
                keys: [
                  SeriesKey(
                    dimension: api.DimensionKey.date,
                    value: '2026-12-${d.toString().padLeft(2, '0')}',
                    label: '$d dic',
                  ),
                ],
              ),
          ],
        ),
      ),
      SeriesFigure(
        key: 'sales_by_facility',
        chart: ChartKind.bar,
        drill: drill,
        data: SeriesData(
          measures: const ['net_sales'],
          rows: [_row(long, '1234567.89'), _row('Norte', '234567.89')],
          others: _row('', '1000.00'),
        ),
      ),
      SeriesFigure(
        key: 'payment_mix',
        chart: ChartKind.donut,
        drill: drill,
        data: SeriesData(
          measures: const ['net_sales'],
          rows: [
            _row('Efectivo', '1000.00'),
            _row('Transferencia electrónica de fondos', '3000.00'),
          ],
        ),
      ),
      SeriesFigure(
        key: 'heatmap',
        chart: ChartKind.heatmap,
        drill: drill,
        data: SeriesData(
          measures: const ['net_sales'],
          rows: [
            for (var h = 0; h < 24; h++)
              _row(
                'lun $h h',
                '${h * 10}.00',
                keys: [
                  SeriesKey(
                    dimension: api.DimensionKey.weekday,
                    value: '1',
                    label: 'lun',
                  ),
                  SeriesKey(
                    dimension: api.DimensionKey.hour,
                    value: '$h',
                    label: '$h',
                  ),
                ],
              ),
          ],
        ),
      ),
    ],
    alerts: [
      alertWithDetail(),
      const AlertFigure(key: 'lines_below_cost', count: 37, amount: '9804.50'),
      const AlertFigure(
        key: 'refund_rate',
        facilityId: 51,
        count: 1234,
        amount: '1234567.89',
      ),
    ],
  );
}

/// No one-line text on screen is cut short: every figure, label and
/// change line is whole (§V: no clipping at the largest text size).
void expectNothingCut(WidgetTester tester) {
  final cut = [
    for (final e in find.byType(RichText).hitTestable().evaluate())
      if ((e.renderObject! as RenderParagraph).didExceedMaxLines)
        (e.widget as RichText).text.toPlainText(),
  ];
  expect(cut, isEmpty);
}

void main() {
  late AnalyticsHarness h;

  // The test font's square glyphs would make every row twice as tall.
  setUpAll(loadGoldenFonts);

  setUp(() {
    h = AnalyticsHarness();
    h.repository.dashboards[AnalyticsFamily.sales] = _sales();
  });

  Future<void> pump(WidgetTester tester, Size surface) async {
    tester.platformDispatcher.textScaleFactorTestValue =
        TextSizeLevel.extraLarge.factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await h.pumpRouter(
      tester,
      routes: _routes,
      location: '/analytics',
      who: AnalyticsHarness.admin(),
      surface: surface,
      appTheme: true,
    );
    expect(tester.takeException(), isNull);
  }

  final page = find
      .descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      )
      .first;

  /// Brings [k] into view in the page, from the top, failing on any
  /// overflow or cut text on the way.
  Future<void> reach(WidgetTester tester, String k) async {
    tester.state<ScrollableState>(page).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(key(k), 200, scrollable: page);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expectNothingCut(tester);
  }

  /// Every key the page shows, top to bottom.
  const sections = [
    'analytics_alerts',
    'analytics_section_sales',
    'analytics_series_sales_over_time',
    'analytics_series_sales_by_facility',
    'analytics_series_payment_mix',
    'analytics_series_heatmap',
    'analytics_section_payments',
    'analytics_section_inventory',
    'analytics_section_receivables',
    'analytics_section_fiscal',
  ];

  /// Nothing is wider than the page, so it never scrolls sideways.
  void expectWithin(WidgetTester tester, Size surface, String k) {
    final rect = tester.getRect(key(k));
    expect(rect.left, greaterThanOrEqualTo(0), reason: k);
    expect(rect.right, lessThanOrEqualTo(surface.width), reason: k);
  }

  group('phone, text size 4', () {
    const surface = AnalyticsHarness.phone;

    testWidgets('the fixed controls take one row: the chips scroll beside the '
        'filters and reload buttons, every chip reachable (#512)', (
      tester,
    ) async {
      await pump(tester, surface);

      final scroll = key('analytics_period_scroll');
      expect(scroll, findsOneWidget);
      expectWithin(tester, surface, 'analytics_period_scroll');
      // Room for a whole chip and part of the next.
      expect(tester.getSize(scroll).width, greaterThan(150));
      for (final k in ['analytics_filters', 'analytics_reload']) {
        expectWithin(tester, surface, k);
        expect(
          tester.getCenter(key(k)).dy,
          moreOrLessEquals(tester.getCenter(scroll).dy, epsilon: 1),
          reason: k,
        );
        expect(
          tester.getTopLeft(key(k)).dx,
          greaterThanOrEqualTo(tester.getTopRight(scroll).dx),
          reason: k,
        );
      }
      expectNothingCut(tester);

      final chips = [
        for (final p in PeriodPreset.values) 'analytics_period_${p.name}',
        'analytics_period_custom',
      ];
      // The row is wider than the page: it scrolls, not the page.
      expect(tester.getRect(key(chips.last)).right, greaterThan(surface.width));
      for (final c in chips) {
        await tester.ensureVisible(key(c));
        expectNothingCut(tester);
        await tester.pumpAndSettle();
        expectWithin(tester, surface, c);
        expect(key(c).hitTestable(), findsOneWidget, reason: c);
      }
      // A chip after scrolling still works.
      await tester.ensureVisible(key('analytics_period_thisYear'));
      await tester.pumpAndSettle();
      await tester.tap(key('analytics_period_thisYear'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        h.repository.dashboardCalls.last.request.start,
        DateTime(AnalyticsHarness.today.year),
      );
    });

    testWidgets('Personalizado opens the range picker with nothing cut '
        '(#483)', (tester) async {
      await pump(tester, surface);
      await tester.ensureVisible(key('analytics_period_custom'));
      await tester.pumpAndSettle();
      await tester.tap(key('analytics_period_custom'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(DateRangePickerDialog), findsOneWidget);
      expect(
        tester
            .getSize(
              find.descendant(
                of: find.byType(DateRangePickerDialog),
                matching: find.byType(NavigationToolbar),
              ),
            )
            .height,
        kToolbarHeight,
      );
    });

    testWidgets('alerts one per row, KPI tiles two per row, charts full '
        'width, the heatmap scrolls in its card, nothing overflows', (
      tester,
    ) async {
      await pump(tester, surface);

      // Each chart card has the Explorar action, whole (#511).
      for (final c in ['sales_over_time', 'heatmap']) {
        await reach(tester, 'analytics_series_explore_$c');
        expectWithin(tester, surface, 'analytics_series_explore_$c');
      }
      tester.state<ScrollableState>(page).position.jumpTo(0);
      await tester.pumpAndSettle();

      // Alerts: one per row, each the area's width.
      final alerts = [
        'analytics_alert_overdue_credit_orders',
        'analytics_alert_lines_below_cost',
        'analytics_alert_refund_rate_51',
      ];
      await reach(tester, alerts.last);
      final area = tester.getRect(key('analytics_alerts'));
      final rows = tester.getRect(key('analytics_alert_rows'));
      expect(rows.width, area.width);
      // Clearly less than the 100 or so a tile per alert took (#512).
      expect(rows.height / alerts.length, lessThan(80));
      for (var i = 0; i < alerts.length; i++) {
        expectWithin(tester, surface, alerts[i]);
        if (i > 0) {
          expect(
            tester.getTopLeft(key(alerts[i])).dy,
            greaterThan(tester.getBottomLeft(key(alerts[i - 1])).dy),
            reason: alerts[i],
          );
        }
      }

      // KPI tiles: two per row.
      await reach(tester, 'analytics_kpi_average_ticket');
      Rect kpi(String k) => tester.getRect(
        find.ancestor(
          of: key('analytics_kpi_$k'),
          matching: find.byType(KpiTileCard),
        ),
      );
      final section = tester.getRect(key('analytics_section_sales'));
      expect(kpi('net_sales').top, kpi('margin_pct').top);
      expect(kpi('orders').top, kpi('average_ticket').top);
      expect(kpi('orders').top, greaterThan(kpi('net_sales').top));
      expect(kpi('net_sales').left, section.left);
      expect(
        kpi('margin_pct').right,
        moreOrLessEquals(section.right, epsilon: 1),
      );

      // Every chart card takes the section's width; nothing passes the page.
      for (final k in sections) {
        await reach(tester, k);
        expectWithin(tester, surface, k);
        if (k.startsWith('analytics_series_')) {
          expect(tester.getSize(key(k)).width, section.width, reason: k);
        }
      }

      // The heatmap scrolls its hour axis inside its card.
      await reach(tester, 'analytics_series_heatmap');
      final heatmap = find.byType(HeatmapChart);
      final hourScroll = find.descendant(
        of: heatmap,
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.right,
        ),
      );
      expect(hourScroll, findsOneWidget);
      final card = tester.getRect(key('analytics_series_heatmap'));
      final viewport = tester.getRect(hourScroll);
      expect(viewport.left, greaterThanOrEqualTo(card.left));
      expect(viewport.right, lessThanOrEqualTo(card.right));

      // The page itself has no sideways scroll.
      final pageScroll = find.ancestor(
        of: key('analytics_alerts'),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Scrollable &&
              (w.axisDirection == AxisDirection.right ||
                  w.axisDirection == AxisDirection.left),
        ),
      );
      expect(pageScroll, findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('desktop, text size 4', () {
    const surface = AnalyticsHarness.desktop;

    testWidgets('the filter row, alerts, tiles and charts lay out without '
        'overflow or clipping', (tester) async {
      await pump(tester, surface);

      // The scope line and Guardar vista share a row (#507).
      expect(
        tester.getCenter(key('analytics_scope_line')).dy,
        moreOrLessEquals(
          tester.getCenter(key('dashboard_save_view')).dy,
          epsilon: 1,
        ),
      );

      for (final c in [
        for (final p in PeriodPreset.values) 'analytics_period_${p.name}',
        'analytics_period_custom',
        'analytics_filters',
        'analytics_reload',
      ]) {
        expectWithin(tester, surface, c);
        expect(key(c).hitTestable(), findsOneWidget, reason: c);
      }
      for (final k in [
        ...sections,
        'analytics_kpi_net_sales',
        'analytics_kpi_average_ticket',
        'analytics_alert_refund_rate_51',
      ]) {
        await reach(tester, k);
        expectWithin(tester, surface, k);
      }
      expect(tester.takeException(), isNull);
    });
  });
}
