import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mbe_ui/core/access/access_control.dart';
import 'package:mbe_ui/core/access/access_right.dart';
import 'package:mbe_ui/core/access/system_object.dart';
import 'package:mbe_ui/features/auth/domain/entities/auth_session.dart';
import 'package:mbe_ui/features/auth/presentation/account/change_password_screen.dart';
import 'package:mbe_ui/features/auth/presentation/account/forgot_password_screen.dart';
import 'package:mbe_ui/features/auth/presentation/admin/user_detail_screen.dart';
import 'package:mbe_ui/features/auth/presentation/admin/user_profile_detail_screen.dart';
import 'package:mbe_ui/features/auth/presentation/admin/user_profiles_list_screen.dart';
import 'package:mbe_ui/features/auth/presentation/admin/users_list_screen.dart';
import 'package:mbe_ui/features/auth/presentation/login/login_screen.dart';
import 'package:mbe_ui/features/auth/presentation/session/auth_notifier.dart';
import 'package:mbe_ui/core/config/app_settings_provider.dart';
import 'package:mbe_ui/core/navigation/list_query.dart';
import 'package:mbe_ui/core/navigation/nav_destination.dart';
import 'package:mbe_ui/core/navigation/nav_destinations.dart';
import 'package:mbe_ui/core/widgets/app_shell.dart';
import 'package:mbe_ui/features/catalog/presentation/customer_detail_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/customers_list_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/employees_list_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/expenses_list_screen.dart';
import 'package:mbe_ui/features/commissions/presentation/mine/my_commissions_screen.dart';
import 'package:mbe_ui/features/commissions/presentation/periods/commission_periods_screen.dart';
import 'package:mbe_ui/features/commissions/presentation/settings/commission_settings_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/labels_list_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/merge_products_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/product_detail_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/products_list_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/supplier_detail_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/suppliers_list_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/taxpayer_recipients_list_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/vehicle_operators_list_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/facilities_list_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/facility_detail_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/payment_method_options_list_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/taxpayer_issuer_detail_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/taxpayer_issuers_list_screen.dart';
import 'package:mbe_ui/features/catalog/presentation/vehicles_list_screen.dart';
import 'package:mbe_ui/features/home/presentation/home_screen.dart';
import 'package:mbe_ui/features/pricing/presentation/exchange_rates_list_screen.dart';
import 'package:mbe_ui/features/pricing/presentation/price_lists_list_screen.dart';
import 'package:mbe_ui/features/pricing/presentation/pricing_grid_screen.dart';
import 'package:mbe_ui/features/pricing/presentation/pricing_screen.dart';
import 'package:mbe_ui/features/purchases/presentation/approval/purchase_request_approval_screen.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_voucher_detail_screen.dart';
import 'package:mbe_ui/features/sales/presentation/expense_vouchers/expense_vouchers_list_screen.dart';
import 'package:mbe_ui/features/purchases/presentation/orders/purchase_order_detail_screen.dart';
import 'package:mbe_ui/features/purchases/presentation/orders/purchase_orders_list_screen.dart';
import 'package:mbe_ui/features/purchases/presentation/requests/purchase_request_detail_screen.dart';
import 'package:mbe_ui/features/purchases/presentation/requests/purchase_requests_list_screen.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payable_account_screen.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/payables/payables_summary_screen.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivable_account_screen.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_paths.dart';
import 'package:mbe_ui/features/accounts/presentation/receivables/receivables_summary_screen.dart';
import 'package:mbe_ui/features/analytics/domain/analytics_family.dart';
import 'package:mbe_ui/features/analytics/domain/detail_query.dart';
import 'package:mbe_ui/features/analytics/presentation/analytics_paths.dart';
import 'package:mbe_ui/features/analytics/presentation/customer360/customer360_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/dashboard/analytics_dashboard_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/detail/analytics_detail_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/downloads/downloads_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/explore/explore_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/fiscal/fiscal_suppliers_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedule_history_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/schedules/schedules_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/views/saved_views_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/views/view_opener_screen.dart';
import 'package:mbe_ui/features/analytics/presentation/reports/reports_screen.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payment_detail_screen.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_list_screen.dart';
import 'package:mbe_ui/features/purchases/presentation/supplier_payments/supplier_payments_paths.dart';
import 'package:mbe_ui/features/purchases/presentation/to_purchase/to_purchase_screen.dart';
import 'package:mbe_ui/features/sales/presentation/capture/advanced_search_screen.dart';
import 'package:mbe_ui/features/sales/presentation/cash_session_detail_screen.dart';
import 'package:mbe_ui/features/sales/presentation/cash_sessions_screen.dart';
import 'package:mbe_ui/features/invoicing/presentation/fiscal_document_detail_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/counts/inventory_count_detail_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/counts/inventory_counts_list_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/issues/inventory_issue_detail_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/issues/inventory_issues_list_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/transfers/in_transit_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/transfers/inventory_transfer_detail_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/transfers/inventory_transfers_list_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/receipts/inventory_receipt_detail_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/receipts/inventory_receipts_list_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/kardex/kardex_selection.dart';
import 'package:mbe_ui/features/inventory/presentation/stock/product_stock_screen.dart';
import 'package:mbe_ui/features/inventory/presentation/stock/stock_list_screen.dart';
import 'package:mbe_ui/features/invoicing/presentation/fiscal_documents_list_screen.dart';
import 'package:mbe_ui/features/sales/presentation/for_delivery/pending_deliveries_filter.dart';
import 'package:mbe_ui/features/sales/presentation/for_delivery/pending_deliveries_screen.dart';
import 'package:mbe_ui/features/sales/presentation/orders/order_workspace_screen.dart';
import 'package:mbe_ui/features/sales/presentation/payment_verification/payment_verification_screen.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payment_detail_screen.dart';
import 'package:mbe_ui/features/sales/presentation/credit_notes/credit_notes_list_screen.dart';
import 'package:mbe_ui/features/sales/presentation/payments/payments_list_screen.dart';
import 'package:mbe_ui/features/sales/presentation/delivery_order_approval/delivery_order_approval_screen.dart';
import 'package:mbe_ui/features/sales/presentation/delivery_itineraries/delivery_itineraries_list_screen.dart';
import 'package:mbe_ui/features/sales/presentation/delivery_itineraries/delivery_itinerary_detail_screen.dart';
import 'package:mbe_ui/features/sales/presentation/delivery_orders/delivery_order_detail_screen.dart';
import 'package:mbe_ui/features/sales/presentation/delivery_orders/delivery_orders_list_screen.dart';
import 'package:mbe_ui/features/sales/presentation/refunds/refund_detail_screen.dart';
import 'package:mbe_ui/features/sales/presentation/refunds/refunds_list_screen.dart';
import 'package:mbe_ui/features/sales/presentation/orders/sales_orders_list_screen.dart';
import 'package:mbe_ui/features/sales/presentation/quotes/quote_screen.dart';
import 'package:mbe_ui/features/sales/presentation/quotes/sales_quotes_list_screen.dart';
import 'package:mbe_ui/features/sales/presentation/pos_sales_list_screen.dart';
import 'package:mbe_ui/features/sales/presentation/pos_workspace_screen.dart';
import 'package:mbe_ui/features/settings/presentation/user_settings_screen.dart';
import 'package:mbe_ui/app/router/shell_safe_router.dart';

