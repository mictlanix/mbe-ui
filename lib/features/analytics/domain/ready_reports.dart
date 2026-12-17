import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The three groups of Reportes (FR-017), in display order.
enum ReportGroup { ventas, productos, utilidad }

/// What a ready-made report opens (research R9).
sealed class ReportTarget {
  const ReportTarget();

  Set<NeedChoice> get needs;
}

/// Explorar with [template]. Its `needs` are each required before it runs.
class ExploreTarget extends ReportTarget {
  const ExploreTarget(this.template);

  final ExploreDefinition template;

  @override
  Set<NeedChoice> get needs => template.needs;
}

/// 085's drill-down of [kind]. When [needs] is not empty, the user picks at
/// least one of them before it opens (the choice dialog).
class DocumentTarget extends ReportTarget {
  const DocumentTarget(this.kind, {this.needs = const {}});

  final api.DetailKind kind;

  @override
  final Set<NeedChoice> needs;
}

/// One entry of Reportes (research R9, data-model.md). [id] is stable: spec
/// 8 keeps it.
class ReadyReport {
  const ReadyReport({
    required this.id,
    required this.group,
    required this.target,
  });

  final String id;
  final ReportGroup group;
  final ReportTarget target;

  Set<NeedChoice> get needs => target.needs;

  /// The localized title.
  String title(AppLocalizations l10n) => readyReportTitle(id, l10n);

  /// The listing rule (FR-019, clarification Q2).
  bool listed(ExploreCatalog catalog, AccessControlService access) {
    final target = this.target;
    switch (target) {
      case ExploreTarget(:final template):
        // Every measure must be in the user's catalog (so profit needs cost,
        // 37/38/39), and the user must be able to make every choice.
        return template.measures.every((m) => catalog.measure(m) != null) &&
            target.needs.every((n) => canPickNeed(access, n));
      case DocumentTarget(:final kind, :final needs):
        // SalesOrders (7) read for orders and lines, through canOpenDetail;
        // the dialog needs at least one picker it can show.
        return canOpenDetail(access, kind) &&
            (needs.isEmpty || needs.any((n) => canPickNeed(access, n)));
    }
  }

  /// Accent- and case-insensitive substring over the localized title
  /// (FR-020); a blank [query] matches every report.
  bool matches(String query, AppLocalizations l10n) {
    final q = plainLowercase(query.trim());
    return q.isEmpty || plainLowercase(title(l10n)).contains(q);
  }
}

/// Whether the user can use the picker for [need] (083's rule).
bool canPickNeed(AccessControlService access, NeedChoice need) =>
    switch (need) {
      // Customers (2) read: the picker lists the customer catalog.
      NeedChoice.customer => access.can(
        SystemObject.customers,
        AccessRight.read,
      ),
      // Employees (6) read, or an administrator: the picker lists salespeople.
      NeedChoice.salesperson =>
        access.isAdministrator ||
            access.can(SystemObject.employees, AccessRight.read),
    };

/// [reports] by group, groups in display order; a group with no report is
/// left out (FR-019).
Map<ReportGroup, List<ReadyReport>> groupReports(
  Iterable<ReadyReport> reports,
) => {
  for (final g in ReportGroup.values)
    if (reports.any((r) => r.group == g))
      g: [
        for (final r in reports)
          if (r.group == g) r,
      ],
};

/// The group's localized title.
String reportGroupTitle(ReportGroup group, AppLocalizations l10n) =>
    switch (group) {
      ReportGroup.ventas => l10n.analyticsReportsGroupSales,
      ReportGroup.productos => l10n.analyticsReportsGroupProducts,
      ReportGroup.utilidad => l10n.analyticsReportsGroupProfit,
    };

