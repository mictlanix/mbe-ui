import 'package:decimal/decimal.dart';

import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';

import 'receivables_fixtures.dart';

/// Wire-shaped and domain fixtures for the spec 084 tests. A supplier has no
/// sales agent, no facility and no salesperson; a purchase order's document
/// has no serial or facility code either (mbe-api `accounts_service`, supplier
/// side), and its receipts are the linked documents.

/// A supplier with a limit of 500,000 who owes 640,000: over the limit (ratio
/// 1.28), with credit of 25,000.
Map<String, Object?> supplierSummaryJson({
  int party = 318,
  String name = 'Aceros del Bajío',
  String owed = '640000.00',
  String overdue = '220000.00',
  String credit = '25000.00',
  String net = '615000.00',
  String? creditLimit = '500000.00',
  int? creditDays = 30,
  String? utilization = '1.2800',
  String? availableCredit = '0.00',
}) => summaryJson(
  party: party,
  name: name,
  salesAgent: null,
  salesAgentName: null,
  owed: owed,
  overdue: overdue,
  buckets: bucketsJson(
    current: '420000.00',
    d1: '220000.00',
    d2: '0.00',
    d3: '0.00',
    d4: '0.00',
  ),
  oldest: '2027-01-10T00:00:00',
  credit: credit,
  net: net,
  creditLimit: creditLimit,
  creditDays: creditDays,
  owedCompany: owed,
  utilization: utilization,
  availableCredit: availableCredit,
);

/// A supplier with no credit limit: utilization and available credit are null.
Map<String, Object?> noLimitSupplierJson() => supplierSummaryJson(
  party: 320,
  name: 'Pinturas Norte',
  owed: '184450.00',
  overdue: '0.00',
  credit: '0.00',
  net: '184450.00',
  creditLimit: null,
  creditDays: null,
  utilization: null,
  availableCredit: null,
);

/// The payables summary: two suppliers and, by default, a cutoff.
Map<String, Object?> payablesPageJson({
  List<Map<String, Object?>>? items,
  int? total,
  String? cutoff = '2027-01-04T00:00:00',
}) {
  final rows = items ?? [supplierSummaryJson(), noLimitSupplierJson()];
  return {
    'items': rows,
    'total': total ?? rows.length,
    'scope': {'facility': null, 'all_facilities': true},
    'totals': {
      'owed': '824450.00',
      'overdue': '220000.00',
      'buckets': bucketsJson(
        current: '604450.00',
        d1: '220000.00',
        d2: '0.00',
        d3: '0.00',
        d4: '0.00',
      ),
    },
    'cutoff': cutoff,
  };
}

/// A confirmed purchase order: no serial, no facility, no salesperson.
Map<String, Object?> orderDocumentJson({
  int id = 412,
  String date = '2027-01-10T00:00:00',
  String? dueDate = '2027-02-14T00:00:00',
  int daysPastDue = 12,
  String bucket = '1-30',
  List<Map<String, Object?>>? linked,
  String total = '220000.00',
  String applied = '0.00',
  String balance = '220000.00',
}) => documentJson(
  id: id,
  serial: null,
  date: date,
  dueDate: dueDate,
  daysPastDue: daysPastDue,
  bucket: bucket,
  facility: null,
  facilityCode: null,
  salesperson: null,
  linked:
      linked ??
      [
        {'id': 88, 'label': 'CEN-88'},
      ],
  total: total,
  applied: applied,
  balance: balance,
);

/// A supplier payment with credit. Always MXN.
Map<String, Object?> supplierPaymentJson({
  int id = 212,
  String amount = '25000.00',
  String unapplied = '25000.00',
}) => paymentJson(
  id: id,
  serial: 4,
  method: 3,
  amount: amount,
  unapplied: unapplied,
);

/// Three open orders: one due and past due, one not yet due with two receipts,
/// and one with no confirmed receipt (no due date, bucket current).
Map<String, Object?> supplierDetailJson() => detailJson(
  summary: supplierSummaryJson(),
  documents: [
    orderDocumentJson(),
    orderDocumentJson(
      id: 431,
      date: '2027-01-22T00:00:00',
      dueDate: '2027-03-08T00:00:00',
      daysPastDue: 0,
      bucket: 'current',
      linked: [
        {'id': 95, 'label': 'CEN-95'},
        {'id': 14, 'label': 'SUR-14'},
      ],
      total: '300000.00',
      applied: '80000.00',
      balance: '220000.00',
    ),
    orderDocumentJson(
      id: 447,
      date: '2027-02-20T00:00:00',
      dueDate: null,
      daysPastDue: 0,
      bucket: 'current',
      linked: const [],
      total: '200000.00',
      balance: '200000.00',
    ),
  ],
  payments: [supplierPaymentJson()],
);

