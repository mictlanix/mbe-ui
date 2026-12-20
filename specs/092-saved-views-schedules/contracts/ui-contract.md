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

**Strip:** a `SegmentedButton` (`views_filter`) with Todas, Mías and Compartidas conmigo. There is no search.

**Table** (`DataTableView`, frozen first column):

| Column | Content |
|---|---|
| Nombre | A link; opens `/analytics/views/:id`. |
| Tipo | Reporte, Tablero, Detalle or Cliente. |
| Periodo | The period's name, or two mono dates for Fechas fijas. |
| Propietario | "Yo", or the user id in mono. |
| *(chip)* | Compartida, on views of others. |
| ⋮ | `view_actions_<id>`. |

**Row menu:**
- **owner:** Abrir, Programar envío, Editar, Guardar una copia, Eliminar;
- **shared user:** Abrir, Guardar una copia.

**States** (`ListStateViews`):
- loading;
- empty: "Aún no tienes vistas guardadas. Usa Guardar vista en Explorar, el Tablero, el detalle o Cliente 360.";
- filtered empty;
- error, with retry.

**Dialogs:**
- **Editar** (`edit_view_dialog`): the save dialog with the current values. Compartir con stays administrator-only.
- **Guardar una copia** (`copy_view_dialog`): the save dialog with the name "<name> (copia)" and the same period; no sharing.
- **Eliminar** (`delete_view_dialog`): "¿Eliminar «<name>»? Sus envíos programados también se eliminarán." The text gives the count when it is known.

## Opening a view (`/analytics/views/:viewId`; FR-006)

- **Loading:** a centred progress indicator with "Abriendo «<name>»…". Before the list has loaded, it reads "Abriendo vista…".
- **Success:** `context.go(target, replace)` to the screen (R5). The browser's Back returns to the list.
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
| Próximo envío | `TimestampText`. |
| Activo | A `Switch` (`schedule_enabled_<id>`) on own schedules, a `StatusChip` otherwise. |
| Propietario | Administrators only: "Yo" or "Otro usuario" (G2). |
| ⋮ | Own schedules only: Editar, Ver historial, Eliminar. Others: Ver historial. |

**States:** empty ("Aún no hay envíos programados. Programa uno desde Vistas guardadas."), loading, error.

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

**Eliminar** (`delete_schedule_dialog`): "¿Eliminar el envío de «<view>»? También se borra su historial."

## Send history (`/analytics/schedules/:scheduleId`; FR-012)

**Header:** the view's name, Cuándo, Formato, Próximo envío and the Activo state, using `FactStripRow`. A `RecordBackButton` returns to the list.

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
- The row menu is the only place for row actions at every width.
- At the largest text size names wrap, and nothing is cut.

## Navigation (FR-001)

Two Análisis entries after Fiscal y proveedores, both gated by `kMeasureFamilyReadPairs`:
- `analytics-views` "Vistas guardadas" (`Icons.bookmarks_outlined`);
- `analytics-schedules` "Envíos programados" (`Icons.schedule_send_outlined`).
