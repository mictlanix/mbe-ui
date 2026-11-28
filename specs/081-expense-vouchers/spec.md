# Feature Specification: Expense Vouchers (Tickets de gasto)

**Feature Branch**: `081-expense-vouchers`

**Created**: 2026-11-28

**Status**: Draft

**Input**: Covers mictlanix/mbe-roadmap#73 ([UI] Expense vouchers). Scope 05 §5 (mbe-api `docs/specs/05-purchases.md`: §5 Expense Vouchers, SystemObject ExpenseTicket 82). Weight: 9 legacy actions. The server side is mictlanix/mbe-roadmap#72 (mbe-api spec 032), closed; the generated client already has every expense-voucher route.

## Context

An expense voucher ("ticket de gasto") records cash paid out of a drawer for a small expense: fuel, sand for a delivery, office supplies, or a supplier paid in cash. Each voucher belongs to a cash session, and its confirmed total lowers the cash the session expects at the cut. The server already subtracts confirmed, non-voided vouchers from the cut, so this spec adds only the screens to create, confirm, void, find and print vouchers.

Server rules that shape the screens:

- A voucher is created and confirmed only inside the caller's open cash session. Confirm moves the voucher into the session open at that moment, so a draft left behind in a closed session ends up in the new one.
- Only the voucher's creator (its cashier) edits, confirms or cancels it, and only while it is a draft. Editing and cancelling need no open session. Only creating and confirming do.
- Any user with the Delete right on 82 in the voucher's facility may void a confirmed voucher, with a reason, while the voucher's own session is still open. Once that session closes, the voucher never changes.
- A non-administrator sees and acts on their own facility's vouchers only. An administrator sees every facility.
- The voucher number is its id: global, with no serial.

## Clarifications

### Session 2026-11-28

- Q: Where does the screen live in the navigation? → A: In the Operación group, right after Cortes de caja. A voucher is a cash-drawer movement, and the cashier already works there. (The API docs file it under Purchases.)
- Q: Are vouchers reachable from anywhere besides their own screen, such as a POS action or the cash session detail? → A: No. Only the dedicated list and editor are in scope.
- Q: How does "Nuevo ticket" start a voucher? → A: It creates the draft at once and opens its detail screen. There is no create form. A stray click can leave an empty draft, which costs nothing (drafts are not in the cut) and can be cancelled.
- Q: How does the list filter by creator, given that a picker needs read access to its catalog? → A: Both ways. Everyone gets a "Mostrar: Mis tickets / Todos" toggle, which defaults to Todos. Users with Read on Employees (6) also get an employee picker to choose a specific creator. (The question was asked about Users. The server records the creator as an employee, so the picker is over Employees.)

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Record a cash expense during a session (Priority: P1)

A cashier with an open cash session pays for an expense out of the drawer. They open Tickets de gasto, start a new voucher, add one or more lines (expense category, amount, note), and confirm it. The voucher is now part of their session and lowers the cash expected at the cut.

**Why this priority**: About four vouchers a day per session move cash out of the drawers. Without them, the cut is wrong and the cashier looks short.

**Independent Test**: With an open session, create a voucher with two lines, confirm it, and check that it shows as confirmed with the right total, and that the session's expected cash at the cut drops by that total.

**Acceptance Scenarios**:

1. **Given** a user with Create on 82 and an open session, **When** they choose "Nuevo ticket", **Then** a draft is created at once in their session and facility, with them as creator, its detail opens, and they can add, change and remove lines and edit the notes.
2. **Given** a line is being added, **When** the user picks an expense category, **Then** the line's note is prefilled with that category's comment, and the user can change it.
3. **Given** a draft with lines totalling more than 0, **When** its creator confirms it, **Then** it becomes confirmed and read-only, and its date becomes the confirmation time.
4. **Given** a user with no open session, **When** they open Tickets de gasto, **Then** the list still works, but "Nuevo ticket" is disabled, and a note explains that they need to open a cash session first.
5. **Given** a draft with no lines, or lines totalling 0, **When** its creator tries to confirm, **Then** confirm is refused with a Spanish message saying the total must be above zero.
6. **Given** a line amount of 0 or less, or with more than 2 decimals, **When** the user tries to save the line, **Then** the screen rejects it before sending and says why.
7. **Given** a user whose open session was opened on an earlier day (a stale session), **When** they open Tickets de gasto or their own draft, **Then** "Nuevo ticket" and Confirmar are disabled or hidden, and a note names that session and links to it so they can close it first. Editing and cancelling a draft still work.

---

### User Story 2 - Void a confirmed voucher while its session is open (Priority: P1)

A voucher was confirmed by mistake, or with a wrong amount. While its session is still open, a user with the right voids it and gives a reason. The expense leaves the cut. The cashier then records a correct voucher if needed.

**Why this priority**: Without voiding, a wrong voucher stays in the cut, and the only fix is an adjustment outside the system.

