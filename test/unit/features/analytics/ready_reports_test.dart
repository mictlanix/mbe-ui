import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_figures.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/ready_reports.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart'
    show receivablesPath;
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/commissions/presentation/periods/commission_periods_screen.dart'
    show commissionsPath;
import 'package:mbe_ui/features/inventory/domain/entities/stock_analytics.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_screen.dart'
    show kardexPath;
import 'package:mbe_ui/features/inventory/presentation/stock/stock_list_screen.dart'
    show stockPath;
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../accounts/accounts_test_access.dart';

const _costMeasures = {
  api.MeasureKey.costOfSales,
  api.MeasureKey.grossMargin,
  api.MeasureKey.marginPct,
  api.MeasureKey.costCoverage,
};

/// Every generated measure, each accepting every dimension.
ExploreCatalog _catalog({Set<api.MeasureKey> without = const {}}) =>
    ExploreCatalog(
      measures: [
        for (final k in api.MeasureKey.values)
          if (!without.contains(k))
            CatalogMeasure(
              key: k,
              fallbackLabel: k.name,
              unit: MeasureUnit.money,
              family: api.Family.sales,
              dimensions: api.DimensionKey.values.toSet(),
            ),
      ],
      dimensions: {
        for (final d in api.DimensionKey.values)
          d: CatalogDimension(key: d, fallbackLabel: d.name),
      },
    );

final _read = AccessRight.read.value;
final _admin = accessFor({}, administrator: true);
final _es = lookupAppLocalizations(const Locale('es'));
final _en = lookupAppLocalizations(const Locale('en'));

ReadyReport _byId(String id) => kReadyReports.singleWhere((r) => r.id == id);

Set<String> _listedIds(ExploreCatalog catalog, AccessControlService access) => {
  for (final r in kReadyReports)
    if (r.listed(catalog, access)) r.id,
};

