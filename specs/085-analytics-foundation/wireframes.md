# Wireframes: Analytics Foundation (Análisis: Tablero, drill-down, exports)

**Spec**: [spec.md](./spec.md) | **Drawn**: 2026-12-16 | **Fidelity**: low

Drawn from the spec before planning. Layout is indicative, not prescriptive — every
dimension, colour and spacing resolves through the design tokens, per constitution §V.
The higher-fidelity reference is the analytics canvas (artboards Main, Detail, Export);
where this file differs from the canvas, it is because a constitution rule binds, and the
difference is listed under Open Questions.

Surface: 1 navigation change, 3 screens/dialogs (Tablero, Detalle de alerta, Exportar),
1 filter sheet.

---

## Navigation: Análisis group

```
┌──────────────────────────┐
│ ◧ BRAND                  │
│ ▸ Operación              │
│ ▸ Inventario             │
│ ▸ Compras                │
│ ▸ Finanzas               │
│ ▾ Análisis               │   ← new group (FR-001)
│     Tablero              │
│ ▸ Sistema                │
└──────────────────────────┘
```

- Rendered by `AppNavigation` from `kNavigationTree` (`nav_destinations.dart`); the group
  is dropped when the user holds no analytics family, by the tree's existing
  "group with no visible children is dropped" rule (FR-002).
- Placement before Sistema is assumed (see Open Questions 8).

---

## Screen: Tablero (`/analytics`)

### State: populated (regular tier)

