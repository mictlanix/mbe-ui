import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/errors/api_problem.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/features/analytics/data/analytics_mapper.dart'
    show orderRangeRows;
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_result_view.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// Spec 088 US4 (T026–T028): the receivables balance at a past month-end
/// in Explorar: the end date sent as chosen, the server's date in the scope
/// line, the history message, the 2025 note, and the ranges in order with
/// the app's names.

const _tall = Size(1600, 4000);

/// The balance by aging range, ending at [end], without a comparison.
ExploreDefinition _balance(DateTime end, {api.MeasureKey? measure}) =>
    ExploreDefinition(
      measures: [measure ?? api.MeasureKey.receivable],
      dimensions: const [api.DimensionKey.agingBucket],
      comparison: ExploreComparison.none,
      period: CustomPeriod(DateTime(end.year, end.month), end),
    );

RowKey _range(String v) =>
    RowKey(dimension: api.DimensionKey.agingBucket, value: v, label: v);

/// The server's answer at [end] (its `definition` dates), with the ranges
/// in the order the live server sends them; a missing 61-90 range.
ExploreResult _answer(DateTime end, {List<String>? ranges}) => ExploreResult(
  asOf: DateTime(2026, 12, 16, 10, 42),
  start: end,
  end: end,
  rows: [
    for (final v in ranges ?? const ['1-30', '31-60', '90+', 'current'])
      ExploreRow(keys: [_range(v)], values: const {'receivable': '100.00'}),
  ],
  totals: const ExploreRow(values: {'receivable': '400.00'}),
);

void main() {
  late AnalyticsHarness harness;
  setUp(() => harness = AnalyticsHarness());

  Future<void> pump(WidgetTester tester, ExploreDefinition definition) =>
      harness.pumpChild(
        tester,
        ExploreResultView(
          definition: definition,
          catalog: catalogFixture(),
          onViewChanged: (_) {},
        ),
        who: AnalyticsHarness.admin(),
        surface: _tall,
      );

  String scope(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('explore_scope'))).data!;

  group('past month-end (T026)', () {
    testWidgets('a past end date that is not a month-end is sent as chosen', (
      tester,
    ) async {
      harness.repository.queryResult = _answer(DateTime(2026, 10, 31));
      await pump(tester, _balance(DateTime(2026, 11, 15)));

      final request = harness.repository.queryCalls.single;
      expect(request.end.toDateTime(), DateTime(2026, 11, 15));
      expect(request.measures.toList(), [api.MeasureKey.receivable]);
    });

    testWidgets('the scope line shows the date the server used, not the one '
        'asked for', (tester) async {
      harness.repository.queryResult = _answer(DateTime(2026, 10, 31));
      await pump(tester, _balance(DateTime(2026, 11, 15)));

      expect(scope(tester), startsWith('2026-10-31 · '));
      expect(scope(tester), isNot(contains('2026-11-15')));
    });

    testWidgets('a date before the receivables history shows the history '
        'message with the earliest month-end, never the server text', (
      tester,
    ) async {
      harness.repository.queryHandler = (_) async => throw AppError.validation(
        [],
        'SERVER TEXT',
        const ApiProblem(
          codeName: 'analytics.before_history',
          code: api.ErrorCode.analyticsPeriodBeforeHistory,
          params: {
            'history': 'receivables',
            'requested': '2024-12-31',
            'earliest': '2025-01-31',
          },
          detail: 'SERVER TEXT',
        ),
      );
      await pump(tester, _balance(DateTime(2024, 12, 31)));

      expect(find.byType(ErrorBanner), findsOne);
      expect(
        find.text(
          'No hay historial de cuentas por cobrar antes del 2025-01-31.',
        ),
        findsOne,
      );
      expect(find.textContaining('SERVER TEXT'), findsNothing);
    });
  });

  group('the 2025 note (T027)', () {
    const note = Key('explore_receivables_2025_note');

    testWidgets('shown for a receivables balance ending 2025-06-30', (
      tester,
    ) async {
      harness.repository.queryResult = _answer(DateTime(2025, 6, 30));
      await pump(tester, _balance(DateTime(2025, 6, 30)));

      expect(find.byKey(note), findsOne);
      expect(
        find.text('Los cierres de 2025 pueden subestimar el saldo'),
        findsOne,
      );
    });

    testWidgets('absent for 2026-01-31', (tester) async {
      harness.repository.queryResult = _answer(DateTime(2026, 1, 31));
      await pump(tester, _balance(DateTime(2026, 1, 31)));

      expect(find.byKey(note), findsNothing);
    });

    testWidgets('absent for a measure that is not a receivables balance', (
      tester,
    ) async {
      harness.repository.queryResult = ExploreResult(
        asOf: DateTime(2026, 12, 16, 10, 42),
        start: DateTime(2025, 6, 1),
        end: DateTime(2025, 6, 30),
        totals: const ExploreRow(values: {'net_sales': '10.00'}),
      );
      await pump(
        tester,
        _balance(
          DateTime(2025, 6, 30),
          measure: api.MeasureKey.netSales,
        ).copyWith(dimensions: const []),
      );

      expect(find.byKey(note), findsNothing);
    });

    testWidgets('the server\'s end decides: asked for 2026-01-15, read at '
        '2025-12-31', (tester) async {
      harness.repository.queryResult = _answer(DateTime(2025, 12, 31));
      await pump(tester, _balance(DateTime(2026, 1, 15)));

      expect(find.byKey(note), findsOne);
    });
  });

  testWidgets('the ranges show in order with the app\'s names (T028)', (
    tester,
  ) async {
    // The real mapper orders them; the fake answers already mapped, so map
    // the live order through it here.
    harness.repository.queryHandler = (_) async {
      final a = _answer(DateTime(2026, 10, 31));
      return ExploreResult(
        asOf: a.asOf,
        start: a.start,
        end: a.end,
        rows: orderRangeRows(a.rows),
        totals: a.totals,
      );
    };
    await pump(tester, _balance(DateTime(2026, 10, 31)));

    final labels = [
      'Al corriente',
      '1–30 días',
      '31–60 días',
      'Más de 90 días',
    ];
    final ys = [
      for (final l in labels) tester.getTopLeft(find.text(l).last).dy,
    ];
    expect(ys, orderedEquals([...ys]..sort()));
    expect(find.text('61–90 días'), findsNothing);
    expect(find.text('current'), findsNothing);
    expect(find.text('90+'), findsNothing);
  });
}
