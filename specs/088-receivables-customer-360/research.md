# Research: Receivables analytics and Cliente 360 (spec 088)

**Sources:**
- the probe of test.api on 2026-12-18, as admin and as `qa083` (`MBE_QA083_*`: right 18 plus payments, branch 51, without 7);
- the analytics canvas (`artifacts/analytics-canvas/Receivables.dc.html`, `Customer.dc.html`, `Reports.dc.html`, `canvas.json`);
- mbe-api specs 037 and 038, the generated client, and the code of specs 083, 085, 086 and 087.

## R1. The server's receivables figures (probe)

**Measures:** all 12 are in the catalog, family `receivables`, none sensitive.
- **Balances:**
  - `receivable`, `receivable_current`, `receivable_overdue`;
  - `open_orders`, a count of orders, not customers;
  - `credit_limit`, and `credit_utilization`, a ratio that is not additive.
- **Flows:**
  - `credit_sales` (with VAT), `collected_on_credit`, `due_in_period`, `due_collected`;
  - `dso` (days, one decimal) and `cei` (a ratio).

**Dimensions:**
- Balance measures: date, facility, salesperson, customer, payment_terms, `aging_bucket`, `due_bucket` and `sales_agent`.
- `aging_bucket` values: `current`, `1-30`, `31-60`, `61-90`, `90+`.
- `due_bucket` values: `overdue`, `1-7`, `8-30`, `31-60`, `60+`.
- Flow measures: the same, without the two range dimensions.

**Past dates:**
- A past date reads the stored month-end. A date that isn't a month-end rounds down to the previous one, and `definition.start`/`end` hold the date actually used. For example, 2026-11-15 resolved to 2026-10-31.
- Before 2025-01-31 the server answers `analytics.before_history`.
- The catalog's definition says that 2025 month-ends understate the balance by up to $2.79M.

**DSO and CEI:**
- They need a period from a 1st to a month-end or today. Otherwise the server answers `analytics.period_not_month_end`.
- `comparison: previous_period` gives the comparison, change and change %.
- `dso` is null when there are no credit sales. November 2026 on dev has none, so its DSO is null and its CEI is 0.0000.
- September to November: DSO 66.5, CEI 0.6152, due 4,106,341.38, due collected 3,231,137.78, credit sales 9,393,976.23.

**Query shape:**
- There is no paging, only `top` plus an `others` row.
- Range rows come back unordered, with zero ranges left out.
- A by-agent query returns a "(none)" row with a null value and drill `[""]`.
- The dev tenant's overall `credit_limit` is 100,300,430,942,709.00, because of one bogus customer limit.

**Detail kind `receivables`:**
- The rows are the open credit orders at the period's end: id, document_id, folio, date (confirmation), facility, customer, customer_name, salesperson and amount (the balance in base currency).
- `figures`: balance, exchange_rate, due_date, days_past_due, bucket, due_bucket. At a past month-end, days past due and the range are recomputed as of that date.
- `sums.amount`. The flag is `overdue`. A filter on `aging_bucket` works. It sorts by date, amount or document.
- It needs SalesOrders (7) read on top of the family. `qa083` gets 403 `auth.forbidden`.

**Customer route** (`GET /analytics/customers/{id}?start&end&facility`):
- Fields: as_of, customer, customer_name, start, end, and the sections:
  - `sales`: net_sales and refunds; `collected` with the payments family; gross_margin and margin_pct with cost; a previous-period comparison;
  - `receivable` by `aging_bucket`, always today;
  - `top_products`: net sales, top 10 plus `others`;
  - `last_purchase` and `orders_per_month` (12 months to `end`, ÷ 12);
  - `credit_limit` and `credit_utilization`.
- A section is null when the user lacks its family. The route needs the sales or receivables family, otherwise `auth.forbidden`. An unknown customer gives 404 `resource.not_found`.
- It exports through `AnalyticsExportRequest.customer`.

**Scope:** a scoped user is forced to their branch. Naming another branch gives 403 `facility.other_facility` unless the user has 101. For `qa083`, the customer route's sales sections are null (no sales family), its receivable section is scoped to branch 51 (0.00 for the probed customer), and the credit figures are company-wide.

