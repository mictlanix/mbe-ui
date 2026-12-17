# Research: Stock and kardex analytics (spec 087)

Facts come from three sources:
- the code on `087-stock-kardex-analytics`, which includes the merged specs 071, 085 and 086;
- the generated client in `lib/generated/openapi`;
- a read-only probe of test.api on 2026-12-17, as admin and as the no-cost accounts `qa071k`/`qa071s`, using the scripts `p087a.py` to `p087e.py`.

The contract is mbe-api `specs/038-analytics-operations/contracts/api.md`.

## R1. Existencias reads the analytics stock list

**Decision:** Existencias's list is `POST /analytics/detail` with kind `stock`. That is the clarification answer. The request sets:
- `end` to the Al día date, and `start` to the same day;
- a `warehouse` filter, left out for "Todos los almacenes";
- a `product` filter from the product picker;
- the chip's `flag`;
- `sort`, `skip` and `limit` 50.

**What the probe showed**:
- **Paging:** `limit` is 1–100; above that the server answers 422.
- **Text search:** none. Unknown keys such as `search` are ignored silently.
- **Sort:** `date` (last movement), `amount` (on hand) and `document` (code), each with an optional `-`.
- **Items:** each item carries:
  - `product_code`, `product_name` and `warehouse`;
  - `quantity` (on hand), and `cost` (cost privilege only);
  - `figures.values`: `on_hand`, `reserved`/`available` (null on a past day), `in_transit`, `velocity`, `cover`, `reorder_point`, `suggested`, `last_movement`, and `value` (cost privilege only).
- **sums:** `quantity`, `suggested`, and `value` (cost privilege only).
- **total:** the pair count.
- **No cost privilege:** `cost`, `figures.value` and `sums.value` are absent, not null.
- **Without a warehouse filter:** the list holds every warehouse. A branch-scoped user is limited to their own branch silently.
- **A past day:** `end` alone decides it. Before 2025-02-07 the server answers 422 `analytics.before_history` with `{history: "stock", requested, earliest}`.

**Rationale:** only this route has the past day, the value, the cover, the suggested quantity and the flags.

**Alternatives:** keep 071's `GET /stock` and add the analytics figures to its rows. The user rejected it in clarification, because the chips and the past day couldn't cover the whole list.

**Consequences, recorded as spec changes**:
- **Search becomes a product picker** in the filter panel. §VI says to omit the search control where there is no text search. Text search is requested from mbe-api (R14).
- **"Mostrar sin existencia" goes away.** The unflagged list is "every pair with stock, sales or reservations", and the server has no switch for it. A pair with no stock and no activity isn't listed.
- **Por recibir** shows `in_transit`.
- **Sorting** offers only the server's three keys, in the filter panel: código, existencia and último movimiento.

## R2. KPIs and chip counts

**Decision**:
- **KPIs:** `POST /analytics/query` with these measures (one request for all warehouses; two for one warehouse, see Turnover below):
  - `stock_value`, `stock_cost_coverage`, `on_hand`, `suggested_quantity`;
  - `turnover`, over the 365 days ending on Al día.
  - `start` is Al día − 365 days and `end` is Al día. Balance measures return their value at the end of the range, which the probe confirmed matches the stock list's `sums`.
  - The query carries the same warehouse filter as the list, except for turnover.
- **Chip counts:** each count is the `total` of a stock list with that chip's flag and `limit` 1. The six chips make six small calls: Todo, Por reabastecer, Agotados, Sin movimiento, Lentos and Sin costo.
- **"Sin costo (N productos)":** this KPI is the `uncosted` count. The server has no count measure for uncosted pairs, only `uncosted_quantity`, which is a quantity.

**Rationale:** the probe matched every query figure to the list's `sums` and `total`: on hand, value, suggested, stock-out pairs and below-reorder pairs. Using the list's own `total` for every chip keeps a count and its list from ever disagreeing.

**Turnover:** the server can't split it by warehouse. With a warehouse filter it answers `analytics.dimension_not_applicable`; its dimensions are date, facility, product, brand, model and label. So:
- for a chosen warehouse, Rotación shows the turnover of that warehouse's branch, labelled "Rotación de {sucursal}". A request has one filter set, so this is a second query with `facility` instead of `warehouse`;
- for "Todos los almacenes" it shows the turnover for everything the user sees.

This is recorded as a spec change, and turnover per warehouse is requested (R14).

**Alternatives:** count chips from query measures. Only stock-out and below-reorder have count measures; dead, slow and uncosted don't.

## R3. Cover, stock-out and slow labels on each row

