# Research: Saved views and scheduled sends

**Spec**: [spec.md](spec.md) | **Date**: 2026-12-20

Every probe ran on test.api as `admin` (plus `qanoaccess` for refusals) on 2026-12-19 and 2026-12-20. Every probe view and schedule was deleted afterwards. The scratch scripts are not part of the repo.

## R1. What the server does (probe)

**Views** (`/analytics/views`):

| Probe | Answer |
|---|---|
| Create a `query` view | 201. The definition is stored as sent, minus anything the server doesn't know. |
| Unknown keys (`ui: {view: table}`) and `start`/`end` in the definition | 201, **silently dropped**. |
| A `dashboard` view with `{}` | 201. Run fills `comparison: previous_period`. |
| A `dashboard` view with `comparison: previous_year` | 422 `analytics.view_invalid`, params `{key: comparison, reason: <server text>}`. |
| A `detail` view with `kind: sales_orders` | 422 `analytics.view_invalid`. The kinds are the drill-down's: `orders`, `lines`, `refunds`, …, `commission_lines`. |
| A `detail` view with `search` on `lines` | 422 `analytics.view_invalid` ("search applies to stock"). The definition is validated like the route. |
| A `customer` view with `{customer: 1}` | 201. `customer_id` instead is refused ("customer: Field required"). |
| Duplicate name for the same owner | 409 `resource.already_exists`, params `{resource: analytics_view, field: name}`. |
| Fixed period with start after end | 422 in FastAPI's validation shape (`detail[]`, type `analytics_period`), not a coded problem. |
| `GET` or `run` on a deleted view | 404 `resource.not_found`, params `{resource: analytics_view, id}`. |
| A user with no analytics family | 403 `auth.forbidden`. |
| `shared_with` a user without the view's families | Accepted. That user lists the view; running it answers 403. |
| An administrator changing another user's view | 403. |

**Run** (`POST /analytics/views/{id}/run`) answers the same body as the kind's own route:

| Kind | Resolved dates in the answer |
|---|---|
| `query` | `definition` is the full `AnalyticsQueryRequest`, with `start`, `end` and every default (`grain: day`, `vat: excluded`). |
| `dashboard` | `definition` with `start`, `end`, `facility`, `comparison`, `families`, plus `comparison_start` and `comparison_end`. |
| `customer` | `start` and `end`. |
| `detail` | **None.** The body is `as_of`, `items`, `total`, `sums`. |

**Schedules** (`/analytics/schedules`):

| Probe | Answer |
|---|---|
| Weekly `[1, 4]` at `08:00`, PDF | 201. `time_of_day` comes back as `"08:00:00"`, and `next_run_time` is business time with no offset. |
| Monthly day 31, CSV, no recipients | 201, `next_run_time` `2026-12-31T07:30:00`. Empty recipients are accepted. |
| PATCH `analytics_view` | Ignored. A schedule stays on its view. |
| Format by kind | `query`, `detail` and `customer` accept PDF, XLSX and CSV. A `dashboard` view accepts **PDF only**; XLSX and CSV are refused with `analytics.export_source_invalid` (already mapped, spec 085). |
| Deleting a view that has schedules | 204, and its schedules answer 404 afterwards: they go with it. |
| A recipient without the view's family | 422 `analytics.recipient_ineligible`, params `{user, family}`. |
| A schedule on another user's view, as administrator | 403. |
| List as administrator | Every schedule. The body has **no owner, no view name and no last send**. |
| Sends | `ListResponse` (`items`, `total`) paged by `skip`/`limit`. Each send has `occurrence`, `started_at`, `finished_at`, `outcome`, `code`, `sent_to`, `dropped`, `size`, `row_count`. |

**Users:** `GET /users` answers 403 `auth.administrator_required` to anyone but an administrator. There is no other user lookup.

**Codes** in the generated `ErrorCode` that this feature reaches and the app doesn't map yet:
- `analytics.view_invalid`, `analytics.recipient_ineligible`, `analytics.attachment_too_large`;
- `email.no_recipients`, `email.not_configured`, `email.send_failed`, `email.too_many_recipients`.

`resource.already_exists` and `resource.not_found` are mapped, but have no resource label for `analytics_view` or `analytics_schedule`.

## R2. Placement and routes

