import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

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
    };
    expect(kMeasureDetail.keys.toSet(), expected.keys.toSet());
    for (final e in expected.entries) {
      final t = cellTarget(_row(), e.key, _def([e.key]), _admin, today: _today);
      expect(t?.kind, e.value.$1, reason: e.key.name);
      expect(t?.flag, e.value.$2, reason: e.key.name);
    }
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

  test('an unmapped measure has no target', () {
    for (final m in [api.MeasureKey.collected, api.MeasureKey.receivable]) {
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
        _def([api.MeasureKey.netSales, api.MeasureKey.collected]),
        _admin,
        today: _today,
      ),
      isNotNull,
    );
    // Nothing mapped: nothing to open.
    expect(
      rowTarget(
        _row(),
        _def([api.MeasureKey.collected]),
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
}
