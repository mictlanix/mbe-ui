import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/core/domain/entity_status.dart';
import 'package:mbe_ui/app/router/app_router.dart';
import 'package:mbe_ui/app/router/shell_safe_router.dart';
import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/privilege.dart';
import 'package:mbe_ui/core/access/user_settings.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/features/accounts/data/payables_repository_impl.dart';
import 'package:mbe_ui/features/analytics/data/analytics_repository_impl.dart';
import 'package:mbe_ui/features/analytics/data/saved_views_repository_impl.dart';
import 'package:mbe_ui/features/analytics/data/fiscal_suppliers_repository_impl.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/dashboard_choice.dart';
import 'package:mbe_ui/features/analytics/domain/explore_catalog.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/customer360/customer360_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/downloads/downloads_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_providers.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_suppliers_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_history_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedules_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/views/view_opener_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/reports/reports_screen.dart';
import 'package:mbe_ui/features/accounts/data/receivables_repository_impl.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/core/access/user.dart';
import 'package:mbe_ui/core/navigation/nav_destination.dart';
import 'package:mbe_ui/core/navigation/nav_destinations.dart';
import 'package:mbe_ui/core/storage/shared_preferences_provider.dart';
import 'package:mbe_ui/core/widgets/app_shell.dart';
import 'package:mbe_ui/core/widgets/catalog_pagination.dart';
import 'package:mbe_ui/features/auth/data/user_profile_repository_impl.dart';
import 'package:mbe_ui/features/auth/data/user_repository_impl.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/domain/entities/user_profile.dart';
import 'package:mbe_ui/features/auth/domain/repositories/user_profile_repository.dart';
import 'package:mbe_ui/features/auth/domain/repositories/user_repository.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/features/catalog/data/customer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/entities/customer.dart';
import 'package:mbe_ui/features/catalog/data/employee_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/facility_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/label_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/payment_method_option_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/inventory_count_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/inventory_issue_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/inventory_transfer_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/inventory_receipt_repository_impl.dart';
import 'package:mbe_ui/features/inventory/domain/entities/inventory_count.dart';
import 'package:mbe_ui/features/inventory/domain/entities/inventory_issue.dart';
import 'package:mbe_ui/features/inventory/domain/entities/inventory_transfer.dart';
import 'package:mbe_ui/features/inventory/domain/entities/inventory_receipt.dart';
import 'package:mbe_ui/features/inventory/domain/repositories/inventory_count_repository.dart';
import 'package:mbe_ui/features/inventory/domain/repositories/inventory_issue_repository.dart';
import 'package:mbe_ui/features/inventory/domain/repositories/inventory_transfer_repository.dart';
import 'package:mbe_ui/features/inventory/domain/repositories/inventory_receipt_repository.dart';
import 'package:mbe_ui/features/inventory/presentation/transfers/in_transit_screen.dart';
import 'package:mbe_ui/features/catalog/data/warehouse_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/warehouse_repository.dart';
import 'package:mbe_ui/features/inventory/data/kardex_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/stock_analytics_repository_impl.dart';
import 'package:mbe_ui/features/inventory/data/stock_repository_impl.dart';
import 'package:mbe_ui/features/inventory/domain/repositories/stock_repository.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/stock/stock_list_screen.dart';
import 'package:mbe_ui/features/invoicing/data/fiscal_document_repository_impl.dart';
import 'package:mbe_ui/features/invoicing/domain/repositories/fiscal_document_repository.dart';
import 'package:mbe_ui/features/catalog/data/product_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/expense_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/vehicle_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/vehicle_operator_repository_impl.dart';
import 'package:mbe_ui/features/pricing/data/price_list_repository_impl.dart';
import 'package:mbe_ui/features/pricing/data/exchange_rate_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/supplier_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/taxpayer_issuer_repository_impl.dart';
import 'package:mbe_ui/features/catalog/data/taxpayer_recipient_repository_impl.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/customer_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/employee_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/facility_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/label_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/payment_method_option_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/product_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/expense_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/vehicle_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/vehicle_operator_repository.dart';
import 'package:mbe_ui/features/pricing/domain/repositories/price_list_repository.dart';
import 'package:mbe_ui/features/pricing/domain/repositories/exchange_rate_repository.dart';
import 'package:mbe_ui/features/catalog/domain/entities/supplier.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/supplier_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/taxpayer_issuer_repository.dart';
import 'package:mbe_ui/features/catalog/domain/repositories/taxpayer_recipient_repository.dart';
import 'package:mbe_ui/features/sales/data/credit_note_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/customer_payment_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/repositories/customer_payment_repository.dart';
import 'package:mbe_ui/features/sales/domain/repositories/credit_note_repository.dart';
import 'package:mbe_ui/features/sales/data/customer_refund_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/repositories/customer_refund_repository.dart'
    show RefundListResult;
import 'package:mbe_ui/features/sales/data/cash_session_repository_impl.dart';
import 'package:mbe_ui/core/errors/app_error.dart';
import 'package:mbe_ui/features/sales/data/delivery_itinerary_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/delivery_order_admin_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/delivery_itinerary.dart';
import 'package:mbe_ui/features/sales/domain/repositories/delivery_itinerary_repository.dart';
import 'package:mbe_ui/features/sales/domain/repositories/delivery_order_admin_repository.dart';
import 'package:mbe_ui/features/sales/data/expense_voucher_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/sales_order_repository_impl.dart';
import 'package:mbe_ui/features/sales/data/sales_quote_repository_impl.dart';
import 'package:mbe_ui/features/sales/domain/entities/current_session.dart';
import 'package:mbe_ui/features/sales/domain/entities/sales_quote_summary.dart';
import 'package:mbe_ui/features/sales/domain/repositories/cash_session_repository.dart';
import 'package:mbe_ui/features/sales/domain/repositories/sales_order_repository.dart';
import 'package:mbe_ui/features/sales/domain/repositories/sales_quote_repository.dart';
import 'package:mbe_ui/features/commissions/data/commission_analytics_repository_impl.dart';
import 'package:mbe_ui/features/commissions/data/commission_repository_impl.dart';
import 'package:mbe_ui/features/purchases/domain/entities/purchase_order.dart';
import 'package:mbe_ui/features/purchases/data/purchase_order_repository_impl.dart';
import 'package:mbe_ui/features/purchases/data/purchase_request_repository_impl.dart';
import 'package:mbe_ui/features/purchases/data/supplier_payment_repository_impl.dart';
import 'package:mbe_ui/l10n/app_localizations.dart';

import '../../../widget/features/commissions/commission_harness.dart'
    show MockCommissionRepository;
import '../../../widget/features/inventory/inventory_harness.dart'
    show aWarehouse;
import '../../../widget/features/sales/expense_vouchers/expense_vouchers_harness.dart'
    show MockExpenseVoucherRepository;
import '../../../widget/features/purchases/purchases_harness.dart'
    show MockPurchaseOrderRepository, MockPurchaseRequestRepository;
import '../../../widget/features/purchases/supplier_payments_harness.dart'
    show MockSupplierPaymentRepository;
import '../../../widget/features/sales/pos_test_harness.dart'
    show MockCustomerRefundRepository, testRefund;
import '../../features/inventory/fake_kardex_repository.dart';
import '../../features/inventory/fake_stock_analytics_repository.dart';
import '../../features/inventory/stock_fixtures.dart';

import '../../features/accounts/fake_payables_repository.dart';
import '../../features/analytics/fake_analytics_repository.dart';
import '../../features/analytics/fake_saved_views_repository.dart';
import '../../features/analytics/fake_fiscal_suppliers_repository.dart';
import '../../features/commissions/fake_commission_analytics_repository.dart';
import '../../features/accounts/fake_receivables_repository.dart';
import '../../features/accounts/payables_fixtures.dart';

class MockProductRepository extends Mock implements ProductRepository {}

class MockFacilityRepository extends Mock implements FacilityRepository {}

class MockStockRepository extends Mock implements StockRepository {}

class MockWarehouseRepository extends Mock implements WarehouseRepository {}

class MockDeliveryOrderAdminRepository extends Mock
    implements DeliveryOrderAdminRepository {}

class MockDeliveryItineraryRepository extends Mock
    implements DeliveryItineraryRepository {}

class MockFiscalDocumentRepository extends Mock
    implements FiscalDocumentRepository {}

class MockInventoryReceiptRepository extends Mock
    implements InventoryReceiptRepository {}

class MockInventoryIssueRepository extends Mock
    implements InventoryIssueRepository {}

class MockInventoryTransferRepository extends Mock
    implements InventoryTransferRepository {}

class MockInventoryCountRepository extends Mock
    implements InventoryCountRepository {}

class MockUserRepository extends Mock implements UserRepository {}

class MockUserProfileRepository extends Mock implements UserProfileRepository {}

class MockSupplierRepository extends Mock implements SupplierRepository {}

class MockExpenseRepository extends Mock implements ExpenseRepository {}

class MockVehicleRepository extends Mock implements VehicleRepository {}

class MockVehicleOperatorRepository extends Mock
    implements VehicleOperatorRepository {}

class MockPriceListRepository extends Mock implements PriceListRepository {}

class MockExchangeRateRepository extends Mock
    implements ExchangeRateRepository {}

class MockLabelRepository extends Mock implements LabelRepository {}

class MockEmployeeRepository extends Mock implements EmployeeRepository {}

class MockCustomerRepository extends Mock implements CustomerRepository {}

class MockTaxpayerRecipientRepository extends Mock
    implements TaxpayerRecipientRepository {}

class MockPaymentMethodOptionRepository extends Mock
    implements PaymentMethodOptionRepository {}

class MockTaxpayerIssuerRepository extends Mock
    implements TaxpayerIssuerRepository {}

class MockCashSessionRepository extends Mock implements CashSessionRepository {}

class MockSalesOrderRepository extends Mock implements SalesOrderRepository {}

class MockSalesQuoteRepository extends Mock implements SalesQuoteRepository {}

class MockCreditNoteRepository extends Mock implements CreditNoteRepository {}

class MockCustomerPaymentRepository extends Mock
    implements CustomerPaymentRepository {}

/// Bypasses `AuthNotifier.build()`'s real `TokenStorage`/`AuthRepository`
/// round-trip, resolving directly to a fixed [AuthState] — this test only
/// exercises `_redirect`'s access-control branch, not session restoration.
class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state, {this.delay = Duration.zero});

  final AuthState _state;

  /// How long the stored session takes to restore, as `GET /auth/me` does on
  /// a reload.
  final Duration delay;

  @override
  Future<AuthState> build() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return _state;
  }
}

const _mustChangeUser = User(
  userId: 'new-user',
  email: 'new@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [],
  mustChangePassword: true,
);

const _mergeUser = User(
  userId: 'merger',
  email: 'merger@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.productsMerge, rawValue: 1), // create
  ],
);

const _noMergeUser = User(
  userId: 'no-merger',
  email: 'no-merger@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  // Holds products/users read but not productsMerge.
  privileges: [
    Privilege(systemObject: SystemObject.products, rawValue: 2),
    Privilege(systemObject: SystemObject.users, rawValue: 2),
  ],
);

const _readOnlyUser = User(
  userId: 'reader',
  email: 'reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [Privilege(systemObject: SystemObject.products, rawValue: 2)],
);

const _noAccessUser = User(
  userId: 'no-access',
  email: 'no-access@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [],
);

/// Administrator flag set — the gate 024-user-profiles' `/user-profiles`
/// route actually checks (research.md §2), independent of any privilege row.
const _administratorUser = User(
  userId: 'administrator',
  email: 'administrator@example.com',
  administrator: true,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [],
);

/// Holds read on all five spec 012 catalogs, plus every other spec 035
/// converted-entity list this file's redirect-loop tests exercise as they
/// get added (kept in one place rather than minting a new reader user per
/// entity — see the `spec 035 FR-030` group below).
const _catalogsReaderUser = User(
  userId: 'catalogs-reader',
  email: 'catalogs-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.suppliers, rawValue: 2),
    Privilege(systemObject: SystemObject.labels, rawValue: 2),
    Privilege(systemObject: SystemObject.employees, rawValue: 2),
    Privilege(systemObject: SystemObject.customers, rawValue: 2),
    Privilege(systemObject: SystemObject.taxpayerRecipients, rawValue: 2),
    Privilege(systemObject: SystemObject.expenses, rawValue: 2),
    Privilege(systemObject: SystemObject.vehicle, rawValue: 2),
    Privilege(systemObject: SystemObject.vehicleOperators, rawValue: 2),
    Privilege(systemObject: SystemObject.priceLists, rawValue: 2),
    Privilege(systemObject: SystemObject.exchangeRates, rawValue: 2),
    Privilege(systemObject: SystemObject.paymentMethodOptions, rawValue: 2),
  ],
);

/// Holds read on spec 015's two standalone catalogs (Payment Method Options,
/// Taxpayer Issuers). Certificates has no route/destination of its own
/// (research §9) — reached only through the already-gated issuer detail.
const _fiscalCatalogsReaderUser = User(
  userId: 'fiscal-catalogs-reader',
  email: 'fiscal-catalogs-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.paymentMethodOptions, rawValue: 2),
    Privilege(systemObject: SystemObject.taxpayers, rawValue: 2),
  ],
);

/// Holds read on `pos` (44) — the gate for 021-cash-sessions' `/sales/
/// cash-sessions` route (not `cashSessionClose`, which would lock out the
/// cashiers the screen exists for).
const _posReaderUser = User(
  userId: 'pos-reader',
  email: 'pos-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [Privilege(systemObject: SystemObject.pos, rawValue: 2)],
);

/// Holds read on `customerPayments` (8) alone — no `pos` — the gate for spec
/// 054's `/sales/payments*` routes, deliberately its own privilege so an
/// accountant without a register still reaches Pagos.
const _customerPaymentsReaderUser = User(
  userId: 'customer-payments-reader',
  email: 'customer-payments-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.customerPayments, rawValue: 2),
  ],
);

/// Holds read on `paymentsVerification` (108) alone — the gate for spec 060's
/// `/sales/payment-verification` route, its own privilege so a verifier needs
/// no Customer Payments right.
const _paymentsVerifierUser = User(
  userId: 'payments-verifier',
  email: 'payments-verifier@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.paymentsVerification, rawValue: 2),
  ],
);

/// Holds read on `creditPayments` (83) alone — the gate for spec 056's
/// `/sales/credit-notes` route, deliberately its own privilege, distinct from
/// the `customerPayments` one the payment a note opens needs.
const _creditPaymentsReaderUser = User(
  userId: 'credit-payments-reader',
  email: 'credit-payments-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.creditPayments, rawValue: 2),
  ],
);

/// Holds read on `customerRefunds` (22) alone — the gate for spec 057's
/// `/sales/refunds*` routes, its own privilege so it is not folded into
/// Pagos or Pedidos.
const _customerRefundsReaderUser = User(
  userId: 'customer-refunds-reader',
  email: 'customer-refunds-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.customerRefunds, rawValue: 2),
  ],
);

/// Holds read on `deliveryOrders` (71) alone — the gate for spec 061's
/// `/sales/delivery-orders*` routes, its own privilege so it is not folded
/// into Pedidos.
const _deliveryOrdersReaderUser = User(
  userId: 'delivery-orders-reader',
  email: 'delivery-orders-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.deliveryOrders, rawValue: 2),
  ],
);

/// Holds read on `deliveryOrderApproval` (94) alone — the gate for spec 062's
/// `/sales/delivery-order-approval` route. It is its own privilege: Delivery
/// Orders (71) read must not open it, and it must not open the orders.
const _deliveryOrderApprovalReaderUser = User(
  userId: 'delivery-order-approval-reader',
  email: 'delivery-order-approval-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.deliveryOrderApproval, rawValue: 2),
  ],
);

/// Holds read on `deliveryItineraries` (87) alone — the gate for spec 075's
/// `/sales/delivery-itineraries` routes. It is its own privilege: Delivery
/// Orders (71) read must not open it, and it must not open the orders.
const _deliveryItinerariesReaderUser = User(
  userId: 'delivery-itineraries-reader',
  email: 'delivery-itineraries-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.deliveryItineraries, rawValue: 2),
  ],
);

/// Holds read on `commissionsBySalesPerson` (112) alone, the gate for spec
/// 078's `/commissions` routes.
const _commissionsReaderUser = User(
  userId: 'commissions-reader',
  email: 'commissions-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.commissionsBySalesPerson, rawValue: 2),
  ],
);

