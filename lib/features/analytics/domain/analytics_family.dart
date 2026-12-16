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

/// The cost family (not a section): it decides whether cost columns may
/// appear (research R13).
const List<SystemObject> kCostObjects = [
  SystemObject.grossProfitsByCustomer, // 37
  SystemObject.grossProfitsBySalesPerson, // 38
  SystemObject.grossProfitsByProduct, // 39
];

/// Every object of every tile family as READ pairs, for the nav and route
/// `AnyPrivilegeGate`.
final List<(SystemObject, AccessRight)> kTileFamilyReadPairs = [
  for (final objects in kFamilyObjects.values)
    for (final o in objects) (o, AccessRight.read),
];

/// The tile families the user holds, in section order. Administrators hold
/// every family.
List<AnalyticsFamily> heldFamilies(AccessControlService access) => [
  for (final f in AnalyticsFamily.values)
    if (access.isAdministrator ||
        kFamilyObjects[f]!.any((o) => access.can(o, AccessRight.read)))
      f,
];

/// Whether the user holds the cost family.
bool holdsCost(AccessControlService access) =>
    access.isAdministrator ||
    kCostObjects.any((o) => access.can(o, AccessRight.read));
