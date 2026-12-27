import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_result_view.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/reports/reports_screen.dart';

import '../../../golden/golden_harness.dart' show loadGoldenFonts;
import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// Spec 086 T033 (US6, FR-024, SC-007, research R18): Explorar and Reportes
/// at 390 × 844 and at 1280 × 800, at text scale 2.0.
///
/// Real fonts are loaded: the test font's square glyphs are about twice as
/// wide as Roboto's, which would make every width finding an artifact.
/// Cells inside the table and the summary button are cut on purpose (the
/// summary carries its full text in the tooltip), so the cut-text check
/// skips them.

const _bySalesperson =
    '$analyticsExplorePath?m=net_sales&m=gross_sales&d=salesperson';

void expectNothingCut(WidgetTester tester) {
  final skipped = {const Key('explore_table'), const Key('explore_summary')};
  bool inSkipped(Element e) {
    var found = false;
    e.visitAncestorElements((a) {
      found = skipped.contains(a.widget.key);
      return !found;
    });
    return found;
  }

  final cut = [
    for (final e in find.byType(RichText).hitTestable().evaluate())
      if (!inSkipped(e) &&
          (e.renderObject! as RenderParagraph).didExceedMaxLines)
        (e.widget as RichText).text.toPlainText(),
  ];
  expect(cut, isEmpty);
}

