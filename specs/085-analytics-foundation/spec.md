# Feature Specification: Analytics Foundation (Análisis: Tablero, drill-down, exports)

**Feature Branch**: `085-analytics-foundation`

**Created**: 2026-12-16

**Status**: Draft

**Input**: Covers the core of mictlanix/mbe-ui#233 (Business analytics: dashboard, report builder, drill-down and exports; API spec 037). Part of mictlanix/mbe-roadmap#89 ([UI] Reports: Sales): the sales reports themselves are finished by the next spec (Explorar + Reportes index), which closes #89, #91 and #93. Design: the analytics canvas (repo copy: `artifacts/analytics-canvas/`; original https://claude.ai/artifact/KNMX2qjh5hSebcmoXbxuPe), artboards `#artboard-Main` (Tablero), `#artboard-Detail` (drill-down) and `#artboard-Export` (export flow). API contract: mbe-api `specs/037-business-analytics/contracts/api.md` (dashboard, detail, exports) as amended by mbe-api#364 (every export answers with a job), plus the dashboard additions of mbe-api `specs/038-analytics-operations/contracts/api.md` (the `families` parameter and the inventory, receivables, payables and fiscal tiles and alerts). Three open questions of mictlanix/mbe-ui#458 were settled for this spec on 2026-12-16: a new "Análisis" menu group; Tablero remembers each user's last choices; everything in this spec is fully usable at phone width.

## Context

The server already computes every analytics figure: dashboard tiles, comparisons, alerts and the documents behind them. The app has nothing that shows them yet. This spec builds the base every later analytics screen stands on: a home for analytics in the menu, the Tablero (dashboard), the drill-down from an alert to its documents, and exporting those documents to a file.

Later specs add the rest of the canvas on top of this one:

| Next spec | Adds | Roadmap |
|---|---|---|
| Explorar + Reportes | The report builder and the report index, opened from KPI cards | Closes #89, #91, #93 |
| Report extensions | Value, aging, commissions, fiscal and payments additions to existing screens | Closes #95, #97, #99, #101, #103 |
| Descargas CSV | Bulk CSV downloads | Closes #105 |
| Vistas y envíos | Saved views and scheduled sends | — |

Rules from the API that shape what the user sees:

- **The server is the only source of numbers.** The app shows figures exactly as received and never adds, subtracts or recomputes them, including totals, deltas and percentages.
- **What a user may see is decided by the server.** Each user sees only the families (Ventas, Cobranza, Inventario, Cuentas por cobrar, Cuentas por pagar, Fiscal) their privileges allow, and only the tiles inside them they may see. Cost and margin figures are left out entirely (not sent as zero) for users without the cost privilege.
- **Branch scope is decided by the server.** Administrators and holders of the all-facilities privilege may pick a branch or see all of them; everyone else always sees their own branch.

## Clarifications

### Session 2026-12-16

- Q: Where do the period, comparison and branch choices live on Tablero? → A: Period chips inline on the page (as the canvas shows); comparison and branch in the filter panel behind the badged filters button. Inline period chips are an exception to constitution §VI, recorded in the plan.
- Q: How does Tablero decide which family sections to load and show while they're loading? → A: From the user's privileges, mirroring the server's family rules: it requests, and shows loading placeholders for, only the families the user holds; the server still enforces access.
- Q: When a large export is being prepared and the user closes the export dialog, how do they find out it's ready? → A: An app-wide notice with a "Descargar" action appears when it's ready, wherever the user is in the app, while they stay signed in; reopening Exportar from the drill-down also shows its state.
- Q: Should KPI cards open anything in this spec? → A: No. KPI cards are not tappable in 085; the next spec (Explorar) makes every card open Explorar with the card's own definition. Only alerts drill down in this spec.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See how the business is doing at a glance (Priority: P1)

A manager opens Análisis › Tablero and sees, for the chosen period, each family they have access to as its own section: key figures (for example net sales, orders, average ticket, collected, stock value, overdue receivables, uninvoiced sales), each with its change against the comparison period and a small trend line, plus the charts the server sends for that family (sales over time, by branch, top products, payment mix and so on). Each section appears as soon as its own data arrives, so a slow family does not hold up the others.

**Why this priority**: This is the first answer to "how are we doing?" without exporting anything or opening the legacy system, and every other analytics screen builds on it.

