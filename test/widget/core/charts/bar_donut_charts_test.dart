import 'dart:ui' show PointerDeviceKind;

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
        // Clear of the window's top edge, which a tooltip stays inside.
        padding: const EdgeInsets.only(top: 100),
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

    final tip = find.byKey(const Key('bar_chart_tooltip'));

    /// The middle of bar [i]'s row, at [dx] from the chart's start.
    Offset row(WidgetTester tester, int i, {double dx = 600}) {
      final chart = tester.getRect(find.byType(BarChart));
      final height = chart.height / barData(tester).barGroups.length;
      return chart.topLeft + Offset(dx, (i + 0.5) * height);
    }

    testWidgets('the tooltip goes away when the page scrolls (#602)', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Column(
            children: [
              AnalyticsBarChart(
                values: const [3, 2, 1],
                label: (i) => 'b$i',
                tooltip: (i) => 'tip $i',
                emptyText: '',
                animate: false,
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(row(tester, 1));
      await tester.pump();
      expect(tip, findsOneWidget);

      tester.state<ScrollableState>(find.byType(Scrollable)).position.jumpTo(5);
      await tester.pump();
      expect(tip, findsNothing);
    });

    for (final (length, name) in [
      ('short', 'Ana'),
      ('long', 'JUAN ANDRES RAMOS GODINEZ DE LA CRUZ Y HERNANDEZ'),
    ]) {
      testWidgets('hovering shows the tooltip level with its bar, inside the '
          'chart: $length name (#529)', (tester) async {
        final values = [for (var i = 0; i < 12; i++) 1200.0 - i * 100];
        await tester.pumpWidget(
          host(
            AnalyticsBarChart(
              values: values,
              label: (i) => 'b$i',
              tooltip: (i) => '$name $i: 1,234,567.00',
              emptyText: '',
              animate: false,
            ),
          ),
        );
        expect(tip, findsNothing);
        final chart = tester.getRect(find.byType(BarChart));
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);

        for (final i in [0, 5, 11]) {
          final at = row(tester, i);
          await mouse.moveTo(at);
          await tester.pump();
          expect(find.text('$name $i: 1,234,567.00'), findsOneWidget);
          final rect = tester.getRect(tip);
          expect(rect.center.dy, moreOrLessEquals(at.dy, epsilon: 1));
          expect(rect.right, lessThanOrEqualTo(chart.right + 0.5));
          expect(rect.left, greaterThanOrEqualTo(chart.left));
        }
        // The shortest bar leaves room, so its tooltip starts after it.
        final label = tester.getRect(find.text('b11')).right;
        final end = label + (chart.right - label) * 100 / 1200;
        expect(tester.getRect(tip).left, greaterThan(end));

        await mouse.moveTo(Offset.zero);
        await tester.pump();
        expect(tip, findsNothing);
      });
    }

    testWidgets('a long press shows the tooltip until it ends (#529)', (
      tester,
    ) async {
      await tester.pumpWidget(host(bars()));
      final press = await tester.startGesture(row(tester, 2));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('barra 2'), findsOneWidget);
      await press.up();
      await tester.pump();
      expect(tip, findsNothing);
    });

    testWidgets('a share is drawn against 100 %, and more than 100 % fits '
        '(#519)', (tester) async {
      AnalyticsBarChart share(List<double> values) => AnalyticsBarChart(
        values: values,
        fullScale: 1,
        label: (i) => 'b$i',
        tooltip: (i) => '',
        emptyText: '',
        animate: false,
      );
      await tester.pumpWidget(host(share(const [0.4898])));
      expect(barData(tester).minY, 0);
      expect(barData(tester).maxY, 1);

      await tester.pumpWidget(host(share(const [1.3, -0.2])));
      expect(barData(tester).minY, -0.2);
      expect(barData(tester).maxY, closeTo(1.3, 1e-9));

      await tester.pumpWidget(host(bars()));
      expect(barData(tester).maxY, 512);
    });

    testWidgets('a tiny value is not drawn longer than it is (#525)', (
      tester,
    ) async {
      await tester.pumpWidget(host(bars(values: const [1000000, 300, 60000])));
      final rods = [for (final g in barData(tester).barGroups) g.barRods.first];
      double corner(int i) => rods[i].borderRadius!.topLeft.x;
      // Two corners never add up to more than the bar's own length.
      expect(corner(1) * 2, lessThan(0.5));
      expect(corner(2), greaterThan(corner(1)));
      expect(corner(0), greaterThanOrEqualTo(corner(2)));
    });

    testWidgets('a comparison adds a thinner bar to each, "Otros" included, '
        'and a legend (#534)', (tester) async {
      await tester.pumpWidget(
        host(
          AnalyticsBarChart(
            values: const [512, 338],
            others: 40,
            comparison: (
              values: const [600, null],
              others: 55,
              currentLabel: 'Actual',
              comparisonLabel: 'Anterior',
            ),
            label: (i) => 'b$i',
            tooltip: (i) => '',
            emptyText: '',
            animate: false,
          ),
        ),
      );
      final groups = barData(tester).barGroups;
      expect(groups.map((g) => g.barRods.last.toY), [600, 0, 55]);
      expect(groups.every((g) => g.barRods.length == 2), isTrue);
      final [current, previous] = groups.first.barRods;
      expect(previous.width, lessThan(current.width));
      expect(previous.color, isNot(current.color));
      expect(barData(tester).maxY, 600);
      expect(find.text('Actual'), findsOneWidget);
      expect(find.text('Anterior'), findsOneWidget);

      await tester.pumpWidget(host(bars()));
      expect(barData(tester).barGroups.first.barRods, hasLength(1));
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
