# Research: Payments analytics and CSV downloads (spec 089)

**Date**: 2026-12-18. **Probe**: the dev server as admin (`MBE_POS`), scripts in the session scratchpad (`p089a.py`–`p089d.py`), reusing `tool/seed_test_accounts.py`'s `Api` and `read_env`.

## R1. What the server offers (probe)

**Routes** (live `openapi.json`):
- `GET /customer-payments` takes `customer`, `search`, `cash_session`, `facility`, `date_from`, `date_to`, `method`, `verified`, `skip`, `limit`. **No `salesperson`**, and its rows carry no salesperson.
- `POST /analytics/exports`, `GET /analytics/exports/{id}`, `GET /analytics/exports/{id}/file`. **No route lists the caller's exports.**
- Detail kinds: `orders`, `lines`, `refunds`, `credit_notes`, `payments`, `stock`, `movements`, `receivables`, `invoices`, `uninvoiced_lines`, `purchases`, `commission_lines`.

**Payments measures** (catalog, family `payments`, all additive flows): `collected` (money), `payments` (count), `refunds_paid_out` (money), `store_credit_issued` (money). Each groups and filters by `date`, `weekday`, `hour`, `facility`, `salesperson`, `cash_session`, `customer`, `customer_type`, `payment_method`.

**Queries** (November 2026, admin, every branch):
- By `payment_method`: NA (0 payments, 0.00), CASH (1, 1.00, refunds 96.00), EFT (8, 8.00), CREDIT_CARD (4, 4.00); totals 13 payments, 13.00 collected, 96.00 refunds paid out. `others` is null.
- Labels are the server's codes (`CASH`, `EFT`, `CREDIT_CARD`, `GIVING`, `DEBIT_CARD`, `NA`); the key's `value` is the method's code as a string.
- By `facility` and by `salesperson`: one row each (CMZU; "Administrador del Sistema", the cashier).
- `comparison: "none"` is refused (422 enum); leaving `comparison` out gives no comparison.
- A `payment_method` filter of `3` gives 8 / 8.00 and the totals' `drill` echoes the filter.
- A `cash_session` filter value `""` selects "none".
- No history limit for payment flows: June 2024 answers. A period longer than five years is `analytics.period_invalid` (`max_days` 1826).
- March 2025, branch 51, by method: CASH 305 / 1,969,580.62; EFT 99 / 3,394,472.85; CREDIT_CARD 10; GIVING 12; DEBIT_CARD 6.

**Detail `payments`**: `flag=collected` November → total 13, `sums.amount` 13.00 (equals `collected`); with `payment_method=3` → 8 / 8.00; `flag=paid_out` → 3 / 96.00. Items carry `id`, `document_id` (the payment), `folio`, `date`, `facility`, `customer`, `customer_name`, `salesperson`, `amount`, `payment_method`. **No reference, cash session, verified or currency.**

**The list vs the summary**: `GET /customer-payments` for November has **17** payments; `payments` counts **13**. The list includes store credit applications and other non-collected classes; the detail with no flag also lists 17.

**Exports**: `POST /analytics/exports` with a `payments` detail in CSV → 202 with `status: ready` at once, `row_count` 17, `expiry_time` 24 h later, `download_url`. The file is `attachment; filename="11.csv"`, UTF-8 with BOM. Header: `document_id,folio,date,facility,customer,customer_name,salesperson,product_code,product_name,quantity,amount,cost,margin,payment_method`, then a `TOTAL` row. Branch, salesperson and payment method are ids or codes, not names; product columns are empty.

**Detail `lines`**: items carry order (`document_id`, `folio`), date, facility, customer and name, salesperson id, product and code and name, quantity, amount, cost, margin (cost privilege). **No unit price, discount or taxes**, although `sums` has `discount`.

**Detail `purchases`**: PO lines with `date`, facility, warehouse, product, quantity, amount, and in `figures` supplier and name, unit price, previous price, change, change %, **received**. `sums` has `amount`, `quantity`, `received`.

## R2. The Pagos summary: one query

