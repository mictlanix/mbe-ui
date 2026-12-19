import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/payments_detail_link.dart';

/// The request's filters as `dimension: values`.
Map<String, List<String>> _filters(DetailQuery q) => {
  for (final f in q.toRequest().filters!)
    wireOf(f.dimension): f.values.toList(),
};

void main() {
  final start = DateTime(2026, 11, 1);
  final end = DateTime(2026, 11, 30);

  group('paymentsDetailQuery (spec 089 research R4)', () {
    test('a KPI tap: the period and flag, no row', () {
      final q = paymentsDetailQuery(
        start: start,
        end: end,
        flag: api.DetailFlag.collected,
      )!;
      final r = q.toRequest();

      expect(r.kind, api.DetailKind.payments);
      expect(r.flag, api.DetailFlag.collected);
      expect(r.start.toDateTime(), start);
      expect(r.end.toDateTime(), end);
      expect(r.facility, isNull);
      expect(r.filters, anyOf(isNull, isEmpty));
    });

    test('Reembolsos pagados uses the paid_out flag', () {
      final q = paymentsDetailQuery(
        start: start,
        end: end,
        flag: api.DetailFlag.paidOut,
      )!;
      expect(q.toRequest().flag, api.DetailFlag.paidOut);
    });

    test('the summary scope: branch, customer, method and cash session', () {
      final q = paymentsDetailQuery(
        start: start,
        end: end,
        facilityId: 51,
        customerId: 4,
        methodCode: 1,
        cashSessionId: 77,
        flag: api.DetailFlag.collected,
      )!;

      expect(q.toRequest().facility, 51);
      expect(_filters(q), {
        'customer': ['4'],
        'payment_method': ['1'],
        'cash_session': ['77'],
      });
    });

    test('a method row sends payment_method from the row, replacing the '
        'filter\'s methodCode', () {
      final q = paymentsDetailQuery(
        start: start,
        end: end,
        facilityId: 51,
        methodCode: 1,
        flag: api.DetailFlag.collected,
        row: (dimension: api.DimensionKey.paymentMethod, value: '4'),
      )!;

      expect(_filters(q), {
        'payment_method': ['4'],
      });
      expect(q.toRequest().facility, 51);
    });

    test('a branch row becomes the facility, replacing the scope\'s', () {
      final q = paymentsDetailQuery(
        start: start,
        end: end,
        customerId: 4,
        flag: api.DetailFlag.collected,
        row: (dimension: api.DimensionKey.facility, value: '52'),
      )!;

      expect(q.toRequest().facility, 52);
      expect(_filters(q), {
        'customer': ['4'],
      });
    });

    test('an empty row value (the server\'s "none") has no query', () {
      for (final d in [
        api.DimensionKey.paymentMethod,
        api.DimensionKey.facility,
      ]) {
        expect(
          paymentsDetailQuery(
            start: start,
            end: end,
            flag: api.DetailFlag.collected,
            row: (dimension: d, value: ''),
          ),
          isNull,
          reason: '$d',
        );
        expect(
          paymentsDetailLocation(
            start: start,
            end: end,
            flag: api.DetailFlag.collected,
            row: (dimension: d, value: ''),
          ),
          isNull,
        );
      }
    });

    test('a zero method code is still a filter', () {
      final q = paymentsDetailQuery(
        start: start,
        end: end,
        methodCode: 0,
        flag: api.DetailFlag.collected,
      )!;
      expect(_filters(q), {
        'payment_method': ['0'],
      });
    });
  });

  test('paymentsDetailLocation is the drill-down address, which parses back '
      'to the same query', () {
    final location = paymentsDetailLocation(
      start: start,
      end: end,
      facilityId: 51,
      customerId: 4,
      methodCode: 1,
      flag: api.DetailFlag.paidOut,
    )!;
    final uri = Uri.parse(location);

    expect(uri.path, '/analytics/detail');
    expect(
      DetailQuery.fromUri(uri),
      paymentsDetailQuery(
        start: start,
        end: end,
        facilityId: 51,
        customerId: 4,
        methodCode: 1,
        flag: api.DetailFlag.paidOut,
      ),
    );
    expect(uri.queryParameters['kind'], 'payments');
    expect(uri.queryParameters['flag'], 'paid_out');
    expect(uri.queryParameters['from'], '2026-11-01');
    expect(uri.queryParameters['to'], '2026-11-30');
  });

  group('paymentsExportSource (spec 089 research R5)', () {
    test('has no flag and the same period and filters as the list', () {
      final source = paymentsExportSource(
        start: start,
        end: end,
        facilityId: 51,
        customerId: 4,
        methodCode: 1,
        cashSessionId: 77,
      );
      final r = source.query.toRequest();

      expect(r.kind, api.DetailKind.payments);
      expect(r.flag, isNull);
      expect(r.facility, 51);
      expect(_filters(source.query), {
        'customer': ['4'],
        'payment_method': ['1'],
        'cash_session': ['77'],
      });
    });

    test('an all-branches source has no facility', () {
      final source = paymentsExportSource(start: start, end: end);
      expect(source.query.toRequest().facility, isNull);
      expect(source.query.flag, isNull);
    });

    test('shares its filters with the collected drill-down', () {
      final source = paymentsExportSource(
        start: start,
        end: end,
        facilityId: 51,
        customerId: 4,
      );
      final drill = paymentsDetailQuery(
        start: start,
        end: end,
        facilityId: 51,
        customerId: 4,
        flag: api.DetailFlag.collected,
      )!;
      expect(source.query.filters, drill.filters);
      expect(source.query.facilityId, drill.facilityId);
      expect(source.query.flag, isNot(drill.flag));
    });
  });
}