**Decision:** two Análisis entries, after Fiscal y proveedores:
- **Vistas guardadas** at `/analytics/views`, shell branch 52;
- **Envíos programados** at `/analytics/schedules`, shell branch 53.

Both are gated by `kMeasureFamilyReadPairs`, the same gate as Explorar and Reportes. Two sub-routes:
- `/analytics/views/:viewId` opens a view (R5);
- `/analytics/schedules/:scheduleId` is a schedule's send history (R10).

The editors are dialogs, which open as sheets on phones.

**Rationale:**
- The canvas notes put both entries in Análisis, and the spec's assumption follows them.
- The server's only rule for views is "any analytics family", which is exactly what `kMeasureFamilyReadPairs` checks. Commissions 112 and Purchases 20/75 are included, since a commissions-only user can save an Explorar report.
- New branches are appended last, as every spec since 085 did.

**Alternatives:** tabs inside Reportes (rejected: the spec settled on Análisis), or one entry with two tabs (rejected: the menu is where 085–091 put each analytics destination, and two entries keep a direct address for each).

## R3. What a view stores

The server runs views itself, for `run` and for scheduled exports, so the definition MUST be the kind's server request without `start` and `end`. It is built from the same request the screen already sends:

| Kind | Screen | Definition |
|---|---|---|
| `query` | Explorar | `ExploreDefinition.toRequest(...)` serialized through the generated serializers, then `start` and `end` removed. |
| `dashboard` | Tablero | `{facility, comparison}` from `DashboardChoice`. |
| `detail` | drill-down | `DetailQuery`'s `AnalyticsDetailRequest` without `start`, `end`, `skip` and `limit`: kind, facility, filters, flag, vat, sort, search, price change. |
| `customer` | Cliente 360 | `{customer, facility}`. |

**Facility:**
- **Wide user:** the definition keeps the chosen facility, or null for all.
- **Branch-scoped user:** the definition leaves it out, so the server scopes the view to whoever runs it. This matches the edge case "a user limited to their branch gets the server's scope".

**What is lost:** the server drops unknown keys (R1). Explorar's screen-only settings are therefore not saved, and a saved view opens with that screen's defaults:
- chart and table, or table only;
- the hidden "Otros" row;
- the "choose a value first" needs of a ready report.

A request to keep them is in R14 (G6, optional), and spec change 4 records it.

**Alternatives:** keeping screen settings in local storage keyed by view id (rejected: they would differ per device and be absent for shared users); keeping the Explorar address string in `name` or a hidden field (rejected: misuse of the contract).

## R4. The period

**The dialog offers all twelve server keys:**
- Hoy, Ayer;
- Esta semana, Este mes, Este trimestre, Este año;
- Semana pasada, Mes pasado, Trimestre pasado, Año pasado;
- Últimos N días, with a number field from 1 to 3,650;
- Fechas fijas, with a range picker.

**Default:** the screen's preset when one matches a key:

| Screen preset | Key |
|---|---|
| hoy | `today` |
| semana | `this_week` |
| este-mes | `this_month` |
| mes-pasado | `last_month` |
| año | `this_year` |

The drill-down and Cliente 360 presets map the same way. A custom range defaults to **Fechas fijas** with the exact dates.

**Rationale:** the spec's "closest relative period" would require guessing on the client which relative key a custom range resembles. A preset maps exactly, and anything else keeps its exact dates; the user can still choose another key. This is spec change 1.

**Validation:** Últimos N días must be 1–3,650, and Fechas fijas needs start on or before end. The dialog checks both before sending, because the server's refusal for a reversed range is FastAPI's validation shape, not a coded problem (R1).

## R5. Opening a view

**Decision:** `/analytics/views/:viewId` is the view's address.
- It runs the view (`POST /run`), showing a loading state.
- **On success** it replaces itself with the screen's own address, built from the stored definition and the **resolved dates from the run's answer**:
  - query: `definition.start`/`end`, with the whole returned request mapped back into an `ExploreDefinition`;
  - dashboard: `definition.start`/`end` and `comparison`;
  - customer: `start`/`end`.
- The screen opens with a custom range equal to the server's dates. SC-002 holds because these are the dates the server resolved.
- **On a refusal** it shows the localized message, with Editar and Eliminar for the owner (FR-006) and Volver a Vistas guardadas for everyone.

