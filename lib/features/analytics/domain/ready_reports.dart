import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/domain/explore_definition.dart';
import 'package:mbe_ui/features/analytics/domain/export_job.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

/// The groups of Reportes (FR-017), in display order; spec 087 adds
/// Inventario after Utilidad, spec 088 Clientes y cobranza after it.
enum ReportGroup {
  ventas,
  productos,
  utilidad,
  inventario,
  cobranza,
  // Spec 089: Pagos recibidos and Descargas, after Clientes y cobranza.
  pagos,
  descargas,
  // Spec 090: Comisiones, after Descargas.
  comisiones,
  // Spec 091: Fiscal y proveedores, after Comisiones.
  fiscal,
}

/// What the user picked in the choice dialog: at least one is set.
typedef ReportChoice = ({int? customerId, int? salespersonId, int? supplierId});

/// What a ready-made report opens (research R9).
sealed class ReportTarget {
  const ReportTarget();

  Set<NeedChoice> get needs;
}

/// Explorar with [template]. Its `needs` are each required before it runs.
class ExploreTarget extends ReportTarget {
  const ExploreTarget(
    this.template, {
    this.lastMonths,
    this.completeMonths = false,
  });

  final ExploreDefinition template;

  /// When set, the period is the [lastMonths] months ending [definition]'s
  /// `today`, a custom range the template can't hold as a constant.
  final int? lastMonths;

  /// With [lastMonths], the period is the last [lastMonths] whole months,
  /// ending at the last month-end (spec 088 research R9).
  final bool completeMonths;

  @override
  Set<NeedChoice> get needs => template.needs;

  /// The definition Explorar opens with on [today].
  ExploreDefinition definition(DateTime today) {
    final months = lastMonths;
    if (months == null) return template;
    if (completeMonths) {
      return template.copyWith(
        period: CustomPeriod(
          DateTime(today.year, today.month - months),
          DateTime(today.year, today.month, 0),
        ),
      );
    }
    final end = DateTime(today.year, today.month, today.day);
    return template.copyWith(
      period: CustomPeriod(
        DateTime(end.year, end.month - months, end.day + 1),
        end,
      ),
    );
  }
}

/// 085's drill-down of [kind]. When [needs] is not empty, the user picks at
/// least one of them before it opens (the choice dialog).
class DocumentTarget extends ReportTarget {
  const DocumentTarget(this.kind, {this.needs = const {}});

  final api.DetailKind kind;

  @override
  final Set<NeedChoice> needs;
}

/// Another screen at [location], listed when [gate] lets the user open it
/// (spec 087 research R8). When [needs] is not empty (spec 088 research R9),
/// the user makes those choices first and [chosenLocation] builds the
/// address from them.
class ScreenTarget extends ReportTarget {
  const ScreenTarget({
    required this.location,
    required this.gate,
    this.needs = const {},
    this.chosenLocation,
    this.datedLocation,
  });

  /// The address, or the screen's base when [chosenLocation] builds it.
  final String location;
  final bool Function(AccessControlService access) gate;

  @override
  final Set<NeedChoice> needs;

  final String Function(ReportChoice choice)? chosenLocation;

  /// Builds the address from today, for a screen opened on a period of its
  /// own, such as Pagos for the last complete month (spec 089 research R8).
  final String Function(DateTime today)? datedLocation;

  /// Where a target with no needs goes on [today].
  String locationOn(DateTime today) => datedLocation?.call(today) ?? location;

