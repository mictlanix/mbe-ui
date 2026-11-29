# Contract: SupplierPaymentRepository

- **Interface:** `lib/features/purchases/domain/repositories/supplier_payment_repository.dart`.
- **Implementation:** `SupplierPaymentRepositoryImpl` in `lib/features/purchases/data/supplier_payment_repository_impl.dart`, over the generated `SupplierPaymentsApi(dio, appSerializers)` and `PurchaseOrdersApi(dio, appSerializers)`.
- **Provider:** `supplierPaymentRepositoryProvider`.
- **Errors:** every method throws `AppError` (`mapDioException`) on failure.

| Method | Endpoint | Right (server) | Returns |
|---|---|---|---|
| `list(SupplierPaymentsFilter, {skip, limit})` | `GET /supplier-payments` (`supplier`, `facility`, `method`, `status`, `from`, `to`, `skip`, `limit`) | Read 21 | `SupplierPaymentPage` (items, total) |
| `get(id)` | `GET /supplier-payments/{id}` | Read 21 | `SupplierPayment` |
| `create({supplierId, amount, method, date?, reference?, comment?, facilityId?, applications})` | `POST /supplier-payments` | Create 21 | `SupplierPayment` |
| `apply(id, applications)` | `POST /supplier-payments/{id}/applications` (1–50, distinct orders) | Update 21 | `SupplierPayment` |
| `reverse(id, applicationId, {reason})` | `POST /supplier-payments/{id}/applications/{applicationId}/reverse` | Delete 21 | `SupplierPayment` |
| `cancel(id, {reason})` | `POST /supplier-payments/{id}/cancel` | Delete 21 | `SupplierPayment` |
| `supplierBalance(supplierId)` | `GET /supplier-payments/suppliers/{supplierId}/balance` | Read 21 | `SupplierBalance` |
| `orderPayments(orderId)` | `GET /purchase-orders/{orderId}/payments` | Read 21 | `PurchaseOrderPayments` |

`applications` is a `List<({int orderId, Decimal amount})>`.

**Wire notes:**
- **Amounts:** sent through the `Amount1` setter that `expense_voucher_repository_impl.dart` uses (`_setAmount1`). It's copied as a private helper, as 081 did.
- **Method:** sent as `api.PaymentMethod.valueOf('number$code')`, like `customer_payment_repository_impl.dart`'s `_methodToApi`.
- **Date:** omitted for cash, because the server refuses a `date` on a cash payment with 422. It's omitted for "now" too, which leaves the server default.
- **Facility:** sent only for an administrator with no facility on a non-cash payment. Anything else gets 422 `supplier_payment.facility_not_nameable`.
- **Reason:** `api.ReasonRequest { reason }`.
- **Blank strings:** `reference` and `comment` are sent as `null` when blank.

**Providers built on the repository** (in `presentation/supplier_payments/`):

| Provider | Kind | Invalidated by |
|---|---|---|
| `supplierPaymentsListControllerProvider` | `@riverpod` controller (filter from the URL) | every write |
| `supplierPaymentDetailControllerProvider(id)` | `@riverpod` family | takes the write's response |
| `supplierBalanceProvider(supplierId)` | `FutureProvider.autoDispose.family` | every write for that supplier |
| `purchaseOrderPaymentsProvider(orderId)` | `FutureProvider.autoDispose.family` | every write touching that order |
| `supplierPaymentActionsProvider` | `keepAlive` notifier: `create`, `apply`, `reverse`, `cancel` | — |
| `paymentCashSessionProvider(sessionId)` | `FutureProvider.autoDispose.family` over the sales `cashSessionRepositoryProvider.get` | — |
