import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/design/text_scale.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/analytics_detail_screen.dart';

import '../../../golden/golden_harness.dart' show loadGoldenFonts;
import 'analytics_harness.dart';

/// Spec 085 T035 (wireframes "Detalle de alerta" compact tier and "Dialog:
/// Exportar", constitution §V): the drill-down and the export dialog at
/// 390 × 844 and at 1280 × 800, both at the largest text size.
///
/// Real fonts are loaded: the test font's square glyphs are about twice as
/// wide as Roboto's, which would make every width finding an artifact.
///
/// Truncated cells inside the table, and the app-bar title, are accepted at
/// phone width (wireframes "Detalle de alerta" compact tier shows both cut),
/// so the cut-text check skips them.

// Not the overdue orders, which show only their balance (#509).
final _query = DetailQuery(
  kind: api.DetailKind.orders,
  start: DateTime(2026, 12, 1),
  end: DateTime(2026, 12, 16),
);

/// A full page with large figures and every sum, cost included.
DetailPage _page() => DetailPage(
  asOf: DateTime(2026, 12, 15, 10),
  page: CatalogPage(
    items: [
      for (var id = 30251; id < 30251 + 20; id++)
        api.AnalyticsDetailItem(
          (b) => b
            ..kind = api.DetailKind.orders
            ..id = id
            ..folio = 'V-$id'
            ..date = DateTime.utc(2026, 10, 2, 16)
            ..facility = 51
            ..customer = 7
            ..customerName = 'Construcciones del Norte de Coahuila'
            ..salesperson = 3
            ..amount = '48210.00',
        ),
    ],
    total: 3482,
    pageIndex: 0,
    pageSize: kDetailPageSize,
  ),
  sums: const {
    'amount': '186167786.78',
    'quantity': '123456.0000',
    'discount': '1234567.89',
    'cost': '98765432.10',
    'margin': '87402354.68',
    'amount_with_cost': '44452467.45',
    'cost_coverage': '0.2388',
  },
);