/// Redirect guard skeleton (contracts/routes.md "Redirect guard summary").
/// Routes are registered by later phases; this provider gives them a
/// shared `GoRouter` instance to register against.
final goRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = _AuthRefreshListenable(ref);
  ref.onDispose(refreshListenable.dispose);

  // A pushed page (a record opened from its list) writes its own address
  // into the browser, so a reload or a copied link reopens that record
  // instead of the list (#370). go_router leaves the address alone on
  // push() unless this is set; it has no effect on native builds.
  GoRouter.optionURLReflectsImperativeAPIs = true;

  // Refuses a push that would clone the shell (#450): shell tabs are
  // reached with go().
  return ShellSafeGoRouter(
    initialLocation: '/',
    refreshListenable: refreshListenable,
    redirect: (context, state) => _redirect(ref, state),
    routes: [
      // Authenticated destinations live inside the shell: one branch per
      // top-level destination, so each keeps its own navigation state
      // (spec 010 US1; research.md §1). Detail/form/merge and /auth/* routes
      // are top-level siblings below — they render full-screen (no rail).
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/users',
                builder: (context, state) =>
                    UsersListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/products',
                builder: (context, state) =>
                    ProductsListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/price-lists',
                builder: (context, state) =>
                    PriceListsListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/pricing',
                builder: (context, state) =>
                    PricingGridScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/exchange-rates',
                builder: (context, state) => ExchangeRatesListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // Branch index is positional (contracts/routes.md §1, spec 012):
          // each new branch below is appended at the next available index,
          // in build order (Suppliers→Labels→Employees→Customers→
          // TaxpayerRecipients), not a pre-reserved slot.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/suppliers',
                builder: (context, state) =>
                    SuppliersListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/labels',
                builder: (context, state) =>
                    LabelsListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/employees',
                builder: (context, state) =>
                    EmployeesListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customers',
                builder: (context, state) =>
                    CustomersListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/taxpayer-recipients',
                builder: (context, state) => TaxpayerRecipientsListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // Branch index continues positionally from spec 012's last branch
          // (taxpayerRecipients = 10): spec 013 appends Expenses(11)→
          // Vehicles(12)→VehicleOperators(13) in build order
          // (contracts/routes.md §1).
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/expenses',
                builder: (context, state) =>
                    ExpensesListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vehicles',
                builder: (context, state) =>
                    VehiclesListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vehicle-operators',
                builder: (context, state) => VehicleOperatorsListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // Branch index continues positionally from spec 013's last branch
          // (vehicleOperators = 13): 018-nested-facility-management removed
          // the standalone Warehouses/CashDrawers/PointsOfSale branches spec
          // 014 had appended here — those catalogs no longer have their own
          // list screens, only their record detail routes survive (below) —
          // so Facilities is now this branch, followed by
          // PaymentMethodOptions and TaxpayerIssuers from spec 015
          // (contracts/routes.md §2). There is NO taxpayerCertificates
          // branch — Taxpayer Certificates is a child section of the
          // Taxpayer Issuer detail, not a standalone catalog (spec 015
          // research.md §9).
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/facilities',
                builder: (context, state) =>
                    FacilitiesListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/payment-method-options',
                builder: (context, state) => PaymentMethodOptionsListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/taxpayer-issuers',
                builder: (context, state) => TaxpayerIssuersListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 021-cash-sessions: appended last (index 17) — the nested
          // /sales/... form deliberately diverges from the 15 flat business
          // routes above (research.md §1).
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/sales/cash-sessions',
                builder: (context, state) =>
                    CashSessionsScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 020-point-of-sale: appended after cash-sessions (index 18) — same
          // append-don't-renumber rationale (nav_destinations.dart NavBranch).
          //
          // 023-pos-ux-improvements: this branch now renders the register's
          // sales list (`PosSalesListScreen`) rather than the sale capture
          // surface itself — the sale moved to the top-level
          // `/sales/pos/new` / `/sales/pos/:saleId` routes below, alongside
          // every other record's detail route, so it can render full-screen
          // with no rail (spec 023 research R1, contracts/pos-workspace.md).
          // The branch index and the `pos` gate are unchanged.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/sales/pos',
                builder: (context, state) =>
                    PosSalesListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 024-user-profiles: appended last (index 19), same rationale.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/user-profiles',
                builder: (context, state) =>
                    UserProfilesListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 029-back-office-sales-orders: appended last (index 20), same
          // rationale as `cashSessions` above. The order itself lives at the
          // top-level `/sales/orders/new` / `/sales/orders/:orderId` routes
          // below, alongside every other record's detail route, mirroring
          // spec 023's own split for `/sales/pos` (contracts/routes.md §2).
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/sales/orders',
                builder: (context, state) =>
                    SalesOrdersListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 040-sales-quotes: appended last (index 21), same rationale as
          // `cashSessions` above. The quote itself lives at the top-level
          // `/sales/quotes/new` / `/sales/quotes/:quoteId` routes below,
          // mirroring `/sales/orders`'s own split.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/sales/quotes',
                builder: (context, state) =>
                    SalesQuotesListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 054-payments-list-search: appended last (index 22), same rationale
          // as `cashSessions` above. A payment's own screen lives at the
          // top-level `/sales/payments/:paymentId` route below.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/sales/payments',
                builder: (context, state) =>
                    PaymentsListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 056-credit-notes: appended last (index 23), same rationale as
          // `payments` above. A note opens its backing payment's screen, the
          // top-level `/sales/payments/:paymentId` route below.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/sales/credit-notes',
                builder: (context, state) =>
                    CreditNotesListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 057-customer-refunds: appended last (index 24), same rationale as
          // `payments` above. A refund opens the top-level
          // `/sales/refunds/:refundId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/sales/refunds',
                builder: (context, state) =>
                    RefundsListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 060-payment-verification: appended last (index 25), same
          // rationale as `payments` above. Deliberately not under
          // `/sales/payments`: that prefix is gated on Customer Payments and
          // its `:paymentId` route would catch it. `PaymentsVerification`
          // (108) is its own right (see the gate below).
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: paymentVerificationPath,
                builder: (context, state) => PaymentVerificationScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 061-delivery-orders: appended last (index 26), same rationale as
          // `payments` above. Gated on SystemObject 71 (`deliveryOrders`)
          // read, see `_routeGate`. An order opens the top-level
          // `/sales/delivery-orders/:deliveryOrderId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: deliveryOrdersPath,
                builder: (context, state) => DeliveryOrdersListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 062-delivery-order-approval: appended last (index 27), same
          // rationale as `payments` above. Gated on SystemObject 94
          // (`deliveryOrderApproval`) read, see `_routeGate`. A row opens the
          // top-level `/sales/delivery-orders/:deliveryOrderId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: deliveryOrderApprovalPath,
                builder: (context, state) => DeliveryOrderApprovalScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 063-for-delivery-queue: appended last (index 28), same rationale
          // as `payments` above. Gated on SystemObject 91 (`forDeliver`)
          // read, see `_routeGate`. A row opens the top-level
          // `/sales/delivery-orders/:deliveryOrderId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: forDeliveryPath,
                builder: (context, state) => PendingDeliveriesScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 066-invoice-list-editor: appended last (index 29), same rationale
          // as `payments` above. Gated on SystemObject 23 (`fiscalDocuments`)
          // read, see `_routeGate`. A row opens the top-level
          // `/invoicing/fiscal-documents/:fiscalDocumentId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: fiscalDocumentsPath,
                builder: (context, state) => FiscalDocumentsListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 067-warehouse-receipts: appended last (index 30), same rationale
          // as `payments` above. Gated on SystemObject 15 (`inventoryReceipts`)
          // read, see `_routeGate`. A row opens the top-level
          // `/inventory/receipts/:receiptId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: inventoryReceiptsPath,
                builder: (context, state) => InventoryReceiptsListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 068-warehouse-issues: appended last (index 31), same rationale as
          // `payments` above. Gated on SystemObject 16 (`inventoryIssues`)
          // read, see `_routeGate`. A row opens the top-level
          // `/inventory/issues/:id` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: inventoryIssuesPath,
                builder: (context, state) => InventoryIssuesListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 069-inventory-transfers: appended last (index 32), same rationale
          // as `payments` above. Gated on SystemObject 17
          // (`inventoryTransfers`) read, see `_routeGate`. A row opens the
          // top-level `/inventory/transfers/:id` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: inventoryTransfersPath,
                builder: (context, state) => InventoryTransfersListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 070-inventory-adjustments-count: appended last (index 33), same
          // rationale as `payments` above. Gated on SystemObject 74
          // (`physicalCountAdjustment`) read, see `_routeGate`. A row opens
          // `/inventory/counts/:id`.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: inventoryCountsPath,
                builder: (context, state) => InventoryCountsListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 071-stock-kardex: appended last (index 34), same rationale as
          // `payments` above. Gated on SystemObject 67
          // (`warehouseStockReport`) read, see `_routeGate`. A row opens
          // `/inventory/stock/products/:id`.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: stockPath,
                builder: (context, state) =>
                    StockListScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 071-stock-kardex: appended last (index 35), same rationale as
          // `payments` above. Gated on SystemObject 32 (`kardex`) read, see
          // `_routeGate`. Product, warehouse and range live in the query.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: kardexPath,
                builder: (context, state) =>
                    KardexScreen(selection: KardexSelection.fromUri(state.uri)),
              ),
            ],
          ),
          // 075-delivery-itineraries: appended last (index 36), same rationale
          // as `payments` above. Gated on SystemObject 87
          // (`deliveryItineraries`) read, see `_routeGate`. A row opens the
          // top-level `/sales/delivery-itineraries/:itineraryId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: deliveryItinerariesPath,
                builder: (context, state) => DeliveryItinerariesListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 078-commissions: appended last (index 37), same rationale as
          // `payments` above. Gated on SystemObject 112
          // (`commissionsBySalesPerson`) read, see `_routeGate`. A row opens
          // the top-level `/commissions/:year/:month` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: commissionsPath,
                builder: (context, state) => const CommissionPeriodsScreen(),
              ),
            ],
          ),
          // 079-purchase-requests: appended last (index 38), same rationale as
          // `payments` above. Gated on SystemObject 86 (`purchaseRequest`)
          // read, see `_routeGate`. A row opens the top-level
          // `/purchases/requests/:requestId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: purchaseRequestsPath,
                builder: (context, state) => PurchaseRequestsListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 079-purchase-requests: appended last (index 39), same rationale as
          // `payments` above. Gated on SystemObject 96
          // (`purchaseRequestApproval`) read, see `_routeGate`. A row opens the
          // top-level `/purchases/requests/:requestId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: purchaseRequestApprovalPath,
                builder: (context, state) => PurchaseRequestApprovalScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 080-purchase-orders: appended last (index 40), same rationale as
          // `payments` above. Gated on SystemObject 20 (`purchasesOrders`)
          // read, see `_routeGate`. Crear orden pushes the top-level
          // `/purchases/orders/:orderId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: toPurchasePath,
                builder: (context, state) =>
                    ToPurchaseScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 080-purchase-orders: appended last (index 41), same rationale as
          // `payments` above. Gated on SystemObject 20 (`purchasesOrders`)
          // read, see `_routeGate`. A row tap pushes the top-level
          // `/purchases/orders/:orderId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: purchaseOrdersPath,
                builder: (context, state) => PurchaseOrdersListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 081-expense-vouchers: appended last (index 42), same rationale as
          // `payments` above. Gated on SystemObject 82 (`expenseTicket`)
          // read, see `_routeGate`. A row tap pushes the top-level
          // `/sales/expense-vouchers/:voucherId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: expenseVouchersPath,
                builder: (context, state) => ExpenseVouchersListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 082-supplier-payments: appended last (index 43), same rationale as
          // `payments` above. Gated on SystemObject 21 (`supplierPayment`)
          // read, see `_routeGate`. A row tap pushes the top-level
          // `/purchases/supplier-payments/:paymentId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: supplierPaymentsPath,
                builder: (context, state) => SupplierPaymentsListScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 083-accounts-receivable: appended last (index 44), same rationale as
          // `payments` above. Gated on SystemObject 18 (`accountsReceivable`)
          // read, see `_routeGate`. A row tap pushes the top-level
          // `/sales/receivables/:customerId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: receivablesPath,
                builder: (context, state) => ReceivablesSummaryScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 084-accounts-payable: appended last (index 45), same rationale as
          // `payments` above. Gated on SystemObject 19 (`accountsPayable`)
          // read, see `_routeGate`. A row tap pushes the top-level
          // `/purchases/payables/:supplierId` route.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: payablesPath,
                builder: (context, state) =>
                    PayablesSummaryScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 085-analytics-foundation: appended last (index 46), same rationale
          // as `payments` above. Gated on any tile family's read right, see
          // `_routeGate`.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: analyticsPath,
                builder: (context, state) => AnalyticsDashboardScreen(
                  query: ListQuery.fromUri(state.uri),
                ),
              ),
            ],
          ),
          // 086-explorar-reportes: appended last (indexes 47 and 48), same
          // rationale as `payments` above. Gated on any measure family's read
          // right, see `_routeGate`.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: analyticsReportsPath,
                builder: (context, state) =>
                    ReportsScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: analyticsExplorePath,
                builder: (context, state) =>
                    ExploreScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 089-payments-csv-downloads: appended last (index 49), same
          // rationale as `payments` above. Gated on CSV downloads (113)
          // read, see `_routeGate`.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: analyticsDownloadsPath,
                builder: (context, state) =>
                    DownloadsScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 090-commissions-analytics: appended last (index 50), same rationale
          // as `payments` above. Gated on the own-commissions flag
          // (`CommissionAgentGate`), see `_routeGate`.
          StatefulShellBranch(routes: [myCommissionsRoute()]),
          // 091-fiscal-supplier-analytics: appended last (index 51), same
          // rationale as `payments` above. Gated on the fiscal or purchases
          // family, see `_routeGate`.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: analyticsFiscalPath,
                builder: (context, state) =>
                    FiscalSuppliersScreen(query: ListQuery.fromUri(state.uri)),
              ),
            ],
          ),
          // 092-saved-views-schedules: appended last (indexes 52 and 53),
          // same rationale as `payments` above. Gated on any measure
          // family's read right, see `_routeGate`.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: analyticsViewsPath,
                builder: (context, state) =>
                    SavedViewsScreen(query: ListQuery.fromUri(state.uri)),
                routes: [
                  GoRoute(
                    path: ':viewId',
                    builder: (context, state) => ViewOpenerScreen(
                      viewId:
                          int.tryParse(state.pathParameters['viewId']!) ?? 0,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: analyticsSchedulesPath,
                builder: (context, state) =>
                    SchedulesScreen(query: ListQuery.fromUri(state.uri)),
                routes: [
                  GoRoute(
                    path: ':scheduleId',
                    builder: (context, state) => ScheduleHistoryScreen(
                      scheduleId:
                          int.tryParse(state.pathParameters['scheduleId']!) ??
                          0,
                      query: ListQuery.fromUri(state.uri),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/account/password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/auth/password-required',
        builder: (context, state) => const ChangePasswordScreen(forced: true),
      ),
      GoRoute(
        path: '/auth/account/settings',
        builder: (context, state) => const UserSettingsScreen(),
      ),
      GoRoute(
        path: '/auth/recover',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/users/new',
        builder: (context, state) => const UserDetailScreen(),
      ),
      GoRoute(
        path: '/users/:userId',
        builder: (context, state) => UserDetailScreen(
          userId: state.pathParameters['userId'],
          forceReadOnly: state.uri.queryParameters['view'] == 'true',
        ),
      ),
      GoRoute(
        path: '/user-profiles/new',
        builder: (context, state) => const UserProfileDetailScreen(),
      ),
      GoRoute(
        path: '/user-profiles/:profileId',
        builder: (context, state) => UserProfileDetailScreen(
          profileId: int.tryParse(state.pathParameters['profileId'] ?? ''),
          forceReadOnly: state.uri.queryParameters['view'] == 'true',
        ),
      ),
      GoRoute(
        path: '/products/new',
        builder: (context, state) => const ProductDetailScreen(),
      ),
      GoRoute(
        path: '/products/merge',
        builder: (context, state) => const MergeProductsScreen(),
      ),
      GoRoute(
        path: '/products/:productId',
        builder: (context, state) => ProductDetailScreen(
          productId: int.parse(state.pathParameters['productId']!),
          forceReadOnly: state.uri.queryParameters['view'] == 'true',
        ),
      ),
      GoRoute(
        path: '/products/:productId/pricing',
        builder: (context, state) => PricingScreen(
          initialProductId: int.parse(state.pathParameters['productId']!),
          initialProductDisplayText:
              state.uri.queryParameters['productDisplayText'],
        ),
      ),
      GoRoute(
        path: '/customers/new',
        builder: (context, state) => const CustomerDetailScreen(),
      ),
      GoRoute(
        path: '/customers/:customerId',
        builder: (context, state) => CustomerDetailScreen(
          customerId: int.parse(state.pathParameters['customerId']!),
          forceReadOnly: state.uri.queryParameters['view'] == 'true',
        ),
      ),
      GoRoute(
        path: '/suppliers/new',
        builder: (context, state) => const SupplierDetailScreen(),
      ),
      GoRoute(
        path: '/suppliers/:supplierId',
        builder: (context, state) => SupplierDetailScreen(
          supplierId: int.parse(state.pathParameters['supplierId']!),
          forceReadOnly: state.uri.queryParameters['view'] == 'true',
        ),
      ),
      GoRoute(
        path: '/facilities/new',
        builder: (context, state) => const FacilityDetailScreen(),
      ),
      GoRoute(
        path: '/facilities/:facilityId',
        builder: (context, state) => FacilityDetailScreen(
          facilityId: int.parse(state.pathParameters['facilityId']!),
          forceReadOnly: state.uri.queryParameters['view'] == 'true',
        ),
      ),
      GoRoute(
        path: '/taxpayer-issuers/new',
        builder: (context, state) => const TaxpayerIssuerDetailScreen(),
      ),
      GoRoute(
        // String path param — rfc is a client-supplied identity, not a
        // server-assigned int (spec 015 contracts/routes.md); no int.parse.
        path: '/taxpayer-issuers/:rfc',
        builder: (context, state) => TaxpayerIssuerDetailScreen(
          rfc: state.pathParameters['rfc'],
          forceReadOnly: state.uri.queryParameters['view'] == 'true',
        ),
      ),
      // 021-cash-sessions: no `/new` sibling — a session is opened from the
      // shift panel on the list screen itself, not a dedicated create form.
      // No `forceReadOnly` param — a session has no editable form to toggle
      // (contracts/routes.md §1).
      GoRoute(
        path: '/sales/cash-sessions/:cashSessionId',
        builder: (context, state) => CashSessionDetailScreen(
          cashSessionId: int.parse(state.pathParameters['cashSessionId']!),
        ),
      ),
      // 023-pos-ux-improvements: top-level siblings, not shell branches — the
      // sale workspace renders full-screen with no rail (contracts/
      // pos-workspace.md §1). `/new` opens with no sale until the first real
      // action; `:saleId` loads an existing one. Both share the `pos` read
      // gate the `/sales/pos` prefix already covers (see `_routeGate` below).
      GoRoute(
        path: '/sales/pos/new',
        builder: (context, state) => const PosWorkspaceScreen(),
      ),
      GoRoute(
        path: '/sales/pos/:saleId',
        builder: (context, state) => PosWorkspaceScreen(
          saleId: int.parse(state.pathParameters['saleId']!),
        ),
      ),
      // 029-back-office-sales-orders: same top-level-sibling shape as the
      // point-of-sale workspace above, and the same `int.parse` convention
      // every other detail route in this router uses — a non-numeric id
      // reaches go_router's own error builder rather than a bespoke
      // not-found screen, consistent with `/products/:productId` and every
      // sibling route here.
      GoRoute(
        path: '/sales/orders/new',
        builder: (context, state) => const OrderWorkspaceScreen(),
      ),
      GoRoute(
        path: '/sales/orders/:orderId',
        builder: (context, state) => OrderWorkspaceScreen(
          orderId: int.parse(state.pathParameters['orderId']!),
        ),
      ),
      // 040-sales-quotes: same top-level-sibling shape and `int.parse`
      // convention as `/sales/orders` above.
      GoRoute(
        path: '/sales/quotes/new',
        builder: (context, state) => const QuoteScreen(),
      ),
      GoRoute(
        path: '/sales/quotes/:quoteId',
        builder: (context, state) =>
            QuoteScreen(quoteId: int.parse(state.pathParameters['quoteId']!)),
      ),
      // 054-payments-list-search: a payment's own read-only screen. A
      // non-numeric id parses to `null`, which the screen shows as not found
      // rather than throwing here.
      GoRoute(
        path: '/sales/payments/:paymentId',
        builder: (context, state) => PaymentDetailScreen(
          paymentId: int.tryParse(state.pathParameters['paymentId'] ?? ''),
        ),
      ),
      // 057-customer-refunds: a refund's own full screen. A non-numeric id
      // parses to `null`, which the screen shows as not found.
      GoRoute(
        path: '/sales/refunds/:refundId',
        builder: (context, state) => RefundDetailScreen(
          refundId: int.tryParse(state.pathParameters['refundId'] ?? ''),
        ),
      ),
      // 061-delivery-orders: an order's own full screen, gated on
      // SystemObject 71 (`deliveryOrders`) read by the `_routeGate` prefix. A
      // non-numeric id parses to `null`, which the screen shows as not found.
      GoRoute(
        path: '$deliveryOrdersPath/:deliveryOrderId',
        builder: (context, state) => DeliveryOrderDetailScreen(
          deliveryOrderId: int.tryParse(
            state.pathParameters['deliveryOrderId'] ?? '',
          ),
        ),
      ),
      // 075-delivery-itineraries: a trip's own full screen, gated on
      // SystemObject 87 (`deliveryItineraries`) read by the `_routeGate`
      // prefix. A non-numeric id parses to `null`, which the screen shows as
      // not found.
      GoRoute(
        path: '$deliveryItinerariesPath/:itineraryId',
        builder: (context, state) => DeliveryItineraryDetailScreen(
          itineraryId: int.tryParse(state.pathParameters['itineraryId'] ?? ''),
        ),
      ),
      // 078-commissions: a month's own full screen, gated on SystemObject 112
      // (`commissionsBySalesPerson`) read by the `_routeGate` prefix. The
      // factory redirects an invalid or future month to the list.
      // The settings route is declared first so `settings` is not read as a
      // year.
      commissionSettingsRoute(),
      commissionMonthRoute(),
      // 066-invoice-list-editor: a document's own full screen, gated on
      // SystemObject 23 (`fiscalDocuments`) read by the `_routeGate` prefix. A
      // non-numeric id parses to `null`, which the screen shows as not found.
      GoRoute(
        path: '$fiscalDocumentsPath/:fiscalDocumentId',
        builder: (context, state) => FiscalDocumentDetailScreen(
          fiscalDocumentId: int.tryParse(
            state.pathParameters['fiscalDocumentId'] ?? '',
          ),
        ),
      ),
      // 079-purchase-requests: a request's own full screen, gated on
      // SystemObject 86 (`purchaseRequest`) read by the `_routeGate` prefix.
      // A non-numeric id parses to `null`, which the screen shows as not
      // found.
      GoRoute(
        path: '$purchaseRequestsPath/:requestId',
        builder: (context, state) => PurchaseRequestDetailScreen(
          requestId: int.tryParse(state.pathParameters['requestId'] ?? ''),
        ),
      ),
      // 080-purchase-orders: an order's own full screen, gated on
      // SystemObject 20 (`purchasesOrders`) read by the `_routeGate` prefix.
      // A non-numeric id parses to `null`, which the screen shows as not
      // found.
      GoRoute(
        path: '$purchaseOrdersPath/:orderId',
        builder: (context, state) => PurchaseOrderDetailScreen(
          orderId: int.tryParse(state.pathParameters['orderId'] ?? ''),
        ),
      ),
      // 081-expense-vouchers: a voucher's own full screen, gated on
      // SystemObject 82 (`expenseTicket`) read by the `_routeGate` prefix. A
      // non-numeric id parses to `null`, which the screen shows as not found.
      GoRoute(
        path: '$expenseVouchersPath/:voucherId',
        builder: (context, state) => ExpenseVoucherDetailScreen(
          voucherId: int.tryParse(state.pathParameters['voucherId'] ?? ''),
        ),
      ),
      // 082-supplier-payments: a payment's own full screen, gated on
      // SystemObject 21 (`supplierPayment`) read by the `_routeGate` prefix. A
      // non-numeric id parses to `null`, which the screen shows as not found.
      GoRoute(
        path: '$supplierPaymentsPath/:paymentId',
        builder: (context, state) => SupplierPaymentDetailScreen(
          paymentId: int.tryParse(state.pathParameters['paymentId'] ?? ''),
        ),
      ),
      // 083-accounts-receivable: a customer's own full screen, gated on
      // SystemObject 18 (`accountsReceivable`) read by the `_routeGate` prefix.
      // A non-numeric id parses to `null`, which the screen shows as not found.
      GoRoute(
        path: '$receivablesPath/:customerId',
        builder: (context, state) => ReceivableAccountScreen(
          customerId: int.tryParse(state.pathParameters['customerId'] ?? ''),
        ),
      ),
      // 084-accounts-payable: a supplier's own full screen, gated on
      // SystemObject 19 (`accountsPayable`) read by the `_routeGate` prefix.
      // A non-numeric id parses to `null`, which the screen shows as not found.
      GoRoute(
        path: '$payablesPath/:supplierId',
        builder: (context, state) => PayableAccountScreen(
          supplierId: int.tryParse(state.pathParameters['supplierId'] ?? ''),
        ),
      ),
      // 067-warehouse-receipts: a receipt's own full screen, gated on
      // SystemObject 15 (`inventoryReceipts`) read by the `_routeGate` prefix.
      // A non-numeric id parses to `null`, which the screen shows as not
      // found.
      GoRoute(
        path: '$inventoryReceiptsPath/:receiptId',
        builder: (context, state) => InventoryReceiptDetailScreen(
          receiptId: int.tryParse(state.pathParameters['receiptId'] ?? ''),
        ),
      ),
      // 068-warehouse-issues: an issue's own full screen, gated on
      // SystemObject 16 (`inventoryIssues`) read by the `_routeGate` prefix.
      // A non-numeric id parses to `null`, which the screen shows as not
      // found.
      GoRoute(
        path: '$inventoryIssuesPath/:id',
        builder: (context, state) => InventoryIssueDetailScreen(
          issueId: int.tryParse(state.pathParameters['id'] ?? ''),
        ),
      ),
      // 069-inventory-transfers: En tránsito, under the same gate. Declared
      // before `/:id`, or `in-transit` would be read as an id.
      GoRoute(
        path: inTransitPath,
        builder: (context, state) => const InTransitScreen(),
      ),
      // 069-inventory-transfers: a transfer's own full screen, gated on
      // SystemObject 17 (`inventoryTransfers`) read by the `_routeGate`
      // prefix. A non-numeric id parses to `null`, which the screen shows as
      // not found.
      GoRoute(
        path: '$inventoryTransfersPath/:id',
        builder: (context, state) => InventoryTransferDetailScreen(
          transferId: int.tryParse(state.pathParameters['id'] ?? ''),
        ),
      ),
      // 070-inventory-adjustments-count: a count's own full screen, gated on
      // SystemObject 74 (`physicalCountAdjustment`) read by the `_routeGate`
      // prefix. A non-numeric id parses to `null`, which the screen shows as
      // not found.
      GoRoute(
        path: '$inventoryCountsPath/:id',
        builder: (context, state) => InventoryCountDetailScreen(
          countId: int.tryParse(state.pathParameters['id'] ?? ''),
        ),
      ),
      // 071-stock-kardex: one product's stock in every warehouse, gated on
      // SystemObject 67 (`warehouseStockReport`) read by the `_routeGate`
      // prefix. A non-numeric id parses to `null`, which the screen shows as
      // not found.
      GoRoute(
        path: '$stockPath/products/:id',
        builder: (context, state) => ProductStockScreen(
          productId: int.tryParse(state.pathParameters['id'] ?? ''),
        ),
      ),
      // 071-stock-kardex: the Kardex as a pushed page, opened by the product
      // view's "Ver kardex" (pushing the `/inventory/kardex` branch from a
      // top-level page would stack a second shell on the root navigator).
      // Gated on SystemObject 32 (`kardex`) read by the `_routeGate` prefix.
      GoRoute(
        path: kardexPagePath,
        builder: (context, state) => KardexScreen(
          selection: KardexSelection.fromUri(state.uri),
          pushed: true,
        ),
      ),
      // 038-advanced-product-search: a top-level sibling, not a shell branch
      // — there is no nav entry for it. Search term, filters and page all
      // live in its address exactly like `/products` (contracts/
      // advanced-search-screen.md §1); the screen itself replaces its own
      // location for every in-screen navigation, never `context.go`, since
      // `go` would unmount whichever sale pushed it (research.md R1).
      GoRoute(
        path: advancedSearchPath,
        builder: (context, state) =>
            AdvancedSearchScreen(query: ListQuery.fromUri(state.uri)),
      ),
      // 085-analytics-foundation: an alert's drill-down, a top-level page
      // pushed over Tablero (research R2). Its definition lives in the query;
      // one that doesn't parse shows the not-found state. Sort and page
      // replace its own location. Gated with Tablero by the `_routeGate`
      // prefix `analyticsPath`.
      GoRoute(
        path: analyticsDetailPath,
        builder: (context, state) =>
            AnalyticsDetailScreen(query: DetailQuery.fromUri(state.uri)),
      ),
      // 088-receivables-customer-360: Cliente 360, a top-level page pushed
      // from the receivables list, the account, the customer record, Explorar
      // and Reportes (research R7). Period and branch live in the query
      // (`desde`, `hasta`, `sucursal`); an id that doesn't parse shows the
      // not-found state. Gated by its own `_routeGate` clause.
      GoRoute(
        path: '$analyticsCustomersPath/:customerId',
        builder: (context, state) => Customer360Screen(
          customerId: int.tryParse(state.pathParameters['customerId'] ?? ''),
          query: ListQuery.fromUri(state.uri),
        ),
      ),
    ],
  );
});

/// Notifies `GoRouter` to re-run [_redirect] whenever [authProvider]
/// changes — including the `401`-triggered transition to `unauthenticated`
/// (FR-003, SC-003; research.md §4).
class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(Ref ref) {
    _subscription = ref.listen(authProvider, (_, _) => notifyListeners());
  }

  late final ProviderSubscription<AsyncValue<AuthState>> _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

const _passwordRequiredLocation = '/auth/password-required';

String? _redirect(Ref ref, GoRouterState state) {
  final authState = ref.read(authProvider).value;
  // Still loading/erroring: let it settle, refreshListenable will re-run
  // this once `authProvider` resolves.
  if (authState == null || authState is AuthAuthenticating) return null;

  final isAuthRoute = state.matchedLocation.startsWith('/auth/');
  // Unlike the rest of /auth/*, this screen requires an active session
  // (FR-009 "a signed-in user"); /auth/recover is for users who can't sign in.
  final requiresSession =
      state.matchedLocation == '/auth/account/password' ||
      state.matchedLocation == _passwordRequiredLocation;

  if (authState is AuthUnauthenticated) {
    if (requiresSession) return '/auth/login';
    return isAuthRoute ? null : '/auth/login';
  }

  // Spec 048 US5: the server refuses everything but this screen's requests
  // while the flag is set, so nothing else is worth showing.
  final mustChangePassword =
      authState is AuthAuthenticated && authState.user.mustChangePassword;
  if (mustChangePassword) {
    return state.matchedLocation == _passwordRequiredLocation
        ? null
        : _passwordRequiredLocation;
  }
  if (state.matchedLocation == _passwordRequiredLocation) return '/';

  if (state.matchedLocation == '/auth/login') return '/';

  final legacyRecordRoute = _legacyRecordRouteRedirect(state.matchedLocation);
  if (legacyRecordRoute != null) return legacyRecordRoute;

  // Spec 049 FR-004: a single-currency deployment has no exchange-rates
  // screen, however the user got to its address.
  if (routeRequiresMultiCurrency(state.matchedLocation) &&
      !ref.read(multiCurrencyEnabledProvider)) {
    return '/';
  }

  final gate = _routeGate(state.matchedLocation);
  // Built from the state read above, not read from `accessControlProvider`:
  // this runs inside `authProvider`'s own change notification (the refresh
  // listener), before that provider has caught up, so on a reload or a
  // pasted link it still answered for the signed-out start and sent every
  // gated address home.
  final access = AccessControlService(authState);
  final allowed = switch (gate) {
    null => true,
    PrivilegeGate(:final object, :final right) => access.can(object, right),
    AnyPrivilegeGate(:final pairs, :final allowOwnCommissions) =>
      pairs.any((p) => access.can(p.$1, p.$2)) ||
          (allowOwnCommissions && access.readsOwnCommissionsOnly),
    AdministratorGate() => access.isAdministrator,
    CommissionAgentGate() => access.readsOwnCommissionsOnly,
  };
  if (!allowed) return '/';
  return null;
}

/// Spec 035 converts 14 entities from a pushed per-record route to the
/// shared record panel (`showRecordSheet`), opened from their own list
/// screen — one at a time, as each is converted. **This map MUST only name
/// an entity once its `/entity/new` and `/entity/:id` `GoRoute`s are
/// actually removed below** — `redirect` runs before route matching, so an
/// entry for an entity whose routes still exist would hijack its still-live
/// detail screen. Once an entity's routes are gone, an old bookmark/shared
/// link for it lands on that entity's list (FR-030) rather than "no route
/// matched". `warehouses` / `points-of-sale` / `cash-drawers` have no
/// top-level list screen of their own (they are facility children, opened
/// from `/facilities`) — an old link to one of *those* lands on
/// `/facilities` instead, the closest surviving surface.
const _convertedEntityListPaths = <String, String>{
  '/labels': '/labels',
  '/expenses': '/expenses',
  '/vehicles': '/vehicles',
  '/vehicle-operators': '/vehicle-operators',
  '/price-lists': '/price-lists',
  '/exchange-rates': '/exchange-rates',
  '/payment-method-options': '/payment-method-options',
  '/employees': '/employees',
  '/taxpayer-recipients': '/taxpayer-recipients',
  '/warehouses': '/facilities',
  '/points-of-sale': '/facilities',
  '/cash-drawers': '/facilities',
};

String? _legacyRecordRouteRedirect(String location) {
  for (final entry in _convertedEntityListPaths.entries) {
    final base = entry.key;
    if (location == base) continue; // the surviving list route itself
    final isRecordPath =
        location == '$base/new' || RegExp('^$base/[^/]+\$').hasMatch(location);
    if (isRecordPath) return entry.value;
  }
  return null;
}

/// The [NavGate] for a route, per contracts/routes.md. Returns `null` for
/// unguarded routes. Most routes are a [PrivilegeGate] on `AccessRight.read`
/// (the convention — a route's own screen then further restricts
/// create/update/delete actions); `/products/merge` is a deliberate
/// exception, since its only purpose is the create-gated merge action
/// mbe-api itself enforces (specs/008-merge-products research.md §5,
/// plan.md §IV design note) — gating it on Read would expose a screen a
/// Read-only user could never successfully use. `/user-profiles` is an
/// [AdministratorGate] — mbe-api exposes no `SystemObject` for profiles
/// (024-user-profiles research.md §2).
NavGate? _routeGate(String location) {
  if (location == '/products/merge') {
    return PrivilegeGate(SystemObject.productsMerge, AccessRight.create);
  }
  // Checked before the generic '/users' gate below: `/user-profiles` does
  // NOT start with '/users', so ordering is not load-bearing today, but the
  // two prefixes are kept unambiguous and explicitly tested (024-user-profiles
  // contracts/routes.md §2) rather than relying on that not mattering.
  if (location.startsWith('/user-profiles')) {
    return const AdministratorGate();
  }
  if (location.startsWith('/users')) {
    return PrivilegeGate(SystemObject.users, AccessRight.read);
  }
  // Checked before the generic '/products' gate below: this nested route
  // is the product detail screen's "view pricing" shortcut and must gate on
  // pricing read access, not products read access (the button that links
  // here is itself hidden without it — product_detail_screen.dart).
  if (location.startsWith('/products/') && location.endsWith('/pricing')) {
    return PrivilegeGate(SystemObject.pricing, AccessRight.read);
  }
  if (location.startsWith('/products')) {
    return PrivilegeGate(SystemObject.products, AccessRight.read);
  }
  if (location.startsWith('/price-lists')) {
    return PrivilegeGate(SystemObject.priceLists, AccessRight.read);
  }
  if (location.startsWith('/pricing')) {
    return PrivilegeGate(SystemObject.pricing, AccessRight.read);
  }
  if (location.startsWith('/exchange-rates')) {
    return PrivilegeGate(SystemObject.exchangeRates, AccessRight.read);
  }
  if (location.startsWith('/suppliers')) {
    return PrivilegeGate(SystemObject.suppliers, AccessRight.read);
  }
  if (location.startsWith('/labels')) {
    return PrivilegeGate(SystemObject.labels, AccessRight.read);
  }
  if (location.startsWith('/employees')) {
    return PrivilegeGate(SystemObject.employees, AccessRight.read);
  }
  if (location.startsWith('/customers')) {
    return PrivilegeGate(SystemObject.customers, AccessRight.read);
  }
  if (location.startsWith('/taxpayer-recipients')) {
    return PrivilegeGate(SystemObject.taxpayerRecipients, AccessRight.read);
  }
  if (location.startsWith('/expenses')) {
    return PrivilegeGate(SystemObject.expenses, AccessRight.read);
  }
  if (location.startsWith('/vehicles')) {
    return PrivilegeGate(SystemObject.vehicle, AccessRight.read);
  }
  if (location.startsWith('/vehicle-operators')) {
    return PrivilegeGate(SystemObject.vehicleOperators, AccessRight.read);
  }
  if (location.startsWith('/warehouses')) {
    return PrivilegeGate(SystemObject.warehouses, AccessRight.read);
  }
  if (location.startsWith('/cash-drawers')) {
    return PrivilegeGate(SystemObject.cashDrawers, AccessRight.read);
  }
  if (location.startsWith('/points-of-sale')) {
    return PrivilegeGate(SystemObject.pointsOfSale, AccessRight.read);
  }
  if (location.startsWith('/facilities')) {
    return PrivilegeGate(SystemObject.facilities, AccessRight.read);
  }
  if (location.startsWith('/payment-method-options')) {
    return PrivilegeGate(SystemObject.paymentMethodOptions, AccessRight.read);
  }
  if (location.startsWith('/taxpayer-issuers')) {
    return PrivilegeGate(SystemObject.taxpayers, AccessRight.read);
  }
  // 021-cash-sessions: gated on `pos` (44), not `cashSessionClose` (111) —
  // the latter would lock out the cashiers the screen exists for. Close
  // itself is gated separately, inside the screen (contracts/routes.md §2).
  if (location.startsWith('/sales/cash-sessions')) {
    return PrivilegeGate(SystemObject.pos, AccessRight.read);
  }
  // 020-point-of-sale: same `pos` privilege — line-level mutations are
  // additionally gated on `salesOrders` inside the screen itself
  // (contracts/pos-screen.md §2), not at the route level.
  if (location.startsWith('/sales/pos')) {
    return PrivilegeGate(SystemObject.pos, AccessRight.read);
  }
  // 029-back-office-sales-orders: deliberately `salesOrders`, not `pos` —
  // a back-office salesperson with no register privilege must reach this
  // screen, and a cashier without sales-order rights must not
  // (contracts/routes.md §3, FR-002). Its own clause, not folded into the
  // `/sales/pos` one above.
  if (location.startsWith('/sales/orders')) {
    return PrivilegeGate(SystemObject.salesOrders, AccessRight.read);
  }
  // 040-sales-quotes: its own `SystemObject` (30), not `salesOrders` — a
  // quote and an order are permissioned separately server-side, and this
  // clause matches every quote route, including `/new` and `/:id`, since
  // they all share the `/sales/quotes` prefix (FR-001, FR-002).
  if (location.startsWith('/sales/quotes')) {
    return PrivilegeGate(SystemObject.salesQuotes, AccessRight.read);
  }
  // 060-payment-verification: `paymentsVerification` (108) read, matching the
  // server's /customer-payments/unverified. Placed before the
  // `/sales/payments` clause below so the order never depends on how the two
  // prefixes compare, and documented here as §IV requires.
  if (location.startsWith(paymentVerificationPath)) {
    return PrivilegeGate(SystemObject.paymentsVerification, AccessRight.read);
  }
  // 054-payments-list-search: `customerPayments` (8), matching the server. The
  // prefix covers the list and every `/sales/payments/:paymentId`. The
  // cross-facility mode is gated separately, inside the screen, on
  // `paymentsEditor` (100).
  if (location.startsWith('/sales/payments')) {
    return PrivilegeGate(SystemObject.customerPayments, AccessRight.read);
  }
  // 057-customer-refunds: `customerRefunds` (22) read. The prefix covers
  // `/sales/refunds/:refundId`; the list branch joins it in a later task.
  if (location.startsWith('/sales/refunds')) {
    return PrivilegeGate(SystemObject.customerRefunds, AccessRight.read);
  }
  // 062-delivery-order-approval: SystemObject 94 (`deliveryOrderApproval`)
  // read, matching the server's GET /delivery-orders/approval. Placed before
  // the `deliveryOrdersPath` clause below so the order never depends on how
  // the two prefixes compare: `/sales/delivery-order-approval` doesn't start
  // with `/sales/delivery-orders`, but a later path could, and 71 read must
  // not open this screen.
  if (location.startsWith(deliveryOrderApprovalPath)) {
    return PrivilegeGate(SystemObject.deliveryOrderApproval, AccessRight.read);
  }
  // 063-for-delivery-queue: SystemObject 91 (`forDeliver`) read, matching the
  // server's GET /delivery-itineraries/deliveries. `/sales/for-delivery`
  // shares no prefix with the delivery order paths, and 71 read must not
  // open this screen.
  if (location.startsWith(forDeliveryPath)) {
    return PrivilegeGate(SystemObject.forDeliver, AccessRight.read);
  }
  // 066-invoice-list-editor: SystemObject 23 (`fiscalDocuments`) read,
  // matching the server's GET /fiscal-documents. The prefix covers the list
  // and every `/invoicing/fiscal-documents/:fiscalDocumentId`.
  if (location.startsWith(fiscalDocumentsPath)) {
    return PrivilegeGate(SystemObject.fiscalDocuments, AccessRight.read);
  }
  // 067-warehouse-receipts: SystemObject 15 (`inventoryReceipts`) read,
  // matching the server's GET /inventory-receipts. The prefix covers the list
  // and every `/inventory/receipts/:id`.
  if (location.startsWith(inventoryReceiptsPath)) {
    return PrivilegeGate(SystemObject.inventoryReceipts, AccessRight.read);
  }
  // 068-warehouse-issues: SystemObject 16 (`inventoryIssues`) read, matching
  // the server's GET /inventory-issues. The prefix covers the list and every
  // `/inventory/issues/:id`.
  if (location.startsWith(inventoryIssuesPath)) {
    return PrivilegeGate(SystemObject.inventoryIssues, AccessRight.read);
  }
  // 069-inventory-transfers: SystemObject 17 (`inventoryTransfers`) read,
  // matching the server's GET /inventory-transfers. The prefix covers the
  // list and every `/inventory/transfers/...` route.
  if (location.startsWith(inventoryTransfersPath)) {
    return PrivilegeGate(SystemObject.inventoryTransfers, AccessRight.read);
  }
  // 070-inventory-adjustments-count: SystemObject 74
  // (`physicalCountAdjustment`) read, matching the server's GET
  // /inventory-counts. The prefix covers the list and every
  // `/inventory/counts/:id`.
  if (location.startsWith(inventoryCountsPath)) {
    return PrivilegeGate(
      SystemObject.physicalCountAdjustment,
      AccessRight.read,
    );
  }
  // 071-stock-kardex: SystemObject 67 (`warehouseStockReport`) read,
  // matching the server's GET /stock. The prefix covers the list and every
  // `/inventory/stock/products/:id`.
  if (location.startsWith(stockPath)) {
    return PrivilegeGate(SystemObject.warehouseStockReport, AccessRight.read);
  }
  // 071-stock-kardex: SystemObject 32 (`kardex`) read, matching the server's
  // GET /kardex.
  if (location.startsWith(kardexPath)) {
    return PrivilegeGate(SystemObject.kardex, AccessRight.read);
  }
  // 075-delivery-itineraries: SystemObject 87 (`deliveryItineraries`) read,
  // matching the server's GET /delivery-itineraries. The prefix covers the
  // list and every `/sales/delivery-itineraries/:itineraryId`. It shares no
  // prefix with the delivery order paths, and 71 read must not open it.
  if (location.startsWith(deliveryItinerariesPath)) {
    return PrivilegeGate(SystemObject.deliveryItineraries, AccessRight.read);
  }
  // 079-purchase-requests: SystemObject 86 (`purchaseRequest`) read,
  // matching the server's GET /purchase-requests. A request's detail
  // (`/purchases/requests/:requestId`) also opens to 96
  // (`purchaseRequestApproval`) read, which the server allows while the
  // request is in the approval queue (mbe-api#381).
  if (location.startsWith('$purchaseRequestsPath/')) {
    return const AnyPrivilegeGate([
      (SystemObject.purchaseRequest, AccessRight.read),
      (SystemObject.purchaseRequestApproval, AccessRight.read),
    ]);
  }
  if (location.startsWith(purchaseRequestsPath)) {
    return PrivilegeGate(SystemObject.purchaseRequest, AccessRight.read);
  }
  // 079-purchase-requests: SystemObject 96 (`purchaseRequestApproval`) read,
  // matching the server's GET /purchase-requests/approval-queue. It shares
  // no prefix with `/purchases/requests`, and 86 read must not open it.
  if (location.startsWith(purchaseRequestApprovalPath)) {
    return PrivilegeGate(
      SystemObject.purchaseRequestApproval,
      AccessRight.read,
    );
  }
  // 080-purchase-orders: SystemObject 20 (`purchasesOrders`) read, matching
  // the server's GET /purchase-orders. The prefix covers the list and every
  // `/purchases/orders/:orderId`; it shares no prefix with
  // `/purchases/requests`, and 86 read must not open it.
  if (location.startsWith(purchaseOrdersPath)) {
    return PrivilegeGate(SystemObject.purchasesOrders, AccessRight.read);
  }
  // 080-purchase-orders: SystemObject 20 (`purchasesOrders`) read, matching
  // the server's GET /purchase-orders/to-purchase.
  if (location.startsWith(toPurchasePath)) {
    return PrivilegeGate(SystemObject.purchasesOrders, AccessRight.read);
  }
  // 082-supplier-payments: SystemObject 21 (`supplierPayment`) read, matching
  // the server's GET /supplier-payments. The prefix covers the list and every
  // `/purchases/supplier-payments/:paymentId`; it shares no prefix with
  // `/purchases/orders`, and 20 read must not open it.
  if (location.startsWith(supplierPaymentsPath)) {
    return PrivilegeGate(SystemObject.supplierPayment, AccessRight.read);
  }
  // 083-accounts-receivable: SystemObject 18 (`accountsReceivable`) read,
  // matching the server's GET /accounts-receivable. The prefix covers the
  // summary and every `/sales/receivables/:customerId`. It shares no prefix
  // with the other `/sales/*` destinations, and no earlier clause matches it.
  if (location.startsWith(receivablesPath)) {
    return PrivilegeGate(SystemObject.accountsReceivable, AccessRight.read);
  }
  // 084-accounts-payable: SystemObject 19 (`accountsPayable`) read, matching
  // the server's GET /accounts-payable. The prefix covers the summary and every
  // `/purchases/payables/:supplierId`. It shares no prefix with
  // `/purchases/orders`, `/purchases/requests` or
  // `/purchases/supplier-payments`, and no earlier clause matches it.
  if (location.startsWith(payablesPath)) {
    return PrivilegeGate(SystemObject.accountsPayable, AccessRight.read);
  }
  // 088-receivables-customer-360: Cliente 360 needs any read pair of the
  // sales or receivables family (research R7), the rule
  // `canOpenCustomer360` encodes, written as the pairs of those two
  // families in `kFamilyObjects` so it stays the same rule (a test keeps
  // them equal). It must precede the `analyticsPath` prefix clause below,
  // which would otherwise gate it on every tile family.
  if (location.startsWith('$analyticsCustomersPath/')) {
    return AnyPrivilegeGate([
      for (final family in [AnalyticsFamily.sales, AnalyticsFamily.receivables])
        for (final object in kFamilyObjects[family]!)
          (object, AccessRight.read),
    ]);
  }
  // 091-fiscal-supplier-analytics: the fiscal or purchases family (23, 48,
  // 20, 75), the same gate as the menu entry (research R2). It must precede
  // the `analyticsPath` prefix clause below, which would shut out a holder of
  // the purchases family alone.
  if (location.startsWith(analyticsFiscalPath)) {
    return const AnyPrivilegeGate(kFiscalSuppliersReadPairs);
  }
  // 089-payments-csv-downloads: CSV downloads (113) read (FR-008), the same
  // gate as the menu entry. It must precede the `analyticsPath` prefix
  // clause below, which would otherwise gate it on every tile family.
  if (location.startsWith(analyticsDownloadsPath)) {
    return PrivilegeGate(SystemObject.downloadCSVFiles, AccessRight.read);
  }
  // 090-commissions-analytics: the drill-down opens from every measure
  // family's figures (Explorar, a commissions screen), so it needs any
  // measure family's read right, or the own-commissions flag of an agent
  // without 112 (research R3). It must precede the `analyticsPath` prefix
  // clause below, which would shut out a holder of 112 alone and an agent.
  if (location == analyticsDetailPath) {
    return const AnyPrivilegeGate(
      kMeasureFamilyReadPairs,
      allowOwnCommissions: true,
    );
  }
  // 086-explorar-reportes: any measure family's read right (research R2),
  // the same gate as the menu entries: the tile families plus Commissions 112
  // and Purchases 20/75. These clauses must precede the `analyticsPath`
  // prefix clause below, which would otherwise match them.
  // 092-saved-views-schedules: Vistas guardadas and Envíos programados take
  // the same gate (research R11).
  if (location.startsWith(analyticsReportsPath) ||
      location.startsWith(analyticsExplorePath) ||
      location.startsWith(analyticsViewsPath) ||
      location.startsWith(analyticsSchedulesPath)) {
    return const AnyPrivilegeGate(kMeasureFamilyReadPairs);
  }
  // 085-analytics-foundation: any tile family's read right (research R3),
  // the same gate as the menu entry. Cost (37/38/39) alone opens no family.
  // The prefix covers Tablero and its drill-down; no other route starts with
  // it.
  if (location.startsWith(analyticsPath)) {
    return const AnyPrivilegeGate(kTileFamilyReadPairs);
  }
  // 081-expense-vouchers: SystemObject 82 (`expenseTicket`) read, matching
  // the server's GET /expense-vouchers. The prefix covers the list and every
  // `/sales/expense-vouchers/:voucherId`; it sits among the `/sales/*`
  // clauses' siblings and no earlier one is a prefix of it.
  if (location.startsWith(expenseVouchersPath)) {
    return PrivilegeGate(SystemObject.expenseTicket, AccessRight.read);
  }
  // 078-commissions: SystemObject 112 (`commissionsBySalesPerson`) read,
  // matching the server's GET /commissions/periods. The prefix covers the
  // list, the settings and every `/commissions/:year/:month`.
  if (location.startsWith(commissionsPath)) {
    return PrivilegeGate(
      SystemObject.commissionsBySalesPerson,
      AccessRight.read,
    );
  }
  // 090-commissions-analytics: Mis comisiones is for an agent the sign-in
  // flagged as reading only their own commissions (research R3, R10).
  if (location.startsWith(myCommissionsPath)) {
    return const CommissionAgentGate();
  }
  // 061-delivery-orders: SystemObject 71 (`deliveryOrders`) read, matching
  // the server's GET /delivery-orders. The prefix covers the list and every
  // `/sales/delivery-orders/:deliveryOrderId`; it doesn't overlap
  // `/sales/orders` above.
  if (location.startsWith(deliveryOrdersPath)) {
    return PrivilegeGate(SystemObject.deliveryOrders, AccessRight.read);
  }
  // 056-credit-notes: `creditPayments` (83), matching the server's credit-notes
  // read. Opening a row goes to `/sales/payments/:id`, which is gated above.
  if (location.startsWith('/sales/credit-notes')) {
    return PrivilegeGate(SystemObject.creditPayments, AccessRight.read);
  }
  // 038-advanced-product-search: gated on `products`, matching `/products`
  // itself — this is a catalog browser, not a register or order action, and
  // it must be unreachable for a user who cannot read the catalog (FR-002,
  // SC-007). Without this clause the route would be ungated.
  if (location.startsWith(advancedSearchPath)) {
    return PrivilegeGate(SystemObject.products, AccessRight.read);
  }
  return null;
}
