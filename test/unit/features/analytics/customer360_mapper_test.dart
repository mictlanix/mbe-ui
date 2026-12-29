import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/network/api_serializers.dart';
import 'package:mbe_ui/features/analytics/data/customer360_mapper.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';

import 'customer360_fixtures.dart';

Customer360 _map(Map<String, Object?> json) {
  final response = appSerializers.deserializeWith(
    api.AnalyticsCustomerResponse.serializer,
    json,
  )!;
  return mapCustomer360(response);
}

void main() {
  test('maps the top level and keeps decimals as strings', () {
    final c = _map(customer360Json());
    expect(c.customerId, 9);
    expect(c.customerName, 'Ferretería El Clavo');
    expect(c.start, DateTime(2026, 1, 1));
    expect(c.end, DateTime(2026, 12, 18));
    expect(c.ordersPerMonth, '3.5000');
    expect(c.creditLimit, '50000.00');
    expect(c.creditUtilization, '0.2000');
    expect(c.daysBetweenOrders, '8.6900');
    expect(c.owedCompany, '12500.00');
    expect(c.lastPurchase, isNotNull);
    final sales = c.sales!;
    expect(sales.netSales, '125000.50');
    expect(sales.netSalesChange, '5000.00');
    expect(sales.refunds, '1200.00');
    expect(sales.collected, '98000.00');
    expect(sales.grossMargin, '31000.25');
    expect(sales.marginPct, '0.2480');
    expect(sales.partialCostCoverage, '0.9000');
  });

  test('aging rows land in display order and a missing range is absent', () {
    final aging = _map(customer360Json()).aging!;
    expect(aging.ranges.keys.toList(), [
      AgingBucket.current,
      AgingBucket.b1_30,
      AgingBucket.b31_60,
      AgingBucket.b90Plus,
    ]);
    expect(aging.ranges.containsKey(AgingBucket.b61_90), isFalse);
    expect(aging.ranges[AgingBucket.b90Plus], '3000.00');
    expect(aging.shares[AgingBucket.current], '0.4000');
    expect(aging.receivable, '10000.00');
    expect(aging.current, '4000.00');
    expect(aging.overdue, '6000.00');
  });

  test('already ordered rows map the same', () {
    final a = _map(customer360Json()).aging!.ranges;
    final b = _map(
      customer360Json(receivable: customerReceivableJson(unordered: false)),
    ).aging!.ranges;
    expect(b.keys.toList(), a.keys.toList());
  });

  test('top products carry the id, the name and Otros', () {
    final top = _map(customer360Json()).topProducts!;
    expect(top.items.map((p) => p.productId), [77, 78]);
    expect(top.items.first.name, 'Cemento gris 50 kg');
    expect(top.items.first.netSales, '40000.00');
    expect(top.items.first.units, '120.0000');
    expect(top.others, '5000.00');
    expect(top.othersUnits, '45.0000');
  });

  test('the aging day is the day the server read it at (mbe-api#388)', () {
    expect(_map(customer360Json()).aging!.day, DateTime(2026, 12, 18));
    final past = _map(
      customer360Json(receivable: customerReceivableJson(end: '2026-11-30')),
    );
    expect(past.aging!.day, DateTime(2026, 11, 30));
  });

  test('a null section is null, not an empty or zero one', () {
    final c = _map(
      customer360Json(sales: null, receivable: null, topProducts: null),
    );
    expect(c.sales, isNull);
    expect(c.aging, isNull);
    expect(c.topProducts, isNull);
    // The credit figures still arrive.
    expect(c.creditLimit, '50000.00');
  });

  test('keys the user may not see are absent, not zero', () {
    final sales = _map(
      customer360Json(
        sales: customerSalesJson(withCollected: false, withMargin: false),
      ),
    ).sales!;
    expect(sales.hasCollected, isFalse);
    expect(sales.collected, isNull);
    expect(sales.hasMargin, isFalse);
    expect(sales.values.containsKey('gross_margin'), isFalse);
    expect(sales.netSales, '125000.50');
  });

  test('a key sent as null differs from an absent one', () {
    final json = customerSalesJson();
    final totals = json['totals']! as Map<String, Object?>;
    (totals['values']! as Map<String, String?>)['gross_margin'] = null;
    final sales = _map(customer360Json(sales: json)).sales!;
    expect(sales.hasMargin, isTrue);
    expect(sales.grossMargin, isNull);
  });

  test('without a previous period there are no changes', () {
    final sales = _map(
      customer360Json(sales: customerSalesJson(withChange: false)),
    ).sales!;
    expect(sales.netSalesChange, isNull);
    expect(sales.change, isEmpty);
  });

  test('a null last purchase and orders per month stay null', () {
    final c = _map(customer360Json(lastPurchase: null, ordersPerMonth: null));
    expect(c.lastPurchase, isNull);
    expect(c.ordersPerMonth, isNull);
  });
}
