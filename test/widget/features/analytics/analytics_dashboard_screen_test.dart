import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/charts/analytics_bar_chart.dart';
import 'package:mbe_ui/core/widgets/kpi_tiles.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_dashboard_screen.dart';

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// Tall enough that every section is laid out: the body is a lazy
/// `CustomScrollView`.
const _tall = Size(1280, 4000);

final _routes = [
  GoRoute(
    path: '/analytics',
    builder: (context, state) => Scaffold(
      body: AnalyticsDashboardScreen(query: ListQuery.fromUri(state.uri)),
    ),
  ),
];

/// A [family] answer with exactly [kpis], [series] and [alerts].
FamilyDashboard _dashboard(
  AnalyticsFamily family, {
  List<KpiFigure> kpis = const [],
  List<SeriesFigure> series = const [],
  List<AlertFigure> alerts = const [],
}) {
  final base = familyDashboardFixture(family);
  return FamilyDashboard(
    family: family,
    asOf: base.asOf,
    start: base.start,
    end: base.end,
    comparisonStart: base.comparisonStart,
    comparisonEnd: base.comparisonEnd,
    kpis: kpis,
    series: series,
    alerts: alerts,
  );
}

/// The card of the tile whose figure is keyed [k].
KpiTileCard _card(WidgetTester tester, String k) => tester.widget<KpiTileCard>(
  find.ancestor(of: key(k), matching: find.byType(KpiTileCard)),
);

Finder _inCard(String k, Finder finder) => find.descendant(
  of: find.ancestor(of: key(k), matching: find.byType(KpiTileCard)),
  matching: finder,
);

