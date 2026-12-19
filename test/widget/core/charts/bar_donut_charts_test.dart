import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/charts/analytics_bar_chart.dart';
import 'package:mbe_ui/core/widgets/charts/analytics_donut_chart.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

void main() {
  final theme = ThemeData();

  Widget host(Widget child) => MaterialApp(
    theme: theme,
    locale: const Locale('es', 'MX'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: Center(child: SizedBox(width: 800, child: child)),
      ),
    ),
  );

  const names = ['Saltillo', 'Monterrey', 'Torreon'];

  AnalyticsBarChart bars({
    List<double> values = const [512, 338, 120],
    double? others,
    Set<int> faded = const {},
  }) => AnalyticsBarChart(
    values: values,
    others: others,
    faded: faded,
    label: (i) => i < names.length ? names[i] : 'Otros',
    tooltip: (i) => 'barra $i',
    emptyText: 'Sin datos',
    animate: false,
  );

  BarChartData barData(WidgetTester tester) =>
      tester.widget<BarChart>(find.byType(BarChart)).data;

  group('AnalyticsBarChart', () {
    testWidgets('one bar per row, plus "Otros" when given', (tester) async {
      await tester.pumpWidget(host(bars()));
      expect(barData(tester).barGroups, hasLength(3));
      expect(find.text('Otros'), findsNothing);

      await tester.pumpWidget(host(bars(others: 40)));
      final groups = barData(tester).barGroups;
      expect(groups, hasLength(4));
      expect(groups.last.barRods.single.toY, 40);
      expect(
        groups.last.barRods.single.color,
        isNot(groups.first.barRods.single.color),
      );
      expect(find.text('Otros'), findsOneWidget);
    });

    testWidgets('a faded bar takes the neutral tone; the default fades none', (
      tester,
    ) async {
      await tester.pumpWidget(host(bars(faded: const {1})));
      var rods = [for (final g in barData(tester).barGroups) g.barRods.single];
      expect(rods[1].color, isNot(rods[0].color));
      expect(rods[2].color, rods[0].color);

      // The same tone "Otros" has.
      await tester.pumpWidget(host(bars(others: 40)));
      final othersColor = barData(tester).barGroups.last.barRods.single.color;
      await tester.pumpWidget(host(bars(faded: const {0})));
      rods = [for (final g in barData(tester).barGroups) g.barRods.single];
      expect(rods[0].color, othersColor);

      await tester.pumpWidget(host(bars()));
      rods = [for (final g in barData(tester).barGroups) g.barRods.single];
      expect(rods.map((r) => r.color).toSet(), hasLength(1));
    });

    testWidgets('keeps the ranked order, first at the top', (tester) async {
      await tester.pumpWidget(host(bars(others: 40)));

      expect(barData(tester).barGroups.map((g) => g.barRods.single.toY), [
        512,
        338,
        120,
        40,
      ]);
      final tops = [
        for (final label in [...names, 'Otros'])
          tester.getCenter(find.text(label)).dy,
      ];
      for (var i = 1; i < tops.length; i++) {
        expect(tops[i], greaterThan(tops[i - 1]));
      }
      // Horizontal: the labels sit in one column at the start.
      expect(
        tester.getCenter(find.text('Otros')).dx,
        moreOrLessEquals(
          tester.getCenter(find.text('Saltillo')).dx,
          epsilon: 1,
        ),
      );
    });

    testWidgets('the tooltip text comes from the callback', (tester) async {
      await tester.pumpWidget(host(bars()));

      final data = barData(tester);
      final group = data.barGroups[1];
      final item = data.barTouchData.touchTooltipData.getTooltipItem(
        group,
        1,
        group.barRods.single,
        0,
      );
      expect(item?.text, 'barra 1');
    });

    testWidgets('an empty series shows the empty text', (tester) async {
      await tester.pumpWidget(host(bars(values: const [])));

      expect(find.byType(BarChart), findsNothing);
      expect(find.text('Sin datos'), findsOneWidget);
    });
  });

  group('AnalyticsDonutChart', () {
    AnalyticsDonutChart donut(List<double> shares) => AnalyticsDonutChart(
      shares: shares,
      label: (i) => 'parte $i',
      emptyText: 'Sin datos',
      animate: false,
    );

    testWidgets('one slice per share, with a legend and no slice text', (
      tester,
    ) async {
      await tester.pumpWidget(host(donut(const [0.5, 0.3, 0.2])));

      final data = tester.widget<PieChart>(find.byType(PieChart)).data;
      expect(data.sections, hasLength(3));
      expect(data.sections.map((s) => s.value), [0.5, 0.3, 0.2]);
      expect(data.sections.every((s) => !s.showTitle), isTrue);
      expect(data.centerSpaceRadius, greaterThan(0));
      for (var i = 0; i < 3; i++) {
        expect(find.text('parte $i'), findsOneWidget);
      }
    });

    testWidgets('an empty series shows the empty text', (tester) async {
      await tester.pumpWidget(host(donut(const [])));
      expect(find.byType(PieChart), findsNothing);
      expect(find.text('Sin datos'), findsOneWidget);

      await tester.pumpWidget(host(donut(const [0, 0])));
      expect(find.byType(PieChart), findsNothing);
      expect(find.text('Sin datos'), findsOneWidget);
    });
  });
}
