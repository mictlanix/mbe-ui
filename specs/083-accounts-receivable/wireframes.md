# Wireframes: Accounts Receivable (Cuentas por cobrar)

**Spec**: [spec.md](./spec.md) | **Drawn**: 2026-11-29 | **Fidelity**: low

Drawn from the spec before planning. Layout is indicative, not prescriptive. Every dimension, colour and spacing comes from the design tokens (constitution §V).

The destination sits with Pagos, Notas de crédito and Devoluciones, gated on `PrivilegeGate(SystemObject.accountsReceivable, AccessRight.read)` (FR-001). Routes are drawn as `/sales/receivables` and `/sales/receivables/:customerId`. Planning fixes the real paths.

**Names.** Summary rows carry the customer name and the sales agent's name (`sales_agent_name`). Order rows carry the facility code but only an id for the salesperson (Open Question 4). Payments are drawn as `#id`, as Pagos labels them. Orders are drawn by their folio (`<facility code>-<serial>`), or `#id` when there is no serial.

**Amounts** come from the server as strings and are shown with the app's money format, never recomputed (FR-018).

## Screen: Cuentas por cobrar summary (`/sales/receivables`)

### State: populated, administrator or holder of 101 (all facilities)

```text
┌ Ventas ▸ Cuentas por cobrar ───────────────────────────────────────────────────────────────┐
│ (i) Todas las sucursales                                               [⚲ Filtros (0)]     │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ Adeudo 482,310.00 · Vencido 131,904.50 · Al corriente 350,405.50 · 1–30 62,100.00 ·        │
│ 31–60 41,250.00 · 61–90 18,004.50 · +90 10,550.00                                          │
├──────────────────┬──────────┬──────────┬─────────┬────────┬────────┬────────┬───────┬──────┬────────┬───────┤
│ Cliente          │   Adeudo │  Vencido │ Al corr.│   1–30 │  31–60 │  61–90 │   +90 │ Neto │    Uso │Agente │
├──────────────────┼──────────┼──────────┼─────────┼────────┼────────┼────────┼───────┼──────┼────────┼───────┤
│ Constructora Ri… │ 96,400.00│ 40,200.00│56,200.00│30,000.0│10,200.0│    0.00│   0.00│ 9…   │⚠ 112.00 %│ L. Paz│
│ Ferremat del Su… │ 51,020.00│      0.00│51,020.00│    0.00│    0.00│    0.00│   0.00│ 5…   │   34%  │ —     │
│ Grupo Herrera    │ 22,800.00│ 22,800.00│     0.00│    0.00│    0.00│12,250.0│10,550 │ 2…   │ Sin lím│ A. Ruiz│
│ …                                                                                                  │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│                                              ‹  1–50 de 137  ›   Filas: [50 ▾]             │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

- **Filter row**: `CatalogFilterBar` with no `search` (the endpoint has no free-text search, §VI) and the badged filters button opening `showCatalogFilterSheet`. No create action, because the screen creates nothing. FR-005.
- **Scope line**: `InfoBanner`, reading "Todas las sucursales" or "Sucursal CEN" when narrowed. FR-002.
- **Totals strip**: owed, overdue and the five buckets from `totals`, for the current filter. There is no shared totals component; drawn as a `FactStripRow`-style fact strip (Open Question 2). FR-004.
- **Table**: `DataTableView`, with money right-aligned and never ellipsized. Customer and agent may truncate, with a tooltip. Row click opens the customer's account. No Edit icon and no row icon: a receivable is not edited, and the only action (apply) lives in the account. FR-004.
- **Columns**: 11 of the 15 fields in FR-004. Credit, oldest order, limit, credit days and available credit show in the account header instead (Open Question 1).
- **Uso** reads "Sin límite" when there is no limit, and "⚠ 112.00 %" with the error tone above 100%. Available credit shows in the cell's tooltip. FR-006.
- **Pagination**: `CatalogPagination`, server paged (limit up to 200).

### State: scoped user (Read on 18, no 101, not administrator)

```text
│ (i) Sucursal CEN                                                       [⚲ Filtros (0)]     │
```

- Same screen, with the facility facet absent from the drawer. FR-002.

### State: filter drawer open

```text
                                         ┌ Filtros ─────────────────────────────┐
                                         │ Ordenar por                          │
                                         │  (•) Mayor adeudo                    │
                                         │  ( ) Mayor vencido                   │
                                         │  ( ) Pedido más antiguo              │
                                         │ ──────────────────────────────────── │
                                         │ [ ] Solo vencidos                    │
                                         │ Cliente     [ Buscar cliente…    ▾ ] │
                                         │ Agente      [ Todos              ▾ ] │
                                         │ Sucursal    [ Todas              ▾ ] │  ← 101/admin only
                                         │ ──────────────────────────────────── │
                                         │ [Limpiar]                 [Aplicar]  │
                                         └──────────────────────────────────────┘
