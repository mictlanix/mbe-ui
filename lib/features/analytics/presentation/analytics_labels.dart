import 'package:flutter/material.dart';
import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/domain/payment_method.dart';
import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart' show wireOf;
import 'package:mbe_ui/features/analytics/domain/entities/customer360.dart';
import 'package:mbe_ui/features/analytics/domain/explore_result.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_sources.dart'
    show kardexSourceLabel;
import 'package:mbe_ui/l10n/app_localizations.dart';

// The server's catalog labels are English, so the app keeps its own for every
// key it knows (research R10). An unknown key shows itself, so a tile the
// server adds later still appears without an app release.

/// A dashboard KPI's label by its server key.
String kpiLabel(AppLocalizations l10n, String key) => switch (key) {
  'net_sales' => l10n.analyticsKpiNetSales,
  'margin_pct' => l10n.analyticsKpiMarginPct,
  'cost_coverage' => l10n.analyticsKpiCostCoverage,
  'orders' => l10n.analyticsKpiOrders,
  'average_ticket' => l10n.analyticsKpiAverageTicket,
  'refunds' => l10n.analyticsKpiRefunds,
  'collected' => l10n.analyticsKpiCollected,
  'collected_today' => l10n.analyticsKpiCollectedToday,
  'stock_value' => l10n.analyticsKpiStockValue,
  'receivable_overdue' => l10n.analyticsKpiReceivableOverdue,
  'dso' => l10n.analyticsKpiDso,
  'uninvoiced_sales' => l10n.analyticsKpiUninvoicedSales,
  _ => key,
};

/// A dashboard series' label by its server key.
String seriesLabel(AppLocalizations l10n, String key) => switch (key) {
  'sales_over_time' => l10n.analyticsSeriesSalesOverTime,
  'sales_by_facility' => l10n.analyticsSeriesSalesByFacility,
  'sales_by_label' => l10n.analyticsSeriesSalesByLabel,
  'sales_by_brand' => l10n.analyticsSeriesSalesByBrand,
  'top_products' => l10n.analyticsSeriesTopProducts,
  'top_customers' => l10n.analyticsSeriesTopCustomers,
  'payment_mix' => l10n.analyticsSeriesPaymentMix,
  'heatmap' => l10n.analyticsSeriesHeatmap,
  'stock_value_by_facility' => l10n.analyticsSeriesStockValueByFacility,
  'receivable_overdue_trend' => l10n.analyticsSeriesReceivableOverdueTrend,
  'top_debtors' => l10n.analyticsSeriesTopDebtors,
  'collected_vs_due' => l10n.analyticsSeriesCollectedVsDue,
  'invoice_coverage' => l10n.analyticsSeriesInvoiceCoverage,
  _ => key,
};

/// An alert's label by its server key. `refund_rate` names its branch,
/// [facilityName], or the placeholder when there is none.
String alertLabel(AppLocalizations l10n, String key, {String? facilityName}) =>
    switch (key) {
      'overdue_credit_orders' => l10n.analyticsAlertOverdueCreditOrders,
      'lines_below_cost' => l10n.analyticsAlertLinesBelowCost,
      'lines_without_cost' => l10n.analyticsAlertLinesWithoutCost,
      'refund_rate' => l10n.analyticsAlertRefundRate(
        facilityName ?? emptyValuePlaceholder,
      ),
      'stock_outs' => l10n.analyticsAlertStockOuts,
      'below_reorder' => l10n.analyticsAlertBelowReorder,
      'dead_stock' => l10n.analyticsAlertDeadStock,
      'uncosted_stock' => l10n.analyticsAlertUncostedStock,
      'payables_overdue' => l10n.analyticsAlertPayablesOverdue,
      _ => key,
    };

/// A family's section heading.
String familyLabel(AppLocalizations l10n, AnalyticsFamily family) =>
    switch (family) {
      AnalyticsFamily.sales => l10n.analyticsFamilySales,
      AnalyticsFamily.payments => l10n.analyticsFamilyPayments,
      AnalyticsFamily.inventory => l10n.analyticsFamilyInventory,
      AnalyticsFamily.receivables => l10n.analyticsFamilyReceivables,
      AnalyticsFamily.payables => l10n.analyticsFamilyPayables,
      AnalyticsFamily.fiscal => l10n.analyticsFamilyFiscal,
    };