// ---- domain values, for the tests that don't go through the wire ----

PartyAccountSummary domainSupplierSummary({
  int partyId = 318,
  String name = 'Aceros del Bajío',
  String owed = '640000.00',
  String overdue = '220000.00',
  String credit = '25000.00',
  String net = '615000.00',
  String? creditLimit = '500000.00',
  String? utilization = '1.2800',
  String? availableCredit = '0.00',
}) => PartyAccountSummary(
  partyId: partyId,
  name: name,
  owed: Decimal.parse(owed),
  overdue: Decimal.parse(overdue),
  buckets: domainBuckets(current: '420000.00', d1: '220000.00'),
  oldest: DateTime(2027, 1, 10),
  credit: Decimal.parse(credit),
  net: Decimal.parse(net),
  creditLimit: creditLimit == null ? null : Decimal.parse(creditLimit),
  creditDays: creditLimit == null ? null : 30,
  owedCompany: Decimal.parse(owed),
  utilization: utilization == null ? null : Decimal.parse(utilization),
  availableCredit: availableCredit == null
      ? null
      : Decimal.parse(availableCredit),
);

/// A purchase order: no serial, no facility, no salesperson. [dueDate] null
/// means no confirmed receipt yet.
OpenDocument domainOrder({
  int id = 412,
  DateTime? dueDate,
  bool noReceipt = false,
  int daysPastDue = 12,
  AgingBucket bucket = AgingBucket.days1to30,
  String total = '220000.00',
  String applied = '0.00',
  String balance = '220000.00',
  List<LinkedDocumentRef>? linked,
}) => OpenDocument(
  id: id,
  date: DateTime(2027, 1, 10),
  dueDate: noReceipt ? null : (dueDate ?? DateTime(2027, 2, 14)),
  daysPastDue: noReceipt ? 0 : daysPastDue,
  bucket: noReceipt ? AgingBucket.current : bucket,
  bucketWire: (noReceipt ? AgingBucket.current : bucket).wire,
  linked: noReceipt
      ? const []
      : (linked ?? const [LinkedDocumentRef(id: 88, label: 'CEN-88')]),
  currency: Currency.mxn,
  exchangeRate: Decimal.one,
  total: Decimal.parse(total),
  deductions: Decimal.zero,
  applied: Decimal.parse(applied),
  balance: Decimal.parse(balance),
);

ApplicablePayment domainSupplierPayment({
  int id = 212,
  String amount = '25000.00',
  String unapplied = '25000.00',
}) => ApplicablePayment(
  id: id,
  serial: 4,
  date: DateTime(2027, 2, 1),
  methodCode: 3,
  currency: Currency.mxn,
  amount: Decimal.parse(amount),
  unapplied: Decimal.parse(unapplied),
);

PartyAccount domainSupplierAccount({
  PartyAccountSummary? summary,
  List<OpenDocument>? documents,
  List<ApplicablePayment>? payments,
}) => PartyAccount(
  summary: summary ?? domainSupplierSummary(),
  documents:
      documents ??
      [
        domainOrder(),
        domainOrder(
          id: 431,
          dueDate: DateTime(2027, 3, 8),
          daysPastDue: 0,
          bucket: AgingBucket.current,
          total: '300000.00',
          applied: '80000.00',
          linked: const [
            LinkedDocumentRef(id: 95, label: 'CEN-95'),
            LinkedDocumentRef(id: 14, label: 'SUR-14'),
          ],
        ),
        domainOrder(id: 447, noReceipt: true, total: '200000.00'),
      ],
  payments: payments ?? [domainSupplierPayment()],
);

/// A page of two suppliers, one over its limit and one with none, and a
/// cutoff unless [cutoff] is null (before go-live).
AccountsPage defaultPayablesPage({
  List<PartyAccountSummary>? items,
  int? total,
  DateTime? cutoff,
  bool noCutoff = false,
}) {
  final rows =
      items ??
      [
        domainSupplierSummary(),
        domainSupplierSummary(
          partyId: 320,
          name: 'Pinturas Norte',
          owed: '184450.00',
          overdue: '0.00',
          credit: '0.00',
          net: '184450.00',
          creditLimit: null,
          utilization: null,
          availableCredit: null,
        ),
      ];
  return AccountsPage(
    items: rows,
    total: total ?? rows.length,
    scope: const AccountScope(allFacilities: true),
    totals: AccountTotals(
      owed: Decimal.parse('824450.00'),
      overdue: Decimal.parse('220000.00'),
      buckets: domainBuckets(current: '604450.00', d1: '220000.00'),
    ),
    cutoff: noCutoff ? null : (cutoff ?? DateTime(2027, 1, 4)),
  );
}
