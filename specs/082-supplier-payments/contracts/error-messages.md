# Contract: Error messages

Each new entry goes in `lib/core/errors/localize_problem.dart`, in both the `localizedErrorCodes` set and the `localizeProblem` switch. Its `.arb` key is named `apiError<Domain><Code>` (§III). `test/unit/core/errors/catalog_coverage_test.dart` checks that each one is present.

## New server codes (all 409 unless noted)

| Code | Key | es | en |
|---|---|---|---|
| `supplier_payment.already_cancelled` | `apiErrorSupplierPaymentAlreadyCancelled` | Este pago ya estaba cancelado. | This payment was already cancelled. |
| `supplier_payment.amount_exceeds_balance` | `apiErrorSupplierPaymentAmountExceedsBalance` | El monto supera el saldo de la orden de compra. Puede que otro pago se haya aplicado mientras tanto. | The amount is more than the purchase order's balance. Another payment may have been applied meanwhile. |
| `supplier_payment.amounts_exceed_credit` | `apiErrorSupplierPaymentAmountsExceedCredit` | Lo que quieres aplicar supera el crédito disponible del pago. | What you're applying is more than the payment's available credit. |
| `supplier_payment.application_already_reversed` | `apiErrorSupplierPaymentApplicationAlreadyReversed` | Esta aplicación ya estaba revertida. | This application was already reversed. |
| `supplier_payment.cancelled` | `apiErrorSupplierPaymentCancelled` | El pago está cancelado; ya no se puede aplicar. | The payment is cancelled and can no longer be applied. |
| `supplier_payment.cutoff_not_set` | `apiErrorSupplierPaymentCutoffNotSet` | Aún no hay fecha de corte de saldos: ninguna orden acepta pagos. | There is no balance cutoff date yet, so no order accepts payments. |
| `supplier_payment.facility_not_nameable` (422) | `apiErrorSupplierPaymentFacilityNotNameable` | No puedes elegir la sucursal de este pago. | You can't choose this payment's facility. |
| `supplier_payment.legacy_not_applicable` | `apiErrorSupplierPaymentLegacyNotApplicable` | Un pago del sistema anterior no se puede aplicar a órdenes. | A payment from the previous system can't be applied to orders. |
| `supplier_payment.order_before_cutoff` | `apiErrorSupplierPaymentOrderBeforeCutoff` | La orden se confirmó antes del inicio de saldos; no acepta pagos. | The order was confirmed before the balance cutoff and accepts no payments. |
| `supplier_payment.order_other_supplier` | `apiErrorSupplierPaymentOrderOtherSupplier` | La orden de compra es de otro proveedor. | The purchase order belongs to another supplier. |

## Already mapped and reached here

- `facility.required` ("Elige una sucursal. Tu usuario no tiene una asignada.")
- `cash_session.not_open`
- `cash_session.closed`
- `lock.busy`
- the 404 resource name `supplier_payment` and the 403 rights message

### Contextual override

`purchase_order.not_confirmed` is already mapped by spec 080 to "Solo se puede imprimir o enviar una orden confirmada.", which is wrong in a payment context.

- **The override:** the supplier-payment dialogs localize through a small wrapper, `localizeSupplierPaymentProblem`. It maps that one code to `apiErrorSupplierPaymentOrderNotConfirmed` ("La orden de compra no está confirmada o está cancelada; no acepta pagos." / "The purchase order isn't confirmed, or is cancelled, so it accepts no payments.") and defers to `localizeProblem` for everything else.
- **080's text stays unchanged.**

## Screen-side messages (not server codes)

| Where | es |
|---|---|
| Record, supplier missing | Elige un proveedor. |
| Record, method missing | Elige un método de pago. |
| Record and rows, amount invalid | Escribe un monto mayor que cero, con dos decimales como máximo. |
| Record, future date | La fecha no puede ser futura. |
| Record, admin facility missing | Elige la sucursal del pago. |
| Row above balance | No puede ser más que el saldo, {balance}. |
| Footer above bound (record) | Lo aplicado supera el monto del pago. |
| Footer above bound (apply) | Lo aplicado supera el crédito disponible. |
| Footer, more than 50 | Puedes aplicar a 50 órdenes como máximo por pago. |
| Footer, normal | Aplicado {applied} · Queda como crédito {left} |
| No open orders | Este proveedor no tiene órdenes por pagar. El pago quedará como crédito a su favor. |
| Cutoff not set (record) | Aún no hay fecha de corte de saldos: ninguna orden acepta pagos. El pago quedará como crédito a favor del proveedor. |
| Cash, valid session | Sale de tu caja (sesión {id}) con la fecha y hora actuales. Para un gasto sin orden de compra, usa un ticket de gasto. |
| Cash, no session | Para pagar en efectivo necesitas una sesión de caja abierta hoy. [Ir a cajas] |
| Cash, stale session | Tu sesión de caja {id} es de un día anterior. Ciérrala para pagar en efectivo. [Ver sesión] |
| Unknown result | No sabemos si el pago se registró: se perdió la conexión. Búscalo en Pagos a proveedores antes de reintentar. |
| Detail, legacy | Pago registrado en el sistema anterior: sin folio y no se aplica a órdenes. |
| Detail, cancelled | Pago cancelado. Sus aplicaciones se revirtieron. |
| Detail, cash session closed | La caja de este pago ya se cerró; ya no se puede cancelar. |
| Cancel dialog, with applications | Se revertirán {count} aplicaciones ({sum}). El pago quedará cancelado y no se puede deshacer. |
| Cancel dialog, none | El pago quedará cancelado y no se puede deshacer. |
| Reverse dialog target | {amount} aplicados a la orden de compra #{orderId}. |
| Order section, not counting | Esta orden se confirmó antes del inicio de saldos; no lleva saldo en el sistema. |
| Order section, no cutoff | Aún no hay fecha de corte de saldos; esta orden no lleva saldo en el sistema. |
| Snackbars | Pago registrado. / Pago aplicado a {n} órdenes. / Aplicación revertida. / Pago cancelado. |
