# Feature Specification: Explorar and Reportes (report builder and index of ready-made reports)

**Feature Branch**: `086-explorar-reportes`

**Created**: 2026-12-16

**Status**: Draft

**Input**:
- **Roadmap:** closes mictlanix/mbe-roadmap#89 ([UI] Reports: Sales), mictlanix/mbe-roadmap#91 ([UI] Reports: Product sales) and mictlanix/mbe-roadmap#93 ([UI] Reports: Gross profit and best sellers). Covers the rest of mictlanix/mbe-ui#233, which this spec's PR closes.
- **Builds on:** spec 085 (analytics foundation, merged in mictlanix/mbe-ui#482).
- **Design:** the analytics canvas (repo copy: `artifacts/analytics-canvas/`; original https://claude.ai/artifact/KNMX2qjh5hSebcmoXbxuPe), artboards `#artboard-Explorer` (report builder) and `#artboard-Reports` (index). The canvas stands in for the wireframes step.
- **API contract:** mbe-api `specs/037-business-analytics/contracts/api.md` (catalog, query, detail, exports).
- **Plan:** `docs/reports-roadmap.md`, row 2.
- **Decisions carried over from spec 085 and mictlanix/mbe-ui#458:** the "Análisis" menu group, and everything fully usable at phone width.

## Context

Spec 085 gave the back office the Análisis group, with Tablero, the documents behind an alert, and exports. Those answer fixed questions: the figures the server chose for each family. The legacy reports that #89, #91 and #93 replace answer the questions people actually ask:
- sales by day, customer or salesperson;
- sales by product, brand, model or label;
- units sold and returned;
- profit by customer, salesperson or product;
- the best sellers of one customer or one salesperson.

The server answers all of these through one declarative query: measures, dimensions, a period, filters, a comparison and a top N. It also publishes a catalog of what each user may ask for. This spec adds two screens on top of it.

**Explorar** is the report builder. Its definition panel offers the catalog's measures and dimensions. Its result shows the server's figures as a chart and a table, from which the user can open the documents behind any row. Every definition lives in the address, so a report can be bookmarked, shared and reopened.

**Reportes** is the index of ready-made reports for the three roadmap groups. Each report opens Explorar, or the documents list, already set up.

The rules settled in 085 still hold:
- the server computes every figure and the app never recomputes one;
- cost and margin figures are absent, not zero, for users without the cost privilege, and the app hides them;
- ratios arrive as fractions, which the app formats as percentages;
- data history starts in 2025.

## Clarifications

### Session 2026-12-16

- Q: Which dimensions can be filtered in Explorar? → A: Only dimensions the app already has a picker for (customer, salesperson, product, branch and the like). Other dimensions can be grouped by but not filtered.
- Q: What happens to a report that needs a choice (customer, salesperson) the user can't make? → A: It isn't listed. A report appears only when the user can also make its choice with the existing picker and its rights.
- Q: What does tapping a row open when its measures have different documents behind them (e.g. Ventas netas and Devoluciones)? → A: Tapping a measure's cell opens that measure's documents. A row whose only drillable measure is one kind opens by tapping anywhere on it.
- Q: What does Explorar show when opened from the menu with no address? → A: The user's last definition on this device. With none saved, Ventas netas by month, Este mes vs. periodo anterior.
- Q: Which families does Explorar offer? → A: Every family the catalog sends, including inventory, receivables, payments, commissions and purchases. Specs 3–7 add only their Reportes groups and document lists.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Build a report in Explorar (Priority: P1)

A manager opens Análisis › Explorar. They pick the measures (for example Ventas netas and Margen %), up to three dimensions (Sucursal), the period and the comparison. They see a chart and a table: each row's value, share of the total, the comparison value, the change, and a total row. Everything matches what the server computed.

**Why this priority**: This is the reports roadmap itself: every legacy sales, product and profit report is a definition in this builder.

**Independent Test**: As an administrator, build "Ventas netas and Margen % by Sucursal, Este mes vs. periodo anterior". Compare every cell, the totals and the "Otros" row with the server's response for the same definition.

**Acceptance Scenarios**:

1. **Given** a user holding the sales family and the cost privilege, **When** they open Explorar, **Then** the definition panel lists the measures the catalog allows them, grouped by family, each with its Spanish name, and the measure search filters them by name.
2. **Given** a definition with measures and dimensions, **When** the user changes any part of it, **Then** the result reloads and shows exactly the server's rows, totals, share, comparison and change for the new definition.
3. **Given** a measure that cannot be grouped by a dimension, **When** that measure is chosen, **Then** the dimension is disabled and says why. Choosing the dimension first disables the measures it doesn't apply to in the same way.
4. **Given** Fecha is a chosen dimension, **When** the user picks a grain (día, semana, mes, trimestre or año), **Then** the rows are grouped by it. Measures that the catalog says are balances (a value at a point in time) are never added across dates.
5. **Given** a top N of 10 with "Otros" on, **When** the result has more than 10 rows, **Then** 10 rows show followed by one "Otros" row, both as the server sent them.
6. **Given** a user without the cost privilege, **When** they open Explorar, **Then** no cost, margin or cost-coverage measure is offered, and no reachable definition shows one.
7. **Given** a result the server marks as overlapping (one document counted in several rows), **When** it shows, **Then** a note says the rows can add up to more than the total.
8. **Given** a margin measure in the result while some lines have no cost, **When** it shows, **Then** a note gives the cost coverage the server reports, and it links to the lines without cost. This holds even when the user didn't choose Cobertura de costo as a measure.
9. **Given** an inventory measure is chosen, **When** the user opens the inventory options, **Then** they can change the velocity, dead-stock, slow-cover, lead-time and target-cover days. The result reflects them, and leaving them empty uses the server's defaults.

---

### User Story 2 - Open a ready-made report (Priority: P1)

A salesperson's manager opens Análisis › Reportes. They search "utilidad por cliente" and open it. Explorar appears already set up as that report, and they adjust the period.

**Why this priority**: Most users won't build a definition from scratch. The index is how the legacy reports of #89, #91 and #93 are found again.

**Independent Test**: Open each report in the index as an administrator. Confirm it opens Explorar (or the documents list) with the definition the report names, and that its result matches the server's response for that definition.

**Acceptance Scenarios**:

1. **Given** a user holding the sales family, **When** they open Reportes, **Then** they see the groups Ventas, Ventas por producto, and Utilidad y más vendidos, each listing its reports.
2. **Given** a user without the cost privilege, **When** they open Reportes, **Then** the profit reports (Utilidad por cliente, por vendedor, por producto) are not listed.
3. **Given** a user whose catalog has no measure, **When** they open Análisis, **Then** neither Reportes nor Explorar is in the menu, and opening either address directly returns them to the home screen. A user with measures but no listed report (for example payments only) sees Reportes with a message saying no reports are available, and can still use Explorar.
4. **Given** the search box, **When** the user types part of a report's name, **Then** only matching reports remain, across all groups. A search with no match shows a message saying so.
5. **Given** a report that needs a choice (for example "Más vendidos de un cliente"), **When** it opens, **Then** Explorar asks for that choice (the customer) before it runs the query.

---

### User Story 3 - See the documents behind a row (Priority: P1)

From a result row ("SAL02 · Saltillo", or "Cliente X"), the user opens the list of documents behind that figure. This is 085's drill-down, filtered to that row.

**Why this priority**: A figure nobody can check isn't trusted. Every legacy report let users reach the orders behind a total.

**Independent Test**: In "Ventas brutas by Cliente, Este mes", open a customer's row. Confirm the documents list shows only that customer's sold lines for the period, and that its sum equals the row's value.

**Acceptance Scenarios**:

1. **Given** a result row whose only drillable measures are sales measures, **When** the user taps it, **Then** 085's drill-down opens with that row's keys as filters, plus the definition's period, branch and VAT treatment.
2. **Given** a row grouped by a line-level dimension (product, brand, model, label), **When** the user taps it, **Then** the drill-down lists sold lines rather than orders.
3. **Given** a row whose figure has no document list the app can show, **When** the row shows, **Then** it isn't tappable and has no chevron.
4. **Given** the "Otros" row or the total row, **When** they show, **Then** they aren't tappable.
5. **Given** a user without read rights on the documents behind a row (the same rule as 085's alerts), **When** the row shows, **Then** it isn't tappable.
6. **Given** a row showing Ventas netas and Devoluciones, **When** the user taps the Devoluciones cell, **Then** the drill-down lists that row's refunds. Tapping the Ventas netas cell lists its orders.

---

### User Story 4 - Share, reopen and export a report (Priority: P2)

A manager builds a report and copies its address to a colleague. Or they bookmark it, or export it to a spreadsheet.

**Why this priority**: Reports are shared and taken out of the app. Without an address that rebuilds the definition, each report would have to be built again every time. Saved views (spec 8) come later and build on the same definition.

**Independent Test**: Build a definition, copy the address, open it in another session as the same user and as a user with fewer rights, and confirm the first sees the same result and the second sees only what they may see. Then export the result to XLSX and confirm the file opens with the same rows.

**Acceptance Scenarios**:

1. **Given** any definition, **When** it changes, **Then** the address changes to describe it fully. Opening that address rebuilds the same definition and the same result.
2. **Given** an address naming a measure or dimension the user may not see (from a colleague with more rights), **When** they open it, **Then** the definition drops what they may not see, says so, and shows the rest.
3. **Given** an address naming a key the app doesn't know (a newer server), **When** it opens, **Then** that part is ignored and the rest of the definition still loads.
4. **Given** a result, **When** the user exports it as XLSX, PDF or CSV, **Then** it follows 085's export flow: format choice, an immediate file or a background job with a notice, and the PDF row limit.

---

### User Story 5 - Go from a Tablero figure to its report (Priority: P2)

On Tablero, the user taps a KPI card, such as Ventas netas. Explorar opens with the definition behind that figure, ready to break down by branch, customer or product.

**Why this priority**: 085 left KPI cards not tappable because the server's link for a KPI is an Explorar definition. With Explorar built, that gap closes.

**Independent Test**: Tap each Tablero KPI as an administrator and confirm Explorar opens with the KPI's measure, period, branch and comparison, showing the same total as the card.

**Acceptance Scenarios**:

1. **Given** a Tablero KPI with a server link, **When** the user taps it, **Then** Explorar opens with that definition, and its total equals the card's value.
2. **Given** a user who can't open Explorar, **When** Tablero shows, **Then** its KPI cards stay not tappable, as in 085.
3. **Given** Explorar opened from a KPI, **When** the user goes back, **Then** they return to Tablero with its choices unchanged.

---

### User Story 6 - Use Explorar and Reportes on a phone (Priority: P2)

An owner opens Reportes on their phone, opens a report, changes the period and reads the table.

**Why this priority**: Everything in the Análisis group is fully usable at phone width (mbe-ui#458).

**Independent Test**: Run every acceptance scenario of stories 1–5 at phone width on a device and confirm each can be completed without zooming.

**Acceptance Scenarios**:

1. **Given** phone width, **When** Explorar opens, **Then** the result fills the screen and the definition opens as a panel. A one-line summary of the definition stays visible above the result.
2. **Given** phone width, **When** the result table has more columns than fit, **Then** the first column stays in place and the table scrolls sideways inside itself. The page never scrolls sideways.
3. **Given** the largest text size, **When** Explorar or Reportes shows, **Then** nothing is clipped at phone or desktop widths.

### Edge Cases

- **No measure chosen:** the result area invites the user to choose one, and no query is sent.
- **Too many measures:** the 13th measure can't be selected (the server accepts 1–12), and the panel says why.
- **Fourth dimension:** it can't be selected. The panel says three is the most, as the canvas shows.
- **Top N:** it accepts 1 to 100. An empty top N shows every row the server returns.
- **Empty result:** an empty result for the period shows a message, not an empty table. When the period starts before an inventory or receivables history begins, it says so, as Tablero does.
- **Server refuses a definition:** a dimension that doesn't apply, a period that's too long or before the history, or a sort it doesn't accept. The localized message shows, the definition stays as it was, and the user can fix it.
- **Slow query:** a query that takes several seconds shows the loading state. The previous result is not kept on screen, so old figures never appear under a new definition (changed by mbe-ui#560).
- **Rapid changes:** each change cancels the result of the one before. The screen never shows a result that doesn't match the current definition.
- **Commissions measures:** they are read by month. A day or week grain with a commissions measure shows the server's monthly answer, with a note that the grain was raised to month.
- **Balance measures** (on hand, receivable, payable): with Fecha as a dimension, each date shows the value at the end of that date bucket, and the total row shows the value at the period's end, as the server sends it.
- **Report needs a choice the user can't make:** for example "Más vendidos de un vendedor" for a user who can't list salespeople. The report isn't listed in Reportes.
- **Branch scope:** a user scoped to one branch (not an administrator, no 101) gets their own branch in every report, and the branch choice is fixed. Same rule as Tablero.
- **Mismatched address:** an address from a colleague whose period is in the future or before 2025 is corrected to the nearest allowed range, with a note.

## Requirements *(mandatory)*

### Functional Requirements

**Menu and access**

- **FR-001**: The Análisis group MUST show Reportes and Explorar after Tablero, for any user whose catalog offers at least one measure. Users with no measure MUST NOT see them, and opening their addresses directly MUST return the user to the home screen.
- **FR-002**: What Explorar offers MUST come from the server's catalog for the signed-in user: every family it sends, including those Tablero doesn't show (such as commissions and purchases). The catalog already contains only the families the user holds, and cost-sensitive measures only with the cost privilege.

**Explorar: definition**

- **FR-003**: The definition panel MUST offer:
  - the period: the same presets and custom range as Tablero, with the same five-year limit;
  - the branch: the same rules as Tablero;
  - the comparison: periodo anterior, mismo periodo del año pasado, or sin comparación;
  - 1–12 measures;
  - up to 3 dimensions;
  - a date grain, when Fecha is a dimension;
  - filters by dimension value;
  - a top N from 1 to 100, with or without "Otros";
  - amounts with or without VAT, shown only when a chosen measure is affected by VAT;
  - the inventory options, shown only when an inventory measure is chosen.
- **FR-004**: Measures MUST be grouped by family, searchable by name, and shown with a Spanish name the app holds for every measure key the catalog can send, with an English name in the English locale. A measure key the app has no name for MUST show the catalog's label rather than disappear.
- **FR-005**: A dimension MUST be disabled with its reason when a chosen measure can't be grouped by it, and vice versa, as the catalog states.
- **FR-006**: The date grain MUST offer only the grains the catalog allows for Fecha.
- **FR-007**: Filters MUST let the user choose one or more values of a dimension the app already has a picker for (customer, salesperson, product, branch and the like). Dimensions without a picker MUST be offered for grouping only, not for filtering. Filters MUST show as removable chips in the definition summary. A filter arriving from an address, a ready-made report or a row MUST show as a chip even on a dimension without a picker.
- **FR-008**: Every change to the definition MUST reload the result with the server's answer for the new definition, and only that answer.

**Explorar: result**

- **FR-009**: The result MUST offer three views:
  - "Gráfica y tabla", which draws a chart chosen by the definition's shape (a line by date, bars by one other dimension), as Tablero's charts look; when no chart fits, this view is unavailable and says why;
  - "Solo tabla";
  - "Mapa de calor", offered only when the definition is a weekday-by-hour grouping.
- **FR-010**: The table MUST show, per row:
  - the dimension values;
  - each measure's value;
  - its share of the total, when the server sends it;
  - the comparison value and the change, when a comparison is chosen.

  It MUST also show the "Otros" row and a total row. Every figure MUST be shown as the server sent it, formatted by its unit: money, quantity, count, ratio or days.
- **FR-011**: Sorting by a chosen measure or dimension MUST ask the server for that order. The client MUST NOT reorder rows itself, because top N and "Otros" depend on the order.
- **FR-012**: A scope line MUST state the period, the comparison period, the branch, the VAT treatment and the time the figures were computed.
- **FR-013**: The result MUST show the overlapping-rows note when the server marks the result as overlapping, and the cost-coverage note with a link to the uncosted lines when a margin measure is shown and coverage is below 100%. When a margin measure is chosen without Cobertura de costo, the app MUST also ask the server for the coverage (within the 12-measure limit) without showing it as a column.
- **FR-014**: Cost and margin figures absent from the server's answer MUST NOT be shown, as columns, totals, chart series or zeros.

**Drill-down from a row**

- **FR-015**: A row MUST open 085's drill-down when the app can show the documents behind its measure:
  - sales measures open orders, or sold lines when a dimension is line-level;
  - refund measures open refunds;
  - inventory measures open stock.

  The drill-down MUST carry the row's keys as filters, plus the definition's period, branch, VAT treatment and filters. Tapping a measure's cell MUST open that measure's documents. When every drillable measure in the row opens the same kind of documents, tapping anywhere on the row MUST open them. Rows and cells with no document list MUST NOT be tappable.
- **FR-016**: A row MUST be tappable only when the user may read the documents behind it, following 085's rule for alerts.

**Reportes**

- **FR-017**: Reportes MUST list three groups:
  - **Ventas (#89):** resumen de ventas por día o mes; ventas por cliente; ventas por vendedor; ventas y devoluciones por vendedor; pedidos de un cliente o vendedor; partidas vendidas.
  - **Ventas por producto (#91):** ventas por producto; por marca, modelo o etiqueta; productos por vendedor (and by label, brand or model); unidades vendidas, devueltas y netas.
  - **Utilidad y más vendidos (#93):** utilidad por cliente, por vendedor and por producto; más vendidos de un cliente; más vendidos de un vendedor.
- **FR-018**: Each report MUST open Explorar with its definition, or 085's drill-down for a document list. A report that needs a choice (a customer or a salesperson) MUST ask for it before running: in Explorar for a definition, or in a dialog before a document list. A document list opened this way MUST let the user change its period.
- **FR-019**: A report MUST be listed only when every measure it uses is in the user's catalog and, for a report that needs a choice, the user has the rights to the picker for that choice. A group with no listed report MUST be hidden.
- **FR-020**: A search box MUST filter reports by name across all groups.

**Address, export and Tablero**

- **FR-021**: The full definition MUST be in the screen's address. Opening an address MUST rebuild it, dropping (with a note) whatever the user may not see and ignoring keys the app doesn't know.
- **FR-021a**: Opened with no definition in its address, Explorar MUST reopen the user's last definition on this device, kept per user as Tablero keeps its choices. With none saved, it MUST start with Ventas netas by month for Este mes against the previous period, or with the first measure of the catalog for a user without the sales family.
- **FR-022**: Explorar MUST export its result through 085's export flow and limits.
- **FR-023**: Tablero's KPI cards MUST become tappable for users who can open Explorar, opening Explorar with the KPI's server definition.

**Layout**

- **FR-024**: Explorar and Reportes MUST be fully usable at phone width and at the largest text size, with nothing clipped (constitution §V).
- **FR-025**: The screens MUST follow the canvas artboards Explorer and Reports, except for controls that belong to later specs (Guardar vista, Programar envío, Favoritos, Mis vistas). Those MUST NOT be shown.

### Key Entities

- **Catalog:** the measures and dimensions the server offers the signed-in user. Each measure has a key, unit, family, kind (flow or balance), whether it is cost-sensitive, whether VAT affects it, whether it adds across rows, and the dimensions it can be grouped by. Dimensions have a key, and for Fecha the grains allowed.
- **Report definition:** what Explorar asks the server for: measures, dimensions, grain, period, branch, filters, comparison, VAT treatment, sort, top N with "Otros", and inventory options. It lives in the address.
- **Result:** the server's answer to a definition: rows (keys, values, share, comparison, change, drill filters), an optional "Otros" row, a total row, the overlapping flag and the time it was computed.
- **Ready-made report:** a named definition (or document list) in a group of the index, with the measures it needs and the choice it asks for, if any.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Every report listed in the #89, #91 and #93 groups of the canvas can be produced from Reportes in at most two taps plus any choice it asks for.
- **SC-002**: For every report in the index, every figure on screen equals the server's response for the same definition: 100% of cells, totals, "Otros" and changes checked in the live test.
- **SC-003**: A user without the cost privilege sees no cost or margin figure, column, measure, report or empty slot anywhere in Explorar or Reportes.
- **SC-004**: An address copied from Explorar reopens the identical definition and result in a new session, on desktop, web and phone.
- **SC-005**: From any tappable cell of a measure that is a direct sum of documents (gross sales, discounts, units sold, orders, refunds, units refunded, stock on hand and value), the documents list opens with a sum equal to that cell's value. Derived measures (net sales, cost, margin) open the orders or lines behind them without a matching sum.
- **SC-006**: A user can build "Ventas netas por vendedor, este mes contra el anterior" from an empty Explorar in under one minute.
- **SC-007**: Every acceptance scenario of stories 1–5 can be completed at phone width without zooming or sideways page scrolling.

## Assumptions

- **Measure help:** the catalog's written definitions of each measure are in English. They are not shown in this spec; showing them is a later change once Spanish text exists.
- **Document lists:** a row opens documents only for the kinds 085 can show: orders, lines, refunds and stock. The other kinds the server offers (payments, invoices, commission lines, purchases and others) come with the specs that extend those screens. Until then, their rows aren't tappable.
- **Filters:** only dimensions with an existing picker in the app can be filtered from the panel. No new picker screens or value lookups are built.
- **Saved views and scheduled sends:** these and the Reportes tabs Favoritos and Mis vistas are spec 8. The address-based definition here is what they'll save.
- **Report groups for later specs:** the Reportes groups for inventory, customers and collections, payments received, commissions, fiscal and suppliers, and CSV downloads open screens that specs 3–7 extend. Each of those specs adds its group to the index.
- **Generative UI:** "Preguntar" stays out until mictlanix/mbe-ui#458 decides it.
