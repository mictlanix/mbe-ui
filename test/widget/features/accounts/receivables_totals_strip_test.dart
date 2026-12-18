import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/fact_strip_row.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart'
    hide AgingBucket;
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_totals_strip.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';

import '../../../unit/features/accounts/collection_fixtures.dart';
import '../../../unit/features/accounts/receivables_fixtures.dart';
import 'receivables_harness.dart';

void main() {
  late ReceivablesHarness harness;
  setUp(() => harness = ReceivablesHarness());

  // Wide enough for the four cards on one row in the test font, whose glyphs
  // are a full em wide.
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

  Finder previous() => key('receivables_totals_buckets_previous');
  Finder next() => key('receivables_totals_buckets_next');
  bool enabled(WidgetTester tester, Finder f) =>
      tester.widget<IconButton>(f).onPressed != null;
  // The bucket card shows one bucket; the others are out of the tree.
  void expectBucket(String shown) {
    for (final k in ['1_30', '31_60', '61_90', '90_plus']) {
      expect(
        key('receivables_totals_$k'),
        k == shown ? findsOneWidget : findsNothing,
        reason: k,
      );
    }
  }

  testWidgets('shows owed, overdue, current and, one at a time, the four '
      'overdue buckets as the server sums them', (tester) async {
    await harness.pumpChild(
      tester,
      ReceivablesTotalsStrip(totals: totals()),
      surface: wide,
    );

    expect(find.text('Adeudo'), findsOneWidget);
    expect(find.text('Vencido'), findsOneWidget);
    expect(find.text('Al corriente'), findsOneWidget);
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

    final expected = {
      '1_30': ('Vencido 1–30 días', '30,000.00'),
      '31_60': ('Vencido 31–60 días', '10,200.00'),
      '61_90': ('Vencido 61–90 días', '0.00'),
      '90_plus': ('Vencido +90 días', '0.00'),
    };
    for (final (i, MapEntry(key: k, value: (label, amount)))
        in expected.entries.indexed) {
      if (i > 0) {
        await tester.tap(next());
        await tester.pumpAndSettle();
      }
      expectBucket(k);
      expect(find.text(label), findsOneWidget);
      expect(
        tester.widget<Text>(key('receivables_totals_$k')).data,
        contains(amount),
      );
    }
  });

  testWidgets('wraps instead of overflowing at phone width', (tester) async {
    await harness.pumpChild(
      tester,
      ReceivablesTotalsStrip(totals: totals()),
      surface: const Size(360, 800),
    );

    expect(tester.takeException(), isNull);
    // The phone strip keeps the short labels.
    expect(find.text('+90'), findsOneWidget);
  });

  testWidgets('owed, overdue, current and the bucket card share one row of '
      'equal cards (#342, #446)', (tester) async {
    await harness.pumpChild(
      tester,
      ReceivablesTotalsStrip(totals: totals()),
      surface: wide,
    );

    final cards = find.descendant(
      of: key('receivables_totals'),
      matching: find.byType(KpiTileCard),
    );
    expect(cards, findsNWidgets(4));
    expect(
      find.descendant(
        of: key('receivables_totals_buckets'),
        matching: key('receivables_totals_1_30'),
      ),
      findsOneWidget,
    );
    expect(find.byType(FactStripRow), findsNothing);

    // One row: every card is as wide and as tall, on the same top edge.
    final rects = [for (var i = 0; i < 4; i++) tester.getRect(cards.at(i))];
    expect(rects.map((r) => r.width).toSet(), hasLength(1));
    expect(rects.map((r) => r.height).toSet(), hasLength(1));
    expect(rects.map((r) => r.top).toSet(), hasLength(1));

    // And they fill it: no space left at the end.
    final row = tester.getRect(key('receivables_totals'));
    expect(rects.first.left, moreOrLessEquals(row.left));
    expect(rects.last.right, moreOrLessEquals(row.right));
  });

  testWidgets('cards that do not all fit on one row keep their measured '
      'width and wrap (#446)', (tester) async {
    await harness.pumpChild(
      tester,
      ReceivablesTotalsStrip(totals: totals()),
      surface: const Size(900, 1000),
    );

    expect(tester.takeException(), isNull);
    final cards = find.descendant(
      of: key('receivables_totals'),
      matching: find.byType(KpiTileCard),
    );
    final rects = [for (var i = 0; i < 4; i++) tester.getRect(cards.at(i))];
    expect(rects.map((r) => r.top).toSet().length, greaterThan(1));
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

  group('the bucket card (#446)', () {
    testWidgets('its arrows step through the buckets and are disabled at the '
        'ends', (tester) async {
      await harness.pumpChild(
        tester,
        ReceivablesTotalsStrip(totals: totals()),
        surface: wide,
      );

      expectBucket('1_30');
      expect(enabled(tester, previous()), isFalse);
      expect(enabled(tester, next()), isTrue);
      expect(find.byTooltip('Página anterior'), findsOneWidget);
      expect(find.byTooltip('Página siguiente'), findsOneWidget);

      expect(find.text('1 / 4'), findsOneWidget);
      for (final (i, k) in ['31_60', '61_90', '90_plus'].indexed) {
        await tester.tap(next());
        await tester.pumpAndSettle();
        expectBucket(k);
        expect(
          tester.widget<Text>(key('receivables_totals_buckets_position')).data,
          '${i + 2} / 4',
        );
      }
      expect(enabled(tester, previous()), isTrue);
      expect(enabled(tester, next()), isFalse);

      await tester.tap(previous());
      await tester.pumpAndSettle();
      expectBucket('61_90');
      expect(tester.takeException(), isNull);
    });

    testWidgets('a screen reader hears its position', (tester) async {
      final semantics = tester.ensureSemantics();
      await harness.pumpChild(
        tester,
        ReceivablesTotalsStrip(totals: totals()),
        surface: wide,
      );

      expect(find.bySemanticsLabel('Página 1 de 4'), findsOneWidget);
      await tester.tap(next());
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Página 2 de 4'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('its arrows take keyboard focus', (tester) async {
      await harness.pumpChild(
        tester,
        ReceivablesTotalsStrip(totals: totals()),
        surface: wide,
      );

      // The previous arrow is disabled on the first bucket, so Tab lands on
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
      expectBucket('31_60');
    });

    testWidgets('a drag toward the start shows the next bucket, and back', (
      tester,
    ) async {
      await harness.pumpChild(
        tester,
        ReceivablesTotalsStrip(totals: totals()),
        surface: wide,
      );

      await tester.drag(key('receivables_totals_1_30'), const Offset(-200, 0));
      await tester.pumpAndSettle();
      expectBucket('31_60');

      await tester.drag(key('receivables_totals_31_60'), const Offset(200, 0));
      await tester.pumpAndSettle();
      expectBucket('1_30');
    });

    testWidgets('right to left, a drag toward the start (right) shows the '
        'next bucket', (tester) async {
      await harness.pumpChild(
        tester,
        Directionality(
          textDirection: TextDirection.rtl,
          child: ReceivablesTotalsStrip(totals: totals()),
        ),
        surface: wide,
      );

      await tester.drag(key('receivables_totals_1_30'), const Offset(200, 0));
      await tester.pumpAndSettle();
      expectBucket('31_60');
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

  group('with the collection figures (spec 088)', () {
    ReceivablesTotalsStrip strip() => ReceivablesTotalsStrip(
      totals: totals(),
      collection: CollectionStripData(
        value: AsyncData(aCollectionPerformance()),
        periodLabel: 'noviembre de 2026',
        onRetry: () {},
      ),
    );

    testWidgets('DSO and CEI follow Adeudo and Vencido, and Al corriente '
        'moves into the paged card, first of eight', (tester) async {
      await harness.pumpChild(tester, strip(), surface: wide);

      final cards = find.descendant(
        of: key('receivables_totals'),
        matching: find.byType(KpiTileCard),
      );
      expect(cards, findsNWidgets(5));
      expect(
        find.descendant(
          of: key('receivables_totals_buckets'),
          matching: key('receivables_totals_current'),
        ),
        findsOneWidget,
      );
      expect(key('receivables_totals_1_30'), findsNothing);
      expect(key('receivables_kpi_dso'), findsOneWidget);
      expect(key('receivables_kpi_cei'), findsOneWidget);
      expect(find.text('1 / 8'), findsOneWidget);
    });

    testWidgets('a phone lists the five collection figures as facts after '
        'the seven aging ones, under the regular keys (US7)', (tester) async {
      await harness.pumpChild(tester, strip(), surface: const Size(360, 1400));

      expect(tester.takeException(), isNull);
      expect(find.byType(KpiTileRow), findsNothing);
      final facts = tester.widget<FactStripRow>(find.byType(FactStripRow));
      expect(facts.facts, hasLength(12));
      for (final k in [
        'receivables_kpi_dso',
        'receivables_kpi_cei',
        'receivables_kpi_due',
        'receivables_kpi_due_collected',
        'receivables_kpi_credit_sales',
      ]) {
        expect(
          find.descendant(of: find.byType(FactStripRow), matching: key(k)),
          findsOneWidget,
          reason: k,
        );
      }
      expect(
        tester.widget<Text>(key('receivables_kpi_dso')).data,
        '41.25 días',
      );
      expect(find.text('DSO · noviembre de 2026'), findsOneWidget);
      expect(
        tester.getTopLeft(key('receivables_kpi_dso')).dy,
        greaterThanOrEqualTo(
          tester.getTopLeft(key('receivables_totals_90_plus')).dy,
        ),
      );
    });

    testWidgets('on a phone a failed figure reads "—" and its tap retries', (
      tester,
    ) async {
      var retries = 0;
      await harness.pumpChild(
        tester,
        ReceivablesTotalsStrip(
          totals: totals(),
          collection: CollectionStripData(
            value: AsyncError(Exception('x'), StackTrace.empty),
            periodLabel: 'noviembre de 2026',
            onRetry: () => retries++,
          ),
        ),
        surface: const Size(360, 1400),
      );

      expect(tester.widget<Text>(key('receivables_kpi_cei')).data, '—');
      expect(
        find.byTooltip('No se pudo cargar. Toca para reintentar.'),
        findsNWidgets(5),
      );
      await tester.tap(key('receivables_kpi_credit_sales'));
      expect(retries, 1);
    });
  });

  group('on a phone with onOpenDetail (spec 088 US7)', () {
    testWidgets('Vencido, Al corriente and the ranges open as the tiles do; '
        'Adeudo does not', (tester) async {
      final opened = <(AgingBucket?, bool)>[];
      await harness.pumpChild(
        tester,
        ReceivablesTotalsStrip(
          totals: totals(),
          onOpenDetail: ({range, overdue = false}) =>
              opened.add((range, overdue)),
        ),
        surface: const Size(360, 800),
      );

      for (final k in [
        'owed',
        'overdue',
        'current',
        '1_30',
        '31_60',
        '61_90',
        '90_plus',
      ]) {
        await tester.tap(key('receivables_totals_$k'));
      }
      expect(opened, [
        (null, true),
        (AgingBucket.current, false),
        (AgingBucket.b1_30, false),
        (AgingBucket.b31_60, false),
        (AgingBucket.b61_90, false),
        (AgingBucket.b90Plus, false),
      ]);
    });

    testWidgets('without it no fact is a link', (tester) async {
      await harness.pumpChild(
        tester,
        ReceivablesTotalsStrip(totals: totals()),
        surface: const Size(360, 800),
      );

      expect(find.byType(InkWell), findsNothing);
    });
  });
}
