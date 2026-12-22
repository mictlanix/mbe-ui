# Feature Specification: Saved views and scheduled sends (Vistas guardadas and Envíos programados)

**Feature Branch**: `092-saved-views-schedules`

**Created**: 2026-12-19

**Status**: Draft

**Input**:
- **Roadmap:** no mbe-roadmap plan issue (user decision, 2026-12-19). Part of mictlanix/mbe-ui#238; it is the last spec of the reports split, so its PR closes mbe-ui#238.
- **Builds on:**
  - spec 085 (analytics foundation, merged in mictlanix/mbe-ui#482): the Tablero, the drill-down and Exportar…;
  - spec 086 (Explorar and Reportes, merged in mictlanix/mbe-ui#485);
  - spec 088 (Cliente 360, merged in mictlanix/mbe-ui#490);
  - specs 087, 089–091 (merged in mictlanix/mbe-ui#487, #492, #495, #498).
- **Design:** the analytics canvas, repo copy `artifacts/analytics-canvas/`, artboard `Views.dc.html` (5 · Vistas guardadas y envíos programados), drawn at desktop width only. The canvas notes in `canvas.json` place "Vistas guardadas" and "Envíos programados" in the Análisis menu group. The canvas stands in for the wireframes step.
- **API contract:** mbe-api's analytics views and schedules:
  - a **view** has a name (unique per owner), a kind (Explorar query, Tablero, drill-down or Cliente 360), the screen's definition without dates, a relative period, and the users it is shared with (shown to its owner only); running a view resolves its period for today;
  - a **schedule** belongs to one of its owner's views, with a cadence (daily, weekly on chosen weekdays, monthly on a day of the month), a time of day in business time, a file format, a subject, recipients, an on/off switch and the next run time;
  - a **send** records when it ran, its outcome (sent, failed, skipped, or running; a run left over 10 minutes reads as failed), a coded reason for a failure or skip, who it went to, who was dropped because they no longer qualified, the file's size and its row count.
- **Plan:** `docs/reports-roadmap.md`, row 8.
- **Decisions carried over from 085–091 and mictlanix/mbe-ui#458:**
  - everything is fully usable at phone width;
  - every figure and date comes from the server;
  - server gaps are requested from mbe-api, never filled in on the client;
  - rights mean absent, not disabled;
  - server refusals show the localized message for their code.

## Context

Specs 085–091 built the analytics screens. Each answers a question for a period, but every visit starts again from the defaults: a manager who looks at the same report every Monday rebuilds it each time, and nobody receives it unless they open the app.

The server already keeps **saved views** (a screen's definition with a relative period, such as "Mes pasado", resolved on each run) and **scheduled sends** (a view exported on a cadence and mailed as an attachment to chosen users), with a history of each send. The canvas draws three things on top of them:
- **Guardar vista** on the screens that can be saved;
- **Vistas guardadas:** the user's views and those shared with them, with their kind, period and owner, and actions to open, schedule, share, edit and delete;
- **Envíos programados:** the schedules, with cadence, format, recipients and the last send's outcome, an editor for a schedule, and its send history.

Research probed these routes on the test tenant (2026-12-19):
- creating, running, renaming, sharing and deleting a view works for any holder of an analytics family; a user with none is refused;
- a view's name must be unique for its owner (a duplicate is refused with "already exists");
- the server accepts all four kinds: an Explorar query, the Tablero, a drill-down and Cliente 360;
- a shared user sees the view in their list but cannot change it; running it is refused when they lack its families;
- a schedule may be created only on one's own view, even by an administrator; administrators list every schedule;
- a recipient without the view's families is refused with a coded reason that names the user and the family;
- **the user list is for administrators only**, so a non-administrator has no list to pick recipients or share targets from;
- the schedule list carries no view name and no last send outcome, and the view list carries no sign that a view no longer validates.

The last two points are server gaps; this spec records how the screens behave until they are filled.

## Clarifications

### Session 2026-12-19

- Q: The server lists users to administrators only; how does a non-administrator pick share targets and recipients? → A: Request a lookup of eligible users from mbe-api; until it ships, only administrators get the share and recipient pickers (FR-008).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Save what I am looking at (Priority: P1)

A sales manager builds an Explorar report of net sales and margin by branch for last month. They tap "Guardar vista", name it "Ventas por sucursal y margen", keep the period as "Mes pasado" and save. Next month the same view opens on the new last month.

**Why this priority**: Saving is what every other part of this spec depends on, and alone it already saves the manager from rebuilding the report.

**Independent Test**: Save an Explorar report with "Mes pasado", then find it in Vistas guardadas with that name, kind Reporte and period Mes pasado.

**Acceptance Scenarios**:

1. **Given** an Explorar report on screen, **When** the user taps Guardar vista, enters a name and a relative period and saves, **Then** the view is stored with the report's measures, dimensions, filters, sorting and options, and the period chosen.
2. **Given** the Tablero, a drill-down or Cliente 360 on screen, **When** the user saves it, **Then** it is stored as a view of that kind, with that screen's choices.
3. **Given** a name the user already used, **When** they save, **Then** they see that the name is taken and can change it; nothing is overwritten.
4. **Given** a screen on a preset period (Hoy, Esta semana, Este mes, Mes pasado, Este año), **When** they save, **Then** the period offered is that preset; on a custom range it is "Fechas fijas" with the exact range. Any other period can be chosen.

---

### User Story 2 - Open my saved views (Priority: P1)

The next Monday the manager opens Análisis › Vistas guardadas, sees their views and the ones colleagues shared, and opens "Ventas por sucursal y margen". The report appears for the current last month, exactly as saved, and they can keep exploring from it.

**Why this priority**: A saved view is only useful if it can be found and opened.

**Independent Test**: With one own view and one shared view, open the list, filter by Mías and Compartidas conmigo, and open each; each lands on its screen with its saved choices and today's resolved period.

**Acceptance Scenarios**:

1. **Given** saved and shared views, **When** the user opens Vistas guardadas, **Then** they see each view's name, kind, period and owner, by name, and can filter Todas, Mías or Compartidas conmigo.
2. **Given** a view, **When** they open it, **Then** its screen opens with the saved choices and the period resolved for today, and the address can be bookmarked like any other.
3. **Given** a view shared with them, **Then** it reads as shared and read-only, and offers no edit, share, schedule or delete.
4. **Given** a view the server now refuses (a measure changed, or the user lost a family), **When** they open it, **Then** they see the localized reason, and its owner is offered Editar and Eliminar.

---

### User Story 3 - Edit, share and delete my views (Priority: P2)

The manager renames a view, changes its period to "Este trimestre", shares it with two branch managers, and deletes an old one.

**Why this priority**: Views accumulate and change; sharing spreads a good report without rebuilding it.

**Independent Test**: Rename a view, change its period and sharing, then delete another; the list reflects each change, and a shared user sees the shared view.

**Acceptance Scenarios**:

1. **Given** their own view, **When** the owner changes its name, period or the users it is shared with, **Then** the change is saved and the list shows it.
2. **Given** their own view with schedules, **When** the owner deletes it, **Then** they are told its schedules go with it, and after confirming the view and its schedules are gone.
3. **Given** a view shared with them, **When** a user chooses "Guardar una copia", **Then** a view of their own with the same definition and period is created under a name they choose.
4. **Given** a non-administrator, **Then** sharing is not offered until the server can list the users they may share with (FR-008).

---

### User Story 4 - Have a report mailed on a schedule (Priority: P2)

The manager schedules "Tablero gerencia" to be mailed as PDF every Monday and Thursday at 08:00 to four colleagues. The editor warns that one of them cannot receive it, because they lack Cuentas por cobrar, which the view uses.

**Why this priority**: Scheduled sends put the report in front of people who never open the app, which is the canvas's main promise beyond saving.

**Independent Test**: Create a weekly schedule on an own view, see its next run, pause and resume it, edit its time, then delete it.

**Acceptance Scenarios**:

1. **Given** their own view, **When** the owner chooses Programar, **Then** an editor offers frequency (Diario, Semanal with days, Mensual with a day of the month), time, format (PDF, XLSX or CSV), subject and recipients, and saves the schedule.
2. **Given** a saved schedule, **Then** the list shows its view, when it runs, format, how many recipients, the next run and whether it is on.
3. **Given** a non-administrator, **Then** the editor offers no recipient picker until the server can list eligible users (FR-008).
4. **Given** a recipient who lacks one of the view's families, **When** the owner saves, **Then** the editor shows the server's reason for that person, by name, and saves nothing until they are removed.
5. **Given** a schedule, **When** the owner switches it off or on, edits it or deletes it, **Then** the change is saved; deleting asks for confirmation and removes its history.
6. **Given** a monthly schedule on day 31, **Then** the editor says that in shorter months it runs on the last day.

---

### User Story 5 - See what was sent (Priority: P2)

The manager sees that last month's send of "Ventas por sucursal y margen" failed. The history says the file passed 10 MB.

**Why this priority**: A schedule that fails silently is worse than none; the history is how the owner knows the report arrived.

**Independent Test**: Open a schedule's history; each send shows its date, outcome, who received it, who was dropped, its size and rows, and the localized reason for a failure or skip.

**Acceptance Scenarios**:

1. **Given** a schedule with sends, **When** the owner opens its history, **Then** sends are listed newest first with date, outcome (Enviado, Falló, Omitido, En curso), recipients reached and dropped, and for sent ones the file's size and rows.
2. **Given** a failed or skipped send, **Then** its reason shows as the localized message for the server's code, never the server's text.
3. **Given** a send that has been running over 10 minutes, **Then** it shows as Falló, as the server reports it.
4. **Given** many sends, **Then** the history pages.

---

### User Story 6 - Administrators oversee every schedule (Priority: P3)

An administrator opens Envíos programados and sees every user's schedules, with their owners, to spot failing or forgotten ones.

**Why this priority**: The server already lists every schedule to administrators; the screen should show who owns each. It is oversight, not a daily task.

**Independent Test**: As an administrator, list schedules of two users and open one's history; editing another user's schedule is not offered.

**Acceptance Scenarios**:

1. **Given** an administrator, **When** they open Envíos programados, **Then** they see every schedule, their own marked "Yo" and the rest "Otro usuario" until the server names owners (FR-011), and each other user sees only their own.
2. **Given** another user's schedule, **Then** the administrator can open its history but is not offered edit, pause or delete, as the server allows only the owner.

---

### User Story 7 - Use all of it on a phone (Priority: P2)

A manager on a phone opens a shared view, checks a schedule's last send and pauses it.

**Why this priority**: mbe-ui#458 requires every analytics screen to work at phone width, though the canvas draws only desktop.

**Independent Test**: At 360 wide and the largest text, save a view, open the list, edit a schedule and read the history, with nothing cut and no sideways scroll outside a table.

**Acceptance Scenarios**:

1. **Given** a phone, **Then** the lists, the editors and the history work in one vertical scroll, the editors open as sheets, and every action is reachable.
2. **Given** the largest text, **Then** nothing is cut; table rows grow with the text, and names wrap only outside tables (dialogs, headers).

### Edge Cases

- **Relative periods:** a view stores Hoy, Ayer, Esta semana, Este mes, Este trimestre, Este año, Semana pasada, Mes pasado, Trimestre pasado, Año pasado, Últimos N días (1–3,650) or fixed dates; the server resolves them when the view runs. The app shows the period's name, not dates, in the list.
- **Branch and filters:** a view keeps the branch and filters it was saved with; a user limited to their branch gets the server's scope when they open it, as on the screen itself.
- **Cost:** a view with a cost measure, opened by a user without the cost privilege, shows the server's answer (the measure absent or the refusal), never a zero.
- **Shared with someone who lacks the families:** the server accepts the share; that user sees the view but opening it is refused with the localized reason.
- **A view's owner leaves:** shared users keep seeing it as long as the server lists it.
- **No views yet / no schedules yet:** each list says so and points to where Guardar vista and Programar live.
- **Editing a schedule's view:** a schedule stays on its view; to send a different view, a new schedule is created.
- **Times:** the time of day and every send date are business time as the server sends them; the app does not convert them.
- **Server refusals:** any refusal (name taken, invalid view, ineligible recipient, forbidden) shows the localized message for its code.
- **Concurrent change:** if a view or schedule was deleted elsewhere, opening it says it no longer exists and returns to the list.

## Requirements *(mandatory)*

### Functional Requirements

**Placement and rights**

- **FR-001**: "Vistas guardadas" and "Envíos programados" MUST be entries of the Análisis menu group, as the canvas notes say. Both MUST be absent for a user with no analytics family, since the server refuses them views.
- **FR-002**: Guardar vista MUST be offered on Explorar, the Tablero, the drill-down and Cliente 360, the four kinds the server stores, and MUST be absent elsewhere. The other analytics pages (Existencias, Kardex, Cuentas por cobrar, Pagos, Comisiones, Fiscal y proveedores) are reached through their "Abrir en Explorar" when one exists.

**Saving**

- **FR-003**: Saving MUST store the screen's own choices (for Explorar: measures, dimensions, filters, grain, comparison, sorting, top and options; for the Tablero: its branch and comparison; for the drill-down: its kind, flag and filters; for Cliente 360: the customer) with a name and a relative period chosen by the user, defaulting to the screen's current period. The dates themselves are never stored; "Fechas fijas" stores the exact range. The server keeps only what the screen sends it, so Explorar's screen-only settings (chart or table, the hidden Otros row) are not saved, and a view opens with the screen's defaults for them.
- **FR-004**: A name already used by the same user MUST be refused with the localized message and keep the dialog open; nothing is overwritten.

**Vistas guardadas**

- **FR-005**: The list MUST show the user's views and those shared with them, by name, with kind (Reporte, Tablero, Detalle, Cliente), period, owner ("Yo" for their own) and a shared marker, paged, with a Propietario filter (Todas, Mías, Compartidas conmigo) in the shared filter panel.
- **FR-006**: Every view MUST have its own address, which runs it and lands on its screen with its saved choices and the period the server resolved for today. Bookmarking that address reopens the view with the period of the day it is opened. A refusal MUST show the localized reason; for the owner, Editar and Eliminar stay available.
- **FR-007**: The owner MUST be able to rename a view, change its period and change who it is shared with, and delete it after a confirmation that says its schedules are deleted too. A shared user MUST be offered only Abrir and Guardar una copia.
- **FR-008**: Sharing a view and choosing schedule recipients MUST pick from active users through a picker. The server lists users to administrators only, so a lookup of active users eligible for a view MUST be requested from mbe-api (in the one issue of FR-017). Until it ships, the share and recipient pickers MUST be offered to administrators only; a non-administrator can still save, open, copy and edit their views and schedule sends without recipients, and the sharing and recipient controls MUST be absent for them, not disabled.

**Envíos programados**

- **FR-009**: Programar MUST be offered on the user's own views only. The editor MUST offer frequency (Diario; Semanal with one or more weekdays; Mensual with a day 1–31, noting that past a month's end it runs on the last day), time of day, format (PDF, XLSX, CSV; PDF only for a Tablero view, the only format the server exports it to), subject and recipients, and an on/off switch.
- **FR-010**: A recipient the server refuses MUST be named in the editor with the localized reason (including the family they lack), and the schedule MUST NOT be saved until it is fixed.
- **FR-011**: The list MUST show each schedule's view, when it runs (for example "Lun y jue · 08:00", "Mensual · día 1"), format, recipient count, next run time and on/off state. Administrators MUST see every schedule; others see their own. A schedule on the user's own view reads "Yo"; until the server sends owners and view names (FR-013), another user's schedule reads "Otro usuario" and names its view by number. The list MUST be paged and filterable by Activo (Todos, Activos, Pausados). Edit, switch and delete MUST be offered only on the user's own schedules; deleting is done from the schedule's history page and asks for confirmation.
- **FR-012**: Each schedule MUST offer its send history, newest first and paged: date, outcome (Enviado, Falló, Omitido, En curso), recipients reached, recipients dropped, and for sent ones the file size and rows; a failure or skip MUST show the localized message for its code.
- **FR-013**: The schedule list's last-send outcome (drawn by the canvas), and the owner and view name for schedules on views the administrator cannot see, MUST come from the server; until the server sends them, the list MUST show what it has, and the gaps are filed in mictlanix/mbe-api#400.

**Across the feature**

- **FR-014**: Every date, time and figure MUST be shown as the server sends it, in business time, through the app's formatters. The one exception until the server provides it: running a drill-down view returns no dates, so the app resolves that view's period itself, the same way its period chips do, and the gap is in the FR-017 issue.
- **FR-015**: Every server refusal MUST show the localized message for its code, never the server's text.
- **FR-016**: Every screen and editor MUST work at phone width and the largest text size, in one vertical scroll, with editors as sheets on phones. Table rows grow with the text size; no cell is cut.
- **FR-017**: Where the server lacks something the canvas draws, the spec MUST record the difference and file it in one mbe-api issue (filed as mictlanix/mbe-api#400); the app MUST NOT compute or guess it.

### Key Entities

- **Saved view:** name, kind (Reporte, Tablero, Detalle, Cliente), owner, the screen's choices, a relative period, the users it is shared with (owner only), created and modified times.
- **Relative period:** one of the named periods, Últimos N días, or fixed dates.
- **Schedule:** its view, cadence (daily, weekly with weekdays, monthly with a day), time of day, format, subject, recipients, on/off, next run time.
- **Send:** occurrence, start and finish, outcome, coded reason, recipients reached and dropped, file size and rows.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A user can save the report on screen as a view in under 30 seconds and reopen it from Vistas guardadas in two taps.
- **SC-002**: A reopened view shows the same figures as rebuilding the same report by hand for the same resolved period, in 100% of checked cases.
- **SC-003**: An owner can schedule a view to be mailed weekly in under 1 minute, and sees its next run time immediately.
- **SC-004**: Every failed or skipped send in the history shows a human-readable reason in the app's language; none shows raw server text.
- **SC-005**: No action is shown that the server would refuse for that user (edit of a shared view, schedule on another's view, entries for users without analytics).
- **SC-006**: Every screen works at 360 wide and the largest text with nothing cut.

## Assumptions

- **Navigation:** Vistas guardadas and Envíos programados are Análisis entries, as the canvas notes decide; Reportes is unchanged.
- **Kinds:** the four server kinds map to Explorar, Tablero, drill-down and Cliente 360; other pages save through Explorar.
- **Copy of a shared view:** "Guardar una copia" creates a new own view from the shared definition; the server needs nothing new for it.
- **Formats:** the server accepts PDF, XLSX and CSV for schedules, except PDF only for a Tablero view; the canvas draws two, and the app offers what the server accepts.
- **A schedule with no recipients:** the server accepts it, and the editor marks it "Sin destinatarios". Whether the server skips such a send or mails the owner is asked in the FR-017 issue; the history shows what happened.
- **Email delivery** is configured on the server; the app does not set it up or test it.
- **Rights:** views need any analytics family; schedules need the owner's own view; administrators list every schedule. No new privilege is involved.