**The refunds detail** with a customer filter works: folio, date, amount and quantity. It needs CustomerRefunds (22) read.

## R2. Collection performance on Cuentas por cobrar

**Decision:** 083's screen keeps one KPI row (the feedback from #446: a list screen has one KPI row and one paged card of breakdowns).
- **Fixed tiles:**
  - Adeudo and Vencido, as in 083;
  - DSO and CEI, each with the server's change against the previous period;
  - Al corriente moves into the paged card.
- **The paged card** holds Al corriente, the four overdue ranges (as in 083), then Vencía en el periodo, Cobrado de lo que vencía and Ventas a crédito.
- **The collection period** is a facet in the filter panel: "Periodo de cobranza". It is written to the URL as `cobranza` and left out for the default, the last complete month.
  - Values: `AAAA-MM` for a complete month among the last 12, `mes` for this month to today, and `3m`, `6m` and `12m` for the last complete months.
  - The DSO and CEI tiles name the period in their tooltip and label ("DSO · nov 2026").
- **One query:** `POST /analytics/query` with dso, cei, due_in_period, due_collected and credit_sales, with `comparison: previous_period`, the screen's branch and agent filters, and the period. It is asked only when the period, branch or agent changes, not on paging or sorting.
- **No right:** without 18 or 46 there are no collection tiles. The 083 route itself needs 18, so in practice the tiles show to everyone who can open the screen.
- **Compact tier:** 083's `FactStripRow`, which already lists every figure as wrapping facts, gains the five collection figures after the aging ones.

**Rationale:**
- The canvas draws a second band of five cards. The user's standing feedback is one KPI row per list screen.
- DSO and CEI are the two figures to watch, so they get fixed tiles. The amounts are breakdowns, so they go in the paged card.

**Alternatives:**
- A second KPI band, as on the canvas. It breaks the one-row rule.
- A collapsible section. It hides the figures and adds a control the design doesn't have.

## R3. Tapping aging and overdue figures

