import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_period.dart';

import '../../../unit/features/commissions/commission_analytics_fixtures.dart';
import '../../../unit/features/commissions/commission_fixtures.dart';
import 'commission_harness.dart';

/// Spec 090 US8 (T037): Comisiones del mes and Mis comisiones on a phone and
/// at the largest text sizes: no overflow, no sideways page scroll, every
/// figure and action reachable by scrolling (constitution §V, §VI).
void main() {
  const phone = Size(360, 800);
  const desktop = Size(1280, 1000);
  const august = CommissionMonth(year: 2026, month: 8);

  late CommissionHarness h;

  setUp(() {
    h = CommissionHarness();
    when(
      () => h.repo.getPeriod(august),
    ).thenAnswer((_) async => aPeriod(lines: const []));
    when(() => h.repo.listPeriods()).thenAnswer((_) async => []);
    when(() => h.repo.listAgents()).thenAnswer((_) async => [anAgent()]);
  });

  void scaleText(WidgetTester tester, double factor) {
    tester.platformDispatcher.textScaleFactorTestValue = factor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  /// Scrolls [k] into view and checks it lies inside the surface's width.
  Future<void> reach(WidgetTester tester, String k, Size surface) async {
    final f = find.byKey(Key(k));
    expect(f, findsWidgets, reason: k);
    await tester.ensureVisible(f.first);
    await tester.pump();
    final rect = tester.getRect(f.first);
    expect(rect.left, greaterThanOrEqualTo(-0.5), reason: '$k clipped left');
    expect(
      rect.right,
      lessThanOrEqualTo(surface.width + 0.5),
      reason: '$k clipped right: $rect',
    );
  }

  /// No page-level horizontal scroll: every horizontal scrollable belongs to
  /// a table, which scrolls its own columns.
  void expectNoSidewaysPage(WidgetTester tester) {
    expect(tester.takeException(), isNull);
    for (final e in find.byType(SingleChildScrollView).evaluate()) {
      if ((e.widget as SingleChildScrollView).scrollDirection !=
          Axis.horizontal) {
        continue;
      }
      var inTable = false;
      e.visitAncestorElements((a) {
        if (a.widget is DataTableView) {
          inTable = true;
          return false;
        }
        return true;
      });
      expect(inTable, isTrue, reason: 'a horizontal page scroll');
    }
  }

  final cases = [(phone, 1.0), (phone, 1.3), (phone, 2.0), (desktop, 2.0)];

  for (final (surface, scale) in cases) {
    final name = '${surface.width.toInt()}x${surface.height.toInt()} at $scale';

    for (final grouping in [
      '',
      '?agrupar=etiqueta',
      '?agrupar=participacion',
    ]) {
      testWidgets('Comisiones del mes$grouping, $name', (tester) async {
        scaleText(tester, scale);
        await h.pump(
          tester,
          location: '/commissions/2026/8$grouping',
          surface: surface,
        );

        expectNoSidewaysPage(tester);
        for (final k in [
          'commission_kpi_commission',
          'commission_kpi_base',
          'commission_kpi_lines',
          'commission_groups_table',
          'commission_series',
          'commission_series_explore',
          'commission_export',
        ]) {
          await reach(tester, k, surface);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Mis comisiones, $name', (tester) async {
      scaleText(tester, scale);
      await h.pump(
        tester,
        who: CommissionHarness.agentUser(),
        location: '/my-commissions/2026/8',
        surface: surface,
      );

      expectNoSidewaysPage(tester);
      for (final k in [
        'commission_kpi_commission',
        'commission_kpi_base',
        'commission_kpi_lines',
        'commission_groups_table',
        'commission_series',
        'commission_export',
      ]) {
        await reach(tester, k, surface);
      }
      expect(find.byKey(const Key('commission_series_explore')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
