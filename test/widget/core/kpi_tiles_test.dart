import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/branding/semantic_colors.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

void main() {
  final theme = ThemeData();
  final scheme = theme.colorScheme;
  final success = theme.semanticColors.success;

  Widget host(List<KpiTile> tiles) => MaterialApp(
    theme: theme,
    locale: const Locale('es', 'MX'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(child: KpiTileRow(tiles: tiles)),
    ),
  );

  Color? colorOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  testWidgets('a tile with no new field renders as before: a plain card, '
      'no change line, no chevron, nothing to tap', (tester) async {
    await tester.pumpWidget(
      host(const [
        KpiTile(
          icon: Icons.payments_outlined,
          value: r'$1,204.00',
          label: 'Venta neta',
          key: Key('figure'),
        ),
      ]),
    );

    expect(find.byKey(const Key('figure')), findsOneWidget);
    expect(find.text('Venta neta'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_outward), findsNothing);
    expect(find.byType(InkWell), findsNothing);
    expect(find.byType(Ink), findsNothing);
    expect(find.byIcon(Icons.arrow_upward), findsNothing);
    expect(find.byIcon(Icons.arrow_downward), findsNothing);
    final card = find.ancestor(
      of: find.byKey(const Key('figure')),
      matching: find.byType(Container),
    );
    final decoration =
        tester.widget<Container>(card.first).decoration! as BoxDecoration;
    expect(decoration.color, scheme.surfaceContainerLow);
  });

  testWidgets('the change renders under the figure with the arrow and the '
      'tone of a figure where more is better', (tester) async {
    await tester.pumpWidget(
      host(const [
        KpiTile(
          icon: Icons.trending_up,
          value: '1',
          label: 'Sube',
          change: KpiChange(
            text: '8.20 %',
            direction: KpiChangeDirection.up,
            trend: KpiTrend.higherIsBetter,
          ),
        ),
        KpiTile(
          icon: Icons.trending_down,
          value: '2',
          label: 'Baja',
          change: KpiChange(
            text: '1.10 pts',
            direction: KpiChangeDirection.down,
            trend: KpiTrend.higherIsBetter,
          ),
        ),
        KpiTile(
          icon: Icons.trending_flat,
          value: '3',
          label: 'Igual',
          change: KpiChange(
            text: '0.00 %',
            direction: KpiChangeDirection.flat,
            trend: KpiTrend.higherIsBetter,
          ),
        ),
      ]),
    );

    expect(colorOf(tester, '8.20 %'), success);
    expect(colorOf(tester, '1.10 pts'), scheme.error);
    expect(tester.widget<Icon>(find.byIcon(Icons.arrow_upward)).color, success);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.arrow_downward)).color,
      scheme.error,
    );
    expect(colorOf(tester, '0.00 %'), scheme.onSurfaceVariant);
    expect(
      tester.getTopLeft(find.text('8.20 %')).dy,
      greaterThan(tester.getTopLeft(find.text('1')).dy),
    );
  });

  testWidgets('a figure where less is better takes the reverse tones, and a '
      'neutral one neither (#531)', (tester) async {
    KpiTile tile(String text, KpiChangeDirection direction, KpiTrend trend) =>
        KpiTile(
          icon: Icons.circle,
          value: 'v',
          label: 'l',
          change: KpiChange(text: text, direction: direction, trend: trend),
        );
    await tester.pumpWidget(
      host([
        tile('a', KpiChangeDirection.down, KpiTrend.lowerIsBetter),
        tile('b', KpiChangeDirection.up, KpiTrend.lowerIsBetter),
        tile('c', KpiChangeDirection.up, KpiTrend.neutral),
        tile('d', KpiChangeDirection.down, KpiTrend.neutral),
      ]),
    );
    expect(colorOf(tester, 'a'), success);
    expect(colorOf(tester, 'b'), scheme.error);
    expect(colorOf(tester, 'c'), scheme.onSurfaceVariant);
    expect(colorOf(tester, 'd'), scheme.onSurfaceVariant);
    expect(find.byIcon(Icons.arrow_downward), findsNWidgets(2));
  });

  group('card sizes (#507)', () {
    Future<List<Size>> sizes(
      WidgetTester tester,
      double width,
      List<KpiTile> tiles,
    ) async {
      tester.view
        ..physicalSize = Size(width, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(host(tiles));
      return [for (final e in find.byType(KpiTileCard).evaluate()) e.size!];
    }

    const plain = KpiTile(icon: Icons.circle, value: '1', label: 'Sola');
    const full = KpiTile(
      icon: Icons.circle,
      value: '2',
      label: 'Con todo',
      change: KpiChange(
        text: '1 %',
        direction: KpiChangeDirection.up,
        trend: KpiTrend.higherIsBetter,
      ),
      sparkline: SizedBox(height: 40),
    );

    testWidgets('a lone tile keeps a tile\'s width on a wide screen and fills '
        'a phone', (tester) async {
      final [_, pair] = await sizes(tester, 1200, const [plain, full]);
      final [wide] = await sizes(tester, 1200, const [plain]);
      expect(wide.width, pair.width);
      final [phone] = await sizes(tester, 390, const [plain]);
      expect(phone.width, 390);
    });

    testWidgets('cards on a line share the tallest one\'s height', (
      tester,
    ) async {
      final [a, b] = await sizes(tester, 1200, const [plain, full]);
      expect(a.height, b.height);
      // Each on its own line: nothing to share.
      final [c, d] = await sizes(tester, 390, const [plain, full]);
      expect(c.height, lessThan(d.height));
    });
  });

  testWidgets('the sparkline renders under the change', (tester) async {
    await tester.pumpWidget(
      host(const [
        KpiTile(
          icon: Icons.show_chart,
          value: '1',
          label: 'Con tendencia',
          change: KpiChange(
            text: '3.00 %',
            direction: KpiChangeDirection.up,
            trend: KpiTrend.higherIsBetter,
          ),
          sparkline: SizedBox(key: Key('spark'), height: 10, width: 10),
        ),
      ]),
    );

    expect(find.byKey(const Key('spark')), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('spark'))).dy,
      greaterThan(tester.getTopLeft(find.text('3.00 %')).dy),
    );
  });

  testWidgets('onTap shows an arrow of its own (#593) and fires on a tap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      host([
        KpiTile(
          icon: Icons.warning_amber,
          value: '12',
          label: 'Vencidos',
          onTap: () => taps++,
        ),
      ]),
    );

    expect(find.byIcon(Icons.arrow_outward), findsOneWidget);
    await tester.tap(find.text('Vencidos'));
    expect(taps, 1);
  });

  testWidgets('alert still takes the error tone, with or without the new '
      'fields', (tester) async {
    await tester.pumpWidget(
      host([
        const KpiTile(
          icon: Icons.warning_amber,
          value: '12',
          label: 'Sola',
          alert: 'Alerta',
        ),
        KpiTile(
          icon: Icons.inventory_2_outlined,
          value: '37',
          label: 'Con todo',
          alert: 'Alerta',
          change: const KpiChange(
            text: '2.00 %',
            direction: KpiChangeDirection.up,
            trend: KpiTrend.higherIsBetter,
          ),
          onTap: () {},
        ),
      ]),
    );

    expect(colorOf(tester, '12'), scheme.error);
    expect(colorOf(tester, '37'), scheme.error);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.warning_amber)).color,
      scheme.error,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.inventory_2_outlined)).color,
      scheme.error,
    );
  });
}
