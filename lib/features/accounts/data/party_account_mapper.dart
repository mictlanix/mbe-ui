import 'package:decimal/decimal.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/domain/currency.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/accounts/domain/entities/party_account.dart';
import 'package:mbe_ui/features/analytics/data/history_missing.dart';

// Generated → domain for the shared party-account schemas (spec 083
// research R1). Accounts payable (#80) reuses them, so nothing here is
// customer-only except the fields documented as such.

/// An amount the server sent as a string. One that doesn't parse is a server
/// fault, never a guess.
Decimal _amount(String value) =>
    Decimal.tryParse(value) ?? (throw const AppError.server());

Decimal? _amountOrNull(String? value) => value == null ? null : _amount(value);

AgingBuckets mapBuckets(api.Buckets b) => AgingBuckets(
  current: _amount(b.current),
  days1to30: _amount(b.n130),
  days31to60: _amount(b.n3160),
  days61to90: _amount(b.n6190),
  over90: _amount(b.n90plus),
);

PartyAccountSummary mapSummary(api.PartySummary s) => PartyAccountSummary(
  partyId: s.party,
  name: s.name,
  salesAgentId: s.salesAgent,
  salesAgentName: s.salesAgentName,
  owed: _amount(s.owed),
  overdue: _amount(s.overdue),
  buckets: mapBuckets(s.buckets),
  oldest: s.oldest,
  credit: _amount(s.credit),
  net: _amount(s.net),
  creditLimit: _amountOrNull(s.creditLimit),
  creditDays: s.creditDays,
  owedCompany: _amount(s.owedCompany),
  utilization: _amountOrNull(s.utilization),
  availableCredit: _amountOrNull(s.availableCredit),
);

/// The server sends the three figures together, or null for all of them when
/// the month-end read was never recorded (mbe-api#435).
AccountTotals? _totals(api.AccountTotals t) =>
    switch ((t.owed, t.overdue, t.buckets)) {
      (final owed?, final overdue?, final buckets?) => AccountTotals(
        owed: _amount(owed),
        overdue: _amount(overdue),
        buckets: mapBuckets(buckets),
      ),
      _ => null,
    };

AccountsPage mapPage(api.AccountsSummaryResponse r) => AccountsPage(
  items: r.items.map(mapSummary).toList(),
  total: r.total,
  scope: AccountScope(
    facilityId: r.scope.facility,
    allFacilities: r.scope.allFacilities,
  ),
  totals: _totals(r.totals),
  cutoff: r.cutoff,
  asOf: r.asOf?.toDateTime(),
  missingMonthEnds: missingMonthEnds(r.warnings),
);

/// `CurrencyCode` is generated with members named after their wire numbers.
/// An unrecognised one reads as the base currency, as `currencyFromApi` does
/// in sales; a local copy keeps this feature from importing a sales entity.
Currency _currency(api.CurrencyCode value) => switch (value.name) {
  'number1' => Currency.usd,
  'number2' => Currency.eur,
  _ => Currency.mxn,
};

/// `PaymentMethod` members are named `number<code>`; null when absent or
/// unparseable, and the label falls back to the raw code (or none).
int? _methodCode(api.PaymentMethod? method) {
  final name = method?.name;
  if (name == null || !name.startsWith('number')) return null;
  return int.tryParse(name.substring('number'.length));
}

OpenDocument mapDocument(api.OpenDocument d) => OpenDocument(
  id: d.id,
  serial: d.serial,
  date: d.date,
  dueDate: d.dueDate,
  daysPastDue: d.daysPastDue,
  bucket: AgingBucket.fromWire(d.bucket),
  bucketWire: d.bucket,
  facilityId: d.facility,
  facilityCode: d.facilityCode,
  salespersonId: d.salesperson,
  salespersonName: d.salespersonName,
  linked: [
    for (final l in d.linked) LinkedDocumentRef(id: l.id, label: l.label),
  ],
  currency: _currency(d.currency),
  exchangeRate: _amount(d.exchangeRate),
  total: _amount(d.total),
  deductions: _amount(d.deductions),
  applied: _amount(d.applied),
  balance: _amount(d.balance),
);

ApplicablePayment mapPayment(api.AccountPayment p) => ApplicablePayment(
  id: p.id,
  serial: p.serial,
  date: p.date,
  methodCode: _methodCode(p.method),
  currency: _currency(p.currency),
  amount: _amount(p.amount),
  unapplied: _amount(p.unapplied),
);

PartyAccount mapAccount(api.PartyDetail d) => PartyAccount(
  summary: mapSummary(d.summary),
  documents: d.documents.map(mapDocument).toList(),
  payments: d.payments.map(mapPayment).toList(),
);

StatementEmailReceipt mapEmailReceipt(api.StatementEmailResponse r) =>
    StatementEmailReceipt(recipients: r.to.toList(), sentAt: r.sentAt);