/// Holds read on `forDeliver` (91) alone — the gate for spec 063's
/// `/sales/for-delivery` route. It is its own privilege: Delivery Orders (71)
/// read must not open it, and it must not open the orders.
const _fiscalDocumentsReaderUser = User(
  userId: 'fiscal-documents-reader',
  email: 'fiscal-documents-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.fiscalDocuments, rawValue: 2),
  ],
);

/// Holds read on `purchaseRequest` (86) alone — the gate for spec 079's
/// `/purchases/requests` routes.
const _purchaseRequestReaderUser = User(
  userId: 'purchase-request-reader',
  email: 'purchase-request-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.purchaseRequest, rawValue: 2),
  ],
);

/// Holds read on `purchaseRequestApproval` (96) alone — the gate for spec
/// 079's `/purchases/request-approval` route.
const _purchaseRequestApprovalReaderUser = User(
  userId: 'purchase-request-approver',
  email: 'purchase-request-approver@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.purchaseRequestApproval, rawValue: 2),
  ],
);

/// Holds read on `purchasesOrders` (20) alone — the gate for spec 080's
/// `/purchases/to-purchase` and `/purchases/orders` routes.
const _purchaseOrdersReaderUser = User(
  userId: 'purchase-orders-reader',
  email: 'purchase-orders-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.purchasesOrders, rawValue: 2),
  ],
);

/// Holds read on `expenseTicket` (82) alone — the gate for spec 081's
/// `/sales/expense-vouchers` routes.
const _expenseVoucherReaderUser = User(
  userId: 'expense-voucher-reader',
  email: 'expense-voucher-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.expenseTicket, rawValue: 2),
  ],
);

/// Holds read on `supplierPayment` (21) alone — the gate for spec 082's
/// `/purchases/supplier-payments` routes.
const _supplierPaymentReaderUser = User(
  userId: 'supplier-payment-reader',
  email: 'supplier-payment-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.supplierPayment, rawValue: 2),
  ],
);

/// Holds read on `suppliers` (3) and `supplierPayment` (21): the supplier
/// record's "View payments" opens the supplier-filtered list (#426).
const _supplierAndPaymentsReaderUser = User(
  userId: 'supplier-and-payments-reader',
  email: 'supplier-and-payments-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.suppliers, rawValue: 2),
    Privilege(systemObject: SystemObject.supplierPayment, rawValue: 2),
  ],
);

/// Holds read on `accountsReceivable` (18) alone, with a facility — the gate
/// for spec 083's `/sales/receivables` routes. It has no 101, so it is scoped
/// to its own facility.
const _receivablesReaderUser = User(
  userId: 'receivables-reader',
  email: 'receivables-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  settings: UserSettings(facilityId: 51),
  privileges: [
    Privilege(systemObject: SystemObject.accountsReceivable, rawValue: 2),
  ],
);

/// Holds read on `accountsPayable` (19) alone — the gate for spec 084's
/// `/purchases/payables` routes. Payables are company-wide, so it needs no
/// facility.
const _payablesReaderUser = User(
  userId: 'payables-reader',
  email: 'payables-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.accountsPayable, rawValue: 2),
  ],
);

/// Holds read on `inventoryReceipts` (15) alone — the gate for spec 067's
/// `/inventory/receipts` routes.
const _inventoryReceiptsReaderUser = User(
  userId: 'inventory-receipts-reader',
  email: 'inventory-receipts-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.inventoryReceipts, rawValue: 2),
  ],
);

/// Holds read on `inventoryIssues` (16) alone — the gate for spec 068's
/// `/inventory/issues` routes.
const _inventoryIssuesReaderUser = User(
  userId: 'inventory-issues-reader',
  email: 'inventory-issues-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.inventoryIssues, rawValue: 2),
  ],
);

/// Holds read on `inventoryTransfers` (17) alone — the gate for spec 069's
/// `/inventory/transfers` routes.
const _inventoryTransfersReaderUser = User(
  userId: 'inventory-transfers-reader',
  email: 'inventory-transfers-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.inventoryTransfers, rawValue: 2),
  ],
);

/// Holds read on `physicalCountAdjustment` (74) alone — the gate for spec
/// 070's `/inventory/counts` routes.
const _inventoryCountsReaderUser = User(
  userId: 'inventory-counts-reader',
  email: 'inventory-counts-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.physicalCountAdjustment, rawValue: 2),
  ],
);

/// Holds read on `warehouseStockReport` (67) alone — the gate for spec 071's
/// `/inventory/stock` routes. No point of sale, so Existencias opens on the
/// prompt and makes no request.
const _stockReaderUser = User(
  userId: 'stock-reader',
  email: 'stock-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.warehouseStockReport, rawValue: 2),
  ],
);

/// Holds read on `kardex` (32) alone — the gate for spec 071's
/// `/inventory/kardex` route.
const _kardexReaderUser = User(
  userId: 'kardex-reader',
  email: 'kardex-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [Privilege(systemObject: SystemObject.kardex, rawValue: 2)],
);

/// Holds read on `warehouseStockReport` (67) and `kardex` (32): the product
/// view's "Ver kardex" opens the Kardex page.
const _stockKardexReaderUser = User(
  userId: 'stock-kardex-reader',
  email: 'stock-kardex-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.warehouseStockReport, rawValue: 2),
    Privilege(systemObject: SystemObject.kardex, rawValue: 2),
  ],
);

const _forDeliverReaderUser = User(
  userId: 'for-deliver-reader',
  email: 'for-deliver-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [Privilege(systemObject: SystemObject.forDeliver, rawValue: 2)],
);

/// Holds read on `salesOrders` (7) alone — no `pos` — the gate for
/// 029-back-office-sales-orders' `/sales/orders*` routes (contracts/
/// routes.md §3). Deliberately a *different* privilege from `_posReaderUser`
/// above, so the two guards are provably not folded into one.
const _salesOrdersReaderUser = User(
  userId: 'sales-orders-reader',
  email: 'sales-orders-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [Privilege(systemObject: SystemObject.salesOrders, rawValue: 2)],
);

/// Holds read on `salesQuotes` (30) alone — no `salesOrders`, no `pos` — the
/// gate for spec 040's `/sales/quotes*` routes, deliberately its own
/// privilege so this guard is provably not folded into either sibling's.
const _salesQuotesReaderUser = User(
  userId: 'sales-quotes-reader',
  email: 'sales-quotes-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [Privilege(systemObject: SystemObject.salesQuotes, rawValue: 2)],
);

/// Holds read on the three renumbered branches
/// (018-nested-facility-management contracts/routes.md §2:
/// facilities=14, paymentMethodOptions=15, taxpayerIssuers=16).
const _renumberedBranchesReaderUser = User(
  userId: 'renumbered-branches-reader',
  email: 'renumbered-branches-reader@example.com',
  administrator: false,
  status: EntityStatus.active,
  sessionVersion: 1,
  privileges: [
    Privilege(systemObject: SystemObject.facilities, rawValue: 2),
    Privilege(systemObject: SystemObject.paymentMethodOptions, rawValue: 2),
    Privilege(systemObject: SystemObject.taxpayers, rawValue: 2),
  ],
);