// Explorar and Reportes (spec 086, research R5): the app's own name for every
// measure and dimension key the generated client knows. A key it doesn't know
// shows the catalog's English label, then the raw key.

/// A measure's name by its wire key; [fallback] (the catalog's label) or the
/// key itself for an unknown key.
String measureLabel(AppLocalizations l10n, String key, [String? fallback]) =>
    switch (key) {
      'gross_sales' => l10n.analyticsMeasureGrossSales,
      'discounts' => l10n.analyticsMeasureDiscounts,
      'refunds' => l10n.analyticsMeasureRefunds,
      'credit_notes' => l10n.analyticsMeasureCreditNotes,
      'net_sales' => l10n.analyticsMeasureNetSales,
      'costed_net_sales' => l10n.analyticsMeasureCostedNetSales,
      'cost_coverage' => l10n.analyticsMeasureCostCoverage,
      'cost_of_sales' => l10n.analyticsMeasureCostOfSales,
      'gross_margin' => l10n.analyticsMeasureGrossMargin,
      'margin_pct' => l10n.analyticsMeasureMarginPct,
      'units_sold' => l10n.analyticsMeasureUnitsSold,
      'units_refunded' => l10n.analyticsMeasureUnitsRefunded,
      'units' => l10n.analyticsMeasureUnits,
      'orders' => l10n.analyticsMeasureOrders,
      'average_ticket' => l10n.analyticsMeasureAverageTicket,
      'collected' => l10n.analyticsMeasureCollected,
      'refunds_paid_out' => l10n.analyticsMeasureRefundsPaidOut,
      'store_credit_issued' => l10n.analyticsMeasureStoreCreditIssued,
      'payments' => l10n.analyticsMeasurePayments,
      'on_hand' => l10n.analyticsMeasureOnHand,
      'reserved' => l10n.analyticsMeasureReserved,
      'available' => l10n.analyticsMeasureAvailable,
      'in_transit' => l10n.analyticsMeasureInTransit,
      'stock_value' => l10n.analyticsMeasureStockValue,
      'stock_cost_coverage' => l10n.analyticsMeasureStockCostCoverage,
      'uncosted_quantity' => l10n.analyticsMeasureUncostedQuantity,
      'units_in' => l10n.analyticsMeasureUnitsIn,
      'units_out' => l10n.analyticsMeasureUnitsOut,
      'units_in_value' => l10n.analyticsMeasureUnitsInValue,
      'units_out_value' => l10n.analyticsMeasureUnitsOutValue,
      'movement_documents' => l10n.analyticsMeasureMovementDocuments,
      'sales_velocity' => l10n.analyticsMeasureSalesVelocity,
      'days_of_cover' => l10n.analyticsMeasureDaysOfCover,
      'stock_out_pairs' => l10n.analyticsMeasureStockOutPairs,
      'below_reorder_pairs' => l10n.analyticsMeasureBelowReorderPairs,
      'suggested_quantity' => l10n.analyticsMeasureSuggestedQuantity,
      'dead_stock_quantity' => l10n.analyticsMeasureDeadStockQuantity,
      'dead_stock_value' => l10n.analyticsMeasureDeadStockValue,
      'slow_stock_quantity' => l10n.analyticsMeasureSlowStockQuantity,
      'slow_stock_value' => l10n.analyticsMeasureSlowStockValue,
      'turnover' => l10n.analyticsMeasureTurnover,
      'days_of_inventory' => l10n.analyticsMeasureDaysOfInventory,
      'receivable' => l10n.analyticsMeasureReceivable,
      'receivable_current' => l10n.analyticsMeasureReceivableCurrent,
      'receivable_overdue' => l10n.analyticsMeasureReceivableOverdue,
      'open_orders' => l10n.analyticsMeasureOpenOrders,
      'credit_sales' => l10n.analyticsMeasureCreditSales,
      'collected_on_credit' => l10n.analyticsMeasureCollectedOnCredit,
      'due_in_period' => l10n.analyticsMeasureDueInPeriod,
      'due_collected' => l10n.analyticsMeasureDueCollected,
      'dso' => l10n.analyticsMeasureDso,
      'cei' => l10n.analyticsMeasureCei,
      'credit_limit' => l10n.analyticsMeasureCreditLimit,
      'credit_utilization' => l10n.analyticsMeasureCreditUtilization,
      'payable' => l10n.analyticsMeasurePayable,
      'payable_current' => l10n.analyticsMeasurePayableCurrent,
      'payable_overdue' => l10n.analyticsMeasurePayableOverdue,
      'open_purchase_orders' => l10n.analyticsMeasureOpenPurchaseOrders,
      'commission' => l10n.analyticsMeasureCommission,
      'commission_base' => l10n.analyticsMeasureCommissionBase,
      'commission_lines' => l10n.analyticsMeasureCommissionLines,
      'invoiced' => l10n.analyticsMeasureInvoiced,
      'invoices' => l10n.analyticsMeasureInvoices,
      'standalone_invoiced' => l10n.analyticsMeasureStandaloneInvoiced,
      'payment_receipts' => l10n.analyticsMeasurePaymentReceipts,
      'output_vat' => l10n.analyticsMeasureOutputVat,
      'invoiced_sales' => l10n.analyticsMeasureInvoicedSales,
      'uninvoiced_sales' => l10n.analyticsMeasureUninvoicedSales,
      'invoice_coverage' => l10n.analyticsMeasureInvoiceCoverage,
      'invoicing_lag' => l10n.analyticsMeasureInvoicingLag,
      'fiscal_documents' => l10n.analyticsMeasureFiscalDocuments,
      'credited' => l10n.analyticsMeasureCredited,
      'purchases' => l10n.analyticsMeasurePurchases,
      'purchase_quantity' => l10n.analyticsMeasurePurchaseQuantity,
      'received_quantity' => l10n.analyticsMeasureReceivedQuantity,
      'purchase_orders' => l10n.analyticsMeasurePurchaseOrders,
      'average_purchase_price' => l10n.analyticsMeasureAveragePurchasePrice,
      'average_sale_price' => l10n.analyticsMeasureAverageSalePrice,
      'purchase_sale_spread' => l10n.analyticsMeasurePurchaseSaleSpread,
      'purchase_sale_spread_pct' => l10n.analyticsMeasurePurchaseSaleSpreadPct,
      _ => fallback ?? key,
    };

