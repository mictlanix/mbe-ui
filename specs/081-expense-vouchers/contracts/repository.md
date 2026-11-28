# Contract: ExpenseVoucherRepository ↔ mbe-api

`lib/features/sales/domain/repositories/expense_voucher_repository.dart`, implemented in `lib/features/sales/data/expense_voucher_repository_impl.dart` (`expenseVoucherRepositoryProvider`). It uses the generated `ExpenseVouchersApi` only. Every method maps `DioException` to `AppError` (the problem code is kept for `localizeProblem`).

| Method | Endpoint | Request | Returns |
|---|---|---|---|
| `list({status, facility, creator, from, to, skip, limit})` | `GET /expense-vouchers` | query params as named. `status` ∈ `draft`/`completed`/`cancelled` | `ExpenseVoucherPage` |
| `get(int id)` | `GET /expense-vouchers/{id}` | — | `ExpenseVoucher` |
| `create()` | `POST /expense-vouchers` | `ExpenseVoucherCreate()` (no comment) | `ExpenseVoucher` |
| `updateNotes(int id, String? comment)` | `PUT /expense-vouchers/{id}` | `comment`. Null or blank is sent as `''` (R8) | `ExpenseVoucher` |
| `addLine(int id, {expenseId, amount, comment})` | `POST /{id}/lines` | `ExpenseVoucherLineCreate`. `amount` through the `anyOf` setter as a string | `ExpenseVoucher` |
| `updateLine(int id, int lineId, {expenseId, amount, comment})` | `PUT /{id}/lines/{lineId}` | `ExpenseVoucherLineUpdate`. A blank comment is sent as `''` | `ExpenseVoucher` |
| `removeLine(int id, int lineId)` | `DELETE /{id}/lines/{lineId}` | — | `ExpenseVoucher` |
| `confirm(int id)` | `POST /{id}/confirm` | — | `ExpenseVoucher` |
| `cancel(int id)` | `POST /{id}/cancel` | — | `ExpenseVoucher` |
| `voidVoucher(int id, String reason)` | `POST /{id}/void` | `ReversalRequest(reason: trimmed)` | `ExpenseVoucher` |

The ticket PDF is not on the repository. It goes through `lib/core/documents/` (`DocumentKind.expenseVoucher` → `printExpenseVoucherApiV1ExpenseVouchersVoucherIdTicketGet`, `Uint8List`), as every printed document does (§VII).

Every write returns the full voucher. The actions provider publishes it straight into the detail with no extra GET, and invalidates the list.

## Server refusals worth knowing

| Situation | HTTP | Code |
|---|---|---|
| Create or confirm without an open session | 409 | `cash_session.not_open` |
| Void after the voucher's session closed | 409 | `cash_session.closed` |
| Edit, confirm or cancel by someone other than the creator | 403 | `expense_voucher.not_cashier` |
| Edit, confirm or cancel a voucher that is not a draft | 409 | `document.not_editable` |
| Void or print a voucher that is not confirmed | 409 | `expense_voucher.not_confirmed` |
| Confirm with a total of 0 | 409 | `expense_voucher.total_not_positive` |
| A line with an unknown category | 422 | `expense_voucher.unknown_category` |
| An amount of 0 or less, or with more than 2 decimals | 422 | validation (generic message; the client blocks it first) |
| Another facility's voucher, non-administrator | 403 | facility (already mapped) |
| A row lock held by a concurrent close/confirm | 409 | `lock.busy` |
