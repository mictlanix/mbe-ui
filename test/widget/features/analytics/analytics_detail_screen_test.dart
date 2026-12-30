import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/core/widgets/data_table_view.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_period_chips.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/analytics_detail_screen.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/label_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/label_item.dart';
import 'package:mbe_ui/features/commissions/domain/entities/commission_settings.dart';
import 'package:mbe_ui/features/commissions/presentation/shared/commission_lookups.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_link_providers.dart'
    show orderLinkTargetProvider;

import '../../../unit/features/analytics/analytics_fixtures.dart';
import 'analytics_harness.dart';

/// Rows of one page, ids from [first], and the sums of the whole list.
/// [total] defaults to [count]: a page short of it would draw the paged
/// table's placeholder rows.
DetailPage _page({
  api.DetailKind kind = api.DetailKind.orders,
  int first = 10,
  int count = 2,
  int? total,
  int pageIndex = 0,
  Map<String, String> sums = const {'amount': '5900.50'},
}) => DetailPage(
  asOf: DateTime(2026, 12, 15, 10),
  page: CatalogPage(
    items: [
      for (var id = first; id < first + count; id++)
        api.AnalyticsDetailItem(
          (b) => b
            ..kind = kind
            ..id = id
            ..folio = 'A-$id'
            ..productCode = 'P-$id'
            ..productName = 'Producto $id'
            ..amount = '100.00',
        ),
    ],
    total: total ?? count,
    pageIndex: pageIndex,
    pageSize: kDetailPageSize,
  ),
  sums: sums,
);

String _url(DetailQuery q) => q.toUri(analyticsDetailPath).toString();

final _overdue = DetailQuery(
  alertKey: 'overdue_credit_orders',
  kind: api.DetailKind.orders,
  flag: api.DetailFlag.overdue,
  start: DateTime(2026, 12, 1),
  end: DateTime(2026, 12, 16),
);

