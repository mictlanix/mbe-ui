import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_totals_strip.dart';

import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  // Wide enough for all four bucket tiles in the test font, whose glyphs are
  // a full em wide.
  const wide = Size(1600, 1000);

  AccountTotals totals() => AccountTotals(
    owed: Decimal.parse('147420.00'),
    overdue: Decimal.parse('40200.00'),
    buckets: domainBuckets(
      current: '107220.00',
      d1: '30000.00',
      d2: '10200.00',
      d3: '0.00',
      d4: '0.00',
    ),
  );

  testWidgets('shows owed, overdue and the five buckets as the server sums '
      'them', (tester) async {
    await harness.pumpChild(
      tester,
      ReceivablesTotalsStrip(totals: totals()),
      surface: wide,
    );

    expect(find.text('Adeudo'), findsOneWidget);
    expect(find.text('Vencido'), findsOneWidget);
    expect(find.text('Al corriente'), findsOneWidget);
    expect(find.text('1–30'), findsOneWidget);
    expect(find.text('31–60'), findsOneWidget);
    expect(find.text('61–90'), findsOneWidget);
    expect(find.text('+90'), findsOneWidget);

    expect(
      tester.widget<Text>(key('receivables_totals_owed')).data,
      contains('147,420.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_totals_overdue')).data,
      contains('40,200.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_totals_current')).data,
      contains('107,220.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_totals_1_30')).data,
      contains('30,000.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_totals_31_60')).data,
      contains('10,200.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_totals_61_90')).data,
      contains('0.00'),
    );
    expect(
      tester.widget<Text>(key('receivables_totals_90_plus')).data,
      contains('0.00'),
    );
  });

  testWidgets('wraps instead of overflowing at phone width', (tester) async {
    await harness.pumpChild(
      tester,
      ReceivablesTotalsStrip(totals: totals()),
      surface: const Size(360, 800),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('+90'), findsOneWidget);
  });

  testWidgets('owed, overdue and current are Home tiles above the bucket '
      'tiles (#342, #446)', (tester) async {
    await harness.pumpChild(
      tester,
      ReceivablesTotalsStrip(totals: totals()),
      surface: wide,
    );

    final figures = key('receivables_totals_figures');
    expect(
      find.descendant(of: figures, matching: find.byType(KpiTileCard)),
      findsNWidgets(3),
    );
    for (final k in ['owed', 'overdue', 'current']) {
      expect(
        find.descendant(of: figures, matching: key('receivables_totals_$k')),
        findsOneWidget,
      );
    }
    final buckets = key('receivables_totals_buckets');
    for (final k in ['1_30', '31_60', '61_90', '90_plus']) {
      expect(
        find.descendant(of: buckets, matching: key('receivables_totals_$k')),
        findsOneWidget,
      );
    }
    // All four fit on a wide window: no arrows, and no fact strip.
    expect(key('receivables_totals_buckets_previous'), findsNothing);
    expect(key('receivables_totals_buckets_next'), findsNothing);
    expect(find.byType(FactStripRow), findsNothing);

    // One column grid: every tile is as wide, and the rows start together.
    final widths = tester
        .widgetList<KpiTileCard>(find.byType(KpiTileCard))
        .map((c) => c.width)
        .toSet();
    expect(widths, hasLength(1));
    expect(
      tester.getTopLeft(find.byType(KpiTileCard).at(3)).dx,
      tester.getTopLeft(find.byType(KpiTileCard).first).dx,
    );
  });

  group('a figure stays on one line (#446)', () {
    AccountTotals big() => AccountTotals(
      owed: Decimal.parse('99999999.99'),
      overdue: Decimal.parse('88888888.88'),
      buckets: domainBuckets(
        current: '11111111.11',
        d1: '99999999.99',
        d2: '10200.00',
        d3: '0.00',
        d4: '88888888.88',
      ),
    );

    void expectOneLineUnscaled(WidgetTester tester, String k) {
      final text = key('receivables_totals_$k');
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: text, matching: find.byType(RichText)),
      );
      // One line, laid out at its full width: nothing wrapped or clipped.
      expect(paragraph.didExceedMaxLines, isFalse, reason: k);
      expect(
        paragraph.size.width,
        moreOrLessEquals(paragraph.getMaxIntrinsicWidth(double.infinity)),
        reason: k,
      );
      // Not shrunk by the tile's scale-down either: drawn at its own size.
      expect(
        tester.getRect(text).width,
        moreOrLessEquals(tester.getSize(text).width),
        reason: k,
      );
    }

    for (final (name, scale) in [('default text', 1.0), ('large text', 2.0)]) {
      testWidgets('at \$99,999,999.99 with $name', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await harness.pumpChild(
          tester,
          ReceivablesTotalsStrip(totals: big()),
          surface: const Size(1400, 1000),
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.widget<Text>(key('receivables_totals_owed')).data,
          contains('99,999,999.99'),
        );
        for (final k in ['owed', 'overdue', 'current']) {
          expectOneLineUnscaled(tester, k);
        }
        // Whichever bucket page shows, its figures fit too.
        for (final k in ['1_30', '31_60', '61_90', '90_plus']) {
          if (key('receivables_totals_$k').evaluate().isNotEmpty) {
            expectOneLineUnscaled(tester, k);
          }
        }
      });
    }
  });

  group('the bucket carousel (#446)', () {
    // 900 wide: room for two bucket tiles beside the arrows in the test font.
    const narrow = Size(900, 1000);
    Finder previous() => key('receivables_totals_buckets_previous');
    Finder next() => key('receivables_totals_buckets_next');
    bool enabled(WidgetTester tester, Finder f) =>
        tester.widget<IconButton>(f).onPressed != null;
    void expectPage(List<String> shown, List<String> hidden) {
      for (final k in shown) {
        expect(key('receivables_totals_$k'), findsOneWidget, reason: k);
      }
      for (final k in hidden) {
        expect(key('receivables_totals_$k'), findsNothing, reason: k);
      }
    }

    testWidgets('the arrows page through the buckets and are disabled at the '
        'ends', (tester) async {
      await harness.pumpChild(
        tester,
        ReceivablesTotalsStrip(totals: totals()),
        surface: narrow,
      );

      expectPage(['1_30', '31_60'], ['61_90', '90_plus']);
      expect(enabled(tester, previous()), isFalse);
      expect(enabled(tester, next()), isTrue);
      expect(find.byTooltip('Página anterior'), findsOneWidget);
      expect(find.byTooltip('Página siguiente'), findsOneWidget);

      await tester.tap(next());
      await tester.pumpAndSettle();
      expectPage(['61_90', '90_plus'], ['1_30', '31_60']);
      expect(enabled(tester, previous()), isTrue);
      expect(enabled(tester, next()), isFalse);

      await tester.tap(previous());
      await tester.pumpAndSettle();
      expectPage(['1_30', '31_60'], ['61_90', '90_plus']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the arrows take keyboard focus', (tester) async {
      await harness.pumpChild(
        tester,
        ReceivablesTotalsStrip(totals: totals()),
        surface: narrow,
      );

      // The previous arrow is disabled on the first page, so Tab lands on
      // next; Enter turns the page.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(
        focused == null
            ? false
            : find
                  .ancestor(of: find.byWidget(focused.widget), matching: next())
                  .evaluate()
                  .isNotEmpty,
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expectPage(['61_90', '90_plus'], ['1_30', '31_60']);
    });

    testWidgets('a drag toward the start shows the next page, and back', (
      tester,
    ) async {
      await harness.pumpChild(
        tester,
        ReceivablesTotalsStrip(totals: totals()),
        surface: narrow,
      );

      await tester.drag(key('receivables_totals_1_30'), const Offset(-200, 0));
      await tester.pumpAndSettle();
      expectPage(['61_90', '90_plus'], ['1_30', '31_60']);

      await tester.drag(key('receivables_totals_61_90'), const Offset(200, 0));
      await tester.pumpAndSettle();
      expectPage(['1_30', '31_60'], ['61_90', '90_plus']);
    });

    testWidgets('right to left, a drag toward the start (right) shows the '
        'next page', (tester) async {
      await harness.pumpChild(
        tester,
        Directionality(
          textDirection: TextDirection.rtl,
          child: ReceivablesTotalsStrip(totals: totals()),
        ),
        surface: narrow,
      );

      await tester.drag(key('receivables_totals_1_30'), const Offset(200, 0));
      await tester.pumpAndSettle();
      expectPage(['61_90', '90_plus'], ['1_30', '31_60']);
    });
  });

  testWidgets('a phone keeps all seven in one strip, leaving the list its '
      'room (#342)', (tester) async {
    await harness.pumpChild(
      tester,
      ReceivablesTotalsStrip(totals: totals()),
      surface: const Size(360, 800),
    );

    expect(find.byType(KpiTileRow), findsNothing);
    expect(
      find.descendant(
        of: find.byType(FactStripRow),
        matching: key('receivables_totals_owed'),
      ),
      findsOneWidget,
    );
  });
}