```

- `showCatalogFilterSheet`. The customer is a `CatalogEntityPicker`, because the server filters by id. The facility facet appears for 101 holders and administrators only. FR-002, FR-005.
- **Sort** sits in the drawer because the shared table sorts client-side and only when it isn't paginated, while this list is server-sorted and paged. No shared server-sort control exists (Open Question 3).
- **"Solo vencidos"** is a two-state checkbox, not tri-state. The server's `overdue=false` means "all", not "not overdue", so there is no third state to offer.
- **Agent options**: drawn as a picker (Open Question 5).
- Changing a filter or the sort returns to page 1 (Edge Cases).

### State: loading / empty / filtered-empty / error / no access

```text
│ (i) Todas las sucursales                                               [⚲ Filtros (2)]     │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│   loading:        ListStateViews.loading                                                   │
│   empty:          "No hay cuentas por cobrar abiertas."                                    │
│   filtered-empty: "Ningún cliente coincide con los filtros."   [Limpiar filtros]           │
│   error:          ListStateViews.error  "No se pudo cargar…"   [Reintentar]                │
│   403 facility:   ErrorBanner "No tienes acceso a esa sucursal." → reload without facility │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

- In the empty states the totals strip is hidden.
- No Read on 18: the destination is absent, and the route answers as not permitted (FR-001).
- A deep link naming a facility the user can't see is refused with 403. The screen says so and falls back to the user's own scope (Edge Cases).

### Compact tier

```text
┌ Cuentas por cobrar ──────── [⚲ (0)] ┐
│ (i) Sucursal CEN                     │
│ Adeudo 482,310.00 · Vencido 131,9…   │  ← strip wraps
├──────────────────────────────────────┤
│ Constructora Rivera          96,400.00│
│ Vencido 40,200.00 · Uso ⚠ 112.00 %   │
├──────────────────────────────────────┤
│ Ferremat del Sureste         51,020.00│
│ Vencido 0.00 · Uso 34%               │
├──────────────────────────────────────┤
│        ‹ 1–50 de 137 ›               │
└──────────────────────────────────────┘
```

- Rows become two-line tiles with name, owed, overdue and utilization. The buckets, net and agent drop: buckets are only readable side by side, and the account shows them all. The totals strip wraps onto as many lines as it needs.

## Screen: Customer account (`/sales/receivables/:customerId`)

A full detail screen: it owns two child collections and needs its own URL (§VI record surface).

### State: populated, user with Customer Payments update

