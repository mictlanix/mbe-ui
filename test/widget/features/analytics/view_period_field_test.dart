import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/analytics/domain/entities/saved_view.dart';
import 'package:mbe_ui/features/analytics/presentation/views/view_period_field.dart';

import 'analytics_harness.dart';

/// Spec 092 T013: the period field of the save dialog.
void main() {
  late AnalyticsHarness harness;
  late ViewPeriod current;

  setUp(() {
    harness = AnalyticsHarness();
  });

  Future<void> pump(WidgetTester tester, ViewPeriod initial) async {
    current = initial;
    await harness.pumpChild(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.all(16),
          child: ViewPeriodField(
            value: current,
            onChanged: (p) => setState(() => current = p),
          ),
        ),
      ),
    );
  }

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(key('save_view_period'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('offers the twelve keys', (tester) async {
    await pump(tester, const ViewPeriod(key: ViewPeriodKey.lastMonth));
    await tester.tap(key('save_view_period'));
    await tester.pumpAndSettle();
    for (final name in [
      'Hoy',
      'Ayer',
      'Esta semana',
      'Este mes',
      'Este trimestre',
      'Este año',
      'Semana pasada',
      'Mes pasado',
      'Trimestre pasado',
      'Año pasado',
      'Últimos N días',
      'Fechas fijas',
    ]) {
      expect(find.text(name), findsWidgets, reason: name);
    }
  });

  testWidgets('a relative key shows no extra field and is valid', (
    tester,
  ) async {
    await pump(tester, const ViewPeriod(key: ViewPeriodKey.today));
    await choose(tester, 'Semana pasada');
    expect(current.key, ViewPeriodKey.lastWeek);
    expect(current.validate(), isNull);
    expect(key('save_view_days'), findsNothing);
    expect(key('save_view_range'), findsNothing);
  });

  testWidgets('Últimos N días needs 1 to 3,650', (tester) async {
    await pump(tester, const ViewPeriod(key: ViewPeriodKey.today));
    await choose(tester, 'Últimos N días');
    expect(current.key, ViewPeriodKey.lastNDays);
    expect(find.textContaining('1 a 3,650'), findsOneWidget);
    expect(current.validate(), ViewPeriodProblem.daysOutOfRange);

    await tester.enterText(key('save_view_days'), '0');
    await tester.pump();
    expect(current.validate(), ViewPeriodProblem.daysOutOfRange);
    await tester.enterText(key('save_view_days'), '3651');
    await tester.pump();
    expect(current.validate(), ViewPeriodProblem.daysOutOfRange);

    await tester.enterText(key('save_view_days'), '7');
    await tester.pump();
    expect(current.days, 7);
    expect(current.validate(), isNull);
    expect(find.textContaining('1 a 3,650'), findsNothing);
  });

  testWidgets('Fechas fijas asks for the dates, then picks a range', (
    tester,
  ) async {
    await pump(tester, const ViewPeriod(key: ViewPeriodKey.today));
    await choose(tester, 'Fechas fijas');
    expect(current.validate(), ViewPeriodProblem.rangeMissing);
    expect(find.text('Elige las fechas.'), findsOneWidget);

    await tester.tap(key('save_view_range'));
    await tester.pumpAndSettle();
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
  });

  testWidgets('a reversed range is refused before it can be sent', (
    tester,
  ) async {
    await pump(
      tester,
      ViewPeriod(
        key: ViewPeriodKey.fixed,
        start: DateTime(2026, 11, 5),
        end: DateTime(2026, 11, 1),
      ),
    );
    expect(current.validate(), ViewPeriodProblem.endBeforeStart);
    expect(
      find.text('La fecha final es anterior a la inicial.'),
      findsOneWidget,
    );
  });

  testWidgets('a valid fixed range shows its two dates', (tester) async {
    await pump(
      tester,
      ViewPeriod(
        key: ViewPeriodKey.fixed,
        start: DateTime(2026, 11, 1),
        end: DateTime(2026, 11, 5),
      ),
    );
    expect(current.validate(), isNull);
    expect(find.textContaining('2026-11-01'), findsOneWidget);
  });
}