**Decision:** with SalesOrders (7) read and a receivables right, these open the receivables detail (085's drill-down) at today:
- **In the table**, a customer's 1–30 … 90+ cells, Al corriente and Vencido, with `customer` and the row's range: an `aging_bucket` filter for a range, `aging_bucket=current` for Al corriente, the `overdue` flag for Vencido.
- **In the KPI row**, the tiles Vencido, Al corriente and each range, with the screen's branch and agent filters.
- **The row tap** still opens the account.

Without 7, the cells are plain text and the tiles have no tap.

**Rationale:** the detail's `sums.amount` is the same balance, so the list adds up to the cell (SC-002).

## R4. Export from Cuentas por cobrar

**Decision:** "Exportar…" sits in `CatalogFilterBar`'s actions. 087's Kardex put it there, and §VI leaves app-bar actions empty.
- It exports the receivables detail at today with the screen's filters: branch, agent, customer, and the `overdue` flag when "Solo vencidos" is on.
- It goes through `showAnalyticsExportDialog` with a `DetailExportSource`.
- It needs 7, so it is absent without it.

**Rationale:**
- `/accounts-receivable` has no export.
- The open credit orders are what §33's printed report listed.

## R5. The balance at a past month-end

**Decision (clarification):** the list stays today's balance. Reportes › "Cartera al cierre de mes" opens Explorar with:
- `receivable`, `receivable_current` and `receivable_overdue` by `customer` × `aging_bucket`;
- the period Mes pasado, whose end is the last month-end;
- top 100 with Otros.

Explorar already shows the scope line with the date used. Two Explorar changes go with it:
- **2025 note:** a note when the end is in 2025, shown when a receivables balance measure is chosen. The text is from the app's strings, never the server's English definition.
- **Past dates:** a past date that isn't a month-end is accepted, and the scope line shows the server's date.

The list's "Saldo al" waits for mbe-api (R15).

## R6. Explorar changes

- **Range order and labels:** rows keyed by `aging_bucket` are shown in the order current, 1-30, 31-60, 61-90, 90+, and `due_bucket` rows in the order overdue, 1-7, 8-30, 31-60, 60+, both in the mapper. They are labelled "Al corriente", "1–30 días" and so on, and "Vencido", "1–7 días" and so on. Rows are reordered, never re-added. `// simplified:` comment until the server orders them (R15).
- **Cell taps** (`kMeasureDetail`):

  | Measure | Opens |
  |---|---|
  | `receivable` | `receivables` |
  | `receivable_overdue` | `receivables`, flag `overdue` |
  | `receivable_current` | `receivables`, filter `aging_bucket=current` (`MeasureDetail` gains an optional fixed filter) |

  All three reconcile with `sums.amount`. `open_orders` opens the same list and doesn't reconcile, because it is a count. Flow measures stay unmapped.
- **Rights:** `canOpenDetail(receivables)` needs 7 read plus a receivables right (18 or 46).
- **Drill-down columns:**
  - Folio (frozen), Fecha, Sucursal, Cliente, Vendedor;
  - Saldo, Vencimiento, Días vencido, Rango.

  The sum tile is "Saldo". `receivables` joins `kBuiltDetailKinds`. A row opens its sales order through 085's order link.
- **Customer rows:** in a row keyed by `customer`, the customer's name links to Cliente 360 when the user can open it. Explorar has no row menu, so a link in the label cell is the smallest change.
- **The "(none)" agent row** is labelled "Sin agente". Its drill is `[""]`, so its cells aren't tappable.

## R7. Cliente 360: route and layout

**Route:** `/analytics/customers/:customerId`, pushed rather than a shell branch, like `analyticsDetailPath`.
- Its `_routeGate` clause sits before the `/analytics` prefix clause and needs any read pair of the sales or receivables family.
- URL keys: `desde`, `hasta` and `sucursal`, left out at their defaults. The default period is the last 12 months: from the 1st of the month 11 months back to today.

**Header:**
- `RecordBackButton` and the customer's name as the title.
- A subline with the code (mono) and the credit days, read from the customer record when the user has Customers (2) read; without it, the name only.

**Filter row:** "Periodo" offers Últimos 12 meses, Este año, Mes pasado and Personalizado (085's period chips and picker). Sucursal is shown only to a user who sees more than one branch. "Exportar…" sits in the bar's actions.

**One KPI row:**
- Ventas netas, with its change;
- Devoluciones;
- Pagos recibidos, only when the section has `collected`;
- Margen, only when present (cost);
- a paged card with Última compra (date, mono) and Pedidos por mes.

Ventas netas and Devoluciones tap into orders and refunds through `kMeasureDetail` and `canOpenDetail`, filtered by customer and period.

**Sections:**
- **Antigüedad del saldo (hoy):** a card labelled "Saldo a hoy" with the five ranges in fixed order. Each range opens its orders (R3). A share bar is drawn only from the server's `share` values, never computed.
- **Productos más comprados:** a table of Código, Producto and Ventas netas (no units, R15), with Otros.
- **Devoluciones:** with 22, a table of Folio, Fecha and Monto from the refunds detail for the customer and period, 10 per page. A row opens the refund.
- **Crédito:** a card with Saldo, Límite de crédito, Uso del crédito, Vencido and the link "Ver cartera del cliente" to 083's account (with 18). For a branch-scoped user, a note says the limit and use are company-wide (R1).
  - Regular tier: it sits in a right column.
  - Compact tier: it sits after the KPI row.

**Missing sections:** a section the server returns as null is absent. A user with only the receivables family sees the aging and credit sections and no sales cards.

**Export:** a new `CustomerExportSource(AnalyticsCustomerRequest)`. The file name is `cliente-<code or id>-<from>-<to>`.

## R8. Entry points to Cliente 360

| Entry | How |
|---|---|
| Cuentas por cobrar | A trailing "360" `IconButton` column (`receivables_360_<id>`), shown when the user can open Cliente 360 |
| The customer's account | A "Cliente 360" button in `_StatementActions`' `Wrap` |
| The customer record | A "Ver análisis" link at the top of `CustomerForm`'s body, for an existing customer, when the user can open it. The app bar stays empty (§VI). |
| Explorar | The customer label link (R6) |
| Reportes | The Cliente 360 entry (R9) |

## R9. Reportes: "Clientes y cobranza"

`ReportGroup.cobranza` comes after Inventario.

| id | Target | Listed when |
|---|---|---|
| `receivables_aging` | `ScreenTarget('/sales/receivables')` | 18 read |
| `collection_performance` | `ScreenTarget('/sales/receivables')` | 18 read |
| `receivables_month_end` | `ExploreTarget` (R5) | the catalog has the three balance measures |
| `credit_collection_by_month` | `ExploreTarget`: credit_sales, collected_on_credit, dso and cei by date (month), the last 12 complete months | the catalog has them |
| `customer_360` | a customer choice, then push `/analytics/customers/<id>` | can open Cliente 360, and can pick a customer (Customers 2 read) |

Two changes make the last entry possible:
- `ScreenTarget` gains optional `needs`. The `location` becomes a builder from the chosen `ReportChoice`.
- `showReportChoiceDialog` takes the needs to show, so Cliente 360 asks for the customer only.

On Desempeño de cobranza: the KPI row is always at the top of the screen, so there's nothing to scroll to. Its entry differs from Cartera por antigüedad by its title only. It stays because legacy §34 and the canvas list it on its own.

**Monthly trend:** dso and cei by date use whole months, which the server accepts. mbe-api#386 (the server ignores the date grain) affects this report. If it is still open at implementation, the report falls back to the period's totals and notes the issue.

## R10. Rights

| Area | Needs |
|---|---|
| Cuentas por cobrar | 18 read, as in 083 |
| Collection tiles | 18 or 46 read |
| Receivables drill-down and its export | 7 read and (18 or 46) read |
| Cliente 360 | any read pair of the sales or receivables family |
| Cliente 360's subline | Customers (2) read |
| Cliente 360's refunds | 22 read |
| "Ver cartera del cliente" | 18 read |
| Margen | cost, as the server sends it |

A missing right means the control or section is absent.

## R11. Errors

Codes of newly called routes:
- **`GET /analytics/customers/{id}`:**
  - `resource.not_found`: the screen shows "Cliente no encontrado";
  - `auth.forbidden`;
  - `facility.other_facility`;
  - `analytics.period_invalid`, `analytics.before_history`.
- **`POST /analytics/detail` (receivables):** codes already covered.
- **`POST /analytics/query` (collection):** `analytics.period_not_month_end`, already localized in 086.

`code-scope.tsv` gains the customer route on those codes.

## R12. Test accounts

| Account | Rights | Use |
|---|---|---|
| admin (`MBE_POS_*`) | everything | |
| `qa083` (`MBE_QA083_*`) | 18 plus payments, branch 51, no 7 | figures without taps, scoped figures, Cliente 360 without sales sections |
| `qa085sales` (`MBE_QA085SALES_*`) | sales family, no receivables | Cliente 360 without aging, credit or collection reports |
| `qanoaccess` | none | |

None has 7 without 18. Admin covers the drill-downs.

## R13. Layout and §VI

- **Cuentas por cobrar** stays a list screen: filter row, one KPI row, list, pagination.
- **Cliente 360** is a record view, not a list. Its filter row holds the period and branch, then the KPI row and sections, in one vertical scroll. Its tables are bounded (10 rows plus Otros, and 10 refunds per page), each scrolling sideways inside itself on a phone.
- **No inline chips:** the period uses 085's period chips, the same recorded exception as Tablero.

## R14. Data oddities

The absurd overall credit limit and the "(none)" agent row are shown as the server sends them, apart from the "Sin agente" label. Neither is filtered on the client. Both go to mbe-api (R15).

## R15. mbe-api request

mictlanix/mbe-api#388, filed 2026-12-18: "Receivables and customer analytics: fields the back office needs". It asks for:
1. an as-of date on `GET /accounts-receivable`;
2. units in the customer route's `top_products`;
3. purchase frequency in days;
4. a past-date balance in the customer route;
5. credit figures that follow the facility scope, or are documented as company-wide;
6. a fix for the credit-limit total and the "(none)" agent row;
7. aging rows in a fixed order with explicit zeros.

The UI works without any of them, as R2–R9 describe.