```
┌────────────────────────────────────────────────────────────────────────────────────────────┐
│ Tablero                                                                        [⟳]        │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ [⚲ Filtros •]                                                                              │
│ Este mes · 1–16 dic 2026 vs 1–16 nov 2026 · Todas las sucursales · Al 16 dic 2026 10:42   │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ Alertas                                                                                    │
│ ┌────────────────────┐ ┌────────────────────┐ ┌────────────────────┐ ┌──────────────────┐ │
│ │ ⚠ Pedidos a crédito│ │ ⚠ Partidas bajo    │ │ ⚠ Devoluciones     │ │ ⚠ Por pagar      │ │
│ │   vencidos         │ │   costo            │ │   Saltillo         │ │   vencido        │ │
│ │ 12 · $48,210.00  › │ │ 37 · $9,804.50   › │ │ 9 · $3,120.00    › │ │ 4 · $22,000.00   │ │
│ └────────────────────┘ └────────────────────┘ └────────────────────┘ └──────────────────┘ │
│   … wraps: Sin existencia · Bajo punto de reorden · Inventario sin movimiento · Sin costo  │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ Ventas                                                                                     │
│ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐      │
│ │ Venta neta   │ │ Margen       │ │ Pedidos      │ │ Ticket prom. │ │ Cobertura    │      │
│ │ $1,204,330.10│ │ 25.3 %       │ │ 1,482        │ │ $812.60      │ │ de costo     │      │
│ │ ▲ 8.2 %      │ │ ▼ 1.1 pts    │ │ ▲ 3.0 %      │ │ —            │ │ 97.4 %       │      │
│ │ ╱╲_╱‾╲_╱     │ │ ‾╲_╱‾‾╲_     │ │ _╱‾╲╱‾╲_     │ │ ╱‾‾╲__╱‾     │ │ ‾‾‾‾╲_‾‾     │      │
│ └──────────────┘ └──────────────┘ └──────────────┘ └──────────────┘ └──────────────┘      │
│ ┌───────────────────────────────────────────┐ ┌──────────────────────────────────────────┐ │
│ │ Ventas en el tiempo            (line)     │ │ Ventas por sucursal            (bar)     │ │
│ │  ‾╲_╱‾‾╲__╱‾╲  — actual  - - comparación  │ │ Saltillo   ██████████████  $512k     │ │
│ │                                           │ │ Monterrey  █████████       $338k     │ │
│ └───────────────────────────────────────────┘ └──────────────────────────────────────────┘ │
│ ┌───────────────────────────────────────────┐ ┌──────────────────────────────────────────┐ │
│ │ Top productos                  (bar)      │ │ Pedidos por día y hora      (heatmap)    │ │
│ └───────────────────────────────────────────┘ └──────────────────────────────────────────┘ │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ Cobranza        [KPI tiles: Cobrado hoy · Cobrado · Devoluciones]   [Mezcla de pago (donut)]│
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ Inventario      [Valor del inventario]      [Valor por sucursal (bar)]                     │
│ Cuentas por cobrar [Vencido · DSO]          [Tendencia vencido (line)] [Top deudores (bar)]│
│ Cuentas por pagar  … (only KPIs/alerts the server sends)                                   │
│ Fiscal          [Ventas sin facturar]       [Cobertura de facturación (bar)]               │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

- **App bar**: title; reload `IconButton` (FR-008). No other actions in this spec
  (dashboard PDF export is out of scope).
- **Filter row**: `CatalogFilterBar` with no search (the dashboard has none, §VI) and one
  badged filters button opening the filter sheet below — the same shape as Cuentas por
  cobrar (`ReceivablesFiltersButton`). Facet controls are **not** inline (§VI); the canvas's
  inline period chips are a deviation, see Open Questions 1.
- **Scope line**: plain text under the filter row naming the period, the server's
  comparison dates, the branch and the `as_of` time (FR-008). Dates in this sentence stay
  in body face (§V, mono only for standalone values).
- **Alertas**: a wrap of alert cards (FR-016). Each card: label from the alert key, branch
  name when the alert names one, count and amount (amount omitted when null). Cards with a
  detail definition are tappable (chevron) and open Detalle de alerta (FR-017); "Por pagar
  vencido" has no chevron and is not tappable. Closest component: `KpiTile` with `alert`
  tone inside `KpiTileRow` — gap, see Open Questions 3.
- **Family sections** (FR-009–FR-014), in fixed order, one per family the server returned
  tiles for. Each section: heading, a `KpiTileRow` of key figures, then a responsive grid
  of chart cards (2 per row in the regular tier). Each KPI card shows value, change
  (▲/▼ with `change_pct`, or "—" with no comparison) and a sparkline — gap, Open
  Questions 2. Charts are drawn by the server's `chart` hint (line/bar/donut/heatmap) —
  gap, Open Questions 4; an unknown hint falls back to a `DataTableView` of the rows.
- Every figure goes through `formattersProvider` (§V); ratios render via the percentage
  formatter from the fraction string (FR-013); null → the shared placeholder (FR-014).
- KPI cards are **not** tappable in this spec (FR-015).

### State: first load (sections loading independently)

```
┌────────────────────────────────────────────────────────────────────────────────────────────┐
│ Tablero                                                                        [⟳]        │
│ [⚲ Filtros •]   Este mes · 1–16 dic 2026 · Todas las sucursales                            │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ Alertas        ░░░░░░░░░░░░  ░░░░░░░░░░░░      (fills in as each family answers)          │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ Ventas         [tiles + charts, already loaded]                                            │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ Cobranza       ┌──────────────────────────────────────────────────────────────────┐        │
│                │                    ◌  Cargando…                                  │        │
│                └──────────────────────────────────────────────────────────────────┘        │
│ Inventario     ◌  Cargando…                                                               │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

- One request per family; each section shows its own `ListStateViews`-style loading
  placeholder until it answers (FR-009, SC-003). The comparison dates and `as_of` join the
  scope line when the first family answers.
- Section headings for loading families are drawn because the families requested are known
  before the answers arrive — see Open Questions 5 (which families to request).
- Alerts merge into one area as families answer; their order is fixed by family order,
  not arrival order, so cards don't jump (assumed).

### State: one family failed

```
│ Cobranza                                                                                   │
│ ┌──────────────────────────────────────────────────────────────────────────────────────┐   │
│ │ ⓘ No se pudo cargar Cobranza. Sin conexión con el servidor.          [Reintentar]    │   │
│ └──────────────────────────────────────────────────────────────────────────────────────┘   │
│ Inventario     [tiles + charts]                                                            │
```

