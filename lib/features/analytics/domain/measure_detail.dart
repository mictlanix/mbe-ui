import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';

/// Which documents stand behind a measure (research R8).
class MeasureDetail {
  const MeasureDetail(
    this.kind, {
    this.flag,
    this.filter,
    this.lineLevelKind,
    this.reconciles = false,
  });

  final api.DetailKind kind;
  final api.DetailFlag? flag;

  /// A filter the measure always adds to the row's own (spec 088
  /// data-model "MeasureDetail"): `receivable_current` is the
  /// `aging_bucket=current` part of the balance.
  final ({api.DimensionKey dimension, String value})? filter;

  /// The kind used instead of [kind] when a dimension is line-level.
  final api.DetailKind? lineLevelKind;

  /// Whether the detail's `sums` equal the measure (SC-005).
  final bool reconciles;
}

const _orderOrLines = MeasureDetail(
  api.DetailKind.orders,
  lineLevelKind: api.DetailKind.lines,
);

/// The measure to documents map (research R8; spec 087 research R7 adds
/// movements, dead and slow stock; spec 088 research R6 adds the receivables
/// balances; spec 089 research R4 adds the payments measures; spec 090
/// research R8 adds the commissions measures; spec 091 research R9 the fiscal
/// and purchases measures). Every measure not listed (the receivables flows,
/// payables, ratios and averages) has no list, so its cell
/// is not tappable.
// simplified: a client-side map limited to the kinds spec 085 builds, because
// the server has no measure-to-detail map; when the server publishes one,
// read it from the catalog instead.
const Map<api.MeasureKey, MeasureDetail> kMeasureDetail = {
  api.MeasureKey.grossSales: MeasureDetail(
    api.DetailKind.lines,
    reconciles: true,
  ),
  api.MeasureKey.discounts: MeasureDetail(
    api.DetailKind.lines,
    reconciles: true,
  ),
  api.MeasureKey.unitsSold: MeasureDetail(
    api.DetailKind.lines,
    reconciles: true,
  ),
  api.MeasureKey.orders: MeasureDetail(
    api.DetailKind.orders,
    lineLevelKind: api.DetailKind.lines,
    reconciles: true,
  ),
  api.MeasureKey.netSales: _orderOrLines,
  api.MeasureKey.costedNetSales: _orderOrLines,
  api.MeasureKey.costOfSales: _orderOrLines,
  api.MeasureKey.grossMargin: _orderOrLines,
  api.MeasureKey.marginPct: _orderOrLines,
  api.MeasureKey.averageTicket: _orderOrLines,
  api.MeasureKey.refunds: MeasureDetail(
    api.DetailKind.refunds,
    reconciles: true,
  ),
  api.MeasureKey.unitsRefunded: MeasureDetail(
    api.DetailKind.refunds,
    reconciles: true,
  ),
  api.MeasureKey.onHand: MeasureDetail(api.DetailKind.stock, reconciles: true),
  api.MeasureKey.available: MeasureDetail(
    api.DetailKind.stock,
    reconciles: true,
  ),
  api.MeasureKey.stockValue: MeasureDetail(
    api.DetailKind.stock,
    reconciles: true,
  ),
  api.MeasureKey.suggestedQuantity: MeasureDetail(
    api.DetailKind.stock,
    reconciles: true,
  ),
  api.MeasureKey.uncostedQuantity: MeasureDetail(
    api.DetailKind.stock,
    flag: api.DetailFlag.uncosted,
  ),
  api.MeasureKey.unitsIn: MeasureDetail(
    api.DetailKind.movements,
    reconciles: true,
  ),
  api.MeasureKey.unitsOut: MeasureDetail(
    api.DetailKind.movements,
    reconciles: true,
  ),
  // The detail's total counts entries, not documents.
  api.MeasureKey.movementDocuments: MeasureDetail(api.DetailKind.movements),
  api.MeasureKey.deadStockQuantity: MeasureDetail(
    api.DetailKind.stock,
    flag: api.DetailFlag.dead,
    reconciles: true,
  ),
  api.MeasureKey.deadStockValue: MeasureDetail(
    api.DetailKind.stock,
    flag: api.DetailFlag.dead,
    reconciles: true,
  ),
  api.MeasureKey.slowStockQuantity: MeasureDetail(
    api.DetailKind.stock,
    flag: api.DetailFlag.slow,
    reconciles: true,
  ),
  api.MeasureKey.slowStockValue: MeasureDetail(
    api.DetailKind.stock,
    flag: api.DetailFlag.slow,
    reconciles: true,
  ),
  // The open credit orders at the period's end; `sums.amount` is the
  // balance (spec 088 research R1, R6).
  api.MeasureKey.receivable: MeasureDetail(
    api.DetailKind.receivables,
    reconciles: true,
  ),
  api.MeasureKey.receivableOverdue: MeasureDetail(
    api.DetailKind.receivables,
    flag: api.DetailFlag.overdue,
    reconciles: true,
  ),
  api.MeasureKey.receivableCurrent: MeasureDetail(
    api.DetailKind.receivables,
    filter: (dimension: api.DimensionKey.agingBucket, value: 'current'),
    reconciles: true,
  ),
  // A count of orders: the detail's sums are amounts, not the count.
  api.MeasureKey.openOrders: MeasureDetail(api.DetailKind.receivables),
  // The payments behind each payments figure (spec 089 research R4, the
  // contract's flag mapping): `sums.amount` is the money, `total` the count.
  api.MeasureKey.collected: MeasureDetail(
    api.DetailKind.payments,
    flag: api.DetailFlag.collected,
    reconciles: true,
  ),
  api.MeasureKey.payments: MeasureDetail(
    api.DetailKind.payments,
    flag: api.DetailFlag.collected,
    reconciles: true,
  ),
  api.MeasureKey.refundsPaidOut: MeasureDetail(
    api.DetailKind.payments,
    flag: api.DetailFlag.paidOut,
    reconciles: true,
  ),
  api.MeasureKey.storeCreditIssued: MeasureDetail(
    api.DetailKind.payments,
    flag: api.DetailFlag.storeCredit,
    reconciles: true,
  ),
  // The commission lines behind each commissions figure (spec 090 research
  // R8): `sums.amount` is the commission, `sums.base` the base, `total` the
  // count. A `(none)` label row's drill is `[""]`, which is inert like any
  // other empty value.
  api.MeasureKey.commission: MeasureDetail(
    api.DetailKind.commissionLines,
    reconciles: true,
  ),
  api.MeasureKey.commissionBase: MeasureDetail(
    api.DetailKind.commissionLines,
    reconciles: true,
  ),
  api.MeasureKey.commissionLines: MeasureDetail(
    api.DetailKind.commissionLines,
    reconciles: true,
  ),
  // Spec 091 research R9: the fiscal documents behind the invoicing figures
  // and the purchase lines behind the purchases figures. `payment_receipts`
  // adds the receipt type to the row's own filters. A count of orders over
  // lines does not reconcile; ratios, averages and `standalone_invoiced` have
  // no list.
  api.MeasureKey.invoiced: MeasureDetail(
    api.DetailKind.invoices,
    reconciles: true,
  ),
  api.MeasureKey.invoices: MeasureDetail(
    api.DetailKind.invoices,
    reconciles: true,
  ),
  api.MeasureKey.outputVat: MeasureDetail(
    api.DetailKind.invoices,
    reconciles: true,
  ),
  api.MeasureKey.paymentReceipts: MeasureDetail(
    api.DetailKind.invoices,
    filter: (
      dimension: api.DimensionKey.documentType,
      value: 'payment_receipt',
    ),
    reconciles: true,
  ),
  api.MeasureKey.uninvoicedSales: MeasureDetail(
    api.DetailKind.uninvoicedLines,
    reconciles: true,
  ),
  api.MeasureKey.purchases: MeasureDetail(
    api.DetailKind.purchases,
    reconciles: true,
  ),
  api.MeasureKey.purchaseQuantity: MeasureDetail(
    api.DetailKind.purchases,
    reconciles: true,
  ),
  api.MeasureKey.receivedQuantity: MeasureDetail(
    api.DetailKind.purchases,
    reconciles: true,
  ),
  api.MeasureKey.purchaseOrders: MeasureDetail(api.DetailKind.purchases),
};