void main() {
  late AnalyticsHarness h;

  setUpAll(loadGoldenFonts);

  setUp(() {
    h = AnalyticsHarness();
    // The overlap note shows along with the result.
    h.repository.queryResult = exploreResultFixture(overlapping: true);
  });

  void largeText(WidgetTester tester) {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> pumpExplore(
    WidgetTester tester,
    Size surface, {
    String location = _bySalesperson,
  }) async {
    largeText(tester);
    await h.pumpRouter(
      tester,
      routes: [
        GoRoute(
          path: analyticsExplorePath,
          builder: (_, state) => Scaffold(
            body: ExploreScreen(query: ListQuery.fromUri(state.uri)),
          ),
        ),
      ],
      location: location,
      who: AnalyticsHarness.admin(),
      surface: surface,
      appTheme: true,
    );
    expect(tester.takeException(), isNull);
  }

  Future<void> pumpReports(WidgetTester tester, Size surface) async {
    largeText(tester);
    await h.pumpRouter(
      tester,
      routes: [
        GoRoute(
          path: analyticsReportsPath,
          builder: (_, state) => Scaffold(
            body: ReportsScreen(query: ListQuery.fromUri(state.uri)),
          ),
        ),
      ],
      location: analyticsReportsPath,
      who: AnalyticsHarness.admin(),
      surface: surface,
      appTheme: true,
    );
    expect(tester.takeException(), isNull);
  }

  // The longest definition: 12 measures and several filters (#562).
  final longest = ExploreDefinition(
    measures: catalogFixture().measures.map((m) => m.key).take(12).toList(),
    dimensions: const [
      api.DimensionKey.salesperson,
      api.DimensionKey.customer,
      api.DimensionKey.date,
    ],
    filters: const [
      ExploreFilter(
        dimension: api.DimensionKey.customer,
        value: '45',
        label: 'CONSTRUCTORA E INMOBILIARIA DEL VALLE DE MÉXICO S.A. DE C.V.',
      ),
      ExploreFilter(
        dimension: api.DimensionKey.product,
        value: '7',
        label: 'CONCRETO PAVIMENTO 45 KG/CM2 GARANTÍA 28D TMA 40MM',
      ),
      ExploreFilter(dimension: api.DimensionKey.brand, value: 'Fortaleza'),
    ],
    sort: const ExploreSort(key: 'net_sales', descending: true),
    top: 20,
  );

  // The result beside the 320 px panel: the narrowest tablet and a desktop.
  for (final (screen, width) in const [(600.0, 280.0), (1280.0, 960.0)]) {
    testWidgets('the longest definition is readable whole on a $screen px '
        'screen at text scale 2.0 (#562)', (tester) async {
      largeText(tester);
      await h.pumpChild(
        tester,
        Align(
          alignment: Alignment.topRight,
          child: SizedBox(
            width: width,
            child: ExploreResultView(
              definition: longest,
              catalog: catalogFixture(),
              onViewChanged: (_) {},
            ),
          ),
        ),
        who: AnalyticsHarness.admin(),
        surface: Size(screen, 800),
        appTheme: true,
      );
      await tester.ensureVisible(key('explore_definition'));
      await tester.tap(key('explore_definition'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final window = tester.getRect(key('explore_definition_window'));
      expect(window.left, greaterThanOrEqualTo(0));
      expect(window.right, lessThanOrEqualTo(screen));
      expect(window.width, greaterThan(440));
      await tester.ensureVisible(key('explore_definition_top'));
      await tester.pumpAndSettle();
      expect(key('explore_definition_top').hitTestable(), findsOne);
      expectNothingCut(tester);
    });
  }

  group('Explorar on a phone at text scale 2.0', () {
    testWidgets('the summary line stands for the panel; nothing is cut', (
      tester,
    ) async {
      await pumpExplore(tester, AnalyticsHarness.phone);

      // The summary at the top is the phone's Definición (#562).
      expect(key('explore_definition'), findsNothing);
      expect(key('explore_summary'), findsOne);
      expect(key('explore_measure_net_sales'), findsNothing);
      expect(key('explore_export'), findsOne);
      expect(key('explore_table'), findsOne);
      expect(key('explore_note_overlap'), findsOne);
      final tooltip = tester.widget<Tooltip>(
        find.ancestor(
          of: key('explore_summary'),
          matching: find.byType(Tooltip),
        ),
      );
      expect(
        tooltip.message,
        'Ventas netas, Ventas brutas por Vendedor · Este mes · '
        'vs Periodo anterior',
      );
      final summary = tester.widget<Text>(
        find.descendant(
          of: key('explore_summary'),
          matching: find.text(tooltip.message!),
        ),
      );
      expect(summary.maxLines, 1);
      expect(summary.overflow, TextOverflow.ellipsis);
      expectNothingCut(tester);
    });

    testWidgets('the sheet shows the panel and nothing in it is cut', (
      tester,
    ) async {
      await pumpExplore(tester, AnalyticsHarness.phone);

      await tester.tap(key('explore_summary'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(key('explore_measure_net_sales'), findsOne);
      expect(key('filter_sheet_apply_button'), findsOne);
      expect(key('filter_sheet_clear_all_button'), findsOne);
      expectNothingCut(tester);
    });

    testWidgets('changes in the sheet apply together on Aplicar', (
      tester,
    ) async {
      await pumpExplore(tester, AnalyticsHarness.phone);
      final before = h.repository.queryCalls.length;

      await tester.tap(key('explore_summary'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(key('explore_measure_orders'));
      await tester.tap(key('explore_measure_orders'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(key('explore_comparison_none'));
      await tester.tap(key('explore_comparison_none'));
      await tester.pumpAndSettle();

      expect(h.repository.queryCalls.length, before);

      await tester.tap(key('filter_sheet_apply_button'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(h.repository.queryCalls.length, before + 1);
      final request = h.repository.queryCalls.last;
      expect(request.measures, [
        api.MeasureKey.netSales,
        api.MeasureKey.grossSales,
        api.MeasureKey.orders,
      ]);
      expect(request.comparison, isNull);
      expect(key('explore_measure_net_sales'), findsNothing);
    });

    for (final (how, close) in <(String, Future<void> Function(WidgetTester))>[
      (
        'swiping it down',
        (tester) => tester.flingFrom(
          tester.getTopLeft(find.byType(BottomSheet)) +
              Offset(AnalyticsHarness.phone.width / 2, 12),
          const Offset(0, 600),
          2000,
        ),
      ),
      ('going back', (tester) => tester.binding.handlePopRoute()),
    ]) {
      testWidgets('Limpiar and then $how leaves the report as it was (#535)', (
        tester,
      ) async {
        await pumpExplore(tester, AnalyticsHarness.phone);
        final before = h.repository.queryCalls.length;
        final summary = tester
            .widget<Tooltip>(
              find.ancestor(
                of: key('explore_summary'),
                matching: find.byType(Tooltip),
              ),
            )
            .message;

        await tester.tap(key('explore_summary'));
        await tester.pumpAndSettle();
        await tester.tap(key('filter_sheet_clear_all_button'));
        await tester.pumpAndSettle();
        await close(tester);
        await tester.pumpAndSettle();

        expect(key('filter_sheet_apply_button'), findsNothing);
        expect(h.repository.queryCalls.length, before);
        expect(
          tester
              .widget<Tooltip>(
                find.ancestor(
                  of: key('explore_summary'),
                  matching: find.byType(Tooltip),
                ),
              )
              .message,
          summary,
        );
      });
    }

    testWidgets('Limpiar resets the draft to the default definition', (
      tester,
    ) async {
      await pumpExplore(tester, AnalyticsHarness.phone);

      await tester.tap(key('explore_summary'));
      await tester.pumpAndSettle();
      await tester.tap(key('filter_sheet_clear_all_button'));
      await tester.pumpAndSettle();
      await tester.tap(key('filter_sheet_apply_button'));
      await tester.pumpAndSettle();

      expect(h.repository.queryCalls.last.measures, [api.MeasureKey.netSales]);
    });

    testWidgets('the table scrolls inside itself, its first column fixed', (
      tester,
    ) async {
      await pumpExplore(tester, AnalyticsHarness.phone);

      final cell = key('explore_cell_0_gross_sales');
      final name = find.descendant(
        of: key('explore_table'),
        matching: find.text('Ana López'),
      );
      await tester.ensureVisible(name.first);
      await tester.pumpAndSettle();
      final nameBefore = tester.getTopLeft(name.first);
      final cellBefore = tester.getTopLeft(cell);

      await tester.drag(key('explore_cell_0_net_sales'), const Offset(-300, 0));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(name.first), nameBefore);
      expect(tester.getTopLeft(cell).dx, lessThan(cellBefore.dx));
      // The page itself never scrolls sideways.
      final page = tester.getRect(key('explore_scroll'));
      expect(page.left, 0);
      expect(page.width, AnalyticsHarness.phone.width);
      final table = tester.getRect(key('explore_table'));
      expect(table.right, lessThanOrEqualTo(AnalyticsHarness.phone.width));
    });
  });

  group('Explorar on a desktop at text scale 2.0', () {
    testWidgets('panel beside the result; nothing overflows or is cut', (
      tester,
    ) async {
      await pumpExplore(tester, AnalyticsHarness.desktop);

      expect(key('explore_summary'), findsNothing);
      expect(key('explore_measure_net_sales'), findsOne);
      expect(key('explore_table'), findsOne);
      expect(key('explore_note_overlap'), findsOne);
      expectNothingCut(tester);
      await tester.ensureVisible(key('explore_table'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expectNothingCut(tester);
    });
  });

  for (final (tier, surface) in [
    ('phone', AnalyticsHarness.phone),
    ('desktop', AnalyticsHarness.desktop),
  ]) {
    testWidgets('Reportes on a $tier at text scale 2.0: one column of cards, '
        'nothing cut', (tester) async {
      await pumpReports(tester, surface);

      final cards = find.byWidgetPredicate(
        (w) =>
            w is Card &&
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('reports_group_'),
        skipOffstage: false,
      );
      expect(cards, findsWidgets);
      final lefts = {
        for (final e in cards.hitTestable().evaluate())
          tester.getTopLeft(find.byWidget(e.widget)).dx,
      };
      expect(lefts, hasLength(1));
      expectNothingCut(tester);
    });
  }
}
