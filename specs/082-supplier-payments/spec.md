# Feature Specification: Supplier Payments (Pagos a proveedores)

**Feature Branch**: `082-supplier-payments`

**Created**: 2026-11-28

**Status**: Draft

**Input**: Covers mictlanix/mbe-roadmap#75 ([UI] Supplier payments applied to purchase orders). Scope 05 §6 (mbe-api `docs/specs/05-purchases.md`: §6 Supplier Payments, SystemObject SupplierPayment 21). Full control equivalent to customer payments in Sales (decided 26 Oct 2026). Weight: 4 legacy actions. The server side is mictlanix/mbe-roadmap#74 (mbe-api spec 032), closed: payments applied to purchase orders, supplier credit, balances per order and per supplier, and cash-drawer payments in the cash cut. The generated client already has every supplier-payment route.

## Context

A supplier payment records money the company paid to a supplier: a transfer, a check, or cash out of a drawer. In the legacy system a payment was a standalone row with no link to any order, and it could not be corrected. The new server lets a payment be applied to one or more of that supplier's confirmed purchase orders, keeps what is not applied as the supplier's credit, and gives every order a balance. Accounts payable (mictlanix/mbe-roadmap#80) builds its views on the same balances.

"Full control equivalent to customer payments" means the same set of actions the back office already has for customer payments (specs 054, 059): find payments, view one with its applications, record one, apply its credit to orders, reverse an application, and see each order's payments from the order itself.

Server rules that shape the screens:

- A payment is never edited. A wrong payment is cancelled, with a reason, and recorded again. Cancelling reverses every live application.
- The right on SupplierPayment (21) decides each action: Read to list, view and see balances; Create to record; Update to apply; Delete to reverse an application or cancel a payment.
- Reading and applying have no facility limit, as for purchase orders. A payment's facility and serial come from the server: the cash session's facility for cash, otherwise the caller's. An administrator who has no facility names one, for a non-cash payment only.
- A cash payment needs the caller's open cash session, belongs to it, and is always dated now. It can be cancelled only while that session is open. The cash cut subtracts the session's cash supplier payments as a separate figure, "Pagos a proveedores".
- An application is refused when the order is not confirmed or is cancelled, belongs to another supplier, was confirmed before the company-wide balance cutoff, or when the amount exceeds the order's balance or the payment's credit. One refused application refuses the whole request.
- The balance cutoff is a single company-wide date that no screen changes. Until it is set (at go-live), no order has a balance and every payment stays as credit.
- An order's balance is its total with tax minus its live applications. It is fixed once the order is confirmed: receipts do not change it.
- Five legacy payments have no facility, no serial and no applications, and cannot be applied.

## Clarifications

### Session 2026-11-28

- Q: Can a user with Create but not Update on 21 record a payment with applications? → A: Yes. The server needs only Create to record a payment with applications. Update is needed only to apply an existing payment later ("Aplicar", "Aplicar saldo a favor").
- Q: Is there an entry from the supplier's record in the catalog? → A: Yes. A "Ver pagos" link opens Pagos a proveedores filtered to that supplier, for users with Read on 21. There is no balance panel on the supplier record. That belongs to accounts payable (mictlanix/mbe-roadmap#80).
- Q: With expense vouchers (spec 081) also covering cash paid to a supplier, should cash supplier payments stay? → A: Yes, both stay. Choosing the cash method shows a one-line hint: use a supplier payment when paying a purchase order, and a ticket de gasto for an expense with no order.
- Q: (Planning, wireframes Open Question 8) The session's data has no supplier-payments figure, so where does "Pagos a proveedores" show? → A: On the cut ticket only, which the server already renders with that line ("Ver corte"). The session detail and close form get no new figure. Their expected cash already accounts for these payments. Showing the figure on screen would need mbe-api to add it to the session response, an optional follow-up.
- Q: (Analysis) How is a payment identified on screens? → A: By its payment number (the id), on the list, the detail title and the order's Pagos section. The facility's serial is a fact on the detail ("—" for legacy payments). There is no `code-serial` folio, because facilities have no code to build it from.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Record a payment and apply it to the supplier's orders (Priority: P1)

A purchasing or accounts user paid a supplier by transfer. They open Pagos a proveedores, choose "Registrar pago", pick the supplier, and enter the amount, method, date, reference and notes. The screen lists that supplier's confirmed orders that still have a balance, oldest first, and the user enters how much of the payment goes to each. Whatever is not applied stays as the supplier's credit. The payment opens on its detail screen.

**Why this priority**: This is the whole reason for the feature. Without it, payments stay disconnected from orders, and nobody can tell what is still owed per order.

**Independent Test**: With a supplier that has two confirmed orders with a balance, record a payment larger than the first order's balance, apply the first order in full and part of the second, and check that the payment shows the right applied amount and credit, and that both orders' balances dropped by what was applied.

**Acceptance Scenarios**:

1. **Given** a user with Create on 21, **When** they choose "Registrar pago" and pick a supplier, **Then** the form shows the supplier's balance (owed, credit, net) and lists the orders with more than 0.01 left, oldest first, each with its total, applied amount and balance.
2. **Given** the form, **When** the user fills an order's amount, **Then** the form shows the running total applied and the credit left, and refuses (before sending) an amount above that order's balance or a total applied above the payment amount.
3. **Given** the form, **When** the user chooses "Aplicar en orden" (or an equivalent fill action), **Then** the payment is spread over the orders oldest first, each up to its balance, until the payment is used up.
4. **Given** a valid form, **When** the user saves, **Then** the payment is recorded with its applications in one step, and its detail screen opens showing its facility and serial, the amount, the applied total, the credit left and each application.
5. **Given** a user with Create on 21 but no Update on 21, **When** they record a payment, **Then** the form still lets them apply it to orders, because recording with applications needs only Create. Applying the payment's credit later is not offered to them.
6. **Given** an amount of 0 or less, with more than 2 decimals, a date in the future, a reference over 50 characters or notes over 500, **When** the user tries to save, **Then** the form says why before sending.
7. **Given** the balance cutoff is not set, **When** the user picks a supplier, **Then** the form explains that no order accepts payments yet and the payment will stay as credit, and it offers no applications.
8. **Given** the server refuses the request (for example, an order's balance changed meanwhile), **When** the refusal arrives, **Then** nothing is recorded, the form keeps what the user typed, and a Spanish message says which rule failed.

---

### User Story 2 - Find payments and see one in detail (Priority: P1)

A user needs to know what was paid to a supplier, when, by which method, and to which orders. They open Pagos a proveedores, filter by supplier, date range, method, status or facility, and open a payment to see its applications.

**Why this priority**: Recording without finding is useless. Every later action (apply, reverse, cancel) starts from a payment's detail.

**Independent Test**: Filter the list by one supplier and a date range, check that every row matches, open a payment and check that its amount equals applied plus credit and that each live application links to its order.

**Acceptance Scenarios**:

1. **Given** a user with Read on 21, **When** they open Pagos a proveedores, **Then** they see payments newest first, each with its payment number, date, supplier name, method, reference, amount, credit and status, paged like every other list.
2. **Given** the list, **When** the user sets any of supplier, date range, method, status (Vigente / Cancelado) or facility, **Then** the list shows only matching payments, and the filters can be cleared.
3. **Given** a payment's detail, **When** it has applications, **Then** each shows the order (as a link to the order's detail), amount, date, and whether it was reversed. Reversed applications stay visible and are marked as such.
4. **Given** a legacy payment, **When** its detail opens, **Then** it shows no serial, says it is a legacy payment, and offers no apply action.
5. **Given** a cash payment, **When** its detail opens, **Then** it names its cash session, with a link to the session's detail for users who can read sessions.
6. **Given** a user without Read on 21, **Then** the Pagos a proveedores entry is not shown, and its address answers as not permitted.
7. **Given** a supplier's record in the catalog and a user with Read on 21, **When** they choose "Ver pagos", **Then** Pagos a proveedores opens filtered to that supplier. Users without Read on 21 don't see the link.

---

### User Story 3 - Apply a payment's credit later (Priority: P2)

A supplier was paid before the order was confirmed, or a payment was recorded without applications. Later, a user opens the payment and applies its credit to one or more of the supplier's open orders.

**Why this priority**: Prepayments and partial payments are common, and without this the credit stays stuck on the payment.

**Independent Test**: Open a payment with credit, apply part of it to an order, and check that the payment's credit and the order's balance both drop by that amount.

**Acceptance Scenarios**:

1. **Given** a non-cancelled, non-legacy payment with credit and a user with Update on 21, **When** they choose "Aplicar", **Then** a dialog lists the supplier's orders with a balance, oldest first, with the same amount entry, running totals and fill action as the record form.
2. **Given** the dialog, **When** the user confirms, **Then** all the applications are made in one request (up to 50 orders), or none are if any is refused, and the detail refreshes.
3. **Given** a payment with no credit, a cancelled payment, a legacy payment, or a user without Update on 21, **Then** "Aplicar" is not offered.
4. **Given** the supplier has no order with a balance, **When** the dialog opens, **Then** it says so and offers nothing to apply.

---

### User Story 4 - Correct a mistake: reverse an application or cancel a payment (Priority: P2)

An application went to the wrong order, or the whole payment was wrong. A user with Delete on 21 reverses the application, or cancels the payment, and gives a reason. Reversing returns the amount to the payment's credit and to the order's balance. Cancelling reverses every live application and takes the payment out of the supplier's credit, and out of the cash cut if it was cash.

**Why this priority**: Payments are never edited, so reverse and cancel are the only way to fix one. They are less frequent than recording.

**Independent Test**: Reverse one application with a reason and check that the payment's credit and the order's balance go back up. Cancel another payment and check that every application shows as reversed and its credit is 0.

**Acceptance Scenarios**:

1. **Given** a live application and a user with Delete on 21, **When** they choose "Revertir" on it and enter a reason, **Then** the application is marked as reversed, the payment's credit grows by its amount, and the detail refreshes.
2. **Given** a non-cancelled payment and a user with Delete on 21, **When** they choose "Cancelar pago" and enter a reason, **Then** a confirmation names how many applications will be reversed, and on confirm the payment shows as cancelled with every application reversed.
3. **Given** a cash payment whose session is closed, **Then** "Cancelar pago" is not offered, and the detail says the session is closed.
4. **Given** a reason that is empty or over 500 characters, **When** the user confirms, **Then** the dialog refuses it before sending.
5. **Given** someone else already reversed or cancelled it, **When** the refusal arrives, **Then** a Spanish message says so and the detail refreshes.

---

### User Story 5 - See and pay an order's balance from the order (Priority: P2)

On a confirmed purchase order, a user sees what it costs with tax, how much has been paid, what is left, and which payments were applied. From there they record a payment for that order, or apply an existing payment's credit to it.

**Why this priority**: Purchasing works from the order. Customer payments already work this way from the Pedidos order screen (spec 059).

**Independent Test**: Open a confirmed order with a balance, record a payment from it, and check that the order's balance and payments section update without leaving the order.

**Acceptance Scenarios**:

1. **Given** a confirmed order and a user with Read on 21, **When** they open the order's detail, **Then** a Pagos section shows the order's total, applied amount and balance, and every application with its payment number (as a link to the payment), amount, date, and reversed mark.
2. **Given** an order that does not count (confirmed before the cutoff, or the cutoff not set), **Then** the section says the order has no balance in the system and offers no payment actions.
3. **Given** a confirmed order with a balance and a user with Create on 21, **When** they choose "Registrar pago" in that section, **Then** the record form opens with the supplier fixed and that order's balance prefilled as both the amount and its application.
4. **Given** the supplier has payments with credit and the user has Update on 21, **When** they choose "Aplicar saldo a favor", **Then** they pick one of those payments and an amount up to the smaller of its credit and the order's balance, and the order's section refreshes.
5. **Given** a draft or cancelled order, or a user without Read on 21, **Then** the Pagos section is not shown.

---

### User Story 6 - Pay a supplier in cash from the drawer (Priority: P3)

A cashier pays a supplier's delivery driver in cash. With their cash session open, they record the payment with the cash method. The payment belongs to their session, is dated now, and the session's cut shows it as "Pagos a proveedores" and expects that much less cash.

**Why this priority**: It is less common than transfers, and expense vouchers (spec 081) already cover small cash expenses. But without it, a cash payment to a supplier leaves the drawer short at the cut.

**Independent Test**: With an open session, record a cash payment, and check that the session's expected cash dropped by its amount and that its cut ticket lists it under "Pagos a proveedores".

**Acceptance Scenarios**:

1. **Given** a user with an open cash session, **When** they choose the cash method on the record form, **Then** the date field is replaced by a note that the payment is dated now and belongs to their session, and the facility is the session's. A one-line hint says to use a ticket de gasto instead for an expense with no purchase order.
2. **Given** a user with no open session, or whose open session is stale (opened on an earlier day), **When** they choose the cash method, **Then** saving is disabled and a note explains they need to open (or close and reopen) a cash session first, with a link to it when one exists.
3. **Given** a session with cash supplier payments, **When** the user opens that session's detail or its close form, **Then** expected cash already accounts for them, and the cut ticket ("Ver corte") lists them as "Pagos a proveedores".
4. **Given** a session with no cash supplier payments, **Then** the cut ticket has no such line, as the server renders it.

---

### Edge Cases

- **Administrator without a facility**: the record form asks for a facility for a non-cash payment, and the cash method is unavailable to them unless they have an open session.
- **Balance changed since the form loaded** (another user applied to the same order): the server refuses the whole request; the form reloads the supplier's orders and keeps the user's other inputs.
- **Concurrent cancel**: a second cancel or reverse answers as already done; the screen refreshes instead of showing a generic error.
- **Supplier changed on the form after amounts were entered**: the applications are cleared, because they belong to the previous supplier's orders.
- **More than 50 open orders**: the form lists them all, but refuses (before sending) more than 50 applications in one request.
- **Order totals with tax and rounding**: amounts are compared at 2 decimals; a balance of 0.01 or less is treated as paid and the order is not offered.
- **Deep link to a missing payment**: answers as not found, like other records.
- **Payment of a supplier the user cannot read in the catalog**: the list still shows the supplier's name from the payment row; the supplier picker only offers suppliers the user can read.
- **Order detail opened by a user without Read on 21**: the order works as before, with no Pagos section.

## Requirements *(mandatory)*

### Functional Requirements

**Navigation and rights**

- **FR-001**: The back office MUST offer a "Pagos a proveedores" destination in the Compras group, after Órdenes de compra, shown only to users with Read on SupplierPayment (21) or administrators.
- **FR-002**: Every action MUST be shown only to users with its right on 21: Create for "Registrar pago", including its applications; Update for "Aplicar" and "Aplicar saldo a favor" on an existing payment; Delete for "Revertir" and "Cancelar pago". The screens MUST NOT add a facility restriction the server does not have.

**List and detail**

- **FR-003**: The list MUST show payments newest first, paged, with payment number, date, supplier name, method, reference, amount, credit and status, and filters for supplier, date range, method, status and facility.
- **FR-004**: The detail MUST show the payment's number, facility, serial ("—" for a legacy payment), supplier, date, method, reference, notes, amount, applied total, credit, status, cash session (if any) and every application (order link, amount, date, reversed mark), including reversed ones.
- **FR-005**: The detail MUST mark legacy payments (no facility or serial) and offer them no apply action.
- **FR-005a**: A supplier's record in the catalog MUST offer, to users with Read on 21, a "Ver pagos" link that opens the list filtered to that supplier.

**Recording**

- **FR-006**: Users MUST be able to record a payment with supplier, amount, method, date (default now, never in the future), reference (up to 50 characters) and notes (up to 500 characters), and optionally applications to that supplier's orders, in a single request.
- **FR-007**: After a supplier is picked, the form MUST show the supplier's owed, credit and net balance, and list the orders with more than 0.01 left, oldest first, with total, applied and balance.
- **FR-008**: The form MUST show the running applied total and remaining credit, offer an oldest-first fill, and refuse before sending any application above its order's balance, an applied total above the payment amount, an amount of 0 or less or with more than 2 decimals, and more than 50 applications.
- **FR-009**: For a cash payment, the form MUST require the caller's open, non-stale cash session, hide the date (the payment is dated now), state that the payment belongs to that session, and show a hint that an expense with no purchase order goes on a ticket de gasto instead.
- **FR-010**: For an administrator with no facility, the form MUST ask for the facility of a non-cash payment.
- **FR-011**: When the balance cutoff is not set, the form MUST say that no order accepts payments yet and record the payment as credit only.

**Applying, reversing, cancelling**

- **FR-012**: Users MUST be able to apply a payment's credit to one or more of its supplier's orders in one request, with the same entry, totals and checks as the record form.
- **FR-013**: Users MUST be able to reverse a single live application with a reason of 1 to 500 characters.
- **FR-014**: Users MUST be able to cancel a non-cancelled payment with a reason of 1 to 500 characters, after a confirmation that says how many applications will be reversed. A cash payment whose session is closed MUST NOT offer cancel.

**Purchase order integration**

- **FR-015**: A confirmed purchase order's detail MUST show a Pagos section, for users with Read on 21, with the order's total, applied and balance, and every application with its payment number (linked), amount, date and reversed mark. An order that does not count MUST say it has no balance in the system.
- **FR-016**: From that section, users MUST be able to record a payment with the supplier fixed and the order's balance prefilled as amount and application, and to apply an existing payment's credit to the order.

**Cash cut**

- **FR-017**: A cash session's expected cash MUST be shown as the server gives it, already net of cash supplier payments, and its cut ticket MUST be the place "Pagos a proveedores" appears. No on-screen figure is added, because the session's data has none (Clarifications, planning).

**Errors and messages**

- **FR-018**: Every refusal from the server MUST be shown as a Spanish message derived from its error code (constitution §III), covering at least: payment already cancelled, application already reversed, payment cancelled, legacy payment, cutoff not set, order before cutoff, order of another supplier, order not confirmed, amount above the order's balance, amounts above the payment's credit, facility not nameable, facility required, and no open cash session.
- **FR-019**: After any successful record, apply, reverse or cancel, every open view of the affected payment, its orders, the supplier's balance and (for cash) its cash session MUST show the new figures without a manual reload.

### Key Entities

- **Supplier payment**: money paid to one supplier. Payment number, facility and serial (both absent on legacy payments), supplier, amount, method, date, reference, notes, status (vigente or cancelado), optional cash session, applied total and credit (amount minus live applications; 0 once cancelled or legacy).
- **Application**: part of one payment assigned to one purchase order. Amount, date, and whether it was reversed. Who applied it is not shown (see Assumptions). Never deleted.
- **Order balance**: for a confirmed purchase order, its total with tax, the applied total and what is left, plus its applications. Absent for an order that does not count (before the cutoff).
- **Supplier balance**: what the company owes one supplier (sum of order balances), the credit the supplier holds (sum of payment credit), the net, and the lists of open orders and payments with credit, oldest first.
- **Balance cutoff**: the company-wide date before which confirmed orders carry no balance. Read only.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A user can record a transfer payment and apply it to three of a supplier's orders in under 2 minutes, without leaving the record form.
- **SC-002**: For every active payment shown, amount equals applied plus credit (credit is 0 once a payment is cancelled or legacy), and for every counting order shown, total equals applied plus balance, to the cent.
- **SC-003**: Every server refusal in FR-018 shows a specific Spanish message; none shows a generic error or English text.
- **SC-004**: After a cash supplier payment, the session's expected cash at the cut matches what the drawer should hold, and its cut ticket shows the payment as its own line.
- **SC-005**: Each of the 4 legacy actions (Index: list and search; Details: view; NewPay: record; Delete: here, cancel with a reason) has an equivalent. Apply, reverse and the per-order view are added on top, which brings supplier payments up to the customer payments feature set.
- **SC-006**: Users never see an action they lack the right for; an action shown is never refused for lack of right.

## Assumptions

- **Placement**: the destination lives in Compras, beside the purchase orders it pays. A cashier paying in cash reaches it there too; there is no POS or Operación entry (unlike expense vouchers, spec 081).
- **Accounts payable is separate**: aging, due dates, statements and per-supplier summaries across all suppliers belong to mictlanix/mbe-roadmap#80. This spec shows a supplier's balance only where a payment is recorded or applied. The supplier record links to the filtered list, but has no balance panel.
- **No print**: the server has no supplier-payment ticket or PDF, so there is no Print action.
- **No edit**: there is no edit form; a wrong payment is cancelled and recorded again, as the server requires.
- **Methods**: the method picker offers the same SAT payment methods as customer payments.
- **Currency**: payments are in MXN only, as on the server.
- **Who applied**: applications show who applied them only if a display name is available; employee ids alone are not shown as names.
- **Cutoff on test tenants**: if the dev tenant's cutoff is not set, apply, reverse and the per-order balance cannot be exercised live; planning must check it and, if needed, seed or ask for it.
- **Refresh**: "without a manual reload" (FR-019) is met by refreshing the affected data after each write in the same app session; other users' changes appear on the next load.
