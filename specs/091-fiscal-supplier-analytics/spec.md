# Feature Specification: Fiscal and purchases-by-supplier analytics (Facturación and Compras por proveedor, with drill-down and export)

**Feature Branch**: `091-fiscal-supplier-analytics`

**Created**: 2026-12-19

**Status**: Draft

**Input**:
- **Roadmap:** closes mictlanix/mbe-roadmap#103 ([UI] Reports: Fiscal documents and products by supplier). Part of mictlanix/mbe-ui#238.
- **Builds on:**
  - spec 085 (analytics foundation, merged in mictlanix/mbe-ui#482): the drill-down, Exportar… and the session's export jobs;
  - spec 086 (Explorar and Reportes, merged in mictlanix/mbe-ui#485): Explorar and the Reportes index;
  - specs 087–089 (merged in mictlanix/mbe-ui#487, #490, #492), with Descargas CSV from 089;
  - spec 090 (commissions analytics, merged in mictlanix/mbe-ui#495).
- **Touches:**
  - the fiscal-document screens of specs 066 and 072–074 (the fiscal documents list and editor, stamping, credit notes, payment receipts);
  - the purchases screens of specs 079 and 080 (purchase requests and orders);
  - the Products list, which already filters by supplier.
- **Design:** the analytics canvas, repo copy `artifacts/analytics-canvas/`, artboard `Fiscal.dc.html` (12 · Facturación y compras por proveedor). It draws a "Fiscal y proveedores" page reached from Reportes, at desktop width only. The notes are in `canvas.json`. The canvas stands in for the wireframes step.
- **API contract:** mbe-api specs 037 and 038:
  - the fiscal analytics family (privileges 23 or 48): invoiced, invoices, standalone invoiced, payment receipts, output VAT, invoiced sales, uninvoiced sales, invoice coverage and invoicing lag;
  - the purchases analytics family (privileges 20 or 75): purchases, purchase quantity, received quantity, purchase orders, average purchase and sale price, and the purchase-sale spread (amount and %, cost privilege only);
  - what they can be grouped and filtered by: date, branch, issuer, document type, document status (stamped, cancelled, pending), customer, product, brand, model, label, warehouse and supplier;
  - the detail kinds `invoices`, `uninvoiced_lines` and `purchases`, each with an export source.
- **Legacy scope:** mbe-api `docs/specs/11-reports.md`:
  - §23, the Fiscal Documents Report (privilege 48): every CFDI issued, by issuer RFC and date range, with UUID, series-folio, date, recipient, subtotal, VAT, total and status;
  - §30, the Products by Supplier Report (privilege 75): the products whose default supplier is the one chosen, with code, name, brand, model, minimum order quantity and unit.
- **Plan:** `docs/reports-roadmap.md`, row 7.
- **Decisions carried over from 085–090 and mictlanix/mbe-ui#458:**
  - everything is fully usable at phone width;
  - each spec adds its own group to Reportes;
  - every figure comes from the server;
  - server gaps are requested from mbe-api, never filled in on the client;
  - list screens have one KPI row, with breakdowns in one paged group.

## Context

The back office already issues and lists fiscal documents (specs 066 and 072–074) and runs purchasing (specs 079 and 080). What it lacks is a view over them:
- **how much was invoiced**, by issuer and document type, with how many documents were stamped, cancelled or are still pending;
- **what was sold but not invoiced**, how much of the period's sales the invoices cover, and how many days invoicing takes;
- **what each supplier was bought from**: amounts, orders, ordered against received quantities, and the average purchase price beside the average sale price;
- **the purchase-price history** of a product, month by month;
- **the documents or lines behind any figure**, and an export of them.

The server's catalog answers all of it. Every figure the canvas draws has a measure:
- Facturado is invoiced;
- Facturas is invoices;
- IVA trasladado is output VAT;
- Ventas sin facturar is uninvoiced sales;
- Cobertura de facturación is invoice coverage;
- Retraso promedio is invoicing lag;
- the Compras por proveedor columns are the purchases family's measures.

The table by document type is the fiscal measures grouped by document type and status. The drill-downs are the `invoices`, `uninvoiced_lines` and `purchases` detail kinds, each with an export. Research probes these against the test tenant, as 086–090 did, and records any difference as a spec change.

The rules from 085–090 still hold:
- the server computes every figure, and the app never recomputes one;
- money arrives as decimal strings;
- the server scopes by branch, and the app shows what it sends;
- cost-derived figures are absent, not zeroed, without the cost privilege.

## Clarifications

### Session 2026-12-19

- Q: Where do Facturación and Compras por proveedor live? → A: One new "Fiscal y proveedores" page with both sections, as the canvas draws, reached from Reportes and Análisis (FR-001); the existing lists don't change.
- Q: Does the Products list gain legacy §30's model and minimum order quantity? → A: No; Productos por proveedor opens the Products list filtered by supplier, and those two fields stay on the product's detail (Story 5).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See the period's invoicing (Priority: P1)

An accountant opens Facturación for November. One KPI row gives what was invoiced, how many invoices, the output VAT, the sales not yet invoiced, the invoice coverage and the average invoicing lag. A table by document type shows the invoices, credit notes and payment receipts, each with how many were stamped, cancelled and pending, and its total.

**Why this priority**: closing the month's taxes starts from these numbers, and the unbilled sales are the ones to chase before the month closes.

**Independent Test**: for one period, every KPI and every row of the type table equals the server's figure for it.

**Acceptance Scenarios**:

1. **Given** a period, **When** the accountant opens Facturación, **Then** the KPI row shows Facturado, Facturas, IVA trasladado, Ventas sin facturar, Cobertura de facturación and Retraso promedio as the server sends them.
2. **Given** that period, **Then** the table lists Factura, Nota de crédito and Recibo de pago, each with its stamped, cancelled and pending counts and its stamped total where the server sends one (the KPI row carries the period's totals, so the table has no total row).
3. **Given** more than one issuer, **When** the accountant chooses an issuer, **Then** the table and the issuer-separable KPIs (Facturado, Facturas, IVA trasladado) cover that issuer only, Ventas sin facturar, Cobertura and Retraso promedio leave the row with a caption saying why, and the choice lives in the address.
4. **Given** a period with no fiscal documents, **Then** the KPI row reads zero and the table shows its three rows with zero counts.

---

### User Story 2 - Open the documents or lines behind a figure (Priority: P1)

The accountant taps the cancelled invoices and sees them: type, status, issuer, UUID, issue and stamp dates, subtotal, VAT and total. They tap Ventas sin facturar and see the sale lines not yet invoiced, with sold and invoiced quantities and the days since the sale.

**Why this priority**: legacy §23 is a list of documents, so the drill-down is what replaces it.

**Independent Test**: each drill-down opened from a figure totals that figure (or counts it, for counts).

**Acceptance Scenarios**:

1. **Given** a figure of the type table, **When** tapped, **Then** the drill-down opens with that type's documents in that status for the period and issuer, and its total or count equals the figure.
2. **Given** Facturado, Facturas or IVA trasladado, **When** tapped, **Then** the drill-down opens with the documents behind it.
3. **Given** Ventas sin facturar, **When** tapped, **Then** the drill-down opens with the uninvoiced sale lines of the period, and their total equals the figure.
4. **Given** a zero figure, or a ratio or average (coverage, lag), **Then** it is not tappable.

---

### User Story 3 - Compare suppliers (Priority: P1)

A purchasing manager opens Compras por proveedor for the quarter. Each supplier has its purchases, orders, ordered and received quantities, average purchase price, average sale price and the difference, with a total row.

**Why this priority**: it is the canvas's second half and the reason purchases analytics exists.

**Independent Test**: for one period, each supplier row and the total row equal the server's figures for them.

**Acceptance Scenarios**:

1. **Given** a period, **When** the manager opens Compras por proveedor, **Then** the table lists each supplier with Compras, Órdenes, Pedido, Recibido and P. compra prom., and a total row with the additive figures; P. venta prom. and Diferencia are absent by supplier, with a caption saying why.
2. **Given** Agrupar por: Producto, **Then** the table lists each product with the same columns plus P. venta prom. and Diferencia; given Mes, each month, with the same columns.
3. **Given** a user without the cost privilege, **Then** the Diferencia column is absent, not zero.
4. **Given** the grouping, **Then** it lives in the address and survives a reload.
5. **Given** a note under the table, **Then** it says that prices are before tax and that zero-price lines don't count in the price history.

---

### User Story 4 - See a product's purchase-price history (Priority: P2)

The manager wants to know how the price paid for one product moved over the year.

**Why this priority**: the canvas calls it out, but it is a narrower question than the supplier comparison.

**Independent Test**: for one product and a year, each month's average purchase price equals the server's.

**Acceptance Scenarios**:

1. **Given** Agrupar por: Producto, **When** the manager opens a product's row, **Then** its purchase lines open in the drill-down: supplier, unit price, previous price, change and received quantity.
2. **Given** a product chosen and Agrupar por: Mes, **Then** the table is that product's month-by-month purchase price.
3. **Given** a product chosen and Agrupar por: Mes, **When** "Abrir en Explorar" is tapped, **Then** Explorar opens with the section's measures (average purchase price among them) by month for the same period, product and supplier.

---

### User Story 5 - Find a supplier's products (Priority: P3)

A buyer wants the list of products a supplier provides, as legacy §30 gave.

**Why this priority**: the canvas says this stays the Products list filtered by supplier, which exists, so this is about reaching it.

**Independent Test**: the Reportes entry opens the Products list with the supplier filter ready, and that list shows the products whose default supplier is the one chosen.

**Acceptance Scenarios**:

1. **Given** Reportes › Fiscal y proveedores › Productos por proveedor, **When** chosen, **Then** a supplier is asked for first, and the Products list opens filtered by that supplier.
2. **Given** a supplier chosen, **Then** the list shows that supplier's products with its usual columns (code, name, brand, unit, status); model and minimum order quantity stay on each product's detail, and the list is unchanged.

---

### User Story 6 - Export what the figures are made of (Priority: P2)

The accountant uses Exportar… to download the period's fiscal documents; the manager downloads the period's purchase lines.

**Why this priority**: accounting reconciles outside the app, but the drill-down's own export also serves.

**Independent Test**: each file's rows equal the drill-down's count for the same period and filter.

**Acceptance Scenarios**:

1. **Given** Facturación with a period and issuer, **When** Exportar… is chosen, **Then** 085's export starts with the documents under that filter, and the job appears in Descargas CSV's recent exports.
2. **Given** Compras por proveedor, **When** Exportar… is chosen, **Then** the export holds the purchase lines under the period and grouping's filter.
3. **Given** Descargas CSV, **When** a user with the rights opens it, **Then** a Facturas file is offered for the chosen range and branch, beside spec 089's Compras file, each only with its family's rights and 113.

---

### User Story 7 - Find these reports in Reportes (Priority: P2)

Under Reportes, a Fiscal y proveedores group lists the entries, each opening its target preset.

**Why this priority**: Reportes is the index users browse; the screens work without it.

**Independent Test**: each entry opens its target with the stated preset, and is absent without its rights.

**Acceptance Scenarios**:

1. **Given** a user with the fiscal family, **Then** the group offers Facturación del mes, Documentos fiscales (the drill-down of last month's documents) and Ventas sin facturar.
2. **Given** a user with the purchases family, **Then** it offers Compras por proveedor, Historial de precio de compra (grouped by product and month) and Productos por proveedor.
3. **Given** a user with neither, **Then** the group is absent.

---

### User Story 8 - Use all of it on a phone (Priority: P2)

A manager checks the month's invoicing or a supplier's purchases from a phone.

**Why this priority**: required of every analytics screen (mictlanix/mbe-ui#458), though the canvas draws desktop only.

**Independent Test**: stories 1–7 pass at phone width and the largest text size, in one vertical scroll with no sideways page scroll except inside a table.

**Acceptance Scenarios**:

1. **Given** a phone, **Then** the KPI row, the type table and the supplier table read in one vertical scroll, with the wide tables as name-and-amount rows or a table that scrolls on its own.
2. **Given** the largest text size, **Then** nothing is cut off or overflows, amounts are never truncated, and the actions fit or become icons with tooltips.

### Edge Cases

- **Stamped by default:** the server counts only stamped documents in Facturado unless the document status is named; the type table names it, so its rows show all three statuses. The app shows what each query sends.
- **Credit notes** lower output VAT; a period's output VAT can be lower than invoices' VAT and is shown as sent.
- **Payment receipts** are listed, never added to VAT, as the server defines them.
- **Standalone invoices** (no sale line) don't count toward coverage; they appear in Facturado and the document list.
- **A purchase line at price zero** counts in quantities but not in the average purchase price, as the server defines it.
- **A product sold but never bought in the period** has an average sale price and no purchase price; the difference is absent, not zero.
- **A user limited to their branch:** the server scopes the figures to their branch; the page shows a caption when the server forced the scope, as 089 and 090 do.
- **No issuer configured, or one only:** the issuer filter is not offered when there is nothing to choose.
- **Server refusals:** they show the localized message for their code, never the server's text.
- **Figures without their records' rights:** a holder of 48 or 75 alone sees the figures but cannot open them; the drill-downs need fiscal documents (23), sales orders (7) or purchase orders (20).
- **Pending documents:** the server's document drill-down fails when a status filter names pending, alone or with others (mbe-api#399), so the invoices exports hold stamped and cancelled documents only; it, so the Pendientes cells it can't count show "—" and no Pendientes cell opens a drill-down until that is fixed.
- **Issuer chosen:** the sales-side figures (Ventas sin facturar, Cobertura, Retraso promedio) do not separate by issuer on the server, so they leave the row while an issuer is chosen.

## Requirements *(mandatory)*

### Functional Requirements

**Placement**

- **FR-001**: Facturación and Compras por proveedor MUST be the two sections of one new page, "Fiscal y proveedores", as the canvas draws, reached from Reportes and from the Análisis menu group. The page has its own period and branch filters. Each section MUST be absent without its family's rights, and the page MUST be absent when both are. The fiscal documents and purchase orders lists stay as they are.

**Facturación**

- **FR-002**: Facturación MUST show one KPI row with Facturado, Facturas, IVA trasladado, Ventas sin facturar, Cobertura de facturación and Retraso promedio for the period, branch and issuer, as the server sends them.
- **FR-003**: Facturación MUST show a table by document type (Factura, Nota de crédito, Recibo de pago) with stamped, cancelled and pending counts and the stamped total per type, and no total row (the KPI row carries the period's totals). A total the server does not send (credit notes have no amount measure) MUST show "—", never a client sum.
- **FR-004**: An issuer filter MUST narrow the KPI row and the table where the server allows it (Ventas sin facturar, Cobertura and Retraso promedio do not separate by issuer: with an issuer chosen they MUST be absent, with a caption saying why), MUST live in the address, and MUST be offered only when there is more than one issuer to choose.
- **FR-005**: Every count and amount of the KPI row and the type table MUST open the drill-down with the documents behind it (`invoices`), and Ventas sin facturar MUST open the uninvoiced sale lines (`uninvoiced_lines`), each totalling its figure; zero figures, ratios and averages MUST NOT open one. A figure MUST open its drill-down only for a user who may open those records: fiscal documents (23), sales orders (7).

**Compras por proveedor**

- **FR-006**: Compras por proveedor MUST show a table grouped by supplier, product or month ("Agrupar por", in the address) with Compras, Órdenes, Pedido, Recibido, P. compra prom., P. venta prom. and Diferencia, and a total row of the additive figures.
- **FR-007**: The Diferencia column MUST be absent without the cost privilege. P. venta prom. and Diferencia MUST be absent when grouped by supplier (the server has no sale price per supplier), with a caption saying why; they show when grouped by product or month.
- **FR-008**: A row's purchases MUST open the drill-down with its purchase lines (`purchases`), totalling the figure, for a user who may open purchase orders (20). A note MUST say that prices are before tax and that zero-price lines don't count in the price history.
- **FR-009**: Compras por proveedor MUST offer "Abrir en Explorar" with the current measures, grouping and filters.

**Products by supplier (legacy §30)**

- **FR-010**: Reportes MUST offer Productos por proveedor, which asks for a supplier first and opens the Products list filtered by that supplier.

**Export, Reportes and Descargas CSV**

- **FR-011**: The page MUST offer one Exportar… in its strip, offering each visible section's detail as the source (directly when only one section shows), through 085's export.
- **FR-012**: Reportes MUST gain a Fiscal y proveedores group with the entries of Story 7, each opening its target for the last complete month.
- **FR-013**: Descargas CSV MUST gain a Facturas file (`invoices`) for the chosen range and branch. (The Compras file already exists from spec 089.)
- **FR-014**: In Explorar, cells of the fiscal and purchases measures MUST open their detail in the drill-down.

**Rights, figures and layout**

- **FR-015**: Rights MUST mean absent, not disabled: Facturación needs the fiscal family (23 or 48), Compras por proveedor the purchases family (20 or 75), the Diferencia column the cost privilege, Descargas files 113 and their family. A section, entry or file without its rights MUST be absent, and a page or group with nothing left MUST be absent.
- **FR-016**: Every figure MUST come from the server: amounts as the server's decimal strings, formatted for display only; counts, ratios and days as sent.
- **FR-017**: Server refusals MUST show the localized message for their code.
- **FR-018**: Every screen MUST be fully usable at phone width and the largest text size, in one vertical scroll, following the one-KPI-row rule.
- **FR-019**: What the server does not offer MUST be requested from mbe-api in one issue during research and MUST NOT be computed on the client.

### Key Entities

- **Invoicing summary**: for a period, branch and issuer, the invoiced amount, invoice count, output VAT, uninvoiced sales, coverage and lag, from the server.
- **Document-type row**: one document type with its stamped, cancelled and pending counts and its total.
- **Fiscal document**: as the drill-down sends it: type, status, issuer, UUID, issue, stamp and cancel dates, subtotal, VAT, total.
- **Uninvoiced line**: a sale line with sold and invoiced quantity, invoiced amount, first invoice and days to invoice.
- **Supplier purchases row**: one supplier, product or month with purchases, orders, ordered and received quantities, average purchase and sale price, and the spread.
- **Purchase line**: as the drill-down sends it: supplier, unit price, previous price, change and received quantity.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For any period and issuer, every Facturación figure equals the server's to the cent, and the type table's counts equal the fiscal documents list filtered the same way.
- **SC-002**: Every drill-down opened from a figure totals (or counts) exactly that figure.
- **SC-003**: An accountant finds the month's unbilled sales, and the documents still pending stamping, in under 20 seconds from opening Reportes.
- **SC-004**: A purchasing manager finds which supplier sold a product at the lowest average price in a period in under 30 seconds.
- **SC-005**: Zero figures are computed on the client, and zero controls are shown disabled for a missing right.
- **SC-006**: Every story's acceptance scenarios pass at phone width and the largest text size with no zooming and no sideways page scrolling.

## Assumptions

- **The period** defaults to the last complete month, as 089 and 090 do; the period and branch filters behave as on the other analytics screens.
- **Rights follow the server's families**: the fiscal family opens with 23 or 48, the purchases family with 20 or 75; the app adds no rule of its own.
- **Facturado counts stamped documents** unless the status is named, as the server defines it.
- **Prices are before tax** in Compras por proveedor; the server excludes zero-price lines from the average purchase price.
- **The canvas's Guardar vista** is spec 8 (saved views) and is not built here.
- **No server gap is known yet:** the catalog read during specify has every figure, grouping and drill-down the canvas draws. Research probes them against the test tenant, and files any gap as one mbe-api issue.
- **Products by supplier** is the existing Products list with its supplier filter; it gains no columns.
- **Out of scope:** saved views and scheduled sends (spec 8), changes to stamping, purchasing, supplier or product data, and commissions (spec 090).