/// A dimension's name by its wire key; [fallback] (the catalog's label) or the
/// key itself for an unknown key.
String dimensionLabel(AppLocalizations l10n, String key, [String? fallback]) =>
    switch (key) {
      'date' => l10n.analyticsDimensionDate,
      'weekday' => l10n.analyticsDimensionWeekday,
      'hour' => l10n.analyticsDimensionHour,
      'facility' => l10n.analyticsDimensionFacility,
      'point_of_sale' => l10n.analyticsDimensionPointOfSale,
      'salesperson' => l10n.analyticsDimensionSalesperson,
      'cash_session' => l10n.analyticsDimensionCashSession,
      'customer' => l10n.analyticsDimensionCustomer,
      'customer_type' => l10n.analyticsDimensionCustomerType,
      'product' => l10n.analyticsDimensionProduct,
      'brand' => l10n.analyticsDimensionBrand,
      'model' => l10n.analyticsDimensionModel,
      'label' => l10n.analyticsDimensionLabel,
      'payment_terms' => l10n.analyticsDimensionPaymentTerms,
      'payment_method' => l10n.analyticsDimensionPaymentMethod,
      'warehouse' => l10n.analyticsDimensionWarehouse,
      'movement_type' => l10n.analyticsDimensionMovementType,
      'supplier' => l10n.analyticsDimensionSupplier,
      'aging_bucket' => l10n.analyticsDimensionAgingBucket,
      'due_bucket' => l10n.analyticsDimensionDueBucket,
      'sales_agent' => l10n.analyticsDimensionSalesAgent,
      'commission_participation' =>
        l10n.analyticsDimensionCommissionParticipation,
      'commission_status' => l10n.analyticsDimensionCommissionStatus,
      'issuer' => l10n.analyticsDimensionIssuer,
      'document_status' => l10n.analyticsDimensionDocumentStatus,
      'document_type' => l10n.analyticsDimensionDocumentType,
      _ => fallback ?? key,
    };