**Independent Test**: Sign in as an administrator, open Tablero, and compare every figure on screen with the dashboard response for the same period, branch and comparison; then sign in as a user with only the payments family and confirm only Cobranza appears.

**Acceptance Scenarios**:

1. **Given** a user with the sales and payments families, **When** they open Tablero, **Then** they see the Ventas and Cobranza sections and no others, each with its key figures, change against the comparison, trend lines and charts.
2. **Given** a user without the cost privilege, **When** Tablero loads, **Then** no margin, cost-coverage, stock-value or other cost figure is shown anywhere, neither as zero nor as an empty card.
3. **Given** one family's data takes longer than the others, **When** Tablero loads, **Then** the other sections are already shown and only that section shows it is still loading.
4. **Given** one family's data fails to load, **When** the others succeed, **Then** only that section shows the error with a way to retry it, and the rest of Tablero stays usable.
5. **Given** a key figure has no comparison value (for example stock value when the comparison period starts before the stock history), **When** it is shown, **Then** its card shows the figure without a change indicator, not a zero change.
6. **Given** a ratio figure (for example margin percentage), **When** it is shown, **Then** it appears as a percentage of the value the server sent, without rounding it differently on different cards.

---

### User Story 2 - Choose the period, branch and comparison (Priority: P1)

The user changes what Tablero covers: a period (Hoy, Esta semana, Este mes, Mes pasado, Este año or a custom range), a branch (or all branches, when they may see more than their own), and what to compare against (previous period or same period last year). Tablero reloads every section for the new choice. When they come back later on the same device, Tablero opens on the choices they made last time.

**Why this priority**: Without choosing the period and branch, Tablero only answers one fixed question.

**Independent Test**: Change each control and confirm the sections reload with figures matching the dashboard response for the new choice; sign out and back in on the same device and confirm the last choices are restored.

**Acceptance Scenarios**:

1. **Given** Tablero showing "Este mes", **When** the user picks "Mes pasado", **Then** every visible section reloads for last month and the comparison dates shown match the server's comparison period.
2. **Given** a user limited to their own branch, **When** they open Tablero, **Then** the branch control shows their branch and cannot be changed.
3. **Given** an administrator, **When** they pick one branch, **Then** every section shows that branch only; **When** they pick "Todas", **Then** every section covers all branches.
4. **Given** a user picked "Mes pasado", one branch and "Mismo periodo del año pasado", **When** they reopen Tablero later on the same device, **Then** those choices are restored, a relative period ("Mes pasado") being resolved against today's date.
5. **Given** a restored branch the user may no longer see, **When** Tablero opens, **Then** it falls back to the user's allowed default instead of failing.
6. **Given** a custom range whose end is before its start or longer than five years, **When** the user applies it, **Then** they are told why and the previous choice stays in place.
7. **Given** the user signs in as a different user on the same device, **When** Tablero opens, **Then** it uses that user's own last choices (or the defaults), never the previous user's.

---

### User Story 3 - Act on alerts and see the documents behind them (Priority: P1)

Above the sections, Tablero shows the alerts the server raised for the period: overdue credit orders, lines sold below cost or without cost, a branch's refund rate, stock-outs, products below reorder point, dead stock, uncosted stock and overdue payables. Each alert shows how many documents or products are involved and, where it applies, the amount. Opening an alert shows the list of documents (or products) behind it, with a sum that matches the alert, and opening a row takes the user to that document's existing screen.

**Why this priority**: Alerts turn the dashboard from a report into a to-do list; seeing the documents behind them is what makes them actionable.

**Independent Test**: With an overdue credit order in the data, open the overdue alert, confirm the row count and sum equal the alert's count and amount, and open a row to land on that sales order.

**Acceptance Scenarios**:

1. **Given** an overdue-credit-orders alert with a count of 12, **When** the user opens it, **Then** the drill-down shows 12 documents across its pages, and its sum equals the alert's amount.
2. **Given** a drill-down of more than one page, **When** the user moves between pages or changes the sort (date, amount, document), **Then** the rows and order update and the sums stay those of the whole list, not of the page.
3. **Given** a row in the drill-down, **When** the user opens it, **Then** the existing screen for that document opens (sales order, customer refund, fiscal document or customer payment); rows without a document of their own (stock pairs) are not openable.
4. **Given** the overdue-payables alert, **When** it is shown, **Then** it shows its count and amount but offers no drill-down.
5. **Given** a user with a sales report privilege but not the sales orders privilege, **When** the overdue-credit-orders alert is shown, **Then** it shows its count and amount but offers no drill-down.
6. **Given** a user without the cost privilege, **When** they open any drill-down, **Then** no cost or margin column or sum is shown.
7. **Given** a drill-down, **When** it is shown, **Then** it states what it lists: the alert, the period, the branch and the VAT treatment the server applied.
8. **Given** no alerts fire for the period, **When** Tablero loads, **Then** the alerts area says so briefly instead of showing empty cards.