  /// Where the report goes after [choice] (none for a target with no needs).
  String locationFor(ReportChoice? choice) =>
      switch ((chosenLocation, choice)) {
        (final build?, final choice?) => build(choice),
        _ => location,
      };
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
      case ScreenTarget(:final gate, :final needs):
        // A choice target also needs every picker it asks for.
        return gate(access) && needs.every((n) => canPickNeed(access, n));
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
bool canPickNeed(
  AccessControlService access,
  NeedChoice need,
) => switch (need) {
  // Customers (2) read: the picker lists the customer catalog.
  NeedChoice.customer => access.can(SystemObject.customers, AccessRight.read),
  // Employees (6) read, or an administrator: the picker lists salespeople.
  NeedChoice.salesperson =>
    access.isAdministrator ||
        access.can(SystemObject.employees, AccessRight.read),
  // Suppliers (3) read: the picker lists the supplier catalog.
  NeedChoice.supplier => access.can(SystemObject.suppliers, AccessRight.read),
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
      ReportGroup.inventario => l10n.analyticsReportsGroupInventory,
      ReportGroup.cobranza => l10n.analyticsReportsGroupCobranza,
      ReportGroup.pagos => l10n.analyticsReportsGroupPayments,
      ReportGroup.descargas => l10n.analyticsReportsGroupDownloads,
      ReportGroup.comisiones => l10n.analyticsReportsGroupCommissions,
      ReportGroup.fiscal => l10n.analyticsReportsGroupFiscal,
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
  'lowest_profit_customers' => l10n.analyticsReportLowestProfitCustomers,
  'lowest_profit_products' => l10n.analyticsReportLowestProfitProducts,
  'best_sellers_of_customer' => l10n.analyticsReportBestSellersOfCustomer,
  'best_sellers_of_salesperson' => l10n.analyticsReportBestSellersOfSalesperson,
  'stock_valued' => l10n.analyticsReportStockValued,
  'stock_reorder' => l10n.analyticsReportStockReorder,
  'stock_outs' => l10n.analyticsReportStockOut,
  'stock_dead' => l10n.analyticsReportStockDead,
  'stock_slow' => l10n.analyticsReportStockSlow,
  'stock_turnover' => l10n.analyticsReportInventoryTurnover,
  'kardex' => l10n.navInventoryKardex,
  'movements_summary' => l10n.analyticsReportMovementsSummary,
  'receivables_aging' => l10n.analyticsReportReceivablesAging,
  'collection_performance' => l10n.analyticsReportCollectionPerformance,
  'receivables_month_end' => l10n.analyticsReportReceivablesMonthEnd,
  'credit_collection_by_month' => l10n.analyticsReportCreditCollectionByMonth,
  'customer_360' => l10n.customer360Title,
  'payments_received' => l10n.analyticsReportPaymentsReceived,
  'payments_summary' => l10n.analyticsReportPaymentsSummary,
  'csv_downloads' => l10n.analyticsReportCsvDownloads,
  'commissions_by_agent' => l10n.analyticsReportCommissionsByAgent,
  'commissions_by_label' => l10n.analyticsReportCommissionsByLabel,
  'commissions_by_participation' =>
    l10n.analyticsReportCommissionsByParticipation,
  'commissions_last_six' => l10n.analyticsReportCommissionsLastSix,
  'fiscal_month' => l10n.analyticsReportFiscalMonth,
  'fiscal_documents' => l10n.analyticsReportFiscalDocuments,
  'uninvoiced_sales' => l10n.analyticsReportUninvoicedSales,
  'purchases_by_supplier' => l10n.analyticsReportPurchasesBySupplier,
  'purchase_price_history' => l10n.analyticsReportPurchasePriceHistory,
  'products_by_supplier' => l10n.analyticsReportProductsBySupplier,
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
// Highest profit first. With a Top the losses fall into Otros, so the reports
// with the lowest profit list them (#528).
const _profitSort = ExploreSort(key: 'gross_margin', descending: true);
const _lowestProfitSort = ExploreSort(key: 'gross_margin', descending: false);
const _bestSellersSort = ExploreSort(key: 'units_sold', descending: true);

/// Warehouse stock report (67) read: Existencias's route gate.
bool _canReadStock(AccessControlService access) =>
    access.can(SystemObject.warehouseStockReport, AccessRight.read);

/// Existencias valorizadas also needs the cost family (37/38/39), without
/// which Existencias shows no value.
bool _canReadValuedStock(AccessControlService access) =>
    _canReadStock(access) && holdsCost(access);

/// Kardex (32) read: the Kardex's route gate.
bool _canReadKardex(AccessControlService access) =>
    access.can(SystemObject.kardex, AccessRight.read);

/// Every ready-made report, in display order (research R9). Templates carry
/// no period, so Este mes applies, except "Resumen de ventas por mes",
/// "Resumen de movimientos" (Mes pasado) and "Rotación de inventario" (the
/// last 12 months).
// Existencias and Kardex locations. The domain layer may not import the
// inventory screens that own these paths; ready_reports_test pins them to
// `stockPath` and `kardexPath`.
const _stockPath = '/inventory/stock';
const _kardexPath = '/inventory/kardex';

// Cuentas por cobrar and Cliente 360, likewise pinned to `receivablesPath`,
// `analyticsCustomersPath` and `customer360Path`.
const _receivablesPath = '/sales/receivables';
const _customersPath = '/analytics/customers';

// Comisiones, likewise pinned to `commissionsPath`.
const _commissionsPath = '/commissions';
const _fiscalPath = '/analytics/fiscal';

// The Products list, which Productos por proveedor opens filtered.
const _productsPath = '/products';

/// Accounts receivable (18) read: Cuentas por cobrar's route gate (spec 083).
bool _canReadReceivables(AccessControlService access) =>
    access.can(SystemObject.accountsReceivable, AccessRight.read);

// Pagos and Descargas CSV, likewise pinned to `paymentsPath` and
// `analyticsDownloadsPath`.
const _paymentsPath = '/sales/payments';
const _downloadsPath = '/analytics/downloads';

/// CustomerPayments (8) read: Pagos' route gate (spec 054).
bool _canReadPayments(AccessControlService access) =>
    access.can(SystemObject.customerPayments, AccessRight.read);

/// Pagos also showing its summary: the payments family (33 or 109).
bool _canReadPaymentsSummary(AccessControlService access) =>
    _canReadPayments(access) &&
    heldFamilies(access).contains(AnalyticsFamily.payments);

/// CSV downloads (113) read: Descargas CSV's route gate.
bool _canDownloadCsv(AccessControlService access) =>
    access.can(SystemObject.downloadCSVFiles, AccessRight.read);

/// Pagos for the last complete month before [today], in its own address
/// keys (`date-from`, `date-to`, `yyyy-MM-dd`).
String paymentsLastMonthLocation(DateTime today) {
  final (start, end) = const DashboardChoice(
    period: PresetPeriod(PeriodPreset.lastMonth),
  ).resolve(today);
  return '$_paymentsPath?date-from=${formatIsoDate(start)}'
      '&date-to=${formatIsoDate(end)}';
}

/// Comisiones del mes for the last complete month before [today], with the
/// grouping [groupBy] (`label`, `participation`; none for the default,
/// by agent). The month is `/commissions/{year}/{month}`; the domain layer
/// may not import the commissions screens, so the path is pinned to
/// `commissionsPath` by ready_reports_test (spec 090 research R11).
String commissionsLastMonthLocation(DateTime today, {String? groupBy}) {
  final (start, _) = const DashboardChoice(
    period: PresetPeriod(PeriodPreset.lastMonth),
  ).resolve(today);
  final path = '$_commissionsPath/${start.year}/${start.month}';
  return groupBy == null ? path : '$path?group=$groupBy';
}

/// Commissions (112) read: Comisiones's route gate.
bool _canReadCommissions(AccessControlService access) =>
    access.can(SystemObject.commissionsBySalesPerson, AccessRight.read);

/// Products (0) read, and Purchases orders (20) or Products by supplier (75)
/// read: Productos por proveedor opens the Products list for a supplier.
bool _canReadProductsBySupplier(AccessControlService access) =>
    access.can(SystemObject.products, AccessRight.read) &&
    (access.can(SystemObject.purchasesOrders, AccessRight.read) ||
        access.can(SystemObject.productsBySupplierReport, AccessRight.read));

/// The Products list filtered by the chosen supplier.
String _productsBySupplierLocation(ReportChoice choice) =>
    '$_productsPath?supplier=${choice.supplierId}';

/// Cliente 360 of the chosen customer.
String _customer360Location(ReportChoice choice) =>
    '$_customersPath/${choice.customerId}';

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
        top: 50,
        sort: _profitSort,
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
        sort: _profitSort,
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
        top: 50,
        sort: _profitSort,
      ),
    ),
  ),
  ReadyReport(
    id: 'lowest_profit_customers',
    group: ReportGroup.utilidad,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _profit,
        dimensions: [api.DimensionKey.customer],
        top: 50,
        sort: _lowestProfitSort,
      ),
    ),
  ),
  ReadyReport(
    id: 'lowest_profit_products',
    group: ReportGroup.utilidad,
    target: ExploreTarget(
      ExploreDefinition(
        measures: _profit,
        dimensions: [api.DimensionKey.product],
        top: 50,
        sort: _lowestProfitSort,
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
  // Inventario (spec 087 research R6, R8). The stock reports open
  // Existencias on their `show` (StockView.url), the value and turnover
  // reports need cost.
  ReadyReport(
    id: 'stock_valued',
    group: ReportGroup.inventario,
    target: ScreenTarget(location: _stockPath, gate: _canReadValuedStock),
  ),
  ReadyReport(
    id: 'stock_reorder',
    group: ReportGroup.inventario,
    target: ScreenTarget(
      location: '$_stockPath?show=reorder',
      gate: _canReadStock,
    ),
  ),
  ReadyReport(
    id: 'stock_outs',
    group: ReportGroup.inventario,
    target: ScreenTarget(
      location: '$_stockPath?show=stock-out',
      gate: _canReadStock,
    ),
  ),
  ReadyReport(
    id: 'stock_dead',
    group: ReportGroup.inventario,
    target: ScreenTarget(
      location: '$_stockPath?show=dead',
      gate: _canReadStock,
    ),
  ),
  ReadyReport(
    id: 'stock_slow',
    group: ReportGroup.inventario,
    target: ScreenTarget(
      location: '$_stockPath?show=slow',
      gate: _canReadStock,
    ),
  ),
  // Turnover is sensitive, so the catalog offers it only with cost. The
  // server has no turnover by warehouse, hence by branch.
  ReadyReport(
    id: 'stock_turnover',
    group: ReportGroup.inventario,
    target: ExploreTarget(
      ExploreDefinition(
        measures: [api.MeasureKey.turnover, api.MeasureKey.daysOfInventory],
        dimensions: [api.DimensionKey.facility],
        // No comparison: the 12 months before start before the stock history
        // (2025-02-07), which the server refuses with
        // analytics.before_history (#586).
        comparison: ExploreComparison.none,
      ),
      lastMonths: 12,
    ),
  ),
  // The Kardex asks for the product.
  ReadyReport(
    id: 'kardex',
    group: ReportGroup.inventario,
    target: ScreenTarget(location: _kardexPath, gate: _canReadKardex),
  ),
  ReadyReport(
    id: 'movements_summary',
    group: ReportGroup.inventario,
    target: ExploreTarget(
      ExploreDefinition(
        period: PresetPeriod(PeriodPreset.lastMonth),
        measures: [
          api.MeasureKey.movementDocuments,
          api.MeasureKey.unitsIn,
          api.MeasureKey.unitsOut,
        ],
        dimensions: [api.DimensionKey.facility, api.DimensionKey.movementType],
      ),
    ),
  ),
  // Clientes y cobranza (spec 088 research R9). Desempeño de cobranza opens
  // the same screen as Cartera por antigüedad: the KPI row is at its top.
  ReadyReport(
    id: 'receivables_aging',
    group: ReportGroup.cobranza,
    target: ScreenTarget(location: _receivablesPath, gate: _canReadReceivables),
  ),
  ReadyReport(
    id: 'collection_performance',
    group: ReportGroup.cobranza,
    target: ScreenTarget(location: _receivablesPath, gate: _canReadReceivables),
  ),
  // Mes pasado ends at the last month-end, the balance's date (R5).
  ReadyReport(
    id: 'receivables_month_end',
    group: ReportGroup.cobranza,
    target: ExploreTarget(
      ExploreDefinition(
        period: PresetPeriod(PeriodPreset.lastMonth),
        measures: [
          api.MeasureKey.receivable,
          api.MeasureKey.receivableCurrent,
          api.MeasureKey.receivableOverdue,
        ],
        dimensions: [api.DimensionKey.customer, api.DimensionKey.agingBucket],
        top: 100,
      ),
    ),
  ),
  ReadyReport(
    id: 'credit_collection_by_month',
    group: ReportGroup.cobranza,
    target: ExploreTarget(
      ExploreDefinition(
        measures: [
          api.MeasureKey.creditSales,
          api.MeasureKey.collectedOnCredit,
          api.MeasureKey.dso,
          api.MeasureKey.cei,
        ],
        dimensions: [api.DimensionKey.date],
        // No comparison: the previous 12 months would need the balance
        // before the receivables history (2025-01-31), which the server
        // refuses with analytics.before_history.
        comparison: ExploreComparison.none,
      ),
      lastMonths: 12,
      completeMonths: true,
    ),
  ),
  // Any sales or receivables analytics pair, and Customers (2) read for the
  // customer picker.
  ReadyReport(
    id: 'customer_360',
    group: ReportGroup.cobranza,
    target: ScreenTarget(
      location: _customersPath,
      gate: canOpenCustomer360,
      needs: {NeedChoice.customer},
      chosenLocation: _customer360Location,
    ),
  ),
  // Pagos recibidos (spec 089 research R8). The summary entry opens the same
  // view: "Resumen por: Forma de pago" is the default, so the address leaves
  // it out. It stays its own entry, as legacy §36 and the canvas list it,
  // and it needs the payments family besides Pagos.
  ReadyReport(
    id: 'payments_received',
    group: ReportGroup.pagos,
    target: ScreenTarget(
      location: _paymentsPath,
      gate: _canReadPayments,
      datedLocation: paymentsLastMonthLocation,
    ),
  ),
  ReadyReport(
    id: 'payments_summary',
    group: ReportGroup.pagos,
    target: ScreenTarget(
      location: _paymentsPath,
      gate: _canReadPaymentsSummary,
      datedLocation: paymentsLastMonthLocation,
    ),
  ),
  // Descargas (spec 089 research R8).
  ReadyReport(
    id: 'csv_downloads',
    group: ReportGroup.descargas,
    target: ScreenTarget(location: _downloadsPath, gate: _canDownloadCsv),
  ),
  // Comisiones (spec 090 research R11): the month screen for the last
  // complete month, once per grouping, and the six months in Explorar.
  ReadyReport(
    id: 'commissions_by_agent',
    group: ReportGroup.comisiones,
    target: ScreenTarget(
      location: _commissionsPath,
      gate: _canReadCommissions,
      datedLocation: commissionsLastMonthLocation,
    ),
  ),
  ReadyReport(
    id: 'commissions_by_label',
    group: ReportGroup.comisiones,
    target: ScreenTarget(
      location: _commissionsPath,
      gate: _canReadCommissions,
      datedLocation: _commissionsByLabelLocation,
    ),
  ),
  ReadyReport(
    id: 'commissions_by_participation',
    group: ReportGroup.comisiones,
    target: ScreenTarget(
      location: _commissionsPath,
      gate: _canReadCommissions,
      datedLocation: _commissionsByParticipationLocation,
    ),
  ),
  ReadyReport(
    id: 'commissions_last_six',
    group: ReportGroup.comisiones,
    target: ExploreTarget(
      ExploreDefinition(
        measures: [api.MeasureKey.commission],
        dimensions: [api.DimensionKey.date],
        comparison: ExploreComparison.none,
      ),
      lastMonths: 6,
      completeMonths: true,
    ),
  ),
  // Fiscal y proveedores (spec 091 research R10, R11): the page for the last
  // complete month (its default period), the two fiscal drill-downs, Compras
  // grouped by supplier (the page's default grouping) and the price history
  // in Explorar.
  ReadyReport(
    id: 'fiscal_month',
    group: ReportGroup.fiscal,
    target: ScreenTarget(location: _fiscalPath, gate: holdsFiscalFamily),
  ),
  ReadyReport(
    id: 'fiscal_documents',
    group: ReportGroup.fiscal,
    target: DocumentTarget(api.DetailKind.invoices),
  ),
  ReadyReport(
    id: 'uninvoiced_sales',
    group: ReportGroup.fiscal,
    target: DocumentTarget(api.DetailKind.uninvoicedLines),
  ),
  ReadyReport(
    id: 'purchases_by_supplier',
    group: ReportGroup.fiscal,
    target: ScreenTarget(
      location: '$_fiscalPath?group=supplier',
      gate: holdsPurchasesFamily,
    ),
  ),
  ReadyReport(
    id: 'purchase_price_history',
    group: ReportGroup.fiscal,
    target: ExploreTarget(
      ExploreDefinition(
        measures: [api.MeasureKey.averagePurchasePrice],
        dimensions: [api.DimensionKey.product, api.DimensionKey.date],
        top: 50,
        comparison: ExploreComparison.none,
      ),
      lastMonths: 12,
      completeMonths: true,
    ),
  ),
  // Fiscal y proveedores (spec 091 research R10, R11). Productos por
  // proveedor (legacy §30) is the Products list filtered by the chosen
  // supplier, which already carries the legacy columns.
  ReadyReport(
    id: 'products_by_supplier',
    group: ReportGroup.fiscal,
    target: ScreenTarget(
      location: _productsPath,
      gate: _canReadProductsBySupplier,
      needs: {NeedChoice.supplier},
      chosenLocation: _productsBySupplierLocation,
    ),
  ),
];

String _commissionsByLabelLocation(DateTime today) =>
    commissionsLastMonthLocation(today, groupBy: 'label');

String _commissionsByParticipationLocation(DateTime today) =>
    commissionsLastMonthLocation(today, groupBy: 'participation');
