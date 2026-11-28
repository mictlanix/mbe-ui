# Research: Expense Vouchers (Tickets de gasto)

**Spec**: [spec.md](spec.md) | **Date**: 2026-11-28

Every route is already in the generated client (`ExpenseVouchersApi`, mbe-api spec 032). Server behaviour below was read from mbe-api's `app/services/expense_voucher_service.py` and `specs/032-expense-supplier-payments/contracts/payments.md`.

## R1. Placement, routes and navigation

- **Decision**: The code lives in `lib/features/sales/`: domain and data at the top level, screens in `presentation/expense_vouchers/`. The list is at `/sales/expense-vouchers`, on a new shell branch `NavBranch.expenseVouchers = 42` (appended after 080's 41). It is a `NavDestination` in the Operación group right after `cash-sessions`, gated `PrivilegeGate(SystemObject.expenseTicket, AccessRight.read)`. The detail is a top-level `GoRoute` at `/sales/expense-vouchers/:voucherId`, outside the shell, as 080's detail is. `_routeGate` gets its own `startsWith(expenseVouchersPath)` clause, because none of the existing `/sales/*` clauses covers this path.
- **Rationale**: The spec puts it in Operación (clarified), and routes mirror feature folders. A voucher is a cash-drawer movement: it reads the cash session (`cashSessionRepositoryProvider`, `currentSessionControllerProvider`), and both live in `sales`. Putting it in `purchases` would need cross-feature imports for the session in every file.
- **Alternatives**: `lib/features/purchases/` (the API docs' grouping). Rejected: its routes would sit under `/purchases` but appear in Operación, and every session read would cross features.

## R2. Record surface

- **Decision**: A full detail screen. List rows have no ✎ and no View toggle. Tapping a row opens the detail, which is editable or read-only by state, ownership and rights. Line rows on an editable draft carry ✎ 🗑 from `buildCatalogRowActions`.
- **Rationale**: A voucher owns a child collection (its lines) and needs its own URL (§VI). This is the document reading recorded for 056–080 (Complexity Tracking).

## R3. Names for ids

- **Decision**: The creator name comes from the server (`creator_name`). The facility name, used only in the administrator's Sucursal column and the header, comes from `facilityDisplayNameProvider` (`lib/features/catalog/data/facility_repository_impl.dart`), through a small feature-local `VoucherFacilityName` text widget. The session's drawer name comes from the session fetch (R6).
- **Rationale**: `sales` does not import `inventory` today, so `InventoryFacilityName` would add a coupling for a one-line widget. The catalog provider is already shared.

## R4. Status

- **Decision**: `ExpenseVoucherState { draft, confirmed, cancelled, voided }` is derived from `status` + `voided`: `completed` → confirmed; `cancelled` + `voided` → voided; `cancelled` + not voided → cancelled; `draft` → draft. The chip is the generic `StatusChip` (`lib/core/widgets/status_chip.dart`). It reuses `inventoryDocumentStatusLook` for the three document states, and gives voided the cancelled look with its own label. The labels are masculine, for "ticket": Borrador, Confirmado, Cancelado, Anulado.
- **Filter**: The state facet sends the server's `status`: `draft`, `completed` or `cancelled`. The third choice is labelled "Cancelado/Anulado", because the server cannot filter on `voided` (spec FR-004, clarified).
- **Alternatives**: `InventoryDocumentStatusChip`. Rejected: it is exhaustive over three values with fixed labels.

## R5. Creating

- **Decision**: "Nuevo ticket" first re-reads `currentSessionControllerProvider` (refresh, as `record_payment_dialog.dart` does). With a valid session it posts `{}` and navigates to the new voucher's detail. The list's banner and the button's disabled state come from watching the same provider.
- **Stale session**: `CurrentSession.isValid` is true only for `SessionState.open`. A stale session (still open, but started before today) blocks creating and confirming, with the same message and the same link to `/sales/cash-sessions/{id}` that POS and refunds show (057 R-stale, `PosSessionBlockedBanner`). The server would accept a stale session, but the app already sends cashiers to close yesterday's session first. Vouchers follow that, so the cut of the stale session isn't changed after the fact. **This replaces the spec's assumption that a stale session counts as open.** The spec's Assumptions are updated with this plan.
- **Alternatives**: Allowing stale sessions, as the server does. Rejected: it would be the only cash write in the app that accepts a stale session.

## R6. The voucher's session and the caller's session

- **Decision**: The detail controller loads three things:
  1. the voucher (`GET /expense-vouchers/{id}`);
  2. its session, with `cashSessionRepositoryProvider.get(cashSessionId)`, which gives the drawer name and `end` (closed when `end != null`);
  3. for an own draft only, the caller's current session (`currentSessionControllerProvider`).

  The session read is also allowed to fail without blocking the screen. On an error the header shows the session number alone, and void is still offered to users with the right; the server's `cash_session.closed` refusal then explains (FR-016).
- **Rationale**: Void and the "closed session" read-only state need the session's state (FR-013, FR-014; wireframe Open Question 8). The voucher carries only the id.
- **Right**: Reading a cash session needs the same Read on POS as the Cortes de caja screen. A user without it gets the fallback above.

## R7. Lines

- **Decision**: One `ExpenseLineDialog` serves add and edit.
  - **Gasto**: a `CatalogEntityPicker<Expense>` over `expenseRepositoryProvider.list(search:)`. It is built inline, because no expense picker exists yet.
  - **Importe**: validated before sending by `validateVoucherAmount(String)` in `domain/expense_voucher_amount.dart`. It must be a decimal above 0 with at most 2 decimals (US1 #6).
  - **Nota**: `maxLength` 500.

  Picking a category fills Nota when it is empty, or when it still equals the previous category's comment (wireframe Open Question 9). Amounts go to the server through the `anyOf` wire setters (`wire_value_setters.dart`).
- **Without Read on Expenses (81)**, or with an empty catalog: "Agregar gasto" is disabled with a reason (spec edge case).
- **Removing** a line asks first, then sends `DELETE /lines/{id}`.

## R8. Notes and clearing

- **Decision**: Notes are edited in a "Notas del ticket" dialog (wireframe Open Question 5). Clearing a note or a line note sends `''`, as 080 does: the generated update models drop `null`, and the server stores what it is sent. The mapper reads `''` back as no note.

## R9. Confirm

- **Decision**: Confirm is available on the creator's own draft with Update on 82 and a valid current session. It is disabled while the total is not above 0, with a tooltip.
  - The prompt shows the line count, the total and the session it lands in.
  - When the draft's session differs from the caller's current one, the prompt also says it moves from session A to session B (FR-010).
  - Before posting, the session is re-read, as refunds do. If it is no longer valid, nothing is sent and the session message shows.
  - After a successful confirm, the response replaces the detail, the list is invalidated, and a SnackBar says "Ticket confirmado".
- **No automatic print, and no print action in the SnackBar.** "Imprimir" is on the confirmed detail (wireframe Open Question 10). The POS sale ticket isn't printed automatically either: it prints from a button (`pos_sale_completed_dialog.dart`).

## R10. Cancel and void

- **Cancel**: offered on the creator's own draft with Update on 82, with or without a session (the server checks only draft + creator, clarified). It asks with no reason.
- **Void**: offered on a confirmed voucher whose session is open (`end == null`, stale included, since the server allows it) to users with Delete on 82. The reason must be 1–500 characters, trimmed, and goes as `ReversalRequest(reason)`. Facility scoping is the server's: a non-administrator only ever loads their own facility's vouchers.

## R11. Print

- **Decision**: Add `DocumentKind.expenseVoucher(SystemObject.expenseTicket)` with the fallback filename `ticket-gasto-<id padded to 8>.pdf`, and its arm in `document_source_impl.dart`, which calls `printExpenseVoucherApiV1ExpenseVouchersVoucherIdTicketGet`. The detail's "Imprimir" calls `documentActionsProvider.preview` (080 pattern). It is offered only for a confirmed voucher (FR-015), gated by `canOpenDocument`.

## R12. List

- **Decision**: `ExpenseVouchersFilter` (freezed) round-trips through `ListQuery` in the URL, as 080's filter does. It holds:
  - `mine` (facet `mine=true`, default absent = Todos);
  - `status`;
  - `creator` (employee id, from the picker);
  - `facility` (administrators only);
  - `from`/`to` (dates, through `parsePaymentsDateFacet` / `encodePaymentsDateFacet`);
  - the page.

  `mine` sends the signed-in user's `employeeId` (from `authProvider`) as `creator`. A picked creator overrides `mine`, and choosing either clears the other.
- **Facility**: the facet is shown and sent only when `accessControl.isAdministrator`. Non-administrators send nothing, and the server scopes them.
- **No search slot**: the list API has no text search (§VI: omit it).
- **Columns** (regular tier): Número, Fecha, Creó, Estado, Sucursal (administrators only), Partidas, Total. The compact tier drops Fecha, Sucursal and Partidas.

## R13. Errors and stale state

- **Decision**: Four new codes go into `localizeProblem`: `expense_voucher.not_cashier`, `.not_confirmed`, `.total_not_positive`, `.unknown_category` ([contracts/error-messages.md](contracts/error-messages.md)). Already mapped: `cash_session.not_open`, `cash_session.closed`, `document.not_editable`, `lock.busy`, and the facility 403. After any refused action the detail re-reads the voucher and its session (FR-016), and the refusal shows in a `FormErrorBanner`. A 404 or 403 on load shows the not-found state.

## R14. Tests

- **Unit**:
  - repository impl (mapping, `''` clearing, the `anyOf` amount, the status/voided derivation);
  - `validateVoucherAmount`;
  - filter round-trip;
  - list controller (mine → creator, admin facility);
  - detail controller (session fetch, fallback);
  - actions (each write publishes its response; refusal → reload);
  - availability table;
  - `DocumentKind.expenseVoucher`.
- **Widget**:
  - list states (populated, no session, stale, empty, filtered-empty, error, no Create right);
  - detail states (own draft, closed-session draft, no session, new, confirmed with void, closed session, voided, cancelled, someone else's, refusal);
  - each dialog;
  - large text.
- **Live** (`test/integration/expense_vouchers_live_test.dart`): the read-only list and get always run. The write flow (create → add line → edit line → confirm → print bytes → void) needs `MBE_WRITE=true` and an open session on the account. It skips when there is none (`pos_counter_sale_flow_test.dart` precedent), so a test never opens or leaves a session.
- **Device** (`integration_test/expense_vouchers_quickstart_test.dart`): the quickstart walkthrough, run with `caffeinate`.
