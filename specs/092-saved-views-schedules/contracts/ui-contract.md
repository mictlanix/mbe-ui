# Contract: Saved views and scheduled sends UI

**Spec**: [../spec.md](../spec.md) | **Research**: [../research.md](../research.md) | **Design**: `artifacts/analytics-canvas/Views.dc.html`

Every key below is a widget `Key`, which tests find by. Strings are Spanish (es) with English (en) twins in the ARB files, written in the compact one-line style.

## Guardar vista (FR-002, FR-003, FR-004)

**Where it appears:**

| Screen | Placement | Key |
|---|---|---|
| Explorar | Next to Exportar… in the definition panel's actions | `explore_save_view` |
| Tablero | In the filter strip, next to Exportar… | `dashboard_save_view` |
| Drill-down | In the filter strip, next to Exportar… | `detail_save_view` |
| Cliente 360 | In the strip, next to the period chips | `customer360_save_view` |

It is absent when the screen has nothing to save: Explorar with no runnable definition, or a scoped user with no facility.

**Dialog** (`save_view_dialog`), through `showResponsiveDialog`:
- **Nombre** (`save_view_name`): required.
- **Periodo** (`save_view_period`): a dropdown with the twelve keys (R4).
  - Últimos N días shows `save_view_days`, 1–3,650.
  - Fechas fijas shows a range field, `save_view_range`.
- **Compartir con** (`save_view_share`): administrators only.
- Cancelar / **Guardar**.

**Outcomes:**
- **409:** the field error "Ya tienes una vista con ese nombre" under Nombre; the dialog stays open.
- **Any other refusal:** a `FormErrorBanner` in the dialog with the localized message.
- **Success:** a snackbar "Vista guardada" with an action **Ver**, which goes to `/analytics/views`.

## Vistas guardadas (`/analytics/views`; FR-005–FR-008)

**Filter row:** `CatalogFilterBar` with no search control (the server has none) and the badged filters icon (`views_filters`). Its sheet holds one facet, Propietario (`views_owner_facet`): Todas, Mías, Compartidas conmigo. **Pagination:** `CatalogPagination` at 20 over the loaded, filtered list.

**Table** (`DataTableView`, frozen first column):

| Column | Content |
|---|---|
| Nombre | A link; opens `/analytics/views/:id`. |
| Tipo | Reporte, Tablero, Detalle or Cliente. |
| Periodo | The period's name, or two mono dates for Fechas fijas. |
| Propietario | "Yo", or the user id in mono. |
| *(chip)* | Compartida, on views of others. |
| *(actions)* | `buildCatalogRowActions`: the shared Edit icon (`view_edit_<id>`, owner only) and one overflow menu (`view_actions_<id>`). |

**Row click** (or the name) opens the view. **Overflow menu:**
- **owner:** Programar envío, Guardar una copia, Eliminar;
- **shared user:** Guardar una copia.

**States** (`ListStateViews`):
- loading;
- empty: "Aún no tienes vistas guardadas. Usa Guardar vista en Explorar, el Tablero, el detalle o Cliente 360.";
- filtered empty;
- error, with retry.

**Dialogs:**
- **Editar** (`edit_view_dialog`): the save dialog with the current values. Compartir con stays administrator-only.
- **Guardar una copia** (`copy_view_dialog`): the save dialog with the name "<name> (copia)" and the same period; no sharing.
- **Eliminar** (`delete_view_dialog`): "¿Eliminar «<name>»? Sus envíos programados también se eliminarán." The text gives the count when it is known. The primary action, Eliminar, is marked destructive.

## Opening a view (`/analytics/views/:viewId`; FR-006)

- **Loading:** a centred progress indicator with "Abriendo «<name>»…". Before the list has loaded, it reads "Abriendo vista…".
- **Success:** `Router.neglect(context, () => context.go(target))`, so the target replaces the opener's browser-history entry (R5). Back from the target returns to the list, never to the opener (which would run the view again). A drill-down or Cliente 360 opened from the list uses `pushReplacement` instead, so the list stays under it (#646). A Tablero and a Cliente 360 open without a run (#643). A Tablero or a report opens on another tab, so the opener stays behind on this one; returning to the tab shows the list.
- **Refusal:** an `ErrorBanner` with the localized message.
  - Buttons: Volver a Vistas guardadas, plus Editar and Eliminar when the caller owns the view.
  - A 404 reads "La vista ya no existe" and offers only Volver.

