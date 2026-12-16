import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

void main() {
  final theme = ThemeData();
  final scheme = theme.colorScheme;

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
    expect(find.byIcon(Icons.chevron_right), findsNothing);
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
      'tone of its direction', (tester) async {
    await tester.pumpWidget(
      host(const [
        KpiTile(
          icon: Icons.trending_up,
          value: '1',
          label: 'Sube',
          change: KpiChange(text: '8.20 %', direction: KpiChangeDirection.up),
        ),
        KpiTile(
          icon: Icons.trending_down,
          value: '2',
          label: 'Baja',
          change: KpiChange(
            text: '1.10 pts',
            direction: KpiChangeDirection.down,
          ),
        ),
        KpiTile(
          icon: Icons.trending_flat,
          value: '3',
          label: 'Igual',
          change: KpiChange(text: '0.00 %', direction: KpiChangeDirection.flat),
        ),
      ]),
    );

    expect(colorOf(tester, '8.20 %'), scheme.tertiary);
    expect(colorOf(tester, '1.10 pts'), scheme.error);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.arrow_upward)).color,
      scheme.tertiary,
    );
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

  testWidgets('the sparkline renders under the change', (tester) async {
    await tester.pumpWidget(
      host(const [
        KpiTile(
          icon: Icons.show_chart,
          value: '1',
          label: 'Con tendencia',
          change: KpiChange(text: '3.00 %', direction: KpiChangeDirection.up),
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

  testWidgets('onTap shows a chevron and fires on a tap', (tester) async {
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

    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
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
