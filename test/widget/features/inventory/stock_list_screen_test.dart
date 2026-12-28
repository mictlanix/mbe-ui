import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/features/inventory/stock_fixtures.dart';
import 'inventory_harness.dart';

/// Spec 087 US1–US3 (T013, T015, T017): Existencias on the analytics stock
/// list. The route gate is covered in `app_router_test.dart`.
void main() {
  late InventoryHarness h;
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  setUp(() {
    h = InventoryHarness()..today = DateTime(2026, 12, 17);
    when(
      () => h.warehouses.get(warehouseId: any(named: 'warehouseId')),
    ).thenAnswer(
      (i) async => aWarehouse(i.namedArguments[#warehouseId] as int),
    );
  });

  const atWarehouse = '/inventory/stock?warehouse=3';
  final costUser = InventoryHarness.stockUser(cost: true);

  /// A costed pair, an uncosted one, a stock-out, one below reorder, a slow
  /// one and a past-day one.
  List<StockPair> pairs() => [
    aStockPair(),
    aStockPair(productId: 8, productCode: 'B-200', value: null, unitCost: null),
    // The server's flags label each row in Todo (mbe-api#387).
    aStockPair(
      productId: 9,
      productCode: 'C-300',
      available: '-1.0000',
      flags: {api.DetailFlag.stockOut},
    ),
    aStockPair(
      productId: 10,
      productCode: 'D-400',
      suggested: '12.0000',
      flags: {api.DetailFlag.belowReorder},
    ),
    aStockPair(
      productId: 11,
      productCode: 'E-500',
      cover: '365.0000',
      velocity: '0.0274',
      flags: {api.DetailFlag.slow},
    ),
    aStockPair(
      productId: 12,
      productCode: 'F-600',
      reserved: null,
      available: null,
    ),
  ];

  /// Serves [items] as the first page of a [total]-pair list. The paged
  /// table waits for a short page's missing rows, so every page is filled
  /// up to 50 with plain pairs.
  void serve(List<StockPair> items, {int? total, bool cost = true}) {
    final all = total ?? items.length;
    h.stockAnalytics.listHandler = (q) async {
      final first = q.pageIndex * kStockPageSize;
      final size = (all - first).clamp(0, kStockPageSize);
      final page = [
        if (q.pageIndex == 0) ...items,
        for (var i = q.pageIndex == 0 ? items.length : 0; i < size; i++)
          aStockPair(
            productId: 1000 + first + i,
            productCode: 'Z-${first + i}',
          ),
      ];
      return aStockAnalyticsPage(
        items: [
          for (final p in page)
            cost ? p : p.copyWith(costVisible: false, value: null),
        ],
        total: all,
        pageIndex: q.pageIndex,
        sums: {
          'quantity': '159110.4251',
          'suggested': '1044.1604',
          if (cost) 'value': '6159998.60',
        },
      );
    };
  }

  Finder inTotal(String text) =>
      find.descendant(of: key('stock_total'), matching: find.text(text));

  /// In the columns and rows, not in the totals under them.
  Finder inTable(String text) => find.descendant(
    of: find.descendant(
      of: key('stock_table'),
      matching: find.byType(PaginatedDataTable2),
    ),
    matching: find.text(text),
  );

  Uri location(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri;

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(key('stock_filter_button'));
    await tester.pumpAndSettle();
  }

  String date(DateTime d) =>
      h.container.read(formattersProvider).display.date(d);

  group('US1 valued stock', () {
    testWidgets('with cost: Valor, Cobertura, Sugerido and "Sin costo"', (
      tester,
    ) async {
      serve(pairs());
      await h.pumpStock(tester, who: costUser, location: atWarehouse);

      for (final header in ['Código', 'Producto', 'Existencia', 'Apartado']) {
        expect(inTable(header), findsOneWidget);
      }
      expect(inTable(l10n.analyticsColStockValue), findsOneWidget);
      expect(inTable(l10n.inventoryStockColumnCoverage), findsOneWidget);
      expect(inTable(l10n.analyticsColStockSuggested), findsOneWidget);
      final fmt = h.container.read(formattersProvider).display;
      expect(
        tester.widget<Text>(key('stock_value_7_3')).data,
        fmt.currency('92.00'),
      );
      expect(
        tester.widget<Text>(key('stock_value_8_3')).data,
        l10n.inventoryStockNoCost,
      );
      // One warehouse: no Almacén column.
      expect(inTable(l10n.inventoryStockColumnWarehouse), findsNothing);
      expect(h.stockAnalytics.listCalls.last.warehouseId, 3);
    });

    testWidgets('without cost: no value column, KPI row, scope or Sin costo', (
      tester,
    ) async {
      serve(pairs(), cost: false);
      await h.pumpStock(tester, location: atWarehouse);

      expect(inTable(l10n.analyticsColStockValue), findsNothing);
      expect(key('stock_value_7_3'), findsNothing);
      expect(key('stock_kpis'), findsNothing);
      expect(key('stock_scope'), findsNothing);
      expect(key('stock_view_uncosted'), findsNothing);
      expect(h.stockAnalytics.kpisCalls, isEmpty);
      expect(
        h.stockAnalytics.countCalls.map((c) => c.view),
        isNot(contains(StockView.uncosted)),
      );
      // The rest works.
      expect(inTable('A-100'), findsOneWidget);
    });

    testWidgets('"Todos los almacenes" adds Almacén', (tester) async {
      serve(pairs());
      await h.pumpStock(
        tester,
        who: costUser,
        location: '/inventory/stock?warehouse=all',
      );
      expect(inTable(l10n.inventoryStockColumnWarehouse), findsOneWidget);
      expect(inTable('Almacén 3'), findsWidgets);
    });

    testWidgets('the KPI row and the scope line', (tester) async {
      serve(pairs());
      h.stockAnalytics.countHandler = (_, view) async =>
          view == StockView.uncosted ? 283 : 1;
      await h.pumpStock(tester, who: costUser, location: atWarehouse);
      final fmt = h.container.read(formattersProvider).display;

      expect(key('stock_kpis'), findsOneWidget);
      expect(
        tester.widget<Text>(key('stock_kpi_value')).data,
        fmt.currency('6159998.60'),
      );
      expect(
        tester.widget<Text>(key('stock_kpi_coverage')).data,
        fmt.percent('0.9589'),
      );
      expect(
        tester.widget<Text>(key('stock_kpi_uncosted')).data,
        l10n.inventoryStockKpiUncostedCount(fmt.count(283)),
      );
      expect(tester.widget<Text>(key('stock_kpi_turnover')).data, '2.13×');
      // One warehouse: its own turnover, under the plain label.
      expect(find.text(l10n.inventoryStockKpiTurnover), findsOneWidget);
      expect(h.stockAnalytics.kpisCalls, hasLength(1));
      expect(
        tester.widget<Text>(key('stock_scope')).data,
        l10n.inventoryStockScope(date(DateTime(2026, 12, 17))),
      );
    });

    testWidgets('a day with no year before it: Rotación is a dash that says '
        'why, with no banner (#580)', (tester) async {
      serve(pairs());
      h.stockAnalytics.kpisHandler = (_) async =>
          h.stockAnalytics.kpisResult.copyWith(turnover: null);
      await h.pumpStock(
        tester,
        who: costUser,
        location: '/inventory/stock?warehouse=3&as-of=2025-06-30',
      );
      expect(key('stock_kpis_error'), findsNothing);
      expect(
        tester.widget<Text>(key('stock_kpi_value')).data,
        isNot(emptyValuePlaceholder),
      );
      expect(
        tester.widget<Text>(key('stock_kpi_turnover')).data,
        emptyValuePlaceholder,
      );
      expect(
        find.byTooltip(l10n.inventoryStockKpiTurnoverNoYear),
        findsOneWidget,
      );
    });

    testWidgets('a text search: the figures it cannot narrow are dashes, and '
        'are not asked for (#582)', (tester) async {
      serve(pairs());
      h.stockAnalytics.countHandler = (_, _) async => 2;
      await h.pumpStock(
        tester,
        who: costUser,
        location: '/inventory/stock?warehouse=3&search=tubo',
      );
      expect(h.stockAnalytics.listCalls.last.search, 'tubo');
      expect(h.stockAnalytics.kpisCalls, isEmpty);
      for (final k in ['value', 'coverage', 'turnover']) {
        expect(
          tester.widget<Text>(key('stock_kpi_$k')).data,
          emptyValuePlaceholder,
        );
      }
      expect(
        find.byTooltip(l10n.inventoryStockKpiNotSearched),
        findsNWidgets(3),
      );
      expect(
        tester.widget<Text>(key('stock_kpi_uncosted')).data,
        l10n.inventoryStockKpiUncostedCount('2'),
      );
    });

    testWidgets('the total strip under the table: count, sums and "N por '
        'pedir"', (tester) async {
      serve(pairs(), total: 6963);
      h.stockAnalytics.countHandler = (_, view) async =>
          view == StockView.reorder ? 79 : 1;
      await h.pumpStock(tester, who: costUser, location: atWarehouse);
      final fmt = h.container.read(formattersProvider).display;

      expect(
        tester.widget<Text>(key('stock_total_label')).data,
        l10n.inventoryStockTotalRow(fmt.count(6963)),
      );
      expect(inTotal(fmt.quantity('159110.4251')), findsOneWidget);
      expect(inTotal(fmt.currency('6159998.60')), findsOneWidget);
      expect(inTotal(fmt.quantity('1044.1604')), findsOneWidget);
      expect(inTotal(l10n.inventoryStockColumnOnHand), findsOneWidget);
      expect(inTotal(l10n.analyticsColStockValue), findsOneWidget);
      expect(inTotal(l10n.analyticsColStockSuggested), findsOneWidget);
      // The last band of the table's card, with the page's margin under it
      // (#583).
      final card = find.descendant(
        of: key('stock_table'),
        matching: find.byType(Card),
      );
      expect(
        find.descendant(of: card, matching: key('stock_total')),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(key('stock_total')).dy,
        greaterThan(
          tester.getBottomLeft(find.byIcon(Icons.chevron_right).last).dy,
        ),
      );
      final screen =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(
        tester.getBottomLeft(key('stock_total')).dy,
        lessThan(screen - 12),
      );
      expect(
        tester.widget<Text>(key('stock_total_label')).style?.fontWeight,
        FontWeight.w700,
      );
      expect(
        tester.widget<Text>(key('stock_total_to_reorder')).data,
        l10n.inventoryStockToReorder(fmt.count(79)),
      );
    });

    testWidgets('the product filter narrows the request', (tester) async {
      serve(pairs());
      final router = await h.pumpStock(
        tester,
        location: '/inventory/stock?warehouse=3&product=9',
      );
      final sent = h.stockAnalytics.listCalls.last;
      expect(sent.productId, 9);
      expect(
        sent
            .toDetailRequest(DateTime(2026, 12, 17))
            .filters!
            .map((f) => f.dimension),
        containsAll([api.DimensionKey.warehouse, api.DimensionKey.product]),
      );
      // The counts follow the product.
      expect(
        h.stockAnalytics.countCalls.every((c) => c.query.productId == 9),
        isTrue,
      );

      await openSheet(tester);
      await tester.tap(key('stock_product_clear'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(location(router).queryParameters, isNot(contains('product')));
      expect(h.stockAnalytics.listCalls.last.productId, isNull);
    });

    testWidgets('the sort keys', (tester) async {
      serve(pairs());
      final router = await h.pumpStock(tester, location: atWarehouse);
      await openSheet(tester);
      await tester.tap(key('stock_sort'));
      await tester.pumpAndSettle();
      // Every sort both ways; Valor only with cost (mbe-api#387).
      for (final s in StockSort.values) {
        expect(
          key('stock_sort_${s.name}'),
          s.needsCost ? findsNothing : findsWidgets,
        );
      }
      await tester.tap(key('stock_sort_onHandDesc').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(h.stockAnalytics.listCalls.last.sort, StockSort.onHandDesc);
      expect(location(router).queryParameters['sort'], '-amount');
    });

    testWidgets('with cost the Valor sorts are offered and sent', (
      tester,
    ) async {
      serve(pairs());
      final router = await h.pumpStock(
        tester,
        who: costUser,
        location: atWarehouse,
      );
      await openSheet(tester);
      await tester.tap(key('stock_sort'));
      await tester.pumpAndSettle();
      await tester.tap(key('stock_sort_valueDesc').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(h.stockAnalytics.listCalls.last.sort, StockSort.valueDesc);
      expect(location(router).queryParameters['sort'], '-value');
    });

    testWidgets('the search box narrows the list, the counts and the export', (
      tester,
    ) async {
      serve(pairs());
      final router = await h.pumpStock(
        tester,
        who: costUser,
        location: atWarehouse,
      );
      await tester.enterText(
        find.descendant(
          of: key('stock_search'),
          matching: find.byType(TextField),
        ),
        ' tornillo ',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(location(router).queryParameters['search'], 'tornillo');
      final sent = h.stockAnalytics.listCalls.last;
      expect(sent.search, 'tornillo');
      expect(sent.pageIndex, 0);
      expect(sent.toDetailRequest(DateTime(2026, 12, 17)).search, 'tornillo');
      expect(h.stockAnalytics.countCalls.last.query.search, 'tornillo');

      await tester.tap(key('stock_export'));
      await tester.pumpAndSettle();
      final dialog = tester.widget<AnalyticsExportDialog>(
        find.byType(AnalyticsExportDialog),
      );
      expect((dialog.source as DetailExportSource).query.search, 'tornillo');
    });

    testWidgets('paging asks for the next 50, through the table\'s pager', (
      tester,
    ) async {
      serve(pairs(), total: 120);
      final router = await h.pumpStock(tester, location: atWarehouse);
      Finder pager(IconData icon) =>
          find.descendant(of: key('stock_table'), matching: find.byIcon(icon));

      await tester.tap(pager(Icons.chevron_right));
      await tester.pumpAndSettle();

      expect(h.stockAnalytics.listCalls.last.pageIndex, 1);
      expect(location(router).queryParameters['page'], '2');
      // A page change asks for the list alone.
      expect(h.stockAnalytics.kpisCalls, isEmpty);

      await tester.tap(pager(Icons.chevron_left));
      await tester.pumpAndSettle();
      expect(h.stockAnalytics.listCalls.last.pageIndex, 0);
      expect(location(router).queryParameters, isNot(contains('page')));
    });

    testWidgets('Exportar… opens the export with the stock list', (
      tester,
    ) async {
      serve(pairs(), total: 6963);
      await h.pumpStock(
        tester,
        who: costUser,
        location: '/inventory/stock?warehouse=3&show=stock-out&product=9',
      );
      await tester.tap(key('stock_export'));
      await tester.pumpAndSettle();

      final dialog = tester.widget<AnalyticsExportDialog>(
        find.byType(AnalyticsExportDialog),
      );
      final source = dialog.source as DetailExportSource;
      expect(source.query.kind, api.DetailKind.stock);
      expect(source.query.flag, api.DetailFlag.stockOut);
      expect(source.query.start, DateTime(2026, 12, 17));
      expect(source.query.end, DateTime(2026, 12, 17));
      expect(source.query.filters, [
        (dimension: api.DimensionKey.warehouse, value: '3'),
        (dimension: api.DimensionKey.product, value: '9'),
      ]);
      expect(dialog.total, 6963);
    });

    testWidgets('a row opens the product view', (tester) async {
      serve(pairs());
      final router = await h.pumpStock(tester, location: atWarehouse);
      await tester.tap(inTable('C-300'));
      await tester.pumpAndSettle();
      expect(currentRouteUri(router).path, '/inventory/stock/products/9');
    });

    testWidgets('a coded refusal shows its localized banner', (tester) async {
      h.stockAnalytics.listHandler = (_) async =>
          throw aRefusal(api.ErrorCode.authPeriodForbidden, 'auth.forbidden');
      await h.pumpStock(tester, location: atWarehouse);
      expect(find.byType(ErrorBanner), findsOneWidget);
      expect(find.textContaining('SERVER TEXT'), findsNothing);
      expect(key('list_state_retry_button'), findsOneWidget);
    });

    testWidgets('a branch-scoped user\'s "Todos" sends no warehouse filter', (
      tester,
    ) async {
      serve(pairs());
      final router = await h.pumpStock(
        tester,
        who: InventoryHarness.stockUser(facilityId: 2),
        location: atWarehouse,
      );
      await openSheet(tester);
      await tester.tap(key('stock_warehouse_all'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(location(router).queryParameters['warehouse'], 'all');
      final sent = h.stockAnalytics.listCalls.last;
      expect(sent.allWarehouses, isTrue);
      expect(
        sent
            .toDetailRequest(DateTime(2026, 12, 17))
            .filters!
            .where((f) => f.dimension == api.DimensionKey.warehouse),
        isEmpty,
      );
    });

    testWidgets('starts on the point-of-sale warehouse', (tester) async {
      serve(pairs());
      await h.pumpStock(
        tester,
        who: InventoryHarness.stockUser(pointSaleWarehouseId: 5),
      );
      expect(h.stockAnalytics.listCalls.last.warehouseId, 5);
    });

    testWidgets('no Parámetros link without cost', (tester) async {
      serve(pairs());
      await h.pumpStock(tester, location: atWarehouse);
      await openSheet(tester);
      expect(key('stock_warehouse_all'), findsOneWidget);
      expect(key('stock_parameters'), findsNothing);
    });

    testWidgets('the Parámetros link opens Explorar at the defaults', (
      tester,
    ) async {
      serve(pairs());
      final router = await h.pumpStock(
        tester,
        who: costUser,
        location: atWarehouse,
      );
      await openSheet(tester);
      // Explorar is not routed in the harness: read where the link goes.
      String? went;
      router.routerDelegate.addListener(
        () => went ??= location(router).toString(),
      );
      await tester.tap(key('stock_parameters'));
      await tester.pumpAndSettle();

      final uri = Uri.parse(went!);
      final q = ListQuery.fromUri(uri);
      expect(uri.path, '/analytics/explore');
      expect(q.facetValues('m'), [
        'on_hand',
        'days_of_cover',
        'suggested_quantity',
        'dead_stock_quantity',
      ]);
      expect(q.facetValues('d'), ['warehouse']);
      expect(q.facet('velocity'), '90');
      expect(q.facet('dead'), '180');
      expect(q.facet('slow'), '180');
    });
  });

  group('US2 a past day', () {
    testWidgets('Apartado and Disponible read "—" on a past day', (
      tester,
    ) async {
      serve([aStockPair(reserved: null, available: null, suggested: '5.0000')]);
      await h.pumpStock(
        tester,
        who: costUser,
        location: '/inventory/stock?warehouse=3&as-of=2025-06-30',
      );
      expect(inTable('—'), findsNWidgets(2));
      expect(h.stockAnalytics.listCalls.last.asOf, DateTime(2025, 6, 30));
      expect(
        tester.widget<Text>(key('stock_scope')).data,
        l10n.inventoryStockScope(date(DateTime(2025, 6, 30))),
      );
    });

    testWidgets('a day before the history: the message and no request', (
      tester,
    ) async {
      await h.pumpStock(
        tester,
        who: costUser,
        location: '/inventory/stock?warehouse=3&as-of=2025-02-01',
      );
      expect(key('stock_before_history'), findsOneWidget);
      expect(
        find.text(l10n.analyticsNoDataStockHistory(date(DateTime(2025, 2, 7)))),
        findsOneWidget,
      );
      expect(key('stock_table'), findsNothing);
      expect(key('stock_views'), findsNothing);
      expect(key('stock_kpis'), findsNothing);
      expect(h.stockAnalytics.listCalls, isEmpty);
      expect(h.stockAnalytics.countCalls, isEmpty);
      expect(h.stockAnalytics.kpisCalls, isEmpty);
    });

    testWidgets('"Hoy" clears the day from the address', (tester) async {
      serve(pairs());
      final router = await h.pumpStock(
        tester,
        location: '/inventory/stock?warehouse=3&as-of=2026-06-30',
      );
      await openSheet(tester);
      await tester.tap(key('stock_as_of_today'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      expect(location(router).queryParameters, isNot(contains('as-of')));
      expect(h.stockAnalytics.listCalls.last.asOf, isNull);
    });

    testWidgets('the server\'s analytics.before_history shows the message', (
      tester,
    ) async {
      h.stockAnalytics.listHandler = (_) async => throw aRefusal(
        api.ErrorCode.analyticsPeriodBeforeHistory,
        'analytics.before_history',
        {
          'history': 'stock',
          'requested': '2025-03-01',
          'earliest': '2025-03-04',
        },
      );
      await h.pumpStock(tester, location: atWarehouse);
      expect(key('stock_before_history'), findsOneWidget);
      expect(
        find.text(l10n.analyticsNoDataStockHistory(date(DateTime(2025, 3, 4)))),
        findsOneWidget,
      );
      expect(find.byType(ErrorBanner), findsNothing);
    });
  });

  group('US3 quick views', () {
    testWidgets('each chip shows its server count', (tester) async {
      serve(pairs());
      const totals = {
        StockView.all: 6963,
        StockView.reorder: 79,
        StockView.stockOut: 57,
        StockView.dead: 4468,
        StockView.slow: 383,
        StockView.uncosted: 283,
      };
      h.stockAnalytics.countHandler = (_, view) async => totals[view]!;
      await h.pumpStock(tester, who: costUser, location: atWarehouse);
      final fmt = h.container.read(formattersProvider).display;

      expect(
        find.descendant(
          of: key('stock_view_reorder'),
          matching: find.text(
            l10n.inventoryStockViewWithCount(
              l10n.inventoryStockViewReorder,
              fmt.count(79),
            ),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: key('stock_view_all'),
          matching: find.text(
            l10n.inventoryStockViewWithCount(
              l10n.inventoryStockViewAll,
              fmt.count(6963),
            ),
          ),
        ),
        findsOneWidget,
      );
      expect(h.stockAnalytics.countCalls, hasLength(6));
    });

    testWidgets('a failed count shows the label alone', (tester) async {
      serve(pairs());
      h.stockAnalytics.countHandler = (_, view) async => view == StockView.dead
          ? throw aRefusal(api.ErrorCode.authPeriodForbidden, 'auth.forbidden')
          : 1;
      await h.pumpStock(tester, location: atWarehouse);
      expect(
        find.descendant(
          of: key('stock_view_dead'),
          matching: find.text(l10n.inventoryStockViewDead),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a chip filters the request with its flag', (tester) async {
      serve(pairs(), total: 120);
      final router = await h.pumpStock(
        tester,
        who: costUser,
        location: '$atWarehouse&page=2',
      );
      final counts = h.stockAnalytics.countCalls.length;
      final kpis = h.stockAnalytics.kpisCalls.length;

      await tester.tap(key('stock_view_reorder'));
      await tester.pumpAndSettle();

      final sent = h.stockAnalytics.listCalls.last;
      expect(sent.view, StockView.reorder);
      expect(sent.pageIndex, 0);
      expect(
        sent.toDetailRequest(DateTime(2026, 12, 17)).flag,
        api.DetailFlag.belowReorder,
      );
      expect(location(router).queryParameters['show'], 'reorder');
      expect(location(router).queryParameters, isNot(contains('page')));
      // Counts and KPIs are not asked again.
      expect(h.stockAnalytics.countCalls, hasLength(counts));
      expect(h.stockAnalytics.kpisCalls, hasLength(kpis));
    });

    testWidgets('the row labels in Todo', (tester) async {
      serve(pairs());
      await h.pumpStock(tester, location: atWarehouse);
      final fmt = h.container.read(formattersProvider).display;
      final error = Theme.of(
        tester.element(key('stock_table')),
      ).colorScheme.error;

      final out = tester.widget<Text>(key('stock_cover_9_3'));
      expect(out.data, l10n.inventoryStockCoverStockOut);
      expect(out.style?.color, error);
      expect(
        tester.widget<Text>(key('stock_cover_11_3')).data,
        l10n.inventoryStockCoverSlow(fmt.quantity('365.0000')),
      );
      final below = tester.widget<Text>(key('stock_cover_10_3'));
      expect(below.data, l10n.inventoryStockCoverDays(fmt.quantity('6')));
      expect(below.style?.color, error);
      final plain = tester.widget<Text>(key('stock_cover_7_3'));
      expect(plain.style?.color, isNull);
      // Sugerido: "—" when zero.
      expect(inTable(fmt.quantity('12.0000')), findsOneWidget);
    });

    testWidgets('in a chip\'s view the label follows the chip', (tester) async {
      serve([aStockPair(), aStockPair(productId: 8, productCode: 'B-200')]);
      await h.pumpStock(tester, location: '$atWarehouse&show=stock-out');
      expect(
        tester.widget<Text>(key('stock_cover_7_3')).data,
        l10n.inventoryStockCoverStockOut,
      );
      expect(
        tester.widget<Text>(key('stock_cover_8_3')).data,
        l10n.inventoryStockCoverStockOut,
      );
    });

    testWidgets('an empty view says so', (tester) async {
      serve(const []);
      await h.pumpStock(tester, location: '$atWarehouse&show=slow');
      expect(key('stock_view_empty'), findsOneWidget);
      expect(find.text(l10n.inventoryStockViewEmpty), findsOneWidget);
    });

    testWidgets('a vista deep link selects its chip', (tester) async {
      serve(pairs());
      await h.pumpStock(tester, location: '$atWarehouse&show=stock-out');
      expect(
        tester.widget<ChoiceChip>(key('stock_view_stockOut')).selected,
        isTrue,
      );
      expect(
        tester.widget<ChoiceChip>(key('stock_view_all')).selected,
        isFalse,
      );
      expect(h.stockAnalytics.listCalls.last.view, StockView.stockOut);
    });
  });

  group('US8 compact tier', () {
    testWidgets('at 390 wide with cost: KPIs two by two, Apartado and Por '
        'recibir hidden, Exportar an icon, no overflow', (tester) async {
      serve(pairs());
      await h.pumpStock(
        tester,
        who: costUser,
        location: atWarehouse,
        surface: const Size(390, 844),
      );
      expect(tester.takeException(), isNull);

      // Two tiles to a line.
      double top(String k) => tester.getTopLeft(key(k)).dy;
      expect(top('stock_kpi_value'), top('stock_kpi_coverage'));
      expect(top('stock_kpi_uncosted'), top('stock_kpi_turnover'));
      expect(top('stock_kpi_uncosted'), greaterThan(top('stock_kpi_value')));

      expect(inTable(l10n.inventoryStockColumnReserved), findsNothing);
      expect(inTable(l10n.inventoryStockColumnIncoming), findsNothing);
      expect(inTable(l10n.inventoryStockColumnAvailable), findsOneWidget);
      expect(
        find.descendant(
          of: key('stock_export'),
          matching: find.text(l10n.analyticsExploreExport),
        ),
        findsNothing,
      );
      expect(tester.widget(key('stock_export')), isA<IconButton>());
      // The chips stay on one line, scrolling sideways.
      expect(
        tester
            .widget<SingleChildScrollView>(key('stock_views'))
            .scrollDirection,
        Axis.horizontal,
      );
      expect(key('stock_total'), findsOneWidget);
    });

    testWidgets('the wide tier keeps every column and a labelled Exportar', (
      tester,
    ) async {
      serve(pairs());
      await h.pumpStock(tester, who: costUser, location: atWarehouse);
      expect(inTable(l10n.inventoryStockColumnReserved), findsOneWidget);
      expect(inTable(l10n.inventoryStockColumnIncoming), findsOneWidget);
      expect(
        find.descendant(
          of: key('stock_export'),
          matching: find.text(l10n.analyticsExploreExport),
        ),
        findsOneWidget,
      );
    });
  });
}
