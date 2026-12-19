import 'package:flutter_test/flutter_test.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';

import '../accounts/accounts_test_access.dart';

DetailQuery _minimal() => DetailQuery(
  kind: api.DetailKind.orders,
  start: DateTime(2026, 12, 1),
  end: DateTime(2026, 12, 16),
);

DetailQuery _roundTrip(DetailQuery q) =>
    DetailQuery.fromUri(q.toUri('/analytics/detail'))!;

void main() {
  test('a minimal query round-trips and omits every default', () {
    final q = _minimal();
    expect(
      q.toUri('/analytics/detail').toString(),
      '/analytics/detail?kind=orders&from=2026-12-01&to=2026-12-16',
    );
    expect(_roundTrip(q), q);
  });

  test('every field round-trips', () {
    final q = DetailQuery(
      alertKey: 'overdue_credit_orders',
      kind: api.DetailKind.creditNotes,
      flag: api.DetailFlag.belowCost,
      start: DateTime(2026, 1, 1),
      end: DateTime(2026, 12, 31),
      facilityId: 12,
      vat: api.VatTreatment.included,
      filters: [
        (dimension: api.DimensionKey.customer, value: '5'),
        (dimension: api.DimensionKey.paymentMethod, value: 'cash:x'),
      ],
      sort: DetailSort.amountAsc,
      search: 'tornillo',
      pageIndex: 3,
    );
    final uri = q.toUri('/analytics/detail');
    expect(uri.queryParametersAll['search'], ['tornillo']);
    expect(uri.queryParametersAll['kind'], ['credit_notes']);
    expect(uri.queryParametersAll['flag'], ['below_cost']);
    expect(uri.queryParametersAll['f'], [
      'customer:5',
      'payment_method:cash:x',
    ]);
    expect(uri.queryParametersAll['page'], ['4']);
    expect(_roundTrip(q), q);
  });

  test('every kind, flag and dimension round-trips', () {
    for (final k in api.DetailKind.values) {
      expect(_roundTrip(_minimal().copyWith(kind: k)).kind, k);
    }
    for (final f in api.DetailFlag.values) {
      expect(_roundTrip(_minimal().copyWith(flag: f)).flag, f);
    }
    for (final d in api.DimensionKey.values) {
      final q = _minimal().copyWith(filters: [(dimension: d, value: 'v')]);
      expect(_roundTrip(q).filters.single.dimension, d);
    }
  });

  test('a repeated f becomes several filters, in order', () {
    final q = DetailQuery.fromUri(
      Uri.parse(
        '/d?kind=lines&from=2026-01-01&to=2026-01-31&f=brand:Acme&f=customer:9',
      ),
    )!;
    expect(q.filters, [
      (dimension: api.DimensionKey.brand, value: 'Acme'),
      (dimension: api.DimensionKey.customer, value: '9'),
    ]);
  });

  test('unknown or missing kind gives null', () {
    expect(
      DetailQuery.fromUri(
        Uri.parse('/d?kind=nope&from=2026-01-01&to=2026-01-31'),
      ),
      isNull,
    );
    expect(
      DetailQuery.fromUri(Uri.parse('/d?from=2026-01-01&to=2026-01-31')),
      isNull,
    );
  });

  test('unknown flag gives null, no flag is fine', () {
    expect(
      DetailQuery.fromUri(
        Uri.parse('/d?kind=orders&flag=nope&from=2026-01-01&to=2026-01-31'),
      ),
      isNull,
    );
    expect(
      DetailQuery.fromUri(
        Uri.parse('/d?kind=orders&from=2026-01-01&to=2026-01-31'),
      )!.flag,
      isNull,
    );
  });

  test('bad dates give null', () {
    expect(DetailQuery.fromUri(Uri.parse('/d?kind=orders')), isNull);
    expect(
      DetailQuery.fromUri(Uri.parse('/d?kind=orders&from=x&to=2026-01-31')),
      isNull,
    );
  });

  test('unknown vat, sort, filter entries and page fall back', () {
    final q = DetailQuery.fromUri(
      Uri.parse(
        '/d?kind=orders&from=2026-01-01&to=2026-01-31&vat=x&sort=zzz&f=bogus:1&f=nocolon&page=abc',
      ),
    )!;
    expect(q.vat, api.VatTreatment.excluded);
    expect(q.sort, DetailSort.dateDesc);
    expect(q.filters, isEmpty);
    expect(q.pageIndex, 0);
  });

  test('the default sort is omitted and others are written', () {
    expect(_minimal().toQuery().facet('sort'), isNull);
    expect(
      _minimal()
          .copyWith(sort: DetailSort.documentDesc)
          .toQuery()
          .facet('sort'),
      '-document',
    );
  });

  test('sort wire values', () {
    expect(DetailSort.values.map((s) => s.wire), [
      '-date',
      'date',
      '-amount',
      'amount',
      '-document',
      'document',
      '-value',
      'value',
      'cover',
      '-cover',
      '-suggested',
      'suggested',
      'name',
      '-name',
    ]);
    // The drill-down sheet offers date, amount and document only.
    expect(DetailSort.general, DetailSort.values.take(6));
    for (final s in DetailSort.values) {
      expect(DetailSort.fromWire(s.wire), s);
    }
  });

  test('toRequest pages by 20 and carries every field', () {
    final r = _minimal()
        .copyWith(
          flag: api.DetailFlag.overdue,
          facilityId: 4,
          vat: api.VatTreatment.included,
          sort: DetailSort.amountDesc,
          pageIndex: 2,
          filters: [(dimension: api.DimensionKey.customer, value: '5')],
        )
        .toRequest();
    expect(r.skip, 40);
    expect(r.limit, 20);
    expect(r.kind, api.DetailKind.orders);
    expect(r.flag, api.DetailFlag.overdue);
    expect(r.facility, 4);
    expect(r.vat, api.VatTreatment.included);
    expect(r.sort, '-amount');
    expect(r.start, api.Date(2026, 12, 1));
    expect(r.end, api.Date(2026, 12, 16));
    expect(r.filters!.single.dimension, api.DimensionKey.customer);
    expect(r.filters!.single.values.toList(), ['5']);
    expect(r.search, isNull);
    expect(
      _minimal().copyWith(search: 'cemento').toRequest().search,
      'cemento',
    );
  });

  test('DetailPage shows cost and margin only when sums carry them', () {
    CatalogPage<api.AnalyticsDetailItem> page() =>
        const CatalogPage(items: [], total: 0, pageIndex: 0, pageSize: 20);
    final none = DetailPage(
      asOf: DateTime(2026),
      page: page(),
      sums: const {'amount': '1.00'},
    );
    expect(none.showsCost, isFalse);
    expect(none.showsMargin, isFalse);
    final both = DetailPage(
      asOf: DateTime(2026),
      page: page(),
      sums: const {'cost': '0.00', 'margin': '1.00'},
    );
    expect(both.showsCost, isTrue);
    expect(both.showsMargin, isTrue);
  });

  group('canOpenDetail (research R13 "Alert tap")', () {
    const orders = api.DetailKind.orders;
    const lines = api.DetailKind.lines;
    const refunds = api.DetailKind.refunds;
    const stock = api.DetailKind.stock;

    test('orders and lines need SalesOrders (7) read', () {
      final without = accessFor({SystemObject.salesByCustomer: read});
      final with_ = accessFor({
        SystemObject.salesByCustomer: read,
        SystemObject.salesOrders: read,
      });
      expect(canOpenDetail(without, orders), isFalse);
      expect(canOpenDetail(without, lines), isFalse);
      expect(canOpenDetail(with_, orders), isTrue);
      expect(canOpenDetail(with_, lines), isTrue);
    });

    test('refunds need CustomerRefunds (22) read', () {
      expect(
        canOpenDetail(accessFor({SystemObject.salesOrders: read}), refunds),
        isFalse,
      );
      expect(
        canOpenDetail(accessFor({SystemObject.customerRefunds: read}), refunds),
        isTrue,
      );
    });

    test('the fiscal kinds need FiscalDocuments (23), SalesOrders (7) and '
        'PurchasesOrders (20) read (spec 091 research R6)', () {
      const invoices = api.DetailKind.invoices;
      const unbilled = api.DetailKind.uninvoicedLines;
      const purchases = api.DetailKind.purchases;
      final fiscal = accessFor({SystemObject.fiscalDocuments: read});
      final sales = accessFor({SystemObject.salesOrders: read});
      final buying = accessFor({SystemObject.purchasesOrders: read});
      final report = accessFor({SystemObject.fiscalDocumentsReport: read});
      final admin = accessFor({}, administrator: true);
      expect(canOpenDetail(fiscal, invoices), isTrue);
      expect(canOpenDetail(sales, invoices), isFalse);
      expect(canOpenDetail(report, invoices), isFalse);
      expect(canOpenDetail(sales, unbilled), isTrue);
      expect(canOpenDetail(fiscal, unbilled), isFalse);
      expect(canOpenDetail(buying, purchases), isTrue);
      expect(canOpenDetail(fiscal, purchases), isFalse);
      expect(canOpenDetail(accessFor({}), invoices), isFalse);
      for (final k in [invoices, unbilled, purchases]) {
        expect(canOpenDetail(admin, k), isTrue, reason: k.name);
      }
    });

    test('stock needs nothing more', () {
      expect(canOpenDetail(accessFor({}), stock), isTrue);
    });

    test('movements need Kardex (32) or Store movements (99) read', () {
      const movements = api.DetailKind.movements;
      expect(
        canOpenDetail(
          accessFor({SystemObject.warehouseStockReport: read}),
          movements,
        ),
        isFalse,
      );
      expect(
        canOpenDetail(accessFor({SystemObject.kardex: read}), movements),
        isTrue,
      );
      expect(
        canOpenDetail(
          accessFor({SystemObject.storeMovementsSummary: read}),
          movements,
        ),
        isTrue,
      );
    });

    test('receivables need SalesOrders (7) and Accounts receivable (18) or '
        'Customer debt report (46) read (spec 088)', () {
      const receivables = api.DetailKind.receivables;
      expect(
        canOpenDetail(
          accessFor({SystemObject.accountsReceivable: read}),
          receivables,
        ),
        isFalse,
        reason: '18 without 7',
      );
      expect(
        canOpenDetail(accessFor({SystemObject.salesOrders: read}), receivables),
        isFalse,
        reason: '7 without a receivables right',
      );
      expect(
        canOpenDetail(
          accessFor({
            SystemObject.salesOrders: read,
            SystemObject.accountsReceivable: read,
          }),
          receivables,
        ),
        isTrue,
      );
      expect(
        canOpenDetail(
          accessFor({
            SystemObject.salesOrders: read,
            SystemObject.customerDebtReport: read,
          }),
          receivables,
        ),
        isTrue,
      );
    });

    test('commission lines need Commissions (112) read or the '
        'own-commissions flag (spec 090 research R8)', () {
      const commissionLines = api.DetailKind.commissionLines;
      expect(
        canOpenDetail(
          accessFor({SystemObject.commissionsBySalesPerson: read}),
          commissionLines,
        ),
        isTrue,
      );
      expect(
        canOpenDetail(
          accessFor({}, readsOwnCommissionsOnly: true),
          commissionLines,
        ),
        isTrue,
      );
      expect(
        canOpenDetail(
          accessFor({SystemObject.salesOrders: read}),
          commissionLines,
        ),
        isFalse,
      );
      expect(canOpenDetail(accessFor({}), commissionLines), isFalse);
      expect(
        canOpenDetail(accessFor({}, administrator: true), commissionLines),
        isTrue,
      );
    });

    test('payments need CustomerPayments (8) read and a payments-family '
        'object (spec 089 research R4)', () {
      const payments = api.DetailKind.payments;
      expect(
        canOpenDetail(
          accessFor({SystemObject.receivedPayments: read}),
          payments,
        ),
        isFalse,
        reason: '33 without 8',
      );
      expect(
        canOpenDetail(
          accessFor({SystemObject.customerPayments: read}),
          payments,
        ),
        isFalse,
        reason: '8 without a payments family object',
      );
      expect(
        canOpenDetail(
          accessFor({
            SystemObject.customerPayments: read,
            SystemObject.receivedPayments: read,
          }),
          payments,
        ),
        isTrue,
      );
      expect(
        canOpenDetail(
          accessFor({
            SystemObject.customerPayments: read,
            SystemObject.receivedPaymentsSummary: read,
          }),
          payments,
        ),
        isTrue,
        reason: '109 is a payments-family object too',
      );
    });

    test('an administrator opens every built kind', () {
      final admin = accessFor({}, administrator: true);
      for (final kind in [
        orders,
        lines,
        refunds,
        stock,
        api.DetailKind.movements,
        api.DetailKind.receivables,
        api.DetailKind.payments,
      ]) {
        expect(canOpenDetail(admin, kind), isTrue, reason: '$kind');
      }
    });

    test('a kind no alert opens is refused', () {
      final admin = accessFor({}, administrator: true);
      expect(canOpenDetail(admin, api.DetailKind.creditNotes), isFalse);
    });
  });

  test('a payments query round-trips and sends kind, flag and filters '
      '(spec 089)', () {
    final q = DetailQuery(
      kind: api.DetailKind.payments,
      flag: api.DetailFlag.collected,
      start: DateTime(2026, 11, 1),
      end: DateTime(2026, 11, 30),
      facilityId: 51,
      filters: [
        (dimension: api.DimensionKey.customer, value: '9'),
        (dimension: api.DimensionKey.paymentMethod, value: '1'),
      ],
    );
    expect(_roundTrip(q), q);
    final uri = q.toUri('/analytics/detail');
    expect(uri.queryParameters['kind'], 'payments');
    expect(uri.queryParameters['flag'], 'collected');

    final r = q.toRequest();
    expect(r.kind, api.DetailKind.payments);
    expect(r.flag, api.DetailFlag.collected);
    expect(r.facility, 51);
    expect(
      {for (final f in r.filters!) wireOf(f.dimension): f.values.toList()},
      {
        'customer': ['9'],
        'payment_method': ['1'],
      },
    );
  });
}