**Independent Test**: Confirm a voucher, void it with a reason, and check that it shows as voided and that the session's expected cash goes back up. Close the session and check that a remaining confirmed voucher of that session offers no void.

**Acceptance Scenarios**:

1. **Given** a confirmed voucher whose session is open and a user with Delete on 82 in its facility, **When** they void it with a reason of 1 to 500 characters, **Then** it shows as voided, and the session's cut no longer subtracts it.
2. **Given** the void dialog, **When** the reason is empty or longer than 500 characters, **Then** voiding is not allowed.
3. **Given** a confirmed voucher whose session is closed, **When** any user opens it, **Then** it is read-only and void is not offered.
4. **Given** a user without Delete on 82, **When** they open a confirmed voucher, **Then** void is not offered.
5. **Given** the session closed between opening the voucher and voiding it, **When** the void is sent, **Then** the server's refusal is shown as a Spanish message and the voucher is reloaded.

---

### User Story 3 - Find vouchers (Priority: P2)

A cashier, supervisor or administrator looks up vouchers: today's for one cashier, the drafts nobody confirmed, or the voided ones in a date range. Selecting one opens it.

**Why this priority**: Recording comes first, but supervisors need to review what left the drawers and find stray drafts.

**Independent Test**: With vouchers in several states, dates and creators, filter by each of them, and check that the list shows only matching vouchers, newest first, and that a non-administrator never sees another facility's vouchers.

**Acceptance Scenarios**:

1. **Given** the list, **When** it opens, **Then** it shows vouchers newest first, with number, date, creator, state (draft, confirmed, cancelled, voided), number of lines and total.
2. **Given** the list, **When** the user filters by state (draft, confirmed, or cancelled-or-voided), by date range or by creator ("Mis tickets", or a chosen employee when they can read employees), **Then** only matching vouchers are shown, and paging keeps working.
3. **Given** an administrator, **When** they open the list, **Then** they can also filter by facility. A non-administrator sees no facility filter, and the list shows only their own facility's vouchers.
4. **Given** a voucher in the list, **When** it is selected, **Then** it opens in the editor: editable if it is the user's own draft, read-only otherwise.

---

### User Story 4 - Print a voucher (Priority: P2)

After confirming, the cashier prints the voucher ticket so the person who received the cash can sign it.

**Why this priority**: The signed ticket is the paper proof of the payout, but the voucher already counts in the cut without it.

**Independent Test**: Print a confirmed voucher and check that the ticket shows the facility header, voucher number, cashier, date, lines, total and the "Entregó" and "Recibió" signature lines.

**Acceptance Scenarios**:

1. **Given** a confirmed, non-voided voucher and a user with Read on 82, **When** they print it, **Then** the server's ticket opens in the app's usual document viewer, where it can be printed or saved.
2. **Given** a draft, cancelled or voided voucher, **When** it is open, **Then** print is not offered.

---

### User Story 5 - Cancel a draft (Priority: P3)

A cashier started a voucher they no longer need. They cancel it. No reason is asked.

**Why this priority**: A stray draft does not affect the cut. Cancelling only keeps the list clean.

**Independent Test**: Create a draft, cancel it, and check that it shows as cancelled, read-only, and is not counted in the cut.

**Acceptance Scenarios**:

1. **Given** the creator's own draft, **When** they cancel it and confirm the prompt, **Then** it becomes cancelled and read-only.
2. **Given** someone else's draft, **When** a user opens it, **Then** it is read-only, and edit, confirm and cancel are not offered.

---

### Edge Cases

- **Draft left in a closed session**: its creator can still open it, edit it and cancel it, and confirm it once they have an open session. Before confirming, the screen says that the voucher will move into the creator's current open session.
- **Creator without an open session opens their own draft**: they can edit and cancel it, but confirm is not offered, and a note says they need an open session to confirm.
- **Expense category list is empty, or the user cannot read categories**: no lines can be added, and the screen says why.
- **Voucher from another facility opened by a non-administrator** (for example, from an old link): the server's 403 is shown as a Spanish "not found or not allowed" state, not a crash.
- **Two tabs or users act on the same voucher**: any refusal from the server (already confirmed, already voided, not a draft) is shown as a Spanish message, and the voucher is reloaded.
- **Notes and line notes over 500 characters**: the fields stop at 500.

## Requirements *(mandatory)*

### Functional Requirements

**Navigation and access**

- **FR-001**: The app MUST add a "Tickets de gasto" destination to the Operación group, right after Cortes de caja, shown only to users with Read on ExpenseTicket (82).
- **FR-002**: Every action MUST be offered only to users who hold its right: Create on 82 to create; Update on 82 to edit, confirm and cancel; Delete on 82 to void; Read on 82 to list, view and print.

**List**