void main() {
  /// Pumps the real `goRouterProvider` (auth fixed via [_FixedAuthNotifier])
  /// and navigates to [location]. Deliberately uses bounded `pump()` calls
  /// rather than `pumpAndSettle()`: `_redirect` itself is synchronous once
  /// the auth state has resolved (the one `pumpAndSettle` below), so the
  /// redirect decision is available without waiting for a destination
  /// screen's own (unrelated, real-repository-backed) data to load —
  /// avoiding a dependency on mocking every screen's repositories just to
  /// check where the router landed.
  Future<GoRouterTestHandle> pumpAt(
    WidgetTester tester,
    User? user,
    String location, {
    bool multiCurrency = true,
    List<Override> extraOverrides = const [],
    Duration authDelay = Duration.zero,
  }) async {
    final productRepository = MockProductRepository();
    when(
      () => productRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        stockable: any(named: 'stockable'),
        salable: any(named: 'salable'),
        purchasable: any(named: 'purchasable'),
        supplier: any(named: 'supplier'),
        labels: any(named: 'labels'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const ProductListResult(items: [], total: 0));

    final userRepository = MockUserRepository();
    when(
      () => userRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const UserListResult(items: [], total: 0));

    // 024-user-profiles: the real UserProfilesListScreen (T017 onward)
    // fetches eagerly — added now so this shared file is edited once
    // (021-cash-sessions T016/T017 precedent).
    final userProfileRepository = MockUserProfileRepository();
    when(
      () => userProfileRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const UserProfileListResult(items: [], total: 0));
    when(
      () => userProfileRepository.get(profileId: any(named: 'profileId')),
    ).thenAnswer(
      (_) async => const UserProfile(
        userProfileId: 5,
        name: 'Cashier',
        status: EntityStatus.active,
        privileges: [],
      ),
    );

    final supplierRepository = MockSupplierRepository();
    when(
      () => supplierRepository.listDetailed(
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const SupplierPage(items: [], total: 0));
    when(
      () => supplierRepository.get(supplierId: any(named: 'supplierId')),
    ).thenAnswer(
      (_) async => const Supplier(
        supplierId: 1,
        code: 'SUP-001',
        name: 'Aceros del Bajío',
        creditLimit: '0',
        creditDays: 0,
      ),
    );
    when(
      () => supplierRepository.listAgreements(
        supplierId: any(named: 'supplierId'),
      ),
    ).thenAnswer((_) async => const []);

    final expenseRepository = MockExpenseRepository();
    when(
      () => expenseRepository.list(
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const ExpenseListResult(items: [], total: 0));

    final vehicleRepository = MockVehicleRepository();
    when(
      () => vehicleRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const VehicleListResult(items: [], total: 0));

    final vehicleOperatorRepository = MockVehicleOperatorRepository();
    when(
      () => vehicleOperatorRepository.list(
        search: any(named: 'search'),
        driverId: any(named: 'driverId'),
        status: any(named: 'status'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const VehicleOperatorListResult(items: [], total: 0),
    );

    final priceListRepository = MockPriceListRepository();
    when(
      () => priceListRepository.list(
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const PriceListResult(items: [], total: 0));

    final exchangeRateRepository = MockExchangeRateRepository();
    when(
      () => exchangeRateRepository.list(
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        base: any(named: 'base'),
        target: any(named: 'target'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const ExchangeRateResult(items: [], total: 0));

    final labelRepository = MockLabelRepository();
    when(
      () => labelRepository.listDetailed(
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const LabelPage(items: [], total: 0));

    final employeeRepository = MockEmployeeRepository();
    when(
      () => employeeRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        salesPerson: any(named: 'salesPerson'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const EmployeeListResult(items: [], total: 0));

    final customerRepository = MockCustomerRepository();
    when(
      () => customerRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        priceList: any(named: 'priceList'),
        salesperson: any(named: 'salesperson'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const CustomerPage(items: [], total: 0));
    when(
      () => customerRepository.get(customerId: any(named: 'customerId')),
    ).thenAnswer(
      (_) async => const Customer(
        customerId: 1,
        code: 'CUST-001',
        name: 'Acme Corp',
        creditLimit: '0',
        creditDays: 0,
        priceList: PriceListRef(id: 1, name: 'Retail'),
        status: EntityStatus.active,
      ),
    );

    final taxpayerRecipientRepository = MockTaxpayerRecipientRepository();
    when(
      () => taxpayerRecipientRepository.list(
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const TaxpayerRecipientPage(items: [], total: 0));

    final paymentMethodOptionRepository = MockPaymentMethodOptionRepository();
    when(
      () => paymentMethodOptionRepository.list(
        search: any(named: 'search'),
        facilityId: any(named: 'facilityId'),
        status: any(named: 'status'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const PaymentMethodOptionPage(items: [], total: 0),
    );

    final taxpayerIssuerRepository = MockTaxpayerIssuerRepository();
    when(
      () => taxpayerIssuerRepository.list(
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const TaxpayerIssuerListResult(items: [], total: 0),
    );
    when(
      () => taxpayerIssuerRepository.listDetail(
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const TaxpayerIssuerPage(items: [], total: 0));

    final facilityRepository = MockFacilityRepository();
    when(
      () => facilityRepository.list(
        search: any(named: 'search'),
        status: any(named: 'status'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const FacilityListResult(items: [], total: 0));

    // 021-cash-sessions: the real screen (T022 onward) watches
    // currentSessionControllerProvider, which calls getCurrent() eagerly —
    // without this override that spawns a real, unmocked network call whose
    // pending timer trips the leak detector at teardown (contracts/routes.md
    // §4). The current stub screen doesn't call it yet, but the override is
    // added now so this shared file is edited once, not twice.
    final cashSessionRepository = MockCashSessionRepository();
    when(
      () => cashSessionRepository.getCurrent(),
    ).thenAnswer((_) async => const CurrentSession(state: SessionState.none));

    // 023-pos-ux-improvements: `PosSalesListScreen` (T026 onward) watches
    // `PosSalesListController`, which calls `listSales` whenever the signed-in
    // user has a register configured. None of the fixture users below do
    // (`User.settings` is unset), so this override is unexercised for now —
    // added here, like `cashSessionRepository` above, so this shared file is
    // edited once rather than twice.
    final salesOrderRepository = MockSalesOrderRepository();
    when(
      () => salesOrderRepository.listSales(
        pointSale: any(named: 'pointSale'),
        status: any(named: 'status'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
        origin: any(named: 'origin'),
      ),
    ).thenAnswer((_) async => const OpenSalePage(items: [], total: 0));

    // 029-back-office-sales-orders: `SalesOrdersListScreen` watches
    // `SalesOrdersListController`, which calls `listOrders` whenever the
    // signed-in user has a facility configured. None of the fixture users
    // below do (`User.settings` is unset), so this override is unexercised
    // for now — added here for the same reason as `listSales` above.
    when(
      () => salesOrderRepository.listOrders(
        mine: any(named: 'mine'),
        facility: any(named: 'facility'),
        salesperson: any(named: 'salesperson'),
        status: any(named: 'status'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
        excludeOrigin: any(named: 'excludeOrigin'),
      ),
    ).thenAnswer((_) async => const OpenSalePage(items: [], total: 0));

    // 056-credit-notes: `CreditNotesListScreen` calls `list` eagerly for a user
    // who can read credit payments, and a real request would leave a timer
    // pending past the test.
    final creditNoteRepository = MockCreditNoteRepository();
    when(
      () => creditNoteRepository.list(
        customerId: any(named: 'customerId'),
        openOnly: any(named: 'openOnly'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const CreditNoteListResult(items: [], total: 0));

    // 057-customer-refunds: `RefundDetailScreen` reads the refund eagerly via
    // `getById`; a real request would leave a timer pending. It has no lines,
    // so no warehouse lookup follows either.
    final customerRefundRepository = MockCustomerRefundRepository();
    when(() => customerRefundRepository.getById(any())).thenAnswer(
      (_) async => testRefund(id: 9, lines: const [], customerId: null),
    );
    // ...and `RefundsListScreen` pages the list eagerly.
    when(
      () => customerRefundRepository.list(
        status: any(named: 'status'),
        customerId: any(named: 'customerId'),
        salesOrderId: any(named: 'salesOrderId'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const RefundListResult(items: [], total: 0));

    // 060-payment-verification: `PaymentVerificationScreen` pages the queue
    // eagerly for a user who can read Payments Verification; a real request
    // would leave a timer pending past the test.
    final customerPaymentRepository = MockCustomerPaymentRepository();
    when(
      () => customerPaymentRepository.listUnverified(
        facilityId: any(named: 'facilityId'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        methodCode: any(named: 'methodCode'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const CustomerPaymentListResult(items: [], total: 0),
    );

    // 040-sales-quotes: `SalesQuotesListScreen` calls `listQuotes` eagerly,
    // and `QuoteEditorController.build` calls `getById` eagerly whenever
    // `/sales/quotes/:quoteId` names a quote — both need a mock, same
    // reasoning as `listOrders`/`listSales` above.
    final salesQuoteRepository = MockSalesQuoteRepository();
    when(
      () => salesQuoteRepository.listQuotes(
        mine: any(named: 'mine'),
        customer: any(named: 'customer'),
        salesperson: any(named: 'salesperson'),
        status: any(named: 'status'),
        search: any(named: 'search'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const SalesQuotePage(items: [], total: 0));
    // `getById` is deliberately left unstubbed — like `salesOrderRepository.
    // getById` for `/sales/orders/:orderId` above, this route's own test
    // only checks the gate and the resulting path, not a fully rendered
    // quote; a real customer/payment fetch off a *successfully* loaded
    // quote would need overrides this shared file has no reason to carry
    // for every destination. `QuoteEditorController.build` catches the
    // resulting `MissingStubError` as an `AsyncError`, same as the orders
    // route does today.

    // 061-delivery-orders: the fixture users have no facility, so the list
    // sends no request; the detail screen reads its order eagerly, and this
    // one is not found.
    final deliveryOrderAdminRepository = MockDeliveryOrderAdminRepository();
    when(
      () => deliveryOrderAdminRepository.getById(any()),
    ).thenThrow(const AppError.notFound());
    when(
      () => deliveryOrderAdminRepository.events(any()),
    ).thenAnswer((_) async => const []);

    // 063-for-delivery-queue: the queue has no facility notice and fetches
    // eagerly; an empty answer is enough to show it opened.
    final deliveryItineraryRepository = MockDeliveryItineraryRepository();
    when(
      () => deliveryItineraryRepository.pendingDeliveries(
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const {});
    // 075-delivery-itineraries: the list fetches eagerly; an empty page is
    // enough to show it opened. A trip is not found.
    when(
      () => deliveryItineraryRepository.list(
        status: any(named: 'status'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        vehicleId: any(named: 'vehicleId'),
        operatorId: any(named: 'operatorId'),
        warehouseId: any(named: 'warehouseId'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const ItineraryPage(items: [], total: 0));
    when(
      () => deliveryItineraryRepository.getById(any()),
    ).thenThrow(const AppError.notFound());

    // 066-invoice-list-editor: the list fetches eagerly; an empty page is
    // enough to show it opened. A document is not found.
    final fiscalDocumentRepository = MockFiscalDocumentRepository();
    when(
      () => fiscalDocumentRepository.list(
        search: any(named: 'search'),
        issuer: any(named: 'issuer'),
        type: any(named: 'type'),
        status: any(named: 'status'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const FiscalDocumentPage(items: [], total: 0));
    when(
      () => fiscalDocumentRepository.getById(any()),
    ).thenThrow(const AppError.notFound());

    // 067-warehouse-receipts: the list fetches eagerly; an empty page is
    // enough to show it opened. A receipt is not found.
    final inventoryReceiptRepository = MockInventoryReceiptRepository();
    when(
      () => inventoryReceiptRepository.list(
        status: any(named: 'status'),
        warehouseId: any(named: 'warehouseId'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const InventoryReceiptPage(
        items: [],
        total: 0,
        pageIndex: 0,
        pageSize: 20,
      ),
    );
    when(
      () => inventoryReceiptRepository.get(any()),
    ).thenThrow(const AppError.notFound());

    // 068-warehouse-issues: the same, for issues.
    final inventoryIssueRepository = MockInventoryIssueRepository();
    when(
      () => inventoryIssueRepository.list(
        status: any(named: 'status'),
        warehouseId: any(named: 'warehouseId'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const InventoryIssuePage(
        items: [],
        total: 0,
        pageIndex: 0,
        pageSize: 20,
      ),
    );
    when(
      () => inventoryIssueRepository.get(any()),
    ).thenThrow(const AppError.notFound());

    // 069-inventory-transfers: the same, for transfers.
    final inventoryTransferRepository = MockInventoryTransferRepository();
    when(
      () => inventoryTransferRepository.list(
        status: any(named: 'status'),
        warehouseId: any(named: 'warehouseId'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const InventoryTransferPage(
        items: [],
        total: 0,
        pageIndex: 0,
        pageSize: 20,
      ),
    );
    when(
      () => inventoryTransferRepository.get(any()),
    ).thenThrow(const AppError.notFound());

    // 070-inventory-adjustments-count: the same, for counts.
    final inventoryCountRepository = MockInventoryCountRepository();
    when(
      () => inventoryCountRepository.list(
        status: any(named: 'status'),
        warehouseId: any(named: 'warehouseId'),
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const InventoryCountPage(
        items: [],
        total: 0,
        pageIndex: 0,
        pageSize: 20,
      ),
    );
    when(
      () => inventoryCountRepository.get(any()),
    ).thenThrow(const AppError.notFound());

    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        // formattersProvider (spec 028) reads through resolvedLocaleProvider,
        // which needs a real SharedPreferences instance — every destination
        // screen migrated to the formatting surface now needs this.
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        multiCurrencyEnabledProvider.overrideWithValue(multiCurrency),
        authProvider.overrideWith(
          () => _FixedAuthNotifier(
            user == null
                ? const AuthState.unauthenticated()
                : AuthState.authenticated(token: 't', user: user),
            delay: authDelay,
          ),
        ),
        // Destination screens for the "allowed" cases (/products, /users,
        // /products/merge, and the five spec 012 catalogs) fetch real data
        // eagerly — without these overrides they'd spawn a real, unmocked
        // network call whose pending timer trips flutter_test's leak
        // detector at teardown.
        productRepositoryProvider.overrideWithValue(productRepository),
        allLabelsProvider.overrideWith((_) async => const []),
        userRepositoryProvider.overrideWithValue(userRepository),
        userProfileRepositoryProvider.overrideWithValue(userProfileRepository),
        supplierRepositoryProvider.overrideWithValue(supplierRepository),
        expenseRepositoryProvider.overrideWithValue(expenseRepository),
        vehicleRepositoryProvider.overrideWithValue(vehicleRepository),
        vehicleOperatorRepositoryProvider.overrideWithValue(
          vehicleOperatorRepository,
        ),
        priceListRepositoryProvider.overrideWithValue(priceListRepository),
        exchangeRateRepositoryProvider.overrideWithValue(
          exchangeRateRepository,
        ),
        labelRepositoryProvider.overrideWithValue(labelRepository),
        employeeRepositoryProvider.overrideWithValue(employeeRepository),
        customerRepositoryProvider.overrideWithValue(customerRepository),
        taxpayerRecipientRepositoryProvider.overrideWithValue(
          taxpayerRecipientRepository,
        ),
        paymentMethodOptionRepositoryProvider.overrideWithValue(
          paymentMethodOptionRepository,
        ),
        taxpayerIssuerRepositoryProvider.overrideWithValue(
          taxpayerIssuerRepository,
        ),
        facilityRepositoryProvider.overrideWithValue(facilityRepository),
        cashSessionRepositoryProvider.overrideWithValue(cashSessionRepository),
        salesOrderRepositoryProvider.overrideWithValue(salesOrderRepository),
        salesQuoteRepositoryProvider.overrideWithValue(salesQuoteRepository),
        creditNoteRepositoryProvider.overrideWithValue(creditNoteRepository),
        customerPaymentRepositoryProvider.overrideWithValue(
          customerPaymentRepository,
        ),
        customerRefundRepositoryProvider.overrideWithValue(
          customerRefundRepository,
        ),
        deliveryOrderAdminRepositoryProvider.overrideWithValue(
          deliveryOrderAdminRepository,
        ),
        deliveryItineraryRepositoryProvider.overrideWithValue(
          deliveryItineraryRepository,
        ),
        fiscalDocumentRepositoryProvider.overrideWithValue(
          fiscalDocumentRepository,
        ),
        inventoryReceiptRepositoryProvider.overrideWithValue(
          inventoryReceiptRepository,
        ),
        inventoryIssueRepositoryProvider.overrideWithValue(
          inventoryIssueRepository,
        ),
        inventoryTransferRepositoryProvider.overrideWithValue(
          inventoryTransferRepository,
        ),
        inventoryCountRepositoryProvider.overrideWithValue(
          inventoryCountRepository,
        ),
        // The real Existencias screen reads the analytics stock list (087).
        stockAnalyticsRepositoryProvider.overrideWithValue(
          FakeStockAnalyticsRepository(),
        ),
        ...extraOverrides,
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(goRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    router.go(location);
    await tester.pump();
    await tester.pump();

    return GoRouterTestHandle(router);
  }

  testWidgets('a record address reached while the session is still '
      'restoring stays put once it resolves (#370)', (tester) async {
    // A reload or a pasted link: the address arrives before GET /auth/me
    // answers. The redirect then runs inside the session's own change
    // notification, and must judge access by that new session.
    final handle = await pumpAt(
      tester,
      _administratorUser,
      '/sales/delivery-itineraries/4925',
      authDelay: const Duration(milliseconds: 300),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(handle.router.state.uri.path, '/sales/delivery-itineraries/4925');
  });

  group('/auth/password-required (spec 048 US5)', () {
    testWidgets('a flagged user is sent there from /', (tester) async {
      final handle = await pumpAt(tester, _mustChangeUser, '/');
      expect(handle.router.state.uri.path, '/auth/password-required');
    });

    testWidgets('a flagged user is sent there from a typed URL', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _mustChangeUser, '/users');
      expect(handle.router.state.uri.path, '/auth/password-required');
    });

    testWidgets('an unflagged user on it goes to /', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/auth/password-required',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('an unauthenticated user on it goes to /auth/login', (
      tester,
    ) async {
      final handle = await pumpAt(tester, null, '/auth/password-required');
      expect(handle.router.state.uri.path, '/auth/login');
    });
  });

  group(
    '/products/merge — productsMerge/create gate (specs/008-merge-products)',
    () {
      testWidgets('a user with productsMerge/create reaches /products/merge', (
        tester,
      ) async {
        final handle = await pumpAt(tester, _mergeUser, '/products/merge');
        expect(handle.router.state.uri.path, '/products/merge');
      });

      testWidgets(
        'a user without productsMerge/create is redirected to / (FR-012, '
        'deny-by-default)',
        (tester) async {
          final handle = await pumpAt(tester, _noMergeUser, '/products/merge');
          expect(handle.router.state.uri.path, '/');
        },
      );

      testWidgets('a user with no privileges at all is redirected to /', (
        tester,
      ) async {
        final handle = await pumpAt(tester, _noAccessUser, '/products/merge');
        expect(handle.router.state.uri.path, '/');
      });
    },
  );

  group('/user-profiles — administrator gate, not a SystemObject '
      '(024-user-profiles research.md §2)', () {
    testWidgets('an administrator reaches /user-profiles', (tester) async {
      final handle = await pumpAt(tester, _administratorUser, '/user-profiles');
      expect(handle.router.state.uri.path, '/user-profiles');
    });

    testWidgets(
      'a non-administrator holding users/read is redirected away from '
      '/user-profiles — the case most easily missed, since gating on '
      'SystemObject.users would let this exact user through',
      (tester) async {
        final handle = await pumpAt(tester, _noMergeUser, '/user-profiles');
        expect(handle.router.state.uri.path, '/');
      },
    );

    testWidgets('a user with no access at all is redirected away from '
        '/user-profiles', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/user-profiles');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('an administrator reaches /user-profiles/new', (tester) async {
      final handle = await pumpAt(
        tester,
        _administratorUser,
        '/user-profiles/new',
      );
      expect(handle.router.state.uri.path, '/user-profiles/new');
    });

    testWidgets(
      'a non-administrator is redirected away from /user-profiles/new',
      (tester) async {
        final handle = await pumpAt(tester, _noMergeUser, '/user-profiles/new');
        expect(handle.router.state.uri.path, '/');
      },
    );

    testWidgets('an administrator reaches /user-profiles/:profileId', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _administratorUser,
        '/user-profiles/5',
      );
      expect(handle.router.state.uri.path, '/user-profiles/5');
    });

    testWidgets('a non-administrator is redirected away from '
        '/user-profiles/:profileId, not just the list route', (tester) async {
      final handle = await pumpAt(tester, _noMergeUser, '/user-profiles/5');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('activates shell branch NavBranch.userProfiles (19) — the only '
        'guard against a silent branch-index mismatch', (tester) async {
      await pumpAt(tester, _administratorUser, '/user-profiles');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(shell.navigationShell.currentIndex, NavBranch.userProfiles);
    });
  });

  group(
    'regression: existing routes still gate on Read (post-T023 refactor)',
    () {
      testWidgets('a read-only user still reaches /products', (tester) async {
        final handle = await pumpAt(tester, _readOnlyUser, '/products');
        expect(handle.router.state.uri.path, '/products');
      });

      testWidgets(
        'a user without products/read is redirected away from /products',
        (tester) async {
          final handle = await pumpAt(tester, _noAccessUser, '/products');
          expect(handle.router.state.uri.path, '/');
        },
      );

      // spec 038 FR-002, SC-007: gated on `products`, matching `/products`
      // itself — Advanced search is a catalog browser, not a register or
      // order action.
      testWidgets('a products-reader reaches /sales/product-search', (
        tester,
      ) async {
        final handle = await pumpAt(
          tester,
          _readOnlyUser,
          '/sales/product-search',
        );
        expect(handle.router.state.uri.path, '/sales/product-search');
      });

      testWidgets(
        'a user without products/read is redirected away from /sales/product-search',
        (tester) async {
          final handle = await pumpAt(
            tester,
            _noAccessUser,
            '/sales/product-search',
          );
          expect(handle.router.state.uri.path, '/');
        },
      );

      testWidgets('a user with users/read still reaches /users', (
        tester,
      ) async {
        final handle = await pumpAt(tester, _noMergeUser, '/users');
        expect(handle.router.state.uri.path, '/users');
      });

      testWidgets('a user without users/read is redirected away from /users', (
        tester,
      ) async {
        final handle = await pumpAt(tester, _noAccessUser, '/users');
        expect(handle.router.state.uri.path, '/');
      });
    },
  );

  group(
    'spec 012 catalogs — Suppliers/Labels/Employees/Customers/Taxpayer '
    'Recipients each gate on their own SystemObject/read (FR-007, SC-006)',
    () {
      for (final route in [
        '/suppliers',
        '/labels',
        '/employees',
        '/customers',
        '/taxpayer-recipients',
      ]) {
        testWidgets('a user with read on $route reaches it', (tester) async {
          final handle = await pumpAt(tester, _catalogsReaderUser, route);
          expect(handle.router.state.uri.path, route);
        });

        testWidgets('a user without read is redirected away from $route', (
          tester,
        ) async {
          final handle = await pumpAt(tester, _noAccessUser, route);
          expect(handle.router.state.uri.path, '/');
        });
      }
    },
  );

  group(
    'spec 015 fiscal catalogs — Payment Method Options/Taxpayer Issuers each '
    'gate on their own SystemObject/read (FR-009, FR-018, SC-007)',
    () {
      for (final route in ['/payment-method-options', '/taxpayer-issuers']) {
        testWidgets('a user with read on $route reaches it', (tester) async {
          final handle = await pumpAt(tester, _fiscalCatalogsReaderUser, route);
          expect(handle.router.state.uri.path, route);
        });

        testWidgets('a user without read is redirected away from $route', (
          tester,
        ) async {
          final handle = await pumpAt(tester, _noAccessUser, route);
          expect(handle.router.state.uri.path, '/');
        });
      }

      // Taxpayer Certificates has no route of its own — it is a child
      // section of the Taxpayer Issuer detail (research §9), so there is
      // nothing to gate independently here; its RBAC is exercised by the
      // Certificates section's own widget tests instead.
    },
  );

  group('021-cash-sessions — /sales/cash-sessions gates on pos/read (FR-036, '
      'contracts/routes.md §2)', () {
    testWidgets('a user with pos:read reaches /sales/cash-sessions', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _posReaderUser,
        '/sales/cash-sessions',
      );
      expect(handle.router.state.uri.path, '/sales/cash-sessions');
    });

    testWidgets('a user without pos:read is redirected away from '
        '/sales/cash-sessions', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/sales/cash-sessions',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets(
      'the detail route /sales/cash-sessions/:cashSessionId parses its '
      'int param and gates identically to the list route',
      (tester) async {
        final handle = await pumpAt(
          tester,
          _posReaderUser,
          '/sales/cash-sessions/42',
        );
        expect(handle.router.state.uri.path, '/sales/cash-sessions/42');
      },
    );

    testWidgets(
      'a user without pos:read is redirected away from the detail route '
      'too',
      (tester) async {
        final handle = await pumpAt(
          tester,
          _noAccessUser,
          '/sales/cash-sessions/42',
        );
        expect(handle.router.state.uri.path, '/');
      },
    );

    testWidgets('activates shell branch NavBranch.cashSessions (17) — the only '
        'guard against a silent branch-index mismatch (contracts/routes.md '
        '§3)', (tester) async {
      await pumpAt(tester, _posReaderUser, '/sales/cash-sessions');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(shell.navigationShell.currentIndex, NavBranch.cashSessions);
    });
  });

  group('054-payments-list-search — /sales/payments gates on '
      'customerPayments/read (FR-001, Story 1 scenario 10)', () {
    testWidgets('a user with customerPayments:read reaches /sales/payments', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _customerPaymentsReaderUser,
        '/sales/payments',
      );
      expect(handle.router.state.uri.path, '/sales/payments');
    });

    testWidgets('a user without customerPayments:read is redirected away from '
        '/sales/payments', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/sales/payments');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('pos:read alone does not open /sales/payments — the gate is '
        'its own privilege', (tester) async {
      final handle = await pumpAt(tester, _posReaderUser, '/sales/payments');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('the gate is a prefix, so a payment\'s own address is covered '
        'too', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/sales/payments/42');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('activates shell branch NavBranch.salesPayments', (
      tester,
    ) async {
      await pumpAt(tester, _customerPaymentsReaderUser, '/sales/payments');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(shell.navigationShell.currentIndex, NavBranch.salesPayments);
    });
  });

  group('060-payment-verification — /sales/payment-verification gates on '
      'paymentsVerification/read (FR-001)', () {
    testWidgets('a user with paymentsVerification:read reaches the queue', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _paymentsVerifierUser,
        '/sales/payment-verification',
      );
      expect(handle.router.state.uri.path, '/sales/payment-verification');
    });

    testWidgets('a user without it is redirected away', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/sales/payment-verification',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('customerPayments:read alone does not open it — the gate is '
        'its own privilege', (tester) async {
      final handle = await pumpAt(
        tester,
        _customerPaymentsReaderUser,
        '/sales/payment-verification',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('paymentsVerification:read does not open Pagos — the two '
        'rights are separate', (tester) async {
      final handle = await pumpAt(
        tester,
        _paymentsVerifierUser,
        '/sales/payments',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('activates shell branch NavBranch.paymentVerification', (
      tester,
    ) async {
      await pumpAt(
        tester,
        _paymentsVerifierUser,
        '/sales/payment-verification',
      );
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(shell.navigationShell.currentIndex, NavBranch.paymentVerification);
    });
  });

  group('056-credit-notes — /sales/credit-notes gates on creditPayments/read '
      '(FR-013)', () {
    testWidgets('a user with creditPayments:read reaches the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _creditPaymentsReaderUser,
        '/sales/credit-notes',
      );
      expect(handle.router.state.uri.path, '/sales/credit-notes');
    });

    testWidgets('a user without creditPayments:read is redirected home', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _noAccessUser, '/sales/credit-notes');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('customerPayments:read alone does not open it — the gate is '
        'its own privilege', (tester) async {
      final handle = await pumpAt(
        tester,
        _customerPaymentsReaderUser,
        '/sales/credit-notes',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('creditPayments:read alone does not open Pagos', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _creditPaymentsReaderUser,
        '/sales/payments',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('activates shell branch NavBranch.creditNotes (23) — the only '
        'guard against a silent branch-index mismatch', (tester) async {
      await pumpAt(tester, _creditPaymentsReaderUser, '/sales/credit-notes');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(shell.navigationShell.currentIndex, NavBranch.creditNotes);
    });
  });

  group('057-customer-refunds — /sales/refunds gates on '
      'customerRefunds/read', () {
    testWidgets('a user with customerRefunds:read reaches the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _customerRefundsReaderUser,
        '/sales/refunds',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/refunds');
      expect(find.byKey(const Key('refunds_filter_button')), findsOneWidget);
    });

    testWidgets('a user without customerRefunds:read is redirected home', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _noAccessUser, '/sales/refunds');

      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('customerPayments:read alone does not open the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _customerPaymentsReaderUser,
        '/sales/refunds',
      );

      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('activates shell branch NavBranch.customerRefunds (24) — the '
        'only guard against a silent branch-index mismatch', (tester) async {
      await pumpAt(tester, _customerRefundsReaderUser, '/sales/refunds');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.customerRefunds, 24);
      expect(shell.navigationShell.currentIndex, NavBranch.customerRefunds);
    });
  });

  group('057-customer-refunds — /sales/refunds/:refundId gates on '
      'customerRefunds/read', () {
    testWidgets('a user with customerRefunds:read reaches the refund', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _customerRefundsReaderUser,
        '/sales/refunds/9',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/refunds/9');
      expect(find.byKey(const Key('refund_total')), findsOneWidget);
    });

    testWidgets('a user without customerRefunds:read is redirected home', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _noAccessUser, '/sales/refunds/9');

      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('customerPayments:read alone does not open it', (tester) async {
      final handle = await pumpAt(
        tester,
        _customerPaymentsReaderUser,
        '/sales/refunds/9',
      );

      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a non-numeric id gives the not-found state', (tester) async {
      final handle = await pumpAt(
        tester,
        _customerRefundsReaderUser,
        '/sales/refunds/abc',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/refunds/abc');
      expect(find.byKey(const Key('refund_not_found')), findsOneWidget);
    });
  });

  group('066-invoice-list-editor — /invoicing/fiscal-documents gates on '
      'fiscalDocuments (23) read', () {
    testWidgets('a user with fiscalDocuments:read reaches the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _fiscalDocumentsReaderUser,
        '/invoicing/fiscal-documents',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/invoicing/fiscal-documents');
      expect(find.byKey(const Key('fiscal_documents_search')), findsOneWidget);
    });

    testWidgets('a user without fiscalDocuments:read is redirected home', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/invoicing/fiscal-documents',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with fiscalDocuments:read reaches a document (here '
        'not found)', (tester) async {
      final handle = await pumpAt(
        tester,
        _fiscalDocumentsReaderUser,
        '/invoicing/fiscal-documents/9',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/invoicing/fiscal-documents/9');
      expect(
        find.byKey(const Key('fiscal_document_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('a user without fiscalDocuments:read is redirected from a '
        'document', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/invoicing/fiscal-documents/9',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a non-numeric id gives the not-found state', (tester) async {
      final handle = await pumpAt(
        tester,
        _fiscalDocumentsReaderUser,
        '/invoicing/fiscal-documents/abc',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/invoicing/fiscal-documents/abc');
      expect(
        find.byKey(const Key('fiscal_document_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('activates shell branch NavBranch.fiscalDocuments (29)', (
      tester,
    ) async {
      await pumpAt(
        tester,
        _fiscalDocumentsReaderUser,
        '/invoicing/fiscal-documents',
      );
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.fiscalDocuments, 29);
      expect(shell.navigationShell.currentIndex, NavBranch.fiscalDocuments);
    });
  });

  group('067-warehouse-receipts — /inventory/receipts gates on '
      'inventoryReceipts (15) read', () {
    testWidgets('a user with inventoryReceipts:read reaches the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _inventoryReceiptsReaderUser,
        '/inventory/receipts',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/receipts');
      expect(
        find.byKey(const Key('inventory_receipts_filter_button')),
        findsOneWidget,
      );
    });

    testWidgets('a user without inventoryReceipts:read is redirected home', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _noAccessUser, '/inventory/receipts');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with inventoryReceipts:read reaches a receipt (here '
        'not found)', (tester) async {
      final handle = await pumpAt(
        tester,
        _inventoryReceiptsReaderUser,
        '/inventory/receipts/9',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/receipts/9');
      expect(
        find.byKey(const Key('inventory_receipt_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('a user without inventoryReceipts:read is redirected from a '
        'receipt', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/inventory/receipts/9',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a non-numeric id gives the not-found state', (tester) async {
      final handle = await pumpAt(
        tester,
        _inventoryReceiptsReaderUser,
        '/inventory/receipts/abc',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/receipts/abc');
      expect(
        find.byKey(const Key('inventory_receipt_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('activates shell branch NavBranch.inventoryReceipts (30)', (
      tester,
    ) async {
      await pumpAt(tester, _inventoryReceiptsReaderUser, '/inventory/receipts');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.inventoryReceipts, 30);
      expect(shell.navigationShell.currentIndex, NavBranch.inventoryReceipts);
    });
  });

  group('068-warehouse-issues — /inventory/issues gates on '
      'inventoryIssues (16) read', () {
    testWidgets('a user with inventoryIssues:read reaches the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _inventoryIssuesReaderUser,
        '/inventory/issues',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/issues');
      expect(
        find.byKey(const Key('inventory_issues_filter_button')),
        findsOneWidget,
      );
    });

    testWidgets('a user without inventoryIssues:read is redirected home', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _noAccessUser, '/inventory/issues');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a receipts-only reader is redirected home', (tester) async {
      final handle = await pumpAt(
        tester,
        _inventoryReceiptsReaderUser,
        '/inventory/issues',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with inventoryIssues:read reaches an issue (here '
        'not found)', (tester) async {
      final handle = await pumpAt(
        tester,
        _inventoryIssuesReaderUser,
        '/inventory/issues/9',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/issues/9');
      expect(
        find.byKey(const Key('inventory_issue_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('a user without inventoryIssues:read is redirected from an '
        'issue', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/inventory/issues/9');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a non-numeric id gives the not-found state', (tester) async {
      final handle = await pumpAt(
        tester,
        _inventoryIssuesReaderUser,
        '/inventory/issues/abc',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/issues/abc');
      expect(
        find.byKey(const Key('inventory_issue_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('activates shell branch NavBranch.inventoryIssues (31)', (
      tester,
    ) async {
      await pumpAt(tester, _inventoryIssuesReaderUser, '/inventory/issues');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.inventoryIssues, 31);
      expect(shell.navigationShell.currentIndex, NavBranch.inventoryIssues);
    });
  });

  group('069-inventory-transfers — /inventory/transfers gates on '
      'inventoryTransfers (17) read', () {
    testWidgets('a user with inventoryTransfers:read reaches the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _inventoryTransfersReaderUser,
        '/inventory/transfers',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/transfers');
      expect(
        find.byKey(const Key('inventory_transfers_filter_button')),
        findsOneWidget,
      );
    });

    testWidgets('a user without inventoryTransfers:read is redirected home', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/inventory/transfers',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('an issues-only reader is redirected home', (tester) async {
      final handle = await pumpAt(
        tester,
        _inventoryIssuesReaderUser,
        '/inventory/transfers',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with inventoryTransfers:read reaches a transfer '
        '(here not found)', (tester) async {
      final handle = await pumpAt(
        tester,
        _inventoryTransfersReaderUser,
        '/inventory/transfers/9',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/transfers/9');
      expect(
        find.byKey(const Key('inventory_transfer_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('a user without inventoryTransfers:read is redirected from '
        'a transfer', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/inventory/transfers/9',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('in-transit is its own route, not read as an id', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _inventoryTransfersReaderUser,
        '/inventory/transfers/in-transit',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/transfers/in-transit');
      expect(find.byType(InTransitScreen), findsOneWidget);
      expect(
        find.byKey(const Key('inventory_transfer_not_found')),
        findsNothing,
      );
    });

    testWidgets('a user without inventoryTransfers:read is redirected from '
        'in-transit', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/inventory/transfers/in-transit',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a non-numeric id gives the not-found state', (tester) async {
      final handle = await pumpAt(
        tester,
        _inventoryTransfersReaderUser,
        '/inventory/transfers/abc',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/transfers/abc');
      expect(
        find.byKey(const Key('inventory_transfer_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('activates shell branch NavBranch.inventoryTransfers (32)', (
      tester,
    ) async {
      await pumpAt(
        tester,
        _inventoryTransfersReaderUser,
        '/inventory/transfers',
      );
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.inventoryTransfers, 32);
      expect(shell.navigationShell.currentIndex, NavBranch.inventoryTransfers);
    });
  });

  group('070-inventory-adjustments-count — /inventory/counts gates on '
      'physicalCountAdjustment (74) read', () {
    testWidgets('a user with physicalCountAdjustment:read reaches the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _inventoryCountsReaderUser,
        '/inventory/counts',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/counts');
      expect(
        find.byKey(const Key('inventory_counts_filter_button')),
        findsOneWidget,
      );
    });

    testWidgets('a user without physicalCountAdjustment:read is redirected '
        'home', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/inventory/counts');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a transfers-only reader is redirected home', (tester) async {
      final handle = await pumpAt(
        tester,
        _inventoryTransfersReaderUser,
        '/inventory/counts',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with physicalCountAdjustment:read reaches a count '
        '(here not found)', (tester) async {
      final handle = await pumpAt(
        tester,
        _inventoryCountsReaderUser,
        '/inventory/counts/9',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/counts/9');
      expect(
        find.byKey(const Key('inventory_count_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('a user without physicalCountAdjustment:read is redirected '
        'from a count', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/inventory/counts/9');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a non-numeric count id gives the not-found state', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _inventoryCountsReaderUser,
        '/inventory/counts/abc',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/counts/abc');
      expect(
        find.byKey(const Key('inventory_count_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('activates shell branch NavBranch.inventoryCounts (33)', (
      tester,
    ) async {
      await pumpAt(tester, _inventoryCountsReaderUser, '/inventory/counts');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.inventoryCounts, 33);
      expect(shell.navigationShell.currentIndex, NavBranch.inventoryCounts);
    });
  });

  group('071-stock-kardex — /inventory/stock gates on warehouseStockReport '
      '(67) read', () {
    testWidgets('a user with warehouseStockReport:read reaches the list', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _stockReaderUser, '/inventory/stock');
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/stock');
      expect(find.byType(StockListScreen), findsOneWidget);
    });

    testWidgets('a user without warehouseStockReport:read is redirected '
        'home', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/inventory/stock');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a counts-only reader is redirected home', (tester) async {
      final handle = await pumpAt(
        tester,
        _inventoryCountsReaderUser,
        '/inventory/stock',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with warehouseStockReport:read reaches a product '
        'view (here not found)', (tester) async {
      final handle = await pumpAt(
        tester,
        _stockReaderUser,
        '/inventory/stock/products/abc',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/stock/products/abc');
      expect(find.byKey(const Key('product_stock_not_found')), findsOneWidget);
    });

    testWidgets('a user without warehouseStockReport:read is redirected '
        'from a product view', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/inventory/stock/products/7',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('activates shell branch NavBranch.inventoryStock (34)', (
      tester,
    ) async {
      await pumpAt(tester, _stockReaderUser, '/inventory/stock');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.inventoryStock, 34);
      expect(shell.navigationShell.currentIndex, NavBranch.inventoryStock);
    });
  });

  group('071-stock-kardex — /inventory/kardex gates on kardex (32) read', () {
    testWidgets('a user with kardex:read reaches the screen (here the '
        'incomplete prompt)', (tester) async {
      final handle = await pumpAt(
        tester,
        _kardexReaderUser,
        '/inventory/kardex',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/inventory/kardex');
      expect(find.byKey(const Key('kardex_filter_button')), findsOneWidget);
    });

    testWidgets('a user without kardex:read is redirected home', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/inventory/kardex?product=7&warehouse=3',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a stock-only reader (67) is redirected home', (tester) async {
      final handle = await pumpAt(
        tester,
        _stockReaderUser,
        '/inventory/kardex',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user without kardex:read is redirected home from the '
        'Kardex page', (tester) async {
      final handle = await pumpAt(
        tester,
        _stockReaderUser,
        '/inventory/kardex/view?product=7&warehouse=3',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('"Ver kardex" from a product view pushes the Kardex page, and '
        'back returns to the product view (regression: two shell pages on '
        'the root navigator)', (tester) async {
      final stock = MockStockRepository();
      when(
        () => stock.product(7),
      ).thenAnswer((_) async => aProductStock(productId: 7));
      final kardex = FakeKardexRepository();
      final warehouses = MockWarehouseRepository();
      when(
        () => warehouses.get(warehouseId: any(named: 'warehouseId')),
      ).thenAnswer(
        (i) async => aWarehouse(i.namedArguments[#warehouseId] as int),
      );

      final handle = await pumpAt(
        tester,
        _stockKardexReaderUser,
        '/inventory/stock',
        extraOverrides: [
          stockRepositoryProvider.overrideWithValue(stock),
          kardexRepositoryProvider.overrideWithValue(kardex),
          warehouseRepositoryProvider.overrideWithValue(warehouses),
        ],
      );
      await tester.pumpAndSettle();
      final router = handle.router;

      router.push('/inventory/stock/products/7');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('product_stock_kardex_3')), findsOneWidget);
      // The pushed page owns the address, as a reload or a shared link
      // needs (#370).
      expect(
        router.routeInformationProvider.value.uri.path,
        '/inventory/stock/products/7',
      );

      await tester.tap(find.byKey(const Key('product_stock_kardex_3')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(router.state.uri.path, '/inventory/kardex/view');
      expect(router.state.uri.queryParameters, {
        'product': '7',
        'warehouse': '3',
      });
      expect(find.byType(KardexScreen), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(router.state.uri.path, '/inventory/stock/products/7');
      expect(find.byKey(const Key('product_stock_kardex_3')), findsOneWidget);

      router.go('/inventory/stock');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(StockListScreen), findsOneWidget);
    });

    testWidgets(
      'a record page opened directly shows a back arrow that goes to its list (#392)',
      (tester) async {
        final stock = MockStockRepository();
        when(
          () => stock.product(7),
        ).thenAnswer((_) async => aProductStock(productId: 7));
        final warehouses = MockWarehouseRepository();
        when(
          () => warehouses.get(warehouseId: any(named: 'warehouseId')),
        ).thenAnswer(
          (i) async => aWarehouse(i.namedArguments[#warehouseId] as int),
        );

        final handle = await pumpAt(
          tester,
          _stockKardexReaderUser,
          '/inventory/stock/products/7',
          extraOverrides: [
            stockRepositoryProvider.overrideWithValue(stock),
            warehouseRepositoryProvider.overrideWithValue(warehouses),
          ],
        );
        await tester.pumpAndSettle();
        final router = handle.router;

        // Nothing sits underneath, as after a reload or a shared link.
        expect(router.canPop(), isFalse);
        expect(find.byKey(const Key('record_back_button')), findsOneWidget);

        await tester.tap(find.byKey(const Key('record_back_button')));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(router.state.uri.path, '/inventory/stock');
        expect(find.byType(StockListScreen), findsOneWidget);
      },
    );

    testWidgets('activates shell branch NavBranch.inventoryKardex (35)', (
      tester,
    ) async {
      await pumpAt(tester, _kardexReaderUser, '/inventory/kardex');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.inventoryKardex, 35);
      expect(shell.navigationShell.currentIndex, NavBranch.inventoryKardex);
    });
  });

  group('061-delivery-orders — /sales/delivery-orders* gates on '
      'deliveryOrders (71) read', () {
    testWidgets('a user with deliveryOrders:read reaches the list (here the '
        'no-facility notice, as the fixture user has none)', (tester) async {
      final handle = await pumpAt(
        tester,
        _deliveryOrdersReaderUser,
        '/sales/delivery-orders',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/delivery-orders');
      expect(
        find.byKey(const Key('delivery_orders_no_facility')),
        findsOneWidget,
      );
    });

    testWidgets('a user without deliveryOrders:read is redirected home', (
      tester,
    ) async {
      final list = await pumpAt(
        tester,
        _noAccessUser,
        '/sales/delivery-orders',
      );
      expect(list.router.state.uri.path, '/');
    });

    testWidgets('salesOrders:read alone does not open the list or an order', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _salesOrdersReaderUser,
        '/sales/delivery-orders/9',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('activates shell branch NavBranch.deliveryOrders (26)', (
      tester,
    ) async {
      await pumpAt(tester, _deliveryOrdersReaderUser, '/sales/delivery-orders');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.deliveryOrders, 26);
      expect(shell.navigationShell.currentIndex, NavBranch.deliveryOrders);
    });

    testWidgets('a user with deliveryOrders:read reaches an order', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _deliveryOrdersReaderUser,
        '/sales/delivery-orders/9',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/delivery-orders/9');
      expect(find.byKey(const Key('delivery_order_not_found')), findsOneWidget);
    });

    testWidgets('a user without deliveryOrders:read is redirected from an '
        'order', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/sales/delivery-orders/9',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a non-numeric id gives the not-found state', (tester) async {
      final handle = await pumpAt(
        tester,
        _deliveryOrdersReaderUser,
        '/sales/delivery-orders/abc',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/delivery-orders/abc');
      expect(find.byKey(const Key('delivery_order_not_found')), findsOneWidget);
    });
  });

  group('062-delivery-order-approval — /sales/delivery-order-approval gates on '
      'deliveryOrderApproval (94) read', () {
    testWidgets('a user with deliveryOrderApproval:read reaches the queue '
        '(here the no-facility notice, as the fixture user has none)', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _deliveryOrderApprovalReaderUser,
        '/sales/delivery-order-approval',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/delivery-order-approval');
      expect(
        find.byKey(const Key('delivery_order_approval_no_facility')),
        findsOneWidget,
      );
    });

    testWidgets('a user without deliveryOrderApproval:read is redirected '
        'home', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/sales/delivery-order-approval',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('deliveryOrders:read alone does not open the queue', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _deliveryOrdersReaderUser,
        '/sales/delivery-order-approval',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('deliveryOrderApproval:read alone does not open an order', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _deliveryOrderApprovalReaderUser,
        '/sales/delivery-orders/9',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('activates shell branch NavBranch.deliveryOrderApproval (27)', (
      tester,
    ) async {
      await pumpAt(
        tester,
        _deliveryOrderApprovalReaderUser,
        '/sales/delivery-order-approval',
      );
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.deliveryOrderApproval, 27);
      expect(
        shell.navigationShell.currentIndex,
        NavBranch.deliveryOrderApproval,
      );
    });
  });

  group('075-delivery-itineraries — /sales/delivery-itineraries gates on '
      'deliveryItineraries (87) read', () {
    testWidgets('a user with deliveryItineraries:read reaches the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _deliveryItinerariesReaderUser,
        '/sales/delivery-itineraries',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/delivery-itineraries');
      expect(
        find.byKey(const Key('delivery_itineraries_filter_button')),
        findsOneWidget,
      );
    });

    testWidgets('a user without deliveryItineraries:read is redirected home', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/sales/delivery-itineraries',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('deliveryOrders:read alone does not open the list or a trip', (
      tester,
    ) async {
      final list = await pumpAt(
        tester,
        _deliveryOrdersReaderUser,
        '/sales/delivery-itineraries',
      );
      expect(list.router.state.uri.path, '/');
      final trip = await pumpAt(
        tester,
        _deliveryOrdersReaderUser,
        '/sales/delivery-itineraries/58',
      );
      expect(trip.router.state.uri.path, '/');
    });

    testWidgets('deliveryItineraries:read alone does not open an order', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _deliveryItinerariesReaderUser,
        '/sales/delivery-orders/9',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a trip opens on its own route, and an unknown one is not '
        'found', (tester) async {
      final handle = await pumpAt(
        tester,
        _deliveryItinerariesReaderUser,
        '/sales/delivery-itineraries/999',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/delivery-itineraries/999');
      expect(find.byKey(const Key('itinerary_not_found')), findsOneWidget);
    });

    testWidgets('a non-numeric id shows not found, not an error', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _deliveryItinerariesReaderUser,
        '/sales/delivery-itineraries/abc',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/delivery-itineraries/abc');
      expect(find.byKey(const Key('itinerary_not_found')), findsOneWidget);
    });

    testWidgets('activates shell branch NavBranch.deliveryItineraries (36)', (
      tester,
    ) async {
      await pumpAt(
        tester,
        _deliveryItinerariesReaderUser,
        '/sales/delivery-itineraries',
      );
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.deliveryItineraries, 36);
      expect(shell.navigationShell.currentIndex, NavBranch.deliveryItineraries);
    });
  });

  group('078-commissions — /commissions gates on commissionsBySalesPerson '
      '(112) read', () {
    List<Override> overrides() {
      final repo = MockCommissionRepository();
      when(() => repo.listPeriods()).thenAnswer((_) async => []);
      return [commissionRepositoryProvider.overrideWithValue(repo)];
    }

    testWidgets('a user with read reaches the list', (tester) async {
      final handle = await pumpAt(
        tester,
        _commissionsReaderUser,
        '/commissions',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/commissions');
      expect(find.byKey(const Key('list_state_empty')), findsOneWidget);
    });

    testWidgets('a user without read is redirected home', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/commissions');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user without read cannot open a month', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/commissions/2026/1');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a month opens on its own route, with the agent', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _commissionsReaderUser,
        '/commissions/2026/1?agent=7',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/commissions/2026/1');
      expect(find.text('Enero de 2026'), findsOneWidget);
    });

    testWidgets('settings opens its own screen, not a month', (tester) async {
      final repo = MockCommissionRepository();
      when(() => repo.listAgents()).thenAnswer((_) async => []);
      final handle = await pumpAt(
        tester,
        _commissionsReaderUser,
        '/commissions/settings?section=agents',
        extraOverrides: [commissionRepositoryProvider.overrideWithValue(repo)],
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/commissions/settings');
      expect(handle.router.state.uri.queryParameters['section'], 'agents');
      expect(find.byKey(const Key('commission_settings_note')), findsOneWidget);
    });

    testWidgets('a user without read cannot open the settings', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/commissions/settings',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('an invalid month redirects to the list', (tester) async {
      final handle = await pumpAt(
        tester,
        _commissionsReaderUser,
        '/commissions/2026/13',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();
      expect(handle.router.state.uri.path, '/commissions');
    });

    testWidgets('activates shell branch NavBranch.commissions (37)', (
      tester,
    ) async {
      await pumpAt(
        tester,
        _commissionsReaderUser,
        '/commissions',
        extraOverrides: overrides(),
      );
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.commissions, 37);
      expect(shell.navigationShell.currentIndex, NavBranch.commissions);
    });
  });

  group('090-commissions-analytics — Mis comisiones and the drill-down gate '
      '(T006, T021, T024, T027)', () {
    const agentUser = User(
      userId: 'commission-agent',
      email: 'commission-agent@example.com',
      employeeId: 17,
      administrator: false,
      status: EntityStatus.active,
      sessionVersion: 1,
      readsOwnCommissionsOnly: true,
      privileges: [],
    );
    const tileReaderUser = User(
      userId: 'payments-analyst',
      email: 'payments-analyst@example.com',
      administrator: false,
      status: EntityStatus.active,
      sessionVersion: 1,
      settings: UserSettings(facilityId: 51),
      privileges: [
        Privilege(systemObject: SystemObject.receivedPayments, rawValue: 2),
      ],
    );
    const detail =
        '/analytics/detail?kind=commission_lines&from=2026-08-01&to=2026-08-31';

    List<Override> overrides() => [
      analyticsRepositoryProvider.overrideWithValue(FakeAnalyticsRepository()),
      analyticsTodayProvider.overrideWithValue(DateTime(2026, 12, 16)),
      commissionAnalyticsRepositoryProvider.overrideWithValue(
        FakeCommissionAnalyticsRepository(),
      ),
    ];

    testWidgets('the agent reaches their month, on shell branch '
        'NavBranch.myCommissions (50)', (tester) async {
      final handle = await pumpAt(
        tester,
        agentUser,
        '/my-commissions/2026/8',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/my-commissions/2026/8');
      expect(find.byKey(const Key('my_commissions_strip')), findsOneWidget);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.myCommissions, 50);
      expect(shell.navigationShell.currentIndex, NavBranch.myCommissions);
    });

    testWidgets('/my-commissions opens the current month; so does a future '
        'or invalid one', (tester) async {
      final now = DateTime.now();
      final handle = await pumpAt(
        tester,
        agentUser,
        '/my-commissions',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();
      expect(
        handle.router.state.uri.path,
        '/my-commissions/${now.year}/${now.month}',
      );

      handle.router.go('/my-commissions/${now.year + 1}/1');
      await tester.pumpAndSettle();
      expect(
        handle.router.state.uri.path,
        '/my-commissions/${now.year}/${now.month}',
      );

      handle.router.go('/my-commissions/2026/13');
      await tester.pumpAndSettle();
      expect(
        handle.router.state.uri.path,
        '/my-commissions/${now.year}/${now.month}',
      );
    });

    testWidgets('a 112 holder is sent home from Mis comisiones', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _commissionsReaderUser,
        '/my-commissions/2026/8',
        extraOverrides: overrides(),
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with no access is sent home from Mis comisiones', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/my-commissions/2026/8',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('the agent is refused Comisiones (112 only)', (tester) async {
      final handle = await pumpAt(
        tester,
        agentUser,
        '/commissions/2026/8',
        extraOverrides: overrides(),
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('the agent reaches the drill-down, and not Tablero', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        agentUser,
        detail,
        extraOverrides: overrides(),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(handle.router.state.uri.path, '/analytics/detail');
    });

    for (final path in [
      '/analytics',
      '/analytics/reports',
      '/analytics/explore',
      '/analytics/downloads',
    ]) {
      testWidgets('the agent is sent home from $path', (tester) async {
        final handle = await pumpAt(
          tester,
          agentUser,
          path,
          extraOverrides: overrides(),
        );
        expect(handle.router.state.uri.path, '/');
      });
    }

    testWidgets('a 112-only user reaches the drill-down; Tablero keeps its '
        'tile-family gate', (tester) async {
      final reader = await pumpAt(
        tester,
        _commissionsReaderUser,
        detail,
        extraOverrides: overrides(),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(reader.router.state.uri.path, '/analytics/detail');
      reader.router.go('/analytics');
      await tester.pump(const Duration(milliseconds: 300));
      expect(reader.router.state.uri.path, '/');
    });

    testWidgets('a tile-family user reaches the drill-down', (tester) async {
      final tiles = await pumpAt(
        tester,
        tileReaderUser,
        detail,
        extraOverrides: overrides(),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tiles.router.state.uri.path, '/analytics/detail');
    });

    testWidgets('a user with no access is sent home from the drill-down', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _noAccessUser, detail);
      expect(handle.router.state.uri.path, '/');
    });
  });

  group('079-purchase-requests — /purchases/requests gates on '
      'purchaseRequest (86) read', () {
    List<Override> overrides() {
      final repo = MockPurchaseRequestRepository();
      when(
        () => repo.list(
          all: any(named: 'all'),
          status: any(named: 'status'),
          facilityId: any(named: 'facilityId'),
          warehouseId: any(named: 'warehouseId'),
          creatorId: any(named: 'creatorId'),
          serial: any(named: 'serial'),
          from: any(named: 'from'),
          to: any(named: 'to'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async =>
            const CatalogPage(items: [], total: 0, pageIndex: 0, pageSize: 20),
      );
      when(() => repo.get(any())).thenThrow(const AppError.notFound());
      return [purchaseRequestRepositoryProvider.overrideWithValue(repo)];
    }

    testWidgets('a user with purchaseRequest:read reaches the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _purchaseRequestReaderUser,
        '/purchases/requests',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/requests');
      expect(find.byKey(const Key('list_state_empty')), findsOneWidget);
    });

    testWidgets('a user without purchaseRequest:read is redirected home', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _noAccessUser, '/purchases/requests');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with purchaseRequest:read reaches a request (here '
        'not found)', (tester) async {
      final handle = await pumpAt(
        tester,
        _purchaseRequestReaderUser,
        '/purchases/requests/9',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/requests/9');
      expect(
        find.byKey(const Key('purchase_request_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('a user without purchaseRequest:read is redirected from a '
        'request', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/purchases/requests/9',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('an approver with 96 read alone reaches a request (the '
        'server limits it to queued ones, mbe-api#381) but not the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _purchaseRequestApprovalReaderUser,
        '/purchases/requests/9',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();
      expect(handle.router.state.uri.path, '/purchases/requests/9');

      handle.router.go('/purchases/requests');
      await tester.pumpAndSettle();
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a non-numeric id gives the not-found state', (tester) async {
      final handle = await pumpAt(
        tester,
        _purchaseRequestReaderUser,
        '/purchases/requests/abc',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/requests/abc');
      expect(
        find.byKey(const Key('purchase_request_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('activates shell branch NavBranch.purchaseRequests (38)', (
      tester,
    ) async {
      await pumpAt(
        tester,
        _purchaseRequestReaderUser,
        '/purchases/requests',
        extraOverrides: overrides(),
      );
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.purchaseRequests, 38);
      expect(shell.navigationShell.currentIndex, NavBranch.purchaseRequests);
    });
  });

  group('079-purchase-requests — /purchases/request-approval gates on '
      'purchaseRequestApproval (96) read', () {
    List<Override> overrides() {
      final repo = MockPurchaseRequestRepository();
      when(
        () => repo.approvalQueue(
          facilityId: any(named: 'facilityId'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async =>
            const CatalogPage(items: [], total: 0, pageIndex: 0, pageSize: 20),
      );
      return [purchaseRequestRepositoryProvider.overrideWithValue(repo)];
    }

    testWidgets('a user with purchaseRequestApproval:read reaches the queue, '
        'on shell branch NavBranch.purchaseRequestApproval (39)', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _purchaseRequestApprovalReaderUser,
        '/purchases/request-approval',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/request-approval');
      expect(find.byKey(const Key('list_state_empty')), findsOneWidget);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.purchaseRequestApproval, 39);
      expect(
        shell.navigationShell.currentIndex,
        NavBranch.purchaseRequestApproval,
      );
    });

    testWidgets('a user without it is redirected home', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/purchases/request-approval',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('purchaseRequest:read alone does not open it', (tester) async {
      final handle = await pumpAt(
        tester,
        _purchaseRequestReaderUser,
        '/purchases/request-approval',
      );
      expect(handle.router.state.uri.path, '/');
    });
  });

  group('080-purchase-orders — /purchases/to-purchase and /purchases/orders '
      'gate on purchasesOrders (20) read', () {
    List<Override> overrides() {
      final repo = MockPurchaseOrderRepository();
      when(
        () => repo.toPurchase(
          facilityId: any(named: 'facilityId'),
          supplierId: any(named: 'supplierId'),
          noSupplier: any(named: 'noSupplier'),
          search: any(named: 'search'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => const ToPurchasePage(
          items: [],
          total: 0,
          pageIndex: 0,
          pageSize: 20,
        ),
      );
      when(() => repo.get(any())).thenThrow(const AppError.notFound());
      when(
        () => repo.list(
          all: any(named: 'all'),
          status: any(named: 'status'),
          supplierId: any(named: 'supplierId'),
          creatorId: any(named: 'creatorId'),
          orderId: any(named: 'orderId'),
          from: any(named: 'from'),
          to: any(named: 'to'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async =>
            const CatalogPage(items: [], total: 0, pageIndex: 0, pageSize: 20),
      );
      return [purchaseOrderRepositoryProvider.overrideWithValue(repo)];
    }

    testWidgets('a user with purchasesOrders:read reaches Órdenes de compra, '
        'on shell branch NavBranch.purchaseOrders (41)', (tester) async {
      final handle = await pumpAt(
        tester,
        _purchaseOrdersReaderUser,
        '/purchases/orders',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/orders');
      expect(find.byKey(const Key('list_state_empty')), findsOneWidget);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.purchaseOrders, 41);
      expect(shell.navigationShell.currentIndex, NavBranch.purchaseOrders);
      // Positional: Tickets de gasto (42, spec 081) follows it.
      expect(shell.navigationShell.route.branches.length, 54);
    });

    testWidgets('a user without it is redirected home from Órdenes de '
        'compra', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/purchases/orders');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with purchasesOrders:read reaches Por comprar, on '
        'shell branch NavBranch.toPurchase (40)', (tester) async {
      final handle = await pumpAt(
        tester,
        _purchaseOrdersReaderUser,
        '/purchases/to-purchase',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/to-purchase');
      expect(find.byKey(const Key('list_state_empty')), findsOneWidget);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.toPurchase, 40);
      expect(shell.navigationShell.currentIndex, NavBranch.toPurchase);
    });

    testWidgets('a user without it is redirected home from Por comprar', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/purchases/to-purchase',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('purchaseRequest:read alone opens neither', (tester) async {
      for (final location in [
        '/purchases/to-purchase',
        '/purchases/orders',
        '/purchases/orders/9',
      ]) {
        final handle = await pumpAt(
          tester,
          _purchaseRequestReaderUser,
          location,
        );
        expect(handle.router.state.uri.path, '/', reason: location);
      }
    });

    testWidgets('a user with purchasesOrders:read reaches an order (here not '
        'found), not shadowed by /purchases/requests', (tester) async {
      final handle = await pumpAt(
        tester,
        _purchaseOrdersReaderUser,
        '/purchases/orders/9',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/orders/9');
      expect(find.byKey(const Key('purchase_order_not_found')), findsOneWidget);
      expect(find.byKey(const Key('purchase_request_not_found')), findsNothing);
    });

    testWidgets('a user without purchasesOrders:read is redirected from an '
        'order', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/purchases/orders/9');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a non-numeric id gives the not-found state', (tester) async {
      final handle = await pumpAt(
        tester,
        _purchaseOrdersReaderUser,
        '/purchases/orders/abc',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/orders/abc');
      expect(find.byKey(const Key('purchase_order_not_found')), findsOneWidget);
    });
  });

  group('081-expense-vouchers — /sales/expense-vouchers gates on '
      'expenseTicket (82) read', () {
    List<Override> overrides() {
      final repo = MockExpenseVoucherRepository();
      when(() => repo.get(any())).thenThrow(const AppError.notFound());
      when(
        () => repo.list(
          status: any(named: 'status'),
          facility: any(named: 'facility'),
          creator: any(named: 'creator'),
          from: any(named: 'from'),
          to: any(named: 'to'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async =>
            const CatalogPage(items: [], total: 0, pageIndex: 0, pageSize: 20),
      );
      return [expenseVoucherRepositoryProvider.overrideWithValue(repo)];
    }

    testWidgets('a user with expenseTicket:read reaches the list, on shell '
        'branch NavBranch.expenseVouchers (42)', (tester) async {
      final handle = await pumpAt(
        tester,
        _expenseVoucherReaderUser,
        '/sales/expense-vouchers',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/expense-vouchers');
      expect(find.byKey(const Key('list_state_empty')), findsOneWidget);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.expenseVouchers, 42);
      expect(shell.navigationShell.currentIndex, NavBranch.expenseVouchers);
      expect(shell.navigationShell.route.branches.length, 54);
    });

    testWidgets('a user without it is redirected home from the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/sales/expense-vouchers',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with expenseTicket:read reaches a voucher (here not '
        'found)', (tester) async {
      final handle = await pumpAt(
        tester,
        _expenseVoucherReaderUser,
        '/sales/expense-vouchers/9',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/expense-vouchers/9');
      expect(
        find.byKey(const Key('expense_voucher_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('a user without it is redirected home from a voucher', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/sales/expense-vouchers/9',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a non-numeric id gives the not-found state', (tester) async {
      final handle = await pumpAt(
        tester,
        _expenseVoucherReaderUser,
        '/sales/expense-vouchers/abc',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/expense-vouchers/abc');
      expect(
        find.byKey(const Key('expense_voucher_not_found')),
        findsOneWidget,
      );
    });
  });

  group('084-accounts-payable — /purchases/payables gates on '
      'accountsPayable (19) read', () {
    List<Override> overrides() => [
      payablesRepositoryProvider.overrideWithValue(
        FakePayablesRepository(
          page: defaultPayablesPage(items: const [], total: 0),
        ),
      ),
    ];

    testWidgets('a user with accountsPayable:read reaches the summary, on '
        'shell branch NavBranch.accountsPayable (45)', (tester) async {
      final handle = await pumpAt(
        tester,
        _payablesReaderUser,
        '/purchases/payables',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/payables');
      expect(find.byKey(const Key('list_state_empty')), findsOneWidget);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.accountsPayable, 45);
      expect(shell.navigationShell.currentIndex, NavBranch.accountsPayable);
    });

    testWidgets('a user without it is redirected home', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/purchases/payables');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('receivables, supplier payments and purchase orders read '
        'cannot open it', (tester) async {
      final handle = await pumpAt(
        tester,
        const User(
          userId: 'purchasing-reader',
          email: 'purchasing-reader@example.com',
          administrator: false,
          status: EntityStatus.active,
          sessionVersion: 1,
          privileges: [
            Privilege(
              systemObject: SystemObject.accountsReceivable,
              rawValue: 2,
            ),
            Privilege(systemObject: SystemObject.supplierPayment, rawValue: 2),
            Privilege(systemObject: SystemObject.purchasesOrders, rawValue: 2),
          ],
        ),
        '/purchases/payables',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with accountsPayable:read reaches a supplier account '
        'by its address', (tester) async {
      final handle = await pumpAt(
        tester,
        _payablesReaderUser,
        '/purchases/payables/318',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/payables/318');
      expect(
        find.byKey(const Key('receivable_account_figures')),
        findsOneWidget,
      );
    });

    testWidgets('an address that is not a number is not found', (tester) async {
      final handle = await pumpAt(
        tester,
        _payablesReaderUser,
        '/purchases/payables/abc',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/payables/abc');
      expect(
        find.byKey(const Key('payable_account_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('a user without it is redirected home from a supplier '
        'account', (tester) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/purchases/payables/318',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('the summary keeps its filters in the address', (tester) async {
      final handle = await pumpAt(
        tester,
        _payablesReaderUser,
        '/purchases/payables?sort=oldest&overdue=1',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(
        handle.router.state.uri.toString(),
        '/purchases/payables?sort=oldest&overdue=1',
      );
    });
  });

  group('085-analytics-foundation — /analytics gates on any tile family '
      'read', () {
    List<Override> overrides() => [
      analyticsRepositoryProvider.overrideWithValue(FakeAnalyticsRepository()),
      analyticsTodayProvider.overrideWithValue(DateTime(2026, 12, 16)),
    ];

    testWidgets('a ReceivedPayments (33) reader reaches Tablero, on shell '
        'branch NavBranch.analyticsDashboard (46)', (tester) async {
      final handle = await pumpAt(
        tester,
        const User(
          userId: 'payments-analyst',
          email: 'payments-analyst@example.com',
          administrator: false,
          status: EntityStatus.active,
          sessionVersion: 1,
          settings: UserSettings(facilityId: 51),
          privileges: [
            Privilege(systemObject: SystemObject.receivedPayments, rawValue: 2),
          ],
        ),
        '/analytics',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/analytics');
      expect(find.byKey(const Key('analytics_section_payments')), findsOne);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.analyticsDashboard, 46);
      expect(shell.navigationShell.currentIndex, NavBranch.analyticsDashboard);
    });

    testWidgets('a user with no access is redirected home', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/analytics');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user without a tile family is redirected home: cost '
        '(37) alone opens none', (tester) async {
      final handle = await pumpAt(
        tester,
        const User(
          userId: 'cost-reader',
          email: 'cost-reader@example.com',
          administrator: false,
          status: EntityStatus.active,
          sessionVersion: 1,
          privileges: [
            Privilege(
              systemObject: SystemObject.grossProfitsByCustomer,
              rawValue: 2,
            ),
          ],
        ),
        '/analytics',
      );
      expect(handle.router.state.uri.path, '/');
    });
  });

  group('086-explorar-reportes — /analytics/reports and /analytics/explore '
      'gate on any measure family read', () {
    const commissionsUser = User(
      userId: 'commissions-analyst',
      email: 'commissions-analyst@example.com',
      administrator: false,
      status: EntityStatus.active,
      sessionVersion: 1,
      settings: UserSettings(facilityId: 51),
      privileges: [
        Privilege(
          systemObject: SystemObject.commissionsBySalesPerson,
          rawValue: 2,
        ),
      ],
    );

    testWidgets('a CommissionsBySalesPerson (112) reader reaches Reportes, on '
        'shell branch NavBranch.analyticsReports (47)', (tester) async {
      final handle = await pumpAt(
        tester,
        commissionsUser,
        '/analytics/reports',
        extraOverrides: [
          // The screens load the catalog; an empty one keeps them static.
          exploreCatalogProvider.overrideWith(
            (ref) async => const ExploreCatalog(),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/analytics/reports');
      expect(find.byType(ReportsScreen), findsOneWidget);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.analyticsReports, 47);
      expect(shell.navigationShell.currentIndex, NavBranch.analyticsReports);
      expect(shell.navigationShell.route.branches.length, 54);
    });

    testWidgets('a CommissionsBySalesPerson (112) reader reaches Explorar, on '
        'shell branch NavBranch.analyticsExplore (48)', (tester) async {
      final handle = await pumpAt(
        tester,
        commissionsUser,
        '/analytics/explore',
        extraOverrides: [
          // The screens load the catalog; an empty one keeps them static.
          exploreCatalogProvider.overrideWith(
            (ref) async => const ExploreCatalog(),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/analytics/explore');
      expect(find.byType(ExploreScreen), findsOneWidget);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.analyticsExplore, 48);
      expect(shell.navigationShell.currentIndex, NavBranch.analyticsExplore);
    });

    testWidgets('the same reader cannot open Tablero: commissions is not a '
        'tile family', (tester) async {
      final handle = await pumpAt(tester, commissionsUser, '/analytics');
      expect(handle.router.state.uri.path, '/');
    });

    for (final path in ['/analytics/reports', '/analytics/explore']) {
      testWidgets('a user with no access is redirected home from $path', (
        tester,
      ) async {
        final handle = await pumpAt(tester, _noAccessUser, path);
        expect(handle.router.state.uri.path, '/');
      });

      testWidgets('a user with no measure family is redirected home from '
          '$path: cost (37) alone opens none', (tester) async {
        final handle = await pumpAt(
          tester,
          const User(
            userId: 'cost-reader',
            email: 'cost-reader@example.com',
            administrator: false,
            status: EntityStatus.active,
            sessionVersion: 1,
            privileges: [
              Privilege(
                systemObject: SystemObject.grossProfitsByCustomer,
                rawValue: 2,
              ),
            ],
          ),
          path,
        );
        expect(handle.router.state.uri.path, '/');
      });
    }
  });

  group('089-payments-csv-downloads — /analytics/downloads gates on CSV '
      'downloads (113) read', () {
    User reader(String id, Map<SystemObject, int> rights) => User(
      userId: id,
      email: '$id@example.com',
      administrator: false,
      status: EntityStatus.active,
      sessionVersion: 1,
      settings: const UserSettings(facilityId: 51),
      privileges: [
        for (final e in rights.entries)
          Privilege(systemObject: e.key, rawValue: e.value),
      ],
    );

    Future<void> expectDownloads(WidgetTester tester, User user) async {
      final handle = await pumpAt(
        tester,
        user,
        '/analytics/downloads',
        extraOverrides: [
          analyticsRepositoryProvider.overrideWithValue(
            FakeAnalyticsRepository(),
          ),
          analyticsTodayProvider.overrideWithValue(DateTime(2026, 12, 16)),
        ],
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/analytics/downloads');
      expect(find.byType(DownloadsScreen), findsOneWidget);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.analyticsDownloads, 49);
      expect(shell.navigationShell.currentIndex, NavBranch.analyticsDownloads);
      expect(shell.navigationShell.route.branches.length, 54);
    }

    testWidgets('an administrator reaches Descargas CSV, on shell branch '
        'NavBranch.analyticsDownloads (49)', (tester) async {
      await expectDownloads(tester, _administratorUser);
    });

    testWidgets('a CSV downloads (113) reader alone reaches it, with no '
        'measure family', (tester) async {
      await expectDownloads(
        tester,
        reader('downloads-only', {SystemObject.downloadCSVFiles: 2}),
      );
    });

    testWidgets('qa089downloads (113, 8, 33) reaches it', (tester) async {
      await expectDownloads(
        tester,
        reader('qa089downloads', {
          SystemObject.downloadCSVFiles: 2,
          SystemObject.customerPayments: 2,
          SystemObject.receivedPayments: 2,
        }),
      );
    });

    testWidgets('a user without 113 is refused: no Descargas screen, home '
        'instead', (tester) async {
      for (final user in [
        _noAccessUser,
        // The files' own rights do not open the page.
        reader('qa089payments', {
          SystemObject.customerPayments: 2,
          SystemObject.receivedPayments: 2,
        }),
      ]) {
        final handle = await pumpAt(tester, user, '/analytics/downloads');
        expect(handle.router.state.uri.path, '/', reason: user.userId);
        expect(find.byType(DownloadsScreen), findsNothing);
      }
    });
  });

  group('091-fiscal-supplier-analytics — /analytics/fiscal gates on the '
      'fiscal or purchases family read', () {
    User reader(String id, SystemObject object) => User(
      userId: id,
      email: '$id@example.com',
      administrator: false,
      status: EntityStatus.active,
      sessionVersion: 1,
      settings: const UserSettings(facilityId: 51),
      privileges: [Privilege(systemObject: object, rawValue: 2)],
    );

    Future<void> expectPage(WidgetTester tester, User user) async {
      final handle = await pumpAt(
        tester,
        user,
        '/analytics/fiscal',
        extraOverrides: [
          analyticsRepositoryProvider.overrideWithValue(
            FakeAnalyticsRepository(),
          ),
          fiscalSuppliersRepositoryProvider.overrideWithValue(
            FakeFiscalSuppliersRepository(),
          ),
          analyticsTodayProvider.overrideWithValue(DateTime(2026, 12, 16)),
        ],
      );
      await tester.pumpAndSettle();
      expect(handle.router.state.uri.path, '/analytics/fiscal');
      expect(find.byType(FiscalSuppliersScreen), findsOneWidget);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.analyticsFiscal, 51);
      expect(shell.navigationShell.currentIndex, NavBranch.analyticsFiscal);
      expect(shell.navigationShell.route.branches.length, 54);
    }

    testWidgets('an administrator reaches it, on shell branch '
        'NavBranch.analyticsFiscal (51)', (tester) async {
      await expectPage(tester, _administratorUser);
    });

    for (final (id, object) in [
      ('qa091fdocs', SystemObject.fiscalDocuments),
      ('qa091fiscal', SystemObject.fiscalDocumentsReport),
      ('qa091purch', SystemObject.productsBySupplierReport),
      ('purchases-orders', SystemObject.purchasesOrders),
    ]) {
      testWidgets('a reader of ${object.name} alone reaches it', (
        tester,
      ) async {
        await expectPage(tester, reader(id, object));
      });
    }

    for (final (id, user) in [
      ('no access', _noAccessUser),
      // A tile family that is neither fiscal nor purchases opens Tablero, not
      // this page.
      ('sales only', reader('sales-only', SystemObject.salesByCustomer)),
      ('cost only', reader('cost-only', SystemObject.grossProfitsByCustomer)),
    ]) {
      testWidgets('$id is sent home', (tester) async {
        final handle = await pumpAt(tester, user, '/analytics/fiscal');
        expect(handle.router.state.uri.path, '/', reason: id);
        expect(find.byType(FiscalSuppliersScreen), findsNothing);
      });
    }
  });

  group('092-saved-views-schedules — the views and schedules routes gate on '
      'any measure family read', () {
    User reader(String id, SystemObject object) => User(
      userId: id,
      email: '$id@example.com',
      administrator: false,
      status: EntityStatus.active,
      sessionVersion: 1,
      settings: const UserSettings(facilityId: 51),
      privileges: [Privilege(systemObject: object, rawValue: 2)],
    );

    List<Override> overrides() => [
      savedViewsRepositoryProvider.overrideWithValue(
        FakeSavedViewsRepository(),
      ),
    ];

    final routes = <(String, Type, int)>[
      ('/analytics/views', SavedViewsScreen, NavBranch.analyticsViews),
      ('/analytics/views/7', ViewOpenerScreen, NavBranch.analyticsViews),
      ('/analytics/schedules', SchedulesScreen, NavBranch.analyticsSchedules),
      (
        '/analytics/schedules/3',
        ScheduleHistoryScreen,
        NavBranch.analyticsSchedules,
      ),
    ];

    for (final (path, screen, branch) in routes) {
      testWidgets('$path reaches its screen on shell branch $branch for a '
          'reader of one family', (tester) async {
        final handle = await pumpAt(
          tester,
          reader('fiscal-only', SystemObject.fiscalDocuments),
          path,
          extraOverrides: overrides(),
        );
        await tester.pump();
        expect(handle.router.state.uri.path, path);
        expect(find.byType(screen), findsOneWidget);
        final shell = tester.widget<AppShell>(find.byType(AppShell));
        expect(shell.navigationShell.currentIndex, branch);
      });

      testWidgets('$path sends a user with no right home', (tester) async {
        final handle = await pumpAt(tester, _noAccessUser, path);
        expect(handle.router.state.uri.path, '/');
        expect(find.byType(screen), findsNothing);
      });
    }

    testWidgets('a bad id still opens the opener, which will not find it', (
      tester,
    ) async {
      await pumpAt(
        tester,
        reader('fiscal-only', SystemObject.fiscalDocuments),
        '/analytics/views/abc',
        extraOverrides: overrides(),
      );
      await tester.pump();
      expect(find.byType(ViewOpenerScreen), findsOneWidget);
    });
  });

  group('088-receivables-customer-360 — /analytics/customers/:customerId '
      'gates on any sales or receivables family read', () {
    List<Override> overrides() => [
      analyticsRepositoryProvider.overrideWithValue(FakeAnalyticsRepository()),
      analyticsTodayProvider.overrideWithValue(DateTime(2026, 12, 16)),
    ];

    User reader(String id, SystemObject object) => User(
      userId: id,
      email: '$id@example.com',
      administrator: false,
      status: EntityStatus.active,
      sessionVersion: 1,
      settings: const UserSettings(facilityId: 51),
      privileges: [Privilege(systemObject: object, rawValue: 2)],
    );

    final readers = {
      'an administrator': _administratorUser,
      'a SalesByCustomer (34) reader': reader(
        'sales-analyst',
        SystemObject.salesByCustomer,
      ),
      'an AccountsReceivable (18) reader': reader(
        'receivables-analyst',
        SystemObject.accountsReceivable,
      ),
      'a CustomerDebtReport (46) reader': reader(
        'debt-analyst',
        SystemObject.customerDebtReport,
      ),
    };

    for (final MapEntry(key: who, value: user) in readers.entries) {
      testWidgets('$who reaches Cliente 360', (tester) async {
        final handle = await pumpAt(
          tester,
          user,
          customer360Path(9),
          extraOverrides: overrides(),
        );
        // Bounded: the fake's refunds page is shorter than its total, so the
        // paged table draws placeholder spinners that never settle.
        await tester.pump(const Duration(milliseconds: 100));

        expect(handle.router.state.uri.path, '/analytics/customers/9');
        expect(find.byType(Customer360Screen), findsOneWidget);
        // The same rule the entry points ask.
        expect(
          canOpenCustomer360(
            AccessControlService(
              AuthState.authenticated(token: 't', user: user),
            ),
          ),
          isTrue,
        );
      });
    }

    final refused = {
      'a user with no access': _noAccessUser,
      'a ReceivedPayments (33) reader, a family that is neither': reader(
        'payments-analyst',
        SystemObject.receivedPayments,
      ),
      'a cost (37) reader': reader(
        'cost-reader',
        SystemObject.grossProfitsByCustomer,
      ),
    };

    for (final MapEntry(key: who, value: user) in refused.entries) {
      testWidgets('$who is redirected home', (tester) async {
        final handle = await pumpAt(
          tester,
          user,
          customer360Path(9),
          extraOverrides: overrides(),
        );
        expect(handle.router.state.uri.path, '/');
        expect(
          canOpenCustomer360(
            AccessControlService(
              AuthState.authenticated(token: 't', user: user),
            ),
          ),
          isFalse,
        );
      });
    }

    testWidgets('the query is carried, and the page is pushed: back returns '
        'to the screen under it', (tester) async {
      final handle = await pumpAt(
        tester,
        _administratorUser,
        '/analytics',
        extraOverrides: overrides(),
      );
      await tester.pump(const Duration(milliseconds: 100));
      final router = handle.router;

      router.push(
        customer360Path(
          9,
          query: const ListQuery().withFacet('sucursal', '51'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(Customer360Screen), findsOneWidget);
      expect(router.state.uri.queryParameters, {'sucursal': '51'});

      await tester.tap(find.byType(BackButton));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
      expect(find.byType(Customer360Screen), findsNothing);
      expect(router.state.uri.path, '/analytics');
    });
  });

  group('083-accounts-receivable — /sales/receivables gates on '
      'accountsReceivable (18) read', () {
    List<Override> overrides() => [
      receivablesRepositoryProvider.overrideWithValue(
        FakeReceivablesRepository(page: defaultPage(items: const [], total: 0)),
      ),
    ];

    testWidgets('a user with accountsReceivable:read reaches the summary, on '
        'shell branch NavBranch.accountsReceivable (44)', (tester) async {
      final handle = await pumpAt(
        tester,
        _receivablesReaderUser,
        '/sales/receivables',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/receivables');
      expect(find.byKey(const Key('list_state_empty')), findsOneWidget);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.accountsReceivable, 44);
      expect(shell.navigationShell.currentIndex, NavBranch.accountsReceivable);
    });

    testWidgets('a user without it is redirected home', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/sales/receivables');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('payments:read and 101 alone cannot open it', (tester) async {
      final handle = await pumpAt(
        tester,
        const User(
          userId: 'payments-reader',
          email: 'payments-reader@example.com',
          administrator: false,
          status: EntityStatus.active,
          sessionVersion: 1,
          privileges: [
            Privilege(systemObject: SystemObject.customerPayments, rawValue: 2),
            Privilege(
              systemObject: SystemObject.searchCreditsFromAllStores,
              rawValue: 2,
            ),
          ],
        ),
        '/sales/receivables',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets(
      'a user with accountsReceivable:read reaches a customer account '
      'by its address',
      (tester) async {
        final handle = await pumpAt(
          tester,
          _receivablesReaderUser,
          '/sales/receivables/7',
          extraOverrides: overrides(),
        );
        await tester.pumpAndSettle();

        expect(handle.router.state.uri.path, '/sales/receivables/7');
        expect(
          find.byKey(const Key('receivable_account_figures')),
          findsOneWidget,
        );
      },
    );

    testWidgets('a user without it is redirected home from an account', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/sales/receivables/7',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('an address that is not a number is not found', (tester) async {
      final handle = await pumpAt(
        tester,
        _receivablesReaderUser,
        '/sales/receivables/abc',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/receivables/abc');
      expect(
        find.byKey(const Key('receivable_account_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('the summary keeps its filters in the address', (tester) async {
      final handle = await pumpAt(
        tester,
        _receivablesReaderUser,
        '/sales/receivables?sort=overdue&overdue=1',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(
        handle.router.state.uri.toString(),
        '/sales/receivables?sort=overdue&overdue=1',
      );
    });
  });

  group('082-supplier-payments — /purchases/supplier-payments gates on '
      'supplierPayment (21) read', () {
    List<Override> overrides() {
      final repo = MockSupplierPaymentRepository();
      when(() => repo.get(any())).thenThrow(const AppError.notFound());
      when(
        () => repo.list(
          supplierId: any(named: 'supplierId'),
          facilityId: any(named: 'facilityId'),
          method: any(named: 'method'),
          status: any(named: 'status'),
          from: any(named: 'from'),
          to: any(named: 'to'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async =>
            const CatalogPage(items: [], total: 0, pageIndex: 0, pageSize: 20),
      );
      return [supplierPaymentRepositoryProvider.overrideWithValue(repo)];
    }

    testWidgets('a user with supplierPayment:read reaches the list, on shell '
        'branch NavBranch.supplierPayments (43)', (tester) async {
      final handle = await pumpAt(
        tester,
        _supplierPaymentReaderUser,
        '/purchases/supplier-payments',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/supplier-payments');
      expect(find.byKey(const Key('list_state_empty')), findsOneWidget);
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.supplierPayments, 43);
      expect(shell.navigationShell.currentIndex, NavBranch.supplierPayments);
    });

    testWidgets('a user without it is redirected home from the list', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/purchases/supplier-payments',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with only purchasesOrders:read cannot open it', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _purchaseOrdersReaderUser,
        '/purchases/supplier-payments',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user with supplierPayment:read reaches a payment (here not '
        'found)', (tester) async {
      final handle = await pumpAt(
        tester,
        _supplierPaymentReaderUser,
        '/purchases/supplier-payments/9',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/supplier-payments/9');
      expect(
        find.byKey(const Key('supplier_payment_not_found')),
        findsOneWidget,
      );
    });

    testWidgets('a user without it is redirected home from a payment', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _noAccessUser,
        '/purchases/supplier-payments/9',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('"View payments" on a supplier record opens the filtered list '
        'with the shell already in the stack (regression #426: two shell '
        'pages on the root navigator)', (tester) async {
      final handle = await pumpAt(
        tester,
        _supplierAndPaymentsReaderUser,
        '/purchases/supplier-payments',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();
      final router = handle.router;

      router.push('/suppliers/1?view=true');
      await tester.pumpAndSettle();
      final viewPayments = find.byKey(const Key('supplier_view_payments'));
      await tester.ensureVisible(viewPayments);
      await tester.pumpAndSettle();
      await tester.tap(viewPayments);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        router.state.uri.toString(),
        '/purchases/supplier-payments?supplier=1',
      );
      expect(find.byType(AppShell), findsOneWidget);

      router.go('/suppliers');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('pushing a shell tab from a page outside the shell is refused '
        'with a message naming go() (#450)', (tester) async {
      final handle = await pumpAt(
        tester,
        _supplierAndPaymentsReaderUser,
        '/purchases/supplier-payments',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();
      final router = handle.router as ShellSafeGoRouter;

      router.push('/suppliers/1?view=true');
      await tester.pumpAndSettle();

      expect(router.pushClonesShell('/purchases/supplier-payments'), isTrue);
      expect(
        () => router.push('/purchases/supplier-payments'),
        throwsA(
          isA<FlutterError>().having(
            (e) => e.message,
            'message',
            contains('Use go("/purchases/supplier-payments")'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(router.state.uri.path, '/suppliers/1');
      expect(find.byType(AppShell), findsNothing);
    });

    testWidgets('from inside the shell, pushing a record or a route of the tab '
        'showing is allowed (#450)', (tester) async {
      final handle = await pumpAt(
        tester,
        _supplierAndPaymentsReaderUser,
        '/purchases/supplier-payments',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();
      final router = handle.router as ShellSafeGoRouter;

      expect(router.pushClonesShell('/purchases/supplier-payments/9'), isFalse);
      expect(router.pushClonesShell('/suppliers/1?view=true'), isFalse);

      router.push('/suppliers/1?view=true');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(router.state.uri.path, '/suppliers/1');
    });

    testWidgets('a non-numeric id gives the not-found state', (tester) async {
      final handle = await pumpAt(
        tester,
        _supplierPaymentReaderUser,
        '/purchases/supplier-payments/abc',
        extraOverrides: overrides(),
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/purchases/supplier-payments/abc');
      expect(
        find.byKey(const Key('supplier_payment_not_found')),
        findsOneWidget,
      );
    });
  });

  group('063-for-delivery-queue — /sales/for-delivery gates on forDeliver (91) '
      'read', () {
    testWidgets('a user with forDeliver:read reaches the queue', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _forDeliverReaderUser,
        '/sales/for-delivery',
      );
      await tester.pumpAndSettle();

      expect(handle.router.state.uri.path, '/sales/for-delivery');
      expect(
        find.byKey(const Key('for_delivery_filter_button')),
        findsOneWidget,
      );
    });

    testWidgets('a user without forDeliver:read is redirected home', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _noAccessUser, '/sales/for-delivery');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('deliveryOrders:read alone does not open the queue', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _deliveryOrdersReaderUser,
        '/sales/for-delivery',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('forDeliver:read alone does not open an order', (tester) async {
      final handle = await pumpAt(
        tester,
        _forDeliverReaderUser,
        '/sales/delivery-orders/9',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('activates shell branch NavBranch.forDelivery (28)', (
      tester,
    ) async {
      await pumpAt(tester, _forDeliverReaderUser, '/sales/for-delivery');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(NavBranch.forDelivery, 28);
      expect(shell.navigationShell.currentIndex, NavBranch.forDelivery);
    });
  });

  group('023-pos-ux-improvements — /sales/pos is the sales list (in the shell), '
      'the sale workspace moved to top-level sibling routes (research R1, '
      'contracts/pos-workspace.md §1)', () {
    testWidgets('a user with pos:read reaches /sales/pos (the sales list)', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _posReaderUser, '/sales/pos');
      expect(handle.router.state.uri.path, '/sales/pos');
    });

    testWidgets('a user without pos:read is redirected away from /sales/pos', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _noAccessUser, '/sales/pos');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets(
      'activates shell branch NavBranch.pos (18) for /sales/pos — the '
      'branch itself is unchanged; only what it renders moved',
      (tester) async {
        await pumpAt(tester, _posReaderUser, '/sales/pos');
        final shell = tester.widget<AppShell>(find.byType(AppShell));
        expect(shell.navigationShell.currentIndex, NavBranch.pos);
      },
    );

    testWidgets(
      'a user with pos:read reaches /sales/pos/new — the sale workspace, '
      'a top-level route with no shell around it',
      (tester) async {
        final handle = await pumpAt(tester, _posReaderUser, '/sales/pos/new');
        expect(handle.router.state.uri.path, '/sales/pos/new');
        // The initial `/` page's AppShell is still mid-exit-transition
        // right after `pumpAt`'s two bounded `pump()`s (which are enough
        // for `_redirect`'s own synchronous decision, but not for a page
        // transition to finish) — settle before asserting on the tree.
        await tester.pumpAndSettle();
        expect(find.byType(AppShell), findsNothing);
      },
    );

    testWidgets(
      'a user without pos:read is redirected away from /sales/pos/new',
      (tester) async {
        final handle = await pumpAt(tester, _noAccessUser, '/sales/pos/new');
        expect(handle.router.state.uri.path, '/');
      },
    );

    testWidgets(
      'the workspace route /sales/pos/:saleId parses its int param, gates '
      'identically to /new, and also renders with no shell',
      (tester) async {
        final handle = await pumpAt(tester, _posReaderUser, '/sales/pos/42');
        expect(handle.router.state.uri.path, '/sales/pos/42');
        await tester.pumpAndSettle();
        expect(find.byType(AppShell), findsNothing);
      },
    );

    testWidgets(
      'a user without pos:read is redirected away from /sales/pos/:saleId too',
      (tester) async {
        final handle = await pumpAt(tester, _noAccessUser, '/sales/pos/42');
        expect(handle.router.state.uri.path, '/');
      },
    );
  });

  group(
    '029-back-office-sales-orders — /sales/orders gates on salesOrders/read, '
    'not pos (contracts/routes.md §3, FR-002)',
    () {
      testWidgets(
        'a user with salesOrders:read reaches /sales/orders (the list)',
        (tester) async {
          final handle = await pumpAt(
            tester,
            _salesOrdersReaderUser,
            '/sales/orders',
          );
          expect(handle.router.state.uri.path, '/sales/orders');
        },
      );

      testWidgets('a user without salesOrders:read is redirected away from '
          '/sales/orders', (tester) async {
        final handle = await pumpAt(tester, _noAccessUser, '/sales/orders');
        expect(handle.router.state.uri.path, '/');
      });

      testWidgets(
        'a user holding only pos:read — not salesOrders — is redirected '
        'away from /sales/orders: the two guards are not folded into one',
        (tester) async {
          final handle = await pumpAt(tester, _posReaderUser, '/sales/orders');
          expect(handle.router.state.uri.path, '/');
        },
      );

      testWidgets('activates shell branch NavBranch.salesOrders (20) for '
          '/sales/orders', (tester) async {
        await pumpAt(tester, _salesOrdersReaderUser, '/sales/orders');
        final shell = tester.widget<AppShell>(find.byType(AppShell));
        expect(shell.navigationShell.currentIndex, NavBranch.salesOrders);
      });

      testWidgets(
        'a user with salesOrders:read reaches /sales/orders/new — the '
        'order screen, a top-level route with no shell around it',
        (tester) async {
          final handle = await pumpAt(
            tester,
            _salesOrdersReaderUser,
            '/sales/orders/new',
          );
          expect(handle.router.state.uri.path, '/sales/orders/new');
          await tester.pumpAndSettle();
          expect(find.byType(AppShell), findsNothing);
        },
      );

      testWidgets('a user without salesOrders:read is redirected away from '
          '/sales/orders/new', (tester) async {
        final handle = await pumpAt(tester, _noAccessUser, '/sales/orders/new');
        expect(handle.router.state.uri.path, '/');
      });

      testWidgets(
        'the order route /sales/orders/:orderId parses its int param and '
        'gates identically to /new',
        (tester) async {
          final handle = await pumpAt(
            tester,
            _salesOrdersReaderUser,
            '/sales/orders/42',
          );
          expect(handle.router.state.uri.path, '/sales/orders/42');
        },
      );

      testWidgets('a user without salesOrders:read is redirected away from '
          '/sales/orders/:orderId too', (tester) async {
        final handle = await pumpAt(tester, _noAccessUser, '/sales/orders/42');
        expect(handle.router.state.uri.path, '/');
      });
    },
  );

  group('040-sales-quotes — /sales/quotes gates on salesQuotes/read, not '
      'salesOrders or pos (research.md R6, R7)', () {
    testWidgets(
      'a user with salesQuotes:read reaches /sales/quotes (the list)',
      (tester) async {
        final handle = await pumpAt(
          tester,
          _salesQuotesReaderUser,
          '/sales/quotes',
        );
        expect(handle.router.state.uri.path, '/sales/quotes');
      },
    );

    testWidgets('a user without salesQuotes:read is redirected away from '
        '/sales/quotes', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/sales/quotes');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user holding only salesOrders:read — not salesQuotes — is '
        'redirected away from /sales/quotes: the two guards are not folded '
        'into one', (tester) async {
      final handle = await pumpAt(
        tester,
        _salesOrdersReaderUser,
        '/sales/quotes',
      );
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('activates shell branch NavBranch.salesQuotes (21) for '
        '/sales/quotes', (tester) async {
      await pumpAt(tester, _salesQuotesReaderUser, '/sales/quotes');
      final shell = tester.widget<AppShell>(find.byType(AppShell));
      expect(shell.navigationShell.currentIndex, NavBranch.salesQuotes);
    });

    testWidgets('a user with salesQuotes:read reaches /sales/quotes/new — the '
        'quote screen, a top-level route with no shell around it', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _salesQuotesReaderUser,
        '/sales/quotes/new',
      );
      expect(handle.router.state.uri.path, '/sales/quotes/new');
      await tester.pumpAndSettle();
      expect(find.byType(AppShell), findsNothing);
    });

    testWidgets('a user without salesQuotes:read is redirected away from '
        '/sales/quotes/new', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/sales/quotes/new');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets(
      'the quote route /sales/quotes/:quoteId parses its int param and '
      'gates identically to /new',
      (tester) async {
        final handle = await pumpAt(
          tester,
          _salesQuotesReaderUser,
          '/sales/quotes/42',
        );
        expect(handle.router.state.uri.path, '/sales/quotes/42');
      },
    );

    testWidgets('a user without salesQuotes:read is redirected away from '
        '/sales/quotes/:quoteId too', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/sales/quotes/42');
      expect(handle.router.state.uri.path, '/');
    });
  });

  group('018-nested-facility-management — NavBranch renumbering matches the '
      "shell's actual branch order (contracts/routes.md §2)", () {
    // The renumbering invariant (NavBranch.X == that destination's real
    // position among StatefulShellRoute branches) has no compile-time
    // enforcement — nav_destinations.dart and app_router.dart are two
    // hand-maintained lists that must stay in lockstep. Scoped to the
    // three destinations this feature actually renumbered (facilities,
    // paymentMethodOptions, taxpayerIssuers) rather than every
    // destination in kNavigationTree: the unrenumbered branches (pricing,
    // exchangeRates, expenses, vehicles, …) aren't mocked in this file's
    // `pumpAt`, and exhaustive coverage of branches this feature never
    // touched belongs to a broader nav-tree regression test, not here.
    final renumbered = _flattenDestinations(kNavigationTree).where(
      (d) => const {
        'facilities',
        'payment-method-options',
        'taxpayer-issuers',
      }.contains(d.id),
    );

    for (final destination in renumbered) {
      testWidgets('${destination.id} (branchIndex ${destination.branchIndex}) '
          'activates that exact shell branch', (tester) async {
        final handle = await pumpAt(
          tester,
          _renumberedBranchesReaderUser,
          destination.route,
        );
        expect(handle.router.state.uri.path, destination.route);
        final shell = tester.widget<AppShell>(find.byType(AppShell));
        expect(shell.navigationShell.currentIndex, destination.branchIndex);
      });
    }
  });

  group('037-sales-order-refinements — Sales Orders follows Point of Sale '
      '(FR-020, FR-021)', () {
    test('sales-orders is immediately after pos in the Sales group', () {
      final flattened = _flattenDestinations(kNavigationTree);
      final posIndex = flattened.indexWhere((d) => d.id == 'pos');
      final salesOrdersIndex = flattened.indexWhere(
        (d) => d.id == 'sales-orders',
      );

      expect(posIndex, isNonNegative);
      expect(salesOrdersIndex, posIndex + 1);
    });
  });

  group('018-nested-facility-management — removed list routes; surviving '
      'detail routes keep their guards (contracts/routes.md §5)', () {
    // A reader who holds warehouses/cashDrawers/pointsOfSale read but not
    // facilities:read (_childObjectsReaderUser) is the scenario FR-002's
    // "no longer resolves" is really about — but that user is exactly the
    // case the guard clause does NOT block, so GoRouter is left trying to
    // match an authorized location against a route that no longer exists
    // at all, which throws inside GoRouter itself rather than producing
    // an observable redirect. `_noAccessUser` below proves the same
    // FR-002 outcome (nothing resolves at these three bare paths) via the
    // path GoRouter actually handles gracefully: deny-by-default redirect.
    testWidgets('/warehouses no longer resolves to a list screen', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _noAccessUser, '/warehouses');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('/cash-drawers no longer resolves to a list screen', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _noAccessUser, '/cash-drawers');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('/points-of-sale no longer resolves to a list screen', (
      tester,
    ) async {
      final handle = await pumpAt(tester, _noAccessUser, '/points-of-sale');
      expect(handle.router.state.uri.path, '/');
    });

    // The highest-risk edit in this feature (research §4): the three
    // `_gateFor` clauses matching `startsWith('/warehouses')` etc. gate
    // the record detail routes too, not just the deleted list route. It
    // is the intuitive (and wrong) move to delete them alongside the list
    // screens — doing so would silently strip RBAC from every surviving
    // warehouse/cash-drawer/point-of-sale record screen with no crash and
    // no other failing test. These three assertions are what stand
    // between that mistake and a green suite.
    testWidgets('a user without warehouses:read is redirected away from '
        '/warehouses/5, not just /warehouses', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/warehouses/5');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user without cashDrawers:read is redirected away from '
        '/cash-drawers/5', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/cash-drawers/5');
      expect(handle.router.state.uri.path, '/');
    });

    testWidgets('a user without pointsOfSale:read is redirected away from '
        '/points-of-sale/5', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/points-of-sale/5');
      expect(handle.router.state.uri.path, '/');
    });
  });

  group('spec 035 FR-030: converted entities\' removed per-record routes '
      'redirect to their list, not "no route matched"', () {
    // One entry per entity as its routes are actually removed
    // (app_router.dart's `_convertedEntityListPaths` — the two lists MUST
    // stay in lockstep, since a path named here but not yet converted
    // would just pass against the still-live detail route).
    for (final path in [
      '/labels',
      '/expenses',
      '/vehicles',
      '/vehicle-operators',
      '/price-lists',
      '/exchange-rates',
      '/payment-method-options',
      '/employees',
      '/taxpayer-recipients',
    ]) {
      testWidgets('$path/new redirects to $path', (tester) async {
        final handle = await pumpAt(tester, _catalogsReaderUser, '$path/new');
        expect(handle.router.state.uri.path, path);
      });

      testWidgets('$path/1 redirects to $path', (tester) async {
        final handle = await pumpAt(tester, _catalogsReaderUser, '$path/1');
        expect(handle.router.state.uri.path, path);
      });

      testWidgets(
        '$path/1?view=true redirects to $path, not just to itself minus '
        'the query',
        (tester) async {
          final handle = await pumpAt(
            tester,
            _catalogsReaderUser,
            '$path/1?view=true',
          );
          expect(handle.router.state.uri.path, path);
        },
      );

      testWidgets(
        '$path itself is unaffected — the surviving list route, not a '
        'legacy record path',
        (tester) async {
          final handle = await pumpAt(tester, _catalogsReaderUser, path);
          expect(handle.router.state.uri.path, path);
        },
      );

      testWidgets('the redirect composes with the existing privilege gate for '
          '$path — a user without its read privilege hitting the legacy '
          '$path/1 still ends up denied, not on a list they cannot see', (
        tester,
      ) async {
        final handle = await pumpAt(tester, _noAccessUser, '$path/1');
        expect(handle.router.state.uri.path, '/');
      });
    }
  });

  group('spec 049 FR-004: exchange rates exist only on a multi-currency '
      'deployment', () {
    for (final location in [
      '/exchange-rates',
      '/exchange-rates/new',
      '/exchange-rates/7',
    ]) {
      testWidgets('with the option off, $location ends at /', (tester) async {
        final handle = await pumpAt(
          tester,
          _catalogsReaderUser,
          location,
          multiCurrency: false,
        );
        expect(handle.router.state.uri.path, '/');
      });
    }

    testWidgets('with the option on, /exchange-rates stays reachable', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _catalogsReaderUser,
        '/exchange-rates',
      );
      expect(handle.router.state.uri.path, '/exchange-rates');
    });

    testWidgets('the option does not affect other catalogs', (tester) async {
      final handle = await pumpAt(
        tester,
        _catalogsReaderUser,
        '/price-lists',
        multiCurrency: false,
      );
      expect(handle.router.state.uri.path, '/price-lists');
    });
  });

  group('046-catalog-improvements: Customers has per-record routes again '
      '(constitution §VI v1.13.3), gated on customers/read', () {
    for (final location in [
      '/customers/new',
      '/customers/1',
      '/customers/1?view=true',
    ]) {
      testWidgets('$location resolves to the customer detail screen', (
        tester,
      ) async {
        final handle = await pumpAt(tester, _catalogsReaderUser, location);
        expect(handle.router.state.uri.toString(), location);
      });
    }

    testWidgets('a user without customers/read hitting /customers/1 is '
        'denied', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/customers/1');
      expect(handle.router.state.uri.path, '/');
    });
  });

  group('050-supplier-sub-panels: Suppliers has per-record routes again '
      '(constitution §VI v1.14.0), gated on suppliers/read', () {
    for (final location in [
      '/suppliers/new',
      '/suppliers/1',
      '/suppliers/1?view=true',
    ]) {
      testWidgets('$location resolves to the supplier detail screen', (
        tester,
      ) async {
        final handle = await pumpAt(tester, _catalogsReaderUser, location);
        expect(handle.router.state.uri.toString(), location);
      });
    }

    testWidgets('a user without suppliers/read hitting /suppliers/1 is '
        'denied', (tester) async {
      final handle = await pumpAt(tester, _noAccessUser, '/suppliers/1');
      expect(handle.router.state.uri.path, '/');
    });
  });

  group('spec 035 T040-T042: facility-child entities\' removed per-record '
      'routes redirect to /facilities, the closest surviving surface — they '
      'have no top-level list of their own', () {
    for (final path in ['/warehouses', '/points-of-sale', '/cash-drawers']) {
      testWidgets('$path/new redirects to /facilities', (tester) async {
        final handle = await pumpAt(
          tester,
          _renumberedBranchesReaderUser,
          '$path/new',
        );
        expect(handle.router.state.uri.path, '/facilities');
      });

      testWidgets('$path/1 redirects to /facilities', (tester) async {
        final handle = await pumpAt(
          tester,
          _renumberedBranchesReaderUser,
          '$path/1',
        );
        expect(handle.router.state.uri.path, '/facilities');
      });

      testWidgets(
        '$path/1?view=true redirects to /facilities, not just to itself '
        'minus the query',
        (tester) async {
          final handle = await pumpAt(
            tester,
            _renumberedBranchesReaderUser,
            '$path/1?view=true',
          );
          expect(handle.router.state.uri.path, '/facilities');
        },
      );

      testWidgets(
        'the redirect composes with the /facilities privilege gate — a '
        'user without facilities:read hitting the legacy $path/1 still '
        'ends up denied, not on a screen they cannot see',
        (tester) async {
          final handle = await pumpAt(tester, _noAccessUser, '$path/1');
          expect(handle.router.state.uri.path, '/');
        },
      );
    }

    testWidgets('/facilities itself is unaffected by the redirect map', (
      tester,
    ) async {
      final handle = await pumpAt(
        tester,
        _renumberedBranchesReaderUser,
        '/facilities',
      );
      expect(handle.router.state.uri.path, '/facilities');
    });
  });
}

/// Flattens [kNavigationTree] to its leaf [NavDestination]s, in the same
/// order the tree lists them — [NavGroup.children] is already a flat
/// `List<NavDestination>` (no nested groups), so this is a single pass.
List<NavDestination> _flattenDestinations(List<NavItem> tree) {
  final result = <NavDestination>[];
  for (final item in tree) {
    switch (item) {
      case NavDestination():
        result.add(item);
      case NavGroup():
        result.addAll(item.children);
    }
  }
  return result;
}

/// Thin wrapper so `pumpAt`'s return type stays self-describing at call
/// sites (`handle.router.state.uri.path`).
class GoRouterTestHandle {
  GoRouterTestHandle(this.router);

  final GoRouter router;
}