void main() {
  late AnalyticsHarness harness;
  setUp(() {
    harness = AnalyticsHarness();
    harness.repository.detailResult = _page();
  });

  Future<GoRouter> pump(
    WidgetTester tester,
    String location, {
    User? who,
    bool settle = true,
    Size surface = AnalyticsHarness.desktop,
    List<Override> overrides = const [],
  }) => harness.pumpRouter(
    tester,
    location: location,
    who: who ?? AnalyticsHarness.admin(),
    settle: settle,
    surface: surface,
    extraOverrides: [
      orderLinkTargetProvider.overrideWith(
        (ref, id) async => '/sales/orders/$id',
      ),
      ...overrides,
    ],
    routes: [
      GoRoute(
        path: analyticsPath,
        builder: (_, _) => const Scaffold(body: Text('tablero')),
      ),
      GoRoute(
        path: analyticsDetailPath,
        builder: (_, state) =>
            AnalyticsDetailScreen(query: DetailQuery.fromUri(state.uri)),
      ),
      GoRoute(
        path: '/sales/orders/:id',
        builder: (_, state) =>
            Scaffold(body: Text('pedido ${state.pathParameters['id']}')),
      ),
    ],
  );

  String text(WidgetTester tester, String k) =>
      tester.widget<Text>(key(k)).data!;

  group('overdue credit orders are balances (#509)', () {
    const sums = {
      'amount': '5900.50',
      'quantity': '0.0000',
      'discount': '0.00',
      'cost': '0.00',
      'margin': '0.00',
    };
    const extra = ['quantity', 'discount', 'cost', 'margin'];

    testWidgets('only the count and Saldo, and no VAT, here or in the export', (
      tester,
    ) async {
      harness.repository.detailResult = _page(sums: sums);
      await pump(tester, _url(_overdue));

      expect(text(tester, 'analytics_detail_sum_total'), '2');
      expect(text(tester, 'analytics_detail_sum_amount'), r'$5,900.50');
      for (final k in extra) {
        expect(key('analytics_detail_sum_$k'), findsNothing, reason: k);
      }
      expect(text(tester, 'analytics_detail_scope'), isNot(contains('IVA')));

      await tester.tap(key('analytics_export'));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 pedidos · Al '), findsOneWidget);
      expect(find.textContaining('IVA'), findsNothing);
    });

    testWidgets('an order list without the flag keeps every sum and the VAT', (
      tester,
    ) async {
      harness.repository.detailResult = _page(sums: sums);
      await pump(tester, _url(_overdue.copyWith(alertKey: null, flag: null)));
      await tester.pumpAndSettle();

      expect(text(tester, 'analytics_detail_scope'), contains('Sin IVA'));
      expect(find.text('Cantidad'), findsWidgets);
    });
  });

  group('cost coverage (#543)', () {
    final orders = _overdue.copyWith(alertKey: null, flag: null);
    const note = 'analytics_detail_cost_coverage';
    const cost = {'amount': '100.00', 'cost': '20.00', 'margin': '3.88'};

    testWidgets('says how much the cost and margin cover', (tester) async {
      harness.repository.detailResult = _page(
        sums: {...cost, 'amount_with_cost': '23.88', 'cost_coverage': '0.2388'},
      );
      await pump(tester, _url(orders));

      expect(key(note), findsOneWidget);
      expect(
        find.textContaining('Costo y margen cubren 23.88 % del importe'),
        findsOneWidget,
      );
    });

    for (final (name, sums) in <(String, Map<String, String>)>[
      (
        'full coverage',
        {...cost, 'amount_with_cost': '100.00', 'cost_coverage': '1.0000'},
      ),
      ('no cost right', const {'amount': '100.00'}),
    ]) {
      testWidgets('nothing extra with $name', (tester) async {
        harness.repository.detailResult = _page(sums: sums);
        await pump(tester, _url(orders));
        expect(key('analytics_detail_sums'), findsOneWidget);
        expect(key(note), findsNothing);
      });
    }
  });

  testWidgets('the count is named after what the list holds (#508)', (
    tester,
  ) async {
    harness.repository.detailResult = _page(
      kind: api.DetailKind.stock,
      sums: const {'quantity': '404869.2403'},
    );
    await pump(
      tester,
      _url(
        _overdue.copyWith(
          alertKey: null,
          flag: null,
          kind: api.DetailKind.stock,
        ),
      ),
    );

    expect(find.text('Productos'), findsOneWidget);
    expect(find.text('Documentos'), findsNothing);
    expect(text(tester, 'analytics_detail_sum_quantity'), '404,869.2403');
    // The app bar's two buttons don't touch.
    expect(
      tester.getTopLeft(key('analytics_export')).dx,
      greaterThan(tester.getTopRight(key('detail_save_view')).dx),
    );
  });

  group('states', () {
    testWidgets('loading', (tester) async {
      final pending = Completer<DetailPage>();
      harness.repository.detailHandler = (_) => pending.future;
      await pump(tester, _url(_overdue), settle: false);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOne);
      expect(key('analytics_detail_sums'), findsNothing);
      pending.complete(_page());
      await tester.pumpAndSettle();
    });

    testWidgets('empty', (tester) async {
      harness.repository.detailResult = _page(count: 0, total: 0, sums: {});
      await pump(tester, _url(_overdue));

      expect(
        find.text('No hay documentos a esta fecha con estos filtros.'),
        findsOne,
      );
      expect(key('analytics_detail_table'), findsNothing);
    });

    testWidgets('empty, for a period', (tester) async {
      harness.repository.detailResult = _page(count: 0, total: 0, sums: {});
      await pump(tester, _url(_overdue.copyWith(alertKey: null, flag: null)));

      expect(
        find.text('No hay documentos para este periodo y estos filtros.'),
        findsOne,
      );
    });

    testWidgets('error, then retry', (tester) async {
      var fail = true;
      harness.repository.detailHandler = (_) async {
        if (fail) throw const AppError.server();
        return _page();
      };
      await pump(tester, _url(_overdue));

      expect(key('list_state_failed'), findsOne);
      fail = false;
      await tester.tap(key('list_state_retry_button'));
      await tester.pumpAndSettle();
      expect(key('analytics_detail_row_10'), findsOne);
    });
  });

  testWidgets('the sums are the whole list\'s, on every page (SC-005)', (
    tester,
  ) async {
    harness.repository.detailHandler = (q) async => _page(
      first: 10 + q.pageIndex * 20,
      count: q.pageIndex == 2 ? 1 : 20,
      total: 41,
      pageIndex: q.pageIndex,
    );
    final router = await pump(tester, _url(_overdue));

    expect(text(tester, 'analytics_detail_sum_total'), '41');
    expect(text(tester, 'analytics_detail_sum_amount'), r'$5,900.50');
    expect(find.text('Saldo'), findsWidgets);

    // Paging.
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();

    expect(currentRouteUri(router).queryParameters['page'], '2');
    expect(harness.repository.detailCalls.last.pageIndex, 1);
    expect(key('analytics_detail_row_30'), findsOne);
    expect(key('analytics_detail_row_10'), findsNothing);
    expect(text(tester, 'analytics_detail_sum_total'), '41');
    expect(text(tester, 'analytics_detail_sum_amount'), r'$5,900.50');
  });

  testWidgets('changing the sort updates the address and rows, not the sums', (
    tester,
  ) async {
    harness.repository.detailHandler = (q) async =>
        _page(first: q.sort == DetailSort.amountAsc ? 50 : 10);
    final router = await pump(tester, _url(_overdue));
    expect(key('analytics_detail_row_10'), findsOne);

    await tester.tap(key('analytics_detail_filters'));
    await tester.pumpAndSettle();
    expect(find.text('Ordenar por'), findsOne);
    await tester.tap(key('analytics_detail_sort_amountAsc'));
    await tester.pumpAndSettle();
    await tester.tap(key('filter_sheet_apply_button'));
    await tester.pumpAndSettle();

    final uri = currentRouteUri(router);
    expect(uri.path, analyticsDetailPath);
    expect(uri.queryParameters['sort'], 'amount');
    expect(uri.queryParameters['alert'], 'overdue_credit_orders');
    expect(harness.repository.detailCalls.last.sort, DetailSort.amountAsc);
    expect(key('analytics_detail_row_50'), findsOne);
    expect(key('analytics_detail_row_10'), findsNothing);
    expect(text(tester, 'analytics_detail_sum_total'), '2');
    expect(text(tester, 'analytics_detail_sum_amount'), r'$5,900.50');
  });

  group('Periodo without an alert (spec 086 R10)', () {
    // This month against the harness's today (2026-12-16), on page 2.
    final lines = DetailQuery(
      kind: api.DetailKind.lines,
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 16),
      pageIndex: 1,
    );

    Future<void> openFilters(WidgetTester tester) async {
      await tester.tap(key('analytics_detail_filters'));
      await tester.pumpAndSettle();
    }

    testWidgets('an alert\'s drill-down has no period section', (tester) async {
      await pump(tester, _url(_overdue));
      await openFilters(tester);

      expect(find.text('Ordenar por'), findsOne);
      expect(find.text('Periodo'), findsNothing);
      expect(key('detail_period_thisMonth'), findsNothing);
    });

    testWidgets('shows the presets with the matching one selected', (
      tester,
    ) async {
      await pump(tester, _url(lines));
      await openFilters(tester);

      expect(find.text('Periodo'), findsOne);
      expect(
        tester.widget<ChoiceChip>(key('detail_period_thisMonth')).selected,
        isTrue,
      );
      expect(key('detail_period_custom'), findsOne);
    });

    testWidgets('a preset replaces the dates and goes back to page 1', (
      tester,
    ) async {
      final router = await pump(tester, _url(lines));
      expect(harness.repository.detailCalls.last.pageIndex, 1);
      await openFilters(tester);

      await tester.tap(key('detail_period_lastMonth'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      final uri = currentRouteUri(router);
      expect(uri.queryParameters['from'], '2026-11-01');
      expect(uri.queryParameters['to'], '2026-11-30');
      expect(uri.queryParameters.containsKey('page'), isFalse);
      expect(uri.queryParameters['kind'], 'lines');
      final last = harness.repository.detailCalls.last;
      expect(last.start, DateTime(2026, 11, 1));
      expect(last.end, DateTime(2026, 11, 30));
      expect(last.pageIndex, 0);
    });

    testWidgets('a range over five years is refused with the message', (
      tester,
    ) async {
      final router = await pump(tester, _url(lines));
      final before = currentRouteUri(router).toString();
      final calls = harness.repository.detailCalls.length;
      await openFilters(tester);

      tester
          .widget<AnalyticsPeriodChips>(find.byType(AnalyticsPeriodChips))
          .onChanged(CustomPeriod(DateTime(2018, 1, 1), DateTime(2026, 12, 1)));
      await tester.pumpAndSettle();

      expect(key('detail_period_problem'), findsOne);
      expect(find.text('El periodo no puede pasar de cinco años.'), findsOne);
      expect(currentRouteUri(router).toString(), before);
      expect(harness.repository.detailCalls.length, calls);
    });

    testWidgets('an end before the start is refused with the message', (
      tester,
    ) async {
      final router = await pump(tester, _url(lines));
      final before = currentRouteUri(router).toString();
      await openFilters(tester);

      tester
          .widget<AnalyticsPeriodChips>(find.byType(AnalyticsPeriodChips))
          .onChanged(CustomPeriod(DateTime(2026, 5, 10), DateTime(2026, 5, 1)));
      await tester.pumpAndSettle();

      expect(find.text('La fecha final es anterior a la inicial.'), findsOne);
      expect(currentRouteUri(router).toString(), before);
    });
  });

  group('fiscal and purchases kinds (spec 091 research R6)', () {
    DetailQuery query(api.DetailKind kind) => DetailQuery(
      kind: kind,
      start: DateTime(2026, 11),
      end: DateTime(2026, 11, 30),
    );

    testWidgets('invoices: titled, with the server\'s three sums', (
      tester,
    ) async {
      harness.repository.detailResult = _page(
        kind: api.DetailKind.invoices,
        sums: const {
          'invoiced': '469.03',
          'output_vat': '74.97',
          'payment_receipts': '0.00',
        },
      );
      await pump(tester, _url(query(api.DetailKind.invoices)));

      expect(find.text('Documentos fiscales'), findsWidgets);
      expect(text(tester, 'analytics_detail_sum_invoiced'), r'$469.03');
      expect(text(tester, 'analytics_detail_sum_output_vat'), r'$74.97');
      expect(text(tester, 'analytics_detail_sum_payment_receipts'), r'$0.00');
      expect(key('analytics_detail_sum_amount'), findsNothing);
    });

    testWidgets('unbilled lines: Importe and Cantidad', (tester) async {
      harness.repository.detailResult = _page(
        kind: api.DetailKind.uninvoicedLines,
        sums: const {'amount': '172.43', 'quantity': '5.0000'},
      );
      await pump(tester, _url(query(api.DetailKind.uninvoicedLines)));

      expect(find.text('Ventas sin facturar'), findsWidgets);
      expect(text(tester, 'analytics_detail_sum_amount'), r'$172.43');
      expect(text(tester, 'analytics_detail_sum_quantity'), '5');
    });

    testWidgets('purchase lines: Importe, Cantidad and Recibido', (
      tester,
    ) async {
      harness.repository.detailResult = _page(
        kind: api.DetailKind.purchases,
        sums: const {
          'amount': '1050.60',
          'quantity': '24.9380',
          'received': '3.0000',
        },
      );
      await pump(tester, _url(query(api.DetailKind.purchases)));

      expect(find.text('Partidas de compra'), findsWidgets);
      expect(text(tester, 'analytics_detail_sum_amount'), r'$1,050.60');
      expect(text(tester, 'analytics_detail_sum_quantity'), '24.938');
      expect(text(tester, 'analytics_detail_sum_received'), '3');
    });
  });

  testWidgets('without cost: no Costo, Margen, cost sum or empty column '
      '(SC-002)', (tester) async {
    harness.repository.detailResult = _page(
      kind: api.DetailKind.lines,
      sums: const {'amount': '5900.50', 'quantity': '12.0000'},
    );
    final q = _overdue.copyWith(
      alertKey: 'lines_below_cost',
      kind: api.DetailKind.lines,
      flag: api.DetailFlag.belowCost,
    );
    await pump(tester, _url(q));

    expect(find.text('Costo'), findsNothing);
    expect(find.text('Margen'), findsNothing);
    expect(key('analytics_detail_sum_cost'), findsNothing);
    expect(key('analytics_detail_sum_margin'), findsNothing);
    expect(key('analytics_detail_sum_quantity'), findsOne);
    final table = tester.widget<DataTableView<api.AnalyticsDetailItem>>(
      key('analytics_detail_table'),
    );
    expect(
      [for (final c in table.columns) c.label],
      ['Folio', 'Fecha', 'Producto', 'Cantidad', 'Ventas brutas'],
    );
    expect(find.text('Importe'), findsNothing);
  });

  testWidgets('with cost: the cost and margin sums and columns', (
    tester,
  ) async {
    harness.repository.detailResult = _page(
      kind: api.DetailKind.lines,
      sums: const {'amount': '100.00', 'cost': '60.00', 'margin': '40.00'},
    );
    await pump(
      tester,
      _url(_overdue.copyWith(kind: api.DetailKind.lines, flag: null)),
    );

    expect(text(tester, 'analytics_detail_sum_cost'), r'$60.00');
    expect(text(tester, 'analytics_detail_sum_margin'), r'$40.00');
    expect(find.text('Costo'), findsWidgets);
  });

  group('scope line (FR-020)', () {
    testWidgets('names the period, the branch and the VAT', (tester) async {
      final q = _overdue.copyWith(
        flag: null,
        facilityId: 12,
        vat: api.VatTreatment.included,
      );
      await pump(tester, _url(q));

      expect(
        text(tester, 'analytics_detail_scope'),
        '2026-12-01 – 2026-12-16 · Sucursal 12 · Con IVA',
      );
    });

    testWidgets('names every filter, also with no rows (#530)', (tester) async {
      harness.repository.detailResult = _page(count: 0, total: 0, sums: {});
      final q = _overdue.copyWith(
        flag: null,
        filters: const [
          (dimension: api.DimensionKey.customer, value: '3218'),
          (dimension: api.DimensionKey.brand, value: 'cemex'),
          (dimension: api.DimensionKey.brand, value: ''),
          (dimension: api.DimensionKey.hour, value: '17'),
        ],
      );
      await pump(
        tester,
        _url(q),
        overrides: [
          customerDisplayNameProvider.overrideWith(
            (ref, id) async => 'MUNICIPIO DE TULTEPEC',
          ),
        ],
      );

      expect(
        text(tester, 'analytics_detail_scope'),
        '2026-12-01 – 2026-12-16 · Todas las sucursales · '
        'MUNICIPIO DE TULTEPEC · cemex · Marca: Sin valor · Hora: 17 · '
        'Sin IVA',
      );
    });

    testWidgets('a branch filter replaces "Todas las sucursales"', (
      tester,
    ) async {
      final q = _overdue.copyWith(
        flag: null,
        filters: const [(dimension: api.DimensionKey.facility, value: '12')],
      );
      await pump(tester, _url(q));

      expect(
        text(tester, 'analytics_detail_scope'),
        '2026-12-01 – 2026-12-16 · Sucursal 12 · Sin IVA',
      );
    });

    testWidgets('a user limited to one branch sees its name (#530)', (
      tester,
    ) async {
      await pump(
        tester,
        _url(_overdue.copyWith(flag: null)),
        who: AnalyticsHarness.user(
          rights: const {
            SystemObject.salesByCustomer: 2,
            SystemObject.salesOrders: 2,
          },
        ),
      );

      expect(
        text(tester, 'analytics_detail_scope'),
        '2026-12-01 – 2026-12-16 · Sucursal 51 · Sin IVA',
      );
    });

    testWidgets('overdue shows "Al <fecha>", the server\'s as-of date', (
      tester,
    ) async {
      harness.repository.detailResult = _page();
      await pump(tester, _url(_overdue));

      expect(
        text(tester, 'analytics_detail_scope'),
        'Al 2026-12-15 · Todas las sucursales',
      );
    });
  });

  testWidgets('the title is the alert\'s label, with the branch for a refund '
      'alert', (tester) async {
    harness.repository.detailResult = _page(kind: api.DetailKind.refunds);
    await pump(
      tester,
      _url(
        _overdue.copyWith(
          alertKey: 'refund_rate',
          kind: api.DetailKind.refunds,
          flag: null,
          facilityId: 3,
        ),
      ),
    );

    expect(
      text(tester, 'analytics_detail_title'),
      'Devoluciones en Sucursal 3',
    );
  });

  testWidgets('a row tap opens the document\'s screen', (tester) async {
    final router = await pump(tester, _url(_overdue));

    await tester.tap(key('analytics_detail_row_11'));
    await tester.pumpAndSettle();

    expect(currentRouteUri(router).path, '/sales/orders/11');
    expect(find.text('pedido 11'), findsOne);
  });

  testWidgets('a stock row has no hover target', (tester) async {
    harness.repository.detailResult = _page(
      kind: api.DetailKind.stock,
      sums: const {'quantity': '12.0000'},
    );
    await pump(
      tester,
      _url(
        _overdue.copyWith(
          alertKey: 'stock_outs',
          kind: api.DetailKind.stock,
          flag: api.DetailFlag.stockOut,
        ),
      ),
    );

    expect(key('analytics_detail_row_10'), findsOne);
    final table = tester.widget<DataTableView<api.AnalyticsDetailItem>>(
      key('analytics_detail_table'),
    );
    expect(table.onRowTap, isNull);
  });

  group('not found', () {
    for (final (name, query) in [
      ('an unknown kind', 'kind=bogus&from=2026-12-01&to=2026-12-16'),
      (
        'an unknown flag',
        'kind=orders&flag=bogus&from=2026-12-01&to=2026-12-16',
      ),
      (
        'a kind no alert opens',
        'kind=credit_notes&from=2026-12-01&to=2026-12-16',
      ),
      ('a missing date', 'kind=orders&from=2026-12-01'),
    ]) {
      testWidgets(name, (tester) async {
        await pump(tester, '$analyticsDetailPath?$query');

        expect(key('analytics_detail_not_found'), findsOne);
        expect(harness.repository.detailCalls, isEmpty);
        await tester.tap(key('analytics_detail_back_to_dashboard'));
        await tester.pumpAndSettle();
        expect(find.text('tablero'), findsOne);
      });
    }
  });

  testWidgets('compact: the table and sums lay out at phone width', (
    tester,
  ) async {
    await pump(tester, _url(_overdue), surface: AnalyticsHarness.phone);

    expect(tester.takeException(), isNull);
    expect(key('analytics_detail_sum_total'), findsOne);
    expect(key('analytics_detail_row_10'), findsOne);
  });

  group('stock value sum', () {
    final stock = _overdue.copyWith(
      alertKey: 'dead_stock',
      kind: api.DetailKind.stock,
      flag: api.DetailFlag.dead,
    );

    testWidgets('a stock page whose sums carry value shows it', (tester) async {
      harness.repository.detailResult = _page(
        kind: api.DetailKind.stock,
        sums: const {
          'quantity': '12.0000',
          'suggested': '3.0000',
          'value': '186167786.78',
        },
      );
      await pump(tester, _url(stock));

      expect(text(tester, 'analytics_detail_sum_value'), r'$186,167,786.78');
      expect(find.text('Valor'), findsWidgets);
      expect(key('analytics_detail_sum_suggested'), findsNothing);
    });

    testWidgets('without value, no tile', (tester) async {
      harness.repository.detailResult = _page(
        kind: api.DetailKind.stock,
        sums: const {'quantity': '12.0000'},
      );
      await pump(tester, _url(stock));

      expect(key('analytics_detail_sum_quantity'), findsOne);
      expect(key('analytics_detail_sum_value'), findsNothing);
    });
  });

  group('movements (spec 087 research R7)', () {
    final movements = DetailQuery(
      kind: api.DetailKind.movements,
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 16),
    );

    testWidgets('titled Movimientos, with units in, out and net', (
      tester,
    ) async {
      harness.repository.detailResult = _page(
        kind: api.DetailKind.movements,
        sums: const {
          'quantity': '-2.0000',
          'units_in': '5.0000',
          'units_out': '7.0000',
        },
      );
      await pump(tester, _url(movements));

      expect(text(tester, 'analytics_detail_title'), 'Movimientos');
      expect(text(tester, 'analytics_detail_sum_units_in'), '5');
      expect(text(tester, 'analytics_detail_sum_units_out'), '7');
      expect(text(tester, 'analytics_detail_sum_quantity'), '-2');
      expect(find.text('Unidades que entran'), findsOne);
      expect(find.text('Unidades que salen'), findsOne);
      expect(find.text('Unidades netas'), findsOne);
      expect(key('analytics_detail_not_found'), findsNothing);
    });
  });

  group('payments (spec 089 research R4)', () {
    DetailQuery payments(api.DetailFlag? flag) => DetailQuery(
      kind: api.DetailKind.payments,
      flag: flag,
      start: DateTime(2026, 11, 1),
      end: DateTime(2026, 11, 30),
    );

    /// Admin has 8; this user has the payments family and 8 read.
    final reader = AnalyticsHarness.user(
      rights: const {
        SystemObject.receivedPayments: 2,
        SystemObject.customerPayments: 2,
      },
    );

    for (final (flag, title) in [
      (api.DetailFlag.collected, 'Pagos cobrados'),
      (api.DetailFlag.paidOut, 'Reembolsos pagados'),
      (api.DetailFlag.storeCredit, 'Saldo a favor emitido'),
      (null, 'Pagos'),
    ]) {
      testWidgets('the title for ${flag?.name ?? 'no flag'} is $title', (
        tester,
      ) async {
        await pump(tester, _url(payments(flag)));
        expect(text(tester, 'analytics_detail_title'), title);
        expect(key('analytics_detail_not_found'), findsNothing);
      });
    }

    testWidgets('lists the payments, with the method by its code and the '
        'whole list\'s amount from the server', (tester) async {
      harness.repository.paymentsDetailResult = paymentsDetailPageFixture();
      await pump(tester, _url(payments(api.DetailFlag.collected)));

      expect(find.text('Forma de pago'), findsOne);
      expect(find.text('Efectivo'), findsOne);
      expect(find.text('Tarjeta de crédito'), findsOne);
      expect(text(tester, 'analytics_detail_sum_amount'), r'$1,510.50');
      // The server's other sums are zeros, and VAT doesn't affect a payment
      // (#617).
      for (final sum in ['quantity', 'discount', 'cost', 'margin']) {
        expect(key('analytics_detail_sum_$sum'), findsNothing, reason: sum);
      }
      expect(text(tester, 'analytics_detail_scope'), isNot(contains('IVA')));
      final call = harness.repository.detailCalls.single;
      expect(call.kind, api.DetailKind.payments);
      expect(call.flag, api.DetailFlag.collected);
    });

    testWidgets('an empty page shows the empty state, not the not-found '
        'one', (tester) async {
      harness.repository.paymentsDetailResult = paymentsEmptyPageFixture();
      await pump(tester, _url(payments(api.DetailFlag.paidOut)));

      expect(key('analytics_detail_not_found'), findsNothing);
      expect(key('analytics_detail_row_500'), findsNothing);
    });

    testWidgets('a row tap opens /sales/payments/<document_id> with '
        'CustomerPayments (8) read', (tester) async {
      harness.repository.paymentsDetailResult = paymentsDetailPageFixture();
      final router = await harness.pumpRouter(
        tester,
        location: _url(payments(api.DetailFlag.collected)),
        who: reader,
        routes: [
          GoRoute(
            path: analyticsDetailPath,
            builder: (_, state) =>
                AnalyticsDetailScreen(query: DetailQuery.fromUri(state.uri)),
          ),
          GoRoute(
            path: '/sales/payments/:id',
            builder: (_, state) =>
                Scaffold(body: Text('pago ${state.pathParameters['id']}')),
          ),
        ],
      );

      await tester.tap(key('analytics_detail_row_500'));
      await tester.pumpAndSettle();

      expect(currentRouteUri(router).path, '/sales/payments/9500');
      expect(find.text('pago 9500'), findsOne);
    });

    testWidgets('without 8 the rows open nothing', (tester) async {
      harness.repository.paymentsDetailResult = paymentsDetailPageFixture();
      // 33 alone cannot open the drill-down by the entry points; the screen
      // itself still lists, with no row target.
      await pump(
        tester,
        _url(payments(api.DetailFlag.collected)),
        who: AnalyticsHarness.user(
          rights: const {SystemObject.receivedPayments: 2},
        ),
      );

      final table = tester.widget<DataTableView<api.AnalyticsDetailItem>>(
        key('analytics_detail_table'),
      );
      expect(table.onRowTap, isNull);
    });
  });

  group('Export action', () {
    VoidCallback? onPressed(WidgetTester tester) =>
        tester.widget<ButtonStyleButton>(key('analytics_export')).onPressed;

    testWidgets(
      'an outlined button at desktop width that opens the dialog (#591)',
      (tester) async {
        await pump(tester, _url(_overdue));

        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: key('analytics_export'),
          ),
          findsOne,
        );
        expect(tester.widget(key('analytics_export')), isA<OutlinedButton>());
        expect(onPressed(tester), isNotNull);
        await tester.tap(key('analytics_export'));
        await tester.pumpAndSettle();
        expect(key('analytics_export_choose'), findsOne);
        expect(find.text('Exportar «Pedidos a crédito vencidos»'), findsOne);
      },
    );

    testWidgets('an icon in the app bar at phone width', (tester) async {
      await pump(tester, _url(_overdue), surface: AnalyticsHarness.phone);

      final button = tester.widget<IconButton>(key('analytics_export'));
      expect(button.onPressed, isNotNull);
    });

    testWidgets('disabled with no rows', (tester) async {
      harness.repository.detailResult = _page(count: 0, total: 0, sums: {});
      await pump(tester, _url(_overdue));

      expect(onPressed(tester), isNull);
    });

    testWidgets('disabled while loading', (tester) async {
      final pending = Completer<DetailPage>();
      harness.repository.detailHandler = (_) => pending.future;
      await pump(tester, _url(_overdue), settle: false);
      await tester.pump();

      expect(onPressed(tester), isNull);
      pending.complete(_page());
      await tester.pumpAndSettle();
      expect(onPressed(tester), isNotNull);
    });
  });

  group('commission lines (spec 090 research R8)', () {
    final query = DetailQuery(
      kind: api.DetailKind.commissionLines,
      start: DateTime(2026, 8, 1),
      end: DateTime(2026, 8, 31),
    );

    setUp(() {
      harness.repository.detailResult = _page(
        kind: api.DetailKind.commissionLines,
        sums: const {'amount': '25763.59', 'base': '2562826.94'},
      );
    });

    testWidgets('titled Partidas de comisión, with Comisión and Base sums '
        'from the server, and the agent column for a 112 holder', (
      tester,
    ) async {
      await pump(tester, _url(query));

      expect(text(tester, 'analytics_detail_title'), 'Partidas de comisión');
      expect(key('analytics_detail_not_found'), findsNothing);
      expect(text(tester, 'analytics_detail_sum_amount'), r'$25,763.59');
      expect(text(tester, 'analytics_detail_sum_base'), r'$2,562,826.94');
      expect(find.text('Comisión'), findsWidgets);
      expect(find.text('Agente'), findsOneWidget);
      final call = harness.repository.detailCalls.single;
      expect(call.kind, api.DetailKind.commissionLines);
    });

    testWidgets('every branch for a 112 holder of one branch, the commission '
        'label\'s name, and no VAT (#625, #626, #627)', (tester) async {
      await pump(
        tester,
        _url(
          query.copyWith(
            filters: const [(dimension: api.DimensionKey.label, value: '1')],
          ),
        ),
        who: AnalyticsHarness.user(
          rights: const {
            SystemObject.commissionsBySalesPerson: 2,
            SystemObject.labels: 2,
          },
        ),
        overrides: [
          commissionLabelsProvider.overrideWith(
            (_) async => [
              CommissionLabel(id: 1, name: 'CONCRETOS', rate: Decimal.zero),
            ],
          ),
          allLabelsProvider.overrideWith(
            (_) async => const [LabelItem(labelId: 1, name: 'PLOMERIA')],
          ),
        ],
      );

      expect(
        text(tester, 'analytics_detail_scope'),
        '2026-08-01 – 2026-08-31 · Todas las sucursales · CONCRETOS',
      );
    });

    testWidgets('an agent without 112 opens it too, without the Agente '
        'column', (tester) async {
      final agent = AnalyticsHarness.user(
        rights: const {},
      ).copyWith(readsOwnCommissionsOnly: true);
      await pump(tester, _url(query), who: agent);

      expect(text(tester, 'analytics_detail_title'), 'Partidas de comisión');
      expect(find.text('Agente'), findsNothing);
      expect(find.text('Comisión'), findsWidgets);
    });
  });

  testWidgets('Guardar vista opens the dialog', (tester) async {
    await pump(tester, _url(_overdue));
    expect(key('detail_save_view'), findsOneWidget);
    await tester.tap(key('detail_save_view'));
    await tester.pumpAndSettle();
    expect(key('save_view_dialog'), findsOneWidget);
  });
}
