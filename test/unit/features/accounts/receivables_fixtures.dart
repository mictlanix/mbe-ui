import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:decimal/decimal.dart';
import 'package:mbe_ui/core/domain/currency.dart';

/// Wire-shaped JSON for the spec 083 tests (mbe-api `schemas/accounts.py`).
/// Keys are the server's, so the mapper is exercised end to end.
const jsonHeaders = {
  Headers.contentTypeHeader: [Headers.jsonContentType],
};

Map<String, Object?> bucketsJson({
  String current = '56200.00',
  String d1 = '30000.00',
  String d2 = '10200.00',
  String d3 = '0.00',
  String d4 = '0.00',
}) => {'current': current, '1-30': d1, '31-60': d2, '61-90': d3, '90+': d4};

/// A customer with a limit of 85,000 who owes 96,400 across every facility:
/// over the limit (ratio 1.12), with credit of 1,500.
Map<String, Object?> summaryJson({
  int party = 7,
  String name = 'Constructora Rivera',
  int? salesAgent = 3,
  String? salesAgentName = 'Laura Paz',
  String owed = '96400.00',
  String overdue = '40200.00',
  Map<String, Object?>? buckets,
  String? oldest = '2026-08-14T00:00:00',
  String credit = '1500.00',
  String net = '94900.00',
  String? creditLimit = '85000.00',
  int? creditDays = 30,
  String owedCompany = '96400.00',
  String? utilization = '1.1341',
  String? availableCredit = '0.00',
}) => {
  'party': party,
  'name': name,
  'sales_agent': salesAgent,
  'sales_agent_name': salesAgentName,
  'owed': owed,
  'overdue': overdue,
  'buckets': buckets ?? bucketsJson(),
  'oldest': oldest,
  'credit': credit,
  'net': net,
  'credit_limit': creditLimit,
  'credit_days': creditDays,
  'owed_company': owedCompany,
  'utilization': utilization,
  'available_credit': availableCredit,
};

/// A customer with no credit limit: utilization and available credit are null.
Map<String, Object?> noLimitSummaryJson() => summaryJson(
  party: 8,
  name: 'Ferremat del Sureste',
  salesAgent: null,
  salesAgentName: null,
  owed: '51020.00',
  overdue: '0.00',
  buckets: bucketsJson(
    current: '51020.00',
    d1: '0.00',
    d2: '0.00',
    d3: '0.00',
    d4: '0.00',
  ),
  credit: '0.00',
  net: '51020.00',
  creditLimit: null,
  creditDays: null,
  owedCompany: '51020.00',
  utilization: null,
  availableCredit: null,
);

Map<String, Object?> pageJson({
  List<Map<String, Object?>>? items,
  int total = 2,
  int? facility,
  bool allFacilities = true,
  String? cutoff,
}) => {
  'items': items ?? [summaryJson(), noLimitSummaryJson()],
  'total': total,
  'scope': {'facility': facility, 'all_facilities': allFacilities},
  'totals': {
    'owed': '147420.00',
    'overdue': '40200.00',
    'buckets': bucketsJson(
      current: '107220.00',
      d1: '30000.00',
      d2: '10200.00',
    ),
  },
  'cutoff': cutoff,
};

Map<String, Object?> documentJson({
  int id = 881,
  int? serial = 881,
  String date = '2026-08-14T00:00:00',
  String? dueDate = '2026-09-13T00:00:00',
  int daysPastDue = 77,
  String bucket = '61-90',
  int? facility = 51,
  String? facilityCode = 'CEN',
  int? salesperson = 3,
  String? salespersonName,
  List<Map<String, Object?>>? linked,
  int currency = 0,
  String exchangeRate = '1.000000',
  String total = '20000.00',
  String deductions = '0.00',
  String applied = '10000.00',
  String balance = '10000.00',
}) => {
  'id': id,
  'serial': serial,
  'date': date,
  'due_date': dueDate,
  'days_past_due': daysPastDue,
  'bucket': bucket,
  'facility': facility,
  'facility_code': facilityCode,
  'salesperson': salesperson,
  'salesperson_name': salespersonName,
  'linked':
      linked ??
      [
        {'id': 1204, 'label': 'A-1204'},
      ],
  'currency': currency,
  'exchange_rate': exchangeRate,
  'total': total,
  'deductions': deductions,
  'applied': applied,
  'balance': balance,
};

