# Quickstart: Expense Vouchers (081)

How to prove the feature works end to end. Behaviour is specified in [spec.md](spec.md) and [contracts/ui-contract.md](contracts/ui-contract.md). This is only the run guide.

## Prerequisites

- mbe-api with the expense-voucher routes (spec 032) on the dev tenant.
- `.env` with `MBE_POS_*` (the admin account) and `.env.settings`.
- In the tenant: at least two entries in Expenses (81), one with a comment. The admin account needs **an open cash session opened today**. Open it from Cortes de caja before the write steps, and close it afterwards if you want a clean cut. The live test never opens or closes a session: it skips its write flow without one.
- For the scoping step: a non-administrator account in one facility with Read on 82 (`qareadonly`, or seed one with `tool/seed_test_accounts.py`).

## Automated checks

```bash
# unit + widget (never with the .env defines)
flutter test test/unit/features/sales/expense_vouchers test/widget/features/sales/expense_vouchers \
  test/unit/core/navigation test/unit/app/router test/unit/core/documents \
  test/unit/core/errors/catalog_coverage_test.dart

# live repository test (writes only with MBE_WRITE=true and an open session)
flutter test test/integration/expense_vouchers_live_test.dart \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env --dart-define=MBE_WRITE=true

# device walkthrough on macOS (keep the machine awake: caffeinate -dims)
flutter test integration_test/expense_vouchers_quickstart_test.dart -d macos \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
```

## Walkthrough (also automated by the device test)

1. **Navigation.** As admin, Operación shows "Tickets de gasto" right after Cortes de caja. As `qanoaccess` it does not show, and `/sales/expense-vouchers` redirects home.
2. **No session.** With no open session, the list loads, "Nuevo ticket" is disabled, and the banner asks you to open a session. With yesterday's session still open, the banner names it and links to it.
3. **Create.** With today's session open, "Nuevo ticket" opens a new draft: Borrador, you as Creó, your session and drawer in the header. Confirmar is disabled, and its tooltip says why.
4. **Lines.** Add a line and pick the category that has a comment: Nota fills in. Try `0` and `1.234` as Importe: each is refused in the dialog. Save `350.00`. Add a second line, edit its amount, then remove it after the prompt. The total follows every change.
5. **Notes.** Edit the notes, then clear them. The header shows none.
6. **Confirm.** The prompt shows 1 gasto, the total and your session. Confirm: the voucher is Confirmado, read-only, and dated now. The Cortes de caja detail for your session shows expected cash lower by 350.00 (SC-002).
7. **Print.** "Imprimir" previews the ticket: facility header, number, cashier, date, line, total, and the "Entregó"/"Recibió" lines.
8. **Void.** "Anular ticket" asks for a reason, and the button stays disabled until one is typed. Void it: the voucher is Anulado with no actions, and the session's expected cash goes back up.
9. **Cancel a draft.** Create another voucher and cancel it after the prompt: Cancelado, no actions, no reason asked.
10. **List.** The list shows the three vouchers newest first, with the right chips (Anulado and Cancelado apart). Mostrar "Mis tickets" keeps them. Estado "Cancelado/Anulado" shows both. A date range of yesterday shows none. As admin, Sucursal is a column and a filter.
11. **Scoping.** As the non-administrator, the list has no Sucursal filter or column and shows only their facility's vouchers. Opening an admin voucher from another facility by URL shows the not-found state.
12. **Someone else's draft.** As a second user with rights in the same facility, open the admin's draft: it is read-only, with no edit, confirm or cancel.
13. **Closed session.** Close the admin's session from Cortes de caja. Its confirmed vouchers show "(cerrada)", offer only Imprimir, and Anular is gone.
14. **Draft from a closed session.** Before step 13, leave a draft. After closing and opening a new session, that draft shows the "pasará a tu sesión actual N" banner, and confirming moves it there.
15. **Large text.** At the largest text setting, the list and detail keep their action areas usable, and Total is never truncated.
