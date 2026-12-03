# Feature Specification: Accounts Payable (Cuentas por pagar)

**Feature Branch**: `084-accounts-payable`

**Created**: 2026-11-29

**Status**: Draft

**Input**: Covers mictlanix/mbe-roadmap#80 ([UI] Accounts payable: balance, aging, payments and statements). Scope 07 §2 (mbe-api `docs/specs/07-administration.md`: §2 Accounts Payable, SystemObject AccountsPayable 19). Accounts receivable and accounts payable are one design seen from two sides (decided 27 Oct 2026): the same balance rules (overdue = past due with balance > 0.01), the same views (summary per party, aging buckets, credit-limit utilization, drill-down to open documents), the same actions (apply a payment, statement as PDF and email) and the same facility scoping. Supplier side: confirmed purchase orders; balance = total − supplier payment applications (spec 032); due date = first receipt + supplier credit days. Purchasing starts from zero at go-live: nothing is migrated and spec 032's `supplier_balance_cutoff` is set to the go-live date. Counterpart: mictlanix/mbe-roadmap#77 / #78 (customer side, built in spec 083). Weight: 1 legacy action. The server side is mictlanix/mbe-roadmap#79 (mbe-api spec 033), closed. The generated client already has every accounts-payable route.

## Context

Accounts payable shows what the company owes its suppliers on purchase orders, how late it is, how much of each supplier's credit limit is used, and the supplier's account statement. In the legacy system it was one row per supplier with a single balance (payments plus returns less completed orders). It counted cancelled orders, added currencies without converting them, and offered only a running ledger as drill-down.

This is the supplier-side twin of spec 083 (Cuentas por cobrar). It keeps 083's layout, wording pattern and actions, and differs only where the server's supplier side differs.

Server rules that shape the screens:

- **Balance cutoff**: one company-wide date (`supplier_balance_cutoff`, spec 032). Only orders confirmed on or after it count. Until go-live sets it, nothing counts and the view is empty. The summary returns the cutoff so the screen can say from when balances run.
- **Open order**: a confirmed, non-cancelled purchase order that counts under the cutoff, with a balance above 0.01.
- **Order balance**: total with tax, less supplier returns (not modelled, always 0), less live supplier-payment applications, never below 0. The server computes it, and the purchase order's own payments section (spec 082) reads the same figure. The UI never recomputes it.
- **Due date**: the confirmation date of the order's first confirmed receipt plus the supplier's credit days. An order with no confirmed receipt isn't due yet and sits in "current".
- **Overdue**: past due with a balance above 0.01.
- **Aging buckets**: current, 1–30, 31–60, 61–90 and over 90 days past due. Per supplier and in total, they add up to what is owed.
- **Credit**: the unapplied amounts of the supplier's payments (spec 032). **Net**: owed less credit. Owed, credit and net equal the supplier balance that Pagos a proveedores shows.
- **Utilization and available credit** are shown against the supplier's credit limit, which nothing enforces. A limit of 0 or none means "no limit", and both figures are absent.
- **Amounts** in the summary are in the base currency, at each order's exchange rate. In the drill-down, each order carries its own currency.
- **Company-wide**: anyone with Read on 19 sees every supplier and every order. Purchase orders have no facility, so there is no facility filter, no facility column and no scope note. 101 does not apply.
- **No sales agent or salesperson** on this side.
- **Linked documents** of an open order are its confirmed receipts (facility code and serial).
- **Statement**: the receivables statement with supplier wording ("Proveedor", "Recepciones"), server-rendered as PDF. It can be emailed to 1–10 recipients (the supplier's contacts with an address, plus typed addresses). Each send is recorded on the supplier. Read on 19 is enough for both.
- **Applying** a payment goes through the supplier-payment applications built in spec 082, under its own right (Update on SupplierPayment 21).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See which suppliers we owe, and how late (Priority: P1)

A purchasing or treasury user opens Cuentas por pagar. Totals sit at the top: owed, overdue and each aging bucket, with a line saying from which date balances count. Below is one row per supplier with an open purchase order: owed, overdue, the five buckets, net and utilization. The user sorts by overdue to see which suppliers to pay first, or filters to overdue suppliers only, or to one supplier.

**Why this priority**: This is the view treasury plans payments from. The legacy system had one unconverted balance per supplier and no aging.

**Independent Test**: With a test cutoff and seeded confirmed orders whose receipts fall at known dates, open the screen. Check that each supplier's buckets add up to their owed amount, that owed, credit and net equal that supplier's balance in Pagos a proveedores, that the totals row equals the sum of the rows, and that the overdue filter leaves only suppliers with an overdue amount above 0.01.

**Acceptance Scenarios**:

1. **Given** a user with Read on 19, **When** they open Cuentas por pagar, **Then** they see totals (owed, overdue, five buckets), the cutoff date, and one row per supplier with an open order, sorted by owed (largest first), paged.
2. **Given** the list, **When** the user picks sort by overdue or by oldest order, **Then** the rows reorder accordingly.
3. **Given** the list, **When** the user turns on "Solo vencidos" or picks a supplier (users with Read on Suppliers only), **Then** only matching rows show, the totals follow the filter, and every filter can be cleared.
4. **Given** any user with Read on 19, whatever their facility, **Then** the screen covers every supplier and offers no facility filter.
5. **Given** a supplier with no credit limit (none or 0), **Then** their utilization and available credit read "Sin límite" instead of a number.
6. **Given** a supplier whose utilization is above 100%, **Then** the row marks it as over the limit.
7. **Given** the cutoff is not set, **Then** the screen says that supplier balances start at go-live and lists no supplier.
8. **Given** the cutoff is set and nothing is owed, **Then** the screen says there are no open payables.

---

### User Story 2 - Drill into one supplier's open orders and payments (Priority: P1)

From a row, the user opens the supplier's account. The header repeats the supplier's figures (owed, overdue, buckets, credit, net, limit, credit days, utilization, available credit, oldest order). The open orders follow, oldest due first. Each shows its date, folio, due date, days past due, bucket, confirmed receipts, total, deductions, applied and balance. Below them are the supplier's payments that still have something to apply, with their unapplied amounts.

**Why this priority**: Deciding what to pay needs the order-level detail, and every action in this feature starts here.

**Independent Test**: Open a seeded supplier with three open orders (one without a confirmed receipt) and one payment with credit. Check that orders appear oldest due first, that the order without a receipt shows no due date and sits in "current", that each order's total less deductions less applied equals its balance, that the balances add up to the header's owed, and that the payment's unapplied amount matches its view in Pagos a proveedores.

**Acceptance Scenarios**:

1. **Given** a row, **When** the user opens it, **Then** the supplier's account shows the header figures, the open orders oldest due first, and the payments that can be applied.
2. **Given** an open order, **Then** its row shows date, folio, due date, days past due (0 when not due), bucket, its confirmed receipts (facility code and serial), total, deductions, applied and balance, in the order's currency.
3. **Given** an order without a confirmed receipt, **Then** its due date reads "Sin recepción" and it shows 0 days past due in "current".
4. **Given** an order row, **When** the user opens it, **Then** the purchase order's detail opens for users with Read on purchase orders (20). Otherwise the folio is not a link.
5. **Given** a payment row, **When** the user opens it, **Then** the payment's view in Pagos a proveedores opens, for users with Read on SupplierPayment (21). Otherwise it is not a link.
6. **Given** a deep link to a supplier with nothing open, **Then** the account says there is nothing open for this supplier, and the statement actions stay available.

---

### User Story 3 - Apply a supplier payment to an open order (Priority: P2)

The company paid a supplier in advance, and the payment sits as credit. In the supplier's account, the user picks the order the payment covers and chooses "Aplicar pago". The dialog lists the supplier's payments with something left to apply, in the order's currency, each with its number, date, method and unapplied amount. The user picks one, keeps the proposed amount and confirms. The order's balance, the supplier's figures and the payment's credit all drop by that amount.

**Why this priority**: Applying from a payment and from the purchase order already exists (spec 082). This adds the same entry from the account view, where treasury works, matching Cuentas por cobrar.

**Independent Test**: In a supplier's account, apply part of a payment's credit to an order. Check that the order's balance, the supplier's owed and net, the totals, and the payment's credit all move by the same amount, and that an order brought to 0.01 or less leaves the list.

**Acceptance Scenarios**:

1. **Given** an open order, payments with credit in that order's currency, and a user with Update on 21, **When** they choose "Aplicar pago" on the order, **Then** a dialog lists those payments, each with its number, date, method and unapplied amount.
2. **Given** a payment is picked, **Then** the amount defaults to the smaller of the order's balance and the payment's unapplied amount. It can be lowered but not raised above either, and not set to 0 or less.
3. **Given** the user confirms, **When** the server accepts, **Then** the account, the summary totals and every open view of that payment or order show the new figures without a manual reload.
4. **Given** no payment in the order's currency has anything left to apply, or the user lacks Update on 21, **Then** "Aplicar pago" is not offered on that order.
5. **Given** the server refuses (order settled meanwhile, amount above the balance, payment used up or cancelled), **Then** a Spanish message says which rule failed and the account reloads.

---

### User Story 4 - Print or email the supplier's statement (Priority: P2)

A supplier asks to reconcile what the company owes them. From their account, the user chooses "Estado de cuenta" to view the statement PDF, then prints or downloads it. Or the user chooses "Enviar por correo", ticks the supplier's contacts that have an address, types another address, and sends.

**Why this priority**: The legacy system had no supplier statement at all. It ranks below the views because reconciling can be done from the screen for a while.

**Independent Test**: Open a supplier's statement and check that its owed, overdue, credit and net match the account header. Email it to one contact and one typed address. Check that the success message lists both recipients and the supplier's record shows the send.

**Acceptance Scenarios**:

1. **Given** a supplier's account and a user with Read on 19, **When** they choose "Estado de cuenta", **Then** the server's PDF opens in the app's document viewer, with print and download, named as the server names it.
2. **Given** "Enviar por correo", **When** the dialog opens, **Then** it lists the supplier's contacts that have an email address to tick (for users with Read on Suppliers), and a field to add typed addresses.
3. **Given** the dialog, **When** the recipients are none, more than 10 after removing duplicates, or include an invalid address, **Then** it refuses to send and says why.
4. **Given** a valid send, **When** the server accepts, **Then** a message lists the recipients and the time sent.
5. **Given** the server has no mailer configured, or the mail server refuses, **Then** a Spanish message says the email was not sent, and the dialog keeps the recipients for a retry.
6. **Given** the supplier has no contact with an address, or the user can't read Suppliers, **Then** the dialog says so and still allows typed addresses.

---

### Edge Cases

- **Cutoff not set** (every tenant before go-live): the summary is empty and says balances start at go-live. A deep link to a supplier's account shows nothing open, and the statement still opens.
- **Order confirmed before the cutoff**: it never appears, whatever its payments, because the server doesn't count it.
- **Several receipts on one order**: the first confirmed receipt dates it. If that receipt is cancelled, the server moves the date to the next confirmed one or removes it, and the screen shows whatever the server gives.
- **Supplier with no credit days**: an order is due on its first confirmed receipt's date.
- **Currencies**: every purchase order and supplier payment is in MXN (spec 032), so the summary, the drill-down and "Aplicar pago" all work in pesos. The screens still show each order's and payment's currency as the server gives it, and "Aplicar pago" offers only payments in the order's currency. That filter changes nothing today, and keeps the shared rule should other currencies arrive.
- **Order paid off by an application**: it leaves the account's open orders after refresh. If it was the supplier's last open order, the account says nothing is open and the supplier leaves the summary.
- **Supplier with credit but nothing owed**: the supplier doesn't appear in the summary. Their credit is visible in Pagos a proveedores.
- **Net below zero**: when credit exceeds owed, net shows as a negative amount, not as zero.
- **Legacy payments**: they carry no credit under spec 032 and are never offered in "Aplicar pago".
- **Deductions**: supplier returns aren't modelled, so deductions read 0 on every order. The column stays, matching Cuentas por cobrar and the statement.
- **Sort and paging**: changing a filter or sort goes back to the first page.

## Requirements *(mandatory)*

### Functional Requirements

**Navigation and rights**

- **FR-001**: The back office MUST offer a "Cuentas por pagar" destination in the Compras group, after Pagos a proveedores. It is shown only to users with Read on AccountsPayable (19) or administrators, and its address answers as not permitted to others.
- **FR-002**: The screens MUST be company-wide for every user who may open them. They MUST NOT offer a facility filter, show a facility column, or add a facility restriction the server doesn't have.
- **FR-003**: "Aplicar pago" MUST be shown only to users with Update on SupplierPayment (21). Statement view and email MUST need only Read on 19.

**Summary**

- **FR-004**: The summary MUST show totals for the current filter (owed, overdue, five aging buckets) and the balance cutoff date, then one row per supplier with: name, owed, overdue, the five buckets, net and utilization. The utilization cell's tooltip MUST give the available credit. Credit, credit limit, credit days, oldest order date and available credit MUST show in the supplier account's header (FR-008).
- **FR-005**: The summary MUST offer sort by owed (default), overdue, or oldest order, filters for supplier and overdue only, and paging. The supplier filter MUST be shown only to users with Read on Suppliers, and a supplier already in the address MUST still apply.
- **FR-006**: A supplier with no credit limit MUST show "Sin límite" for utilization and available credit. Utilization above 100% MUST be marked as over the limit.
- **FR-007**: When the cutoff is not set, the summary MUST say that supplier balances start at go-live instead of the empty-list message.

**Supplier account (drill-down)**

- **FR-008**: The account MUST show a header with the supplier's owed, overdue, five buckets, credit, net, credit limit, credit days, utilization, available credit and oldest order date, then the open orders, oldest due first, with date, folio, due date, days past due, bucket, confirmed receipts, currency, total, deductions, applied and balance.
- **FR-009**: An order without a confirmed receipt MUST read "Sin recepción" for its due date.
- **FR-010**: The account MUST list the supplier's payments that can be applied, each with its number, date, method, currency, amount and unapplied amount, linked to its view in Pagos a proveedores for users with Read on 21.
- **FR-011**: An order's folio MUST link to its purchase order detail only for users with Read on purchase orders (20). Otherwise it is plain text. Receipts MUST show as text (facility code and serial).

**Applying a payment**

- **FR-012**: Each open order MUST offer "Aplicar pago" (FR-003) when the account lists a payment in the order's currency with something left to apply. The dialog lists those payments, and the user picks one.
- **FR-013**: The amount MUST default to the smaller of the order's balance and the payment's unapplied amount. It MUST be refused, before sending, above either, at 0 or less, or with more than 2 decimals.
- **FR-014**: After a successful application, the account, the summary, and any open view of the payment or the purchase order MUST show the new figures without a manual reload.

**Statement**

- **FR-015**: The account MUST offer "Estado de cuenta", which shows the server's statement PDF in the app's document viewer with print and download.
- **FR-016**: The account MUST offer "Enviar por correo", with the supplier's contacts that have an address to tick (for users with Read on Suppliers; others type addresses only and are told why) plus typed addresses. It MUST refuse to send with no recipients, more than 10 after duplicates, or an invalid address. On success it MUST show the recipients and the time sent.

**Errors and messages**

- **FR-017**: Every server refusal MUST be shown as a Spanish message derived from its error code (constitution §III). This covers at least: amount above the order's balance, amounts above the payment's credit, order not confirmed or cancelled, order before the cutoff, cutoff not set, order of another supplier, payment cancelled, legacy payment, no mailer configured, and mail server refused. (There is no currency refusal on this side: every purchase order and supplier payment is in MXN, spec 032. Amended at planning, research R8.)
- **FR-018**: All amounts MUST be shown as the server gives them, formatted with the app's money format. The UI MUST NOT recompute balances, due dates, buckets, utilization or totals.

### Key Entities

- **Supplier payable (summary row)**: one supplier with an open order. Owed, overdue, aging buckets, oldest order, credit, net, credit limit, credit days, utilization, available credit.
- **Payables totals**: owed, overdue and aging buckets over every row in the current filter, plus the balance cutoff date (or none).
- **Open order (document)**: a confirmed purchase order with a balance. Date, folio, due date (or none without a receipt), days past due, bucket, confirmed receipts, currency, exchange rate, total, deductions, applied, balance.
- **Applicable payment**: a supplier payment with credit. Number, date, method, currency, amount, unapplied.
- **Statement**: the server's PDF of a supplier's account, and its email send (recipients, time sent).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For every supplier shown, the five buckets add up to owed, and owed less credit equals net, to the cent. The totals equal the sum of the rows under the same filter.
- **SC-002**: For every supplier shown, owed, credit and net equal that supplier's balance in Pagos a proveedores. For every open order, total less deductions less applied equals balance, and equals the balance in the purchase order's payments section.
- **SC-003**: A user can find a supplier's most overdue order and apply a payment's credit to it in under 1 minute from opening Cuentas por pagar.
- **SC-004**: A user can send a statement to a supplier's contact in under 30 seconds from the supplier's account.
- **SC-005**: The legacy action (Index, the supplier balance list) has an equivalent in the summary and drill-down. Aging, utilization, apply from the account, and the statement with email are new.
- **SC-006**: Every refusal in FR-017 shows a specific Spanish message. None shows a generic error or English text.
- **SC-007**: Users never see an action they lack the right for, and an action shown is never refused for lack of right.
- **SC-008**: Before go-live (cutoff not set), the screen never looks broken or merely empty: it always says why nothing is listed.

## Assumptions

- **Built on spec 083**: the summary, account, apply dialog, statement viewer and shared recipients dialog follow Cuentas por cobrar, with supplier wording and without the facility, sales agent and salesperson parts. Planning decides how much is shared versus mirrored.
- **Placement**: Cuentas por pagar sits in Compras, after Pagos a proveedores, the documents that move its balances (spec 082's placement rule).
- **Apply entry point**: the new entry is on the order row (pick a payment), as in 083. The payment-side "Aplicar" and the purchase order's "Aplicar saldo a favor" from spec 082 stay where they are and are not duplicated in the account.
- **Supplier filter**: the server filters by one supplier, not by a name search, so the filter is a supplier picker, shown only to users with Read on Suppliers (083's rule for its customer facet).
- **Receipts are text**: confirmed receipts show as facility code and serial, not as links, as 083 shows invoices.
- **Due date without receipt**: "Sin recepción" is the label for an order with no confirmed receipt. Its days past due and bucket are the server's (0, current).
- **No entry from the supplier record**: the supplier catalog record keeps only its "Ver pagos" link (spec 082) and gets no "Estado de cuenta" link here.
- **No export, no statement period**: as in 083. The analytics exports cover payables reporting, and the server decides the statement's content.
- **Credit limit not enforced**: utilization and "over the limit" are informational. Nothing blocks a purchase order or a payment.
- **Statement PDF typing**: the statement route is typed as JSON in the generated client, the same defect as on the customer side (mbe-api#364). Planning uses 083's workaround until it is fixed.
- **Placeholder credit limits**: some suppliers carry placeholder limits (one is $10.0B), so their utilization reads near 0 %. It's shown as the server gives it; cleaning up the limits isn't the UI's job.
- **Cutoff band when filtered**: when filters leave no supplier, the cutoff band stays above the no-match text, as 083 keeps its scope line.
- **Cutoff on the account**: the supplier account doesn't say "balances start at go-live", because its data doesn't include the cutoff. Its "no open orders" text is true either way. FR-007 covers the summary only.
- **Refresh**: "without a manual reload" is met by refreshing the affected data after each write in the same app session. Other users' changes appear on the next load.
- **Test data**: the dev tenant's cutoff may not be set (spec 082 found it unset). Live tests need a cutoff, confirmed orders with receipts at known dates in several buckets, one without a receipt, a supplier with a limit and one without, and a payment with credit. Planning checks the tenant and seeds or asks for what is missing. Setting the cutoff on a shared tenant is a company-wide change, so it is agreed before any live write test.
