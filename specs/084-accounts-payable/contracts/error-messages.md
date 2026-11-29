# Contract: Error codes and screen strings (084)

## Server codes

No new codes are added to the shared catalog, and `code-scope.tsv` doesn't change.

| Source | Codes | Already rendered by |
|---|---|---|
| `POST /supplier-payments/{id}/applications` | `supplier_payment.amount_exceeds_balance`, `.amounts_exceed_credit`, `.cancelled`, `.legacy_not_applicable`, `.cutoff_not_set`, `.order_before_cutoff`, `.order_other_supplier`, `purchase_order.not_confirmed` | `localize_problem.dart` (082), with `localizeSupplierPaymentProblem`'s override for `purchase_order.not_confirmed` |
| `POST /accounts-payable/{id}/statement/email` | `email.no_recipients`, `.too_many_recipients`, `.contact_not_of_party`, `.contact_no_address`, `.not_configured`, `.send_failed` | `localize_problem.dart` (083 and earlier) |
| `GET /accounts-payable/{id}` | 404 `not_found` with resource `supplier` | the generic not-found text with the `supplier` resource label, which already exists |

The tsv's example-routes column names only AR and quotes for the email codes. It isn't updated, because the verdict (IN) is what the coverage test checks.

## New screen strings (`es` / `en`)

| Key | es | en |
|---|---|---|
| `payablesMenuTitle` | Cuentas por pagar | Accounts payable |
| `payablesEmpty` | No hay cuentas por pagar. | Nothing is owed to suppliers. |
| `payablesCutoffNotSet` | Los saldos con proveedores comienzan con la puesta en marcha. Aún no hay saldos. | Supplier balances start at go-live. There are none yet. |
| `payablesCutoffSince(date)` | Saldos desde el {date}. | Balances since {date}. |
| `payablesColSupplier` | Proveedor | Supplier |
| `payablesColOrder` | Orden | Order |
| `payablesColReceipts` | Recepciones | Receipts |
| `payablesNoReceipt` | Sin recepción | No receipt |
| `payablesFilterSupplier` | Proveedor | Supplier |
| `payableAccountOrdersTitle` | Órdenes abiertas | Open orders |
| `payableAccountPaymentsTitle` | Pagos con saldo a favor | Payments with credit |
| `payableAccountNothingOpen` | Este proveedor no tiene órdenes abiertas. | This supplier has no open orders. |
| `payableAccountNotFound` | No se encontró el proveedor. | Supplier not found. |
| `payablesSortOldest` | Orden más antigua | Oldest order |
| `payableApplyOrderBalance(amount)` | Saldo de la orden {amount} | Order balance {amount} |
| `payableApplyNoPayments` | No hay un pago con saldo a favor por aplicar. | No payment has credit left to apply. |
| `payableApplyAmountAboveBalance(balance)` | No puede exceder el saldo de la orden ({balance}). | Can't exceed the order's balance ({balance}). |
| `payablesFilteredEmpty` | Ningún proveedor coincide con los filtros. | No supplier matches the filters. |
| `payableAccountNoPayments` | Sin pagos con saldo a favor. | No payments with credit. |
| `payableAccountBackToList` | Volver a Cuentas por pagar | Back to Accounts payable |
| `payableStatementEmailNoContacts` | El proveedor no tiene contactos con correo. Escribe una dirección. | The supplier has no contacts with an email. Type an address. |
| `payableStatementEmailContactsUnavailable` | Los contactos del proveedor no están disponibles. Escribe una dirección. | The supplier's contacts aren't available. Type an address. |

These 083 strings are reused as they are, after checking that none names "cliente", "pedido", "agente" or "sucursal" (checked 2026-11-29 against `app_es.arb`):
- the bucket, owed, overdue, net, credit, limit, credit-days, utilization and oldest labels;
- "Sin límite", the available-credit tooltip, the over-limit label;
- `receivableApplyTitle`, `…PaymentOption`, `…Amount`, `…Max`, `…Submit`, `…AmountEmpty`, `…AmountNotPositive`, `…AmountDecimals`, `…AmountAboveUnapplied`, `…Done`;
- "Estado de cuenta", "Enviar por correo", `statementEmailTitle`, `statementEmailSent`.

The four AR strings that say "pedido" in a reused place (`receivablesSortOldest`, `receivableApplyOrderBalance`, `receivableApplyNoPayments`, `receivableApplyAmountAboveBalance`) get the `payable*` twins above. The two customer email strings, `receivableAccountNotFound`, `receivablesNoOpenOrders`, `receivablesFilterCustomer` and `receivablesColCustomer` are covered by the other `payable*` rows. The apply dialog picks between its three twins with an `AccountSide side` parameter (R1), and the AR copy is unchanged.