/// A result row key's text: "Sin valor" for none, but "Sin agente" for an
/// empty sales agent or salesperson (spec 088 research R6: the server labels
/// it "(none)"); a movement type by the app's name for its number (the
/// server's label is an English word, such as `customer_refund`), or the
/// server's label when the value is not a number; an aging or due range by
/// the app's name (spec 088 research R6), or the server's label for a range
/// the app doesn't know; a weekday, payment method, type or status by the
/// app's name for its value (mbe-ui#506, #541); any other dimension by the
/// server's label.
String rowKeyLabel(AppLocalizations l10n, RowKey key) {
  final value = key.value;
  if ((value == null || value.isEmpty) &&
      (key.dimension == api.DimensionKey.salesAgent ||
          key.dimension == api.DimensionKey.salesperson)) {
    return l10n.analyticsNoAgent;
  }
  if (value == null) return l10n.analyticsExploreNoValue;
  final known = _knownValueLabel(l10n, key.dimension, value);
  if (known != null) return known;
  switch (key.dimension) {
    case api.DimensionKey.movementType:
      final type = int.tryParse(value);
      if (type != null) return kardexSourceLabel(l10n, type);
    case api.DimensionKey.agingBucket:
      if (AgingBucket.fromWire(value) case final b?) {
        return agingBucketLabel(l10n, b);
      }
    case api.DimensionKey.dueBucket:
      if (DueBucket.fromWire(value) case final b?) {
        return dueBucketLabel(l10n, b);
      }
    default:
      break;
  }
  return key.label;
}

/// The app's name for a value of a dimension with a fixed set of them, or null
/// for a value or a dimension it has no name for. The server labels these in
/// English or by number.
String? _knownValueLabel(
  AppLocalizations l10n,
  api.DimensionKey dimension,
  String value,
) => switch ((dimension, value)) {
  (api.DimensionKey.weekday, '1') => l10n.analyticsWeekdayMonday,
  (api.DimensionKey.weekday, '2') => l10n.analyticsWeekdayTuesday,
  (api.DimensionKey.weekday, '3') => l10n.analyticsWeekdayWednesday,
  (api.DimensionKey.weekday, '4') => l10n.analyticsWeekdayThursday,
  (api.DimensionKey.weekday, '5') => l10n.analyticsWeekdayFriday,
  (api.DimensionKey.weekday, '6') => l10n.analyticsWeekdaySaturday,
  (api.DimensionKey.weekday, '7') => l10n.analyticsWeekdaySunday,
  (api.DimensionKey.paymentMethod, _) => switch (int.tryParse(value)) {
    final code? when PaymentMethod.fromCode(code) != null => paymentMethodLabel(
      l10n,
      code,
    ),
    _ => null,
  },
  (api.DimensionKey.paymentTerms || api.DimensionKey.customerType, 'credit') =>
    l10n.posPaymentTermsCredit,
  (api.DimensionKey.paymentTerms, 'immediate') ||
  (api.DimensionKey.customerType, 'cash') => l10n.posPaymentTermsImmediate,
  (api.DimensionKey.documentType, 'invoice') => l10n.fiscalTypeInvoice,
  (api.DimensionKey.documentType, 'credit_note') => l10n.fiscalTypeCreditNote,
  (api.DimensionKey.documentType, 'payment_receipt') =>
    l10n.fiscalTypePaymentReceipt,
  (api.DimensionKey.documentStatus, 'stamped') => l10n.fiscalStatusStamped,
  (api.DimensionKey.documentStatus, 'cancelled') => l10n.fiscalStatusCancelled,
  (api.DimensionKey.documentStatus, 'pending') => l10n.fiscalStatusPending,
  (api.DimensionKey.commissionStatus, 'provisional') =>
    l10n.commissionProvisional,
  (api.DimensionKey.commissionStatus, 'closed') => l10n.commissionStatusClosed,
  _ => null,
};

