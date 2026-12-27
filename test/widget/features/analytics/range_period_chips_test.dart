import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_ui/features/analytics/domain/range_period.dart';
import 'package:mbe_ui/features/analytics/presentation/range_period_chips.dart';
import 'analytics_harness.dart';

void main() {
  final presets = <RangePreset>[
    (
      key: RangePeriod.lastMonth,
      label: 'Mes pasado',
      start: DateTime(2026, 11),
      end: DateTime(2026, 11, 30),
    ),
    (
      key: RangePeriod.year,
      label: 'Este año',
      start: DateTime(2026),
      end: DateTime(2026, 12, 19),
    ),
  ];

  late AnalyticsHarness h;
  setUp(() => h = AnalyticsHarness());

  Future<List<(DateTime, DateTime)>> pump(
    WidgetTester tester, {
    required DateTime start,
    required DateTime end,
  }) async {
    final changes = <(DateTime, DateTime)>[];
    await h.pumpChild(
      tester,
      RangePeriodChips(
        keyPrefix: 'fiscal_period',
        presets: presets,
        start: start,
        end: end,
        onChanged: (s, e, _) => changes.add((s, e)),
      ),
    );
    return changes;
  }

  bool selected(WidgetTester tester, String k) =>
      tester.widget<ChoiceChip>(key(k)).selected;

  testWidgets('the chip matching the range is selected, under its prefix', (
    tester,
  ) async {
    await pump(tester, start: DateTime(2026, 11), end: DateTime(2026, 11, 30));
    expect(selected(tester, 'fiscal_period_lastMonth'), isTrue);
    expect(selected(tester, 'fiscal_period_year'), isFalse);
    expect(selected(tester, 'fiscal_period_custom'), isFalse);
  });

  testWidgets('a narrow row opens on the selected chip (#522)', (tester) async {
    await h.pumpChild(
      tester,
      Center(
        child: SizedBox(
          width: 260,
          child: RangePeriodChips(
            keyPrefix: 'fiscal_period',
            presets: presets,
            start: DateTime(2026, 3),
            end: DateTime(2026, 4, 2),
            onChanged: (_, _, _) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final row = tester.getRect(find.byType(RangePeriodChips));
    final chip = tester.getRect(key('fiscal_period_custom'));
    expect(chip.right, lessThanOrEqualTo(row.right + 0.01));
    expect(key('fiscal_period_custom').hitTestable(), findsOneWidget);
  });

  testWidgets('another range selects Personalizado', (tester) async {
    await pump(tester, start: DateTime(2026, 3), end: DateTime(2026, 4, 2));
    expect(selected(tester, 'fiscal_period_custom'), isTrue);
  });

  testWidgets('tapping a preset reports its range', (tester) async {
    final changes = await pump(
      tester,
      start: DateTime(2026, 11),
      end: DateTime(2026, 11, 30),
    );
    await tester.tap(key('fiscal_period_year'));
    expect(changes, [(DateTime(2026), DateTime(2026, 12, 19))]);
  });

  testWidgets('a chosen preset whose dates no longer match is ignored (#564)', (
    tester,
  ) async {
    await h.pumpChild(
      tester,
      RangePeriodChips(
        keyPrefix: 'fiscal_period',
        presets: presets,
        start: DateTime(2026, 11),
        end: DateTime(2026, 11, 30),
        chosen: RangePeriod.year,
        onChanged: (_, _, _) {},
      ),
    );
    expect(selected(tester, 'fiscal_period_lastMonth'), isTrue);
    expect(selected(tester, 'fiscal_period_year'), isFalse);
  });
}