**Decision:** the stock list's items carry no flags, so the row labels come from the item's own figures. These are the server's published rules (mbe-api R5) at the default thresholds, which are the only ones the stock list uses:
- **Agotado:** `velocity` > 0 and `available` ≤ 0. On a past day `available` is null, and the label shows only in the Agotados chip.
- **Below reorder (highlight and Sugerido):** `suggested` > 0.
- **"· lento":** the Lentos chip, or `cover` > 180 when it isn't dead.

When a chip is chosen, every row has that chip's flag, so the label follows the chip and no rule is applied. This is marked `// simplified: per-row flags derived from the server's figures at the default thresholds; drop when mbe-api sends item flags (R14)`.

**Rationale:**
- no figure is computed: a label is chosen from figures the server sent;
- the thresholds used are the ones the server applies to this list;
- the Sugerido column and the total come straight from the server.

**Alternatives:** labels only inside a chip's view. That loses the canvas's mixed view in Todo.

## R4. Kardex reads the analytics kardex

**Decision:** Kardex reads `GET /analytics/kardex`:
- `skip`/`limit` 50 per page; the server's maximum is 500;
- no range cap;
- `start` from 2025-02-07.

The probe showed:
- **The response** holds `opening`, `closing`, `total` and `unit_cost` (cost privilege only).
- **Each row** holds `date`, `movement_type` (an int), `source`, `reference`, `document_id`, the signed `quantity`, `balance`, and `value`.
- **The row's `value`** is the running balance at today's unit cost. For example, 2035 × 9.20 = 18,722.00. It is not the movement's value.
- **Paging:** `skip` continues the balance correctly.
- **Errors:**
  - `analytics.before_history` before the history start;
  - `kardex.range_reversed` for a reversed range;
  - `facility.other_facility` (403) for another branch's warehouse.

**The kardex returns no totals in or out**, so the cards Entradas and Salidas come from `POST /analytics/detail` with kind `movements`, over the same product, warehouse and range, with `limit` 1. Its `sums.units_in` and `sums.units_out` are the whole range's totals. The probe checked that opening + net equals closing.

**What the cards and columns show**:
- **Cards:**
  - Saldo inicial = `opening` (quantity);
  - Entradas = `units_in`;
  - Salidas = `units_out`;
  - Saldo final = `closing` (quantity).
- **With the cost privilege:**
  - a fifth card, "Costo unitario actual" = `unit_cost`, or "Sin costo" when null;
  - a column "Saldo valor" = the row's `value`, empty when null.
- **No opening or closing value, and no "Valor del movimiento":** the server doesn't send them, and they're requested (R14). This changes the spec. FR-011's Costo unitario column becomes one card, because it's the same for every row, and Valor del movimiento waits for the server.
- **Documento:** the analytics row has `document_id` and the movement type, but not 071's folio or facility. The cell shows the type's name and the document number (`entityRef`). It links through 071's `kardexDocumentRoute` with a document reference built from the type and id. A sales order still resolves through `orderLinkTargetProvider`.
- **Origen:** 071's `kardexSourceLabel(l10n, movement_type)`.

**Rationale:**
- the server pages and has no range cap (FR-010);
- every figure shown is one the server sent (FR-012).

**Alternatives:** keep 071's `GET /kardex` for quantities and add the analytics kardex for value. That would mean two calls with two paging models and a 366-day cap on one of them.

**Removed from 071:** `kardexMaxRangeDays`, the `tooLong` state, its message and its tests. The client-side paging goes as well.

## R5. Values are at today's cost

The probe showed that `value` at a past day and in the kardex use the product's current cost. The scope line under the KPIs, and the kardex's cost card, say "al costo actual", so a past day's value isn't read as its historical cost.

## R6. Movements summary is a Reportes entry into Explorar

**Decision (clarification):** "Resumen de movimientos" opens Explorar with:
- measures `movement_documents`, `units_in` and `units_out`;
- dimensions `facility` × `movement_type`;
- the period Mes pasado.

**Probe:**
- `movement_type` keys come back with `label` set to the bare number ("12"), so Explorar names them with `kardexSourceLabel` when the dimension is `movement_type`.
- The catalog has no movement value measure, so the spec's value goes. This is recorded as a spec change and requested (R14).

## R7. Explorar cells into their lists (US7)

Add to `kMeasureDetail`:

| Measure | Detail | Flag | Reconciles |
|---|---|---|---|
| `units_in`, `units_out`, `movement_documents` | `movements` | none | `units_in` and `units_out` equal `sums`; `movement_documents` doesn't (`total` counts entries) |
| `dead_stock_quantity`, `dead_stock_value` | `stock` | `dead` | yes (`sums.quantity`, `sums.value`) |
| `slow_stock_quantity`, `slow_stock_value` | `stock` | `slow` | yes |

**Other changes:**
- `canOpenDetail(movements)` needs Kardex (32) or Store movements (99) read.
- `movements` joins `kBuiltDetailKinds`, with columns:
  - fecha, documento (folio from the detail item);
  - origen, almacén, producto;
  - cantidad (signed), and sums units in, out and net.

## R8. Reportes gains an Inventario group

`ReportGroup.inventario` gets eight entries. A new `ScreenTarget(location, gate)` joins the sealed `ReportTarget`; its `needs` are empty. It plugs into `ReadyReport.listed` and `ReportsScreen._open`, which both switch exhaustively.

| id | Target | Listed when |
|---|---|---|
| `stock_valued` | `ScreenTarget('/inventory/stock')` | 67 and cost |
| `stock_reorder` | `/inventory/stock?vista=reabastecer` | 67 |
| `stock_outs` | `/inventory/stock?vista=agotados` | 67 |
| `stock_dead` | `/inventory/stock?vista=sin_movimiento` | 67 |
| `stock_slow` | `/inventory/stock?vista=lentos` | 67 |
| `stock_turnover` | Explorar: `turnover`, `days_of_inventory` by `facility`, last 12 months (custom range) | the catalog has both (sensitive, so cost) |
| `kardex` | `ScreenTarget('/inventory/kardex')`, which asks for the product | 32 |
| `movements_summary` | Explorar (R6) | the catalog has the three measures |

## R9. Existencias's address

The keys are:
- `almacen`: the warehouse id, or `todos`. 071's `warehouse` key is still read, so old links keep working;
- `al`: the day, left out for today;
- `producto`: the product id;
- `vista`: the chip, one of `reabastecer`, `agotados`, `sin_movimiento`, `lentos` or `sin_costo`; left out for Todo;
- `sort`, and `page`.

The POS-warehouse starting default from 071 stays.

## R10. Layout and §VI

**Existencias regular tier:**
- the filter row: the warehouse and day summary, plus the tune button, which opens the panel holding the warehouse, Al día, product, sort and the Parámetros link;
- the chip row with counts;
- the KPI row on one line, with the scope line;
- the table with a total row;
- pagination.

**The chip row breaks §VI**, which keeps chips out of the filter row and inside the panel. This is recorded under Complexity Tracking, as 085's period chips were. The chips are views of the list, each with a count, and the canvas and SC-003 ("one tap from Existencias") need them visible.

**Compact tier:**
- the chips scroll sideways in one row;
- the KPIs wrap into two rows of two;
- the table keeps Código frozen and scrolls inside itself.

**Kardex:**
- the four cards, five with the cost card, sit on one row on wide screens and wrap two by two on compact;
- the table scrolls inside itself.

## R11. Rights

- **Existencias:** Warehouse stock report (67) read, as today.
- **Kardex:** Kardex (32) read, as today.
- **Cost:** value, cost coverage, the Sin costo count, Rotación, the Sin costo chip and the kardex's cost card and Saldo valor need `holdsCost` (37, 38 or 39 read, or administrator).
- **Without cost:** the server sends no value keys, and the app shows no column, KPI or chip for them.

## R12. Errors

Every code each newly called endpoint can return must have a message (§III Coverage). `/analytics/kardex` can return:
- `analytics.before_history` (already localized);
- `kardex.range_reversed` (already localized in 071);
- `facility.other_facility`, `auth.forbidden`.

`/analytics/detail` with kind `stock` or `movements` adds no new codes.

**`code-scope.tsv`:** add `GET /analytics/kardex` to the routes of those four codes.

**`kardex.range_too_long`:** it no longer comes from these screens. It stays in the catalog, because 071's route still exists.

## R13. Test accounts

**For cost tests:** admin (`MBE_POS_*`).

**For no-cost tests:** `qa071k` (32) and `qa071s` (67). They are branch-scoped and have no cost, and their keys are confirmed absent.

**Not usable:** `qa085sales` is refused on every inventory route, so it can't serve as a no-cost inventory account.

## R14. mbe-api requests (to file, §III: never patched here)

One issue, "Stock list and kardex: fields the back office needs", asking for:
1. text search on the stock detail;
2. per-item flags on the stock detail, to drop R3's derivation;
3. kardex: a value per movement, the opening and closing value, and in/out totals for the range;
4. turnover and days of inventory by warehouse;
5. a value measure for movements;
6. `movement_type` labels as names, not numbers;
7. stock detail sort by value, cover, suggested and name.

The UI works without any of them, as R1–R7 describe.