/// The localized title of the report [id]; the id itself for an unknown one.
String readyReportTitle(String id, AppLocalizations l10n) => switch (id) {
  'sales_by_day' => l10n.analyticsReportSalesByDay,
  'sales_by_month' => l10n.analyticsReportSalesByMonth,
  'sales_by_customer' => l10n.analyticsReportSalesByCustomer,
  'sales_by_salesperson' => l10n.analyticsReportSalesBySalesperson,
  'sales_refunds_by_salesperson' =>
    l10n.analyticsReportSalesRefundsBySalesperson,
  'orders_of_customer_or_salesperson' =>
    l10n.analyticsReportOrdersOfCustomerOrSalesperson,
  'lines_sold' => l10n.analyticsReportLinesSold,
  'sales_by_product' => l10n.analyticsReportSalesByProduct,
  'sales_by_brand' => l10n.analyticsReportSalesByBrand,
  'sales_by_model' => l10n.analyticsReportSalesByModel,
  'sales_by_label' => l10n.analyticsReportSalesByLabel,
  'products_by_salesperson' => l10n.analyticsReportProductsBySalesperson,
  'labels_by_salesperson' => l10n.analyticsReportLabelsBySalesperson,
  'brands_by_salesperson' => l10n.analyticsReportBrandsBySalesperson,
  'models_by_salesperson' => l10n.analyticsReportModelsBySalesperson,
  'units_sold_refunded_net' => l10n.analyticsReportUnitsSoldRefundedNet,
  'profit_by_customer' => l10n.analyticsReportProfitByCustomer,
  'profit_by_salesperson' => l10n.analyticsReportProfitBySalesperson,
  'profit_by_product' => l10n.analyticsReportProfitByProduct,
  'best_sellers_of_customer' => l10n.analyticsReportBestSellersOfCustomer,
  'best_sellers_of_salesperson' => l10n.analyticsReportBestSellersOfSalesperson,
  _ => id,
};

const _summary = [
  api.MeasureKey.netSales,
  api.MeasureKey.orders,
  api.MeasureKey.averageTicket,
];
const _salesUnits = [api.MeasureKey.netSales, api.MeasureKey.unitsSold];
const _profit = [
  api.MeasureKey.netSales,
  api.MeasureKey.costOfSales,
  api.MeasureKey.grossMargin,
  api.MeasureKey.marginPct,
  api.MeasureKey.costCoverage,
];
const _bestSellersSort = ExploreSort(key: 'units_sold', descending: true);