**Detail views (gap G1):** the run's answer carries no dates. Until mbe-api echoes them, the app resolves the period with a `RelativePeriod` resolver that uses the same business date (`analyticsTodayProvider`) and the same week-starts-Monday rule as the existing period chips. It is the only client-side date resolution in the feature, recorded as a known gap and removed when G1 ships. A detail view always opens on its first page.

**Rationale:**
- The run validates the view and resolves its period in one call.
- Landing on the real screen keeps every existing behaviour: drilling, exporting, editing the report and saving again.
- Bookmarking `/analytics/views/:viewId` reopens the view with today's period, which FR-006 asks for. The screen's own address after opening is a fixed range, like any other screen address.
- The screen queries again after the run. The run shares the kind's route cache and `If-None-Match` (API doc), so the repeat is cheap.

**Alternatives:**
- Render the run's answer directly (rejected: it would duplicate four screens).
- Resolve every period on the client (rejected: every date comes from the server where it can).

**Changed on 2026-12-29 (#643, #646):**
- A Tablero's and a Cliente 360's run computes every figure (7.2 s and 3.9 s on test.api), so these two no longer run. The app works out their dates (`ViewPeriod.resolve`) and takes the comparison and facility from the definition; the live test compares every period key with the server's dates. A view the server lists with a `problem` still runs, for the reason. Reports and details run as before.
- A drill-down and a Cliente 360 opened from the list are placed over it (`pushReplacement`), so the phone's Back and the page's arrow return to Vistas guardadas.

## R6. Vistas guardadas

- **Data:** one `GET /analytics/views`. The server returns the whole list by name, unpaged.
- **Columns:** Nombre (link that opens the view), Tipo (Reporte, Tablero, Detalle, Cliente), Periodo (the period's name, or for Fechas fijas the two dates, mono), Propietario ("Yo", or the owner's user id), and a Compartida chip on views of others.
- **Filter row:** `CatalogFilterBar` with no search control (the server has none) and the badged filters icon. Its sheet holds one facet, **Propietario**: Todas, Mías, Compartidas conmigo (address `?propietario=mias|compartidas`), applied to the received list by `owner == session.userId`. This only filters what the server sent; it computes nothing.
- **Pagination:** the server sends the whole list, but a user can save any number of views, so the list is not provably bounded (§VI). `CatalogPagination` pages the loaded, filtered list at 20 (`?pagina=`). Paging is presentation only.
- **Row actions** (R16), built with `buildCatalogRowActions`:
  - owner: the shared Edit icon (opens Editar) and one overflow menu with Programar envío, Guardar una copia and Eliminar;
  - shared user: one overflow menu with Guardar una copia;
  - clicking the row or its name opens the view (R5).

## R7. Edit, copy, share, delete

- **Editar:** one dialog for name, period and Compartir con. Compartir con appears for administrators only, until G3. Saving is one PATCH with only the changed fields.
- **Guardar una copia:** a create dialog prefilled with "<name> (copia)", the same kind, definition and period, and no sharing.
- **Eliminar:** a confirmation that names the view and says its schedules are deleted too.
  - The count comes from the loaded schedule list (`analyticsView == id`) when it is loaded; otherwise the text says "y sus envíos programados".
  - The server deletes schedules with their view (R1).
- **Share picker (administrators):**
  - built on `CatalogEntityPicker` over `UserRepository.list(search, status: active)`;
  - chosen users show as chips;
  - the owner can't pick themselves.

## R8. Envíos programados

- **Data:** one `GET /analytics/schedules`, unpaged, and the views list from R6 to name each schedule's view.
- **Columns:**
  - Vista: the view's name, or "Vista n.º <id>" when the view isn't in the caller's list, which only happens to administrators (G2);
  - Cuándo: e.g. "Lun y jue · 08:00", "Diario · 07:30", "Mensual · día 31 · 07:30", built from `cadence`, `weekdays`, `month_day` and `time_of_day`'s hours and minutes;
  - Formato;
  - Destinatarios: the count, with the names in a tooltip;
  - Próximo envío: `next_run_time` as a timestamp, mono;
  - Activo: a switch for the owner, a chip otherwise (an explicit control in its cell, never the row click);
  - Propietario: administrators only.
- **Filter row and pagination:** `CatalogFilterBar` with no search and one facet, **Activo**, tri-state (Todos, Activos, Pausados; address `?activo=si|no`), and `CatalogPagination` over the loaded, filtered list at 20, for the same reason as R6.
- **Row actions** (R16): clicking the row opens the history page; the shared Edit icon on own schedules opens the editor; there is no overflow menu. Delete is on the history page.
- **Owner (G2):**
  - a schedule whose view is the caller's own reads "Yo";
  - any other reads "Otro usuario" until the server sends the owner;
  - administrators get edit, switch and delete only on schedules whose view is their own, as the server allows (R1).
- **Last send (G2):** the canvas's "Último envío" column is absent until the server sends it. The history (R10) has it. Fetching one send per schedule was rejected: one call per row.
- **Empty state:** "Aún no hay envíos programados", pointing to Programar envío in Vistas guardadas.

## R9. The schedule editor

- **Fields:**
  - Frecuencia: a `SegmentedButton` with Diario, Semanal and Mensual;
  - Días: `FilterChip`s Lun–Dom, at least one, shown only for Semanal;
  - Día del mes: a number from 1 to 31, shown only for Mensual, with "Si el mes es más corto, se envía el último día" from day 29 on;
  - Hora: `showTimePicker`, sent as `HH:MM`;
  - Formato: PDF, XLSX, CSV; a Tablero view offers PDF alone, since the server exports the Tablero only to PDF (R1);
  - Asunto: required, default the view's name;
  - Destinatarios: administrators only, until G3;
  - Activo.
- **Saving:** create is `POST` with `analytics_view`. Edit is `PATCH` with the changed fields, never `analytics_view` (ignored, R1).
- **Ineligible recipient:** `analytics.recipient_ineligible` `{user, family}` marks that user's chip and shows "<user> no tiene acceso a <family>" under the field. The dialog stays open, and nothing is saved.
- **No recipients:** the server accepts the schedule. The `email.no_recipients` code suggests such a send is skipped with that reason, but the probe can't trigger a send, so G5 asks. The editor shows "Sin destinatarios" as a caption, and the history will show the skip's localized reason. This replaces the spec's assumption with spec change 8.

## R10. Send history

- `/analytics/schedules/:scheduleId`: a header with the schedule's view, cadence and next run, and a paged `DataTableView` (`CatalogPagination`, 20 per page) from `GET …/sends`, newest first as the server orders them.
- **Columns:**
  - Fecha: `occurrence` as a timestamp;
  - Resultado: a `StatusChip` (Enviado, Falló, Omitido, En curso);
  - Enviado a: count, names in a tooltip;
  - Omitidos: count, names in a tooltip, "—" when none;
  - Tamaño: bytes as KB or MB through the formatters, sent only;
  - Filas: sent only;
  - Motivo: the localized message for `code`, failures and skips only.
- A bare code (no params) goes through `localizeProblem` as a problem built from the code alone, so the same text appears as anywhere else.
- Administrators can open any schedule's history (the server lists every schedule to them).

## R11. Rights

| Surface | Gate |
|---|---|
| Both entries and routes | `kMeasureFamilyReadPairs` |
| Guardar vista | Shown wherever its screen is shown; the screens' own gates apply. |
| Programar, Editar, Eliminar on a view | `view.owner == userId` |
| Compartir con, Destinatarios | `isAdministrator`, until G3 |
| Edit, switch, delete a schedule | the schedule's view is the caller's own |
| Send history | anyone who sees the schedule in the list |

Absent, never disabled (§IV).

## R12. Phone

- Both lists are `DataTableView`s with a frozen first column (Nombre, Vista) and fitted columns, in one vertical scroll.
- Row actions are the Edit icon and at most one overflow menu at every width (R16).
- The editors use `showResponsiveDialog`, a sheet on compact.
- The history table scrolls sideways inside itself.

At the largest text size the shared table grows its rows and keeps each cell on one line; names wrap only outside tables. Nothing is cut (FR-016, per #458 and constitution §VI).

## R13. Errors

**New mappings in `localize_problem.dart`:**

| Code | Message |
|---|---|
| `analytics.view_invalid` | "La vista ya no es válida: <campo>." The `key` param names the field through a small label map (measure, dimension, comparison, kind, customer, detail). The server's `reason` is never shown. |
| `analytics.recipient_ineligible` | "<user> no tiene acceso a <family>." The family label comes from `analytics_labels`. |
| `analytics.attachment_too_large` | "El archivo pasó el límite para enviarse por correo." |
| `email.no_recipients` | "No había destinatarios." |
| `email.not_configured` | "El correo no está configurado en el servidor." |
| `email.send_failed` | "El correo no se pudo enviar." |
| `email.too_many_recipients` | "Demasiados destinatarios." |

New resource labels for `resource.already_exists` and `resource.not_found`: `analytics_view` ("La vista") and `analytics_schedule` ("El envío programado").

The fixed-range 422 is never reached: the dialog validates it first (R4).

## R14. The mbe-api request (one issue, FR-017)

| Gap | Ask | Until then |
|---|---|---|
| **G1** | `run` on a `detail` view returns no resolved dates. Echo `start` and `end`, or the resolved `definition`, as the other three kinds do. | The app resolves the detail period itself (R5). |
| **G2** | The schedule list lacks the owner, the view's name and the last send (`occurrence`, `outcome`, `code`). Add them to `AnalyticsScheduleResponse`. | "Otro usuario", "Vista n.º <id>", and no last-send column (R8). |
| **G3** | A non-administrator can't list users. Add an eligible-users lookup, e.g. `GET /analytics/views/{id}/eligible-users?search=` returning active users (id and name) who hold the view's families, plus cost for a sensitive measure. It serves both sharing and recipients. | Only administrators get the pickers (FR-008). |
| **G4** | The view list has no validity flag, so the canvas's "Ya no es válida" can't be drawn. Add `valid` (and the code) to `AnalyticsViewResponse`. | The refusal shows on open (R5). |
| **G5** | Is a schedule with no recipients skipped with `email.no_recipients`, or mailed to its owner? Document it, or default it to the owner. | The editor says "Sin destinatarios" (R9). |
| **G6** *(optional)* | Keep a free-form `presentation` map on a view, so screen-only settings survive. | Screen defaults on open (R3). |
| **Also** | The reversed fixed range answers FastAPI's validation shape instead of a coded `analytics.period_invalid`. | The dialog validates first (R4). |

Filed as **mictlanix/mbe-api#400** on 2026-12-20 (T002). Its numbered points are G1–G5 and, in point 6, G6 and the reversed fixed range.

## R15. Accounts and data

- **`admin`:** an administrator. Sees every schedule, and gets the share and recipient pickers.
- **`qa085salesdetail`:** a non-administrator with analytics families. No pickers; saves, copies and schedules without recipients.
- **`qanoaccess`:** no analytics family. Both entries are absent.

Live tests create and delete their own views and schedules, with names starting `qa092 `.

Sends can't be triggered from the client, so the send history is tested with fakes, plus a live check of an empty history (total 0).

## R16. Record kind and row actions (after `/speckit-analyze`)

The constitution's record rules name two kinds: *form records* (catalog entities, edited by switching a surface from View to Edit) and *documents* (workflow state). Saved views and schedules are neither:
- a **saved view** is a bookmark of a report. Its surface is the report it opens (R5), not a form; showing a read-only form on row click, as catalog rows do, would hide the one thing a view is for;
- a **schedule** is a recurring send. Its surface is its history page, a full screen with its own address (`/analytics/schedules/:id`).

What still binds them, as rules that name neither kind:
- **Row icons:** at most two, through `buildCatalogRowActions`: the shared Edit icon, shown only to the owner, and at most one overflow menu. A view row: Edit plus an overflow menu (Programar envío, Guardar una copia, Eliminar). A shared view's row: the overflow menu with Guardar una copia. A schedule row: Edit only.
- **A row click never commits a change.** It opens the view, or the schedule's history. The Activo switch is an explicit control in its cell.
- **Delete on the record's surface where it has one:** a schedule's Eliminar sits on its history page, in the error style at the leading edge of the page's action row. A view's surface is the report, where deleting a bookmark doesn't belong, so its Eliminar stays in the row's overflow menu, and the opener's refusal state also offers it (FR-006).
- **Destructive means confirmed:** both deletes ask for confirmation, and the confirm dialog's primary action is marked destructive (filled in the error colour).
