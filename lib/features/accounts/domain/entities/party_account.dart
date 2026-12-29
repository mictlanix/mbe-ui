import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:mbe_ui/core/domain/currency.dart';

part 'party_account.freezed.dart';

/// Where an open document sits in the aging report (spec 083 data-model).
/// The server sends the wire keys `current`, `1-30`, `31-60`, `61-90` and
/// `90+`; anything else maps to [unknown] and is shown raw rather than guessed.
enum AgingBucket {
  current('current'),
  days1to30('1-30'),
  days31to60('31-60'),
  days61to90('61-90'),
  over90('90+'),
  unknown('');

  const AgingBucket(this.wire);

  final String wire;

  static AgingBucket fromWire(String value) {
    for (final bucket in AgingBucket.values) {
      if (bucket != AgingBucket.unknown && bucket.wire == value) return bucket;
    }
    return AgingBucket.unknown;
  }
}

/// The five aging buckets. The server guarantees they add up to `owed`
/// (SC-001); the UI never recomputes them (FR-018).
@freezed
abstract class AgingBuckets with _$AgingBuckets {
  const factory AgingBuckets({
    required Decimal current,
    required Decimal days1to30,
    required Decimal days31to60,
    required Decimal days61to90,
    required Decimal over90,
  }) = _AgingBuckets;
}

/// One customer with an open credit order in scope: a summary row, and the
/// head of that customer's account. Money is as the server gives it (FR-018).
@freezed
abstract class PartyAccountSummary with _$PartyAccountSummary {
  const PartyAccountSummary._();

  const factory PartyAccountSummary({
    required int partyId,
    required String name,

    /// `customer.salesperson`. Customers only.
    int? salesAgentId,
    String? salesAgentName,
    required Decimal owed,
    required Decimal overdue,
    required AgingBuckets buckets,
    DateTime? oldest,

    /// The unapplied amount of the customer's payments.
    required Decimal credit,

    /// Owed less credit. Negative when credit exceeds what is owed.
    required Decimal net,

    /// Null or 0 means "no limit"; the server sends null for both.
    Decimal? creditLimit,
    int? creditDays,

    /// What the customer owes across every facility. The base of
    /// [utilization].
    required Decimal owedCompany,

    /// A ratio, `owedCompany / creditLimit` (1.12 is 112 %). Null with no limit.
    Decimal? utilization,
    Decimal? availableCredit,
  }) = _PartyAccountSummary;

  /// Past the credit limit. Exactly 100 % is not over it.
  bool get overLimit {
    final value = utilization;
    return value != null && value > Decimal.one;
  }
}

/// The scope a receivables page covers: one facility, or all of them.
@freezed
abstract class AccountScope with _$AccountScope {
  const factory AccountScope({int? facilityId, required bool allFacilities}) =
      _AccountScope;
}

/// Totals over every row in the current filter, not just the page.
@freezed
abstract class AccountTotals with _$AccountTotals {
  const factory AccountTotals({
    required Decimal owed,
    required Decimal overdue,
    required AgingBuckets buckets,
  }) = _AccountTotals;
}

/// One page of the receivables or payables summary (spec 084 research R2).
@freezed
abstract class AccountsPage with _$AccountsPage {
  const factory AccountsPage({
    required List<PartyAccountSummary> items,

    /// Rows across every page.
    required int total,
    required AccountScope scope,

    /// Null on receivables when the as-of month-end was never recorded:
    /// nothing to total, not 0 (mbe-api#435). Payables always send it.
    AccountTotals? totals,

    /// The supplier-balance cutoff (spec 032): only orders confirmed on or
    /// after it count. Always null on receivables. Null on payables means
    /// balances start at go-live, so there is nothing to list yet.
    DateTime? cutoff,

    /// Receivables only: the day the balances are at, today or the stored
    /// month-end an as-of day read (mbe-api#388). Null on payables.
    DateTime? asOf,

    /// Receivable month-ends never recorded: the list is then empty (#556).
    @Default(<DateTime>[]) List<DateTime> missingMonthEnds,
  }) = _AccountsPage;
}

/// An invoice (or other document) linked to an open order.
@freezed
abstract class LinkedDocumentRef with _$LinkedDocumentRef {
  const factory LinkedDocumentRef({required int id, required String label}) =
      _LinkedDocumentRef;
}

/// One open credit order, oldest due first as the server sends them.
@freezed
abstract class OpenDocument with _$OpenDocument {
  const OpenDocument._();

  const factory OpenDocument({
    /// The sale id: the link target and what an application is made against.
    required int id,
    int? serial,
    required DateTime date,
    DateTime? dueDate,

    /// 0 when not yet due.
    required int daysPastDue,
    required AgingBucket bucket,

    /// The bucket as the server sent it, shown when [bucket] is unknown.
    required String bucketWire,
    int? facilityId,
    String? facilityCode,
    int? salespersonId,

    /// The server's `salesperson_name` (mbe-api#363). Null from an older
    /// server, which falls back to the employee-list lookup.
    String? salespersonName,
    @Default(<LinkedDocumentRef>[]) List<LinkedDocumentRef> linked,
    required Currency currency,
    required Decimal exchangeRate,
    required Decimal total,

    /// Refunds and credit notes.
    required Decimal deductions,
    required Decimal applied,
    required Decimal balance,
  }) = _OpenDocument;

  /// `<facility code>-<serial>`, or `#<id>` when either is missing.
  String get folio =>
      facilityCode != null && serial != null ? '$facilityCode-$serial' : '#$id';
}

/// A customer payment with something left to apply.
@freezed
abstract class ApplicablePayment with _$ApplicablePayment {
  const factory ApplicablePayment({
    required int id,
    int? serial,
    required DateTime date,

    /// The wire code. An unknown code shows raw (`paymentMethodLabel`).
    int? methodCode,
    required Currency currency,
    required Decimal amount,
    required Decimal unapplied,
  }) = _ApplicablePayment;
}

/// A customer's account: the figures, the open orders and the payments that
/// can be applied.
@freezed
abstract class PartyAccount with _$PartyAccount {
  const factory PartyAccount({
    required PartyAccountSummary summary,
    required List<OpenDocument> documents,
    required List<ApplicablePayment> payments,
  }) = _PartyAccount;
}

/// What the server confirms after emailing a statement. [recipients] are as
/// the server normalised them; [sentAt] is the recorded wall-clock time.
@freezed
abstract class StatementEmailReceipt with _$StatementEmailReceipt {
  const factory StatementEmailReceipt({
    required List<String> recipients,
    required DateTime sentAt,
  }) = _StatementEmailReceipt;
}
