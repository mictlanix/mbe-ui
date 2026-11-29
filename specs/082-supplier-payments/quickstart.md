# Quickstart: Supplier Payments (082)

This is the run guide for proving the feature works end to end. The behaviour is in [spec.md](spec.md) and [contracts/ui-contract.md](contracts/ui-contract.md).

## Prerequisites

- **Server:** mbe-api with spec 032 (the `/supplier-payments` routes and `GET /purchase-orders/{id}/payments`) on the dev tenant.
- **Config:** `.env` with `MBE_POS_*` (the admin account), plus `.env.settings`.
- **Step 0: the balance cutoff.** Read any supplier's balance (`GET /supplier-payments/suppliers/{id}/balance`) and look at `cutoff`.
  - **If it is `null`:** steps 4–7 and 9 can't be exercised, because every payment is credit only. Either ask for `supplier_balance_cutoff` to be set on the dev tenant (no route changes it; it's a DB row), or run only the cutoff-null path (step 3b).
  - **If it is set:** you need a supplier with at least two confirmed orders confirmed after the cutoff. Spec 080's live runs leave confirmed orders 11074–11088.
- **Cash steps:** an open cash session for the admin today.

## Automated checks

```bash
# unit + widget (never with the .env defines)
flutter test test/unit/features/purchases test/widget/features/purchases \
  test/unit/core/navigation test/unit/app/router \
  test/unit/core/errors/catalog_coverage_test.dart \
  test/widget/features/sales/reversal_reason_dialog_test.dart test/widget/features/sales/expense_vouchers \
  test/widget/features/catalog/supplier_form_test.dart test/widget/features/catalog/supplier_detail_screen_test.dart

# live repository test (writes only with MBE_WRITE=true; apply steps skip without a cutoff)
flutter test test/integration/supplier_payments_live_test.dart \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env --dart-define=MBE_WRITE=true

# device walkthrough on macOS (keep the machine awake: caffeinate -dims)
flutter test integration_test/supplier_payments_quickstart_test.dart -d macos \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
```

Each write run leaves cancelled payments behind, because payments can't be deleted.

## Walkthrough

1. **Navigation.** As admin, Compras ends with Pagos a proveedores. As `qanoaccess`, the entry is absent, and `/purchases/supplier-payments` redirects home.
2. **List.** Payments show newest first. Filter by supplier, method, status (Cancelado), date range and facility: each narrows the list, and the badge counts the facets. A legacy payment shows no folio on its detail and offers no Aplicar.
3. **Record as credit.** Registrar pago → supplier, Transferencia, 1.00, a reference. Save: the detail opens with Crédito 1.00.
   - **3b (cutoff null):** after picking the supplier, the form shows the cutoff banner and no orders block.
4. **Record with applications.** Pick a supplier with two open orders. Enter an amount larger than the first order's balance, then "Aplicar en orden": the first order fills in full and the second takes the rest.
   - Type an amount above a row's balance: you get the row error. Raise the total above the amount: you get the footer error.
   - Fix both and save: the detail shows two applications, and Crédito = amount − applied.
5. **Order view.** Open one of those orders: the Pagos section shows Total / Pagado / Saldo and the payment as a link that opens the payment.
6. **Apply later.** From step 3's payment (credit 1.00) choose Aplicar, put 1.00 on an order, and save: Crédito becomes 0.00 and the order's Saldo drops by 1.00.
7. **From the order.** On an order with a balance:
   - Registrar pago opens with the supplier fixed and the balance prefilled.
   - Aplicar saldo a favor lists the supplier's payments with credit; apply one.
   - The section refreshes in place.
8. **Reverse and cancel.** Reverse one application with a reason: it shows Revertida, and the credit and the order's balance go back up. Cancel a payment: the confirmation names the count, and afterwards it's Cancelado with every application reversed. Reversing or cancelling again from a stale second window shows the "ya estaba" message and reloads.
9. **Cash.** With an open session, Registrar pago → Efectivo:
   - the date row disappears, and the banner names the session and carries the ticket-de-gasto hint;
   - save; the cash session's expected cash dropped by the amount, and "Ver corte" shows "Pagos a proveedores";
   - close the session: the payment's detail offers no Cancelar pago and shows the closed note.

   With no open session, choosing Efectivo shows the banner and Registrar is disabled.
10. **Supplier record.** Open a supplier in view mode → "Ver pagos": the list opens filtered to it.
11. **Rights.** With a user holding Read on 21 only: the list and detail open, with no Registrar pago, Aplicar, Cancelar pago or ↶, and the order section has no actions. Without Read on 21, there's no order section and no "Ver pagos".
12. **Errors.** Force a refusal (apply more than an order's balance from two windows): the Spanish message from the error contract shows, and nothing is recorded.
13. **Largest text.** At the largest text level, the list, record dialog and detail stay readable, and amounts are never cut (§V, §VI).
