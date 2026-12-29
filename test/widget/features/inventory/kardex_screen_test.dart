import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mocktail/mocktail.dart';

import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/core/formatting/formatters_provider.dart';
import 'package:mbe_ui/core/widgets/catalog_filter_bar.dart';
import 'package:mbe_ui/core/widgets/date_range_filter_chip.dart';
import 'package:mbe_ui/core/widgets/error_banner.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/features/analytics/presentation/export/export_dialog.dart';
import 'package:mbe_ui/features/inventory/domain/entities/kardex.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../unit/features/inventory/kardex_fixtures.dart';
import '../../../unit/features/inventory/stock_fixtures.dart';
import 'inventory_harness.dart';

/// Spec 071 US3 and spec 087 US4 (T021): the valued kardex. The route gate
/// is covered in `app_router_test.dart`.
void main() {
  late InventoryHarness h;
  late AppLocalizations l10n;
  late List<KardexSelection> pageCalls;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
    registerFallbackValue(KardexSelection.initial());
  });

  setUp(() {
    h = InventoryHarness();
    pageCalls = [];
  });

  /// Answers every page from [page], recording each request.
  void serve({KardexPage Function(KardexSelection s)? page}) {
    when(() => h.kardex.page(any())).thenAnswer((i) async {
      final s = i.positionalArguments.single as KardexSelection;
      pageCalls.add(s);
      return page?.call(s) ?? aKardexPage();
    });
  }

  /// A 120-row kardex, served a page at a time: each row's document is a
  /// receipt numbered by its place in the range (1 to 120). The table waits
  /// for a short page's missing rows, so pages are full.
  KardexPage pagedKardex(KardexSelection s) {
    const total = 120;
    final first = s.pageIndex * kardexPageSize;
    return aKardexPage(
      total: total,
      pageIndex: s.pageIndex,
      rows: [
        for (var i = first + 1; i <= total && i <= first + kardexPageSize; i++)
          aKardexEntry(documentId: i, reference: i),
      ],
    );
  }

  /// Fails every page with [error].
  void failWith(AppError error) {
    when(() => h.kardex.page(any())).thenAnswer((_) async => throw error);
  }

  const ready =
      '/inventory/kardex?product=7&warehouse=3&from=2026-10-19&to=2026-11-17';

  Finder inTable(String text) =>
      find.descendant(of: key('kardex_table'), matching: find.text(text));

  Finder inStrip(String strip, String text) =>
      find.descendant(of: key(strip), matching: find.text(text));

  Finder cardValue(String card, String text) =>
      find.descendant(of: key(card), matching: find.text(text));

  Future<void> openFilters(WidgetTester tester) async {
    await tester.tap(key('kardex_filter_button'));
    await tester.pumpAndSettle();
  }

  /// A user with Kardex (32) read plus read on [objects].
  User readerOf(List<SystemObject> objects) =>
      InventoryHarness.kardexUser().copyWith(
        privileges: [
          ...InventoryHarness.kardexUser().privileges,
          for (final o in objects) Privilege(systemObject: o, rawValue: 2),
        ],
      );

  /// A kardex reader who reads neither Productos nor Almacenes, plus
  /// [objects].
  User withoutPickers(List<SystemObject> objects) {
    const pickers = [SystemObject.products, SystemObject.warehouses];
    final user = InventoryHarness.kardexUser();
    return user.copyWith(
      privileges: [
        for (final p in user.privileges)
          if (!pickers.contains(p.systemObject)) p,
        for (final o in objects) Privilege(systemObject: o, rawValue: 2),
      ],
    );
  }

  /// A kardex reader holding the cost privilege (Gross profit by product,
  /// 39, read).
  User costReader() => readerOf([SystemObject.grossProfitsByProduct]);

  String date(DateTime d) =>
      h.container.read(formattersProvider).display.date(d);

  String quantity(String v) =>
      h.container.read(formattersProvider).display.quantity(v);

  String currency(String v) =>
      h.container.read(formattersProvider).display.currency(v);

  group('selection', () {
    testWidgets('the range defaults to the last 30 days, shown as real '
        'dates', (tester) async {
      serve();
      await h.pumpKardex(tester);

      final defaults = KardexSelection.initial();
      expect(
        inStrip(
          'kardex_selection',
          l10n.dateRangeFilterRange(date(defaults.from), date(defaults.to)),
        ),
        findsOneWidget,
      );
      expect(defaults.to.difference(defaults.from).inDays, 29);
    });

    testWidgets('incomplete: the prompt, no request, and "Elegir" opens the '
        'sheet', (tester) async {
      serve();
      await h.pumpKardex(tester, location: '/inventory/kardex?warehouse=3');

      expect(find.text(l10n.inventoryKardexIncompletePrompt), findsOneWidget);
      expect(pageCalls, isEmpty);
      expect(key('kardex_table'), findsNothing);

      await tester.tap(key('list_state_empty_create_button'));
      await tester.pumpAndSettle();

      expect(key('kardex_product_filter'), findsOneWidget);
      expect(key('kardex_warehouse_filter'), findsOneWidget);
      expect(key('date_range_filter_chip'), findsOneWidget);
    });

    for (final (missing, location, rights, message) in [
      (
        'both',
        '/inventory/kardex',
        <SystemObject>[],
        (AppLocalizations l) => l.inventoryKardexNoPickersMessage,
      ),
      (
        'Productos',
        '/inventory/kardex?warehouse=3',
        <SystemObject>[],
        (AppLocalizations l) => l.inventoryKardexNoProductsMessage,
      ),
      (
        'Almacenes',
        '/inventory/kardex',
        [SystemObject.products],
        (AppLocalizations l) => l.inventoryKardexNoWarehousesMessage,
      ),
    ]) {
      testWidgets('incomplete without the right to pick ($missing): the '
          'message names the permission, with no button (#584)', (
        tester,
      ) async {
        serve();
        await h.pumpKardex(
          tester,
          who: withoutPickers(rights),
          location: location,
        );

        expect(find.text(message(l10n)), findsOneWidget);
        expect(key('list_state_empty_create_button'), findsNothing);
      });
    }

    testWidgets('a reversed range shows its text and makes no request', (
      tester,
    ) async {
      serve();
      await h.pumpKardex(
        tester,
        location:
            '/inventory/kardex?product=7&warehouse=3&from=2026-11-17&to=2026-11-01',
      );

      expect(find.text(l10n.inventoryKardexRangeReversed), findsOneWidget);
      expect(pageCalls, isEmpty);
      expect(key('kardex_summary'), findsNothing);
    });

    testWidgets('a start before the stock history shows the history message '
        'and makes no request', (tester) async {
      serve();
      await h.pumpKardex(
        tester,
        location:
            '/inventory/kardex?product=7&warehouse=3&from=2025-02-06&to=2026-11-17',
      );

      expect(
        find.text(l10n.analyticsNoDataStockHistory(date(kStockHistoryStart))),
        findsOneWidget,
      );
      expect(key('kardex_before_history'), findsOneWidget);
      expect(pageCalls, isEmpty);
    });

    testWidgets('a two-year range is accepted: no length message, and the '
        'kardex loads', (tester) async {
      serve();
      await h.pumpKardex(
        tester,
        location:
            '/inventory/kardex?product=7&warehouse=3&from=2025-02-07&to=2026-12-01',
      );

      expect(pageCalls.single.from, DateTime(2025, 2, 7));
      expect(pageCalls.single.to, DateTime(2026, 12, 1));
      expect(key('kardex_table'), findsOneWidget);
    });

    testWidgets('the range picker starts at the stock history', (tester) async {
      serve();
      await h.pumpKardex(tester, location: ready);
      await openFilters(tester);

      final chip = tester.widget<DateRangeFilterChip>(
        find.byType(DateRangeFilterChip),
      );
      expect(chip.firstDate, kStockHistoryStart);
    });

    testWidgets('the selection strip names the product, warehouse and range', (
      tester,
    ) async {
      serve();
      await h.pumpKardex(tester, location: ready);

      expect(
        inStrip('kardex_selection', 'A-100 Tornillo 1/4 caja'),
        findsOneWidget,
      );
      expect(inStrip('kardex_selection', 'Almacén 3'), findsOneWidget);
      expect(
        inStrip(
          'kardex_selection',
          l10n.dateRangeFilterRange(
            date(DateTime(2026, 10, 19)),
            date(DateTime(2026, 11, 17)),
          ),
        ),
        findsOneWidget,
      );
      expect(
        pageCalls.single,
        KardexSelection(
          productId: 7,
          warehouseId: 3,
          from: DateTime(2026, 10, 19),
          to: DateTime(2026, 11, 17),
        ),
      );
    });

    testWidgets('the range chip clear restores the last 30 days on page 1', (
      tester,
    ) async {
      serve(page: pagedKardex);
      final router = await h.pumpKardex(
        tester,
        location:
            '/inventory/kardex?product=7&warehouse=3&from=2026-01-01&to=2026-01-31&page=2',
      );
      await openFilters(tester);

      await tester.tap(
        find.descendant(
          of: key('date_range_filter_chip'),
          matching: find.byIcon(Icons.close),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_sheet_apply_button')));
      await tester.pumpAndSettle();
      final defaults = KardexSelection.initial();
      expect(
        KardexSelection.fromUri(router.state.uri),
        KardexSelection(
          productId: 7,
          warehouseId: 3,
          from: defaults.from,
          to: defaults.to,
        ),
      );
    });

    testWidgets('the Producto facet is absent without Products read', (
      tester,
    ) async {
      serve();
      await h.pumpKardex(
        tester,
        who: InventoryHarness.kardexUser(productsRead: false),
        location: ready,
      );
      await openFilters(tester);

      expect(key('kardex_product_filter'), findsNothing);
      expect(key('kardex_warehouse_filter'), findsOneWidget);
      expect(inStrip('kardex_selection', 'Producto #7'), findsOneWidget);
    });

    testWidgets('the bar has Exportar… and the filters button', (tester) async {
      serve();
      await h.pumpKardex(tester, location: ready);

      final bar = tester.widget<CatalogFilterBar>(
        find.byType(CatalogFilterBar),
      );
      expect(bar.search, isNull);
      expect(bar.actions, hasLength(1));
      expect(bar.filters, hasLength(1));
      expect(key('kardex_export'), findsOneWidget);
    });
  });

  group('pushed page', () {
    const page =
        '/inventory/kardex/view?product=7&warehouse=3&from=2026-01-01&to=2026-01-31';

    Future<GoRouter> pumpPushed(WidgetTester tester) async {
      serve();
      final router = await h.pumpProductStock(
        tester,
        aProductStock(),
        who: InventoryHarness.stockUser(kardex: 2),
      );
      router.push(page);
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('"Ver kardex" lands on a ready selection', (tester) async {
      serve();
      final router = await h.pumpProductStock(
        tester,
        aProductStock(),
        who: InventoryHarness.stockUser(kardex: 2),
      );

      await tester.tap(key('product_stock_kardex_3'));
      await tester.pumpAndSettle();

      final selection = KardexSelection.fromUri(router.state.uri);
      expect(router.state.uri.path, kardexPagePath);
      expect(selection.state, KardexSelectionState.ready);
      expect(pageCalls.single, selection);
      expect(key('kardex_table'), findsOneWidget);
    });

    testWidgets('has an app bar titled Kardex with back and no actions', (
      tester,
    ) async {
      await pumpPushed(tester);

      final bar = tester.widget<AppBar>(find.byType(AppBar));
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(l10n.navInventoryKardex),
        ),
        findsOneWidget,
      );
      expect(find.byType(BackButton), findsOneWidget);
      expect(bar.actions, isNull);
    });

    testWidgets('a range change replaces the page, keeping the product view '
        'under it', (tester) async {
      final router = await pumpPushed(tester);
      await openFilters(tester);

      await tester.tap(
        find.descendant(
          of: key('date_range_filter_chip'),
          matching: find.byIcon(Icons.close),
        ),
      );
      await tester.pumpAndSettle();

      expect(router.state.uri.path, kardexPagePath);

      await tester.tap(find.text(l10n.applyFilters));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/inventory/stock/products/7');
    });

    testWidgets('the tab has no app bar of its own', (tester) async {
      serve();
      await h.pumpKardex(tester, location: ready);

      expect(find.byType(AppBar), findsNothing);
    });
  });

  group('cards', () {
    testWidgets('opening, in, out and closing, all from the page '
        '(mbe-api#387)', (tester) async {
      serve(
        page: (_) => aKardexPage(
          opening: '80',
          closing: '-7',
          unitsIn: '60',
          unitsOut: '147',
        ),
      );
      await h.pumpKardex(tester, location: ready);

      expect(cardValue('kardex_summary', quantity('80')), findsOneWidget);
      expect(find.text(quantity('60')), findsWidgets);
      expect(cardValue('kardex_summary', quantity('147')), findsOneWidget);
      expect(cardValue('kardex_summary', quantity('-7')), findsOneWidget);
      for (final label in [
        l10n.inventoryKardexSummaryOpening,
        l10n.inventoryKardexSummaryIn,
        l10n.inventoryKardexSummaryOut,
        l10n.inventoryKardexSummaryClosing,
      ]) {
        expect(inStrip('kardex_summary', label), findsOneWidget);
      }
      // One request: the kardex carries its own totals.
      expect(pageCalls, hasLength(1));
    });

    testWidgets('without cost: four cards and no Saldo valor', (tester) async {
      serve();
      await h.pumpKardex(tester, location: ready);

      expect(key('kardex_unit_cost'), findsNothing);
      expect(
        inStrip('kardex_summary', l10n.inventoryKardexSummaryUnitCost),
        findsNothing,
      );
      expect(inTable(l10n.inventoryKardexColumnBalanceValue), findsNothing);
      expect(inTable(l10n.inventoryKardexColumnMovementValue), findsNothing);
      expect(inTable(currency('138.00')), findsNothing);
      expect(key('kardex_opening_value'), findsNothing);
      expect(key('kardex_closing_value'), findsNothing);
    });

    testWidgets('with cost: the value cards, the unit cost card, Saldo valor '
        'and Valor del movimiento', (tester) async {
      serve(
        page: (_) => aKardexPage(
          unitCost: '9.20',
          openingValue: '92.00',
          closingValue: '184.00',
          rows: [
            aKardexEntry(balanceValue: '138.00', movementValue: '46.00'),
            aKardexEntry(
              documentId: 58,
              reference: 58,
              balance: '20.0000',
              balanceValue: null,
              movementValue: null,
            ),
          ],
        ),
      );
      await h.pumpKardex(tester, who: costReader(), location: ready);

      expect(
        inStrip('kardex_summary', l10n.inventoryKardexSummaryUnitCost),
        findsOneWidget,
      );
      expect(cardValue('kardex_summary', currency('9.20')), findsOneWidget);
      expect(inTable(l10n.inventoryKardexColumnBalanceValue), findsOneWidget);
      expect(inTable(currency('138.00')), findsOneWidget);
      // The value cards page after the unit cost, in one card.
      await tester.tap(key('kardex_cost_next'));
      await tester.pumpAndSettle();
      expect(cardValue('kardex_summary', currency('92.00')), findsOneWidget);
      await tester.tap(key('kardex_cost_next'));
      await tester.pumpAndSettle();
      expect(cardValue('kardex_summary', currency('184.00')), findsOneWidget);
      expect(inTable(l10n.inventoryKardexColumnMovementValue), findsOneWidget);
      expect(inTable(currency('46.00')), findsOneWidget);
      // An uncosted row's value is empty, never zero.
      expect(inTable(currency('0')), findsNothing);
    });

    testWidgets('with cost and no unit cost: "Sin costo", never zero', (
      tester,
    ) async {
      serve(
        page: (_) => aKardexPage(
          unitCost: null,
          openingValue: null,
          closingValue: null,
          rows: [aKardexEntry(balanceValue: null, movementValue: null)],
        ),
      );
      await h.pumpKardex(tester, who: costReader(), location: ready);

      // The unit cost, then each value, page by page.
      for (var i = 0; i < 3; i++) {
        expect(
          cardValue('kardex_summary', l10n.inventoryStockNoCost),
          findsOneWidget,
        );
        if (i < 2) {
          await tester.tap(key('kardex_cost_next'));
          await tester.pumpAndSettle();
        }
      }
      expect(find.text(currency('0')), findsNothing);
    });

    testWidgets('a phone wraps the cards two by two, the table below them '
        '(T029)', (tester) async {
      serve(page: (_) => aKardexPage(unitsOut: '95'));
      await h.pumpKardex(
        tester,
        location: ready,
        surface: const Size(360, 800),
      );

      expect(tester.takeException(), isNull);
      double top(String k) => tester.getTopLeft(key(k)).dy;
      double left(String k) => tester.getTopLeft(key(k)).dx;
      expect(top('kardex_opening'), top('kardex_in'));
      expect(top('kardex_out'), top('kardex_closing'));
      expect(top('kardex_out'), greaterThan(top('kardex_opening')));
      expect(left('kardex_out'), left('kardex_opening'));
      expect(inStrip('kardex_summary', quantity('95')), findsOneWidget);
      expect(
        tester.getTopLeft(key('kardex_table')).dy,
        greaterThan(tester.getBottomLeft(key('kardex_summary')).dy),
      );
    });

    testWidgets('no movements: the cards and the text', (tester) async {
      serve(page: (_) => aKardexPage(rows: const [], total: 0));
      await h.pumpKardex(tester, location: ready);

      expect(key('kardex_summary'), findsOneWidget);
      expect(find.text(l10n.inventoryKardexEmpty), findsOneWidget);
      expect(key('kardex_table'), findsNothing);
    });
  });

  group('table', () {
    testWidgets('rows in server order: entry and exit unsigned, the balance '
        'signed', (tester) async {
      serve(
        page: (_) => aKardexPage(
          rows: [
            aKardexEntry(
              date: DateTime(2026, 11, 5, 8),
              quantity: '60',
              balance: '140',
            ),
            aKardexEntry(
              date: DateTime(2026, 10, 20, 9, 14),
              movementType: 1,
              documentId: 88,
              reference: 88,
              quantity: '-147',
              balance: '-7',
            ),
          ],
        ),
      );
      await h.pumpKardex(tester, location: ready);

      final fmt = h.container.read(formattersProvider);
      final first = inTable(fmt.display.dateTime(DateTime(2026, 11, 5, 8)));
      final second = inTable(
        fmt.display.dateTime(DateTime(2026, 10, 20, 9, 14)),
      );
      expect(first, findsOneWidget);
      expect(second, findsOneWidget);
      expect(
        tester.getTopLeft(first).dy,
        lessThan(tester.getTopLeft(second).dy),
      );
      expect(inTable(quantity('60')), findsOneWidget);
      expect(inTable(quantity('147')), findsOneWidget);
      expect(inTable(quantity('-147')), findsNothing);
      expect(inTable(quantity('-7')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Spanish source labels from the type', (tester) async {
      serve(
        page: (_) => aKardexPage(
          rows: [
            aKardexEntry(movementType: 4),
            aKardexEntry(movementType: 12, documentId: 41),
            aKardexEntry(movementType: 10, documentId: null),
            aKardexEntry(movementType: 99, documentId: null),
          ],
        ),
      );
      await h.pumpKardex(tester, location: ready);

      expect(
        inTable(l10n.inventoryKardexSourceWarehouseReceipt),
        findsOneWidget,
      );
      expect(inTable(l10n.inventoryKardexSourceCount), findsOneWidget);
      expect(
        inTable(l10n.inventoryKardexSourceDeliveryItinerary),
        findsOneWidget,
      );
      expect(inTable(l10n.inventoryKardexSourceFallback), findsOneWidget);
    });

    testWidgets('a row with no document and reference 0 shows "—"', (
      tester,
    ) async {
      serve(
        page: (_) => aKardexPage(
          rows: [
            aKardexEntry(movementType: 99, documentId: null, reference: 0),
          ],
        ),
      );
      await h.pumpKardex(tester, location: ready);

      expect(inTable('—'), findsOneWidget);
    });
  });

  group('paging', () {
    testWidgets('page 2 asks the server to skip 50, and writes the page to '
        'the address', (tester) async {
      serve(page: pagedKardex);
      final router = await h.pumpKardex(tester, location: ready);

      await tester.tap(
        find.descendant(
          of: key('kardex_table'),
          matching: find.byIcon(Icons.chevron_right),
        ),
      );
      await tester.pumpAndSettle();

      expect(router.state.uri.queryParameters['page'], '2');
      expect(pageCalls.last.pageIndex, 1);
      expect(pageCalls.last.toKardexRequest().skip, 50);
      expect(inTable('#51'), findsOneWidget);
      expect(inTable('#50'), findsNothing);
    });
  });

  group('errors', () {
    testWidgets('another branch\'s warehouse: the localized refusal in an '
        'ErrorBanner, never the server text', (tester) async {
      failWith(
        aRefusal(
          api.ErrorCode.facilityPeriodOtherFacility,
          'facility.other_facility',
          {'resource': 'warehouse'},
        ),
      );
      await h.pumpKardex(tester, location: ready);

      expect(find.byType(ErrorBanner), findsOneWidget);
      expect(find.textContaining('pertenece a otra sucursal'), findsOneWidget);
      expect(find.textContaining('SERVER TEXT'), findsNothing);
    });

    testWidgets('a read error offers retry', (tester) async {
      failWith(const AppError.network());
      await h.pumpKardex(tester, location: ready);

      expect(find.text(l10n.retryButton), findsOneWidget);
    });
  });

  group('document links', () {
    final linked = [
      aKardexEntry(movementType: 12, documentId: 41, reference: 41),
      aKardexEntry(movementType: 4, documentId: 57, reference: 57),
      aKardexEntry(
        movementType: 1,
        documentId: 88,
        folio: '703',
        reference: 88,
      ),
    ];
    final readsAll = [
      SystemObject.physicalCountAdjustment,
      SystemObject.inventoryReceipts,
      SystemObject.salesOrders,
    ];

    for (final (cellKey, type, number, path) in [
      ('kardex_doc_12_41', 12, '#41', '/inventory/counts/41'),
      ('kardex_doc_4_57', 4, '#57', '/inventory/receipts/57'),
      ('kardex_doc_1_88', 1, '703', '/sales/orders/88'),
    ]) {
      testWidgets('a linked row ($path) reads its number as a link and pushes '
          'its route', (tester) async {
        serve(page: (_) => aKardexPage(rows: linked));
        h.orderLinks[88] = '/sales/orders/88';
        final router = await h.pumpKardex(
          tester,
          who: readerOf(readsAll),
          location: ready,
        );

        final cell = key(cellKey);
        expect(cell, findsOneWidget);
        final text = tester.widget<Text>(cell);
        expect(text.data, number);
        expect(
          text.semanticsLabel,
          l10n.inventoryKardexDocumentRef(_sourceLabel(l10n, type), number),
        );
        expect(text.style?.decoration, TextDecoration.underline);

        await tester.tap(cell);
        await tester.pumpAndSettle();

        expect(router.state.uri.path, path);
      });
    }

    testWidgets('a Pedido row from a register sale opens the register '
        '(#344)', (tester) async {
      serve(page: (_) => aKardexPage(rows: linked));
      h.orderLinks[88] = '/sales/pos/88';
      final router = await h.pumpKardex(
        tester,
        who: readerOf(readsAll),
        location: ready,
      );

      await tester.tap(key('kardex_doc_1_88'));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/sales/pos/88');
    });

    testWidgets('without the read right the row is plain and does nothing', (
      tester,
    ) async {
      serve(page: (_) => aKardexPage(rows: linked));
      final router = await h.pumpKardex(tester, location: ready);

      for (final k in [
        'kardex_doc_12_41',
        'kardex_doc_4_57',
        'kardex_doc_1_88',
      ]) {
        expect(key(k), findsNothing);
      }
      await tester.tap(inTable('#57'));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, kardexPath);
    });

    testWidgets('an itinerary without a document shows its reference and '
        'does nothing', (tester) async {
      serve(
        page: (_) => aKardexPage(
          rows: [
            aKardexEntry(movementType: 10, documentId: null, reference: 344),
          ],
        ),
      );
      final router = await h.pumpKardex(
        tester,
        who: readerOf(readsAll),
        location: ready,
      );

      final label = '#344';
      expect(inTable(label), findsOneWidget);
      await tester.tap(inTable(label));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, kardexPath);
    });
  });

  group('export', () {
    testWidgets('Exportar… opens the dialog with the kardex source over the '
        'whole range', (tester) async {
      serve(page: pagedKardex);
      await h.pumpKardex(tester, location: '$ready&page=2');

      await tester.tap(key('kardex_export'));
      await tester.pumpAndSettle();

      final dialog = tester.widget<AnalyticsExportDialog>(
        find.byType(AnalyticsExportDialog),
      );
      final expected = KardexSelection.fromUri(Uri.parse(ready));
      expect(
        dialog.source,
        KardexExportSource(expected.toKardexRequest(), productCode: 'A-100'),
      );
      expect(dialog.total, 120);
      expect(
        dialog.scope,
        [
          'A-100 Tornillo 1/4 caja',
          'Almacén 3',
          l10n.dateRangeFilterRange(
            date(DateTime(2026, 10, 19)),
            date(DateTime(2026, 11, 17)),
          ),
        ].join(' · '),
      );
    });

    testWidgets('Exportar… is disabled without rows', (tester) async {
      serve(page: (_) => aKardexPage(rows: const [], total: 0));
      await h.pumpKardex(tester, location: ready);

      final button = tester.widget<ButtonStyleButton>(key('kardex_export'));
      expect(button.onPressed, isNull);
    });
  });
}

String _sourceLabel(AppLocalizations l10n, int type) => switch (type) {
  1 => l10n.inventoryKardexSourceSalesOrder,
  4 => l10n.inventoryKardexSourceWarehouseReceipt,
  12 => l10n.inventoryKardexSourceCount,
  _ => l10n.inventoryKardexSourceFallback,
};
