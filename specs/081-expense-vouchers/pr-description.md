## Summary

Cashiers can now record petty-cash expenses paid out of the drawer as expense vouchers ("Tickets de gasto"). They can confirm them into their cash session, void a mistaken one while the session is open, and print the ticket for signing. Spec: `specs/081-expense-vouchers/`.

The screen sits in **Operación**, right after Cortes de caja, because a voucher is a cash-drawer movement. The API docs file it under Purchases (05 §5).

- **Record an expense (P1).**
  - "Nuevo ticket" creates the draft at once and opens it; there is no create form.
  - The creator adds, edits and removes lines (category, amount, note) and edits the notes. Picking a category fills the note with its comment unless the user already typed one. Amounts must be above 0 with at most 2 decimals, and that is checked before sending.
  - "Confirmar" always asks first. When the draft was started in another session, it says which session it moves into. A confirmed voucher is read-only, and the Cortes de caja detail re-reads its expected cash.
- **Void (P1).** A user with the delete right voids a confirmed voucher while its session is open, with a reason of 1 to 500 characters. The user doesn't need a session of their own. Once the session closes, the voucher only prints.
- **Find (P2).**
  - The list shows vouchers newest first, and tells Anulado apart from Cancelado.
  - The drawer filters by Mostrar (Mis tickets or Todos), state, creator, date range, and facility for administrators. There is no text search, because the API has none.
- **Print (P2).** A confirmed voucher prints the server's ticket through the shared preview.
- **Cancel a draft (P3).** The creator cancels their own draft with no reason, with or without an open session.

**Cash session rules.**
- **Create and confirm** need the caller's session opened **today**. A session opened on an earlier day and never closed (stale) blocks both, with a link to close it. The server would accept a stale session, but this follows what POS and refunds already do (research R5).
- **Edit and cancel** need no session.
- **Void** goes by the voucher's own session, and a stale one still counts as open there.

**Gates mirror the server (ExpenseTicket, 82).**
- **Read:** see the list and vouchers, and print.
- **Create:** start a voucher.
- **Update:** edit, confirm and cancel. The server also requires being the voucher's creator.
- **Delete:** void.

Adding a line also needs Read on Expenses (81), and the creator picker needs Read on Employees (6). Non-administrators only ever see their own facility; the server scopes that. Anything a user can't use is absent. A few things are disabled instead, each with the reason shown:
- "Nuevo ticket" without a valid session;
- "Confirmar" while the total is 0;
- "Agregar gasto" when the catalog is empty or can't be read.

**Where this changes existing code.**
- **Navigation and router:** one destination in `operation` (branch 42), a top-level detail route and a route gate.
- **Printing:** a new `DocumentKind.expenseVoucher`, gated on read on 82, its arm in the document source, and an entry in the test that checks print endpoints return raw bytes.
- **Error messages:**
  - The four `expense_voucher.*` codes get messages in both languages.
  - Spec 058's `code-scope.tsv` marks them `IN`, and the coverage test's count goes from 234 to 238.
- **New files outside the plan's tree:** `voucher_current_employee.dart` (the signed-in user's employee id; the creator is an employee) and `voucher_refusal_banner.dart`.

**Known limits.**
- **Phone width:** the tables drop columns instead of reflowing into two-row cards, because `DataTableView` has no card mode yet. No overflow at the largest text size.
- **A refused print** shows its Spanish message inside the shared preview dialog rather than on the voucher screen. Purchase orders behave the same way.
- **No cash-session filter on the list**, though the API has one, because nothing links to it yet.

The legacy controller has 18 actions, against a roadmap weight of 9. All of them are covered except "set cashier", which was removed in 2025-08 and is dropped. See `specs/081-expense-vouchers/legacy-actions.md`.

## Roadmap

Closes mictlanix/mbe-roadmap#73

Follow-up for manual checks: mbe-ui#314.

## Test plan

- [x] `flutter analyze`: no issues.
- [x] `flutter test` (whole suite, no `.env` defines): 7825 passed, 87 skipped, 8 failed. All 8 are in `test/golden/`, `test/screenshots/` and `test/integration/auth_flow_test.dart`. These are the same known failures 080 recorded on a clean `main`:
  - goldens with environment pixel diffs (mbe-ui#209);
  - the POS screenshot diff;
  - the auth flow scenario that needs a live server.

  This branch changes no shared widget, design token or theme file. It adds l10n keys without changing existing ones.
- [x] `dart format` on the 53 changed or new Dart files: no changes. Nothing under `lib/generated/` changed.
- [x] New tests:
  - unit: amount check, repository, filter, list and detail controllers, actions, availability, current employee;
  - widget: list, detail in each state, every dialog, the session banner, the status chip, largest text and phone width;
  - new cases in the router, navigation, documents and error-catalog tests.
- [x] Live repository test `test/integration/expense_vouchers_live_test.dart` against dev: all 11 read-only checks pass. Those cover each list filter, newest-first order, get by id, and a confirmed voucher's ticket coming back as a PDF.
- [x] Device walkthrough `integration_test/expense_vouchers_quickstart_test.dart` on macOS against dev: quickstart steps 1, 2 and 10 pass. Those cover the nav entry, the stale-session banner with Nuevo ticket disabled, the filters, and a confirmed voucher opening read-only with Imprimir.

**Not yet run live** (tracked in mbe-ui#314):
- **The write paths:** create, lines, notes, confirm, void and cancel. The dev account's session (#10446) is stale, which blocks them by design, so both live tests skipped those steps. They need that session closed and a new one opened today. Unit and widget tests cover these paths with mocked repositories.
- **The rest of the manual checks:** the cut figures after confirm and void, a non-administrator's facility scoping, someone else's draft, a closed session, a draft moving into a new session, the ticket on a real printer, the largest text on a device, SC-001 timing, and English.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