/// An aging range's name: "Al corriente", "1–30 días" … "Más de 90 días".
String agingBucketLabel(AppLocalizations l10n, AgingBucket bucket) =>
    switch (bucket) {
      AgingBucket.current => l10n.receivablesColCurrent,
      AgingBucket.b1_30 => l10n.receivablesRange30,
      AgingBucket.b31_60 => l10n.receivablesRange60,
      AgingBucket.b61_90 => l10n.receivablesRange90,
      AgingBucket.b90Plus => l10n.receivablesRangeOver90,
    };

/// A due range's name: "Vencido", "Vence en 1–7 días" … "Vence en más de
/// 60 días".
String dueBucketLabel(AppLocalizations l10n, DueBucket bucket) =>
    switch (bucket) {
      DueBucket.overdue => l10n.receivablesColOverdue,
      DueBucket.d1_7 => l10n.receivablesDue7,
      DueBucket.d8_30 => l10n.receivablesDue30,
      DueBucket.d31_60 => l10n.receivablesDue60,
      DueBucket.d60Plus => l10n.receivablesDueOver60,
    };

/// A catalog family's heading in Explorar's measure list; an unknown family
/// shows its wire key.
String catalogFamilyLabel(AppLocalizations l10n, api.Family family) =>
    switch (family) {
      api.Family.sales => l10n.analyticsFamilySales,
      api.Family.cost => l10n.analyticsFamilyCost,
      api.Family.payments => l10n.analyticsFamilyPayments,
      api.Family.inventory => l10n.analyticsFamilyInventory,
      api.Family.receivables => l10n.analyticsFamilyReceivables,
      api.Family.payables => l10n.analyticsFamilyPayables,
      api.Family.commissions => l10n.analyticsFamilyCommissions,
      api.Family.fiscal => l10n.analyticsFamilyFiscal,
      api.Family.purchases => l10n.analyticsFamilyPurchases,
      _ => wireOf(family),
    };

/// A date grain's name.
String grainLabel(AppLocalizations l10n, api.Grain grain) => switch (grain) {
  api.Grain.day => l10n.analyticsGrainDay,
  api.Grain.week => l10n.analyticsGrainWeek,
  api.Grain.month => l10n.analyticsGrainMonth,
  api.Grain.quarter => l10n.analyticsGrainQuarter,
  api.Grain.year => l10n.analyticsGrainYear,
  _ => grain.name,
};

/// Each known KPI's tile icon.
const Map<String, IconData> kKpiIcons = {
  'net_sales': Icons.point_of_sale_outlined,
  'margin_pct': Icons.trending_up,
  'cost_coverage': Icons.fact_check_outlined,
  'orders': Icons.receipt_long_outlined,
  'average_ticket': Icons.shopping_basket_outlined,
  'refunds': Icons.assignment_return_outlined,
  'collected': Icons.payments_outlined,
  'collected_today': Icons.today_outlined,
  'stock_value': Icons.inventory_2_outlined,
  'receivable_overdue': Icons.schedule_outlined,
  'dso': Icons.hourglass_bottom_outlined,
  'uninvoiced_sales': Icons.description_outlined,
};

/// The icon of an unknown KPI.
const IconData kKpiFallbackIcon = Icons.insights_outlined;

/// A KPI's tile icon, [kKpiFallbackIcon] for an unknown key.
IconData kpiIcon(String key) => kKpiIcons[key] ?? kKpiFallbackIcon;

/// What a drill-down's rows are, as the `noun` of `analyticsDetailRows` and
/// `analyticsExportSummary` (#508).
String detailRowNoun(api.DetailKind kind, api.DetailFlag? flag) =>
    switch (kind) {
      api.DetailKind.orders || api.DetailKind.receivables => 'orders',
      api.DetailKind.lines ||
      api.DetailKind.uninvoicedLines ||
      api.DetailKind.purchases ||
      api.DetailKind.commissionLines => 'lines',
      api.DetailKind.refunds => 'refunds',
      api.DetailKind.stock => 'products',
      api.DetailKind.movements => 'movements',
      // The store credit issued and the refunds paid out are not payments.
      api.DetailKind.payments =>
        flag == null || flag == api.DetailFlag.collected
            ? 'payments'
            : 'records',
      _ => 'documents',
    };