- `ErrorBanner` (or `ListStateViews` failed state) scoped to the section, with a retry that
  reloads only that family (story 1 scenario 4). Message text from the API error code
  (§III, spec 058).

### State: no alerts

```
│ Alertas                                                                                    │
│ Sin alertas para este periodo.                                                             │
```

- One line instead of cards (FR-016, story 3 scenario 7).

### State: no sections for this period

```
┌────────────────────────────────────────────────────────────────────────────────────────────┐
│ Tablero                                                                        [⟳]        │
│ [⚲ Filtros •]   1–31 ene 2025 · Todas las sucursales                                       │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│                       No hay datos de análisis para este periodo.                          │
│              El historial de inventario empieza el 7 de febrero de 2025.                   │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

- Shown only when every family answered with nothing (edge case). The second line is shown
  only when the period starts before an inventory history start date the user would
  otherwise expect — see Open Questions 6.

### State: no access

```
┌────────────────────────────────────────────────────────────────────────────────────────────┐
│ Tablero                                                                                    │
│                         No tienes acceso a esta sección.                                   │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

- The app's existing no-access screen for a direct link (FR-002); the menu entry is hidden.

### Filter sheet (dialog on medium+, bottom sheet on phones)

```
┌──────────────────────────────────────────────┐
│ Filtros                                   ✕  │
├──────────────────────────────────────────────┤
│ Periodo                                      │
│ (Hoy) (Esta semana) (●Este mes) (Mes pasado) │
│ (Este año) (Personalizado)                   │
│   Desde [2026-12-01]  Hasta [2026-12-16]     │  ← only with Personalizado
│   ⓘ La fecha final es anterior a la inicial. │  ← FR-007, inline error
│                                              │
│ Comparar con                                 │
│ (●Periodo anterior) (Mismo periodo año ant.) │
│                                              │
│ Sucursal                                     │
│ [ Todas las sucursales                    ▾] │  ← fixed + disabled for own-branch users
├──────────────────────────────────────────────┤
│              [Restablecer]      [Aplicar]    │
└──────────────────────────────────────────────┘
```

- `showCatalogFilterSheet` with `ChoiceChip`s for period and comparison,
  `DateRangeFilterChip`/date fields for the custom range, and the facility picker used by
  Cuentas por cobrar for branch (FR-003–FR-005, FR-007).
- The badge on the filters button counts choices that differ from the defaults (Este mes,
  previous period, all/own branch).
- "Restablecer" returns to those defaults; applying stores the choice per user on the
  device (FR-006).

### Compact tier

```
┌──────────────────────────────┐
│ ☰  Tablero             [⟳]  │
├──────────────────────────────┤
│ [⚲ Filtros •]                │
│ Este mes · 1–16 dic vs nov   │
│ Todas · Al 10:42             │
├──────────────────────────────┤
│ Alertas                      │
│ ┌──────────────────────────┐ │
│ │⚠ Pedidos a crédito venc. │ │
│ │ 12 · $48,210.00        › │ │
│ └──────────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │⚠ Partidas bajo costo     │ │
│ │ 37 · $9,804.50         › │ │
│ └──────────────────────────┘ │
├──────────────────────────────┤
│ Ventas                       │
│ ┌────────────┐┌────────────┐ │
│ │Venta neta  ││Margen      │ │
│ │$1,204,330  ││25.3 %      │ │
│ │▲ 8.2 % ╱╲_ ││▼ 1.1 ‾╲_   │ │
│ └────────────┘└────────────┘ │
│ ┌────────────┐┌────────────┐ │
│ │Pedidos     ││Ticket prom.│ │
│ └────────────┘└────────────┘ │
│ ┌──────────────────────────┐ │
│ │ Ventas en el tiempo      │ │
│ │ ‾╲_╱‾‾╲__╱‾              │ │
│ └──────────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │ Ventas por sucursal      │ │
│ └──────────────────────────┘ │
│ … next sections stack        │
└──────────────────────────────┘
```