Map<String, Object?> paymentJson({
  int id = 4410,
  int? serial = 17,
  int? method = 3,
  int currency = 0,
  String amount = '5000.00',
  String unapplied = '1500.00',
}) => {
  'id': id,
  'serial': serial,
  'date': '2026-11-25T10:30:00',
  'method': method,
  'currency': currency,
  'amount': amount,
  'unapplied': unapplied,
};

Map<String, Object?> detailJson({
  Map<String, Object?>? summary,
  List<Map<String, Object?>>? documents,
  List<Map<String, Object?>>? payments,
}) => {
  'summary': summary ?? summaryJson(),
  'documents': documents ?? [documentJson()],
  'payments': payments ?? [paymentJson()],
};

ResponseBody okJson(Object? body, [int code = 200]) =>
    ResponseBody.fromString(jsonEncode(body), code, headers: jsonHeaders);

/// A `facility.other_facility` refusal as `GET /accounts-receivable` sends it.
ResponseBody otherFacilityRefusal() => okJson({
  'type': 'about:blank',
  'title': 'Forbidden',
  'status': 403,
  'code': 'facility.other_facility',
  'params': {'resource': 'receivable'},
}, 403);

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _handler(options);

  @override
  void close({bool force = false}) {}
}

Dio fakeDio(Future<ResponseBody> Function(RequestOptions options) handler) =>
    Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = FakeHttpClientAdapter(handler);

// ---- domain values, for the tests that don't go through the wire ----

AgingBuckets domainBuckets({
  String current = '0',
  String d1 = '0',
  String d2 = '0',
  String d3 = '0',
  String d4 = '0',
}) => AgingBuckets(
  current: Decimal.parse(current),
  days1to30: Decimal.parse(d1),
  days31to60: Decimal.parse(d2),
  days61to90: Decimal.parse(d3),
  over90: Decimal.parse(d4),
);

PartyAccountSummary domainSummary({
  int partyId = 7,
  String name = 'Constructora Rivera',
  String owed = '96400.00',
  String overdue = '40200.00',
  String credit = '1500.00',
  String net = '94900.00',
  String? utilization = '1.1341',
  String? creditLimit = '85000.00',
  String? availableCredit = '0.00',
  String? salesAgentName = 'Laura Paz',
}) => PartyAccountSummary(
  partyId: partyId,
  name: name,
  salesAgentId: salesAgentName == null ? null : 3,
  salesAgentName: salesAgentName,
  owed: Decimal.parse(owed),
  overdue: Decimal.parse(overdue),
  buckets: domainBuckets(current: '56200.00', d1: '30000.00', d2: '10200.00'),
  oldest: DateTime(2026, 8, 14),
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

OpenDocument domainDocument({
  int id = 881,
  int? serial = 881,
  String? facilityCode = 'CEN',
  Currency currency = Currency.mxn,
  String total = '20000.00',
  String deductions = '0.00',
  String applied = '10000.00',
  String balance = '10000.00',
  int daysPastDue = 77,
  AgingBucket bucket = AgingBucket.days61to90,
  int? salespersonId = 3,
  String? salespersonName,
  DateTime? dueDate,
}) => OpenDocument(
  id: id,
  serial: serial,
  date: DateTime(2026, 8, 14),
  dueDate: dueDate ?? DateTime(2026, 9, 13),
  daysPastDue: daysPastDue,
  bucket: bucket,
  bucketWire: bucket.wire,
  facilityId: 51,
  facilityCode: facilityCode,
  salespersonId: salespersonId,
  salespersonName: salespersonName,
  linked: const [LinkedDocumentRef(id: 1204, label: 'A-1204')],
  currency: currency,
  exchangeRate: Decimal.one,
  total: Decimal.parse(total),
  deductions: Decimal.parse(deductions),
  applied: Decimal.parse(applied),
  balance: Decimal.parse(balance),
);

ApplicablePayment domainPayment({
  int id = 4410,
  Currency currency = Currency.mxn,
  String amount = '5000.00',
  String unapplied = '1500.00',
  int? methodCode = 3,
}) => ApplicablePayment(
  id: id,
  serial: 17,
  date: DateTime(2026, 11, 25, 10, 30),
  methodCode: methodCode,
  currency: currency,
  amount: Decimal.parse(amount),
  unapplied: Decimal.parse(unapplied),
);

PartyAccount domainAccount({
  PartyAccountSummary? summary,
  List<OpenDocument>? documents,
  List<ApplicablePayment>? payments,
}) => PartyAccount(
  summary: summary ?? domainSummary(),
  documents: documents ?? [domainDocument()],
  payments: payments ?? [domainPayment()],
);
