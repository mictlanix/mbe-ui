import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;
import 'package:mbe_api_client/mbe_api_client.dart' show DateTimeToDate;

import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/range_period.dart';

part 'customer360.freezed.dart';

/// A receivable's aging range. Declaration order is display order; [wire] is
/// the server's `aging_bucket` value (spec 088 data-model.md).
enum AgingBucket {
  current('current'),
  b1_30('1-30'),
  b31_60('31-60'),
  b61_90('61-90'),
  b90Plus('90+');

  const AgingBucket(this.wire);

  final String wire;

  static AgingBucket? fromWire(String? value) =>
      values.where((b) => b.wire == value).firstOrNull;
}

/// A receivable's due range. Declaration order is display order.
enum DueBucket {
  overdue('overdue'),
  d1_7('1-7'),
  d8_30('8-30'),
  d31_60('31-60'),
  d60Plus('60+');

  const DueBucket(this.wire);

  final String wire;

  static DueBucket? fromWire(String? value) =>
      values.where((b) => b.wire == value).firstOrNull;
}

/// Cliente 360's addressable state. URL keys: `from`, `to`, `period`,
/// `facility`; the customer is the path. Defaults are left out.
@freezed
abstract class Customer360Query with _$Customer360Query {
  const Customer360Query._();

  const factory Customer360Query({
    required int customerId,
    required DateTime start,
    required DateTime end,

    /// The pressed preset, when the dates alone would mean another (#564).
    RangePeriod? period,

    /// Null: the server scopes.
    int? facilityId,
  }) = _Customer360Query;

  /// The default range: the 1st of the month 11 months back, to [today].
  static ({DateTime start, DateTime end}) defaultRange(DateTime today) => (
    start: DateTime(today.year, today.month - 11, 1),
    end: DateTime(today.year, today.month, today.day),
  );

  /// Total. A missing or invalid date takes the default; a range whose end
  /// precedes its start takes the default for both.
  factory Customer360Query.fromQuery(
    ListQuery query,
    int customerId,
    DateTime today,
  ) {
    final fallback = defaultRange(today);
    var start = parseIsoDate(query.facet('from')) ?? fallback.start;
    var end = parseIsoDate(query.facet('to')) ?? fallback.end;
    if (end.isBefore(start)) {
      start = fallback.start;
      end = fallback.end;
    }
    return Customer360Query(
      customerId: customerId,
      start: start,
      end: end,
      period: RangePeriod.fromWire(query.facet('period')),
      facilityId: int.tryParse(query.facet('facility') ?? ''),
    );
  }

  /// The URL query; a range equal to the default for [today] is left out,
  /// unless [period] says it is not the default the user chose.
  ListQuery toQuery(DateTime today) {
    final d = defaultRange(today);
    return const ListQuery()
        .withFacet(
          'from',
          start == d.start && period == null ? null : formatIsoDate(start),
        )
        .withFacet(
          'to',
          end == d.end && period == null ? null : formatIsoDate(end),
        )
        .withFacet('period', period?.wire)
        .withFacet('facility', facilityId?.toString());
  }

  /// What the figures read: the pressed preset changes none of them.
  Customer360Query get requestKey => copyWith(period: null);

  /// The request for the read and the export alike.
  api.AnalyticsCustomerRequest toRequest() => api.AnalyticsCustomerRequest(
    (b) => b
      ..customer = customerId
      ..start = start.toDate()
      ..end = end.toDate()
      ..facility = facilityId,
  );
}

/// The sales section's figures, as the server sent them. A key the server
/// left out is absent (the user may not see it: collected needs payments,
/// margin needs cost), which differs from a key sent as null (no value).
/// Read them through the getters and [has].
@freezed
abstract class Customer360Sales with _$Customer360Sales {
  const Customer360Sales._();

  const factory Customer360Sales({
    /// By wire measure key: `net_sales`, `refunds`, `collected`,
    /// `gross_margin`, `margin_pct`, `cost_coverage`.
    required Map<String, String?> values,

    /// Against the previous period, by measure key; empty without one.
    required Map<String, String?> change,
  }) = _Customer360Sales;

  bool has(String key) => values.containsKey(key);

  String? get netSales => values['net_sales'];
  String? get refunds => values['refunds'];
  String? get collected => values['collected'];
  String? get grossMargin => values['gross_margin'];
  String? get marginPct => values['margin_pct'];

  /// The share of the net sales the margin covers, when it is not all of
  /// them: the lines with no recorded cost are left out (#577).
  String? get partialCostCoverage {
    final coverage = values['cost_coverage'];
    final parsed = coverage == null ? null : Decimal.tryParse(coverage);
    return parsed != null && parsed < Decimal.one ? coverage : null;
  }

  String? get netSalesChange => change['net_sales'];

  bool get hasCollected => has('collected');
  bool get hasMargin => has('gross_margin') || has('margin_pct');
}

/// The receivable section: the balance by aging range at [day], which is
/// today when the period ends today or later, else the stored month-end on
/// or before the period's end (mbe-api#388). A range the server left out is
/// absent from [ranges], never zero.
@freezed
abstract class Customer360Aging with _$Customer360Aging {
  const factory Customer360Aging({
    /// The day the server read the balance at (its definition's end).
    required DateTime day,

    /// The ranges sent, in [AgingBucket] order, with their balance.
    required Map<AgingBucket, String?> ranges,

    /// Each range's share, only where the server sent it.
    required Map<AgingBucket, String?> shares,
    required String? receivable,
    required String? current,
    required String? overdue,
  }) = _Customer360Aging;
}

/// One of the customer's most bought products.
@freezed
abstract class CustomerTopProduct with _$CustomerTopProduct {
  const factory CustomerTopProduct({
    required int? productId,
    required String? code,
    required String name,
    required String? netSales,
    required String? units,
  }) = _CustomerTopProduct;
}

/// The top products and the rest, "Otros".
@freezed
abstract class Customer360TopProducts with _$Customer360TopProducts {
  const factory Customer360TopProducts({
    required List<CustomerTopProduct> items,
    required String? others,
    required String? othersUnits,
  }) = _Customer360TopProducts;
}

/// Cliente 360, mapped from `AnalyticsCustomerResponse`. A null section was
/// left out by the server (the user lacks its family) and is not shown.
@freezed
abstract class Customer360 with _$Customer360 {
  const factory Customer360({
    required DateTime asOf,
    required int customerId,
    required String customerName,
    required DateTime start,
    required DateTime end,
    required Customer360Sales? sales,
    required Customer360Aging? aging,
    required Customer360TopProducts? topProducts,
    required DateTime? lastPurchase,
    required String? ordersPerMonth,

    /// Null with fewer than two orders in the 12 months.
    required String? daysBetweenOrders,

    /// Company-wide, whatever the user's branch scope, at [Customer360Aging.day].
    required String? creditLimit,
    required String? creditUtilization,

    /// What the customer owes across every branch, the balance
    /// [creditUtilization] reads; a branch's balance can be less.
    required String? owedCompany,

    /// Receivable month-ends never recorded: figures read there are null (#556).
    @Default(<DateTime>[]) List<DateTime> missingMonthEnds,
  }) = _Customer360;
}