/// The dimensions that group at line level, which switch orders to lines.
const _lineLevel = {
  api.DimensionKey.product,
  api.DimensionKey.brand,
  api.DimensionKey.model,
  api.DimensionKey.label,
};

/// The drill-down a tap on [measure] in [row] opens, or null when the
/// measure is unmapped, the row is Otros or Total (no keys), or the user may
/// not open that kind (FR-015, FR-016). [today] resolves a preset period.
///
/// A date row opens its own dates ([_bucketDates]) instead of a `date`
/// filter: the detail has no grain, so it reads a month's `2026-11-01` as that
/// one day and lists nothing. [grain] is the one the server used, which may
/// differ from the definition's (R13).
///
/// The measure's fixed filter joins the row's drill. Also null when the
/// drill holds an empty value, apart from the "(none)" sales agent row,
/// whose `[""]` lists the receivables without an agent (mbe-api#388; the
/// server's other empty values list nothing), or names the fixed filter's
/// dimension with another value (a 31-60 row's Al corriente: nothing to
/// list).
DetailQuery? cellTarget(
  ExploreRow row,
  api.MeasureKey measure,
  ExploreDefinition definition,
  AccessControlService access, {
  required DateTime today,
  api.Grain? grain,
}) {
  final detail = kMeasureDetail[measure];
  if (detail == null || row.keys.isEmpty) return null;
  if (row.drill.any(
    (f) => f.values.contains('') && f.dimension != api.DimensionKey.salesAgent,
  )) {
    return null;
  }
  final fixed = detail.filter;
  final drilled = fixed == null
      ? null
      : row.drill.where((f) => f.dimension == fixed.dimension).firstOrNull;
  if (drilled != null && !drilled.values.contains(fixed!.value)) return null;
  final lineLevel = definition.dimensions.any(_lineLevel.contains);
  final kind = lineLevel ? detail.lineLevelKind ?? detail.kind : detail.kind;
  if (!canOpenDetail(access, kind)) return null;
  var (start, end) = DashboardChoice(period: definition.period).resolve(today);
  final bucket = parseIsoDate(
    row.drill
        .where((f) => f.dimension == api.DimensionKey.date)
        .firstOrNull
        ?.values
        .singleOrNull,
  );
  if (bucket != null) {
    final (first, last) = _bucketDates(bucket, grain ?? definition.grain);
    if (first.isAfter(start)) start = first;
    if (last.isBefore(end)) end = last;
  }
  return DetailQuery(
    kind: kind,
    flag: detail.flag,
    start: start,
    end: end,
    facilityId: definition.facility,
    vat: definition.vatIncluded
        ? api.VatTreatment.included
        : api.VatTreatment.excluded,
    filters: [
      for (final f in row.drill)
        if (bucket == null || f.dimension != api.DimensionKey.date)
          for (final v in f.values) (dimension: f.dimension, value: v),
      if (fixed != null && drilled == null) fixed,
    ],
  );
}

/// The first and last day of the [grain] bucket that starts on [start].
(DateTime, DateTime) _bucketDates(DateTime start, api.Grain grain) => (
  start,
  switch (grain) {
    api.Grain.week => DateTime(start.year, start.month, start.day + 6),
    api.Grain.month => DateTime(start.year, start.month + 1, 0),
    api.Grain.quarter => DateTime(start.year, start.month + 3, 0),
    api.Grain.year => DateTime(start.year, 12, 31),
    _ => start,
  },
);

/// The drill-down a tap on the whole [row] opens: non-null only when at
/// least one chosen measure is mapped and every mapped measure's target is
/// the same (clarification Q3).
DetailQuery? rowTarget(
  ExploreRow row,
  ExploreDefinition definition,
  AccessControlService access, {
  required DateTime today,
  api.Grain? grain,
}) {
  DetailQuery? common;
  for (final m in definition.measures) {
    if (!kMeasureDetail.containsKey(m)) continue;
    final t = cellTarget(
      row,
      m,
      definition,
      access,
      today: today,
      grain: grain,
    );
    if (t == null || (common != null && t != common)) return null;
    common = t;
  }
  return common;
}