- **FR-003**: The list MUST show vouchers newest first, with voucher number, date, creator name, state, number of lines and total, and MUST page through large result sets.
- **FR-004**: The list MUST offer filters by state (draft, confirmed, and one combined cancelled-or-voided choice, because the server's state filter cannot tell them apart), date range and creator. The creator filter MUST be a "Mis tickets / Todos" toggle for every user, defaulting to Todos, plus an employee picker shown only to users with Read on Employees (6). Administrators MUST also get a facility filter. Non-administrators MUST NOT get one, and MUST see only their own facility's vouchers.
- **FR-005**: The list MUST distinguish a voided voucher (confirmed, then voided) from a cancelled draft.

**Create and edit**

- **FR-006**: Creating a voucher MUST be enabled only when the user has an open cash session opened today. A session opened on an earlier day and never closed (a stale session) does not count, even though the server would accept it: the screen sends the cashier to close it first, as POS and refunds do. Otherwise "Nuevo ticket" MUST be disabled, and the screen MUST say that a cash session must be opened, or the stale one closed, first. Creating MUST make the draft immediately and open its detail, with no create form in between.
- **FR-007**: A draft MUST be editable only by its creator, whether or not they have an open session. Editing covers the notes (up to 500 characters) and the lines.
- **FR-008**: Each line MUST have an expense category from the Expenses catalog (81), an amount above 0 with at most 2 decimals, and a note of up to 500 characters. Picking a category MUST prefill the note with the category's comment.
- **FR-009**: The editor MUST show the running total of the lines.

**Confirm, cancel, void**

- **FR-010**: Confirm MUST be offered on the creator's own draft when they have an open session opened today (a stale session does not count, as in FR-006), and MUST be blocked while the total is not above 0. If the draft belongs to a session other than the creator's current one, the confirm prompt MUST say that it will move into the current session.
- **FR-011**: After confirming, the voucher MUST be shown read-only, with its confirmation date and session.
- **FR-012**: Cancel MUST be offered on the creator's own draft, after a confirmation prompt, without asking a reason.
- **FR-013**: Void MUST be offered on a confirmed, non-voided voucher whose session is still open, to users with Delete on 82. It MUST require a reason of 1 to 500 characters. The user does not need an open session of their own.
- **FR-014**: A voucher whose session is closed MUST be shown read-only with no actions except print.

**Print**

- **FR-015**: Print MUST be offered on confirmed, non-voided vouchers only, and MUST open the server's ticket in the app's existing document viewer.

**Errors**

- **FR-016**: Every server refusal MUST be shown as a Spanish message built from its error code (no open session, total not positive, unknown category, not the creator, not confirmed, session closed, not allowed), following the app's localized API error handling. After a refusal on an action, the voucher MUST be reloaded so the screen shows its current state.

### Key Entities

- **Expense voucher**: number (its id), state (draft, confirmed, cancelled, voided), facility, cash session, creator (the cashier, recorded as an employee), date (creation time, then confirmation time), notes, total, number of lines.
- **Voucher line**: expense category, amount, note.
- **Expense category**: an entry of the existing Expenses catalog (81), with a name and a default comment.
- **Cash session**: the caller's open session, which a voucher is created and confirmed in. Its open or closed state decides whether a confirmed voucher can still be voided.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A cashier with an open session records and confirms a one-line voucher in under 1 minute.
- **SC-002**: After a voucher is confirmed or voided, the session's expected cash at the cut reflects it with no other step.
- **SC-003**: No action that the server would refuse because of state, ownership, right or session is offered on screen. Refusals that still happen (a race between users) always show a Spanish message, never a raw error.
- **SC-004**: A non-administrator never sees a voucher from another facility in the list.
- **SC-005**: Each of the 9 legacy expense-voucher actions is either covered by this screen or listed below as intentionally dropped.

## Assumptions

- **Server done**: mbe-api spec 032 (mictlanix/mbe-roadmap#72) is shipped, and the generated client has every route this spec needs: list, get, create, update, line add, change and remove, confirm, cancel, void and ticket.
- **No text search**: the list API has no free-text search, so the list offers filters only. Finding a voucher by its number is not required.
- **No cash-session filter on screen**: the API filters by cash session, but since the session detail does not link to vouchers in this spec, the list does not expose it.
- **Void reason is not shown**: the server records it as an incidence that no current screen reads, as with payment verification rejects.
- **Set cashier is dropped**: the legacy "set cashier" button was removed in 2025-08 and is not built. The cashier is always the creator.
- **Currency**: vouchers are in the facility's currency. No multi-currency handling.
- **Session state**: the screen learns whether a voucher's session is open from the existing cash-session data. A stale session (still open, but opened on an earlier day) **blocks creating and confirming**: the screen sends the cashier to close it, as POS and refunds already do, even though the server would accept it. A stale session still counts as open for voiding, as the server treats it (plan research R5).
- **Out of scope**: a POS action to record expenses, a voucher list in the cash session detail, and supplier payments (05 §6), which is a separate roadmap issue.