void main() {
  group('kReadyReports (research R9)', () {
    test('has 47 entries with unique ids and a title in each locale', () {
      expect(kReadyReports, hasLength(49));
      expect(kReadyReports.map((r) => r.id).toSet(), hasLength(49));
      for (final r in kReadyReports) {
        expect(r.title(_es), isNot(r.id), reason: r.id);
        expect(r.title(_en), isNot(r.id), reason: r.id);
      }
    });

    test('each definition validates against a full catalog', () {
      final catalog = _catalog();
      for (final r in kReadyReports) {
        final target = r.target;
        if (target is! ExploreTarget) continue;
        final d = target.template;
        expect(d.measures, isNotEmpty, reason: r.id);
        // normalized drops a sort or filter naming nothing chosen.
        expect(d.normalized(catalog), d, reason: r.id);
        for (final dim in d.dimensions) {
          expect(catalog.disabledReason(dim, d.measures), isNull);
        }
      }
    });

    test('only the monthly sales, the movements and payments summaries and '
        'the month-end receivables set a period', () {
      for (final r in kReadyReports) {
        final target = r.target;
        if (target is! ExploreTarget) continue;
        expect(target.template.period, switch (r.id) {
          'sales_by_month' => const PresetPeriod(PeriodPreset.thisYear),
          'movements_summary' ||
          'payments_summary' ||
          'receivables_month_end' => const PresetPeriod(PeriodPreset.lastMonth),
          _ => const PresetPeriod(PeriodPreset.thisMonth),
        }, reason: r.id);
        if (target.lastMonths == null) {
          expect(target.definition(DateTime(2026, 12, 17)), target.template);
        }
      }
    });

    test('the profit reports sort by profit, highest first; customers and '
        'products stop at 50 (#528)', () {
      for (final (id, top) in [
        ('profit_by_customer', 50),
        ('profit_by_salesperson', null),
        ('profit_by_product', 50),
      ]) {
        final t = (_byId(id).target as ExploreTarget).template;
        expect(t.sort!.wire, '-gross_margin', reason: id);
        expect(t.top, top, reason: id);
      }
    });

    test('the lowest-profit reports start with the losses, stop at 50 and '
        'need the cost measures', () {
      final withoutCost = _listedIds(_catalog(without: _costMeasures), _admin);
      for (final id in ['lowest_profit_customers', 'lowest_profit_products']) {
        final t = (_byId(id).target as ExploreTarget).template;
        expect(t.sort!.wire, 'gross_margin', reason: id);
        expect(t.top, 50, reason: id);
        expect(withoutCost, isNot(contains(id)));
      }
    });

    test('the best sellers sort by units sold, descending', () {
      final t = _byId('best_sellers_of_customer').target as ExploreTarget;
      expect(t.template.sort!.wire, '-units_sold');
      expect(t.template.needs, {NeedChoice.customer});
    });
  });

  group('listed (FR-019, clarification Q2)', () {
    test('an administrator with the full catalog sees every report', () {
      expect(_listedIds(_catalog(), _admin), hasLength(49));
    });

    test('profit reports are absent without the cost measures', () {
      final ids = _listedIds(_catalog(without: _costMeasures), _admin);
      expect(
        ids,
        isNot(
          anyOf(
            contains('profit_by_customer'),
            contains('profit_by_salesperson'),
            contains('profit_by_product'),
          ),
        ),
      );
      expect(ids, contains('best_sellers_of_customer'));
    });

    test('a choice report needs its picker right', () {
      final orders = {SystemObject.salesOrders: _read};
      final none = _listedIds(_catalog(), accessFor(orders));
      expect(none, isNot(contains('best_sellers_of_customer')));
      expect(none, isNot(contains('best_sellers_of_salesperson')));
      // Neither picker: the dialog has nothing to show.
      expect(none, isNot(contains('orders_of_customer_or_salesperson')));

      // Customers (2) read.
      final customers = _listedIds(
        _catalog(),
        accessFor({...orders, SystemObject.customers: _read}),
      );
      expect(customers, contains('best_sellers_of_customer'));
      expect(customers, isNot(contains('best_sellers_of_salesperson')));
      expect(customers, contains('orders_of_customer_or_salesperson'));

      // Employees (6) read.
      final employees = _listedIds(
        _catalog(),
        accessFor({...orders, SystemObject.employees: _read}),
      );
      expect(employees, contains('best_sellers_of_salesperson'));
      expect(employees, isNot(contains('best_sellers_of_customer')));
      expect(employees, contains('orders_of_customer_or_salesperson'));
    });

    test('a document list follows canOpenDetail', () {
      final pickers = {
        SystemObject.customers: _read,
        SystemObject.employees: _read,
      };
      final without = _listedIds(_catalog(), accessFor(pickers));
      expect(without, isNot(contains('lines_sold')));
      expect(without, isNot(contains('orders_of_customer_or_salesperson')));

      // SalesOrders (7) read.
      final with_ = _listedIds(
        _catalog(),
        accessFor({...pickers, SystemObject.salesOrders: _read}),
      );
      expect(
        with_,
        containsAll(['lines_sold', 'orders_of_customer_or_salesperson']),
      );
    });
  });

  group('groupReports', () {
    test('keeps display order and hides a group with nothing listed', () {
      final all = groupReports(kReadyReports);
      expect(all.keys, ReportGroup.values);

      // No cost and no pickers: Utilidad y más vendidos is empty.
      final catalog = _catalog(without: _costMeasures);
      final access = accessFor({SystemObject.salesOrders: _read});
      final grouped = groupReports(
        kReadyReports.where((r) => r.listed(catalog, access)),
      );
      // Inventario and Clientes y cobranza keep their Explorar reports: the
      // movement, turnover and receivables measures are in this catalog.
      expect(grouped.keys, [
        ReportGroup.ventas,
        ReportGroup.productos,
        ReportGroup.inventario,
        ReportGroup.cobranza,
        // The payments summary, for the same reason (#621).
        ReportGroup.pagos,
        // The six-month Explorar report needs only the measure in the
        // catalog (spec 090).
        ReportGroup.comisiones,
        // The price history needs only its measure in the catalog (091).
        ReportGroup.fiscal,
      ]);
    });

    test('every group has a title', () {
      for (final g in ReportGroup.values) {
        expect(reportGroupTitle(g, _es), isNotEmpty);
      }
    });
  });

  group('matches (FR-020)', () {
    test('a blank query matches every report', () {
      expect(kReadyReports.every((r) => r.matches('  ', _es)), isTrue);
    });

    test('is case- and accent-insensitive and spans groups', () {
      final hits = kReadyReports.where((r) => r.matches('VENDEDOR', _es));
      expect(hits.map((r) => r.group).toSet(), {
        ReportGroup.ventas,
        ReportGroup.productos,
        ReportGroup.utilidad,
      });

      final title = _byId('sales_by_day').title(_es);
      expect(title, contains('í'));
      expect(_byId('sales_by_day').matches('dia', _es), isTrue);
      expect(_byId('sales_by_day').matches('zzz', _es), isFalse);
    });
  });

  group('Inventario (spec 087 research R6, R8)', () {
    const inventory = [
      'stock_valued',
      'stock_reorder',
      'stock_outs',
      'stock_dead',
      'stock_slow',
      'stock_turnover',
      'kardex',
      'movements_summary',
    ];

    Set<String> inventoryListed(
      AccessControlService access, {
      ExploreCatalog? catalog,
    }) =>
        _listedIds(catalog ?? _catalog(), access).intersection({...inventory});

    test('eight reports after Utilidad, in order', () {
      expect(
        ReportGroup.values.indexOf(ReportGroup.inventario),
        ReportGroup.values.indexOf(ReportGroup.utilidad) + 1,
      );
      expect(reportGroupTitle(ReportGroup.inventario, _es), 'Inventario');
      expect(
        groupReports(kReadyReports)[ReportGroup.inventario]!.map((r) {
          return r.id;
        }),
        inventory,
      );
      expect(_byId('kardex').title(_es), 'Kardex');
      expect(_byId('stock_reorder').title(_es), 'Por reabastecer');
    });

    test('a stock report opens Existencias on its view', () {
      final expected = {
        'stock_valued': StockView.all,
        'stock_reorder': StockView.reorder,
        'stock_outs': StockView.stockOut,
        'stock_dead': StockView.dead,
        'stock_slow': StockView.slow,
      };
      for (final MapEntry(key: id, value: view) in expected.entries) {
        final uri = Uri.parse((_byId(id).target as ScreenTarget).location);
        expect(uri.path, stockPath, reason: id);
        expect(
          StockView.fromUrl(uri.queryParameters['show']) ?? StockView.all,
          view,
          reason: id,
        );
        expect(_byId(id).needs, isEmpty);
      }
      expect((_byId('kardex').target as ScreenTarget).location, kardexPath);
    });

    test('the movements summary is documents and units by branch and type, '
        'last month', () {
      final t = _byId('movements_summary').target as ExploreTarget;
      expect(t.template.measures, [
        api.MeasureKey.movementDocuments,
        api.MeasureKey.unitsIn,
        api.MeasureKey.unitsOut,
      ]);
      expect(t.template.dimensions, [
        api.DimensionKey.facility,
        api.DimensionKey.movementType,
      ]);
      expect(t.template.period, const PresetPeriod(PeriodPreset.lastMonth));
    });

    test('turnover is by branch over the last 12 months', () {
      final t = _byId('stock_turnover').target as ExploreTarget;
      // The previous 12 months start before the history (#586).
      expect(t.template.comparison, ExploreComparison.none);
      expect(t.template.measures, [
        api.MeasureKey.turnover,
        api.MeasureKey.daysOfInventory,
      ]);
      expect(t.template.dimensions, [api.DimensionKey.facility]);
      final d = t.definition(DateTime(2026, 12, 17, 15));
      expect(
        d.period,
        CustomPeriod(DateTime(2025, 12, 18), DateTime(2026, 12, 17)),
      );
      expect(
        const DashboardChoice().copyWith(period: d.period).validate(),
        isNull,
      );
    });

    test('an administrator sees all eight', () {
      expect(inventoryListed(_admin), inventory.toSet());
    });

    test('Warehouse stock report (67) only: the four chips, not the valued '
        'stock or the Kardex', () {
      final access = accessFor({SystemObject.warehouseStockReport: _read});
      // Without cost the server's catalog has no turnover.
      final catalog = _catalog(
        without: {api.MeasureKey.turnover, api.MeasureKey.daysOfInventory},
      );
      expect(inventoryListed(access, catalog: catalog), {
        'stock_reorder',
        'stock_outs',
        'stock_dead',
        'stock_slow',
        'movements_summary',
      });
    });

    test('Existencias valorizadas needs cost (37/38/39) as well', () {
      final access = accessFor({
        SystemObject.warehouseStockReport: _read,
        SystemObject.grossProfitsByProduct: _read,
      });
      expect(inventoryListed(access), contains('stock_valued'));
    });

    test('Kardex (32) only: the Kardex', () {
      final access = accessFor({SystemObject.kardex: _read});
      final catalog = _catalog(
        without: {
          api.MeasureKey.turnover,
          api.MeasureKey.daysOfInventory,
          api.MeasureKey.movementDocuments,
          api.MeasureKey.unitsIn,
          api.MeasureKey.unitsOut,
        },
      );
      expect(inventoryListed(access, catalog: catalog), {'kardex'});
    });

    test('no right: none of the screen reports', () {
      final catalog = _catalog(
        without: {
          api.MeasureKey.turnover,
          api.MeasureKey.daysOfInventory,
          api.MeasureKey.movementDocuments,
          api.MeasureKey.unitsIn,
          api.MeasureKey.unitsOut,
        },
      );
      expect(inventoryListed(accessFor({}), catalog: catalog), isEmpty);
    });

    test('a search finds the Inventario reports', () {
      expect(_byId('kardex').matches('kardex', _es), isTrue);
      expect(_byId('stock_reorder').matches('REABASTECER', _es), isTrue);
    });
  });

  group('Clientes y cobranza (spec 088 research R9)', () {
    const cobranza = [
      'receivables_aging',
      'collection_performance',
      'receivables_month_end',
      'credit_collection_by_month',
      'customer_360',
    ];
    const balances = {
      api.MeasureKey.receivable,
      api.MeasureKey.receivableCurrent,
      api.MeasureKey.receivableOverdue,
    };
    const collection = {
      api.MeasureKey.creditSales,
      api.MeasureKey.collectedOnCredit,
      api.MeasureKey.dso,
      api.MeasureKey.cei,
    };

    Set<String> cobranzaListed(
      AccessControlService access, {
      ExploreCatalog? catalog,
    }) => _listedIds(catalog ?? _catalog(), access).intersection({...cobranza});

    test('five reports after Inventario, in order', () {
      expect(ReportGroup.values[4], ReportGroup.cobranza);
      expect(
        reportGroupTitle(ReportGroup.cobranza, _es),
        'Clientes y cobranza',
      );
      expect(
        groupReports(kReadyReports)[ReportGroup.cobranza]!.map((r) => r.id),
        cobranza,
      );
      expect(_byId('customer_360').title(_es), 'Cliente 360');
      expect(_byId('receivables_aging').matches('antiguedad', _es), isTrue);
    });

    test('the two Cuentas por cobrar reports go to its list, no choice', () {
      for (final id in ['receivables_aging', 'collection_performance']) {
        final t = _byId(id).target as ScreenTarget;
        expect(t.location, receivablesPath, reason: id);
        expect(t.locationFor(null), receivablesPath, reason: id);
        expect(t.needs, isEmpty, reason: id);
      }
    });

    test('Cliente 360 asks for the customer and opens its screen', () {
      final t = _byId('customer_360').target as ScreenTarget;
      expect(t.needs, {NeedChoice.customer});
      expect(t.location, analyticsCustomersPath);
      expect(
        t.locationFor((
          customerId: 10135,
          salespersonId: null,
          supplierId: null,
        )),
        customer360Path(10135),
      );
    });

    test('an 087 screen target ignores a choice', () {
      final t = _byId('kardex').target as ScreenTarget;
      expect(
        t.locationFor((customerId: 1, salespersonId: null, supplierId: null)),
        kardexPath,
      );
    });

    test('Cartera al cierre de mes: the balances by customer and range at '
        'the last month-end, top 100 with Otros', () {
      final t = _byId('receivables_month_end').target as ExploreTarget;
      expect(t.template.measures, balances.toList());
      expect(t.template.dimensions, [
        api.DimensionKey.customer,
        api.DimensionKey.agingBucket,
      ]);
      expect(t.template.period, const PresetPeriod(PeriodPreset.lastMonth));
      expect(t.template.top, 100);
      expect(t.template.showOthers, isTrue);
    });

    test('Ventas a crédito y cobranza: the last 12 complete months, by '
        'month', () {
      final t = _byId('credit_collection_by_month').target as ExploreTarget;
      expect(t.template.measures, collection.toList());
      expect(t.template.dimensions, [api.DimensionKey.date]);
      expect(t.template.grain, api.Grain.month);
      // The previous 12 months would fall before the receivables history.
      expect(t.template.comparison, ExploreComparison.none);
      final d = t.definition(DateTime(2026, 12, 18, 15));
      expect(
        d.period,
        CustomPeriod(DateTime(2025, 12, 1), DateTime(2026, 11, 30)),
      );
      // January: the year before.
      expect(
        t.definition(DateTime(2027, 1, 5)).period,
        CustomPeriod(DateTime(2026, 1, 1), DateTime(2026, 12, 31)),
      );
      expect(
        const DashboardChoice().copyWith(period: d.period).validate(),
        isNull,
      );
    });

    test('an administrator sees all five', () {
      expect(cobranzaListed(_admin), cobranza.toSet());
    });

    test('Accounts receivable (18) only: the screen and Explorar reports, '
        'Cliente 360 only with Customers (2) as well', () {
      final receivables = {SystemObject.accountsReceivable: _read};
      expect(cobranzaListed(accessFor(receivables)), {
        'receivables_aging',
        'collection_performance',
        'receivables_month_end',
        'credit_collection_by_month',
      });
      expect(
        cobranzaListed(
          accessFor({...receivables, SystemObject.customers: _read}),
        ),
        contains('customer_360'),
      );
    });

    test(
      'Customer debt report (46) alone does not open Cuentas por cobrar',
      () {
        expect(
          cobranzaListed(
            accessFor({SystemObject.customerDebtReport: _read}),
            catalog: _catalog(without: {...balances, ...collection}),
          ),
          isEmpty,
        );
      },
    );

    test('sales only: Cliente 360, when the user can pick a customer', () {
      // The server's catalog has no receivables measures for this user.
      final catalog = _catalog(without: {...balances, ...collection});
      final sales = {SystemObject.salesByCustomer: _read};
      expect(cobranzaListed(accessFor(sales), catalog: catalog), isEmpty);
      expect(
        cobranzaListed(
          accessFor({...sales, SystemObject.customers: _read}),
          catalog: catalog,
        ),
        {'customer_360'},
      );
    });

    test('Customers (2) alone: no Cliente 360', () {
      expect(
        cobranzaListed(
          accessFor({SystemObject.customers: _read}),
          catalog: _catalog(without: {...balances, ...collection}),
        ),
        isEmpty,
      );
    });

    test(
      'an Explorar preset is hidden when a measure is not in the catalog',
      () {
        final ids = cobranzaListed(
          _admin,
          catalog: _catalog(without: {api.MeasureKey.cei}),
        );
        expect(ids, contains('receivables_month_end'));
        expect(ids, isNot(contains('credit_collection_by_month')));
      },
    );
  });

  group('Pagos recibidos and Descargas (spec 089 research R8)', () {
    const pagos = ['payments_received', 'payments_summary'];
    const all = [...pagos, 'csv_downloads'];

    /// [family] is whether the server's catalog has the payments measures,
    /// which it sends only to a holder of the payments family.
    Set<String> listed(AccessControlService access, {bool family = false}) =>
        _listedIds(
          _catalog(
            without: family
                ? const {}
                : const {api.MeasureKey.collected, api.MeasureKey.payments},
          ),
          access,
        ).intersection({...all});

    test('two groups after Clientes y cobranza, in order', () {
      expect(ReportGroup.values.sublist(5, 7), [
        ReportGroup.pagos,
        ReportGroup.descargas,
      ]);
      expect(reportGroupTitle(ReportGroup.pagos, _es), 'Pagos recibidos');
      expect(reportGroupTitle(ReportGroup.descargas, _es), 'Descargas');
      final grouped = groupReports(kReadyReports);
      expect(grouped[ReportGroup.pagos]!.map((r) => r.id), pagos);
      expect(grouped[ReportGroup.descargas]!.map((r) => r.id), [
        'csv_downloads',
      ]);
      expect(_byId('payments_summary').title(_es), startsWith('Resumen por'));
      expect(
        _byId('csv_downloads').title(_es),
        'Ventas, pagos y compras en CSV',
      );
    });

    test('Pagos opens the last complete month; in January, the previous '
        'December', () {
      final t = _byId('payments_received').target as ScreenTarget;
      expect(t.location, '/sales/payments');
      expect(
        t.locationOn(DateTime(2026, 12, 18, 15)),
        '/sales/payments?date-from=2026-11-01&date-to=2026-11-30',
      );
      expect(
        t.locationOn(DateTime(2027, 1, 5)),
        '/sales/payments?date-from=2026-12-01&date-to=2026-12-31',
      );
      expect(
        paymentsLastMonthLocation(DateTime(2027, 1, 5)),
        t.locationOn(DateTime(2027, 1, 5)),
      );
    });

    test('the summary is Cobrado by method and branch in Explorar, for the '
        'last complete month (#621)', () {
      final t = (_byId('payments_summary').target as ExploreTarget).template;
      expect(t.period, const PresetPeriod(PeriodPreset.lastMonth));
      expect(t.measures, [api.MeasureKey.collected, api.MeasureKey.payments]);
      expect(t.dimensions, [
        api.DimensionKey.paymentMethod,
        api.DimensionKey.facility,
      ]);
    });

    test('Descargas has no period of its own and takes no choice', () {
      final t = _byId('csv_downloads').target as ScreenTarget;
      expect(t.location, '/analytics/downloads');
      expect(t.locationOn(DateTime(2026, 12, 18)), '/analytics/downloads');
      expect(t.needs, isEmpty);
    });

    test('an administrator sees all three', () {
      expect(listed(_admin, family: true), all.toSet());
    });

    test('CustomerPayments (8) only: Pagos recibidos, not the summary', () {
      expect(listed(accessFor({SystemObject.customerPayments: _read})), {
        'payments_received',
      });
    });

    test('8 with a payments-family object (33): both Pagos entries', () {
      expect(
        listed(
          accessFor({
            SystemObject.customerPayments: _read,
            SystemObject.receivedPayments: _read,
          }),
          family: true,
        ),
        pagos.toSet(),
      );
    });

    test('the family without 8: the summary, not Pagos', () {
      expect(
        listed(accessFor({SystemObject.receivedPayments: _read}), family: true),
        {'payments_summary'},
      );
    });

    test('CSV downloads (113) only: just Descargas', () {
      expect(listed(accessFor({SystemObject.downloadCSVFiles: _read})), {
        'csv_downloads',
      });
    });

    test('no right: none, and the groups are absent', () {
      final access = accessFor({});
      expect(listed(access), isEmpty);
      final grouped = groupReports(
        kReadyReports.where(
          (r) => r.listed(
            _catalog(
              without: const {
                api.MeasureKey.collected,
                api.MeasureKey.payments,
              },
            ),
            access,
          ),
        ),
      );
      expect(grouped.keys, isNot(contains(ReportGroup.pagos)));
      expect(grouped.keys, isNot(contains(ReportGroup.descargas)));
    });

    test('a search finds them', () {
      expect(_byId('csv_downloads').matches('csv', _es), isTrue);
      expect(_byId('payments_summary').matches('forma de pago', _es), isTrue);
    });
  });

  group('Comisiones (spec 090 research R11)', () {
    const ids = [
      'commissions_by_agent',
      'commissions_by_label',
      'commissions_by_participation',
      'commissions_last_six',
    ];

    Set<String> listed(AccessControlService access) =>
        _listedIds(_catalog(), access).intersection({...ids});

    test('a group after Descargas with its four entries, in order', () {
      expect(
        ReportGroup.values[ReportGroup.values.length - 2],
        ReportGroup.comisiones,
      );
      expect(reportGroupTitle(ReportGroup.comisiones, _es), 'Comisiones');
      final grouped = groupReports(kReadyReports);
      expect(grouped[ReportGroup.comisiones]!.map((r) => r.id), ids);
      expect(_byId(ids[0]).title(_es), 'Comisiones del mes por agente');
      expect(_byId(ids[3]).title(_es), 'Comisiones de los últimos 6 meses');
      expect(_byId(ids[0]).title(_en), isNot(ids[0]));
    });

    test('the month entries open the last complete month; in January, '
        'the previous December', () {
      final base = '/commissions';
      for (final (id, query) in [
        (ids[0], ''),
        (ids[1], '?group=label'),
        (ids[2], '?group=participation'),
      ]) {
        final t = _byId(id).target as ScreenTarget;
        expect(t.location, base, reason: id);
        expect(t.needs, isEmpty, reason: id);
        expect(
          t.locationOn(DateTime(2026, 12, 19)),
          '$base/2026/11$query',
          reason: id,
        );
        expect(
          t.locationOn(DateTime(2027, 1, 5)),
          '$base/2026/12$query',
          reason: id,
        );
      }
    });

    test('the path is the Comisiones screen\'s', () {
      final t = _byId(ids[0]).target as ScreenTarget;
      expect(t.location, commissionsPath);
    });

    test('the six months open Explorar: commission by month, no '
        'comparison, the last 6 whole months', () {
      final t = _byId(ids[3]).target as ExploreTarget;
      expect(t.template.measures, [api.MeasureKey.commission]);
      expect(t.template.dimensions, [api.DimensionKey.date]);
      expect(t.template.grain, api.Grain.month);
      expect(t.template.comparison, ExploreComparison.none);
      final d = t.definition(DateTime(2027, 1, 5));
      expect(
        d.period,
        CustomPeriod(DateTime(2026, 7, 1), DateTime(2026, 12, 31)),
      );
    });

    test('an administrator sees all four', () {
      expect(listed(_admin), ids.toSet());
    });

    test('Commissions (112) read alone sees all four, with the measure in '
        'the catalog', () {
      expect(
        listed(accessFor({SystemObject.commissionsBySalesPerson: _read})),
        {ids[0], ids[1], ids[2], ids[3]},
      );
    });

    test('without 112 the screens are absent; the Explorar entry follows '
        'the catalog', () {
      final access = accessFor({SystemObject.salesOrders: _read});
      expect(
        _listedIds(_catalog(), access).intersection({ids[0], ids[1], ids[2]}),
        isEmpty,
      );
      expect(
        _listedIds(
          _catalog(without: {api.MeasureKey.commission}),
          _admin,
        ).intersection({...ids}),
        {ids[0], ids[1], ids[2]},
      );
    });

    test('an agent without 112 sees no screen entry; without the measure '
        'in their catalog, no Explorar entry and no group', () {
      final access = accessFor({}, readsOwnCommissionsOnly: true);
      expect(
        _listedIds(_catalog(), access).intersection({ids[0], ids[1], ids[2]}),
        isEmpty,
      );
      // Reportes itself is not theirs (the router sends them home); even
      // so the entry follows the catalog the server gave them.
      final shown = kReadyReports.where(
        (r) => r.listed(_catalog(without: {api.MeasureKey.commission}), access),
      );
      expect(groupReports(shown).keys, isNot(contains(ReportGroup.comisiones)));
    });

    test('a search finds them', () {
      expect(_byId(ids[1]).matches('etiqueta', _es), isTrue);
      expect(_byId(ids[3]).matches('6 meses', _es), isTrue);
    });
  });

  group('Fiscal y proveedores (spec 091)', () {
    const id = 'products_by_supplier';

    test('a group after Comisiones, with its title', () {
      expect(ReportGroup.values.last, ReportGroup.fiscal);
      expect(reportGroupTitle(ReportGroup.fiscal, _es), 'Fiscal y proveedores');
      expect(_byId(id).group, ReportGroup.fiscal);
      expect(_byId(id).title(_es), 'Productos por proveedor');
      expect(_byId(id).title(_en), isNot(id));
    });

    test('Productos por proveedor asks for a supplier and opens the '
        'Products list filtered by it', () {
      final t = _byId(id).target as ScreenTarget;
      expect(t.needs, {NeedChoice.supplier});
      expect(t.location, '/products');
      expect(
        t.locationFor((customerId: null, salespersonId: null, supplierId: 86)),
        '/products?supplier=86',
      );
    });

    test('listed with Products (0) and 20 or 75, and Suppliers (3) for the '
        'picker', () {
      Set<String> listed(Map<SystemObject, int> grants) =>
          _listedIds(_catalog(), accessFor(grants)).intersection({id});

      const base = {SystemObject.products: read, SystemObject.suppliers: read};
      expect(listed({...base, SystemObject.purchasesOrders: read}), {id});
      expect(listed({...base, SystemObject.productsBySupplierReport: read}), {
        id,
      });
      // Each missing piece hides it.
      expect(listed({...base}), isEmpty);
      expect(
        listed({
          SystemObject.suppliers: read,
          SystemObject.purchasesOrders: read,
        }),
        isEmpty,
      );
      expect(
        listed({
          SystemObject.products: read,
          SystemObject.purchasesOrders: read,
        }),
        isEmpty,
        reason: 'the supplier picker needs Suppliers (3)',
      );
    });

    test('the group holds six entries, the five new ones before Productos por '
        'proveedor, each with a title in both locales', () {
      final ids = [
        for (final r in kReadyReports)
          if (r.group == ReportGroup.fiscal) r.id,
      ];
      expect(ids, [
        'fiscal_month',
        'fiscal_documents',
        'uninvoiced_sales',
        'purchases_by_supplier',
        'purchase_price_history',
        'products_by_supplier',
      ]);
      for (final i in ids) {
        expect(_byId(i).title(_es), isNot(i));
        expect(_byId(i).title(_en), isNot(i));
      }
    });

    test('targets: the page, two drill-downs, Compras by supplier and the '
        'price history in Explorar', () {
      expect(
        (_byId('fiscal_month').target as ScreenTarget).location,
        '/analytics/fiscal',
      );
      expect(
        (_byId('fiscal_documents').target as DocumentTarget).kind,
        api.DetailKind.invoices,
      );
      expect(
        (_byId('uninvoiced_sales').target as DocumentTarget).kind,
        api.DetailKind.uninvoicedLines,
      );
      expect(
        (_byId('purchases_by_supplier').target as ScreenTarget).location,
        '/analytics/fiscal?group=supplier',
      );
      final t = _byId('purchase_price_history').target as ExploreTarget;
      expect(t.template.measures, [api.MeasureKey.averagePurchasePrice]);
      expect(t.template.dimensions, [
        api.DimensionKey.product,
        api.DimensionKey.date,
      ]);
      expect(t.template.top, 50);
      expect(t.lastMonths, 12);
      expect(t.completeMonths, isTrue);
    });

    test('each entry is listed by its own rights', () {
      Set<String> listed(Map<SystemObject, int> g) =>
          _listedIds(
            _catalog(without: {api.MeasureKey.averagePurchasePrice}),
            accessFor(g),
          ).intersection({
            'fiscal_month',
            'fiscal_documents',
            'uninvoiced_sales',
            'purchases_by_supplier',
          });

      // 48 opens the fiscal family but not the invoices' detail (23).
      expect(listed({SystemObject.fiscalDocumentsReport: read}), {
        'fiscal_month',
      });
      // The price history follows the server's catalog (the purchases
      // measures), not a right named here.
      expect(listed({SystemObject.fiscalDocuments: read}), {
        'fiscal_month',
        'fiscal_documents',
      });
      expect(listed({SystemObject.purchasesOrders: read}), {
        'purchases_by_supplier',
      });
      expect(listed({}), isEmpty);
      expect(
        _listedIds(_catalog(), _admin).containsAll({
          'fiscal_month',
          'fiscal_documents',
          'uninvoiced_sales',
          'purchases_by_supplier',
          'purchase_price_history',
        }),
        isTrue,
      );
    });

    test('the group is left out when its only report is not listed', () {
      final access = accessFor({SystemObject.customers: read});
      final catalog = _catalog(without: {api.MeasureKey.averagePurchasePrice});
      final grouped = groupReports([
        for (final r in kReadyReports)
          if (r.listed(catalog, access)) r,
      ]);
      expect(grouped.keys, isNot(contains(ReportGroup.fiscal)));
    });
  });
}
