# Feature Specification: Accounts Receivable (Cuentas por cobrar)

**Feature Branch**: `083-accounts-receivable`

**Created**: 2026-11-29

**Status**: Draft

**Input**: Covers mictlanix/mbe-roadmap#78 ([UI] Accounts receivable: balance, aging, payments and statements). Scope 07 §1 (mbe-api `docs/specs/07-administration.md`: §1 Accounts Receivable, SystemObject AccountsReceivable 18, SearchCreditsFromAllStores 101). Accounts receivable and accounts payable are one design seen from two sides (decided 27 Oct 2026): the same balance rules (overdue = past due with balance > 0.01), the same views (summary per party, aging buckets, credit-limit utilization, drill-down to open documents), the same actions (apply a payment, statement as PDF and email) and the same facility scoping. Customer side: open credit sales orders; balance = total − completed refunds − payment applications − credit notes. Counterpart: mictlanix/mbe-roadmap#80 (UI, accounts payable). Weight: 3 legacy actions. The server side is mictlanix/mbe-roadmap#77 (mbe-api spec 033), closed. The generated client already has every accounts-receivable route.

## Context

Accounts receivable shows what customers owe on credit sales, how late it is, how much of each customer's credit limit is used, and the customer's account statement. In the legacy system it was a flat list of open credit orders with an "apply payment" shortcut. It had no aging, no utilization, and Print was a stub. It also showed every facility to every user.

Server rules that shape the screens:

