import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/analytics/domain/measure_detail.dart';

import '../accounts/accounts_test_access.dart';

final _today = DateTime(2026, 12, 16);
final _admin = accessFor({}, administrator: true);

ExploreRow _row({String value = '7'}) => ExploreRow(
  keys: [
    RowKey(dimension: api.DimensionKey.salesperson, value: value, label: 'Ana'),
  ],
  drill: [
    api.AnalyticsFilter(
      (b) => b
        ..dimension = api.DimensionKey.salesperson
        ..values.replace([value]),
    ),
  ],
);

ExploreDefinition _def(
  List<api.MeasureKey> measures, {
  List<api.DimensionKey> dimensions = const [api.DimensionKey.salesperson],
  int? facility,
  bool vatIncluded = false,
}) => ExploreDefinition(
  measures: measures,
  dimensions: dimensions,
  facility: facility,
  vatIncluded: vatIncluded,
);

void main() {
  test('every mapped measure opens its kind and flag', () {
    final expected = <api.MeasureKey, (api.DetailKind, api.DetailFlag?)>{
      api.MeasureKey.grossSales: (api.DetailKind.lines, null),
      api.MeasureKey.discounts: (api.DetailKind.lines, null),
      api.MeasureKey.unitsSold: (api.DetailKind.lines, null),
      api.MeasureKey.orders: (api.DetailKind.orders, null),
      api.MeasureKey.netSales: (api.DetailKind.orders, null),
      api.MeasureKey.costedNetSales: (api.DetailKind.orders, null),
      api.MeasureKey.costOfSales: (api.DetailKind.orders, null),
      api.MeasureKey.grossMargin: (api.DetailKind.orders, null),
      api.MeasureKey.marginPct: (api.DetailKind.orders, null),
      api.MeasureKey.averageTicket: (api.DetailKind.orders, null),
      api.MeasureKey.refunds: (api.DetailKind.refunds, null),
      api.MeasureKey.unitsRefunded: (api.DetailKind.refunds, null),
      api.MeasureKey.onHand: (api.DetailKind.stock, null),
      api.MeasureKey.available: (api.DetailKind.stock, null),
      api.MeasureKey.stockValue: (api.DetailKind.stock, null),
      api.MeasureKey.suggestedQuantity: (api.DetailKind.stock, null),
      api.MeasureKey.uncostedQuantity: (
        api.DetailKind.stock,
        api.DetailFlag.uncosted,
      ),
      api.MeasureKey.unitsIn: (api.DetailKind.movements, null),
      api.MeasureKey.unitsOut: (api.DetailKind.movements, null),
      api.MeasureKey.movementDocuments: (api.DetailKind.movements, null),
      api.MeasureKey.deadStockQuantity: (
        api.DetailKind.stock,
        api.DetailFlag.dead,
      ),
      api.MeasureKey.deadStockValue: (
        api.DetailKind.stock,
        api.DetailFlag.dead,
      ),
      api.MeasureKey.slowStockQuantity: (
        api.DetailKind.stock,
        api.DetailFlag.slow,
      ),
      api.MeasureKey.slowStockValue: (
        api.DetailKind.stock,
        api.DetailFlag.slow,
      ),
      api.MeasureKey.receivable: (api.DetailKind.receivables, null),
      api.MeasureKey.receivableOverdue: (
        api.DetailKind.receivables,
        api.DetailFlag.overdue,
      ),
      api.MeasureKey.receivableCurrent: (api.DetailKind.receivables, null),
      api.MeasureKey.openOrders: (api.DetailKind.receivables, null),
      // Spec 089 research R4.
      api.MeasureKey.collected: (
        api.DetailKind.payments,
        api.DetailFlag.collected,
      ),
      api.MeasureKey.payments: (
        api.DetailKind.payments,
        api.DetailFlag.collected,
      ),
      api.MeasureKey.refundsPaidOut: (
        api.DetailKind.payments,
        api.DetailFlag.paidOut,
      ),
      api.MeasureKey.storeCreditIssued: (
        api.DetailKind.payments,
        api.DetailFlag.storeCredit,
      ),
      // Spec 090 research R8.
      api.MeasureKey.commission: (api.DetailKind.commissionLines, null),
      api.MeasureKey.commissionBase: (api.DetailKind.commissionLines, null),
      api.MeasureKey.commissionLines: (api.DetailKind.commissionLines, null),
      // Spec 091 research R9.
      api.MeasureKey.invoiced: (api.DetailKind.invoices, null),
      api.MeasureKey.invoices: (api.DetailKind.invoices, null),
      api.MeasureKey.outputVat: (api.DetailKind.invoices, null),
      api.MeasureKey.paymentReceipts: (api.DetailKind.invoices, null),
      api.MeasureKey.uninvoicedSales: (api.DetailKind.uninvoicedLines, null),
      api.MeasureKey.purchases: (api.DetailKind.purchases, null),
      api.MeasureKey.purchaseQuantity: (api.DetailKind.purchases, null),
      api.MeasureKey.receivedQuantity: (api.DetailKind.purchases, null),
      api.MeasureKey.purchaseOrders: (api.DetailKind.purchases, null),
    };
    expect(kMeasureDetail.keys.toSet(), expected.keys.toSet());
    for (final e in expected.entries) {
      final t = cellTarget(_row(), e.key, _def([e.key]), _admin, today: _today);
      expect(t?.kind, e.value.$1, reason: e.key.name);
      expect(t?.flag, e.value.$2, reason: e.key.name);
    }
  });

  group('fiscal and purchases measures (spec 091 research R9)', () {
    final fiscalRow = ExploreRow(
      keys: [
        RowKey(
          dimension: api.DimensionKey.issuer,
          value: 'DRA2110148A1',
          label: 'DRA2110148A1',
        ),
      ],
      drill: [
        api.AnalyticsFilter(
          (b) => b
            ..dimension = api.DimensionKey.issuer
            ..values.replace(['DRA2110148A1']),
        ),
      ],
    );

    DetailQuery? target(api.MeasureKey m, {Map<SystemObject, int>? grants}) =>
        cellTarget(
          fiscalRow,
          m,
          _def([m], dimensions: [api.DimensionKey.issuer]),
          grants == null ? _admin : accessFor(grants),
          today: _today,
        );

    test('the reconciling measures say so; purchase orders do not', () {
      for (final m in [
        api.MeasureKey.invoiced,
        api.MeasureKey.invoices,
        api.MeasureKey.outputVat,
        api.MeasureKey.paymentReceipts,
        api.MeasureKey.uninvoicedSales,
        api.MeasureKey.purchases,
        api.MeasureKey.purchaseQuantity,
        api.MeasureKey.receivedQuantity,
      ]) {
        expect(kMeasureDetail[m]!.reconciles, isTrue, reason: m.name);
      }
      expect(
        kMeasureDetail[api.MeasureKey.purchaseOrders]!.reconciles,
        isFalse,
      );
    });

    test('receipts add the receipt type to the row\'s own filters', () {
      final t = target(api.MeasureKey.paymentReceipts)!;
      expect(t.filters, [
        (dimension: api.DimensionKey.issuer, value: 'DRA2110148A1'),
        (dimension: api.DimensionKey.documentType, value: 'payment_receipt'),
      ]);
      expect(target(api.MeasureKey.invoiced)!.filters, [
        (dimension: api.DimensionKey.issuer, value: 'DRA2110148A1'),
      ]);
    });

    test('ratios, averages and standalone_invoiced stay inert', () {
      for (final m in [
        api.MeasureKey.invoiceCoverage,
        api.MeasureKey.invoicingLag,
        api.MeasureKey.standaloneInvoiced,
        api.MeasureKey.averagePurchasePrice,
        api.MeasureKey.averageSalePrice,
        api.MeasureKey.purchaseSaleSpreadPct,
      ]) {
        expect(kMeasureDetail.containsKey(m), isFalse, reason: m.name);
        expect(target(m), isNull, reason: m.name);
      }
    });

    test('each cell needs the right of its kind', () {
      expect(
        target(
          api.MeasureKey.invoiced,
          grants: {SystemObject.fiscalDocumentsReport: read},
        ),
        isNull,
      );
      expect(
        target(
          api.MeasureKey.invoiced,
          grants: {SystemObject.fiscalDocuments: read},
        ),
        isNotNull,
      );
      expect(
        target(
          api.MeasureKey.uninvoicedSales,
          grants: {SystemObject.fiscalDocuments: read},
        ),
        isNull,
      );
      expect(
        target(
          api.MeasureKey.uninvoicedSales,
          grants: {SystemObject.salesOrders: read},
        ),
        isNotNull,
      );
      expect(
        target(
          api.MeasureKey.purchases,
          grants: {SystemObject.productsBySupplierReport: read},
        ),
        isNull,
      );
      expect(
        target(
          api.MeasureKey.purchases,
          grants: {SystemObject.purchasesOrders: read},
        ),
        isNotNull,
      );
      expect(target(api.MeasureKey.invoiced, grants: {}), isNull);
    });
  });

  test('a line-level dimension switches orders to lines', () {
    for (final d in [
      api.DimensionKey.product,
      api.DimensionKey.brand,
      api.DimensionKey.model,
      api.DimensionKey.label,
    ]) {
      final def = _def(
        [api.MeasureKey.netSales, api.MeasureKey.refunds],
        dimensions: [d],
      );
      expect(
        cellTarget(
          _row(),
          api.MeasureKey.netSales,
          def,
          _admin,
          today: _today,
        )!.kind,
        api.DetailKind.lines,
      );
      expect(
        cellTarget(
          _row(),
          api.MeasureKey.refunds,
          def,
          _admin,
          today: _today,
        )!.kind,
        api.DetailKind.refunds,
      );
    }
  });

  group('inventory measures (spec 087 research R7)', () {
    test('units in and out reconcile with the movements; documents do not', () {
      expect(kMeasureDetail[api.MeasureKey.unitsIn]!.reconciles, isTrue);
      expect(kMeasureDetail[api.MeasureKey.unitsOut]!.reconciles, isTrue);
      expect(
        kMeasureDetail[api.MeasureKey.movementDocuments]!.reconciles,
        isFalse,
      );
      for (final m in [
        api.MeasureKey.deadStockQuantity,
        api.MeasureKey.deadStockValue,
        api.MeasureKey.slowStockQuantity,
        api.MeasureKey.slowStockValue,
      ]) {
        expect(kMeasureDetail[m]!.reconciles, isTrue, reason: m.name);
      }
    });

    test('a product dimension keeps movements (no line-level kind)', () {
      final t = cellTarget(
        _row(),
        api.MeasureKey.unitsIn,
        _def([api.MeasureKey.unitsIn], dimensions: [api.DimensionKey.product]),
        _admin,
        today: _today,
      );
      expect(t?.kind, api.DetailKind.movements);
    });

    test('movement cells need Kardex (32) or Store movements (99) read', () {
      final def = _def([api.MeasureKey.unitsIn, api.MeasureKey.unitsOut]);
      DetailQuery? target(Map<SystemObject, int> grants) => cellTarget(
        _row(),
        api.MeasureKey.unitsIn,
        def,
        accessFor(grants),
        today: _today,
      );
      expect(target({SystemObject.warehouseStockReport: read}), isNull);
      expect(target({SystemObject.kardex: read}), isNotNull);
      expect(target({SystemObject.storeMovementsSummary: read}), isNotNull);
      // Every mapped measure agrees, so the whole row opens.
      expect(
        rowTarget(
          _row(),
          def,
          accessFor({SystemObject.kardex: read}),
          today: _today,
        )?.kind,
        api.DetailKind.movements,
      );
    });

    test('a dead or slow cell needs no right beyond the family', () {
      final t = cellTarget(
        _row(),
        api.MeasureKey.slowStockValue,
        _def([api.MeasureKey.slowStockValue]),
        accessFor({}),
        today: _today,
      );
      expect(t?.kind, api.DetailKind.stock);
      expect(t?.flag, api.DetailFlag.slow);
    });
  });

  group('receivables measures (spec 088 research R6)', () {
    const balances = [
      api.MeasureKey.receivable,
      api.MeasureKey.receivableOverdue,
      api.MeasureKey.receivableCurrent,
    ];

    ExploreRow agentRow(String value) => ExploreRow(
      keys: [
        RowKey(
          dimension: api.DimensionKey.salesAgent,
          value: value.isEmpty ? null : value,
          label: value.isEmpty ? '(none)' : 'Ana',
        ),
      ],
      drill: [
        api.AnalyticsFilter(
          (b) => b
            ..dimension = api.DimensionKey.salesAgent
            ..values.replace([value]),
        ),
      ],
    );

    ExploreRow rangeRow(String value) => ExploreRow(
      keys: [
        RowKey(
          dimension: api.DimensionKey.agingBucket,
          value: value,
          label: value,
        ),
      ],
      drill: [
        api.AnalyticsFilter(
          (b) => b
            ..dimension = api.DimensionKey.agingBucket
            ..values.replace([value]),
        ),
      ],
    );

    DetailQuery? target(
      ExploreRow row,
      api.MeasureKey m, {
      List<api.DimensionKey> dimensions = const [api.DimensionKey.salesAgent],
      AccessControlService? access,
    }) => cellTarget(
      row,
      m,
      _def([m], dimensions: dimensions),
      access ?? _admin,
      today: _today,
    );

    test('the balances reconcile; open orders, a count, does not', () {
      for (final m in balances) {
        expect(kMeasureDetail[m]!.reconciles, isTrue, reason: m.name);
      }
      expect(kMeasureDetail[api.MeasureKey.openOrders]!.reconciles, isFalse);
    });

    test('Vencido carries the overdue flag and the row filter', () {
      final t = target(agentRow('12'), api.MeasureKey.receivableOverdue)!;
      expect(t.kind, api.DetailKind.receivables);
      expect(t.flag, api.DetailFlag.overdue);
      expect(t.filters, [
        (dimension: api.DimensionKey.salesAgent, value: '12'),
      ]);
    });

    test('Al corriente adds aging_bucket=current to the row filter', () {
      final t = target(agentRow('12'), api.MeasureKey.receivableCurrent)!;
      expect(t.flag, isNull);
      expect(t.filters, [
        (dimension: api.DimensionKey.salesAgent, value: '12'),
        (dimension: api.DimensionKey.agingBucket, value: 'current'),
      ]);
      final whole = target(agentRow('12'), api.MeasureKey.receivable)!;
      expect(whole.filters, [
        (dimension: api.DimensionKey.salesAgent, value: '12'),
      ]);
    });

    test('in a range row, Al corriente opens only the current row, once', () {
      const ranges = [api.DimensionKey.agingBucket];
      final current = target(
        rangeRow('current'),
        api.MeasureKey.receivableCurrent,
        dimensions: ranges,
      )!;
      expect(current.filters, [
        (dimension: api.DimensionKey.agingBucket, value: 'current'),
      ]);
      expect(
        target(
          rangeRow('31-60'),
          api.MeasureKey.receivableCurrent,
          dimensions: ranges,
        ),
        isNull,
      );
      expect(
        target(
          rangeRow('31-60'),
          api.MeasureKey.receivable,
          dimensions: ranges,
        )?.filters,
        [(dimension: api.DimensionKey.agingBucket, value: '31-60')],
      );
    });

    test('the "(none)" agent row (drill [""]) lists the receivables '
        'without an agent (mbe-api#388)', () {
      for (final m in [...balances, api.MeasureKey.openOrders]) {
        expect(
          target(agentRow(''), m)?.filters,
          contains((dimension: api.DimensionKey.salesAgent, value: '')),
          reason: m.name,
        );
      }
      final t = rowTarget(
        agentRow(''),
        _def(
          [api.MeasureKey.receivable],
          dimensions: const [api.DimensionKey.salesAgent],
        ),
        _admin,
        today: _today,
      )!;
      // The empty value survives the address.
      expect(DetailQuery.fromUri(t.toUri('/x'))!.filters, t.filters);
    });

    test('the flow measures stay unmapped', () {
      for (final m in [
        api.MeasureKey.creditSales,
        api.MeasureKey.collectedOnCredit,
        api.MeasureKey.dueInPeriod,
        api.MeasureKey.dueCollected,
        api.MeasureKey.dso,
        api.MeasureKey.cei,
        api.MeasureKey.creditLimit,
        api.MeasureKey.creditUtilization,
      ]) {
        expect(kMeasureDetail.containsKey(m), isFalse, reason: m.name);
        expect(target(agentRow('12'), m), isNull, reason: m.name);
      }
    });

    test('a cell needs SalesOrders (7) and Accounts receivable (18) or '
        'Customer debt report (46) read', () {
      DetailQuery? withGrants(Map<SystemObject, int> grants) => target(
        agentRow('12'),
        api.MeasureKey.receivable,
        access: accessFor(grants),
      );
      expect(withGrants({SystemObject.accountsReceivable: read}), isNull);
      expect(withGrants({SystemObject.salesOrders: read}), isNull);
      expect(
        withGrants({
          SystemObject.salesOrders: read,
          SystemObject.accountsReceivable: read,
        }),
        isNotNull,
      );
      expect(
        withGrants({
          SystemObject.salesOrders: read,
          SystemObject.customerDebtReport: read,
        }),
        isNotNull,
      );
    });
  });

  test('an unmapped measure has no target', () {
    for (final m in [api.MeasureKey.creditSales, api.MeasureKey.payable]) {
      expect(cellTarget(_row(), m, _def([m]), _admin, today: _today), isNull);
    }
  });

  test('Otros and Total rows never open', () {
    final def = _def([api.MeasureKey.grossSales]);
    expect(
      cellTarget(
        const ExploreRow(),
        api.MeasureKey.grossSales,
        def,
        _admin,
        today: _today,
      ),
      isNull,
    );
    expect(rowTarget(const ExploreRow(), def, _admin, today: _today), isNull);
  });

  test('without the document right there is no target', () {
    final def = _def([api.MeasureKey.netSales, api.MeasureKey.refunds]);
    final none = accessFor({});
    expect(
      cellTarget(_row(), api.MeasureKey.netSales, def, none, today: _today),
      isNull,
    );
    final ordersOnly = accessFor({SystemObject.salesOrders: read});
    expect(
      cellTarget(
        _row(),
        api.MeasureKey.netSales,
        def,
        ordersOnly,
        today: _today,
      ),
      isNotNull,
    );
    expect(
      cellTarget(
        _row(),
        api.MeasureKey.refunds,
        def,
        ordersOnly,
        today: _today,
      ),
      isNull,
    );
    expect(rowTarget(_row(), def, ordersOnly, today: _today), isNull);
    expect(
      cellTarget(
        _row(),
        api.MeasureKey.onHand,
        _def([api.MeasureKey.onHand]),
        none,
        today: _today,
      ),
      isNotNull,
    );
  });

  test('the row opens only when all mapped cells agree', () {
    expect(
      rowTarget(
        _row(),
        _def([api.MeasureKey.netSales, api.MeasureKey.orders]),
        _admin,
        today: _today,
      )?.kind,
      api.DetailKind.orders,
    );
    expect(
      rowTarget(
        _row(),
        _def([api.MeasureKey.netSales, api.MeasureKey.grossSales]),
        _admin,
        today: _today,
      ),
      isNull,
    );
    // Unmapped measures do not disagree.
    expect(
      rowTarget(
        _row(),
        _def([api.MeasureKey.netSales, api.MeasureKey.creditSales]),
        _admin,
        today: _today,
      ),
      isNotNull,
    );
    // Nothing mapped: nothing to open.
    expect(
      rowTarget(
        _row(),
        _def([api.MeasureKey.creditSales]),
        _admin,
        today: _today,
      ),
      isNull,
    );
    // The same kind with different flags disagrees.
    expect(
      rowTarget(
        _row(),
        _def([api.MeasureKey.onHand, api.MeasureKey.uncostedQuantity]),
        _admin,
        today: _today,
      ),
      isNull,
    );
  });

  test('the row filters, period, facility and VAT are carried', () {
    final t = cellTarget(
      _row(value: '9'),
      api.MeasureKey.netSales,
      _def([api.MeasureKey.netSales], facility: 3, vatIncluded: true),
      _admin,
      today: _today,
    )!;
    expect(t.filters, [(dimension: api.DimensionKey.salesperson, value: '9')]);
    expect(t.start, DateTime(2026, 12, 1));
    expect(t.end, _today);
    expect(t.facilityId, 3);
    expect(t.vat, api.VatTreatment.included);
    expect(t.alertKey, isNull);
  });

  group('a date row opens its own dates, with no date filter', () {
    DetailQuery target(String date, api.Grain grain, CustomPeriod period) =>
        cellTarget(
          ExploreRow(
            keys: [
              RowKey(
                dimension: api.DimensionKey.date,
                value: date,
                label: date,
              ),
            ],
            drill: [
              api.AnalyticsFilter(
                (b) => b
                  ..dimension = api.DimensionKey.date
                  ..values.replace([date]),
              ),
            ],
          ),
          api.MeasureKey.netSales,
          ExploreDefinition(
            measures: const [api.MeasureKey.netSales],
            dimensions: const [api.DimensionKey.date],
            period: period,
          ),
          _admin,
          today: _today,
          grain: grain,
        )!;
    final period = CustomPeriod(DateTime(2026, 10, 15), DateTime(2026, 11, 20));

    test('each grain, by the server\'s grain', () {
      for (final (grain, date, start, end) in [
        (api.Grain.day, '2026-11-03', DateTime(2026, 11, 3), null),
        (
          api.Grain.week,
          '2026-10-26',
          DateTime(2026, 10, 26),
          DateTime(2026, 11, 1),
        ),
      ]) {
        final t = target(date, grain, period);
        expect((t.start, t.end), (start, end ?? start), reason: grain.name);
        expect(t.filters, isEmpty);
      }
    });

    test('a month, quarter or year is cut to the chosen period', () {
      final october = target('2026-10-01', api.Grain.month, period);
      expect(
        (october.start, october.end),
        (DateTime(2026, 10, 15), DateTime(2026, 10, 31)),
      );
      final november = target('2026-11-01', api.Grain.month, period);
      expect(
        (november.start, november.end),
        (DateTime(2026, 11, 1), DateTime(2026, 11, 20)),
      );
      final wide = CustomPeriod(DateTime(2025, 1, 1), DateTime(2026, 12, 16));
      final quarter = target('2026-07-01', api.Grain.quarter, wide);
      expect(
        (quarter.start, quarter.end),
        (DateTime(2026, 7, 1), DateTime(2026, 9, 30)),
      );
      final year = target('2025-01-01', api.Grain.year, wide);
      expect(
        (year.start, year.end),
        (DateTime(2025, 1, 1), DateTime(2025, 12, 31)),
      );
    });
  });

  test('a custom period is carried as is', () {
    final def = ExploreDefinition(
      measures: const [api.MeasureKey.grossSales],
      dimensions: const [api.DimensionKey.salesperson],
      period: CustomPeriod(DateTime(2026, 1, 5), DateTime(2026, 2, 6)),
    );
    final t = cellTarget(
      _row(),
      api.MeasureKey.grossSales,
      def,
      _admin,
      today: _today,
    )!;
    expect((t.start, t.end), (DateTime(2026, 1, 5), DateTime(2026, 2, 6)));
  });

  group('the commission measures (spec 090 research R8)', () {
    final commissions = accessFor({SystemObject.commissionsBySalesPerson: 2});

    ExploreRow labelRow(String value) => ExploreRow(
      keys: [
        RowKey(
          dimension: api.DimensionKey.label,
          value: value.isEmpty ? null : value,
          label: value.isEmpty ? '(none)' : 'Premium',
        ),
      ],
      drill: [
        api.AnalyticsFilter(
          (b) => b
            ..dimension = api.DimensionKey.label
            ..values.replace([value]),
        ),
      ],
    );

    test('a 112 holder opens the lines of a label row, filter and all', () {
      final t = cellTarget(
        labelRow('3'),
        api.MeasureKey.commission,
        _def([api.MeasureKey.commission], dimensions: [api.DimensionKey.label]),
        commissions,
        today: _today,
      );
      expect(t?.kind, api.DetailKind.commissionLines);
      expect(t?.filters, [(dimension: api.DimensionKey.label, value: '3')]);
    });

    test('the (none) label row stays inert', () {
      final t = cellTarget(
        labelRow(''),
        api.MeasureKey.commission,
        _def([api.MeasureKey.commission], dimensions: [api.DimensionKey.label]),
        commissions,
        today: _today,
      );
      expect(t, isNull);
    });

    test('without 112 and without the own-commissions flag, no tap', () {
      final t = cellTarget(
        labelRow('3'),
        api.MeasureKey.commissionBase,
        _def([api.MeasureKey.commissionBase]),
        accessFor({SystemObject.salesOrders: 2}),
        today: _today,
      );
      expect(t, isNull);
    });

    test('an agent without 112 taps through the flag', () {
      final t = cellTarget(
        labelRow('3'),
        api.MeasureKey.commissionLines,
        _def([api.MeasureKey.commissionLines]),
        accessFor({}, readsOwnCommissionsOnly: true),
        today: _today,
      );
      expect(t?.kind, api.DetailKind.commissionLines);
    });
  });
}
