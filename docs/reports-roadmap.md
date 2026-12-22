# Reports roadmap (mbe-ui#233, mbe-ui#238)

This is the plan for building the analytics UI on mbe-api's `/analytics` routes. The plan is one foundation spec first, then one small spec per report group, each extending the screen it touches. That matches how the repo has run so far: one spec per roadmap issue, combined only when two issues share a screen (as 066 did with #48 and #49).

## Design

The design is the analytics canvas, "Analytics UI proposal (#233, #238)".
- **Repo copy:** an export is in [`artifacts/analytics-canvas/`](../artifacts/analytics-canvas/), so the design is readable without access to the original artifact.
- **Original:** https://claude.ai/artifact/KNMX2qjh5hSebcmoXbxuPe. Only mictlanix accounts can open it.

The repo copy is the one to use. If the two ever differ, the repo copy is what the specs were checked against.

**Viewing it:**
- Run a local web server in that folder, for example `cd artifacts/analytics-canvas && python3 -I -m http.server`.
- Open an artboard's `.dc.html` file through that server. Opening the file directly may not work, because some browsers block its scripts.
- `canvas.json` lists every artboard with its title, its place on the canvas and the canvas notes.

**Artboards:**

| File | Artboard | Spec |
|---|---|---|
| `Main.dc.html` | 1 · Tablero | 1 |
| `Explorer.dc.html` | 2 · Explorar | 2 |
| `Detail.dc.html` | 3 · Drill-down | 1 |
| `Customer.dc.html` | 4 · Cliente 360 | 4 |
| `Views.dc.html` | 5 · Vistas guardadas y envíos programados | 8 |
| `Export.dc.html` | 6 · Exportar | 1 |
| `Reports.dc.html` | 7 · Reportes | 2 |
| `Stock.dc.html` | 8 · Existencias, extendida | 3 |
| `Kardex.dc.html` | 9 · Kardex con valor | 3 |
| `Receivables.dc.html` | 10 · Cuentas por cobrar con antigüedad y cobranza | 4 |
| `Commissions.dc.html` | 11 · Comisiones del mes, extendida | 6 |
| `Fiscal.dc.html` | 12 · Facturación y compras por proveedor | 7 |
| `Payments.dc.html` | 13 · Pagos, extendida con resumen | 5 |
| `Downloads.dc.html` | 14 · Descargas CSV | 5 |

