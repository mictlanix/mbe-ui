import 'package:flutter_test/flutter_test.dart';

import 'package:mbe_ui/features/analytics/domain/entities/fiscal_suppliers.dart';

void main() {
  test('document types and statuses read their wire values', () {
    expect(
      FiscalDocumentType.fromWire('credit_note'),
      FiscalDocumentType.creditNote,
    );
    expect(
      FiscalDocumentType.fromWire('payment_receipt'),
      FiscalDocumentType.paymentReceipt,
    );
    expect(FiscalDocumentType.fromWire('other'), isNull);
    expect(
      FiscalDocumentStatus.fromWire('pending'),
      FiscalDocumentStatus.pending,
    );
  });

  test('an unknown status is null, so the caller shows the server label', () {
    expect(FiscalDocumentStatus.fromWire('expired'), isNull);
    expect(FiscalDocumentStatus.fromWire(null), isNull);
  });

  test('rows are in the type table order', () {
    expect(FiscalDocumentType.values.map((t) => t.wire), [
      'invoice',
      'credit_note',
      'payment_receipt',
    ]);
    expect(FiscalDocumentStatus.values.map((s) => s.wire), [
      'stamped',
      'cancelled',
      'pending',
    ]);
  });

  test('a summary keeps absent figures absent', () {
    const s = InvoicingSummary(invoiced: '469.03', issuerScoped: true);
    expect(s.uninvoicedSales, isNull);
    expect(s.invoices, isNull);
    expect(s, const InvoicingSummary(invoiced: '469.03', issuerScoped: true));
  });
}
