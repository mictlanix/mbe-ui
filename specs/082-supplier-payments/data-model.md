# Data Model: Supplier Payments (082)

Client-side domain entities in `lib/features/purchases/domain/entities/supplier_payment.dart` (freezed). Every amount is a `Decimal`, parsed from the API's string money. They map the generated models named under each entity.

## Entities

### SupplierPaymentSummary (`api.SupplierPaymentSummary`)

| Field | Type | From | Notes |
|---|---|---|---|
| id | int | `supplier_payment_id` | The identifier shown everywhere (research R2) |
| facilityId | int? | `facility` | null on legacy |
| serial | int? | `serial` | null on legacy |
| status | SupplierPaymentStatus | `status` | `completed` → active, `cancelled` → cancelled |
| supplierId | int | `supplier` | |
| supplierName | String? | `supplier_name` | Falls back to `#supplierId` |
| amount | Decimal | `amount` | |
| method | int | `method` | Labelled by `paymentMethodLabel`; an unknown code shows raw |
| date | DateTime | `date` | |
| reference | String? | `reference` | |
| comment | String? | `comment` | |
| cashSessionId | int? | `cash_session` | Set ⇔ cash payment |
| applied | Decimal | `applied` | Sum of live applications |
| credit | Decimal | `credit` | 0 when cancelled or legacy |

Derived values:

- `isLegacy` is `facilityId == null && serial == null`.
- `isCash` is `cashSessionId != null`.

### SupplierPayment (`api.SupplierPaymentResponse`)

The summary plus `applications: List<SupplierPaymentApplication>`, in server order.

### SupplierPaymentApplication (`api.Application`)

| Field | Type | From |
|---|---|---|
| id | int | `purchase_order_payment_id` |
| orderId | int | `purchase_order` |
| amount | Decimal | `amount` |
| date | DateTime | `date` |
| reversed | bool | `cancelled` |

`applier` is not mapped (research R3).

### PurchaseOrderPayments (`api.PurchaseOrderBalance`)

| Field | Type | From | Notes |
|---|---|---|---|
| orderId | int | `purchase_order_id` | |
| supplierId | int? | `supplier` | |
| counts | bool | `counts` | false: before the cutoff, or no cutoff |
| total | Decimal | `total` | With tax |
| applied | Decimal | `applied` | |
| balance | Decimal? | `balance` | null ⇔ `counts == false` |
| applications | List\<OrderPaymentApplication\> | `applications` | |

`OrderPaymentApplication` (`api.PurchaseOrderApplication`) is the application fields above, plus `paymentId` (`supplier_payment`) and `paymentSerial` (`serial`).

### SupplierBalance (`api.SupplierBalance`)

| Field | Type | From | Notes |
|---|---|---|---|
| supplierId | int | `supplier` | |
| supplierName | String | `supplier_name` | |
| cutoff | DateTime? | `cutoff` | null: no order accepts payments (FR-011) |
| owed | Decimal | `owed` | |
| credit | Decimal | `credit` | |
| net | Decimal | `net` | |
| orders | List\<SupplierBalanceOrder\> | `orders` | More than 0.01 left, oldest first |
| payments | List\<BalancePayment\> | `payments` | Credit > 0, oldest first |

- `SupplierBalanceOrder` has `orderId`, `confirmed`, `total`, `applied` and `balance`.
- `BalancePayment` has `paymentId`, `facilityId`, `serial`, `date`, `amount` and `credit`.

### SupplierPaymentsFilter (URL ↔ request)

| Query key | Field | Request param |
|---|---|---|
| `supplier` | supplierId? | `supplier` |
| `facility` | facilityId? | `facility` |
| `method` | method? | `method` |
| `status` | SupplierPaymentStatus? | `status` |
| `from`, `to` | DateTime? | `from`, `to` (as `Date`) |
| `page` | page | `skip = page × 20`, `limit = 20` |

The badge counts every facet that's set.

### PaymentDraft (record form state, not sent until submit)

- **Fields:** supplierId, method, amount text, date (null for cash), reference, comment, facilityId (admin with no facility only), and `amounts: Map<orderId, String>`.
- **To the request:** `SupplierPaymentCreate` with `applications`, which are the non-blank `amounts` parsed to `Decimal`, in the table's order.

## Validation rules

| Rule | Where | Message key |
|---|---|---|
| Supplier required | record | `supplierPaymentSupplierRequired` |
| Method required | record | `supplierPaymentMethodRequired` |
| Amount > 0, ≤ 2 decimals | record, rows | `supplierPaymentAmountInvalid` |
| Date not in the future | record, non-cash | `supplierPaymentDateFuture` |
| Reference ≤ 50, notes ≤ 500 | record | the `maxLength` counter |
| Facility required (admin with no facility, non-cash) | record | `supplierPaymentFacilityRequired` |
| Row amount ≤ that order's balance | record, apply | `supplierPaymentRowAboveBalance(balance)` |
| Σ rows ≤ amount (record) or credit (apply) | footer | `supplierPaymentTotalAboveBound` |
| ≤ 50 rows | footer | `supplierPaymentTooManyRows` |
| Apply needs ≥ 1 row | apply | the button is disabled |
| Reason 1–500 after trim | reverse, cancel | the button is disabled; the counter |
| Amount ≤ min(credit, balance) | apply credit to order | `supplierPaymentRowAboveBalance` / "Máximo" |

## State transitions

```text
                 record (Create 21)
      ──────────────────────────────▶  ACTIVE ──cancel (Delete 21, reason)──▶ CANCELLED
                                         │                                    (every live
                                         │ apply (Update 21)                   application
                                         ▼                                     reversed)
                                  application LIVE ──reverse (Delete 21, reason)──▶ REVERSED
```

- A legacy payment is ACTIVE with no applications and can't be applied.
- A cash payment can't be cancelled once its session has `end` set.
- Nothing returns from CANCELLED or REVERSED.

## Action availability

`SupplierPaymentAvailability`, a pure class in `presentation/supplier_payments/supplier_payment_availability.dart`. A missing right means the control is absent (§IV). A missing state means it's absent too, except where noted.

| Control | Right | State |
|---|---|---|
| Nav entry, list, detail | Read 21 | — |
| Registrar pago (list toolbar) | Create 21 | — |
| Orders block in the record form | Create 21 | supplier chosen, `cutoff != null`, orders not empty |
| Cash method → Registrar | Create 21 | valid current session; otherwise shown **disabled** with the banner (state, not right) |
| Sucursal field | Create 21 | administrator and `settings.facilityId == null` and method ≠ cash |
| Aplicar (detail) | Update 21 | active, not legacy, credit > 0.01 |
| ↶ Revertir (application row) | Delete 21 | application not reversed, payment active |
| Cancelar pago | Delete 21 | active; for cash, session not closed (or unknown, research R11) |
| Caja link | Read POS (44) | cash payment |
| Order link | Read 20 | — (plain text without it) |
| Pagos section on the order | Read 21 | order `completed` |
| Registrar pago (order section) | Create 21 | counts, balance > 0.01 |
| Aplicar saldo a favor (order section) | Update 21 | counts, balance > 0.01, supplier has a payment with credit |
| Ver pagos (supplier record) | Read 21 | view mode, existing supplier |