## Envíos programados (`/analytics/schedules`; FR-009–FR-013)

**Table** (`DataTableView`, frozen first column):

| Column | Content |
|---|---|
| Vista | The view's name, or "Vista n.º <id>" (G2). Opens the history. |
| Cuándo | e.g. "Lun y jue · 08:00", "Diario · 07:30", "Mensual · día 31 · 07:30". |
| Formato | PDF, XLSX or CSV. |
| Destinatarios | The count; a tooltip lists the ids. "—" when none. |
| Próximo envío | `TimestampText`; "—" while paused (#642). |
| Activo | A `Switch` (`schedule_enabled_<id>`) on own schedules, a `StatusChip` otherwise. |
| Propietario | Administrators only: "Yo" or "Otro usuario" (G2). |
| *(actions)* | `buildCatalogRowActions`: the shared Edit icon (`schedule_edit_<id>`) on own schedules only; no overflow menu. The row click opens the history. |

**Filter row:** `CatalogFilterBar`, no search, the badged filters icon (`schedules_filters`) with one tri-state facet, Activo (`schedules_enabled_facet`): Todos, Activos, Pausados. **Pagination:** `CatalogPagination` at 20 over the loaded, filtered list.

**States:** empty ("Aún no hay envíos programados. Programa uno desde Vistas guardadas."), filtered empty, loading, error.

**Editor** (`schedule_dialog`):
- **Frecuencia** (`schedule_cadence`): Diario, Semanal or Mensual.
  - Semanal shows `schedule_weekdays` (Lun–Dom).
  - Mensual shows `schedule_month_day`, with the caption "Si el mes es más corto, se envía el último día" from day 29 on.
- **Hora** (`schedule_time`).
- **Formato** (`schedule_format`): a Tablero view shows PDF alone.
- **Asunto** (`schedule_subject`).
- **Destinatarios** (`schedule_recipients`): administrators only. Otherwise the caption is "Sin destinatarios".
- **Activo** (`schedule_enabled`).
- Cancelar / **Guardar**.
- An ineligible recipient's chip is marked, and the field error is "<user> no tiene acceso a <family>".

**Eliminar** (`delete_schedule_dialog`), from the history page: "¿Eliminar el envío de «<view>»? También se borra su historial." The primary action is marked destructive.

## Send history (`/analytics/schedules/:scheduleId`; FR-012)

**Header:** the view's name, Cuándo, Formato, Próximo envío and the Activo state, using `FactStripRow`. A `RecordBackButton` beside the facts returns to the list; the shell draws the only title bar (#641). **Actions** (own schedules only): Eliminar (`schedule_delete`) at the leading edge in the error style, and Editar (`schedule_history_edit`) at the trailing edge. On a deleted schedule the page returns to the list.

**Table** (`DataTableView`, `CatalogPagination` at 20):

| Column | Content |
|---|---|
| Fecha | `occurrence`, as a `TimestampText`. |
| Resultado | A `StatusChip`: Enviado (success), Falló (error), Omitido (neutral), En curso (info). |
| Enviado a | The count; a tooltip lists the ids. |
| Omitidos | The count; a tooltip lists the ids. "—" when none. |
| Tamaño | KB or MB, sent only. |
| Filas | Sent only. |
| Motivo | The localized message for the code, failures and skips only. |

**States:** empty ("Este envío aún no se ha ejecutado"), loading, error.

## Phone (FR-016)

- Every screen is one vertical scroll at 360 wide, and tables scroll sideways inside themselves.
- Dialogs are sheets.
- Row actions are the Edit icon and at most one overflow menu at every width (R16).
- At the largest text size the tables grow their rows and keep each cell on one line; names wrap only outside tables. Nothing is cut.

## Navigation (FR-001)

Two Análisis entries after Fiscal y proveedores, both gated by `kMeasureFamilyReadPairs`:
- `analytics-views` "Vistas guardadas" (`Icons.bookmarks_outlined`);
- `analytics-schedules` "Envíos programados" (`Icons.schedule_send_outlined`).
