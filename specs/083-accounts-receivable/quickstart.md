# Quickstart: Accounts Receivable (083)

This is the run guide for proving the feature works end to end. The behaviour is in [spec.md](spec.md) and [contracts/ui-contract.md](contracts/ui-contract.md).

## Prerequisites

- **Server:** mbe-api with spec 033 (`/accounts-receivable`, its statement and email) on the dev tenant. A mailer is needed for step 9, and step 9b needs the server without one.
- **Test mailbox:** `MBE_TEST_EMAIL` in `.env`, a mailbox you own. It's the only address any send in this guide may go to. Dev customers' contacts may be real people, so never send to them. Without it, the send steps are skipped.
- **Config:** `.env` with `MBE_POS_*` (the admin account), plus `.env.settings`.
- **Scoped account:** a non-admin with Read on AccountsReceivable (18) and Customer Payments (read, update), without SearchCreditsFromAllStores (101), with facility 51.
  - Add it to `tool/seed_test_accounts.py` as `('MBE_QA083', 'qa083receivables', {ACCOUNTS_RECEIVABLE: READ, CUSTOMER_PAYMENTS: READ | UPDATE}, True)`. It has no Customers or Employees read, so it also exercises R7, R8 and R15.
  - Run the script after any DB reset.
- **Step 0: receivables data.** As admin, call `GET /api/v1/accounts-receivable?limit=5` and read `total`.
  - **If it's 0:** there are no open credit orders. Create one through Pedidos (a credit customer, net-days terms, completed). Steps 2–8 need at least one customer with an open order past due and a customer payment with unapplied credit in MXN. `tool/seed_payment_fixtures.py` gives the payment.
  - **If it's above 0:** note one customer with a limit and one without (`credit_limit` null or 0).

## Automated checks

```bash
# unit + widget (never with the .env defines)
flutter test test/unit/features/accounts test/widget/features/accounts \
  test/unit/core/email test/widget/core/email \
  test/unit/core/documents test/unit/core/navigation test/unit/app/router \
  test/unit/core/errors/catalog_coverage_test.dart

# live repository test (writes, meaning one application and one email to MBE_TEST_EMAIL, only with MBE_WRITE=true)
flutter test test/integration/accounts_receivable_live_test.dart \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env --dart-define=MBE_WRITE=true

# device walkthrough on macOS (keep the machine awake: caffeinate -dims)
flutter test integration_test/accounts_receivable_quickstart_test.dart -d macos \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
```

A write run leaves an application behind. Reverse it from the payment in Pagos (spec 059) if it matters.

## Walkthrough

1. **Navigation.** As admin, the sales group shows Cuentas por cobrar after Devoluciones. As `qanoaccess`, the entry is absent and `/sales/receivables` redirects home.
2. **Summary (admin).**
   - The scope reads "Todas las sucursales".
   - For each row, the five buckets add up to Adeudo, and Adeudo − Saldo a favor (in the account) = Neto.
   - The totals equal the sum of the rows on a single page.
   - Uso shows "Sin límite" for the no-limit customer, and ⚠ above 100% where it applies. Its tooltip shows Disponible.
3. **Filters and sort.**
   - Sort by Mayor vencido, then by Pedido más antiguo: the rows reorder.
   - "Solo vencidos": only rows with Vencido > 0 remain.
   - Pick a customer, an agent and a facility: each one narrows the list, and the badge counts them, sort included.
   - Limpiar returns to the default and to page 1.
4. **Scoped user** (`qa083receivables`).
   - The scope reads "Sucursal CMZU". The drawer has only the sort and Solo vencidos: no customer, agent or facility facet.
   - Editing the URL to `?facility=<other>` shows the "otra sucursal" banner and reloads in the user's own scope.
5. **Account.** Open a row.
   - The header shows the 14 figures, and the orders are oldest due first.
   - Each order shows Total − Deducciones − Aplicado = Saldo. The Saldo values add up to the header's Adeudo.
   - **As admin:** the salesperson shows a name, and a folio links to Pedidos or the register.
   - **As `qa083receivables`:** the salesperson shows "—", the folios are plain text, and the scope banner says Uso, Disponible and the statement cover every facility.
6. **Apply.** On an order whose currency matches a payment with credit, ⊕ opens the dialog.
   - The amount defaults to min(saldo, por aplicar).
   - Raise it above either cap: you get the inline error. Confirm a valid amount: the order's Saldo, the header, the summary totals and the payment's Por aplicar all move by that amount.
   - Apply a whole balance: the order leaves the list.
   - Open the payment from its row: Pagos shows the new application.
7. **Refusal.** In a second window, apply the same payment's remaining credit elsewhere. Then confirm the first dialog: the Spanish "lo que queda del pago" message shows and the account reloads.
8. **Statement.** "Estado de cuenta" opens the PDF. Print and download work, and the file is named `estado-de-cuenta-{id}.pdf`. As admin, its owed, overdue, credit and net match the header.
9. **Email.**
   - **As admin:** "Enviar por correo" lists the customer's contacts with an address. Ticking and unticking them works, but leave them all unticked: dev contacts may be real customers. Type `MBE_TEST_EMAIL` and send: the SnackBar lists it and the time, and the mail arrives.
   - Typing an invalid address shows the inline error. An 11th recipient is refused.
   - **As `qa083receivables`:** the dialog says contacts aren't available and accepts typed addresses only, and the scope note shows.
   - **9b:** on a server without a mailer, sending shows "El correo no está configurado…" and the recipients stay.
10. **Nothing open.** Deep-link to `/sales/receivables/<customer with nothing open>`: the account says there are no open orders, and both statement actions still work.
11. **Errors and states.** With the server stopped, the summary and the account show the error state with Reintentar. An unknown customer id shows "Cliente no encontrado".
12. **Largest text.** At the largest text level, the summary, the account and both dialogs stay readable, and amounts are never cut (§V, §VI). At phone width, the summary becomes tiles, and the account header collapses behind "Más detalles".