void expectNothingCutOutsideTable(WidgetTester tester) {
  final skipped = {
    const Key('analytics_detail_table'),
    const Key('analytics_detail_title'),
  };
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
    h.repository.detailResult = _page();
  });

  Future<void> pump(WidgetTester tester, Size surface) async {
    tester.platformDispatcher.textScaleFactorTestValue =
        TextSizeLevel.extraLarge.factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await h.pumpRouter(
      tester,
      routes: [
        GoRoute(
          path: analyticsPath,
          builder: (_, _) => const Scaffold(body: Text('tablero')),
        ),
        GoRoute(
          path: analyticsDetailPath,
          builder: (_, state) =>
              AnalyticsDetailScreen(query: DetailQuery.fromUri(state.uri)),
        ),
      ],
      location: _query.toUri(analyticsDetailPath).toString(),
      who: AnalyticsHarness.admin(),
      surface: surface,
      appTheme: true,
    );
    expect(tester.takeException(), isNull);
  }

  for (final (tier, surface) in [
    ('phone', AnalyticsHarness.phone),
    ('desktop', AnalyticsHarness.desktop),
  ]) {
    group('$tier at the largest text size', () {
      testWidgets('nothing overflows or is cut outside the table', (
        tester,
      ) async {
        await pump(tester, surface);

        expect(key('analytics_detail_title'), findsOne);
        expect(key('analytics_detail_scope'), findsOne);
        expect(key('analytics_detail_sums'), findsOne);
        expectNothingCutOutsideTable(tester);
        // The page itself never scrolls sideways.
        final appBar = tester.getRect(find.byType(AppBar));
        expect(appBar.width, surface.width);
      });

      testWidgets('the sums stay within the width and leave the table room', (
        tester,
      ) async {
        await pump(tester, surface);

        const all = [
          'total',
          'amount',
          'quantity',
          'discount',
          'cost',
          'margin',
        ];
        void inside(String k) {
          final rect = tester.getRect(key('analytics_detail_sum_$k'));
          expect(rect.left, greaterThanOrEqualTo(0), reason: k);
          expect(rect.right, lessThanOrEqualTo(surface.width), reason: k);
        }

        if (tier == 'phone') {
          // A strip that wraps: every sum shows, on more than one line.
          all.forEach(inside);
          expect(
            tester.getRect(key('analytics_detail_sum_margin')).top,
            greaterThan(tester.getRect(key('analytics_detail_sum_total')).top),
          );
        } else {
          // One row: the count and the amount, then the rest paged in one
          // card.
          inside('total');
          inside('amount');
          final more = tester.getRect(key('analytics_detail_sums_more'));
          expect(more.right, lessThanOrEqualTo(surface.width));
          expect(more.top, tester.getRect(key('analytics_detail_sums')).top);
          for (final k in all.skip(2)) {
            expect(key('analytics_detail_sum_$k'), findsOne, reason: k);
            inside(k);
            await tester.tap(key('analytics_detail_sums_next'));
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull);
        }
        // The table keeps room for its heading, a few rows and its footer.
        expect(
          tester.getRect(key('analytics_detail_table')).height,
          greaterThan(250),
        );
      });

      testWidgets('the table keeps Folio frozen and scrolls sideways inside '
          'itself', (tester) async {
        await pump(tester, surface);

        final table = tester.widget<DataTableView<api.AnalyticsDetailItem>>(
          key('analytics_detail_table'),
        );
        expect(table.frozenColumns, 1);
        final folio = find.text('V-30251').hitTestable();
        expect(folio, findsOne);
        final folioLeft = tester.getRect(folio).left;
        final title = tester.getRect(key('analytics_detail_title'));

        final sideways = find.descendant(
          of: key('analytics_detail_table'),
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.right,
          ),
        );
        if (tier == 'phone') {
          // Too narrow for every column: the table scrolls sideways.
          expect(sideways, findsWidgets);
          await tester.dragFrom(
            tester.getCenter(key('analytics_detail_table')),
            const Offset(-300, 0),
          );
          await tester.pumpAndSettle();
          expect(
            [
              for (final e in sideways.evaluate())
                (e as StatefulElement).state as ScrollableState,
            ].any((s) => s.position.pixels > 0),
            isTrue,
          );
        }
        // Folio stays where it was; the page around the table didn't move.
        expect(tester.getRect(folio).left, folioLeft);
        expect(tester.getRect(key('analytics_detail_title')), title);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the Export action', (tester) async {
        await pump(tester, surface);

        final action = find.descendant(
          of: find.byType(AppBar),
          matching: key('analytics_export'),
        );
        expect(action, findsOne);
        expect(
          tester.widget(action),
          tier == 'phone' ? isA<IconButton>() : isA<OutlinedButton>(),
        );
        final rect = tester.getRect(action);
        expect(rect.right, lessThanOrEqualTo(surface.width));
      });

      testWidgets('the filter panel opens with its buttons reachable', (
        tester,
      ) async {
        await pump(tester, surface);

        await tester.tap(key('analytics_detail_filters'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(key('filter_sheet_apply_button').hitTestable(), findsOne);
        expect(key('analytics_detail_sort_amountAsc'), findsOne);
        await tester.scrollUntilVisible(
          key('analytics_detail_sort_documentAsc'),
          100,
          scrollable: find
              .ancestor(
                of: key('analytics_detail_sort_documentAsc'),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(
          key('analytics_detail_sort_documentAsc').hitTestable(),
          findsOne,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('the export dialog opens with its buttons reachable', (
        tester,
      ) async {
        await pump(tester, surface);

        await tester.tap(key('analytics_export'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (tier == 'phone') {
          // ResponsiveDialog's compact form fills the screen.
          expect(tester.getSize(find.byType(Dialog)), surface);
          expect(key('responsive_dialog_close').hitTestable(), findsOne);
        }
        expect(key('analytics_export_confirm').hitTestable(), findsOne);
        for (final f in ['xlsx', 'pdf', 'csv']) {
          expect(key('analytics_export_format_$f').hitTestable(), findsOne);
        }

        // PDF over the limit: the note shows, nothing overflows.
        await tester.tap(key('analytics_export_format_pdf'));
        await tester.pumpAndSettle();
        expect(key('analytics_export_pdf_limit'), findsOne);
        expect(tester.takeException(), isNull);
        expectNothingCutOutsideTable(tester);
      });
    });
  }
}
