import 'package:mbe_api_client/mbe_api_client.dart' as api;

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';

/// The families Tablero shows as sections, in section order (FR-009).
enum AnalyticsFamily {
  sales,
  payments,
  inventory,
  receivables,
  payables,
  fiscal;

  /// The generated client's family for the request.
  api.Family get apiFamily => switch (this) {
    sales => api.Family.sales,
    payments => api.Family.payments,
    inventory => api.Family.inventory,
    receivables => api.Family.receivables,
    payables => api.Family.payables,
    fiscal => api.Family.fiscal,
  };
}

/// The system objects that open each family, any one at READ (research R3;
/// mirrors mbe-api's `FAMILY_PRIVILEGES`).
const Map<AnalyticsFamily, List<SystemObject>> kFamilyObjects = {
  AnalyticsFamily.sales: [
    SystemObject.salesByCustomer, // 34
    SystemObject.salesBySalesPerson, // 35
    SystemObject.salesByProduct, // 36
    SystemObject.bestSellingProductsByCustomer, // 40
    SystemObject.bestSellingProductsBySalesPerson, // 41
    SystemObject.salesOrderSummaryReport, // 47
    SystemObject.productSalesByCustomerReport, // 51
    SystemObject.productSalesByModelReport, // 52
    SystemObject.productSalesByBrandReport, // 53
    SystemObject.productSalesBySalesPerson, // 55
    SystemObject.productSalesBySalesPersonAndLabel, // 61
    SystemObject.productSalesBySalesPersonAndBrand, // 62
    SystemObject.productSalesBySalesPersonAndModel, // 63
  ],
  AnalyticsFamily.payments: [
    SystemObject.receivedPayments, // 33
    SystemObject.receivedPaymentsSummary, // 109
  ],
  AnalyticsFamily.inventory: [
    SystemObject.warehouseStockReport, // 67
    SystemObject.kardex, // 32
    SystemObject.storeMovementsSummary, // 99
  ],
  AnalyticsFamily.receivables: [
    SystemObject.accountsReceivable, // 18
    SystemObject.customerDebtReport, // 46
  ],
  AnalyticsFamily.payables: [
    SystemObject.accountsPayable, // 19
  ],
  AnalyticsFamily.fiscal: [
    SystemObject.fiscalDocuments, // 23
    SystemObject.fiscalDocumentsReport, // 48
  ],
};

/// The families only Explorar and Reportes show: Tablero has no section for
/// them, so they stay out of [AnalyticsFamily] (research R2; mirrors
/// mbe-api's `MEASURE_FAMILIES` beyond the six tile families).
const Map<api.Family, List<SystemObject>> kExploreOnlyFamilyObjects = {
  api.Family.commissions: [
    SystemObject.commissionsBySalesPerson, // 112
  ],
  api.Family.purchases: [
    SystemObject.purchasesOrders, // 20
    SystemObject.productsBySupplierReport, // 75
  ],
};

/// The cost family (not a section): it decides whether cost columns may
/// appear (research R13).
const List<SystemObject> kCostObjects = [
  SystemObject.grossProfitsByCustomer, // 37
  SystemObject.grossProfitsBySalesPerson, // 38
  SystemObject.grossProfitsByProduct, // 39
];