/// Every ready-made report, in display order (research R9). Templates carry
/// no period, so Este mes applies, except "Resumen de ventas por mes".
const kReadyReports = <ReadyReport>[
  // Ventas.
  ReadyReport(
    id: 'sales_by_day',
    group: ReportGroup.ventas,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _summary,
        dimensions: [api.DimensionKey.date],
        grain: api.Grain.day,
      ),
    ),
  ),
  ReadyReport(
    id: 'sales_by_month',
    group: ReportGroup.ventas,
    target: ExploreTarget(
      ExploreDefinition(
        period: PresetPeriod(PeriodPreset.thisYear),
        measures: _summary,
        dimensions: [api.DimensionKey.date],
      ),
    ),
  ),
  ReadyReport(
    id: 'sales_by_customer',
    group: ReportGroup.ventas,
    target: ExploreTarget(
      ExploreDefinition(
        measures: [api.MeasureKey.netSales, api.MeasureKey.orders],
        dimensions: [api.DimensionKey.customer],
        top: 25,
      ),
    ),
  ),
  ReadyReport(
    id: 'sales_by_salesperson',
    group: ReportGroup.ventas,
    target: ExploreTarget(
      ExploreDefinition(
        measures: [api.MeasureKey.netSales, api.MeasureKey.orders],
        dimensions: [api.DimensionKey.salesperson],
      ),
    ),
  ),
  ReadyReport(
    id: 'sales_refunds_by_salesperson',
    group: ReportGroup.ventas,
    target: ExploreTarget(
      ExploreDefinition(
        measures: [
          api.MeasureKey.grossSales,
          api.MeasureKey.refunds,
          api.MeasureKey.netSales,
        ],
        dimensions: [api.DimensionKey.salesperson],
      ),
    ),
  ),
  ReadyReport(
    id: 'orders_of_customer_or_salesperson',
    group: ReportGroup.ventas,
    target: DocumentTarget(
      api.DetailKind.orders,
      needs: {NeedChoice.customer, NeedChoice.salesperson},
    ),
  ),
  ReadyReport(
    id: 'lines_sold',
    group: ReportGroup.ventas,
    target: DocumentTarget(api.DetailKind.lines),
  ),
  // Ventas por producto.
  ReadyReport(
    id: 'sales_by_product',
    group: ReportGroup.productos,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _salesUnits,
        dimensions: [api.DimensionKey.product],
        top: 50,
      ),
    ),
  ),
  ReadyReport(
    id: 'sales_by_brand',
    group: ReportGroup.productos,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _salesUnits,
        dimensions: [api.DimensionKey.brand],
      ),
    ),
  ),
  ReadyReport(
    id: 'sales_by_model',
    group: ReportGroup.productos,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _salesUnits,
        dimensions: [api.DimensionKey.model],
      ),
    ),
  ),
  ReadyReport(
    id: 'sales_by_label',
    group: ReportGroup.productos,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _salesUnits,
        dimensions: [api.DimensionKey.label],
      ),
    ),
  ),
  ReadyReport(
    id: 'products_by_salesperson',
    group: ReportGroup.productos,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _salesUnits,
        dimensions: [api.DimensionKey.salesperson, api.DimensionKey.product],
      ),
    ),
  ),
  ReadyReport(
    id: 'labels_by_salesperson',
    group: ReportGroup.productos,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _salesUnits,
        dimensions: [api.DimensionKey.salesperson, api.DimensionKey.label],
      ),
    ),
  ),
  ReadyReport(
    id: 'brands_by_salesperson',
    group: ReportGroup.productos,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _salesUnits,
        dimensions: [api.DimensionKey.salesperson, api.DimensionKey.brand],
      ),
    ),
  ),
  ReadyReport(
    id: 'models_by_salesperson',
    group: ReportGroup.productos,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _salesUnits,
        dimensions: [api.DimensionKey.salesperson, api.DimensionKey.model],
      ),
    ),
  ),
  ReadyReport(
    id: 'units_sold_refunded_net',
    group: ReportGroup.productos,
    target: ExploreTarget(
      ExploreDefinition(
        measures: [
          api.MeasureKey.unitsSold,
          api.MeasureKey.unitsRefunded,
          api.MeasureKey.units,
        ],
        dimensions: [api.DimensionKey.product],
      ),
    ),
  ),
  // Utilidad y más vendidos. The profit reports need the cost measures,
  // which the catalog offers only with Cost (37/38/39).
  ReadyReport(
    id: 'profit_by_customer',
    group: ReportGroup.utilidad,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _profit,
        dimensions: [api.DimensionKey.customer],
      ),
    ),
  ),
  ReadyReport(
    id: 'profit_by_salesperson',
    group: ReportGroup.utilidad,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _profit,
        dimensions: [api.DimensionKey.salesperson],
      ),
    ),
  ),
  ReadyReport(
    id: 'profit_by_product',
    group: ReportGroup.utilidad,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _profit,
        dimensions: [api.DimensionKey.product],
      ),
    ),
  ),
  ReadyReport(
    id: 'best_sellers_of_customer',
    group: ReportGroup.utilidad,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _salesUnits,
        dimensions: [api.DimensionKey.product],
        top: 20,
        sort: _bestSellersSort,
        needs: {NeedChoice.customer},
      ),
    ),
  ),
  ReadyReport(
    id: 'best_sellers_of_salesperson',
    group: ReportGroup.utilidad,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _salesUnits,
        dimensions: [api.DimensionKey.product],
        top: 20,
        sort: _bestSellersSort,
        needs: {NeedChoice.salesperson},
      ),
    ),
  ),
];