```text
┌ ← Cuentas por cobrar ▸ Constructora Rivera ────────────────────────────────────────────────┐
│ Adeudo 96,400.00 · Vencido 40,200.00 · Saldo a favor 1,500.00 · Neto 94,900.00            │
│ Límite 85,000.00 · 30 días · Uso ⚠ 112.00 % · Disponible 0.00 · Más antiguo 2026-08-14   │
│ Al corriente 56,200.00 · 1–30 30,000.00 · 31–60 10,200.00 · 61–90 0.00 · +90 0.00         │
│                                      [Estado de cuenta]  [✉ Enviar por correo]            │
├─ Pedidos abiertos ─────────────────────────────────────────────────────────────────────────┤
│ Folio   │ Fecha     │ Vence     │ Días    │ Suc. │ Facturas  │  Total  │ Deduc.│ Aplicado│   Saldo │   │
├─────────┼───────────┼───────────┼─────────┼──────┼───────────┼─────────┼───────┼─────────┼─────────┼───┤
│ CEN-881 │ 2026-08-14│ 2026-09-13│ 77 (61–90)│ CEN│ A-1204    │20,000.00│  0.00 │10,000.00│10,200.00│ ⊕ │
│ SUR-102 │ 2026-10-02│ 2026-11-01│ 28 (1–30)│ SUR │ —         │30,000.00│  0.00 │    0.00 │30,000.00│ ⊕ │
│ CEN-934 │ 2026-11-20│ 2026-12-20│  0 (Al c.)│ CEN│ A-1290,+1 │56,200.00│  0.00 │    0.00 │56,200.00│ ⊕ │
├─ Pagos por aplicar ────────────────────────────────────────────────────────────────────────┤
│ Pago   │ Fecha      │ Método        │ Moneda │      Monto │  Por aplicar │                 │
├────────┼────────────┼───────────────┼────────┼────────────┼──────────────┤                 │
│ #4410  │ 2026-11-25 │ Transferencia │ MXN    │   5,000.00 │     1,500.00 │                 │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

- **Header**: three `FactStripRow` strips with the customer's figures. It repeats FR-004, and also carries credit, limit, credit days, available credit and oldest order, the five fields the summary row leaves out. FR-007.
- **Header actions**: "Estado de cuenta" (`OutlinedButton`) and "Enviar por correo" (`OutlinedButton.icon`) sit in the body, not the AppBar (§VI). Both need only Read on 18 (FR-003, FR-014, FR-015).
- **Open orders**: `DataTableView`, oldest due first, as the server orders them. Not paginated, because one customer's open orders are a bounded set from the server.
  - **Días** shows the days past due, with the bucket after it.
  - **Facturas** lists the live invoices' labels, truncating as "A-1290,+1" with a tooltip.
  - Row click opens the order where the user may open it (Open Question 6). Otherwise the row isn't clickable.
  - **⊕ "Aplicar pago"** is the one direct row icon (§VI: at most two icons). It shows only with Customer Payments update and a payment in the order's currency with something to apply. FR-007, FR-009, FR-011.
- **Columns not drawn**: currency and salesperson. Currency shows as a suffix on the money cells only when it isn't MXN (multi-currency is flagged off). Salesperson was left out of the drawing. Open Question 4 brings it back as a **Vendedor** column after Suc. (name or "—"), as [contracts/ui-contract.md](contracts/ui-contract.md) lists. At the compact tier it stays out of the tile.
- **Pagos por aplicar**: `DataTableView`. Row click opens the payment in Pagos, for Read on Customer Payments. Spec 059's "Aplicar a pedido" is reached from there. FR-008.

### State: scoped user

```text
│ Adeudo 96,400.00 · Vencido 40,200.00 · Saldo a favor 1,500.00 · Neto 94,900.00            │
│ Límite 85,000.00 · 30 días · Uso ⚠ 112.00 % · Disponible 0.00 · Más antiguo 2026-08-14   │
│ (i) Uso y disponible consideran todas las sucursales. El estado de cuenta también.         │
```

- `InfoBanner` under the header. FR-010, FR-016.

### State: nothing open in scope (deep link, or the last order just paid off)

```text
│ Adeudo 0.00 · Vencido 0.00 · Saldo a favor 1,500.00 · Neto -1,500.00                       │
│                                      [Estado de cuenta]  [✉ Enviar por correo]            │
├─ Pedidos abiertos ─────────────────────────────────────────────────────────────────────────┤
│   "Este cliente no tiene pedidos abiertos en tu alcance."                                  │
├─ Pagos por aplicar ────────────────────────────────────────────────────────────────────────┤
│ #4410  │ 2026-11-25 │ Transferencia │ MXN    │   5,000.00 │     1,500.00 │                 │
```

- The statement actions stay available (US2 #6, Edge Cases). A negative net shows as negative (Edge Cases).

### State: no payment can be applied

- No payments: the "Pagos por aplicar" section shows "Sin pagos por aplicar".
- No ⊕ icon on any row: either no payment is available in that order's currency, or the user lacks Customer Payments update (FR-003, US3 #4).

### State: after an apply

- The account, the summary (when it is open in the stack) and any open view of that payment or order refetch (FR-013). An order brought to 0.01 or less drops off the list.

### State: loading / not found / error / 403 facility

```text
│   loading:   ListStateViews.loading under the header placeholder                           │
│   404:       "Cliente no encontrado."                     [Volver a Cuentas por cobrar]    │
│   error:     ErrorBanner "No se pudo cargar…"              [Reintentar]                    │
│   403:       ErrorBanner "No tienes acceso a esa sucursal." → reload in own scope          │
```

### Compact tier

```text
┌ ← Constructora Rivera ───────────────┐
│ Adeudo 96,400.00 · Vencido 40,200.00 │
│ Neto 94,900.00 · Uso ⚠ 112.00 %      │
│ [Más detalles ▾]                     │  ← discloses limit, days, buckets
│ [Estado de cuenta] [✉ Enviar]        │
├─ Pedidos abiertos ───────────────────┤
│ CEN-881 · vence 2026-09-13   10,200.00│
│ 77 días (61–90) · CEN          [⊕]   │
├──────────────────────────────────────┤
│ SUR-102 · vence 2026-11-01   30,000.00│
│ 28 días (1–30) · SUR           [⊕]   │
├─ Pagos por aplicar ──────────────────┤
│ #4410 · 2026-11-25            1,500.00│
└──────────────────────────────────────┘
```

- The header collapses behind the `FactStripRow` disclosure toggle, the pattern of the order header (spec 049).
- Order tiles keep folio, due date, days and bucket, facility and balance. Fecha, Facturas, Total, Deducciones and Aplicado drop to the order's own detail.

## Dialog: Aplicar pago (`ResponsiveDialog`)

### State: populated

```text
┌ Aplicar pago a CEN-881 ─────────────────────────────────────────┐
│ Saldo del pedido 10,200.00 MXN                                  │
│                                                                 │
│ Pago                                                            │
│ (•) #4410 · 2026-11-25 · Transferencia · por aplicar 1,500.00   │
│ ( ) #4398 · 2026-11-19 · Cheque        · por aplicar   600.00   │
│                                                                 │
│ Monto    [ 1,500.00        ]   máx. 1,500.00                    │
│                                                                 │
│                                  [Cancelar]  [Aplicar]          │
└─────────────────────────────────────────────────────────────────┘
```

- The dialog lists only payments in the order's currency with an unapplied amount above 0.01, from the account's "Pagos por aplicar". FR-011.
- The amount starts at min(order balance, unapplied) and follows the chosen payment. The hint shows the cap. FR-012.
- It uses the spec 059 application request. "Aplicar" is a `FilledButton` that is disabled while sending, to guard against a double tap.

### State: validation

```text
│ Monto    [ 2,000.00        ]                                    │
│          ⚠ No puede exceder 1,500.00 (lo que queda del pago).   │
```

- `InlineErrorText` under the field. The dialog refuses, before sending, an amount above either cap, 0 or less, or more than 2 decimals. FR-012.

### State: server refusal

```text
│ ⚠ El pedido ya quedó pagado. Se actualizó la cuenta.            │  ← FormErrorBanner
```

- A coded message (FR-017, constitution §III). On a stale-data refusal the dialog closes and the account reloads (US3 #5).

## Dialog: Estado de cuenta (`DocumentPreviewDialog`)

```text
┌ Estado de cuenta · Constructora Rivera ───────────── [⎙] [⤓] [✕] ┐
│ (i) Incluye todas las sucursales.                    ← scoped only│
│ ┌───────────────────────────────────────────────────────────────┐ │
│ │                    server-rendered PDF pages                  │ │
│ │                    (DocumentPageViewer)                       │ │
│ └───────────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────────┘
```

- `DocumentPreviewDialog` / `DocumentPageViewer` with print and download from `DocumentActions`. The file is named as the server names it (`estado-de-cuenta-{id}.pdf`). FR-014.
- **Scope note**: drawn inside the preview. Whether the shared dialog can hold a banner is Open Question 7. FR-016.

## Dialog: Enviar estado de cuenta (`ResponsiveDialog`)

### State: populated

```text
┌ Enviar estado de cuenta ────────────────────────────────────────┐
│ Contactos del cliente                                           │
│ [✓] Mariana Rivera · mariana@constructorarivera.mx              │
│ [ ] Cuentas por pagar · cxp@constructorarivera.mx               │
│                                                                 │
│ Otros destinatarios                                             │
│ [ contador@despacho.mx ✕ ] [ escribe un correo…            ]    │
│                                                                 │
│ 2 destinatarios (máx. 10)                                       │
│ (i) Incluye todas las sucursales.                ← scoped only  │
│                                  [Cancelar]  [Enviar]           │
└─────────────────────────────────────────────────────────────────┘
```

- This is the recipient pattern of the quote and purchase-order email dialogs (contact chips plus typed addresses), which are two feature-local copies today (Open Question 8). FR-015, FR-016.
- Only contacts with an address are listed. The count is after removing duplicates.

### State: validation

```text
│ [ contador@despacho ✕ ]  ⚠ Correo no válido.                    │
│ ⚠ Elige al menos un destinatario.   /   ⚠ Máximo 10 destinatarios. │
```

### State: no contact with an address

```text
│ Contactos del cliente                                           │
│   "Este cliente no tiene contactos con correo."                 │
│ Otros destinatarios                                             │
│ [ escribe un correo…                                       ]    │
```

### State: sending / mailer error / success

```text
│ sending:   [Enviar] disabled, progress                                        │
│ 503:       ⚠ El envío de correo no está configurado. No se envió.  (dialog stays) │
│ 502:       ⚠ El servidor de correo rechazó el envío. No se envió.  (dialog stays) │
│ success:   dialog closes → SnackBar "Enviado a mariana@…, contador@… · 11:42"  │
```

- A failure keeps the recipients for a retry (US4 #6). Success lists the recipients and the time from the server's response (US4 #5). FR-017.

## Open Questions

1. **The summary row has 15 fields (FR-004), but 11 fit without horizontal scroll.** The options are to show all 15 with ellipsis, show 11 and move credit, oldest order, limit, credit days and available credit to the account header, or make the columns configurable. The wireframe assumes 11 columns, with available credit as the "Uso" tooltip and the other four in the header. If confirmed, FR-004 should be reworded to list the row columns and the header fields separately.
   **Resolved** (spec Clarifications, 2026-11-29): 11 columns as drawn. FR-004 and FR-007 now list the row columns and the header fields separately.
2. **No shared totals strip.** The options are to reuse `FactStripRow` (built for document headers) or add a small shared `core/widgets` totals strip that #80 also uses. The wireframe assumes `FactStripRow`-style facts. Planning should decide whether that widget's trailing-slot design fits a strip with no trailing control.
   **Resolved** (plan, 2026-11-29): `FactStripRow` of `CompactField`s with an empty trailing slot. No new widget.
3. **No shared server-side sort control.** `DataTableView` sorts client-side and only when it isn't paginated. The options are a "Ordenar por" group in the filter drawer, a sort dropdown in the filter row (§VI keeps that row for search and entity actions), or teaching `DataTableView` server-sort headers. The wireframe assumes the drawer, with the badge counting a non-default sort as a filter.
   **Resolved** (plan, research R5): an "Ordenar por" radio group in the drawer, and the badge counts a non-default sort.
4. **Order rows have a salesperson id but no name.** `OpenDocument.salesperson` is an int, and no name field comes with it. The options are to drop the column, resolve names client-side from the employee list (which needs Employees read), or ask mbe-api for `salesperson_name`, as it did for list rows in api#324–#330. The wireframe drops the column. FR-007 lists salesperson, so this either amends FR-007 or adds an mbe-api issue.
   **Resolved**: names come from the employee list for users with Read on Employees, and "—" shows for everyone else, until mbe-api#363 adds `salesperson_name` (FR-007a). Planning adds the column back to the open-orders table.
5. **Where do sales-agent filter options come from?** The options are the agents on the loaded page (incomplete across pages), the employee list (needs Employees read), or a server-provided list. The wireframe draws a picker and leaves the source to planning, as the spec's Assumptions do.
   **Resolved**: the Pedidos salesperson picker is reused, and the facet shows only to administrators and Employees readers (FR-005).
6. **What does an order row open?** Pedidos opens the user's own orders only (spec 029), so a collections clerk usually can't open another seller's order there. The options are Pedidos where allowed and nothing otherwise, a read-only order view reachable from AR, or no link at all. The wireframe makes the row clickable only when the target allows it (FR-009). Planning has to find a target that a reader of 18 can open, or accept that most rows aren't links.
   **Resolved** without asking: the spec 059 payment view already has an order-link rule, and FR-009 reuses it.
7. **The scope note on the statement preview.** `DocumentPreviewDialog` may not take a banner. The options are to add an optional banner slot to the shared dialog, show the note in the account beside the button (it is already there for scoped users), or both. The wireframe draws it inside the preview. The account's `InfoBanner` alone may be enough for FR-016.
   **Resolved** (plan, research R14): the note sits in the account's `InfoBanner` and in the email dialog. `DocumentPreviewDialog` is unchanged.
8. **A third copy of the email-recipients dialog.** Quotes and purchase orders each have a feature-local dialog with the same contact-chips-plus-typed-addresses behaviour. The options are a third copy, or extracting a shared recipients dialog that the statement uses, with #80 (supplier statement) as the fourth caller. The wireframe assumes the shared pattern. Planning should decide whether to extract it now, since #80 needs it too.
   **Resolved**: build a shared dialog now, used by the statement and later #80. Quotes and purchase orders move over in mbe-ui#322.