---

### User Story 4 - Export the documents behind an alert (Priority: P2)

From a drill-down, the user exports the full list (every page) as a spreadsheet (XLSX), a PDF or a CSV file. A small export is ready right away and downloads; a large one keeps working in the background while the user goes on using the app, and they can download it once it is ready.

**Why this priority**: Users routinely take these lists into a spreadsheet or hand them to someone, but the drill-down is useful on its own without it.

**Independent Test**: Export a short drill-down to XLSX and confirm the file downloads at once; export one over 10,000 rows to CSV and confirm the app shows the export in progress, then ready, then downloads it.

**Acceptance Scenarios**:

1. **Given** a drill-down with a few hundred rows, **When** the user exports it to XLSX, **Then** the file is ready at once and downloads (or is offered to save or share on a phone).
2. **Given** a drill-down with more than 10,000 rows, **When** the user exports it to CSV, **Then** the app shows the export is being prepared, keeps checking without blocking the user, and offers the download once it is ready.
3. **Given** a drill-down with more than 2,000 rows, **When** the user picks PDF, **Then** they are told a PDF can hold at most 2,000 rows and are offered XLSX or CSV instead.
4. **Given** an export failed or its file expired (files are kept 24 hours), **When** the user tries to download it, **Then** they are told which of the two happened and can start a new export.
5. **Given** an export the user lacks the privilege for (for example a bulk export of lines or payments over more than one day without other filters; no alert's drill-down in this spec is one, so here it is covered by the error-text test only, and it becomes reachable with Explorar), **When** they request it, **Then** they are told they lack the privilege, in the app's language.

---

### User Story 5 - Use all of it on a phone (Priority: P2)

Everything in this spec (Tablero, its controls, alerts, sections, drill-down and export) works at phone width: sections stack in one column, cards and charts fit the width without horizontal scrolling of the page, tables follow the app's existing narrow-screen table behavior, and controls stay reachable.

**Why this priority**: Owners and managers check figures from their phones (decided in mbe-ui#458); the desktop layout must not be the only usable one.

**Independent Test**: Run every acceptance scenario of stories 1–4 at phone width on a device and confirm each can be completed.

**Acceptance Scenarios**:

1. **Given** a phone-width screen, **When** Tablero opens, **Then** filters, alerts and sections stack in one column, and every figure and chart is readable without zooming.
2. **Given** a phone-width screen, **When** the user opens a drill-down and exports it, **Then** they can page, sort, open a row and save or share the file.

---

### Edge Cases

- A user holds none of the analytics families: the Análisis group is not shown in the menu, and a direct link to Tablero shows the app's usual no-access state.
- A family the user holds has no tiles for the chosen period (for example inventory when the period starts before 2025-02-07): that section is not shown, and Tablero states why only if no section at all is shown.
- The period reaches today: the server's "as of" time is shown, so the user knows the figures are as of that moment; reloading may change them.
- A series or key figure value of "none" (null): shown as a dash, never as zero.
- A series with a chart kind the app does not know: shown as a table of its rows instead of being hidden.
- `refund_rate` alerts for several branches: one alert per branch, each naming its branch.
- The drill-down's document is in another branch the user cannot open: the row opens the document screen, which shows its usual no-access state.
- The session expires or the user signs out while a background export is running: the app stops tracking it and shows no notice; after signing in again the user starts a new export.
- The device is offline: each section shows the app's standard connection error with retry, and remembered choices are still applied when it reconnects.

## Requirements *(mandatory)*

### Functional Requirements

**Menu and access**

- **FR-001**: The app MUST add a menu group "Análisis" containing "Tablero" in this spec; later specs add their screens to the same group.
- **FR-002**: The Análisis group and Tablero MUST be shown only to users who hold at least one analytics family (any family the dashboard serves); for anyone else they are hidden and a direct link shows the standard no-access state.

**Tablero: choices**

- **FR-003**: Tablero MUST let the user choose a period from Hoy, Esta semana, Este mes, Mes pasado, Este año and a custom start–end range ("Personalizado"), defaulting to Este mes the first time. The period choices MUST be shown as chips directly on the page, next to the filters button, so one tap changes the period; this is a recorded exception to constitution §VI's rule that facet controls sit behind the filters button.
- **FR-004**: Tablero MUST let the user choose the comparison, previous period (default) or same period last year, in the filter panel behind the badged filters button.
- **FR-005**: Tablero MUST let users who may see more than their own branch choose one branch or all branches (default all), in the filter panel behind the badged filters button; for everyone else it MUST show their own branch, fixed.
- **FR-006**: Tablero MUST remember each user's last period choice (as the relative choice, or the custom dates), branch and comparison on the device, per user, and restore them when that user opens Tablero again; a remembered branch the user may no longer see MUST fall back to the default.
- **FR-007**: Tablero MUST refuse a custom range whose end is before its start or that is longer than five years, with a message saying which, before asking the server.
- **FR-008**: Tablero MUST show the period and the comparison period the server answered for, and the "as of" time of the figures, and MUST offer a way to reload.

**Tablero: sections**

- **FR-009**: Tablero MUST show one section per family the user holds, in the order Ventas, Cobranza, Inventario, Cuentas por cobrar, Cuentas por pagar, Fiscal, and MUST load each family separately so each section appears, fails or retries on its own. Which families the user holds MUST be decided from the user's privileges, mirroring the server's family rules, so the app requests and shows loading placeholders only for those families, and the layout does not shift as answers arrive. A held family's section shows only its key figures and series; its alerts go to the alerts area (FR-016). A section with no key figures and no series once its family answers MUST be removed, even if the family sent alerts. This is always the case for Cuentas por pagar, whose family sends only the overdue-payables alert, and for Inventario without the cost privilege, whose family sends only stock alerts.
- **FR-010**: Each section MUST show the key figures the server sent for it, each with its value, its comparison value and its change (absolute and percentage), and its trend line; a missing comparison MUST show no change indicator.
- **FR-011**: Each section MUST show the series the server sent for it, drawn as the chart kind the server names (line, bar, donut, heatmap); a series with an unknown chart kind MUST be shown as a table of its rows.
- **FR-012**: Tablero MUST show every figure as the server sent it, formatted with the app's money, number, percentage and date rules, and MUST NOT compute any figure (totals, differences, percentages or shares) itself.
- **FR-013**: Tablero MUST show ratios received as fraction strings as percentages of that exact value.
- **FR-014**: Tablero MUST show a value of "none" as a dash, and MUST NOT show figures the server left out (for example cost and margin without the cost privilege): no empty card, column or zero takes their place.
- **FR-015**: Key figures MUST be shown without drill-down in this spec; the next spec makes them open Explorar with the figure's own definition.

**Alerts and drill-down**

- **FR-016**: Tablero MUST show the alerts the server sent, each with a label in the app's language, its count, its amount when it has one, and its branch when it names one; with no alerts it MUST say so briefly.
- **FR-017**: Opening an alert that carries a detail definition MUST show the drill-down for exactly that definition; an alert without one (overdue payables) MUST NOT be openable. An alert whose documents the user may not read MUST NOT be openable either: the server lists orders and order lines only to holders of the sales orders privilege, and refunds only to holders of the customer refunds privilege; stock alerts need no extra privilege.
- **FR-018**: The drill-down MUST list the rows in pages, let the user change the page and the sort (date, amount, document; ascending or descending), and show the server's sums for the whole list and its total row count.
- **FR-019**: The drill-down MUST show the columns that apply to its kind of document (orders, lines, refunds, credit notes, payments, stock) and MUST NOT show columns the server left out.
- **FR-020**: The drill-down MUST state the alert, the period, the branch and the VAT treatment it lists.
- **FR-021**: Opening a drill-down row that names a document MUST open that document's existing screen (sales order, customer refund, fiscal document, customer payment); rows without a document MUST NOT be openable.

**Exports**

- **FR-022**: The drill-down MUST let the user export the whole list (every page) as XLSX, PDF or CSV.
- **FR-023**: An export that is ready at once MUST download (or be offered to save or share) without further steps; one that is still being prepared MUST show its state (pending, running, ready, failed) and keep checking in the background without blocking the user, and MUST offer the download once ready.
- **FR-024**: The app MUST tell the user, in the app's language and from the server's error code, when a PDF would exceed 2,000 rows (offering XLSX or CSV), when an export failed, when its file expired, when they lack the privilege for it, and when the period is invalid.
- **FR-025**: A user MUST be able to download a ready export they started until it expires (24 hours), including after leaving and returning to the drill-down during the same signed-in session.
- **FR-025a**: When an export that was still being prepared becomes ready, or fails, the app MUST show a notice wherever the user is in the app, while they stay signed in. A ready notice MUST carry a "Descargar" action. The notice MUST NOT appear for an export the user already downloaded, or after they sign out.

**Layout**

- **FR-026**: Every screen and dialog in this spec MUST be fully usable at phone width: one column, no horizontal scrolling of the page, controls reachable, and tables following the app's existing narrow-screen table behavior.
- **FR-027**: Tablero, its sections and the drill-down MUST follow the analytics canvas artboards (Main, Detail, Export) and the app's design system; any deviation is recorded in the plan.

### Key Entities

- **Dashboard choice**: period (relative choice or custom dates), branch (or all), comparison; remembered per user on the device.
- **Family section**: one analytics family the user holds, with its key figures, series and alerts, loaded on its own.
- **Key figure**: a named figure with value, comparison value, change, change percentage and trend line.
- **Series**: a named chart with its chart kind and the rows behind it.
- **Alert**: a named condition with count, optional amount, optional branch and an optional detail definition.
- **Drill-down**: the documents behind an alert: kind, rows in pages, sort, total count, sums, and the period, branch and VAT treatment it covers.
- **Export**: a file of a drill-down: format, state, row count, ready time, expiry time.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For a sample of periods, branches and comparisons, 100% of the figures shown on Tablero and in drill-downs match the server's response exactly (no figure computed or rounded differently by the app).
- **SC-002**: A user without the cost privilege sees no cost or margin figure, column or empty placeholder anywhere in Tablero, drill-downs or exports.
- **SC-003**: The first section of Tablero is shown before the slowest family's data arrives; a failing family never prevents the other sections from showing.
- **SC-004**: A user can go from opening Tablero to the document behind an alert in three taps or clicks or fewer.
- **SC-005**: For every alert with a drill-down, the drill-down's row count and sum equal the alert's count and amount.
- **SC-006**: A user who reopens Tablero on the same device sees their previous period, branch and comparison 100% of the time (or the allowed default when the branch is no longer theirs).
- **SC-007**: Every acceptance scenario of stories 1–4 can be completed at phone width.
- **SC-008**: A large export never blocks the user: they can keep using the app while it is prepared and download it once it is ready.

## Assumptions

- **KPI drill-down moves to the next spec** (confirmed in Clarifications). The server's drill for a key figure is a report definition (a query), not a document list; several key figures (net sales, margin, the ratios) have no single document list behind them. Opening a key figure therefore belongs to Explorar, which the next spec builds. In this spec only alerts drill down to documents.
- **Every export is a job.** Since mbe-api#364 every export answers with a job that is ready at once when it is small (at most 10,000 rows, and every PDF) and prepared in the background when larger; the file always downloads from the job.
- **Dashboard PDF export is out of scope.** The server can export the whole dashboard to PDF; it is not part of the canvas's Tablero and is left for a later spec if asked.
- **Period presets** follow the canvas chips: Hoy, Esta semana, Este mes, Mes pasado, Este año, Personalizado. Weeks start on Monday, as elsewhere in the app.
- **Remembered choices** are stored on the device the same way other user settings are (spec 027); they do not follow the user to other devices.
- **Server caching**: the server caches answers for three minutes; reloading within that time may return the same figures, and the "as of" time says how fresh they are.
- **Alert and figure names** are translated from their keys by the app; an unknown key is shown by its key rather than hidden, so new server tiles appear without an app release.
- **Out of scope**: Explorar and the Reportes index; extensions to Existencias, Kardex, Cuentas por cobrar, Comisiones and Pagos; Descargas CSV; saved views and scheduled sends; Cliente 360; generative UI "Preguntar" (pending mictlanix/mbe-ui#458).
- **Dependencies**: the generated API client already has the analytics routes, including the 038 additions (the dashboard's `families` parameter and the `stock` detail kind); no server change is needed.
