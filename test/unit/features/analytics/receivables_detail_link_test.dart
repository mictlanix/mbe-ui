import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/receivables_detail_link.dart';

/// The request's filters as `dimension: values`.
Map<String, List<String>> _filters(DetailQuery q) => {
  for (final f in q.toRequest().filters!)
    wireOf(f.dimension): f.values.toList(),
};

void main() {
  // The time of day is dropped: the balance is at the date.
  final today = DateTime(2026, 12, 18, 15, 30);

  group('receivablesDetailQuery (spec 088 research R3)', () {
    test('a customer\'s range: receivables at today, customer and range', () {
      final q = receivablesDetailQuery(
        asOf: today,
        customerId: 10135,
        range: AgingBucket.b90Plus,
      );
      final r = q.toRequest();

      expect(r.kind, api.DetailKind.receivables);
      expect(r.start.toDateTime(), DateTime(2026, 12, 18));
      expect(r.end.toDateTime(), DateTime(2026, 12, 18));
      expect(r.flag, isNull);
      expect(r.facility, isNull);
      expect(_filters(q), {
        'customer': ['10135'],
        'aging_bucket': ['90+'],
      });
    });

    test('each range sends its wire value', () {
      for (final (bucket, wire) in [
        (AgingBucket.b1_30, '1-30'),
        (AgingBucket.b31_60, '31-60'),
        (AgingBucket.b61_90, '61-90'),
        (AgingBucket.b90Plus, '90+'),
      ]) {
        expect(_filters(receivablesDetailQuery(asOf: today, range: bucket)), {
          'aging_bucket': [wire],
        }, reason: '$bucket');
      }
    });

    test('Al corriente is aging_bucket=current, without the flag', () {
      final q = receivablesDetailQuery(asOf: today, range: AgingBucket.current);
      expect(q.flag, isNull);
      expect(_filters(q), {
        'aging_bucket': ['current'],
      });
    });

    test('Vencido is the overdue flag, with no range filter', () {
      final q = receivablesDetailQuery(
        asOf: today,
        customerId: 4,
        overdue: true,
      );
      expect(q.toRequest().flag, api.DetailFlag.overdue);
      expect(_filters(q), {
        'customer': ['4'],
      });
    });

    test('a tile: the branch and the agent, no customer', () {
      final q = receivablesDetailQuery(
        asOf: today,
        overdue: true,
        facilityId: 51,
        salesAgentId: 7,
      );
      expect(q.toRequest().facility, 51);
      expect(_filters(q), {
        'sales_agent': ['7'],
      });
    });
  });

  test('receivablesDetailLocation is the drill-down address, which parses '
      'back to the same query', () {
    final location = receivablesDetailLocation(
      asOf: today,
      customerId: 10135,
      range: AgingBucket.b61_90,
      facilityId: 51,
    );
    final uri = Uri.parse(location);

    expect(uri.path, '/analytics/detail');
    expect(
      DetailQuery.fromUri(uri),
      receivablesDetailQuery(
        asOf: today,
        customerId: 10135,
        range: AgingBucket.b61_90,
        facilityId: 51,
      ),
    );
    expect(uri.queryParameters['from'], '2026-12-18');
    expect(uri.queryParameters['to'], '2026-12-18');
  });
}