/// Every object of every tile family as READ pairs, for the nav and route
/// `AnyPrivilegeGate`. Written out, not derived from [kFamilyObjects], because
/// the navigation tree is `const`; a unit test keeps the two equal.
const List<(SystemObject, AccessRight)> kTileFamilyReadPairs = [
  (SystemObject.salesByCustomer, AccessRight.read), // 34
  (SystemObject.salesBySalesPerson, AccessRight.read), // 35
  (SystemObject.salesByProduct, AccessRight.read), // 36
  (SystemObject.bestSellingProductsByCustomer, AccessRight.read), // 40
  (SystemObject.bestSellingProductsBySalesPerson, AccessRight.read), // 41
  (SystemObject.salesOrderSummaryReport, AccessRight.read), // 47
  (SystemObject.productSalesByCustomerReport, AccessRight.read), // 51
  (SystemObject.productSalesByModelReport, AccessRight.read), // 52
  (SystemObject.productSalesByBrandReport, AccessRight.read), // 53
  (SystemObject.productSalesBySalesPerson, AccessRight.read), // 55
  (SystemObject.productSalesBySalesPersonAndLabel, AccessRight.read), // 61
  (SystemObject.productSalesBySalesPersonAndBrand, AccessRight.read), // 62
  (SystemObject.productSalesBySalesPersonAndModel, AccessRight.read), // 63
  (SystemObject.receivedPayments, AccessRight.read), // 33
  (SystemObject.receivedPaymentsSummary, AccessRight.read), // 109
  (SystemObject.warehouseStockReport, AccessRight.read), // 67
  (SystemObject.kardex, AccessRight.read), // 32
  (SystemObject.storeMovementsSummary, AccessRight.read), // 99
  (SystemObject.accountsReceivable, AccessRight.read), // 18
  (SystemObject.customerDebtReport, AccessRight.read), // 46
  (SystemObject.accountsPayable, AccessRight.read), // 19
  (SystemObject.fiscalDocuments, AccessRight.read), // 23
  (SystemObject.fiscalDocumentsReport, AccessRight.read), // 48
];

/// Every object of every family that carries measures as READ pairs: the
/// tile families plus [kExploreOnlyFamilyObjects]. It gates the Explorar and
/// Reportes entries. Written out, not derived, because the navigation tree is
/// `const`; a unit test keeps it equal to the maps.
const List<(SystemObject, AccessRight)> kMeasureFamilyReadPairs = [
  ...kTileFamilyReadPairs,
  (SystemObject.commissionsBySalesPerson, AccessRight.read), // 112
  (SystemObject.purchasesOrders, AccessRight.read), // 20
  (SystemObject.productsBySupplierReport, AccessRight.read), // 75
];

/// What opens Fiscal y proveedores (spec 091 research R2): the fiscal family
/// (23, 48) or the purchases family (20, 75), any one at READ. Written out
/// for the `const` navigation tree; a unit test keeps it equal to the maps.
const List<(SystemObject, AccessRight)> kFiscalSuppliersReadPairs = [
  (SystemObject.fiscalDocuments, AccessRight.read), // 23
  (SystemObject.fiscalDocumentsReport, AccessRight.read), // 48
  (SystemObject.purchasesOrders, AccessRight.read), // 20
  (SystemObject.productsBySupplierReport, AccessRight.read), // 75
];

/// The tile families the user holds, in section order. Administrators hold
/// every family.
List<AnalyticsFamily> heldFamilies(AccessControlService access) => [
  for (final f in AnalyticsFamily.values)
    if (access.isAdministrator ||
        kFamilyObjects[f]!.any((o) => access.can(o, AccessRight.read)))
      f,
];

/// Whether the user holds the purchases family (20 or 75), which opens
/// Compras por proveedor. Administrators hold it.
bool holdsPurchasesFamily(AccessControlService access) =>
    access.isAdministrator ||
    kExploreOnlyFamilyObjects[api.Family.purchases]!.any(
      (o) => access.can(o, AccessRight.read),
    );

/// Whether the user holds the fiscal family (23 or 48), which opens
/// Facturación.
bool holdsFiscalFamily(AccessControlService access) =>
    heldFamilies(access).contains(AnalyticsFamily.fiscal);

/// Whether the user holds the cost family.
bool holdsCost(AccessControlService access) =>
    access.isAdministrator ||
    kCostObjects.any((o) => access.can(o, AccessRight.read));

/// Whether the user may open Cliente 360: any read pair of the sales or
/// receivables family (spec 088 research R7), as `GET /analytics/customers`
/// requires. The accounts and catalog features call this; nobody copies it.
bool canOpenCustomer360(AccessControlService access) {
  final held = heldFamilies(access);
  return held.contains(AnalyticsFamily.sales) ||
      held.contains(AnalyticsFamily.receivables);
}

/// The first day of the server's stock history: inventory sends nothing for
/// a period before it (research R3).
final kStockHistoryStart = DateTime(2025, 2, 7);

/// The first stored month-end of the receivable balances: an as-of day
/// before it is `analytics.before_history` (mbe-api#388).
final kReceivablesHistoryStart = DateTime(2025, 1, 31);
