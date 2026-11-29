# Quickstart: Accounts Payable (084)

This is the run guide for proving the feature works end to end. The behaviour is in [spec.md](spec.md) and [contracts/ui-contract.md](contracts/ui-contract.md).

## Prerequisites

- **Server:** mbe-api with spec 033's `/accounts-payable` routes. They're on the test tenant (`API_BASE_URL` in `.env.settings`).
- **Config:** `.env` with `MBE_POS_*` (the admin account), plus `.env.settings`.
- **Test mailbox:** `MBE_TEST_EMAIL` in `.env`, a mailbox you own. It's the only address any send may go to. Supplier contacts may be real people, so never tick them in a send. Without it, the send steps are skipped.
- **Rights-limited account:** `qa084payables`, a non-admin with Read on AccountsPayable (19) only (no Suppliers, PurchasesOrders or SupplierPayment).
  - Add it to `tool/seed_test_accounts.py` as `('MBE_QA084', 'qa084payables', {ACCOUNTS_PAYABLE: READ}, False)`.
  - Run the script after any DB reset.
- **Step 0: the cutoff.** As admin, call `GET /api/v1/accounts-payable?limit=5` and read `cutoff` and `total`.
  - **`cutoff` null** (the test tenant on 2026-11-29): the populated steps (3–7) can't run live. No API sets the cutoff; it's a DB row (`supplier_balance_cutoff`), and setting it changes every user of the tenant. Run steps 1, 2, 8 and 9 live. Steps 3–7 are covered by the widget tests, and wait as manual checks until a tenant has a cutoff by agreement.
  - **`cutoff` set, `total` > 0:** note one supplier with a limit, one without, and one order without a confirmed receipt. Steps 3–7 need at least one open PO and a supplier payment with credit (spec 082 records one).

## Automated checks

```bash
# unit + widget (never with the .env defines)
flutter test test/unit/features/accounts test/widget/features/accounts \
  test/unit/core/documents test/unit/core/navigation test/unit/app/router \
  test/unit/core/errors/catalog_coverage_test.dart

# live repository test (read-only; with MBE_WRITE=true it also emails one statement to MBE_TEST_EMAIL)
flutter test test/integration/accounts_payable_live_test.dart \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env

# 083's live test, after the AccountsPage rename
flutter test test/integration/accounts_receivable_live_test.dart \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env

# device walkthrough on macOS (keep the machine awake: caffeinate -dims)
flutter test integration_test/accounts_payable_quickstart_test.dart -d macos \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
```

The receivables suites under `test/*/features/accounts` must still pass unchanged after the dialog and header parameters are added (R1).

## Walkthrough

1. **Navigation.** As admin, Compras shows Cuentas por pagar after Pagos a proveedores. As `qanoaccess`, the entry is absent and `/purchases/payables` redirects home.
2. **Before go-live (cutoff null).** The summary shows the band "Los saldos con proveedores comienzan con la puesta en marcha…", with no totals, no rows and no empty-list text. The drawer still opens (sort, Solo vencidos, Proveedor).
3. **Summary (cutoff set).** The band reads "Saldos desde el {fecha}.", and the totals follow it. For each row, the buckets add up to Adeudo, and Adeudo less the account's Saldo a favor equals Neto. Owed, credit and net match the supplier's balance in Pagos a proveedores (SC-001, SC-002). Sort by Vencido and by Orden más antigua. Solo vencidos leaves only rows with Vencido > 0.01. A supplier with no limit reads "Sin límite".
4. **Account.** Open a supplier.
   - **Header:** there's no scope note.
   - **Orders:** they come oldest due first. Each has total − deductions − applied = balance, and deductions are 0. The order without a receipt reads "Sin recepción", 0 days, Corriente. Receipts show as facility code and serial.
   - **Links:** the order number opens `/purchases/orders/:id`, and a payment number opens its Pagos a proveedores view.
5. **Apply.** On an order, choose ⊕.
   - **Dialog:** the title reads "Aplicar pago a {PO number}", and the amount defaults to min(balance, credit). Above either, or 0, is refused before sending.
   - **Confirm:** the order's balance, the supplier's figures, the totals, the payment's credit and the PO's Pagos section all move by the amount, with no reload.
   - **Undo:** reverse the application afterwards from Pagos a proveedores (082).
6. **Refusal.** In a second window, apply the same payment's remaining credit elsewhere, then confirm the stale dialog. A Spanish message appears and the account reloads.
7. **Rights (`qa084payables`).** The summary has no Proveedor facet. A hand-typed `?party=<id>` still filters, and its chip reads "Proveedor #id". In the account, order and payment numbers are plain text and there's no ⊕.
8. **Statement.** "Estado de cuenta" opens the PDF, named `estado-de-cuenta-{id}.pdf`, with print and download. It uses supplier wording ("Proveedor", "Recepciones").
9. **Email.**
   - **Admin:** the dialog lists the supplier's contacts with an address. Untick all of them, type `MBE_TEST_EMAIL` and send. The snackbar lists it and the time sent.
   - **`qa084payables`:** the dialog says the contacts aren't available, and typed addresses still work.
   - **Refused sends:** with no recipients, with 11 addresses, or with an invalid one, the dialog refuses before sending.
10. **Text size and compact tier.** At the largest text size and at phone width, the totals wrap, the table scrolls sideways inside itself, and the statement actions stay reachable when the header is folded.
11. **English.** In English, every string on both screens and both dialogs is translated, and no text is in Spanish.
