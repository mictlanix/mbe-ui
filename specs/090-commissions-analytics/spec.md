# Feature Specification: Commissions analytics (Comisiones del mes with Provisional, grouping, a 6-month chart, drill-down and export)

**Feature Branch**: `090-commissions-analytics`

**Created**: 2026-12-19

**Status**: Draft

**Input**:
- **Roadmap:** closes mictlanix/mbe-roadmap#101 ([UI] Reports: Commissions). Part of mictlanix/mbe-ui#238.
- **Builds on:**
  - spec 085 (analytics foundation, merged in mictlanix/mbe-ui#482): the drill-down, Exportar… and the session's export jobs;
  - spec 086 (Explorar and Reportes, merged in mictlanix/mbe-ui#485): Explorar, its chart and the Reportes index;
  - spec 087 (stock and kardex, merged in mictlanix/mbe-ui#487);
  - spec 088 (receivables and Cliente 360, merged in mictlanix/mbe-ui#490);
  - spec 089 (payments and CSV downloads, merged in mictlanix/mbe-ui#492): Descargas CSV.
- **Extends:** spec 078's Comisiones month screen (Finanzas › Comisiones › a month).
- **Design:** the analytics canvas, repo copy `artifacts/analytics-canvas/`, artboard `Commissions.dc.html` (11 · Comisiones del mes, extendida). The Reportes entries are in `Reports.dc.html`, and the notes in `canvas.json`. The artboard is drawn at desktop width only. The canvas stands in for the wireframes step.
- **API contract:** mbe-api specs 038 (commissions, FR-130–FR-133) and 025 (the commission rule and the commission periods):
  - the commissions analytics family (privilege 112) and its measures: commission, commission base, commission lines;
  - what they can be grouped and filtered by: month, branch, agent, customer, product, label, participation and status (provisional or closed);
  - the detail kind `commission_lines`, and its export through 085's Exportar…;
  - a commission agent without 112 reads their own commissions only.
- **Legacy scope:** mbe-api `docs/specs/11-reports.md` §37, commissions by salesperson (its correction: the report reads spec 025's periods).
- **Plan:** `docs/reports-roadmap.md`, row 6.
- **Decisions carried over from 085–089 and mictlanix/mbe-ui#458:**
  - everything is fully usable at phone width;
  - each spec adds its own group to Reportes;
  - every figure comes from the server;
  - server gaps are requested from mbe-api, never filled in on the client;
  - list screens have one KPI row, with breakdowns in one paged group.

## Context

Spec 078 gave the back office Comisiones: a list of months and, for each month, the total, a table of agents (agent, scheme, lines, commission), one agent's lines (order, paid date, customer, product, label, participation, rate, amount, commission), and the actions to close, reopen and pay a month. An open month shows a banner, "Cálculo en vivo, no definitivo"; a closed one shows "Cerrado el … por …". It is open only to holders of privilege 112.

Legacy §37 and the canvas ask for more:
- **what each agent earned and from what base**, for any month, grouped by agent, label or participation;
- **whether a figure is final**: a Provisional badge on a month not yet closed;
- **the trend**: the last 6 months, with provisional months told apart;
- **the lines behind any figure**, and an export of them;
- **an agent's own commissions**, which the canvas lets an agent without 112 see, and nobody else's.

The server answers all of it. A probe on the test tenant (August 2026, 6 agents) found the analytics figures equal to spec 025's month, per agent and in total, to the cent. The analytics also carry what the month lacks: the commission base, grouping by participation, a month-by-month series with each month's status, and the line drill-down. What the canvas draws and the server does not yet offer goes in the Assumptions and is requested from mbe-api during research, as 086–089 did.

The rules from 085–089 still hold:
- the server computes every figure, and the app never recomputes one;
- money arrives as decimal strings;
- the server scopes an agent's commissions by the agent's branch, and the app shows what it sends.

## Clarifications

### Session 2026-12-19

- Q: Should agents without 112 get an own-commissions view, and on what? → A: Yes, a "Mis comisiones" entry built on the analytics alone (Story 6, FR-007); no server change.
- Q: Where does an agent without 112 find Mis comisiones? → A: A menu entry in the same group as Comisiones, shown only to commission agents without 112; holders of 112 see Comisiones instead. *(Planning: that group is Finanzas, not Operación as the canvas breadcrumb says.)*

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See a month's commissions, and whether they are final (Priority: P1)

A sales manager opens Comisiones for a month. Next to the title, Provisional says the month is not closed yet, so the amounts can still change. A KPI row gives the month's commission, base and lines, and a table groups them by agent.

**Why this priority**: commissions are paid from these numbers, and paying a provisional figure is the costly mistake.

**Independent Test**: open an open month and a closed month; the badge shows on the first only, and the KPI row and agent table equal the server's figures for each.

**Acceptance Scenarios**:

1. **Given** a month the server reports as open (never closed, or reopened), **When** the manager opens it, **Then** the title carries Provisional and the live-calculation banner explains it.
2. **Given** a closed or paid month, **When** it is opened, **Then** there is no Provisional badge and the audit line ("Cerrado el … por …", "Pagado el … por …") shows as today.
3. **Given** any month, **Then** the KPI row shows Comisión, Base and Partidas as the server sends them, and the agent table shows each agent's base, lines and commission, with the month total.
4. **Given** a month with no commission lines, **Then** the KPI row reads zero and the table shows its empty state.

---

### User Story 2 - Group by agent, label or participation (Priority: P1)

The manager switches "Agrupar por" to Etiqueta to see which product labels earned the most, or to Participación to see how much came from lifetime clients against channelling and field attention.

**Why this priority**: it answers legacy §37's "from what", which spec 078 only answers per agent.

**Independent Test**: for one month, each grouping's rows add up to the KPI row and equal the server's figures for that grouping.

**Acceptance Scenarios**:

1. **Given** a month, **When** the manager chooses Agrupar por: Etiqueta, **Then** the table lists each label's base, lines and commission, with the month total.
2. **Given** Agrupar por: Participación, **Then** it lists each participation (lifetime client, channelling, field attention, by the server's names) the same way.
3. **Given** an agent chosen in the Agente filter, **Then** the KPI row and every grouping cover that agent only, and Agrupar por offers Etiqueta (the default) and Participación.
4. **Given** the grouping and the agent, **Then** both live in the address and survive a reload and a change of month.

---

### User Story 3 - See the last 6 months (Priority: P2)

Below the table, a chart shows the 6 months ending with the month on screen. Provisional months are lighter, so the manager sees at a glance which bars can still move.

**Why this priority**: the trend is useful but not needed to pay a month.

**Independent Test**: the chart's 6 bars equal the server's monthly figures, and the months the server marks provisional are drawn lighter, with a legend saying so.

**Acceptance Scenarios**:

1. **Given** the month on screen, **Then** the chart shows that month and the 5 before it, oldest first, each bar the server's commission for that month under the same agent filter.
2. **Given** a provisional month in the range, **Then** its bar is lighter, and a note reads "Claro = provisional".
3. **Given** a month with no commission lines, **Then** its slot is shown empty, not dropped from the axis.
4. **Given** "Abrir en Explorar" on Comisiones, **When** tapped, **Then** Explorar opens with commission by month for those 6 months and the same agent. Mis comisiones has no such link: an agent without 112 can't open Explorar.

---

### User Story 4 - Open the lines behind a figure (Priority: P1)

The manager taps a label's commission and sees the lines behind it: order, product, label, participation, base, rate and commission. The lines add up to the figure.

**Why this priority**: an agent must be able to check each amount (spec 038 FR-132).

**Independent Test**: for each grouping, a row's drill-down totals exactly that row's commission.

**Acceptance Scenarios**:

1. **Given** a label or participation row, **When** its commission is tapped, **Then** the drill-down opens with that month's lines for that label or participation (and the chosen agent), and its total equals the row.
2. **Given** an agent row, **When** tapped, **Then** that agent's lines open as in spec 078 (with + Asignar etiqueta for those who may).
3. **Given** the KPI row's Comisión, **When** tapped, **Then** the drill-down opens with all of the month's lines under the current filter.
4. **Given** a zero figure, **Then** it is not tappable.

---

### User Story 5 - Export the month's lines (Priority: P2)

The manager uses Exportar… to download the month's commission lines, as filtered, to pay or audit them outside the app.

**Why this priority**: accounting needs the file, but it can be had from the drill-down's own export.

**Independent Test**: the file's rows equal the drill-down's line count for the same month and filter.

**Acceptance Scenarios**:

1. **Given** a month and filter, **When** the manager chooses Exportar…, **Then** 085's export starts with the month's commission lines under that filter, and the job appears in Descargas CSV's Exportaciones recientes.
2. **Given** Descargas CSV, **When** a holder of 112 opens it, **Then** a Comisiones file is offered for the chosen range and branch.

---

### User Story 6 - An agent sees their own commissions (Priority: P1)

A salesperson who is a commission agent but has no 112 sees how much they have earned this month, and from which sales, without seeing anyone else's.

**Why this priority**: the canvas and spec 038 FR-133 make it the agent's own check, and agents are the many users of this data.

**Independent Test**: signed in as such an agent, the figures and lines are theirs only and equal the server's, and nothing names another agent.

**Acceptance Scenarios**:

1. **Given** an agent without 112, **When** they open Mis comisiones from the Finanzas menu group (where holders of 112 see Comisiones), **Then** they land directly on their own current month: the KPI row, grouping by label or participation, the 6-month chart and their lines through the drill-down, all theirs only.
2. **Given** that agent, **Then** the Agente filter, Agrupar por: Agente, the close, reopen and pay actions and the label assignment are absent.
3. **Given** a user who is neither a holder of 112 nor a commission agent, **Then** no commissions entry, report or file is offered.
4. **Given** that agent's month, **Then** Provisional follows the server's analytics status for the month (provisional or closed); the "Cerrado el … por …" audit line, which only the 112 routes carry, is absent.


---

### User Story 7 - Find the commissions reports in Reportes (Priority: P2)

Under Reportes, a Comisiones group lists the commissions reports, each opening the screen or Explorar preset.

**Why this priority**: Reportes is the index users browse; the screen works without it.

**Independent Test**: each entry opens its target with the stated preset, and entries are absent without their rights.

**Acceptance Scenarios**:

1. **Given** a holder of 112, **When** they open Reportes › Comisiones, **Then** they see Comisiones del mes por agente, Comisiones por etiqueta, Comisiones por participación and Comisiones de los últimos 6 meses.
2. **Given** an entry, **When** chosen, **Then** the first three open Comisiones for the last complete month with that grouping, and the fourth opens Explorar with commission by month for the last 6 complete months.

---

### User Story 8 - Use all of it on a phone (Priority: P2)

A manager checks the month's commissions from a phone.

**Why this priority**: required of every analytics screen (mictlanix/mbe-ui#458), though the canvas draws desktop only.

**Independent Test**: stories 1–6 pass at phone width and the largest text size, in one vertical scroll with no sideways page scroll.

**Acceptance Scenarios**:

1. **Given** a phone, **Then** the KPI row, the grouping (as name-and-amount rows), the chart and the lines read in one vertical scroll.
2. **Given** the largest text size, **Then** nothing is cut off or overflows, and the actions fit or become icons with tooltips.

### Edge Cases

- **A month reopened after closing** is open, so it reads Provisional, with "Reabierto el … por …" as today.
- **A range of open months:** the server counts each open month as if the months before it were closed, so a figure for several open months adds only what closing them in order would add. The chart and any Explorar preset show what the server sends.
- **Refunds after a month closed** fall in the refund's month as negative lines; a group or month can be negative and is shown as sent.
- **The server's "none" value** (a line with no label): labelled "Sin etiqueta", as spec 078 does, and opens its lines like any other.
- **An agent with commissions in another branch:** the server scopes commissions by the agent's branch; the app shows what it sends.
- **A holder of 112 limited to their branch** (no 101): the KPI row, grouping and chart cover their branch's agents, as the server scopes them, with the caption "Solo agentes de tu sucursal."; spec 078's agent lines and close and pay prompts keep the whole month. *(Added by planning, research R5.)*
- **A month without lines in Mis comisiones:** no Provisional badge, since the server sends no status for it.
- **A month before the first closed one, or in the future:** the month screen's own navigation limits apply; the chart shows the months the server returns, empty slots for months without lines.
- **Server refusals:** they show the localized message for their code, never the server's text.

## Requirements *(mandatory)*

### Functional Requirements

**Comisiones del mes**

- **FR-001**: The month screen MUST show Provisional in its month strip, beside the status, for a month the server reports as open, including a reopened one, and MUST NOT show it for a closed or paid month. The live-calculation banner and the audit line stay as in spec 078.
- **FR-002**: The month screen MUST show a single KPI row with Comisión, Base and Partidas for the month and the Agente filter, as the server sends them, with no figure computed on the client.
- **FR-003**: An "Agrupar por" choice (Agente, Etiqueta, Participación) MUST switch the table between grouping by agent, label and participation, each row with base, lines and commission and the month total. The choice MUST live in the address and survive a change of month. Grouping by agent keeps spec 078's scheme column.
- **FR-004**: The month screen MUST show a chart of the commission for the month on screen and the 5 before it, under the same Agente filter, with the months the server marks provisional drawn lighter and a note saying so, and months without lines shown as empty slots. On Comisiones, "Abrir en Explorar" MUST open Explorar with commission by month for that range and agent; Mis comisiones MUST NOT offer it (its users can't open Explorar).
- **FR-005**: The KPI row's Comisión and each label or participation row's commission MUST open the drill-down with the month's commission lines under that filter, when not zero; each drill-down MUST total its figure. An agent row MUST keep opening that agent's lines as in spec 078.
- **FR-006**: The month screen MUST offer Exportar… with the month's commission lines under the current filter as the source, through 085's export.

**An agent's own commissions**

- **FR-007**: A commission agent without 112 MUST get a "Mis comisiones" menu entry in the same group as Comisiones (Finanzas), shown only to them and built on the analytics alone, showing their own commissions only, as the server scopes them: a month with previous/next navigation, the KPI row, grouping by label and participation, the chart, the drill-down into their lines and Exportar…, with Provisional from the analytics status. It MUST have no Agente filter, no grouping by agent, no audit line, no period actions and no label assignment. Holders of 112 keep spec 078's Comisiones and never see Mis comisiones.

**Reportes and Descargas CSV**

- **FR-008**: Reportes MUST gain a Comisiones group: Comisiones del mes por agente, Comisiones por etiqueta and Comisiones por participación (each opening Comisiones for the last complete month with that grouping), and Comisiones de los últimos 6 meses (opening Explorar with commission by month for the last 6 complete months).
- **FR-009**: Descargas CSV MUST gain a Comisiones file (the commission lines of the chosen range and branch) for holders of 112.
- **FR-010**: Each entry and file MUST be absent for a user without its rights, and a group with no entries MUST be absent.

**Explorar**

- **FR-011**: In Explorar, cells of the commission measures (commission, commission base, commission lines) MUST open the commission lines behind them in the drill-down.

**Rights, figures and layout**

- **FR-012**: Rights MUST mean absent, not disabled: the month screen, its grouping, chart, drill-down and Exportar… need 112 (or, per FR-007, being a commission agent for one's own lines); the period actions and label assignment keep spec 078's rights.
- **FR-013**: Every figure MUST come from the server: amounts as the server's decimal strings, formatted for display only; counts as sent.
- **FR-014**: Server refusals MUST show the localized message for their code.
- **FR-015**: The month screen MUST be fully usable at phone width and the largest text size, in one vertical scroll, following the one-KPI-row rule.
- **FR-016**: What the server does not offer (see Assumptions) MUST be requested from mbe-api in one issue during research and MUST NOT be computed on the client.

### Key Entities

- **Month commissions summary**: for a month and an optional agent, the commission, base and line count, from the server.
- **Commission group row**: one agent, label or participation: its key, label, base, lines and commission.
- **Monthly series**: for 6 months and an optional agent, each month's commission and status (provisional or closed).
- **Commission line**: spec 025's line, read as the drill-down sends it: order, product, label, participation, rates, base, commission, month and status.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For any month, the KPI row and every grouping equal spec 025's month (the month screen's totals) to the cent, per agent and in total, for administrators and holders of 101; for a branch-scoped holder of 112 they equal spec 025's month for their branch's agents.
- **SC-002**: Every drill-down opened from a commission figure totals exactly that figure.
- **SC-003**: A manager tells whether a month is final, and finds its top label, in under 15 seconds from opening the month.
- **SC-004**: An agent without 112 sees no figure, row or name belonging to another agent.
- **SC-005**: Zero figures are computed on the client; zero controls are shown disabled for a missing right.
- **SC-006**: Every story's acceptance scenarios pass at phone width and the largest text size with no zooming and no sideways page scrolling.

## Assumptions

- **Provisional is the server's status:** a month is provisional while it is open, whether never closed or reopened; closed and paid months are final.
- **The grouping and the chart follow the month on screen and its Agente filter**; the chart ends at that month.
- **The canvas's Base column** comes from the analytics commission base (line price after discount, with VAT, × quantity), which spec 078's month does not carry.
- **Participation and label names** are the server's (for example "CLIENTE VITALICIO"), as spec 078 shows them.
- **A month the server leaves out of the monthly series** has no commission lines; the chart shows its slot empty. That is display, not a computed figure.
- **No server gap is known:** the probe found every figure, grouping, status and drill-down the canvas draws. Research probes again, including an agent without 112, and files any gap as one mbe-api issue.
- **Out of scope:** fiscal and purchases (spec 7), saved views and scheduled sends (spec 8), commission settings, rates, labels, participations and period closing (spec 078), printing a commission ticket (legacy §37's PrintCommissionTicket).
