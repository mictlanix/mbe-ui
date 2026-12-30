# Feature Specification: Payments analytics and CSV downloads (Pagos summary by payment method, salesperson filter and the Descargas CSV screen)

**Feature Branch**: `089-payments-csv-downloads`

**Created**: 2026-12-18

**Status**: Draft

**Input**:
- **Roadmap:** closes mictlanix/mbe-roadmap#99 ([UI] Reports: Received payments) and mictlanix/mbe-roadmap#105 ([UI] Reports: CSV downloads). Part of mictlanix/mbe-ui#233 (the exports part).
- **Builds on:**
  - spec 085 (analytics foundation, merged in mictlanix/mbe-ui#482): the drill-down, Exportar… and the session's export jobs;
  - spec 086 (Explorar and Reportes, merged in mictlanix/mbe-ui#485);
  - spec 087 (stock and kardex, merged in mictlanix/mbe-ui#487);
  - spec 088 (receivables and Cliente 360, merged in mictlanix/mbe-ui#490).
- **Extends:** specs 054 and 055's Pagos, the customer payments list.
- **Design:** the analytics canvas, repo copy `artifacts/analytics-canvas/`. Two artboards apply:
  - `Payments.dc.html` (13 · Pagos, extendida con resumen);
  - `Downloads.dc.html` (14 · Descargas CSV).

  The Reportes entries are in `Reports.dc.html` (groups "Pagos recibidos" and "Descargas"), and the notes in `canvas.json`. The artboards are drawn at desktop width only. The canvas stands in for the wireframes step.
- **API contract:** mbe-api specs 037 and 038:
  - the payments family (privileges 33 and 109) and its measures: collected, payments, refunds paid out, store credit issued;
  - what a payment measure can be grouped and filtered by: date, branch, cash session, customer, customer type, salesperson (the cash session's cashier) and payment method;
  - the detail kind `payments` and its flags `collected`, `paid_out`, `store_credit`;
  - exports: small ones ready at once, large ones (over 10,000 rows) prepared in the background and kept 24 hours for their owner only;
  - privilege 113 for a bulk export of the `lines` or `payments` detail over more than one day without other filters.
- **Legacy scope:** mbe-api `docs/specs/11-reports.md`:
  - §1, received payments (filters: branch, dates, payment method, customer, salesperson, cash session);
  - §36, received payments summary (count and total by payment method and branch);
  - §38, CSV downloads (sales, purchases and payments for a date range).
- **Plan:** `docs/reports-roadmap.md`, row 5.
- **Decisions carried over from 085–088 and mictlanix/mbe-ui#458:**
  - everything is fully usable at phone width;
  - each spec adds its own group to Reportes;
  - every figure comes from the server;
  - server gaps are requested from mbe-api, never filled in on the client;
  - list screens have one KPI row, with breakdowns in one paged group.

## Context

Specs 054 and 055 gave the back office Pagos: every customer payment of the user's branch (or, for a Payments Editor reader, of every branch), with filters for date, customer, payment method, verification and cash session, newest first. It has no default date range and no totals. Two legacy reports remain unanswered:
- **§1 and §36:** how much was received in a period, by payment method and by branch, and for which salesperson;
- **§38:** the bulk CSV files that accounting and BI tools load: sales with their lines, purchases with their lines, and payments, for a date range.

The server answers most of both:
- collected, the number of payments, refunds paid out and store credit issued, for any period, by payment method, branch, cash session, customer or salesperson;
- the payments behind any of those figures;
- CSV, XLSX or PDF exports of any detail list, small ones at once and large ones in the background.

What the canvas draws and the server does not yet offer is in the Assumptions and is requested from mbe-api during research, as 086–088 did.

The rules from 085–088 still hold:
- the server computes every figure, and the app never recomputes one;
- money arrives as decimal strings;
- a branch-scoped user sees only their branch, as the server enforces.

## Clarifications

### Session 2026-12-18

- Q: Which of the list's filters does the Pagos summary follow, and what does it show with no date range? → A: Every filter the server can apply (period, branch scope, customer, payment method, cash session, salesperson). A caption names any active list filter it doesn't apply (Verificación, the search box). With no date range, the KPI row and breakdown are replaced by "Elige un periodo para ver el resumen"; the list keeps no default range.
- Q: How does the list filter by salesperson before the payments list route supports it? → A: A `salesperson` filter on the customer payments list is requested from mbe-api. Vendedor ships in this spec if the server delivers it before implementation; otherwise it moves to a follow-up and #99 closes without it. The list never switches to another data source.
- Q: Whose exports does Exportaciones recientes list, and since when? → A: The exports this session started (085's tracker) for now. A list of the caller's own exports is requested from mbe-api, and Exportaciones recientes switches to it when it ships.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See what was received, by payment method (Priority: P1)

A store manager opens Pagos, chooses last week, and sees at the top how many payments came in, how much was collected and how much was paid back in refunds. Below, one paged group shows the collected amount and count for each payment method (Efectivo, Transferencia, Tarjeta, …), and they can switch it to show each branch instead.

**Why this priority**: the received payments summary (§36) is the report a cashier supervisor checks every day against the cash cuts. Pagos shows no totals today.

**Independent Test**: as admin, choose one closed day and compare each payment method's figure with the server's answer for the same day and branch, and with that day's cash cuts.

**Acceptance Scenarios**:

1. **Given** a user with the payments analytics right and a chosen period, **When** Pagos loads, **Then** the KPI row shows Pagos (count), Cobrado and Reembolsos pagados for that period, as the server sends them.
2. **Given** the same, **When** they look at the breakdown, **Then** one paged group shows, for each payment method with payments, its count and collected amount, the largest amount first (#619), with "Otros" or "Sin valor" as the server labels them.
3. **Given** a summary that can span branches (the all-branches scope, for an admin or a holder of 101), **When** they choose "Resumen por: Sucursal" in the filter panel, **Then** the group shows each branch's count and collected amount instead, and the choice stays in the address.
4. **Given** the list's other filters (branch scope, customer, payment method, cash session, salesperson), **When** any changes, **Then** the KPI row and breakdown follow it (salesperson only once Vendedor ships); a caption names any active list filter the summary doesn't apply (Verificación, the search box)
6. **Given** no date range on the list, **When** Pagos loads, **Then** the KPI row and breakdown are replaced by "Elige un periodo para ver el resumen", and the list shows every payment as today.
5. **Given** a user without the payments analytics right, **When** they open Pagos, **Then** the KPI row and breakdown are absent and the list works as today.

---

### User Story 2 - Open the payments behind a figure (Priority: P1)

The supervisor sees that Transferencia collected more than expected and taps it. The drill-down opens with that period's collected transfers, and its total matches the figure they tapped.

**Why this priority**: a summary nobody can check is not trusted. The drill-down is how 085–088 back every figure.

**Independent Test**: tap a payment method's figure and compare the drill-down's total with it.

**Acceptance Scenarios**:

1. **Given** the breakdown, **When** the user taps a payment method's or a branch's collected amount, **Then** the drill-down opens with the collected payments of that method or branch, under the same period and filters, and its total equals the figure.
2. **Given** the KPI row, **When** they tap Cobrado or Reembolsos pagados, **Then** the drill-down opens with the collected payments or the refunds paid out behind it.
3. **Given** a drill-down row, **When** they tap it, **Then** the payment (or refund) opens in its existing screen.
4. **Given** a user who cannot read payments, **When** they see the figures, **Then** the figures are not tappable.
5. **Given** a figure of zero, **When** it shows, **Then** it is not tappable.
6. **Given** Explorar showing a payments measure (Cobrado, Pagos, Reembolsos pagados, Saldo a favor emitido), **When** a user who can read payments taps a cell, **Then** the drill-down opens with the payments behind it under the cell's keys, and its total equals the cell (FR-021).

---

### User Story 3 - Filter payments by salesperson (Priority: P1, deferred)

A sales manager wants Juan's payments for the month. They open the filter panel, choose Juan under Vendedor, and the list, the totals and the breakdown all narrow to him.

**Why this priority**: the legacy report filtered by salesperson (§1), and the canvas marks Vendedor as new.

**Independent Test**: filter by one salesperson and compare the list's payments with the server's payments for that salesperson and period.

**Acceptance Scenarios**:

1. **Given** the filter panel, **When** the user chooses a salesperson, **Then** the list shows only that salesperson's payments, and the choice shows as a filter chip and lives in the address, once the server's payments list accepts a salesperson filter (requested from mbe-api); until then Vendedor is absent.
2. **Given** a salesperson chosen, **When** the summary shows, **Then** it covers only that salesperson's payments.
3. **Given** the chip, **When** the user clears it, **Then** the list returns to every salesperson.

---

### User Story 4 - Export the payments as shown (Priority: P2)

The supervisor needs last month's payments in a spreadsheet. They choose Exportar…, pick CSV or Excel, and get the payments matching the list's filters.

**Why this priority**: every analytics screen offers Exportar… (085); Pagos is the one accounting asks for most.

**Independent Test**: export a filtered month and compare the file's rows and total with the drill-down for the same filters.

**Acceptance Scenarios**:

1. **Given** Pagos with filters, **When** the user chooses Exportar…, **Then** 085's export dialog opens with the payments matching those filters as the source.
2. **Given** an export of over 10,000 rows, **When** it starts, **Then** it is prepared in the background, the user is told so, and it appears in Descargas CSV's recent exports.
3. **Given** an export the server refuses (for example a bulk export without the CSV download right), **When** it is refused, **Then** the localized message for the server's code shows.

---

### User Story 5 - Download sales, payments and purchases as CSV (Priority: P1)

The accountant opens Análisis › Descargas CSV, chooses November and every branch, and downloads the Ventas file (orders and their lines), the Pagos file and the Compras file (purchase orders and their lines). The Ventas file is large, so it is prepared in the background and shows in Exportaciones recientes, where they download it when it is ready.

**Why this priority**: §38 is the bridge to accounting and BI. Without it the data leaves only through screen exports.

**Independent Test**: as a user with the CSV download right, download each file for one month and compare its row count and total with the matching drill-down or list.

**Acceptance Scenarios**:

1. **Given** a user with the CSV download right, **When** they open Análisis, **Then** Descargas CSV is in its menu; without the right it is absent, and an address to it shows the no-access state.
2. **Given** Descargas CSV, **When** it opens, **Then** it shows Desde, Hasta and Sucursal once, and one card per file (Ventas, Pagos, Compras) with what the file holds and a Descargar CSV button.
3. **Given** a card the user lacks the underlying right for (sales orders for Ventas, payments for Pagos, purchase orders for Compras), **When** the screen shows, **Then** that card is absent.
4. **Given** a file of at most 10,000 rows, **When** they choose Descargar CSV, **Then** the file downloads at once.
5. **Given** a larger file, **When** they choose Descargar CSV, **Then** they are told it is being prepared, and it appears under Exportaciones recientes with its status.
6. **Given** Exportaciones recientes, **When** it shows, **Then** each export reads its file name, rows, status (Preparando, Listo, Vencido or Falló) and available-until time, with Descargar when ready and Repetir when expired or failed; the list holds the exports this session started until the server offers a list of the caller's exports.
7. **Given** a branch-scoped user, **When** they open Descargas CSV, **Then** Sucursal is their branch and cannot be changed.

---

### User Story 6 - Find the payments reports in Reportes (Priority: P2)

A user opens Reportes and finds a Pagos recibidos group (Pagos recibidos; Resumen por forma de pago y sucursal) and a Descargas group (Ventas, pagos y compras en CSV), each opening its target already set up.

**Why this priority**: Reportes is where 086–088 put every ready-made report; these two groups finish #99 and #105 there.

**Independent Test**: as admin, open each entry and check it lands on its target already set up.

**Acceptance Scenarios**:

1. **Given** Reportes, **When** the user opens Pagos recibidos, **Then** Pagos opens for the last complete month.
2. **Given** Reportes, **When** they open Resumen por forma de pago y sucursal, **Then** Explorar opens with Cobrado and Pagos by payment method and branch for the last complete month (changed by #621: it opened the same view as Pagos recibidos).
3. **Given** Reportes, **When** they open Ventas, pagos y compras en CSV, **Then** Descargas CSV opens.
4. **Given** a user without an entry's rights, **When** Reportes shows, **Then** that entry is absent, and a group with no entries is absent.

---

### User Story 7 - Use all of it on a phone (Priority: P2)

A branch manager checks the day's collection on their phone: the totals, the payment methods, and a tap into the transfers.

**Why this priority**: decided for every analytics screen in mictlanix/mbe-ui#458.

**Independent Test**: repeat stories 1, 2 and 5 at phone width and the largest text size, with no zooming and no sideways page scrolling.

**Acceptance Scenarios**:

1. **Given** a phone, **When** Pagos opens with a period, **Then** the KPI row and the paged breakdown fit the width, and the list stays usable below them in one vertical scroll.
2. **Given** a phone, **When** Descargas CSV opens, **Then** the dates and branch, the file cards and the recent exports stack in one column, and every action is reachable.

---

### Edge Cases

- **Branch-scoped user:** every figure and file is their branch's, as the server forces it. A branch the user can't see is never offered. If an address names one, the localized refusal shows.
- **All-branches scope (Payments Editor reader):** the summary covers every branch for an admin or a holder of 101, and "Resumen por: Sucursal" is offered. Without 101 the server limits the summary to their branch, and the caption says "Solo tu sucursal".
- **No payments analytics right:** the KPI row, breakdown, drill-down and Exportar… are absent from Pagos; the list keeps 054's rights. The Pagos recibidos reports are absent unless the user can open Pagos, in which case Pagos recibidos opens the list without the summary.
- **No CSV download right:** Descargas CSV and the Descargas group are absent. Exportar… on Pagos still works for filtered exports; an unfiltered export of more than one day is refused by the server with its localized message.
- **A breakdown row with the server's "none" value** (no payment method, no branch): labelled "Sin valor" and not tappable. Grouping by salesperson or cash session ("Sin vendedor", "Sin sesión de caja") is deferred with Vendedor (FR-005).
- **Store credit:** payments applied from store credit are not collected money; the server leaves them out of Cobrado. Pagos's list still shows them, so the list's row count can exceed the Pagos figure; a caption under the KPI row says the summary counts money received, as the cash cut does.
- **Empty period:** the KPI row reads zero and the breakdown shows its empty state.
- **Export expired or removed:** a recent export past its time reads Vencido and offers Repetir, which starts the same export again.
- **Export failed:** reads Falló with Repetir.
- **Date range refused:** a range the server refuses (end before start, before history) is never offered; if an address names one, the localized refusal shows.
- **Server refusals:** they show the localized message for their code, never the server's text.

## Requirements *(mandatory)*

### Functional Requirements

**Pagos**

- **FR-001**: Pagos MUST show, for users with the payments analytics right, a single KPI row with Pagos (count), Cobrado and Reembolsos pagados for the list's period, as the server sends them, with no figure computed on the client.
- **FR-002**: Below the KPI row, Pagos MUST show one paged breakdown group with each payment method's count and collected amount. A filter-panel facet "Resumen por" (Forma de pago, Sucursal) MUST switch it to each branch's, offered only when the summary can span branches; the choice MUST live in the address.
- **FR-003**: The KPI row and the breakdown MUST follow every list filter the server can apply (period, branch scope, customer, payment method, cash session; salesperson too once Vendedor ships, FR-005) and MUST name, in a caption, any active list filter they don't apply (Verificación, the search box). With no date range they MUST be replaced by "Elige un periodo para ver el resumen"; the list keeps no default range.
- **FR-004**: The collected figures and Reembolsos pagados MUST open the drill-down with the payments behind them (collected or paid out), under the same period and filters, when the user can read payments, and MUST NOT be tappable when zero.
- **FR-005**: The filter panel MUST gain Vendedor (the salesperson the server assigns to a payment: the cash session's cashier), shown as a chip and kept in the address, with the list, KPI row and breakdown following it, **once the payments list accepts a salesperson filter**, requested from mbe-api. If the server lacks it at task time, Vendedor is left out of this spec and moves to a follow-up. The list MUST NOT switch to another data source.
- **FR-006**: Pagos MUST offer Exportar… with the payments matching the list's filters as the source, through 085's export, for users with the payments analytics right and payments read. It MUST be offered only with a date range and only when every active list filter can be applied to the file (no Verificación, no search), so the file never holds rows the list hides.
- **FR-007**: The summary MUST state that it counts money received (net of change, without store credit), as the cash cut does, so a gap with the list's row count is explained.

**Descargas CSV**

- **FR-008**: The Análisis group MUST gain Descargas CSV for users with the CSV download right (113); without it the entry is absent and its address shows the no-access state.
- **FR-009**: Descargas CSV MUST offer one date range (Desde, Hasta) and one branch for all its files, defaulting to the last complete month and, for a branch-scoped user, their own branch, fixed.
- **FR-010**: Descargas CSV MUST offer three files, each shown only when the user holds its underlying rights:
  - **Ventas:** confirmed orders and their lines (folio, confirmation date, customer, salesperson, product, quantity, price, discount, taxes);
  - **Pagos:** customer payments (folio, date, customer, payment method, reference, amount, cash session, verified);
  - **Compras:** confirmed purchase orders and their lines (supplier, product, quantity ordered and received, price before taxes).

  These columns are the target. Each file's columns are whatever the server's export holds, and each card describes the file as the server produces it today; the missing columns are requested from mbe-api. The app MUST NOT build or reshape a file.
- **FR-011**: A file of at most 10,000 rows MUST download at once; a larger one MUST be prepared in the background, with the user told so, and MUST appear under Exportaciones recientes.
- **FR-012**: Exportaciones recientes MUST list exports with file name, rows, status (Preparando, Listo, Vencido, Falló) and available-until time, offering Descargar when ready and Repetir when expired or failed. Until mbe-api offers a list of the caller's exports (requested), it MUST hold the exports this session started, and switch to the server's list once it exists. It MUST say that files are kept 24 hours and only for their owner.

**Reportes**

- **FR-013**: Reportes MUST gain a Pagos recibidos group (Pagos recibidos; Resumen por forma de pago y sucursal), each for the last complete month: the first opens Pagos, the second Explorar by payment method and branch (#621).
- **FR-014**: Reportes MUST gain a Descargas group with Ventas, pagos y compras en CSV, opening Descargas CSV.
- **FR-015**: Each entry MUST be absent for a user without its target's rights, and a group with no entries MUST be absent.

**Rights, figures and layout**

- **FR-016**: Rights MUST mean absent, not disabled: the summary, drill-down and Exportar… need the payments analytics right (33 or 109), the drill-down rows also need payments read, and Descargas CSV needs 113 plus each file's own rights, as the server requires them.
- **FR-017**: Every figure MUST come from the server: amounts as the server's decimal strings, formatted for display only; counts as sent.
- **FR-018**: Server refusals MUST show the localized message for their code.
- **FR-019**: Pagos and Descargas CSV MUST be fully usable at phone width and the largest text size, each in one vertical scroll, following the one-KPI-row rule.
- **FR-020**: What the server does not offer (see Assumptions) MUST be requested from mbe-api in one issue during research and MUST NOT be computed on the client.
- **FR-021**: In Explorar, cells of the payments measures (collected, payments, refunds paid out, store credit issued) MUST open the payments behind them in the drill-down, for users who can read payments. *(Added by planning: the drill-down gains the payments list in this spec.)*

### Key Entities

- **Payments summary**: for a period and filters, the count of payments, collected and refunds paid out, from the server.
- **Payment method breakdown**: one row per payment method (or per branch): its key, label, count and collected amount.
- **CSV file**: one of Ventas, Pagos, Compras; a date range, a branch, and the rights it needs.
- **Export job**: an export started by the user: file name, format, rows, status, available-until time and the source it was started from (so it can be repeated).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For any closed day, the collected amount per payment method on Pagos equals the server's collected figure for that day, branch and method, to the cent (the same measure the cash cut uses); the manual walkthrough also compares one closed day with its cash cuts.
- **SC-002**: Every drill-down opened from a Pagos figure totals exactly that figure.
- **SC-003**: A supervisor gets a period's collection by payment method in under 30 seconds from opening Pagos.
- **SC-004**: Each CSV file of one month downloads (small) or becomes ready (large) and its row count matches the matching list or drill-down for the same range and branch.
- **SC-005**: Zero figures on either screen are computed on the client; zero controls are shown disabled for a missing right.
- **SC-006**: Every story's acceptance scenarios pass at phone width and the largest text size with no zooming and no sideways page scrolling.

## Assumptions

- **Salesperson on a payment** is what the server defines: the cash session's cashier. Payments without a session group as "Sin vendedor".
- **The list's row count and the KPI count can differ:** the list shows every payment, including store credit applications; the summary counts collected money only, as the cash cut does (FR-007).
- **Pagos keeps no default date range** (spec 054 R6); without one the summary asks for a period.
- **Server gaps to request from mbe-api** (one issue, during research), unless the probe shows they exist:
  - a `salesperson` filter on the customer payments list (and the salesperson on each row);
  - a list of the caller's own exports (`GET /analytics/exports`), so recent exports survive a new session;
  - a purchases detail or export holding confirmed purchase orders with their lines, ordered and received quantities (the `purchases` detail kind is price history), for the Compras file;
  - a sales export holding orders with their lines (the `lines` detail kind), if its columns fall short of the canvas's.
- **A file the server can't produce yet** is absent from Descargas CSV until it can; Descargas CSV still ships with the files it can produce.
- **Descargas CSV lives in the Análisis group**, as the canvas draws it (Análisis › Descargas CSV).
- **Out of scope:** commissions (spec 6), fiscal and purchases by supplier (spec 7), saved views and scheduled sends (spec 8), supplier payments.
