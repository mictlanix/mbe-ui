import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/analytics/data/fiscal_suppliers_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';

import '../accounts/receivables_fixtures.dart' show fakeDio, okJson;
import 'fiscal_suppliers_fixtures.dart';

FiscalSuppliersRepositoryImpl _repo(
  Future<ResponseBody> Function(RequestOptions options) handler,
) => FiscalSuppliersRepositoryImpl(fakeDio(handler));

FiscalSuppliersQuery _query({
  String? issuer,
  PurchasesGroupBy groupBy = PurchasesGroupBy.supplier,
}) => FiscalSuppliersQuery(
  start: DateTime(2026, 11),
  end: DateTime(2026, 11, 30),
  issuer: issuer,
  groupBy: groupBy,
);

/// Spec 091 T007: the requests the page sends and how the answers map.
void main() {
  group('invoicing summary', () {
    test('posts the six measures and maps the totals as sent', () async {
      final requests = <RequestOptions>[];
      final repo = _repo((o) async {
        requests.add(o);
        return okJson(invoicingResponseJson());
      });

      final s = await repo.invoicingSummary(_query());

      final r = requests.single;
      expect(r.method, 'POST');
      expect(r.path, '/api/v1/analytics/query');
      expect((r.data as Map)['measures'], [
        'invoiced',
        'invoices',
        'output_vat',
        'uninvoiced_sales',
        'invoice_coverage',
        'invoicing_lag',
      ]);
      expect(s, anInvoicingSummary());
      expect(s.invoices, 17);
    });

    test('with an issuer the sales-side figures stay absent', () async {
      final repo = _repo(
        (_) async => okJson(invoicingResponseJson(issuer: true)),
      );

      final s = await repo.invoicingSummary(_query(issuer: 'DRA2110148A1'));

      expect(s.issuerScoped, isTrue);
      expect(s.uninvoicedSales, isNull);
      expect(s.coverage, isNull);
      expect(s.lagDays, isNull);
    });

    test('a facility in the echo is the served scope', () async {
      final repo = _repo(
        (_) async => okJson(invoicingResponseJson(facility: 51)),
      );
      expect((await repo.invoicingSummary(_query())).servedFacility, 51);
    });
  });

  group('document types', () {
    test(
      'maps the Factura counts, totals and receipts; a missing row is none',
      () async {
        final repo = _repo((_) async => okJson(documentTypesResponseJson()));

        final f = await repo.documentTypes(_query());

        expect(f.invoiceCounts, {
          FiscalDocumentStatus.stamped: 17,
          FiscalDocumentStatus.cancelled: 19,
          FiscalDocumentStatus.pending: 10,
        });
        expect(f.invoiceTotal, '469.03');
        // No payment_receipt / stamped row exists in November.
        expect(f.receiptTotal, isNull);
      },
    );
  });

  group('document count', () {
    test('asks the detail for one row and returns its total', () async {
      final requests = <RequestOptions>[];
      final repo = _repo((o) async {
        requests.add(o);
        return okJson(detailTotalJson(23));
      });
      final q = _query().documentCountQuery(
        FiscalDocumentType.creditNote,
        FiscalDocumentStatus.cancelled,
      );

      expect(await repo.documentCount(q), 23);

      final body = requests.single.data as Map;
      expect(requests.single.path, '/api/v1/analytics/detail');
      expect(body['kind'], 'invoices');
      expect(body['limit'], 1);
      expect(body['skip'], 0);
      expect(body['filters'], [
        {
          'dimension': 'document_type',
          'values': ['credit_note'],
        },
        {
          'dimension': 'document_status',
          'values': ['cancelled'],
        },
      ]);
    });
  });

  group('issuers', () {
    test('lists the RFCs in the server order', () async {
      final repo = _repo(
        (_) async =>
            okJson(issuersResponseJson(['CAG190523ES5', 'DRA2110148A1'])),
      );
      expect(await repo.issuers(_query()), ['CAG190523ES5', 'DRA2110148A1']);
    });
  });

  group('purchases', () {
    test('by supplier: rows keep the id label, no sale price', () async {
      final repo = _repo((_) async => okJson(purchasesResponseJson()));

      final t = await repo.purchases(_query(), cost: true);

      expect(t.rows.single.value, '86');
      expect(t.rows.single.label, '86');
      expect(t.rows.single.orders, 10);
      expect(t.rows.single.avgSalePrice, isNull);
      expect(t.hasSalePrice, isFalse);
      expect(t.hasSpread, isFalse);
      expect(t.rows.single.drill, [(dimension: 'supplier', value: '86')]);
      expect(t.totals.purchases, '1050.60');
    });

    test('by product with cost: sale price and the difference', () async {
      final repo = _repo(
        (_) async => okJson(
          purchasesResponseJson(
            dimension: 'product',
            salePrice: true,
            spread: true,
            rows: [('7', 'Varilla')],
          ),
        ),
      );

      final t = await repo.purchases(
        _query(groupBy: PurchasesGroupBy.product),
        cost: true,
      );

      expect(t.hasSalePrice, isTrue);
      expect(t.hasSpread, isTrue);
      expect(t.rows.single.avgSalePrice, '63.20');
      expect(t.rows.single.spreadPct, '0.5001');
    });

    test('a refusal maps to its AppError', () async {
      final repo = _repo(
        (_) async => okJson({
          'type': 'about:blank',
          'title': 'Forbidden',
          'status': 403,
          'code': 'auth.forbidden',
        }, 403),
      );

      await expectLater(
        repo.purchases(_query(), cost: false),
        throwsA(isA<AppError>()),
      );
    });
  });
}