**Decision**: one `POST /analytics/query` with measures `payments`, `collected`, `refunds_paid_out`, one dimension (`payment_method` or `facility`, per "Ver por"), no comparison. The response's `totals` feed the KPI row and its `rows` the paged group.

**Period**: the list's date range (`date-from`, `date-to`). With no range, no query runs and the summary area reads "Elige un periodo para ver el resumen" (clarification Q1).

**Filters it follows** (clarification Q1):
- **Branch:** the facility scope passes the user's facility (an admin otherwise gets every branch). The all-facilities scope omits `facility` when the user is an admin or holds 101; otherwise the server forces their branch, so the summary covers their branch only and its caption says so.
- **Customer** → `customer` filter; **payment method** → `payment_method`; **cash session** → `cash_session`. In the all-facilities scope these facets are already dropped by `PaymentsFilter` (spec 055 FR-012), so the summary drops them too.
- **Not expressible:** Verificación and the search box (customer name or reference). When either is active, the caption names it ("El resumen no aplica: Verificación, búsqueda").

**Rationale**: one round trip; totals and rows agree by construction. **Alternatives**: a second no-dimension query for the KPI row (redundant); computing totals from rows (forbidden, and wrong with `others`).

## R3. "Ver por"

**Decision**: a filter-panel facet "Resumen por" with Forma de pago (default) and Sucursal, URL key `resumen` (`metodo` | `sucursal`, absent = método). Sucursal is offered only when the summary can span branches (all-facilities scope, admin or 101). An address naming `sucursal` where it isn't offered reads as método.

