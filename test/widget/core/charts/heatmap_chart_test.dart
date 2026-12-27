import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/widgets/charts/heatmap_chart.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

void main() {
  const weekdays = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
  final hours = [for (var h = 0; h < 24; h++) 'h$h'];
  const values = {(0, 0): 1.0, (2, 5): 3.0, (6, 23): 6.0};

  Widget host({double width = 1200, Map<(int, int), double> data = values}) =>
      MaterialApp(
        locale: const Locale('es', 'MX'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: HeatmapChart(
                values: data,
                weekdayLabels: weekdays,
                hourLabels: hours,
                emptyText: 'Sin datos',
                tooltip: (d, h, v) => 'dia $d hora $h: ${v.round()}',
                animate: false,
              ),
            ),
          ),
        ),
      );

  Finder grid() => find.byWidgetPredicate(
    (w) => w is CustomPaint && w.painter is HeatmapPainter,
  );

  /// The centre of `(weekday, hour)` on screen.
  Offset cellCenter(WidgetTester tester, int weekday, int hour) {
    final box = tester.getRect(grid());
    final rect = HeatmapPainter.cellRect(
      (weekday, hour),
      box.size,
      TextDirection.ltr,
    );
    return box.topLeft + rect.center;
  }

  Future<TestGesture> hover(WidgetTester tester, Offset at) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(at);
    await tester.pump();
    return mouse;
  }

  testWidgets('with no value it says so instead of an empty grid (#507)', (
    tester,
  ) async {
    await tester.pumpWidget(host(data: const {}));
    expect(find.text('Sin datos'), findsOneWidget);
    expect(grid(), findsNothing);

    await tester.pumpWidget(host());
    expect(find.text('Sin datos'), findsNothing);
    expect(grid(), findsOneWidget);
  });

  test('cellAt maps a position to its weekday and hour', () {
    const size = Size(240, 70);
    expect(HeatmapPainter.cellAt(const Offset(5, 5), size, TextDirection.ltr), (
      0,
      0,
    ));
    expect(
      HeatmapPainter.cellAt(const Offset(55, 25), size, TextDirection.ltr),
      (2, 5),
    );
    expect(
      HeatmapPainter.cellAt(const Offset(235, 65), size, TextDirection.ltr),
      (6, 23),
    );
    expect(HeatmapPainter.cellAt(const Offset(5, 5), size, TextDirection.rtl), (
      0,
      23,
    ));
    expect(
      HeatmapPainter.cellAt(const Offset(-1, 5), size, TextDirection.ltr),
      isNull,
    );
    expect(
      HeatmapPainter.cellAt(const Offset(5, 71), size, TextDirection.ltr),
      isNull,
    );
  });

  testWidgets('renders the caller\'s labels and one cell per value', (
    tester,
  ) async {
    await tester.pumpWidget(host());
    await tester.pump();

    for (final label in [...weekdays, ...hours]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(grid(), paintsExactlyCountTimes(#drawRRect, values.length));
  });

  testWidgets('hovering a cell shows the callback\'s tooltip, and leaving '
      'hides it', (tester) async {
    await tester.pumpWidget(host());

    final mouse = await hover(tester, cellCenter(tester, 2, 5));
    expect(find.text('dia 2 hora 5: 3'), findsOneWidget);

    await mouse.moveTo(cellCenter(tester, 6, 23));
    await tester.pump();
    expect(find.text('dia 2 hora 5: 3'), findsNothing);
    expect(find.text('dia 6 hora 23: 6'), findsOneWidget);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(find.byKey(const Key('heatmap_tooltip')), findsNothing);
  });

  testWidgets('a long-press shows the tooltip until released', (tester) async {
    await tester.pumpWidget(host());

    final touch = await tester.startGesture(cellCenter(tester, 0, 0));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    expect(find.text('dia 0 hora 0: 1'), findsOneWidget);

    await touch.up();
    await tester.pump();
    expect(find.byKey(const Key('heatmap_tooltip')), findsNothing);
  });

  testWidgets('a missing cell is blank and has no tooltip', (tester) async {
    await tester.pumpWidget(host());

    await hover(tester, cellCenter(tester, 3, 12));
    expect(find.byKey(const Key('heatmap_tooltip')), findsNothing);
  });

  testWidgets('repaints on new values, not on equal ones', (tester) async {
    await tester.pumpWidget(host());
    final painter =
        tester.widget<CustomPaint>(grid()).painter! as HeatmapPainter;

    HeatmapPainter withValues(Map<(int, int), double> v) => HeatmapPainter(
      values: v,
      low: painter.low,
      high: painter.high,
      gap: painter.gap,
      radius: painter.radius,
      textDirection: painter.textDirection,
      progress: painter.progress,
    );

    expect(withValues(Map.of(values)).shouldRepaint(painter), isFalse);
    expect(withValues({...values, (1, 1): 2.0}).shouldRepaint(painter), isTrue);
    expect(withValues({...values, (2, 5): 4.0}).shouldRepaint(painter), isTrue);

    await tester.pumpWidget(host(data: {(1, 1): 2.0}));
    await tester.pump();
    expect(grid(), paintsExactlyCountTimes(#drawRRect, 1));
  });

  testWidgets('in a narrow card the hours scroll and the weekdays stay', (
    tester,
  ) async {
    await tester.pumpWidget(host(width: 360));

    final scroll = find.byType(SingleChildScrollView);
    expect(scroll, findsOneWidget);
    expect(
      find.descendant(of: scroll, matching: find.text('h23')),
      findsOneWidget,
    );
    expect(find.descendant(of: scroll, matching: find.text('L')), findsNothing);

    await tester.pumpWidget(host());
    expect(find.byType(SingleChildScrollView), findsNothing);
  });
}
