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
      'maps every type\'s counts and stamped totals; a missing row is none',
      () async {
        final repo = _repo((_) async => okJson(documentTypesResponseJson()));

        final f = await repo.documentTypes(_query());

        expect(f, aDocumentTypeFigures());
        // No payment_receipt / stamped row exists in the answer.
        expect(
          f.count(
            FiscalDocumentType.paymentReceipt,
            FiscalDocumentStatus.stamped,
          ),
          0,
        );
        expect(f.totals[FiscalDocumentType.paymentReceipt], isNull);
      },
    );
  });

  group('issuers', () {
    test('lists the RFCs in the server order', () async {
      final repo = _repo(
        (_) async => okJson(
          issuersResponseJson([
            ('CAG190523ES5', 'CAG190523ES5'),
            ('DRA2110148A1', 'DISTRIBUIDORA RAMOS'),
          ]),
        ),
      );
      expect(await repo.issuers(_query()), [
        (rfc: 'CAG190523ES5', name: 'CAG190523ES5'),
        (rfc: 'DRA2110148A1', name: 'DISTRIBUIDORA RAMOS'),
      ]);
    });
  });

  group('purchases', () {
    test('by supplier: rows keep the server\'s name', () async {
      final repo = _repo((_) async => okJson(purchasesResponseJson()));

      final t = await repo.purchases(_query(), cost: true);

      expect(t.rows.single.value, '86');
      expect(t.rows.single.label, 'DEACERO');
      expect(t.rows.single.orders, 10);
      expect(t.rows.single.avgSalePrice, isNull);
      expect(t.hasSalePrice, isFalse);
      expect(t.hasSpread, isFalse);
      expect(t.rows.single.drill, [(dimension: 'supplier', value: '86')]);
      expect(t.totals.purchases, '1050.60');
    });

    /// The response's rows in the server's order, each with its Compras.
    Map<String, Object?> responseOf(
      String dimension,
      List<(String?, String)> rows,
    ) {
      final json = purchasesResponseJson(
        dimension: dimension,
        rows: [for (final (value, _) in rows) (value, value ?? 'Sin valor')],
      );
      for (final (i, row) in (json['rows']! as List).indexed) {
        ((row as Map)['values'] as Map)['purchases'] = rows[i].$2;
      }
      return json;
    }

    test('by supplier: largest first, no supplier last (#637)', () async {
      final repo = _repo(
        (_) async => okJson(
          responseOf('supplier', [
            ('5', '90.00'),
            (null, '0.00'),
            ('15', '-10.00'),
            ('126', '2283283.96'),
            ('20', '608.65'),
          ]),
        ),
      );

      final t = await repo.purchases(_query(), cost: true);
      expect([for (final r in t.rows) r.value], ['126', '20', '5', '15', null]);
    });

    test('by month: the server\'s order', () async {
      final repo = _repo(
        (_) async => okJson(
          responseOf('date', [('2026-10-01', '1.00'), ('2026-11-01', '2.00')]),
        ),
      );

      final t = await repo.purchases(
        _query(groupBy: PurchasesGroupBy.month),
        cost: true,
      );
      expect([for (final r in t.rows) r.value], ['2026-10-01', '2026-11-01']);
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