**Rationale**: §VI puts facets in the panel; 088 put its period there. **Alternative**: a toggle inside the KPI group (the canvas's place); `KpiTileGroup` has no slot for it and a bespoke control breaks §V.

## R4. Drill-down

**Decision**: 085's drill-down (`analyticsDetailPath`) with a `DetailQuery` of kind `payments`:
- Cobrado and Pagos → `flag=collected` (the contract's mapping: collected → `sums.amount`, payments → `total`);
- Reembolsos pagados → `flag=paid_out`;
- a group tile → `flag=collected` plus that row's `payment_method` or `facility`;

each with the summary's period, branch and filters. Offered when `canOpenDetail(payments)` holds (payments family plus CustomerPayments read, 8). Zero figures are inert. Rows open `/customer-payments/{document_id}` as 085 already does.

## R5. Exportar… on Pagos

**Decision**: `DetailExportSource` of kind `payments` with no flag (every payment class, the 17 the list shows) and the list's period, branch and expressible filters. Shown in the filter row (as 088), with a period, the payments family and CustomerPayments read, and **only when every active list filter is expressible** (no Verificación, no search): otherwise the file would hold rows the list hides. A refusal (`auth.forbidden` with 113 required, for an unfiltered multi-day export by a user without 113) shows its localized message.

## R6. Vendedor (salesperson)

**Decision** (clarification Q2): not built in this spec unless `GET /customer-payments` gains `salesperson` before `/speckit-tasks`. Requested in R14. When it ships: a `CatalogEntityPicker<EmployeeListItem>` over every employee (the payment's salesperson is the cashier, who may not be flagged as a salesperson), URL key `vendedor`, feeding the list's `salesperson` and the summary's `salesperson` filter.

## R7. Descargas CSV

**Route and gate**: `/analytics/downloads`, a new shell branch (index 49) and an Análisis destination after Explorar, gated `PrivilegeGate(downloadCSVFiles, read)`. Its `_routeGate` clause precedes the `analyticsPath` prefix clause.

**Screen**: Desde/Hasta (default last complete month), Sucursal (admin or 101: Todas or one; others: their branch, fixed), three cards, Exportaciones recientes.

**Files** (each a CSV `DetailExportSource` over the range and branch, no other filter):

| Card | Detail kind | Shown with | File name |
|---|---|---|---|
| Ventas | `lines` | 7 read + sales family | `ventas_<desde>_<hasta>.csv` |
| Pagos | `payments` (no flag) | 8 read + payments family | `pagos_<desde>_<hasta>.csv` |
| Compras | `purchases` | 20 read + purchases family | `compras_<desde>_<hasta>.csv` |

Each card's description lists what the server's file holds today (R1), not the canvas's wish list; the gaps are requested (R14).

**Download**: start the export through the analytics repository and 085's `ExportTracker`; a `ready` answer saves the file at once through 085's file saver; a pending one shows "Se está preparando; aparecerá abajo" and lands in the list.

**Exportaciones recientes** (clarification Q3): the tracker's jobs for this session, newest first, from any screen. Status: pending or running → Preparando; ready and `expiry_time` in the future → Listo (Descargar); ready and expired → Vencido (Repetir); failed or gone → Falló (Repetir). Repetir starts the job's source again, so the tracker gains `sourceOf(jobId)`. A caption: "Se conservan 24 horas, solo para ti. Se muestran las de esta sesión."

## R8. Reportes

Two groups after Clientes y cobranza:
- **Pagos recibidos:** "Pagos recibidos" → Pagos with the last complete month (needs 8 read); "Resumen por forma de pago y sucursal" → Explorar, Cobrado and Pagos by payment method and branch (needs the payments family; #621).
- **Descargas:** "Ventas, pagos y compras en CSV" → Descargas CSV (needs 113).

Through 088's `ScreenTarget` with needs. Reportes itself stays gated on any measure family (086 R2): a user with only 8 and 113 reaches Pagos and Descargas from the menu, not Reportes.

## R9. Rights

| Piece | Needs |
|---|---|
| Pagos list | unchanged (054) |
| KPI row, group, caption | payments family (33 or 109) |
| Tile taps | + CustomerPayments read (8) |
| Exportar… | payments family + 8 |
| Resumen por Sucursal | all-facilities scope + (admin or 101) |
| Descargas CSV | 113 |
| Each card | its row in R7 |

All absent, not disabled.

## R10. Errors

Codes already localized (058): `analytics.period_invalid`, `facility.other_facility`, `auth.forbidden`, `resource.not_found`. The routes are already in `code-scope.tsv` from 085 (query, detail, exports). No new route is called.

## R11. Layout

Pagos keeps its structure: filter bar, then (new) the KPI row with its group and caption, then the table. At the compact tier it becomes one `CustomScrollView` with the table shrink-wrapped, as 087 and 088 did (§VI one vertical scroll). Descargas CSV is one scroll: the range row, the cards (a wrap at regular width, a column at compact), the recent table (`DataTableView`, compact facts at phone width).

## R12. Test accounts

- **admin** (`MBE_POS`): everything.
- **qa089payments**: CustomerPayments read (8) without 33/109: list without summary.
- **qa089downloads**: 113 + 8 + 33, without 7 or 20: Descargas with only the Pagos card; Exportar… on Pagos.

Seeded by a scratch `seed()` call (standing OK), not the repo seed list.

## R13. Data oddities

- Payment method labels are codes; the app labels them with `paymentMethodLabel(l10n, code)` from the key's `value`, as Explorar does. NA reads "No aplica".
- The server returns zero rows (NA); they show as sent and are inert.
- The list counts every payment class; the summary counts collected money (FR-007's caption).
- CSV files carry ids and codes, not names (R14).

## R14. mbe-api request (filed as mictlanix/mbe-api#394, 2026-12-18)

1. `GET /customer-payments`: a `salesperson` filter (the cash session's cashier, as analytics defines it) and the salesperson's id and name on each row.
2. `GET /analytics/exports`: the caller's own exports (status, rows, expiry, source summary), newest first, so a background export survives a new session.
3. Detail and CSV columns for bulk files (legacy §38):
   - `payments`: reference, cash session, verified, currency;
   - `lines`: unit price, discount, taxes, the order's confirmation date;
   - every CSV: names beside ids (branch, salesperson, payment method label).
4. A file name in `Content-Disposition` that says what it holds (today `11.csv`); the app names its own saves, so this is a nicety.
