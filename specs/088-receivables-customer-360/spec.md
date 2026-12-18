# Feature Specification: Receivables analytics and Cliente 360 (collection performance, past balances and one customer's picture)

**Feature Branch**: `088-receivables-customer-360`

**Created**: 2026-12-18

**Status**: Draft

**Input**:
- **Roadmap:** closes mictlanix/mbe-roadmap#97 ([UI] Reports: Customers, debt and collection). Part of mictlanix/mbe-ui#238 (the receivables part).
- **Builds on:**
  - spec 085 (analytics foundation, merged in mictlanix/mbe-ui#482);
  - spec 086 (Explorar and Reportes, merged in mictlanix/mbe-ui#485);
  - spec 087 (stock and kardex, merged in mictlanix/mbe-ui#487).
- **Extends:** spec 083's Cuentas por cobrar: the summary list and a customer's account.
- **Design:** the analytics canvas, repo copy `artifacts/analytics-canvas/`. Two artboards apply:
  - `Receivables.dc.html` (10 · Cuentas por cobrar con antigüedad y cobranza);
  - `Customer.dc.html` (4 · Cliente 360).

  The Reportes entries are in `Reports.dc.html`, and the notes in `canvas.json`. The artboards are drawn at desktop width only. The canvas stands in for the wireframes step.
- **API contract:** mbe-api specs 037 and 038:
  - the receivables measures and their dimensions `aging_bucket` and `due_bucket`;
  - the month-end rule for past balances;
  - DSO and CEI;
  - the detail kind `receivables` and its `overdue` flag;
  - the customer route and the `customer` export source.
- **Legacy scope:** mbe-api `docs/specs/11-reports.md`:
  - §33, customer debt;
  - §34, credit and collection;
  - §35, Customer 360.

  §8 (customer directory) is the Clientes list and its export, already built.
- **Plan:** `docs/reports-roadmap.md`, row 4.
- **Decisions carried over from 085–087 and mictlanix/mbe-ui#458:**
  - everything is fully usable at phone width;
  - each spec adds its own group to Reportes;
  - every figure comes from the server;
  - server gaps are requested from mbe-api, never filled in on the client.

## Context

Spec 083 gave the back office Cuentas por cobrar. It shows each customer's balance, overdue amount and aging (Al corriente, 1–30, 31–60, 61–90, 90+), credit use and agent, for today. A row opens the customer's account. Three questions from the legacy reports remain unanswered:
- **§33:** what the receivables were at the end of a past month;
- **§34:** how well the business collects: days of sales outstanding (DSO), the collection effectiveness index (CEI), how much fell due in a period and how much of it was collected;
- **§35:** one customer's whole picture: sales, returns, payments, margin, products bought, purchase frequency, balance and credit.

The server now answers all three:
- the receivables as of any month-end since January 2025, by customer, agent, branch and aging range;
- DSO, CEI, credit sales, collected on credit, due in the period and due collected, for any period from the first of a month to a month-end or today, with a comparison;
- the open credit orders behind any receivables figure;
- a customer's summary for a period.

The rules from 085–087 still hold:
- the server computes every figure, and the app never recomputes one;
- ratios arrive as fractions;
- receivables history starts at the end of January 2025, and 2025 month-ends may understate the balance, which the server notes;
- a branch-scoped user sees only their branch, as the server enforces.

## Clarifications

### Session 2026-12-18

- Q: Where does Cliente 360 live? → A: Its own screen, opened from Cuentas por cobrar's rows, the customer's account, the customer record (a "Ver análisis" link), Reportes and Explorar's customer rows. The customer record gains no tabs.
- Q: How does Cuentas por cobrar show the balance at a past month-end ("Saldo al")? → A: The list stays today's balance. The past month-end balance by customer and aging range is a Reportes entry that opens Explorar. A past-date option for the list is requested from mbe-api, and the list gains "Saldo al" in a later change once the server supports it.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See how well the business collects (Priority: P1)

A credit manager opens Cuentas por cobrar and sees, above the list, the collection performance for a period: DSO, CEI, what fell due, how much of it was collected, and the credit sales. Each figure shows its change against the previous period.

**Why this priority**: DSO and CEI are the collection report (§34). Nothing in the app answers "are we collecting better or worse" today.

**Independent Test**: as admin, choose the last three complete months, and compare the five figures and their changes with the server's response for the same period and branch.

**Acceptance Scenarios**:

1. **Given** a user with a receivables right, **When** Cuentas por cobrar opens, **Then** the screen's single KPI row shows the collection figures:
   - DSO (days) and CEI (percent) as tiles, and Vencía en el periodo, Cobrado de lo que vencía and Ventas a crédito in the row's paged group;
   - each figure for the chosen period, with its change against the previous period as the server sends it.
2. **Given** the period choice, **When** it is opened, **Then** it offers only periods the server accepts: a month, this month to today, or the last 3, 6 or 12 complete months.
3. **Given** a period with no credit sales, **When** it loads, **Then** DSO reads "—" (the server has no value). No zero or error is shown.
4. **Given** a branch-scoped user, **When** the collection figures load, **Then** they are their branch's, as the server scopes them.

---

### User Story 2 - Open the orders behind an aging figure (Priority: P1)

From Cuentas por cobrar, a user taps a customer's 31–60 amount and sees the open credit orders that make it up, with their due dates and days past due.

**Why this priority**: the legacy report drilled into the orders, and collection calls start from them.

**Independent Test**: tap one customer's aging cell and compare the list's total with the cell.

**Acceptance Scenarios**:

1. **Given** a user who can read sales orders, **When** they tap an aging amount or the Vencido amount of a customer, **Then** that customer's open credit orders in that range open. Their total equals the cell.
2. **Given** a user without the sales-orders right, **When** they see the same amounts, **Then** they aren't tappable, and the row still opens the customer's account as today.
3. **Given** the drill-down, **When** it shows orders, **Then** each row has its folio, date, branch, salesperson, balance, due date, days past due and range, all from the server.

---

### User Story 3 - See one customer's whole picture (Priority: P1)

A salesperson or credit manager opens Cliente 360 for a customer. They see the customer's sales, returns, payments and margin for a period, the last purchase and how often they buy, the products they buy most, their returns, and their balance, aging and credit use.

**Why this priority**: Customer 360 (§35) is the report used before a sales call or a credit decision.

**Independent Test**: open Cliente 360 for a customer with sales and debt, and compare each section with the server's customer response for the same period.

**Acceptance Scenarios**:

1. **Given** a customer, **When** Cliente 360 opens, **Then** it shows, for the chosen period (default: the last 12 months), cards for:
   - Ventas netas, with its change against the previous period;
   - Devoluciones;
   - Pagos recibidos, only with the payments right;
   - Margen, only with the cost privilege;
   - Última compra and Pedidos por mes.
2. **Given** the section "Productos más comprados", **When** it loads, **Then** it lists the server's top 10 products by net sales, with an "Otros" row.
3. **Given** the section "Antigüedad del saldo", **When** it loads, **Then** it shows today's balance split into Al corriente, 1–30, 31–60, 61–90 and Más de 90, labelled as today's whatever period is chosen. Each range opens its orders for a user who can read sales orders.
4. **Given** the "Crédito" panel, **When** it loads, **Then** it shows the balance, the credit limit, the credit use and the overdue amount as the server sends them, with a link to the customer's account in Cuentas por cobrar.
5. **Given** a user with the refunds right, **When** the "Devoluciones" section loads, **Then** it lists the customer's refunds in the period: folio, date and amount. Each opens its refund.
6. **Given** a user with only some of the rights, **When** Cliente 360 opens, **Then** the sections the server left out are absent, not empty or zero.
7. **Given** a customer with no sales in the period, **When** it opens, **Then** the sales cards read zero as the server sends them, and the other sections still show.

---

### User Story 4 - See the receivables at a past month-end (Priority: P2)

An accountant needs the receivables by customer and aging range at the end of a past month, to reconcile a closing.

**Why this priority**: month-end closings need it (§33), but less often than today's balance.

**Independent Test**: open Reportes › Cartera al cierre de mes, choose a past month-end, and compare each customer's ranges with the server's figures for that month-end.

**Acceptance Scenarios**:

1. **Given** a past month-end from January 2025 on, **When** it is chosen, **Then** each customer's balance and aging ranges at that month-end are shown, as the server read them, in Explorar, opened from Reportes › Cartera al cierre de mes. Cuentas por cobrar's list stays today's balance.
2. **Given** a date that isn't a month-end, **When** it is chosen, **Then** the server's previous month-end is used, and the screen shows the date actually used.
3. **Given** a month-end in 2025, **When** it is shown, **Then** a note says those balances may be understated, as the server warns.
4. **Given** a month-end before January 2025, **When** it is chosen, **Then** the history message shows with the earliest month-end.

---

### User Story 5 - Find receivables reports in Reportes (Priority: P2)

A user opens Reportes and finds a "Clientes y cobranza" group:
- Cartera por antigüedad;
- Desempeño de cobranza (DSO, CEI);
- Cartera al cierre de mes;
- Ventas a crédito y cobranza por mes;
- Cliente 360.

Each opens set up.

**Why this priority**: Reportes is where 086 and 087 put the ready-made reports; this group finishes #97 there.

**Independent Test**: as admin, open each entry and check it lands on its target already set up.

**Acceptance Scenarios**:

1. **Given** a user with a receivables right, **When** Reportes opens, **Then** "Clientes y cobranza" lists the entries the user can open.
2. **Given** Cartera por antigüedad, **When** it is opened, **Then** Cuentas por cobrar opens.
3. **Given** Desempeño de cobranza, **When** it is opened, **Then** Cuentas por cobrar opens; the collection figures are in its KPI row.
4. **Given** Ventas a crédito y cobranza por mes, **When** it is opened, **Then** Explorar opens with credit sales, collected on credit, DSO and CEI by month over the last 12 complete months.
5. **Given** Cliente 360, **When** it is opened, **Then** the user picks a customer, then Cliente 360 opens.

---

### User Story 6 - Open the documents behind receivables figures in Explorar (Priority: P2)

In Explorar, a user taps a receivables figure (balance, current or overdue, by customer, agent, branch or aging range) and sees the open credit orders behind it.

**Why this priority**: 086 left receivables measures inert, because their list comes with this spec.

**Independent Test**: in Explorar, build "Cartera vencida por agente", tap a cell, and compare the list's total with the cell.

**Acceptance Scenarios**:

1. **Given** a balance, current or overdue cell, **When** a user who can read sales orders taps it, **Then** the open credit orders for that row's filters and date open, and their total equals the cell.
2. **Given** a flow figure (credit sales, collected, due, DSO, CEI), **When** it is shown, **Then** it isn't tappable: the server has no list that adds up to it.
3. **Given** a customer row, **When** the user taps the customer's name, **Then** that customer's Cliente 360 opens.

---

### User Story 7 - Use all of it on a phone (Priority: P2)

A salesperson checks a customer's Cliente 360 or the collection figures on a phone before a visit.

**Why this priority**: decided for every analytics screen in mictlanix/mbe-ui#458.

**Independent Test**: repeat stories 1, 2 and 3 at phone width and the largest text size, with no zooming and no sideways page scrolling.

**Acceptance Scenarios**:

1. **Given** phone width, **When** Cuentas por cobrar opens, **Then** the five collection figures join the compact figure strip after the aging figures and wrap with it, and the list behaves as in 083.
2. **Given** phone width, **When** Cliente 360 opens, **Then** its sections stack in one column, and the credit panel comes after the cards.
3. **Given** the largest text size, **When** either screen is open, **Then** no text is clipped.

---

### Edge Cases

- **Branch-scoped user:**
  - Every figure is their branch's, as the server forces it.
  - A branch the user can't see is never offered. If an address names one, the localized refusal shows.
  - The credit limit and credit use in Cliente 360 are the customer's, company-wide, as the server sends them. A note explains why they can sit beside a branch-only balance.
- **No receivables right:**
  - The collection figures are absent from Cuentas por cobrar (the list itself keeps 083's rights).
  - The Clientes y cobranza reports are absent, except Cliente 360 for a user with the sales analytics right and the Customers right (read).
- **No sales-orders right:** aging and overdue amounts aren't tappable anywhere.
- **Customer not found:** Cliente 360 shows the not-found message for its code.
- **Credit sales of zero:** DSO reads "—", and CEI shows as the server sends it.
- **Period refused:** a period the server refuses (not from the 1st to a month-end or today) is never offered. If an address names one, the localized refusal shows.
- **2025 month-ends:** a note says the balances may be understated.
- **Ranges with no balance:** they read zero or are absent, as the server sends them. The order of the ranges is always Al corriente, 1–30, 31–60, 61–90, 90+, whatever order the server returns them in.
- **Agent "(sin agente)":** a row without an agent is labelled "Sin agente", and its drill-down isn't offered when the server gives it no value to filter by.
- **Server refusals:** they show the localized message for their code, never the server's text.

## Requirements *(mandatory)*

### Functional Requirements

**Cuentas por cobrar**

- **FR-001**: Cuentas por cobrar MUST show the collection figures in its single KPI row, only for users with a receivables right: DSO and CEI as tiles with the server's change against the previous period, and Vencía en el periodo, Cobrado de lo que vencía and Ventas a crédito in the row's paged group, beside Al corriente and the aging ranges.
- **FR-002**: The collection period MUST be a facet in the filter panel and MUST offer only periods the server accepts:
  - a single complete month, among the last 12;
  - this month to today;
  - the last 3, 6 or 12 complete months.

  The default is the last complete month, and the choice MUST live in the address.
- **FR-003**: The collection figures MUST show "—" for a figure the server sends without a value, and MUST NOT compute one.
- **FR-004**: A customer's aging amounts and overdue amount MUST open that customer's open credit orders in that range (or overdue) when the user can read sales orders. The row MUST still open the account as today.
- **FR-005**: Cuentas por cobrar MUST offer Exportar… with the open credit orders behind the list as shown (branch, agent, overdue), through 085's export, for users who can read sales orders.
- **FR-006**: Each row MUST offer Cliente 360 for its customer, when the user can open Cliente 360.
- **FR-007**: The receivables at a past month-end MUST be available by customer and aging range. They MUST be shown in Explorar, opened from Reportes › Cartera al cierre de mes, with the server's month-end rule, the date actually used, the 2025 note and the history limit. Cuentas por cobrar's list MUST stay today's balance until mbe-api offers a past date for it, which this spec requests.

**Cliente 360**

- **FR-008**: Cliente 360 MUST show one customer's figures for a chosen period (default: the last 12 months):
  - Ventas netas with its change, Devoluciones, Pagos recibidos and Margen;
  - Última compra and Pedidos por mes;
  - Productos más comprados (top 10 and Otros);
  - Antigüedad del saldo (today);
  - the Crédito panel.

  Every figure is the server's, and every section the server leaves out is absent.
- **FR-009**: Cliente 360's aging MUST be labelled as today's balance, whatever period is chosen, because the server reads it for today.
- **FR-010**: Cliente 360 MUST list the customer's refunds in the period when the user can read refunds, each opening its refund.
- **FR-011**: Cliente 360's header MUST show the customer's name. When the user can read customers, it MUST also show the code and the credit days.
- **FR-012**: Cliente 360 MUST offer a branch choice for users who see more than one branch, and Exportar… through 085's export with the customer source.
- **FR-013**: Cliente 360 MUST be reachable from:
  - Cuentas por cobrar's rows;
  - the customer's account;
  - Reportes;
  - Explorar customer rows;
  - the customer record, through a "Ver análisis" link shown only to users who can open Cliente 360.

  Cliente 360 MUST be its own screen. The customer record MUST NOT gain tabs.

**Reportes and Explorar**

- **FR-014**: Reportes MUST gain a "Clientes y cobranza" group:
  - Cartera por antigüedad;
  - Desempeño de cobranza (DSO, CEI);
  - Cartera al cierre de mes;
  - Ventas a crédito y cobranza por mes;
  - Cliente 360.

  Each MUST be listed only when the user can open its target.
- **FR-015**: Each report MUST open its target already set up. Cliente 360 asks for the customer first.
- **FR-016**: In Explorar and its drill-down, receivable balance, current and overdue cells MUST become tappable into the server's open credit orders whenever the user can read sales orders. Flow figures MUST stay inert.
- **FR-017**: Explorar MUST order aging ranges as Al corriente, 1–30, 31–60, 61–90, 90+ (and due ranges as Vencido, 1–7, 8–30, 31–60, 60+), and label them in Spanish, as for the other dimensions.

**Rights, figures and layout**

- **FR-018**: Rights:
  - Cuentas por cobrar MUST keep 083's rights.
  - The collection figures and the receivables reports MUST need a receivables right (18 or 46).
  - Opening orders MUST need the sales-orders right (7), and refunds the refunds right (22).
  - Cliente 360 MUST need the sales or receivables analytics right. Its Reportes entry also needs the Customers right (read), because it asks for a customer first.
  - A missing right MUST make its control or section absent, not disabled.
- **FR-019**: Every figure MUST come from the server, formatted by its unit. The app MUST NOT add, subtract or derive a figure, and MUST NOT reorder the server's numbers into new totals.
- **FR-020**: A date before the receivables history MUST show the history message with the earliest month-end. Server refusals MUST show the localized message for their code.
- **FR-021**: Every screen in this spec MUST be fully usable at phone width and at the largest text size, without sideways page scrolling.
- **FR-022**: Guardar vista and scheduled sends MUST NOT appear (spec 8).
- **FR-023**: Where the canvas shows something the server doesn't send, this spec MUST leave it out and request it from mbe-api, never compute it. Today that is:
  - a past-date balance on the receivables list;
  - units in a customer's top products;
  - purchase frequency in days;
  - a past-date balance in Cliente 360.

### Key Entities

- **Collection performance:** the server's DSO, CEI, due in period, due collected and credit sales for a period and branch, with their previous-period values and changes.
- **Receivables at a date:** the server's balance, current and overdue by customer and aging range, at today or a past month-end, with the date actually used.
- **Open credit order** (drill-down row): folio, date, branch, customer, salesperson, balance, due date, days past due, aging range and due range.
- **Customer 360:** the server's summary of one customer for a period:
  - sales, refunds, collected and margin;
  - last purchase and orders per month;
  - top products;
  - today's balance by aging range;
  - credit limit and use.
- **Receivables report:** a ready-made entry in Reportes that opens Cuentas por cobrar, Explorar or Cliente 360 already set up.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For 100% of a checked sample, every collection figure, the drill-downs and Cliente 360 equals the server's figure for the same choices.
- **SC-002**: The sum of the orders opened from any aging or overdue amount equals that amount in 100% of a checked sample.
- **SC-003**: A customer's Cliente 360 is reachable in one tap from Cuentas por cobrar and in two taps plus the customer choice from Reportes.
- **SC-004**: A user without a right never sees a figure, section or control that needs it, and never sees a zero in its place.
- **SC-005**: A past month-end's receivables by customer and aging range can be read without leaving the app and without any calculation by the user.
- **SC-006**: At phone width and the largest text size, every story's independent test can be done without zooming or sideways page scrolling.

## Assumptions

- **The aging columns already exist.** The canvas marks 1–30 … 90+ as new, but spec 083 already shows them. They stay as 083 built them. Vencido and Neto stay too, though the canvas leaves them out.
- **Collection periods:** DSO and CEI need a period from the 1st of a month to a month-end or today, so the period choice offers only those. "Este trimestre" from the canvas becomes "Últimos 3 meses" (complete months), because a calendar quarter in progress would end on a date the server refuses unless it is today.
- **Pedidos por mes, not "cada N días":** the server sends orders per month over the last 12 months. The canvas's "Frecuencia: cada 4.2 días" would need the client to derive days from it, so the card shows the server's figure. Days are requested.
- **Cliente 360's balance is today's:** the server reads it for today whatever the period, so it is labelled as today's. The canvas note about a past date's balance is requested from mbe-api.
- **Top products without units:** the server sends net sales only. Units are requested.
- **Refunds in Cliente 360** come from the refunds list for that customer and period, so they need the refunds right.
- **Customer code and credit days** come from the customer record, so they need the Customers right. Without it the header shows the name only.
- **Export:**
  - Cuentas por cobrar exports the open credit orders behind the list (the receivables detail), which needs the sales-orders right.
  - Cliente 360 exports through the server's customer export.
- **Drill-down rights:** the server's list of open credit orders needs the sales-orders right on top of the receivables right. Users with receivables but not sales orders see the figures without the tap.
- **Data oddities on the test tenant:** a customer with an absurd credit limit, and an agent-less row. These are shown as sent and noted for mbe-api, not filtered on the client.
- **Out of scope:**
  - Guardar vista and scheduled sends (spec 8);
  - the payments summary and CSV downloads (spec 5);
  - commissions (spec 6);
  - fiscal and purchases (spec 7);
  - statement printing and emailing, which 083 already has.
