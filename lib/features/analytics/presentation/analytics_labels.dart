import 'package:flutter/material.dart';

import 'package:mbe_ui/core/formatting/app_formatters.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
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
