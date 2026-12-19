import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/analytics/data/fiscal_suppliers_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';
import 'package:mbe_ui/features/analytics/domain/fiscal_suppliers_query.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_suppliers_providers.dart';

import 'fake_fiscal_suppliers_repository.dart';
import 'fiscal_suppliers_fixtures.dart';

FiscalSuppliersQuery _query({
  String? issuer,
  PurchasesGroupBy groupBy = PurchasesGroupBy.supplier,
  int? productId,
}) => FiscalSuppliersQuery(
  start: DateTime(2026, 11),
  end: DateTime(2026, 11, 30),
  issuer: issuer,
  groupBy: groupBy,
  productId: productId,
);

/// Spec 091 T010: each key reads the fake, and a change to one section's
/// part of the state never reloads the other section.
void main() {
  late FakeFiscalSuppliersRepository fake;
  late ProviderContainer container;

  setUp(() {
    fake = FakeFiscalSuppliersRepository();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [fiscalSuppliersRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
  });

  test(
    'the summary, the type figures and the issuers come from the fake',
    () async {
      final q = _query();
      expect(
        await container.read(invoicingSummaryProvider(q.invoicingKey).future),
        anInvoicingSummary(),
      );
      expect(
        await container.read(documentTypesProvider(q.invoicingKey).future),
        aDocumentTypeFigures(),
      );
      expect(await container.read(fiscalIssuersProvider(q.periodKey).future), [
        'DRA2110148A1',
        'CAG190523ES5',
      ]);
    },
  );

  test('a count asks for its cell', () async {
    fake.counts = {'credit_note/cancelled': 3};
    final q = _query().invoicingKey;
    expect(
      await container.read(
        documentCountProvider(
          q,
          FiscalDocumentType.creditNote,
          FiscalDocumentStatus.cancelled,
        ).future,
      ),
      3,
    );
    expect(fake.countCalls.single.filters.map((f) => f.value), [
      'credit_note',
      'cancelled',
    ]);
  });

  test('a Compras change does not reload Facturación', () async {
    final a = _query();
    await container.read(invoicingSummaryProvider(a.invoicingKey).future);
    // The purchases part of the state changes: the invoicing key is the same.
    final b = a.copyWith(groupBy: PurchasesGroupBy.month, productId: 7);
    expect(b.invoicingKey, a.invoicingKey);
    await container.read(invoicingSummaryProvider(b.invoicingKey).future);
    expect(fake.summaryCalls, hasLength(1));
  });

  test(
    'an issuer change does not reload Compras, and reloads Facturación',
    () async {
      final a = _query();
      await container.read(invoicingSummaryProvider(a.invoicingKey).future);
      await container.read(
        purchasesTableProvider(a.purchasesKey, false).future,
      );
      final b = a.copyWith(issuer: 'DRA2110148A1');
      expect(b.purchasesKey, a.purchasesKey);
      await container.read(invoicingSummaryProvider(b.invoicingKey).future);
      await container.read(
        purchasesTableProvider(b.purchasesKey, false).future,
      );
      expect(fake.summaryCalls, hasLength(2));
      expect(fake.purchasesCalls, hasLength(1));
    },
  );

  test(
    'a purchases key returns the fake\'s table, with the cost flag',
    () async {
      final q = _query(groupBy: PurchasesGroupBy.product);
      final withCost = await container.read(
        purchasesTableProvider(q.purchasesKey, true).future,
      );
      expect(withCost.hasSpread, isTrue);
      final noCost = await container.read(
        purchasesTableProvider(q.purchasesKey, false).future,
      );
      expect(noCost.hasSpread, isFalse);
      expect(noCost.hasSalePrice, isTrue);
      expect(fake.purchasesCalls.map((c) => c.$2), [true, false]);
    },
  );

  test('a grouping change reloads Compras only', () async {
    final a = _query();
    await container.read(invoicingSummaryProvider(a.invoicingKey).future);
    await container.read(purchasesTableProvider(a.purchasesKey, false).future);
    final b = a.copyWith(groupBy: PurchasesGroupBy.month);
    expect(b.invoicingKey, a.invoicingKey);
    await container.read(invoicingSummaryProvider(b.invoicingKey).future);
    await container.read(purchasesTableProvider(b.purchasesKey, false).future);
    expect(fake.summaryCalls, hasLength(1));
    expect(fake.purchasesCalls.map((c) => c.$1.groupBy), [
      PurchasesGroupBy.supplier,
      PurchasesGroupBy.month,
    ]);
  });
}