void main() {
  late AnalyticsHarness h;

  setUp(() => h = AnalyticsHarness());

  Future<void> pump(
    WidgetTester tester, {
    required User who,
    String location = '/analytics',
    bool settle = true,
  }) => h.pumpRouter(
    tester,
    routes: _routes,
    location: location,
    who: who,
    surface: _tall,
    settle: settle,
  );

  testWidgets('every held section renders with its tiles and charts', (
    tester,
  ) async {
    await pump(tester, who: AnalyticsHarness.admin());

    const kpis = {
      AnalyticsFamily.sales: 'net_sales',
      AnalyticsFamily.payments: 'collected_today',
      AnalyticsFamily.inventory: 'stock_value',
      AnalyticsFamily.receivables: 'receivable',
      AnalyticsFamily.fiscal: 'invoiced',
    };
    for (final MapEntry(key: family, value: kpi) in kpis.entries) {
      expect(key('analytics_section_${family.name}'), findsOneWidget);
      expect(key('analytics_kpi_$kpi'), findsOneWidget);
      expect(key('analytics_series_${kpi}_by_day'), findsOneWidget);
    }
    // Sections follow family order.
    final tops = [
      for (final f in kpis.keys)
        tester.getTopLeft(key('analytics_section_${f.name}')).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(key('analytics_alerts'), findsOneWidget);
    expect(h.repository.dashboardCalls, hasLength(6));
  });

  testWidgets('a user with ReceivedPayments (33) only sees Cobranza and no '
      'other heading or placeholder', (tester) async {
    await pump(
      tester,
      who: AnalyticsHarness.user(rights: AnalyticsHarness.paymentsOnly),
    );

    expect(key('analytics_section_payments'), findsOneWidget);
    expect(find.text('Cobranza'), findsOneWidget);
    for (final heading in [
      'Ventas',
      'Inventario',
      'Cuentas por cobrar',
      'Cuentas por pagar',
      'Fiscal',
    ]) {
      expect(find.text(heading), findsNothing);
    }
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(h.repository.dashboardCalls.map((c) => c.family), [
      AnalyticsFamily.payments,
    ]);
  });

  testWidgets('a user with SalesByCustomer (34) only and no cost sees no '
      'margin, cost-coverage or cost-alert tile and no empty slot', (
    tester,
  ) async {
    // What the server sends for sales without cost.
    h.repository.dashboards[AnalyticsFamily.sales] = _dashboard(
      AnalyticsFamily.sales,
      kpis: const [
        KpiFigure(key: 'net_sales', value: '1204330.10'),
        KpiFigure(key: 'orders', value: '1482.0000'),
      ],
      alerts: [alertWithDetail()],
    );
    await pump(tester, who: AnalyticsHarness.user());

    expect(key('analytics_kpi_net_sales'), findsOneWidget);
    expect(key('analytics_kpi_orders'), findsOneWidget);
    expect(key('analytics_kpi_margin_pct'), findsNothing);
    expect(key('analytics_kpi_cost_coverage'), findsNothing);
    expect(key('analytics_alert_lines_below_cost'), findsNothing);
    expect(key('analytics_alert_lines_without_cost'), findsNothing);
    // Exactly the two tiles sent, nothing standing in for the others.
    expect(
      find.descendant(
        of: key('analytics_section_sales'),
        matching: find.byType(KpiTileCard),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('one family still loading while the others are shown', (
    tester,
  ) async {
    final pending = Completer<FamilyDashboard>();
    h.repository.dashboardHandler = (request, family) =>
        family == AnalyticsFamily.payments
        ? pending.future
        : Future.value(familyDashboardFixture(family));
    await pump(tester, who: AnalyticsHarness.admin(), settle: false);
    await tester.pump();
    await tester.pump();

    expect(key('analytics_section_loading_payments'), findsOneWidget);
    expect(find.text('Cobranza'), findsOneWidget);
    expect(key('analytics_kpi_net_sales'), findsOneWidget);
    expect(key('analytics_kpi_stock_value'), findsOneWidget);
    // The alerts already loaded show while Cobranza loads.
    expect(key('analytics_alert_overdue_credit_orders'), findsOneWidget);

    pending.complete(familyDashboardFixture(AnalyticsFamily.payments));
    await tester.pumpAndSettle();
    expect(key('analytics_section_loading_payments'), findsNothing);
    expect(key('analytics_kpi_collected_today'), findsOneWidget);
  });

  testWidgets('one failing family shows only its banner, and retry reloads '
      'only that family', (tester) async {
    var fail = true;
    h.repository.dashboardHandler = (request, family) async {
      if (family == AnalyticsFamily.payments && fail) {
        throw const AppError.network();
      }
      return familyDashboardFixture(family);
    };
    await pump(tester, who: AnalyticsHarness.admin());

    expect(key('analytics_section_retry_payments'), findsOneWidget);
    expect(find.text('No se pudo cargar Cobranza.'), findsOneWidget);
    expect(key('analytics_kpi_collected_today'), findsNothing);
    // Only Cobranza failed.
    expect(
      find.byKey(const Key('analytics_section_retry_sales')),
      findsNothing,
    );
    expect(key('analytics_kpi_net_sales'), findsOneWidget);
    expect(key('analytics_kpi_stock_value'), findsOneWidget);

    final before = List.of(h.repository.dashboardCalls);
    fail = false;
    await tester.tap(key('analytics_section_retry_payments'));
    await tester.pumpAndSettle();

    final after = h.repository.dashboardCalls.skip(before.length).toList();
    expect(after.map((c) => c.family), [AnalyticsFamily.payments]);
    expect(key('analytics_section_retry_payments'), findsNothing);
    expect(key('analytics_kpi_collected_today'), findsOneWidget);
  });

  testWidgets('a held family with an empty answer is removed', (tester) async {
    h.repository.dashboards[AnalyticsFamily.fiscal] = _dashboard(
      AnalyticsFamily.fiscal,
    );
    await pump(tester, who: AnalyticsHarness.admin());

    expect(key('analytics_section_fiscal'), findsNothing);
    expect(find.text('Fiscal'), findsNothing);
    expect(key('analytics_section_sales'), findsOneWidget);
  });

  testWidgets('a payables answer with only payables_overdue shows the alert '
      'under Alertas and no "Cuentas por pagar" heading', (tester) async {
    // The fixture's payables answer is that one alert.
    await pump(tester, who: AnalyticsHarness.admin());

    expect(
      find.descendant(
        of: key('analytics_alerts'),
        matching: key('analytics_alert_payables_overdue'),
      ),
      findsOneWidget,
    );
    expect(find.text('Por pagar vencido'), findsOneWidget);
    expect(key('analytics_section_payables'), findsNothing);
    expect(find.text('Cuentas por pagar'), findsNothing);
  });

  testWidgets('an inventory answer without cost (alerts only) shows its '
      'alerts and no "Inventario" heading', (tester) async {
    h.repository.dashboards[AnalyticsFamily.inventory] = _dashboard(
      AnalyticsFamily.inventory,
      alerts: const [
        AlertFigure(key: 'stock_outs', count: 3),
        AlertFigure(key: 'below_reorder', count: 5),
      ],
    );
    await pump(tester, who: AnalyticsHarness.admin());

    expect(key('analytics_alert_stock_outs'), findsOneWidget);
    expect(key('analytics_alert_below_reorder'), findsOneWidget);
    expect(key('analytics_section_inventory'), findsNothing);
    expect(find.text('Inventario'), findsNothing);
  });

  testWidgets('alerts merge in family order, then the server order', (
    tester,
  ) async {
    h.repository.dashboards[AnalyticsFamily.inventory] = _dashboard(
      AnalyticsFamily.inventory,
      alerts: const [
        AlertFigure(key: 'below_reorder', count: 5),
        AlertFigure(key: 'stock_outs', count: 3),
      ],
    );
    await pump(tester, who: AnalyticsHarness.admin());

    double x(String k) => tester.getTopLeft(key(k)).dx;
    double y(String k) => tester.getTopLeft(key(k)).dy;
    final order = [
      'analytics_alert_overdue_credit_orders', // sales
      'analytics_alert_below_reorder', // inventory, as sent
      'analytics_alert_stock_outs',
      'analytics_alert_payables_overdue', // payables
    ];
    for (var i = 1; i < order.length; i++) {
      final a = order[i - 1], b = order[i];
      expect(
        y(a) < y(b) || (y(a) == y(b) && x(a) < x(b)),
        isTrue,
        reason: '$a before $b',
      );
    }
  });

  testWidgets('no alerts shows "Sin alertas para este periodo."', (
    tester,
  ) async {
    h.repository.dashboards[AnalyticsFamily.sales] = familyDashboardFixture(
      AnalyticsFamily.sales,
      alerts: const [],
    );
    await pump(tester, who: AnalyticsHarness.user());

    expect(key('analytics_no_alerts'), findsOneWidget);
    expect(find.text('Sin alertas para este periodo.'), findsOneWidget);
    expect(key('analytics_section_sales'), findsOneWidget);
  });

  testWidgets('every held family empty shows analytics_no_data', (
    tester,
  ) async {
    h.repository.dashboards[AnalyticsFamily.sales] = _dashboard(
      AnalyticsFamily.sales,
    );
    await pump(tester, who: AnalyticsHarness.user());

    expect(key('analytics_no_data'), findsOneWidget);
    expect(
      find.text('No hay datos de análisis para este periodo.'),
      findsOneWidget,
    );
    expect(key('analytics_alerts'), findsNothing);
    expect(key('analytics_section_sales'), findsNothing);
    // Sales alone holds no inventory, so no stock-history line.
    expect(key('analytics_no_data_stock_history'), findsNothing);
  });

  testWidgets('a period before the stock history says when it starts', (
    tester,
  ) async {
    h.repository.dashboardHandler = (request, family) async =>
        _dashboard(family);
    await pump(
      tester,
      who: AnalyticsHarness.admin(),
      location: '/analytics?period=custom&from=2025-01-01&to=2025-01-31',
    );

    expect(key('analytics_no_data'), findsOneWidget);
    expect(key('analytics_no_data_stock_history'), findsOneWidget);
    expect(
      find.text('El historial de inventario empieza el 2025-02-07.'),
      findsOneWidget,
    );
  });

  testWidgets('a null comparison shows no change line', (tester) async {
    h.repository.dashboards[AnalyticsFamily.sales] = _dashboard(
      AnalyticsFamily.sales,
      kpis: const [
        KpiFigure(
          key: 'net_sales',
          value: '1204330.10',
          comparison: '1100000.00',
          change: '104330.10',
          changePct: '0.0948',
        ),
        // A change without a comparison is never drawn (FR-010).
        KpiFigure(
          key: 'orders',
          value: '1482.0000',
          change: '10',
          changePct: '0.0300',
        ),
      ],
    );
    await pump(tester, who: AnalyticsHarness.user());
    final change = _card(tester, 'analytics_kpi_net_sales').tile.change!;
    expect(change.text, '9.48 %');
    expect(change.direction, KpiChangeDirection.up);
    expect(
      _inCard('analytics_kpi_net_sales', find.text('9.48 %')),
      findsOneWidget,
    );
    expect(
      _inCard('analytics_kpi_orders', find.textContaining('%')),
      findsNothing,
    );
    expect(_card(tester, 'analytics_kpi_orders').tile.change, isNull);
  });

  testWidgets('a ratio KPI shows its percentage and a null value shows a '
      'dash', (tester) async {
    h.repository.dashboards[AnalyticsFamily.sales] = _dashboard(
      AnalyticsFamily.sales,
      kpis: const [
        KpiFigure(key: 'margin_pct', value: '0.2530'),
        KpiFigure(key: 'net_sales'),
      ],
    );
    await pump(tester, who: AnalyticsHarness.user());

    expect(
      tester.widget<Text>(key('analytics_kpi_margin_pct')).data,
      '25.30 %',
    );
    expect(tester.widget<Text>(key('analytics_kpi_net_sales')).data, '—');
  });

  testWidgets('a bar series without a dimension draws its totals, one bar per '
      'measure (#518)', (tester) async {
    h.repository.dashboards[AnalyticsFamily.sales] = _dashboard(
      AnalyticsFamily.sales,
      series: const [
        SeriesFigure(
          key: 'collected_vs_due',
          chart: ChartKind.bar,
          data: SeriesData(
            measures: ['due_in_period', 'due_collected', 'collected_on_credit'],
            grouped: false,
            totals: SeriesRow(
              values: {
                'due_in_period': '55006.40',
                'due_collected': '1.00',
                'collected_on_credit': null,
              },
            ),
          ),
        ),
      ],
    );
    await pump(tester, who: AnalyticsHarness.user());

    final chart = tester.widget<AnalyticsBarChart>(
      find.byType(AnalyticsBarChart),
    );
    expect(chart.values, [55006.40, 1.0]);
    expect(chart.label(0), 'Vence en el periodo');
    expect(chart.tooltip(0), contains('55'));
  });

  testWidgets('chart rows use the app\'s names, and a coverage is drawn '
      'against 100 % (#506, #519)', (tester) async {
    SeriesRow row(api.DimensionKey d, String? value, String label) => SeriesRow(
      keys: [SeriesKey(dimension: d, value: value, label: label)],
      values: const {'invoice_coverage': '0.4898'},
      share: const {'collected': '0.5'},
    );
    h.repository.dashboards[AnalyticsFamily.sales] = _dashboard(
      AnalyticsFamily.sales,
      series: [
        SeriesFigure(
          key: 'payment_mix',
          chart: ChartKind.donut,
          data: SeriesData(
            measures: const ['collected'],
            rows: [
              row(api.DimensionKey.paymentMethod, '4', 'CREDIT_CARD'),
              row(api.DimensionKey.paymentMethod, '77', 'NEW_METHOD'),
            ],
          ),
        ),
        SeriesFigure(
          key: 'invoice_coverage',
          chart: ChartKind.bar,
          data: SeriesData(
            measures: const ['invoice_coverage'],
            rows: [row(api.DimensionKey.brand, null, '(none)')],
          ),
        ),
      ],
    );
    await pump(tester, who: AnalyticsHarness.user());

    expect(find.textContaining('CREDIT_CARD'), findsNothing);
    expect(find.textContaining('Tarjeta de crédito'), findsOneWidget);
    expect(find.textContaining('NEW_METHOD'), findsOneWidget);
    final chart = tester.widget<AnalyticsBarChart>(
      find.byType(AnalyticsBarChart),
    );
    expect(chart.label(0), 'Sin valor');
    expect(chart.fullScale, 1);
  });

  testWidgets('a ranking with no rows stays empty, though its total is zero', (
    tester,
  ) async {
    h.repository.dashboards[AnalyticsFamily.sales] = _dashboard(
      AnalyticsFamily.sales,
      series: const [
        SeriesFigure(
          key: 'top_debtors',
          chart: ChartKind.bar,
          data: SeriesData(
            measures: ['receivable'],
            totals: SeriesRow(values: {'receivable': '0.00'}),
          ),
        ),
      ],
    );
    await pump(tester, who: AnalyticsHarness.user());

    final chart = tester.widget<AnalyticsBarChart>(
      find.byType(AnalyticsBarChart),
    );
    expect(chart.values, isEmpty);
  });

  testWidgets('an unknown KPI key shows the key', (tester) async {
    h.repository.dashboards[AnalyticsFamily.sales] = _dashboard(
      AnalyticsFamily.sales,
      kpis: const [KpiFigure(key: 'brand_new_kpi', value: '12.0000')],
    );
    await pump(tester, who: AnalyticsHarness.user());

    expect(key('analytics_kpi_brand_new_kpi'), findsOneWidget);
    expect(
      _inCard('analytics_kpi_brand_new_kpi', find.text('brand_new_kpi')),
      findsOneWidget,
    );
  });

  testWidgets('an unknown chart kind shows a table', (tester) async {
    h.repository.dashboards[AnalyticsFamily.sales] = _dashboard(
      AnalyticsFamily.sales,
      series: const [
        SeriesFigure(
          key: 'sales_by_moon_phase',
          chart: ChartKind.unknown,
          data: SeriesData(
            measures: ['net_sales'],
            rows: [
              SeriesRow(
                keys: [
                  SeriesKey(
                    dimension: api.DimensionKey.label,
                    value: '1',
                    label: 'Llena',
                  ),
                ],
                values: {'net_sales': '500.00'},
              ),
            ],
          ),
        ),
      ],
    );
    await pump(tester, who: AnalyticsHarness.user());

    expect(key('analytics_series_sales_by_moon_phase'), findsOneWidget);
    expect(key('analytics_series_table_sales_by_moon_phase'), findsOneWidget);
    expect(find.text('Llena'), findsOneWidget);
    expect(find.text(r'$500.00'), findsOneWidget);
  });

  testWidgets('a scoped user without a facility sees the no-facility '
      'message and the repository gets no call', (tester) async {
    await pump(tester, who: AnalyticsHarness.user(facilityId: null));

    expect(key('analytics_no_facility'), findsOneWidget);
    expect(h.repository.dashboardCalls, isEmpty);
    expect(key('analytics_alerts'), findsNothing);
  });

  testWidgets('the "payables overdue" alert has no onTap', (tester) async {
    await pump(tester, who: AnalyticsHarness.admin());

    expect(key('analytics_alert_payables_overdue'), findsOneWidget);
    expect(
      _card(tester, 'analytics_alert_payables_overdue').tile.onTap,
      isNull,
    );
    expect(
      _inCard('analytics_alert_payables_overdue', find.byType(InkWell)),
      findsNothing,
    );
    expect(
      _inCard(
        'analytics_alert_payables_overdue',
        find.byIcon(Icons.chevron_right),
      ),
      findsNothing,
    );
  });

  testWidgets('an alert shows its count and amount, and a refund alert its '
      'branch', (tester) async {
    h.repository.dashboards[AnalyticsFamily.payments] = _dashboard(
      AnalyticsFamily.payments,
      alerts: const [
        AlertFigure(
          key: 'refund_rate',
          facilityId: 3,
          count: 9,
          amount: '3120.00',
        ),
        AlertFigure(key: 'refund_rate', facilityId: 4, count: 1),
      ],
    );
    await pump(tester, who: AnalyticsHarness.admin());

    expect(
      tester.widget<Text>(key('analytics_alert_refund_rate_3')).data,
      r'9 · $3,120.00',
    );
    expect(tester.widget<Text>(key('analytics_alert_refund_rate_4')).data, '1');
    expect(find.text('Devoluciones en Sucursal 3'), findsOneWidget);
    expect(find.text('Devoluciones en Sucursal 4'), findsOneWidget);
  });

  // 086 (FR-023) makes a KPI with a drill open Explorar
  // (kpi_explore_link_test.dart); the fixture's KPIs carry none.
  testWidgets('a KPI tile without a drill is not tappable', (tester) async {
    await pump(tester, who: AnalyticsHarness.user());

    expect(_card(tester, 'analytics_kpi_net_sales').tile.onTap, isNull);
  });

  testWidgets('reload asks every held family again', (tester) async {
    await pump(tester, who: AnalyticsHarness.admin());
    expect(h.repository.dashboardCalls, hasLength(6));

    await tester.tap(key('analytics_reload'));
    await tester.pumpAndSettle();

    expect(h.repository.dashboardCalls, hasLength(12));
    expect(
      h.repository.dashboardCalls.skip(6).map((c) => c.family).toSet(),
      AnalyticsFamily.values.toSet(),
    );
  });

  testWidgets('at phone width every section lays out without overflow, '
      'its charts one per row', (tester) async {
    await h.pumpRouter(
      tester,
      routes: _routes,
      location: '/analytics',
      who: AnalyticsHarness.admin(),
      surface: const Size(390, 4000),
    );

    expect(tester.takeException(), isNull);
    expect(key('analytics_section_sales'), findsOneWidget);
    expect(
      tester.getSize(key('analytics_series_net_sales_by_day')).width,
      tester.getSize(key('analytics_section_sales')).width,
    );
  });

  testWidgets('Guardar vista opens the dialog', (tester) async {
    await pump(tester, who: AnalyticsHarness.admin());
    expect(key('dashboard_save_view'), findsOneWidget);
    await tester.tap(key('dashboard_save_view'));
    await tester.pumpAndSettle();
    expect(key('save_view_dialog'), findsOneWidget);
  });
}
