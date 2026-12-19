# Research: Commissions analytics (spec 090)

**Date**: 2026-12-19. **Probe**: the test API as admin (`MBE_POS`), as `qa090agent` (commission agent, no grants) and as `qa090commissions` (112 read only, branch 51). Scripts in the session scratchpad (`probe090*.py`), reusing `tool/seed_test_accounts.py`'s `Api`, `read_env` and `seed`. mbe-api source read at `c6b8903`.

## R1. What the server offers (probe)

**Catalog** (family `commissions`, gated on 112): `commission` (money), `commission_base` (money, line price after discount with VAT × quantity), `commission_lines` (count). All additive flows, grouped and filtered by `date`, `facility`, `salesperson`, `customer`, `product`, `label`, `commission_participation`, `commission_status`.

**Queries** (August 2026, admin):
- By `salesperson`: 6 agents; each equals spec 078's month (`GET /commissions/periods/2026/8`) summed per agent, to the cent and in line count. Total 167,871.50, 941 lines.
- By `label`: 14 rows, one with `value: null`, label `(none)`, drill `[""]` (19 lines, 0.00). `others` is null.
- By `commission_participation`: CLIENTE VITALICIO 165,095.03 / 679; CANALIZACIÓN 0.00 / 170; ATENCIÓN EN CAMPO 2,776.47 / 92. Names are the server's.
- By `date` (grain month) × `commission_status`, April–September: one row per month, each `provisional` or `closed`. July and August are provisional, September closed (it was closed and paid on the test tenant).
- Months with no lines (October–December) are absent from the rows; the totals read 0.00.
- Rows come ordered by the server (agents in id order, labels by amount).

**Detail `commission_lines`**: items carry `id` (the order line), `document_id` (the order), `folio`, `date` (paid date), `facility`, `customer`, `customer_name`, `salesperson` (id only), `product`, `product_code`, `product_name`, `quantity`, `amount`. `figures.values` holds `month`, `status`, `movement` (sale or refund), `label`, `label_name`, `label_rate`, `participation`, `participation_name`, `participation_rate`, `rate`, `price`, `base`, `share`, `amount`. `sums` holds `amount` and `base`. Filtered by `label` 1, by participation 1 and by salesperson 17, `total` and `sums.amount` equal the query's lines and commission each time. `label=""` selects the unlabelled lines; `label=none` is a 422.

**Export**: `POST /analytics/exports` with a `commission_lines` detail in CSV → 202, `ready` at once (941 rows for admin, 232 for the agent).

**Spec 078's month** (`GET /commissions/periods/{y}/{m}`): totals per agent and label, and the lines. **No base**, no participation grouping and no status series. Its routes require 112 (403 `auth.forbidden` for the agent).

## R2. Commission agents without 112

**Server rule** (`engine.families`, `own_commissions`, spec 038 R11): a user whose employee is a commission agent holds the commissions family without 112; every commissions query and detail is forced to `salesperson = their employee`, replacing any salesperson they name. The analytics routes open to them (`_any_family`).

**Probe as `qa090agent`** (employee 17, LAURA BUREOS ROLDAN, no grants):
- the catalog lists only the three commission measures;
- by `salesperson` → one row, 17, 25,763.59 / 232, as admin sees for 17;
- naming salesperson 54 → still 25,763.59 (forced);
- the month × status series, the detail (232, `sums.amount` 25,763.59) and the CSV export all answer;
- `net_sales` → 403; `GET /commissions/periods` → 403.

**How the app knows**: `UserResponse` (`/auth/me`) carries no agent flag. The only signal is the catalog: a user who lacks 112 and is not an administrator, and whose catalog lists a `commissions`-family measure, is a commission agent who reads only their own commissions.

**Decision**: the session `User` gains `readsOwnCommissionsOnly` (default false). `AuthRepositoryImpl.me()` sets it after `/auth/me`: only for a non-administrator without 112 read who has an employee, it calls `GET /analytics/catalog` through the generated client and sets it when a measure's family is `commissions`; a refusal or failure leaves it false. `AccessControlService` exposes it. The flag is session data like `administrator`, so gates stay synchronous (R3).