- **Open order**: a completed, non-cancelled credit order (net-days terms), not flagged paid, with a balance above 0.01. Legacy orders flagged paid stay out, whatever they compute.
- **Order balance**: total, less completed refunds, less the order's share of live credit notes, less live payment applications, never below 0. The server computes it once, and order lists, order detail, the POS credit check and outstanding orders all read the same figure. The UI never recomputes it.
- **Overdue**: past the order's due date with a balance above 0.01.
- **Aging buckets**: current, 1–30, 31–60, 61–90 and over 90 days past due. Per customer and in total, they add up to what is owed.
- **Credit**: the unapplied amounts of the customer's payments. **Net**: owed less credit.
- **Utilization and available credit** use what the customer owes across every facility, whatever the viewer's scope. A limit of 0 or none means "no limit", and both figures are absent.
- **Amounts** in the summary are in the base currency, at each order's exchange rate. In the drill-down, each order carries its own currency.
- **Facility scope**: a reader of 18 sees their own facility only. An administrator or a holder of 101 sees every facility and may narrow to one. Naming another facility without that right is refused.
- **Statement**: a server-rendered PDF that always covers every facility. It lists open orders with aging, payments of the last 90 days, the limit, credit days, available credit, owed, overdue, credit and net. It can be emailed to 1–10 recipients (the customer's contacts with an address, plus typed addresses). Each send is recorded on the customer. Read on 18 is enough for both.
- **Applying** a payment goes through the customer-payment applications built in spec 059, under its own right (Customer Payments update). Another facility's payments are offered only to administrators and Payments Editor (100) readers.

## Clarifications

### Session 2026-11-29

- Q: FR-004 lists 15 fields per summary row, but only about 11 fit without horizontal scroll. What does the row show? → A: 11 columns: customer, owed, overdue, the five buckets, net, utilization and sales agent. Credit, credit limit, credit days, oldest order and available credit move to the account header. Available credit is also the utilization cell's tooltip.
- Q: The server gives each open order's salesperson as an id with no name. What does the salesperson column show? → A: As a workaround, the name is resolved from the employee list for users who can read Employees, and "—" for everyone else. mbe-api#363 asks for `salesperson_name` on open documents. Once it ships, the UI uses it and keeps the lookup only as a fallback.
- Q: Where does the sales agent filter get its options? → A: The Pedidos salesperson picker (employees flagged as salespeople) is reused. The facet shows only to administrators and users with Read on Employees. Other users don't get it.
- Q: Quotes and purchase orders each have their own copy of the email-recipients dialog. How does the statement get one? → A: A shared recipients dialog in core: the customer's contacts to tick, plus typed addresses. The statement uses it, and accounts payable (#80) will too. The quote and purchase-order dialogs stay as they are, and moving them over is mbe-ui#322.
- Q: (Planning, research R7) The customer filter's picker searches the customer catalog, which needs Read on Customers. What does a reader of 18 without it get? → A: No customer facet. A customer id already in the URL still filters. The rule is the same as for the sales agent facet.
- Q: (Planning, research R15) The customer's contacts are read from the customer record, which needs Read on Customers. What does the email dialog offer without it? → A: Typed addresses only, with a line saying the contacts aren't available, as the purchase-order dialog does for suppliers.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See who owes what, and how late (Priority: P1)

A collections clerk opens Cuentas por cobrar. Totals across the visible facilities sit at the top: owed, overdue, and each aging bucket. Below is one row per customer with an open credit order: owed, overdue, the five buckets, net, utilization and sales agent. The clerk sorts by overdue to see who to call first. They also filter to overdue customers only, or to one customer, one sales agent, or (if allowed) one facility.

**Why this priority**: This is the view collections works from every day, and the legacy system had no aging at all.

**Independent Test**: With seeded credit orders at known due dates, open the screen and check that each customer's buckets add up to their owed amount. Check that the totals row equals the sum of the rows, and that the overdue filter leaves only customers with an overdue amount above 0.01.

**Acceptance Scenarios**:

1. **Given** a user with Read on 18, **When** they open Cuentas por cobrar, **Then** they see totals (owed, overdue, five buckets) and one row per customer with an open order in their scope, sorted by owed (largest first), paged.
2. **Given** the list, **When** the user picks sort by overdue or by oldest order, **Then** the rows reorder accordingly.
3. **Given** the list, **When** the user turns on "Solo vencidos", picks a customer (users with Read on Customers only), or picks a sales agent (administrators and users with Read on Employees only), **Then** only matching rows show, the totals follow the filter, and every filter can be cleared.
4. **Given** a user without 101 who is not an administrator, **Then** no facility filter is shown, and the screen states that it covers their facility.
5. **Given** an administrator or a holder of 101, **Then** the screen covers every facility by default and offers a facility filter to narrow it.
6. **Given** a customer with no credit limit (none or 0), **Then** their utilization and available credit read "Sin límite" instead of a number.
7. **Given** a customer whose utilization is above 100%, **Then** the row marks it as over the limit.
8. **Given** no customer owes anything in scope, **Then** the screen says there are no open receivables.

---

### User Story 2 - Drill into one customer's open orders and payments (Priority: P1)

From a row, the clerk opens the customer's account. The header repeats the customer's figures (owed, overdue, buckets, credit, net, limit, credit days, utilization, available credit). The open orders follow, oldest due first. Each shows its date, folio, due date, days past due, bucket, facility, salesperson, live invoices, total, deductions, applied and balance. Below them are the customer's payments that still have something to apply, with their unapplied amounts.

**Why this priority**: Calling a customer about a debt needs the order-level detail. Every action in this feature starts here.

**Independent Test**: Open a seeded customer with three open orders and one payment with unapplied credit. Check that orders appear oldest due first and that each order's total less deductions less applied equals its balance. Check that the balances add up to the header's owed, and that the payment's unapplied amount matches its view in Pagos.

**Acceptance Scenarios**:

1. **Given** a row, **When** the user opens it, **Then** the customer's account shows the header figures, the open orders oldest due first, and the payments that can be applied.
2. **Given** an open order, **Then** its row shows date, folio, due date, days past due (0 when not due), bucket, facility, salesperson, its live invoices (batch and serial), total, deductions (refunds and credit notes), applied and balance, in the order's currency.
3. **Given** an order row, **When** the user opens it, **Then** the order's detail opens where the user is allowed to open it. Otherwise the folio is not a link.
4. **Given** a payment row, **When** the user opens it, **Then** the payment's view in Pagos opens, for users with Read on Customer Payments.
5. **Given** a scoped user, **Then** only their facility's orders show. Utilization and available credit still reflect what the customer owes everywhere, and the header says so.
6. **Given** a deep link to a customer with nothing open in the user's scope, **Then** the account says there is nothing open for this customer, and the statement actions stay available.

---

### User Story 3 - Apply a payment to an open order (Priority: P2)

The customer paid by transfer last week, and the payment sits with unapplied credit. In the customer's account, the clerk picks the order the payment covers and chooses "Aplicar pago". The dialog lists the customer's payments with something left to apply, in the order's currency, each with its date, method and unapplied amount. The clerk picks one, keeps the proposed amount and confirms. The order's balance, the customer's figures and the payment's unapplied amount all drop by that amount.

**Why this priority**: This is the legacy "apply payment" shortcut, now checking the payment's customer and currency. Applying from a payment already exists (spec 059), so this adds the order-side entry collections uses.

**Independent Test**: In a customer's account, apply part of a payment's unapplied credit to an order. Check that the order's balance, the customer's owed and net, the totals, and the payment's unapplied amount all move by the same amount. Check that an order brought to 0.01 or less leaves the list.

**Acceptance Scenarios**:

1. **Given** an open order, payments with unapplied credit in that order's currency, and a user with Customer Payments update, **When** they choose "Aplicar pago" on the order, **Then** a dialog lists those payments, each with its number, date, method and unapplied amount.
2. **Given** a payment is picked, **Then** the amount defaults to the smaller of the order's balance and the payment's unapplied amount. It can be lowered but not raised above either, and not set to 0 or less.
3. **Given** the user confirms, **When** the server accepts, **Then** the account, the summary totals and every open view of that payment or order show the new figures without a manual reload.
4. **Given** no payment in the order's currency has anything left to apply, or the user lacks Customer Payments update, **Then** "Aplicar pago" is not offered on that order.
5. **Given** the server refuses (order settled meanwhile, amount above the balance, payment used up), **Then** a Spanish message says which rule failed and the account reloads.
6. **Given** a payment row in the account, **When** the user opens it, **Then** the existing "Aplicar a pedido" flow in Pagos (spec 059) is available there as before.

---

### User Story 4 - Print or email the customer's statement (Priority: P2)

The customer asks what they owe. From their account, the clerk chooses "Estado de cuenta" to view the statement PDF, then prints or downloads it. Or the clerk chooses "Enviar por correo", ticks the customer's contacts that have an address, types another address, and sends.

**Why this priority**: The legacy Print action was a stub, so customers never got a statement from the system. It ranks below the views because collections can work without it for a while.

**Independent Test**: Open a customer's statement and check that its owed, overdue, credit and net match the account header when the user sees every facility. Email it to one contact and one typed address. Check the success message lists both recipients and the customer's record shows the send.

**Acceptance Scenarios**:

1. **Given** a customer's account and a user with Read on 18, **When** they choose "Estado de cuenta", **Then** the server's PDF opens in the app's document viewer, with print and download, named as the server names it.
2. **Given** a scoped user, **When** they open the statement, **Then** a note before or beside it says the statement covers every facility, not just theirs.
3. **Given** "Enviar por correo", **When** the dialog opens, **Then** it lists the customer's contacts that have an email address to tick, and a field to add typed addresses.
4. **Given** the dialog, **When** the recipients are none, more than 10 after removing duplicates, or include an invalid address, **Then** it refuses to send and says why.
5. **Given** a valid send, **When** the server accepts, **Then** a message lists the recipients and the time sent.
6. **Given** the server has no mailer configured, or the mail server refuses, **Then** a Spanish message says the email was not sent, and the dialog keeps the recipients for a retry.
7. **Given** the customer has no contact with an address, **Then** the dialog says so and still allows typed addresses.

---

### Edge Cases

- **Mixed currencies**: the summary shows base-currency figures only. An order in another currency shows its own currency in the drill-down, and "Aplicar pago" offers only payments in that currency.
- **Order paid off by an application**: it leaves the account's open orders after refresh. If it was the customer's last open order, the account says nothing is open and the customer leaves the summary.
- **Legacy paid orders**: they never appear, even when their computed balance is above zero, because the server excludes them.
- **Customer with credit but nothing owed**: the customer does not appear in the summary (it lists only customers with an open order). Their credit is visible in Pagos.
- **Net below zero**: when credit exceeds owed, net shows as a negative amount, not as zero.
- **Deep link to a facility the user cannot see**: the server refuses it. The screen says the user can't view that facility and falls back to their own scope.
- **Sales agent with no name**: the row shows "—" for the agent rather than an id.
- **Salesperson the user can't resolve**: without Read on Employees (and before mbe-api#363), an order's salesperson shows "—". A salesperson missing from the employee list (deleted) also shows "—".
- **Order without a due date**: it shows "—" for due date, with 0 days past due, in the bucket the server gives.
- **Sort and paging**: changing a filter or sort goes back to the first page.
- **Scoped user with no facility**: a reader of 18 without 101, who isn't an administrator and has no facility, can't be scoped. The summary shows the same blocked state as the other facility-scoped lists, and sends no request.
- **Statement for a customer the summary doesn't list** (nothing open in scope): the statement can still be opened and sent, because it covers every facility.

## Requirements *(mandatory)*

### Functional Requirements

**Navigation and rights**

- **FR-001**: The back office MUST offer a "Cuentas por cobrar" destination in the group with Pagos, Notas de crédito and Devoluciones. It is shown only to users with Read on AccountsReceivable (18) or administrators, and its address answers as not permitted to others.
- **FR-002**: The screens MUST follow the server's facility scope. A user without 101 who is not an administrator sees their own facility, with no facility filter. An administrator or a 101 holder sees every facility by default and may narrow to one.
- **FR-003**: "Aplicar pago" MUST be shown only to users with Customer Payments update. Statement view and email MUST need only Read on 18.

**Summary**

- **FR-004**: The summary MUST show totals for the current filter (owed, overdue, five aging buckets), then one row per customer with: name, owed, overdue, the five buckets, net, utilization and sales agent. The utilization cell's tooltip MUST give the available credit. Credit, credit limit, credit days, oldest order date and available credit MUST show in the customer account's header (FR-007).
- **FR-005**: The summary MUST offer sort by owed (default), overdue, or oldest order. It MUST also offer filters for customer, sales agent, overdue only and (FR-002) facility, and it MUST be paged. The sales agent filter MUST pick from employees flagged as salespeople, as the Pedidos salesperson facet does. It MUST be shown only to administrators and users with Read on Employees. The customer filter MUST be shown only to users with Read on Customers, and a customer already in the address MUST still apply.
- **FR-006**: A customer with no credit limit MUST show "Sin límite" for utilization and available credit. Utilization above 100% MUST be marked as over the limit.

**Customer account (drill-down)**

- **FR-007**: The account MUST show a header with the customer's owed, overdue, five buckets, credit, net, credit limit, credit days, utilization, available credit and oldest order date, then the open orders in scope, oldest due first, with date, folio, due date, days past due, bucket, facility, salesperson, live invoices, currency, total, deductions, applied and balance.
- **FR-007a**: An order's salesperson MUST show as a name, never a bare id. Until mbe-api#363 ships `salesperson_name`, the name comes from the employee list for users with Read on Employees, and "—" shows for everyone else. After it ships, the server's name is used first.
- **FR-008**: The account MUST list the customer's payments that can be applied, each with its number, date, method, currency, amount and unapplied amount, linked to its view in Pagos for users with Read on Customer Payments.
- **FR-009**: An order's folio MUST link to that order's detail only where the user can open it, under the same rule the payment view uses for its applications' orders (spec 059). Otherwise it is plain text.
- **FR-010**: For a scoped user, the account MUST state that utilization and available credit include every facility.

**Applying a payment**

- **FR-011**: Each open order MUST offer "Aplicar pago" (FR-003) when the account lists a payment in the order's currency with something left to apply. The dialog lists those payments, and the user picks one.
- **FR-012**: The amount MUST default to the smaller of the order's balance and the payment's unapplied amount. It MUST be refused, before sending, above either, at 0 or less, or with more than 2 decimals.
- **FR-013**: After a successful application, the account, the summary, and any open view of the payment or the order MUST show the new figures without a manual reload.

**Statement**

- **FR-014**: The account MUST offer "Estado de cuenta", which shows the server's statement PDF in the app's document viewer with print and download.
- **FR-015**: The account MUST offer "Enviar por correo", with the customer's contacts that have an address to tick (for users with Read on Customers; others type addresses only and are told why) plus typed addresses. It MUST refuse to send with no recipients, more than 10 after duplicates, or an invalid address. On success it MUST show the recipients and the time sent.
- **FR-016**: When the statement is opened or sent by a scoped user, the screen MUST say the statement covers every facility.

**Errors and messages**

- **FR-017**: Every server refusal MUST be shown as a Spanish message derived from its error code (constitution §III). This covers at least: facility not permitted, amount above the order's balance, order already settled or flagged paid, payment with nothing left to apply, currency or customer mismatch, no mailer configured, and mail server refused.
- **FR-018**: All amounts MUST be shown as the server gives them, formatted with the app's money format. The UI MUST NOT recompute balances, buckets, utilization or totals.

### Key Entities

- **Customer receivable (summary row)**: one customer with an open order in scope. Owed, overdue, aging buckets, oldest order, credit, net, credit limit, credit days, owed across all facilities, utilization, available credit, sales agent.
- **Receivables totals**: owed, overdue and aging buckets over every row in the current filter, plus the scope (one facility or all).
- **Open order (document)**: a credit sales order with a balance. Date, folio, due date, days past due, bucket, facility, salesperson, linked live invoices, currency, exchange rate, total, deductions, applied, balance.
- **Applicable payment**: a customer payment with an unapplied amount. Number, date, method, currency, amount, unapplied.
- **Statement**: the server's PDF of a customer's account across all facilities, and its email send (recipients, time sent).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For every customer shown, the five buckets add up to owed, and owed less credit equals net, to the cent. The totals equal the sum of the rows under the same filter.
- **SC-002**: For every open order shown, total less deductions less applied equals balance. The order's balance here equals the balance the same order shows in its detail and in the POS credit check.
- **SC-003**: A clerk can find a customer's most overdue order and apply a payment to it in under 1 minute from opening Cuentas por cobrar.
- **SC-004**: A clerk can send a statement to a customer's contact in under 30 seconds from the customer's account.
- **SC-005**: A scoped user never sees another facility's orders or receivables in the views. The statement, which covers every facility, is always marked as such.
- **SC-006**: Each of the 3 legacy actions has an equivalent: the list of open credit orders (Index) becomes the summary and drill-down, "apply payment" becomes "Aplicar pago", and Print becomes the statement. Aging, utilization and statement email are new.
- **SC-007**: Every refusal in FR-017 shows a specific Spanish message. None shows a generic error or English text.
- **SC-008**: Users never see an action they lack the right for, and an action shown is never refused for lack of right.

## Assumptions

- **Placement**: Cuentas por cobrar sits beside Pagos, Notas de crédito and Devoluciones, the documents that move its balances.
- **Shared design with accounts payable**: mictlanix/mbe-roadmap#80 shows the same summary, drill-down, apply and statement from the supplier side. This spec builds the customer side so that #80 can reuse its views with supplier wording. It does not build #80.
- **Apply entry point**: the new entry is on the order row (pick a payment). The payment-side "Aplicar a pedido" from spec 059 is reached through the payment link and is not duplicated in the account.
- **Customer filter**: the server filters by one customer, not by a name search, so the customer filter is a customer picker.
- **Email dialog**: the statement's recipients dialog is shared, so #80 can reuse it with the supplier's contacts. The existing quote and purchase-order email dialogs are not changed here.
- **No entry from the customer record**: the customer catalog record gets no "Estado de cuenta" link in this spec. It can be added later if collections asks for it.
- **No export**: the summary has no CSV/Excel export. The analytics exports (mbe-api spec 037/038) cover receivables reporting.
- **Statement period**: the statement has no date range to choose. The server decides its content (open orders, payments of the last 90 days).
- **Order link target**: the folio uses the payment view's existing rule for where an order opens (spec 059). Pedidos shows own orders only (spec 029), so for many collections users most folios will be plain text.
- **Refresh**: "without a manual reload" is met by refreshing the affected data after each write in the same app session. Other users' changes appear on the next load.
- **Test data**: live tests need credit orders past due in several buckets, a customer with a limit and one without, and a payment with unapplied credit. Planning checks the dev tenant and seeds what is missing.