- Everything stacks in one column (FR-026); KPI tiles two per row; each chart takes the
  full width; the heatmap keeps 7 rows (weekdays) and scrolls its hour axis inside its own
  card, never the page (assumed; Open Questions 4).
- Alerts stack one per row. Nothing is dropped at compact width.
- The scope line wraps to two lines and abbreviates the comparison to the month name when
  the comparison is a whole month (assumed).

---

## Screen: Detalle de alerta (`/analytics/detail?…`)

### State: populated (regular tier)

```
┌────────────────────────────────────────────────────────────────────────────────────────────┐
│ [←] Pedidos a crédito vencidos                                         [⤓ Exportar]        │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ Al 16 dic 2026 · Todas las sucursales · Sin IVA                                            │
│ ┌──────────────┐ ┌──────────────┐                                                          │
│ │ Documentos   │ │ Saldo        │                     ← sums of the whole list (FR-018)    │
│ │ 12           │ │ $48,210.00   │                                                          │
│ └──────────────┘ └──────────────┘                                                          │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ Folio ▾      Fecha ▾      Sucursal    Cliente                     Vendedor     Saldo ▾     │
│ V-30251      2026-10-02   Saltillo    Ferretería López            Ana R.       $8,120.00   │
│ V-30198      2026-09-28   Monterrey   Construcciones del Norte    Luis M.      $6,004.50   │
│ …                                                                                          │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│                                                   1–20 de 12   ‹  1  ›                     │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

- **App bar**: `RecordBackButton` back to Tablero (its filters intact); title is the alert's
  label (+ branch for refund-rate alerts); Export action (FR-022).
- **Scope line**: period (or "Al <fecha>" for `overdue`, whose period the server ignores),
  branch, VAT treatment (FR-020).
- **Sums**: one `KpiTileRow` (per the single-KPI-row convention for list screens): total
  rows plus the sums the server sent for this kind — amount, quantity, discount, cost and
  margin only when present (FR-018, FR-014).
- **Table**: `DataTableView` with columns chosen by kind (FR-019):

  | Kind | Columns |
  |---|---|
  | orders | Folio, Fecha, Sucursal, Cliente, Vendedor, Importe/Saldo |
  | lines | Folio, Fecha, Producto (código + nombre), Cantidad, Importe, Costo†, Margen† |
  | refunds / credit_notes | Folio, Fecha, Sucursal, Cliente, Cantidad, Importe |
  | payments | Folio, Fecha, Sucursal, Cliente, Forma de pago, Importe |
  | stock | Producto (código + nombre), Almacén, + the kind's own `figures` |

  † only when the server sent them. Folio and Fecha in mono (`RecordIdText`,
  `TimestampText`); ID columns leading.
- **Row click** opens the document's screen (`RecordLink` targets: sales order, customer
  refund, fiscal document, customer payment) (FR-021). Stock rows have no document and no
  hover affordance. No row icons.
- **Sort**: Folio/Fecha/Importe headers sort on the server (`sort` = document, date,
  amount); other headers don't sort — gap in `DataTableView`, Open Questions 7.
- **Pagination**: `CatalogPagination`, 20 per page (FR-018).
- **No search, no facets** — the detail endpoint has no free-text search and its filters
  are the alert's, so the filter row is omitted entirely (§VI: no placeholder search).

### State: loading / empty / error

```
│ [←] Partidas sin costo                                                [⤓ Exportar] (off)  │
│ 1–16 dic 2026 · Saltillo · Sin IVA                                                         │
│                                                                                            │
│   loading:  ◌ Cargando…                                                                    │
│   empty:    No hay documentos para esta alerta.        (count changed since Tablero)       │
│   error:    ⓘ <message from the error code>                              [Reintentar]      │
```

- `ListStateViews` loading / empty / failed. Export is disabled until rows exist.
- Empty is reachable when the data changed between Tablero and the drill-down (server cache
  is 3 min) — the message doesn't claim the alert was wrong.

### Compact tier

```
┌──────────────────────────────┐
│ [←] Pedidos a crédito ven… ⤓ │
├──────────────────────────────┤
│ Al 16 dic · Todas · Sin IVA  │
│ ┌────────────┐┌────────────┐ │
│ │Documentos  ││Saldo       │ │
│ │12          ││$48,210.00  │ │
│ └────────────┘└────────────┘ │
├──────────────────────────────┤
│ Folio     Cliente      Saldo │
│ V-30251   Ferretería…  8,120 │
│ V-30198   Construcc…   6,004 │
├──────────────────────────────┤
│        1–20 de 12  ‹ 1 ›     │
└──────────────────────────────┘
```

- `DataTableView`'s existing compact behavior: the frozen Folio column, the amount column
  and as many middle columns as fit; Fecha, Sucursal and Vendedor are dropped first (least
  needed to identify the document). Truncation at phone width is accepted until the
  mobile-UX specs (team convention).
- Export collapses to an icon in the app bar.

---

## Dialog: Exportar (`ResponsiveDialog` — dialog on medium+, bottom sheet on phones)

### State: choose format

```
┌──────────────────────────────────────────────┐
│ Exportar «Pedidos a crédito vencidos»     ✕  │
├──────────────────────────────────────────────┤
│ 12 documentos · Al 16 dic 2026 · Sin IVA     │
│                                              │
│ Formato                                      │
│ (●Excel (XLSX))  (PDF)  (CSV)                │
│                                              │
├──────────────────────────────────────────────┤
│                  [Cancelar]     [Exportar]   │
└──────────────────────────────────────────────┘
```

- `ResponsiveDialog` with `ChoiceChip`s (FR-022). PDF is shown but, when the drill-down's
  total is over 2,000, selecting it shows the inline note below instead of enabling
  Exportar (story 4 scenario 3) — the app knows `total` before asking.

```
│ (Excel (XLSX))  (●PDF)  (CSV)                │
│ ⓘ Un PDF admite hasta 2,000 renglones;       │
│   este listado tiene 3,482. Usa XLSX o CSV.  │
```

### State: preparing (background job)

```
┌──────────────────────────────────────────────┐
│ Exportar «Partidas bajo costo»            ✕  │
├──────────────────────────────────────────────┤
│ ◌ Preparando archivo CSV…                    │
│   Puedes cerrar esta ventana; te avisaremos  │
│   cuando esté listo.                         │
├──────────────────────────────────────────────┤
│                                  [Cerrar]    │
└──────────────────────────────────────────────┘
```

- Shown when the job comes back pending/running (FR-023). Closing keeps polling in the
  background; readiness is announced with a `SnackBar` carrying a "Descargar" action
  (assumed — Open Questions 9).

### State: ready

```
│ ✓ Archivo listo · 14,820 renglones           │
│   Disponible hasta el 17 dic 2026 10:42      │
│                       [Cerrar] [Descargar]   │
```

- A small export (≤10,000 rows, every PDF) skips straight here and downloads/shares at once
  without the extra tap (FR-023, story 4 scenario 1); this state is what the user sees
  when they return to a large one.

### State: failed / expired / forbidden

```
│ ⓘ No se pudo generar el archivo.                     [Exportar de nuevo]  │
│ ⓘ El archivo expiró el 15 dic 2026 10:42.            [Exportar de nuevo]  │
│ ⓘ No tienes permiso para descargar este listado completo.                 │
```

- `InfoBanner`/`FormErrorBanner` text from the error code (`analytics.export_not_ready`,
  `analytics.export_expired`, `auth.forbidden`, `analytics.pdf_too_large`) (FR-024).

### Compact tier

- The same content in a bottom sheet; buttons full-width at the bottom. "Descargar" opens
  the platform share/save sheet on phones (assumed; Open Questions 10).

---

## Open Questions

1. **Period presets inline or in the filter sheet?** The canvas shows period chips inline on
   Tablero; constitution §VI forbids facet controls inline in the filter row and requires the
   badged filters button + sheet. Options: (a) follow §VI — everything in the sheet, current
   choice in the scope line; (b) treat Tablero as not a list screen and keep inline chips
   (needs a recorded deviation or a constitution amendment). **Wireframe assumed (a).**
2. **KPI card with change and sparkline.** `KpiTile` has icon, value and label only. Options:
   (a) extend `KpiTile` in `core/widgets/` with an optional change line and sparkline slot;
   (b) a new analytics-only tile in the feature. **Wireframe assumed (a)** — the shared tile
   keeps one look across Home, CxC, CxP and Tablero.
3. **Alert card.** Needs label, optional branch, count, amount, tappable or not. Options:
   (a) `KpiTile` with `alert` tone + tap callback (extend it); (b) a new shared `AlertCard`.
   **Wireframe assumed (a)**, kept to one widget with question 2.
4. **No chart component exists** (and no chart dependency in `pubspec.yaml`). Line (with
   comparison), bar, donut and heatmap are needed, plus a sparkline. Options: (a) add a chart
   package and wrap it in `core/widgets/` charts themed from the design tokens; (b) hand-draw
   with `CustomPaint`. **Wireframe assumed (a)**; the package choice belongs to the plan.
   Also undecided: chart interaction (tooltips on hover/long-press) — assumed tooltips only,
   no tapping a bar to drill (bars have `drill` filters, which is Explorar territory).
5. **Which families to request.** The client can't know which families the user holds before
   asking. Options: (a) one dashboard call per known family (6), sections whose answer is
   empty disappear; (b) derive families from the user's privileges client-side and request
   only those; (c) one unfiltered call first, then per family. **Wireframe assumed (a)**:
   simplest, matches the API's "a family you lack gives nothing, not an error"; costs up to
   6 requests per load.
6. **"No data" explanation.** Should Tablero explain *why* a family is missing (inventory
   history starts 2025-02-07)? Assumed: only in the all-empty state, and only that one known
   reason.
7. **Server-side sort in `DataTableView`.** Its sort is client-side (`comparator`). The
   drill-down must sort across pages on the server. Options: (a) add a server-sort mode
   (header taps report the column; the screen refetches); (b) a sort menu in the app bar.
   **Wireframe assumed (a)**; no existing list sorts on the server today (`DataTableView`
   only sorts the loaded rows by `comparator`).
8. **Menu position of Análisis.** Assumed between Finanzas and Sistema. Could also come first
   (it's the owner's landing view). Should Home link to it?
9. **Notifying a background export when the dialog is closed.** Assumed: a `SnackBar` with
   "Descargar" when ready, wherever the user is; lost if they sign out. Alternative: only
   reopen the dialog from the drill-down's Export action to see its state (no global
   notice). Spec FR-025 only requires the latter.
10. **Saving XLSX/CSV.** The app's file output today (`PrintingDocumentOutput`) shares PDFs
    only. Downloading XLSX/CSV on web, desktop and phones needs a general "save/share a file"
    path. Options: (a) generalise the document output to any file type; (b) open the
    server's `download_url` in the browser/OS. **Wireframe assumed (a)** — `download_url`
    needs the user's token, which a browser download wouldn't carry.
11. **Drill-down URL.** The detail definition (kind, period, branch, flag, filters, VAT) must
    survive reload and back navigation. Options: (a) encode it in the route's query string;
    (b) pass it in memory (breaks reload/deep links). **Wireframe assumed (a)**, consistent
    with the app's URL-reflected filters.
12. **Stock rows' columns.** The `stock` kind's `figures` vary; which of them the alert
    drill-downs show (on hand, reorder point, last movement, value†) is not in the spec.
    Assumed: whatever `figures` carries, in the API's order, labelled from their keys.