**Rationale**: §IV gates routes from session data loaded at sign-in; an async check in the router redirect would send a reloaded deep link home. **Alternatives**: a keepAlive provider read by the nav and the redirect (the redirect can't wait for it); asking mbe-api for the flag first (it would block Story 6; requested in R12 so the extra call can go).

## R3. Gates

- **`CommissionAgentGate`** (new `NavGate`, like `AdministratorGate`: the server gates on a user property, not a SystemObject): visible and reachable when `access.readsOwnCommissionsOnly`. Evaluated in `_isVisible` and the router redirect.
- **The drill-down route** (`/analytics/detail`) today sits under the `/analytics` prefix gate (any tile family). A holder of 112 with no tile family, and an agent, could not open it. Its own clause comes first: `AnyPrivilegeGate(kMeasureFamilyReadPairs)` or `access.readsOwnCommissionsOnly` (`AnyPrivilegeGate` gains `allowOwnCommissions`, default false).
- **Mis comisiones** (`/my-commissions/:year/:month`): `CommissionAgentGate`.
- **Comisiones** keeps `PrivilegeGate(112, read)`.

## R4. Comisiones del mes: data

Three reads, as now plus two:
1. **Spec 078's month** (unchanged): status, audit line, the actions, the whole month for the close and pay prompts, and the chosen agent's lines with + Asignar etiqueta.
2. **Summary** (new): one `POST /analytics/query` for the month (first to last day), measures `commission`, `commission_base`, `commission_lines`, one dimension per "Agrupar por" (`salesperson`, `label` or `commission_participation`), filter `salesperson` when an agent is chosen, no comparison. `totals` feed the KPI row, `rows` the table.
3. **Series** (new): one query for the 6 months ending with the month on screen, measure `commission`, dimensions `date` (month) and `commission_status`, the same agent filter. Each row is a month and its status.

**Provisional** (FR-001) comes from read 1: `status == open` (a reopened month is open). The KPI row and table replace spec 078's "Total del mes" line and agents table; the agent table keeps 078's scheme column (from `commissionAgentsProvider`).

**Rationale**: the summary query carries the base and participation spec 078 lacks, and R1 shows it equals the month. **Alternative**: summing spec 078's lines on the client for the base (forbidden).

## R5. Scope of a branch-scoped holder of 112

**Probe as `qa090commissions`** (112 only, branch 51): spec 078's month shows every agent (167,871.50, 941 lines); the analytics show only branch 51's agents (17 and 76: 25,763.59, 518 lines), and naming branch 52 is `facility.other_facility` (it needs 101). The server scopes analytics commissions by the agent's branch (spec 038 FR-171); spec 078's routes don't scope.

**Decision** (confirmed by the user, 2026-12-19): the analytics parts follow the server's scope. When the response's `definition.facility` is set although the app asked for none (the server forced it), a caption under the KPI row reads "Solo agentes de tu sucursal." Spec 078's parts (agent lines, close and pay prompts) keep the whole month. The inconsistency goes into the mbe-api request (R12).

**Effect**: such a user's KPI row and agent table show their branch's agents, where spec 078 showed every agent. Admins and holders of 101 see the whole company, equal to spec 078.

**Alternative**: keep spec 078's agent table and total for branch users and put the analytics beside them (two different totals on one screen).

## R6. "Agrupar por"

**Decision**: a segmented choice above the table (Agente, Etiqueta, Participación), URL key `agrupar` (`agente` | `etiqueta` | `participacion`, absent = agente), kept across month changes. With an agent chosen, Agente is not offered and the default is Etiqueta (one agent's own row says nothing). An address naming `agente` with an agent chosen reads as etiqueta.

**Rationale**: the canvas draws it beside the table. It is a view choice of the table, not a filter of the data, so it stays out of the filter drawer.

**Rows**:
- **Agente:** agent, scheme, base, lines, commission. A tap chooses the agent (spec 078's behaviour).
- **Etiqueta, Participación:** name, base, lines, commission. A tap on a non-zero commission opens the drill-down. The `(none)` label reads "Sin etiqueta" and opens its lines (drill `[""]`, R1).

The KPI row's Comisión opens the drill-down of the whole month under the agent filter; Base and Partidas don't (one drill target per screen figure is enough).

## R7. The 6-month chart

**Decision**: `AnalyticsBarChart` (horizontal bars, oldest at the top), gaining `faded` (the indexes drawn in the neutral tone). Six slots, one per month; a month absent from the series draws no bar and reads "Sin partidas" in its tooltip. Labels are `monthName` short forms ("jul", "ago"), tooltips the formatted commission and the status. A legend line "Claro = provisional." "Abrir en Explorar" opens Explorar with `commission` by `date` (month) over those 6 months and the agent filter, on Comisiones only: Explorar's gate (any measure family's privilege) shuts out an agent without 112, so Mis comisiones doesn't offer it (rights mean absent).

**Rationale**: the core chart is horizontal-only; a vertical bar chart would be a new shared widget for one screen. The fade is an additive parameter. **Alternative**: `AnalyticsLineChart` with two series (provisional and closed), which reads as two measures.

## R8. Drill-down `commission_lines`

- `canOpenDetail(commissionLines)` = 112 read, or `readsOwnCommissionsOnly`.
- Columns: Pedido (folio), Pagado (date), Cliente, Producto, Etiqueta, Participación, Base, Tasa, Comisión, and Agente for holders of 112 (an employee name through `employeeDisplayNameProvider`, or `entityRef`). A refund line shows its negative amounts as sent.
- Sum: Comisión (`sums.amount`); Base (`sums.base`).
- Row link: the sales order (`document_id`) with SalesOrders read (7); plain text otherwise.
- Title: "Partidas de comisión".

**Explorar** (FR-011): `kMeasureDetail` gains `commission`, `commission_base` and `commission_lines` → `commission_lines`, `reconciles: true`. Explorar's existing rule keeps `(none)` rows inert.

## R9. Exportar… and Descargas CSV

- **Comisiones del mes and Mis comisiones:** Exportar… in the strip's trailing area, a `DetailExportSource` of kind `commission_lines` for the month and agent filter, through 085's export dialog and tracker.
- **Descargas CSV:** `CsvFile.comisiones` (`commission_lines` over the range and branch), shown with 112 read. Agents without 112 have no 113 and never reach Descargas.

## R10. Mis comisiones

`/my-commissions/:year/:month` (`/my-commissions` redirects to the current month), branch 50, a Finanzas entry after Comisiones, `CommissionAgentGate`. It shares the analytics section with the month screen (R4 reads 2 and 3, with no agent filter: the server forces it):
- the strip: ‹ month › and Provisional when the series row for the month is `provisional`; a month without lines has no badge;
- KPI row, "Agrupar por" (Etiqueta, Participación), table, chart, Exportar…;
- KPI and row taps open the drill-down;
- no audit line, no actions, no agent filter, no label assignment.

## R11. Reportes

Group **Comisiones**, after Descargas:
- Comisiones del mes por agente → `/commissions/{y}/{m}` for the last complete month;
- Comisiones por etiqueta → the same with `agrupar=etiqueta`;
- Comisiones por participación → the same with `agrupar=participacion`;
- Comisiones de los últimos 6 meses → Explorar, `commission` by `date` (month), `lastMonths: 6`, `completeMonths: true`.

The first three are `ScreenTarget`s with `datedLocation` and gate 112 read; the fourth an `ExploreTarget` (Explorar's own gate includes 112). Agents without 112 don't reach Reportes (it is gated on a measure family's privilege) and use Mis comisiones.

## R12. mbe-api request (filed as mictlanix/mbe-api#395)

1. **`UserResponse`:** a flag saying the user is a commission agent who reads only their own commissions, so the app needn't call the catalog at sign-in (R2).
2. **Scope:** spec 078's month routes show every agent to a branch-scoped holder of 112, while the analytics show only their branch's (R5). One of them should change; the app follows the analytics meanwhile.
3. **`commission_lines` detail and CSV:** the salesperson's name beside the id, and the order salesperson and customer salesperson spec 078's lines carry.

4. **Export rights** (from the live test, T039): `qa090agent` and `qa090commissions` (112, no 113) may export `commission_lines`, scoped to what they read; asked to confirm that exports need only the family's read right.

None blocks this spec.

## R13. Errors

Codes already localized (058): `auth.forbidden`, `facility.other_facility`, `analytics.period_invalid`, `resource.not_found`. Routes already in `code-scope.tsv` (query, detail, exports, catalog). The catalog call in `me()` swallows its own refusal (R2).

## R14. Test accounts and data

- **admin** (`MBE_POS`): everything.
- **qa090agent**: employee 17 (a commission agent), no grants, branch 51 → Mis comisiones only.
- **qa090commissions**: 112 read only, branch 51 → Comisiones with the branch caption, the drill-down without any tile family, no Descargas.
- **qanoaccess**: no commissions entry anywhere.

Both QA accounts were seeded 2026-12-19 (standing OK); `qa090agent` needs its user created with `employee_id 17` before `seed()` (the helper creates users on employee 1). Credentials are in `.env`.

**Data**: August 2026 (provisional, 941 lines, 167,871.50) and September 2026 (closed and paid, 129,513.06). October–December have no lines.