The canvas is drawn at desktop width only. Every analytics screen must also work at phone width (mbe-ui#458).

## Sequence and status

| # | Spec | Covers | Roadmap | Status |
|---|---|---|---|---|
| 1 | **Analytics foundation** (085): the client for the `/analytics` routes and its models, the Análisis nav group, the Tablero with alerts and one section per family, drill-down, and export jobs | Core of ui#233 | Part of #89 | Merged, #482. Manual checks in ui#484. |
| 2 | **Explorar + Reportes index** (086): the report builder and the index of report groups that open it preset | Rest of ui#233 | Closes #89, #91, #93 | Merged, #485; ui#233 closed. Manual checks in ui#486. |
| 3 | **Stock and kardex** (087): value, restock and history added to Existencias and Kardex, an Inventario group in Reportes, and inventory drill-downs in Explorar | ui#238 (inventory) | Closes #95 | Merged, #487. Manual checks in ui#488. Server gaps in mbe-api#387. |
| 4 | **Receivables and Cliente 360** (088): DSO and CEI on Cuentas por cobrar, drill-downs from aging figures, the balance at a past month-end in Explorar, the Cliente 360 screen, and a Clientes y cobranza group in Reportes | ui#238 (receivables) | Closes #97 | Merged, #490. Manual checks in ui#491. Server gaps in mbe-api#388. |
| 5 | **Payments + CSV downloads** (089): salesperson filter and summary by payment method on Pagos, plus the Descargas CSV screen (privilege 113) | ui#233 (exports) | Closes #99, #105 | Merged, #492 (client fix #494). Manual checks in ui#493. Vendedor deferred; server gaps in mbe-api#394. |
| 6 | **Commissions** (090): the Provisional badge, grouping by agent, label or participation, the 6-month chart, drill-down into the commission lines, Exportar… and a Comisiones CSV file, a Comisiones group in Reportes, and Mis comisiones for an agent without 112 | ui#238 | Closes #101 | Merged, #495. Manual checks in ui#496. Server gaps in mbe-api#395 (user flag, branch scope, agent names in the lines, export rights); until they ship, the sign-in makes one catalog call for non-administrators without 112, and agent names come from the employee lookup. |
| 7 | **Fiscal and purchases by supplier** (091): the Fiscal y proveedores page (Facturación with its KPI row and type table, Compras por proveedor by supplier, product or month), drill-downs for invoices, unbilled lines and purchases, Exportar…, a Facturas CSV file, a Fiscal y proveedores group in Reportes and Productos por proveedor (the Products list for a supplier) | ui#238 | Closes #103 | Merged, #498. Manual checks in ui#499. Server gaps in mbe-api#399: any status filter naming pending answers 500 (so the exports hold stamped and cancelled documents only and no Pendientes cell opens a drill-down), no folio on purchases lines, supplier names looked up per row, credit-note and receipt counts from four detail calls. Standalone invoices are not shown. |
| 8 | **Saved views and scheduled sends** (092): Guardar vista on Explorar, the Tablero, the drill-down and Cliente 360; Vistas guardadas (open, rename, change the period, share, copy, delete); Envíos programados (daily, weekly or monthly, pause, edit, delete) with each schedule's send history | Rest of ui#238 | none | Implemented on `092-saved-views-schedules`, not yet merged; its PR closes ui#238. Manual checks in an issue opened with the PR. Server gaps in mbe-api#400. Until they ship: a drill-down view's dates are worked out in the app (the run gives none), schedules on views the caller can't see read "Otro usuario" and "Vista n.º <id>" with no last send, only administrators can share or pick recipients, a broken view says so only when opened, and Explorar's screen-only settings are not saved. A Tablero view sends PDF only. |

Why this split:
- **Spec 1 is the only real dependency.** Specs 3–8 all use its client and models, so they can go on separate branches in any order, even in parallel.
- **Specs 3, 4, 6 and 7 extend existing screens.** That keeps each one a small, reviewable diff with its own manual-check issue, as 083 and 084 had.
- **Specs 5 and 8 combine issues or stand alone on purpose.** #99 and #105 are each too small for a spec of their own. Saved views and schedules have no roadmap issue, so they can come last or wait.
- **"Preguntar" (generative UI) is in no spec** until mbe-ui#458 decides on it. It would build on spec 2's definitions anyway.

## How to run each one

- **Before `/speckit.specify`:** settle the mbe-ui#458 questions that touch that spec, or carry them into `/speckit.clarify`.
- **Input line:** list:
  - the roadmap issues the spec covers (`mictlanix/mbe-roadmap#NN`);
  - mbe-ui#233 or #238;
  - the artboards it follows, by their repo path (`artifacts/analytics-canvas/Receivables.dc.html` and so on).

  The canvas stands in for the wireframes step, so skip `speckit-wireframes-draft` unless a spec adds a screen the canvas doesn't show.
- **Probe the server first.** Specs 2 and 3 found that the API differs from the canvas in places: missing fields, filters and measures. Probe the routes the spec needs against the test tenant during research. Record each difference as a spec change, and file the missing pieces as one mbe-api issue. Never compute a missing figure on the client.
- **API contract:** point the plan at mbe-api specs 037 and 038, not the legacy reports doc. These rules are settled:
  - the server computes every figure;
  - cost fields are absent without the cost privilege;
  - ratios come as fraction strings;
  - inventory history starts on 2025-02-07.
- **PRs:** write `Closes mictlanix/mbe-roadmap#NN` per the table. Close ui#238 with whichever of specs 3–8 merges last.
- **After merge:** open the manual-checks issue (label `test`). When it closes, tick the walkthrough task, write the Coverage notes in tasks.md, and mark the spec completed in a chore PR.
