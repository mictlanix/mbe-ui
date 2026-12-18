# Feature Specification: Stock and kardex analytics (valued stock, restock and history)

**Feature Branch**: `087-stock-kardex-analytics`

**Created**: 2026-12-17

**Status**: Draft

**Input**:
- **Roadmap:** closes mictlanix/mbe-roadmap#95 ([UI] Reports: Stock and kardex). Part of mictlanix/mbe-ui#238 (the inventory part).
- **Builds on:**
  - spec 085 (analytics foundation, merged in mictlanix/mbe-ui#482);
  - spec 086 (Explorar and Reportes, merged in mictlanix/mbe-ui#485);
  - It extends spec 071's screens: Existencias, the product's stock view, and Kardex.
- **Design:** the analytics canvas (repo copy: `artifacts/analytics-canvas/`; original https://claude.ai/artifact/KNMX2qjh5hSebcmoXbxuPe), artboards Stock ("Existencias extendida") and Kardex ("Kardex con valor"). They are drawn at desktop width only. The canvas stands in for the wireframes step.
- **API contract:** mbe-api `specs/038-analytics-operations/contracts/api.md`:
  - the inventory measures and the stock options;
  - the detail kinds `stock` and `movements`, and the flags `stock_out`, `below_reorder`, `dead`, `slow` and `uncosted`;
  - the kardex route, and the `kardex` export source.
- **Legacy scope:** mbe-api `docs/specs/11-reports.md`:
  - §24 warehouse stock, §27 restock, §28 kardex, and §32 store movements summary;
  - §25, §26 and §29 (lots and serials) stay out, as spec 071 decided.
- **Plan:** `docs/reports-roadmap.md`, row 3.
- **Decisions carried over from 085, 086 and mictlanix/mbe-ui#458:** everything fully usable at phone width; each spec adds its own group to Reportes.

## Context

Spec 071 gave the back office Existencias and Kardex, and it deliberately kept cost and value off both (its FR-017). They answer "how much is there now" and "what moved", but not the questions the legacy reports answer:
- **§24** what the stock is worth;
- **§27** what to reorder;
- what doesn't move;
- **§28** what a product's history is worth;
- **§32** how much moved, by type, at each branch.

The server now answers all of these.
- **Stock:** it lists product and warehouse pairs as of any day since 2025-02-07, with:
  - their value at cost;
  - their sales velocity, days of cover, reorder point and suggested quantity;
  - flags for stock-outs, below reorder, dead stock, slow stock and uncosted products.
- **Kardex:** it returns a product's kardex over any range since that day, paged, with each row's balance valued at today's cost.
- **Movements:** it sums movements by type and branch.

This spec brings those figures into the screens people already use, and adds an Inventario group to Reportes.

The rules from 085 and 086 still hold:
- the server computes every figure, and the app never recomputes one;
- cost and value figures are absent, not zero, for users without the cost privilege, and the app hides them;
- ratios arrive as fractions;
- inventory history starts on 2025-02-07.

## Clarifications

### Session 2026-12-17

- Q: Where does Existencias get its list? → A: From the server's analytics stock list. The search becomes a product picker until mbe-api adds text search, which this spec requests.
- Q: Where does the movements summary (§32) live? → A: As a ready-made report that opens Explorar by sucursal × tipo de movimiento. There is no separate screen.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See what the stock is worth and where it stands (Priority: P1)

A manager opens Existencias for a warehouse, or for all of them. They see each product's stock with its value at cost and its days of cover. Above the table are the total value, the cost coverage, the uncosted count and the turnover. Below it is a total row.

**Why this priority**: valued stock (§24) is the most used inventory report, and it is the base the other stories filter.

**Independent Test**: as admin, open Existencias for one warehouse and for "Todos los almacenes". Compare every row's quantities, value, cover and suggested quantity, the total row and the KPIs with the server's response for the same day and warehouse.

**Acceptance Scenarios**:

1. **Given** a user with the stock and cost privileges, **When** they open Existencias, **Then** they see the columns Código, Producto, Existencia, Apartado, Disponible, Por recibir, Valor, Cobertura and Sugerido. Every figure is the server's.
2. **Given** the same user, **When** the table loads, **Then** the KPI row shows:
   - Valor al costo;
   - Cobertura de costo, as a percentage;
   - Sin costo, as N productos;
   - Rotación (anual); for one warehouse, the turnover of its branch, named in the label.

   A total row shows the product count, the sums and "N por pedir".
3. **Given** a product without cost, **When** it is listed, **Then** its Valor cell reads "Sin costo", never zero, and the product counts in "Sin costo".
4. **Given** a product with velocity and no stock available, **When** it is listed, **Then** Cobertura reads "Agotado". A product whose cover passes the slow threshold reads "N días · lento", and one below its reorder point shows its cover highlighted and its Sugerido quantity.
5. **Given** a user without the cost privilege, **When** they open Existencias, **Then** there is no Valor column, no value KPI and no value in the total row. The rest works, and no zero stands in for a hidden value.
6. **Given** "Todos los almacenes", **When** the table loads, **Then** each row is one product in one warehouse, and the warehouse is shown.

---

### User Story 2 - See a past day's stock (Priority: P1)

A manager sets "Al día" to a past date to see the stock and its value as they were at the end of that day.

**Why this priority**: closing inventories and audits need the stock at a date, and the legacy report gave it.

**Independent Test**: set Al día to the last day of a past month and compare the table and KPIs with the server's response for that day.

**Acceptance Scenarios**:

1. **Given** a past date from 2025-02-07 on, **When** it is set, **Then** the table shows each pair's stock and value at the end of that day. Apartado and Disponible read "—", because the server keeps them only for now.
2. **Given** a date before 2025-02-07, **When** it is set, **Then** the screen says the date is outside the history and shows the earliest allowed date. No list is shown.
3. **Given** a future date, **When** it is chosen, **Then** the picker doesn't allow it.

---

### User Story 3 - Know what to reorder and what doesn't move (Priority: P1)

A buyer uses the quick-view chips to see only the products to reorder, the stock-outs, the products with no movement, the slow ones, or the uncosted ones. Each chip shows its count.

**Why this priority**: restock (§27) and dead stock are the decisions this report exists for.

**Independent Test**: as admin, tap each chip and compare its list and count with the server's stock list with the matching flag.

**Acceptance Scenarios**:

1. **Given** the chips Todo, Por reabastecer, Agotados, Sin movimiento, Lentos and Sin costo, **When** the screen loads, **Then** each chip shows the server's count for its flag.
2. **Given** a chip is chosen, **When** the list loads, **Then** it holds only the server's pairs for that flag, with the same KPIs and total row. The total row's "N por pedir" is the server's count of products below their reorder point, beside the server's suggested total.
3. **Given** "Por reabastecer", **When** it is chosen, **Then** every row has a Sugerido quantity, and the total row shows the server's suggested total.
4. **Given** a user without the cost privilege, **When** the chips are shown, **Then** "Sin costo" is absent.
5. **Given** the link "Parámetros (velocidad, cobertura, entrega)…", **When** it is followed, **Then** Explorar opens with the inventory measures and their options, so other thresholds can be tried. Existencias itself always uses the server's defaults.

---

### User Story 4 - Read a product's kardex with value over any range (Priority: P1)

A manager opens a product's kardex for any range from 2025-02-07, page by page. They see its opening and closing balance, the movements in and out, today's unit cost, and the running balance's value.

**Why this priority**: the valued kardex (§28) is the audit trail behind every stock figure.

**Independent Test**: open a product's kardex over a year and compare the opening balance, every row on two pages, and the closing balance with the server's kardex for the same product, warehouse and range.

**Acceptance Scenarios**:

1. **Given** a product, a warehouse and a range from 2025-02-07 on, **When** the kardex loads, **Then** there are summary cards and a table.
   - The cards are Saldo inicial, Entradas, Salidas and Saldo final.
   - The table's columns are Fecha, Origen, Documento, Entrada, Salida and Saldo.
   - With the cost privilege, a card shows today's unit cost and the table adds Saldo valor (the balance at today's cost).
   - Valor del movimiento and the opening and closing values appear once the server sends them (FR-012).
   - Every figure is one the server sent.
2. **Given** more movements than one page, **When** the user pages, **Then** the server returns each page and the balance continues across pages.
3. **Given** a range of more than a year, **When** it is chosen, **Then** it is accepted (no day cap). A start before 2025-02-07 is refused with the history message.
4. **Given** a user without the cost privilege, **When** they open the kardex, **Then** it shows quantities only, as today.
5. **Given** a product without cost, **When** a user with the cost privilege opens its kardex, **Then** the value cells are empty and the cost card says "Sin costo". No zero is shown.
6. **Given** a movement whose document can be opened, **When** its Documento is tapped, **Then** that document opens, as today.

---

### User Story 5 - See how much moved, by type and branch (Priority: P2)

A manager sees, for a period, the movements of each branch grouped by movement type: the number of documents and the quantity in and out.

**Why this priority**: the movements summary (§32) is a monthly review, less frequent than stock and kardex.

**Independent Test**: open the movements summary for last month and compare each row with the server's figures for the same period.

**Acceptance Scenarios**:

1. **Given** a user with an inventory privilege, **When** they open the movements summary (in Explorar) for a period, **Then** they see one row per branch and movement type, with the document count, units in and units out, all from the server.
2. **Given** a row, **When** it is tapped, **Then** the list of that row's movements opens.
3. **Given** Reportes › Resumen de movimientos, **When** it is opened, **Then** Explorar opens by sucursal × tipo de movimiento for last month, with documents, units in and units out, each movement type by its name. There is no separate screen. A value appears once the server offers a movement value measure.

---

### User Story 6 - Find inventory reports in Reportes (Priority: P2)

A user opens Reportes and finds an Inventario group: Existencias valorizadas, Por reabastecer, Agotados, Sin movimiento, Lentos, Rotación, Kardex and Resumen de movimientos. Each opens already set up.

**Why this priority**: 086 made Reportes the index of every report, and each later spec adds its group.

**Independent Test**: open each Inventario report as admin and confirm it lands on the right screen with its setup.

**Acceptance Scenarios**:

1. **Given** a user with an inventory privilege, **When** they open Reportes, **Then** the Inventario group lists only the reports they may open:
   - stock reports with 67;
   - kardex with 32;
   - movements with 99;
   - value reports only with the cost privilege as well.
2. **Given** a stock report (Existencias valorizadas, Por reabastecer, Agotados, Sin movimiento, Lentos), **When** it is opened, **Then** Existencias opens with the matching chip chosen.
3. **Given** Rotación, **When** it is opened, **Then** Explorar opens with turnover and days of inventory by branch over the last 12 months (the server has no turnover by warehouse).
4. **Given** Kardex, **When** it is opened, **Then** the Kardex screen opens, asking for the product.
5. **Given** a search for "kardex" or "reabastecer", **When** it runs, **Then** the matching Inventario reports are found.

---

### User Story 7 - Open the documents behind inventory figures in Explorar (Priority: P2)

In Explorar, a user taps a movement, dead-stock or slow-stock figure and sees the documents or products behind it, as they already can for stock on hand.

**Why this priority**: 086 left these measures inert, because their lists came with this spec's scope.

**Independent Test**: in Explorar, build "Unidades entrada y salida por almacén, este mes" and "Inventario sin movimiento por almacén", tap a cell, and compare the opened list's sums with the cell.

**Acceptance Scenarios**:

1. **Given** a units-in, units-out or movement-documents cell, **When** it is tapped by a user with the kardex or movements privilege, **Then** the movements of that row's period and filters open, and their sums equal the cell.
2. **Given** a dead-stock or slow-stock cell, **When** it is tapped, **Then** that row's dead or slow products open, and their sums equal the cell.
3. **Given** a user without the privilege for that list, **When** they see the same cell, **Then** it is not tappable.

---

### User Story 8 - Use all of it on a phone (Priority: P2)

A manager checks the stock, the reorder list or a kardex on a phone.

**Why this priority**: decided for every analytics screen in mictlanix/mbe-ui#458, though the canvas draws desktop only.

**Independent Test**: repeat stories 1, 3 and 4 at phone width and the largest text size, with no zooming and no sideways page scrolling.

**Acceptance Scenarios**:

1. **Given** phone width, **When** Existencias opens, **Then** the warehouse, date and filters sit behind the filter panel. The chips scroll sideways, the KPIs wrap, and the table scrolls sideways inside itself with the product fixed.
2. **Given** phone width, **When** a kardex opens, **Then** the four summary cards wrap two by two, and the table scrolls inside itself.
3. **Given** the largest text size, **When** either screen is open, **Then** no text is clipped.

---

### Edge Cases

- **No cost privilege:** no Valor, cost KPI, "Sin costo" chip, Rotación, or kardex value columns. Never a zero in their place.
- **Uncosted product:** with the cost privilege, its value reads "Sin costo" in Existencias and is empty in the kardex. It counts in "Sin costo".
- **Past date:** Apartado and Disponible read "—", and Por recibir shows the server's in-transit at that day. The chips still work, because the server computes velocity and cover as of that day.
- **Before history:** a date before 2025-02-07 shows the history message with the earliest date, never an empty list.
- **Branch-scoped user:** "Todos los almacenes" means all the warehouses of their own branch. Another branch's warehouse is never offered. If an address names one, Existencias shows only the user's own branch (the server scopes the list), and Kardex shows the localized message for the refusal's code.
- **Empty list:** a chip with zero pairs shows its empty message, not an error.
- **Large lists:** a list of thousands of pairs pages through the server's results.
- **Kardex range with no movements:** the opening and closing balances are shown with an empty table.
- **Reversed range:** an end before the start is refused before asking the server.
- **A document that doesn't resolve:** its Documento cell isn't a link, as today.
- **Server refusals:** they show the localized message for their code, never the server's text.

## Requirements *(mandatory)*

### Functional Requirements

**Existencias**

- **FR-001**: Existencias MUST offer:
  - a warehouse choice that includes "Todos los almacenes";
  - an "Al día" date, from 2025-02-07 to today;
  - a product filter, and a sort by code, on hand or last movement.

  There is no "Mostrar sin existencia" switch: the list holds every pair with stock, sales or reservations.

  The choices MUST live in the address.
- **FR-002**: Existencias MUST show, per product and warehouse:
  - Existencia, Apartado, Disponible, Por recibir;
  - Valor (with the cost privilege), Cobertura and Sugerido;
  - the warehouse, when it is "Todos los almacenes".

  At a past date, Apartado and Disponible MUST show "—".
- **FR-003**: Cobertura MUST:
  - show the server's days of cover;
  - read "Agotado" for a stock-out;
  - add "· lento" for a slow product;
  - highlight a product below its reorder point.

  Sugerido MUST show the server's suggested quantity, or "—" when there is none.
- **FR-004**: Existencias MUST show the quick-view chips with the server's count each: Todo, Por reabastecer, Agotados, Sin movimiento, Lentos, and Sin costo (cost privilege only). A chosen chip MUST limit the list to the server's pairs for its flag.
- **FR-005**: A KPI row MUST show the server's Valor al costo, Cobertura de costo, Sin costo (N productos) and Rotación (anual), each only with the cost privilege. For one warehouse, Rotación is its branch's turnover, named in the label. A scope line MUST say the values are at today's cost. A total row MUST show the server's product count, its sums (quantity, value, suggested) and "N por pedir", the server's count of products below their reorder point.
- **FR-006**: Existencias MUST link "Parámetros (velocidad, cobertura, entrega)…" to Explorar, preset with the inventory measures and the inventory options at the server's defaults, so they can be changed there. Existencias itself MUST use the server's default thresholds.
- **FR-007**: Existencias's list MUST come from the server's analytics stock list, so Al día, value, cover, suggested and the chips apply to the whole list. Until the server offers text search on that list, the search MUST be a product picker, and this spec MUST ask mbe-api for text search. Por recibir MUST show the server's in-transit quantity.
- **FR-008**: A row MUST still open the product's stock view and "Ver kardex", as today.
- **FR-009**: Existencias MUST offer Exportar… with the list as shown, including value only with the cost privilege, through 085's export.

**Kardex**

- **FR-010**: Kardex MUST accept any range from 2025-02-07 to today, with no day cap, and MUST page through the server's movements. Balances MUST continue across pages.
- **FR-011**: Kardex MUST show Saldo inicial, Entradas, Salidas and Saldo final as cards, and the columns Fecha, Origen, Documento, Entrada, Salida and Saldo. With the cost privilege it MUST add a card with today's unit cost and a Saldo valor column, as the server sends them. Documento MUST show the movement type and document number.
- **FR-012**: Every value shown MUST be one the server sent. A value the server doesn't send (for example an opening or closing value) MUST NOT be computed on the client: its place stays empty until the server provides it, and the gap is raised with mbe-api.
- **FR-013**: Kardex MUST offer Exportar… for the whole range through 085's export, kardex source.
- **FR-014**: A Documento that resolves MUST open its document, as today.

**Movements summary**

- **FR-015**: The movements summary MUST be a ready-made report that opens Explorar by sucursal × tipo de movimiento, with the server's documents, units in and units out, and movement types by name. A cell MUST open its movements (FR-018). It MUST NOT be a separate screen.

**Reportes and Explorar**

- **FR-016**: Reportes MUST gain an Inventario group with Existencias valorizadas, Por reabastecer, Agotados, Sin movimiento, Lentos, Rotación, Kardex and Resumen de movimientos. Each MUST be listed only when the user can open its target, and the value reports only with the cost privilege.
- **FR-017**: Each Inventario report MUST open its target already set up: Existencias with its chip, Explorar with its definition, or Kardex asking for the product.
- **FR-018**: In Explorar and its drill-down, these cells MUST become tappable into the server's matching list whenever the user may open that list:
  - units in, units out and movement documents;
  - dead-stock quantity and value;
  - slow-stock quantity and value.

**Rights, figures and layout**

- **FR-019**: Existencias MUST keep its stock privilege (67), Kardex its kardex privilege (32), and the movements summary MUST follow Explorar's catalog (any inventory privilege). Value, cost coverage, the uncosted count, turnover and every kardex value MUST need the cost privilege. Without it, those figures MUST be absent, never zero.
- **FR-020**: Every figure MUST come from the server, formatted by its unit. The app MUST NOT add, subtract or derive a figure.
- **FR-021**: A date before 2025-02-07 MUST show the history message with the earliest date. Server refusals MUST show the localized message for their code.
- **FR-022**: Every screen in this spec MUST be fully usable at phone width and at the largest text size, without sideways page scrolling.
- **FR-023**: Guardar vista and scheduled sends MUST NOT appear (spec 8).

### Key Entities

- **Stock pair**: a product in a warehouse as of a day, with:
  - on hand, reserved, available (now only), in transit;
  - velocity, cover, reorder point, suggested;
  - last movement, value (cost only);
  - its flags.
- **Stock summary**: the server's totals for the chosen warehouse, day and chip: pair count, quantity, value, suggested, cost coverage, uncosted count, turnover.
- **Kardex**: a product's movements in a warehouse over a range. It has an opening and closing balance, a unit cost (cost only), and paged rows: date, type, source, document, signed quantity, balance and value.
- **Movement summary row**: a branch, a movement type, the document count, units in, units out and value.
- **Inventario report**: an entry in Reportes with its title, its target (Existencias with a chip, Explorar with a definition, Kardex, or the movements summary) and the rights that list it.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For 100% of a checked sample, every figure on Existencias, Kardex and the movements summary equals the server's figure for the same choices: rows, KPIs, totals, chip counts and kardex rows.
- **SC-002**: A user without the cost privilege sees no value, cost or turnover figure anywhere in these screens, and no zero in their place.
- **SC-003**: The reorder list for a warehouse is reachable in two taps from Reportes, and in one tap from Existencias.
- **SC-004**: A kardex over twelve months opens and pages without a range error. Its balances continue exactly across pages.
- **SC-005**: Every Inventario report opens its target already set up, with no further choice except the kardex's product.
- **SC-006**: At phone width and the largest text size, every story's independent test can be done without zooming or sideways page scrolling.
- **SC-007**: In Explorar, the sums of the list opened from a movement, dead-stock or slow-stock cell equal the cell.

## Assumptions

- **Values are at today's cost.** The server values stock and kardex balances at the product's current cost, even on a past day. The screens say so.

- **Two chips, one set:** "Por reabastecer" and "Bajo reorden" are drawn as separate chips on the canvas, but the server's rule makes them the same set: every pair below its reorder point gets a suggested quantity. They are one chip, "Por reabastecer".
- **Existencias uses the server's default thresholds** (velocity 90 days, dead after 180, slow above 180 days of cover, lead time and cover from the tenant's settings), because the stock list takes no options. Other thresholds are tried in Explorar.
- **Rotación (anual)** is the server's turnover over the twelve months ending on the Al día date.
- **A branch-scoped user's "Todos los almacenes"** covers their own branch's warehouses.
- **Kardex values:** the server sends today's unit cost and each row's balance value at that cost, but no per-movement value, no opening or closing value, and no in and out totals. Entradas and Salidas come from the server's movement totals for the same range. The rest stays absent until the server sends it (FR-012), and this spec raises the gap with mbe-api.
- **Product view:** the product's stock view across warehouses is not extended here, apart from what Existencias's rows open.
- **The canvas is followed for layout and content**, including its "Exportar…" and its notes. Its "Guardar vista" button is left to spec 8.
- **Lots and serials** (legacy §25, §26, §29) stay out, as spec 071 decided.
