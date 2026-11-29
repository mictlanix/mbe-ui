import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/purchases/domain/entities/supplier_payment.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_filter.dart';

/// Spec 082 research R5, data-model: the list's view state lives in the URL.
void main() {
  test('no facets: nothing narrowed, page 0', () {
    final filter = SupplierPaymentsFilter.fromQuery(const ListQuery());

    expect(filter, const SupplierPaymentsFilter());
    expect(filter.activeFilterCount, 0);
    expect(filter.isNarrowed, isFalse);
  });

  test('a full filter round-trips through the URL', () {
    final filter = SupplierPaymentsFilter(
      supplierId: 12,
      facilityId: 2,
      method: 3,
      status: SupplierPaymentStatus.cancelled,
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 30),
      pageIndex: 2,
    );

    final query = filter.toQuery();
    expect(query.facet('supplier'), '12');
    expect(query.facet('facility'), '2');
    expect(query.facet('method'), '3');
    expect(query.facet('status'), 'cancelled');
    expect(query.facet('from'), '2026-11-01');
    expect(query.facet('to'), '2026-11-30');
    expect(query.pageIndex, 2);
    expect(SupplierPaymentsFilter.fromQuery(query), filter);
  });

  test('both statuses round-trip', () {
    for (final status in SupplierPaymentStatus.values) {
      final filter = SupplierPaymentsFilter(status: status);
      expect(SupplierPaymentsFilter.fromQuery(filter.toQuery()), filter);
    }
  });

  test('the badge counts every facet, the date range as one', () {
    final filter = SupplierPaymentsFilter(
      supplierId: 12,
      facilityId: 2,
      method: 3,
      status: SupplierPaymentStatus.active,
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 30),
      pageIndex: 4,
    );

    expect(filter.activeFilterCount, 5);
    expect(filter.isNarrowed, isTrue);
  });

  test('bad values are ignored', () {
    final filter = SupplierPaymentsFilter.fromQuery(
      const ListQuery(
        facets: {
          'supplier': ['abc'],
          'facility': [''],
          'method': ['x'],
          'status': ['draft'],
        },
      ),
    );

    expect(filter, const SupplierPaymentsFilter());
  });

  test('a half-open or reversed range is dropped', () {
    final half = SupplierPaymentsFilter.fromQuery(
      const ListQuery(
        facets: {
          'from': ['2026-11-01'],
        },
      ),
    );
    expect(half.from, isNull);
    expect(half.to, isNull);

    final reversed = SupplierPaymentsFilter.fromQuery(
      const ListQuery(
        facets: {
          'from': ['2026-11-30'],
          'to': ['2026-11-01'],
        },
      ),
    );
    expect(reversed.from, isNull);
  });

  test('cleared goes back to page 1 with nothing set', () {
    const filter = SupplierPaymentsFilter(supplierId: 1, pageIndex: 3);
    expect(filter.cleared(), const SupplierPaymentsFilter());
  });
}
