# Wireframes: Expense Vouchers (Tickets de gasto)

**Spec**: [spec.md](./spec.md) | **Drawn**: 2026-11-28 | **Fidelity**: low

Drawn from the spec before planning. Layout is indicative, not prescriptive. Every dimension, colour and spacing comes from the design tokens (constitution §V). Facility and session are drawn as names and numbers. How the facility name is resolved from the id the server returns is Open Question 1.

The list joins the "Operación" navigation group right after Cortes de caja. It is gated on `PrivilegeGate(SystemObject.expenseTicket, AccessRight.read)` (FR-001). Routes sit under `/sales`, next to `/sales/cash-sessions`.

A voucher uses a **full detail screen**, not the side panel. It owns a child collection (its lines) and needs its own URL (§VI record surface), as 080's purchase order does.

## Screen: Tickets de gasto list (`/sales/expense-vouchers`)

### State: populated, user with an open session

```text
┌ Operación ▸ Tickets de gasto ────────────────────────────────────────────────────────┐
│                                                  [⚲ Filtros]  [＋ Nuevo ticket]      │
├────────┬──────────────┬───────────────┬──────────────┬──────────┬────────┬───────────┤
│ Número │ Fecha        │ Creó          │ Estado       │ Sucursal │ Pt.    │     Total │
├────────┼──────────────┼───────────────┼──────────────┼──────────┼────────┼───────────┤
│  10234 │ 28/11 12:40  │ L. Pérez      │ (Borrador)   │ Matriz   │      1 │    350.00 │
│  10233 │ 28/11 11:05  │ L. Pérez      │ (Confirmado) │ Matriz   │      2 │  1,180.00 │
│  10229 │ 28/11 09:12  │ R. Díaz       │ (Anulado)    │ Matriz   │      1 │    600.00 │
│  10220 │ 27/11 18:30  │ R. Díaz       │ (Cancelado)  │ Matriz   │      0 │      0.00 │
├────────┴──────────────┴───────────────┴──────────────┴──────────┴────────┴───────────┤
│                                              1–20 de 214   ‹  1  2  3 … 11  ›        │
└──────────────────────────────────────────────────────────────────────────────────────┘
```

- Filter row: `CatalogFilterBar` with **no search control**, because the list API has no free-text search (§VI: omit it, don't reserve space). It holds the badged filters button and a filled "Nuevo ticket" (Create on 82, FR-002, FR-006).
- Table: `DataTableView`, newest first (FR-003). Estado is a `StatusChip` with four labels. Anulado (confirmed, then voided) is told apart from Cancelado (a cancelled draft) using `status` + `voided` (FR-005, Open Question 3). The Sucursal column appears **only for administrators**. Non-administrators see one facility, so it would be noise (FR-004).
- Row: no icons. Tapping a row opens the detail, as in 079 and 080's document lists. The detail decides between editable and read-only (US3 #4).
- Pagination: `CatalogPagination` (FR-003).

### State: user without an open session

```text
┌ Operación ▸ Tickets de gasto ────────────────────────────────────────────────────────┐
│                                                  [⚲ Filtros]  [＋ Nuevo ticket]░░     │
│ ⓘ Abre una sesión de caja para registrar tickets de gasto.                           │
├────────┬──────────────┬───────────────┬──────────────┬──────────┬────────┬───────────┤
│  …same table…                                                                         │
```

- "Nuevo ticket" is drawn disabled, and an `InfoBanner` below the filter row says why (FR-006, US1 #4). §VI requires the toolbar action to communicate state. Disabled plus a reason is that state. Hiding the button is the alternative, in Open Question 4.
- A user without Create on 82 sees neither the button nor the banner (FR-002).

### State: filter drawer open

```text
┌───────────────────────────────┐
│ Filtros                    ✕  │
│ Mostrar                       │
│ (Mis tickets) (Todos)         │
│ Estado                        │
│ (Borrador) (Confirmado)       │
│ (Cancelado/Anulado)           │
│ Creó      [ Todos         ▾ ] │  ← with Read on Employees only
│ Fecha     [ 01/11 – 28/11   ] │
│ Sucursal  [ Todas         ▾ ] │  ← administrators only
│ [Limpiar]          [Aplicar]  │
└───────────────────────────────┘
```

- `showCatalogFilterSheet`. Mostrar defaults to Todos. "Mis tickets" sends the signed-in user's employee id as `creator` and counts in the badge. Estado uses single-select chips over the server's three values: a voided voucher is `cancelled` there (clarified). Creó is a `CatalogEntityPicker<Employee>`, shown only with Read on Employees (6). It overrides Mostrar when set (FR-004). Fecha is a `DateRangeFilterChip`. Sucursal is a `CatalogEntityPicker<Facility>`, shown only to administrators (FR-004).

### State: loading / empty / filtered-empty / error / no access

```text
┌──────────────────────────────────────┐ ┌──────────────────────────────────────┐
│               [⚲]  [＋ Nuevo ticket] │ │              [⚲ ①]  [＋ Nuevo ticket]│
│   Aún no hay tickets de gasto.       │ │  Ningún ticket coincide con los      │
│                                      │ │  filtros. [Limpiar filtros]          │
└──────────────────────────────────────┘ └──────────────────────────────────────┘
  empty                                    filtered-empty
```

- `CatalogListStateView` renders loading, empty, filtered-empty and error. Error is an `ErrorBanner` with retry. Without Read on 82 the nav entry is absent and the route redirects (FR-001).

### Compact tier

```text
┌──────────────────────────────┐
│               [⚲ ①] [＋ Nuevo]│
│ ⓘ Abre una sesión de caja…   │
├──────────────────────────────┤
│ 10234 · L. Pérez             │
│ (Borrador)          350.00   │
├──────────────────────────────┤
│ 10233 · L. Pérez             │
│ (Confirmado)      1,180.00   │
└──────────────────────────────┘
```

- Drops Fecha, Sucursal and Partidas. They are on the detail.

---

## Screen: Ticket de gasto detail (`/sales/expense-vouchers/:id`)

### State: own draft, user has an open session (editable)

```text
┌ ← Ticket de gasto 10234 ─────────────────────────────────────────────────────────────┐
│ Estado (Borrador)   Creó L. Pérez   Fecha 28/11/2026 12:40   Sesión 881 · Caja 1     │
│ Notas  Combustible camioneta 3                                          [✎ Notas]    │
├──────────────────────────┬───────────────────────────────────────┬───────────┬───────┤
│ Gasto                    │ Nota                                  │   Importe │       │
├──────────────────────────┼───────────────────────────────────────┼───────────┼───────┤
│ COMBUSTIBLE              │ Gasolina camioneta 3                  │    350.00 │ ✎ 🗑  │
├──────────────────────────┴───────────────────────────────────────┴───────────┴───────┤
│                                                                Total 350.00         │
├──────────────────────────────────────────────────────────────────────────────────────┤
│ [Cancelar ticket]                                  [Agregar gasto]  [Confirmar]      │
└──────────────────────────────────────────────────────────────────────────────────────┘
```

- Header: `FactStripRow`s in a `ResponsiveFormGrid` (US1 #1). The voucher number is shown with `RecordIdText`. Notes are edited in a dialog (FR-007, Open Question 5). The AppBar has no actions (§VI).
- Lines: `DataTableView`. ✎ 🗑 come from `buildCatalogRowActions`, shown only to the creator holding Update on 82 who has an open session (FR-007). Delete is the second row icon here because removing a line is part of editing the draft. Same as 080's lines.
- Totals band below the lines, in every state (FR-009).
- Action area: a `Wrap` of buttons with a filled "Confirmar" last. "Cancelar ticket" is warning-styled, on the left. All three need Update on 82 and creator ownership (FR-002, FR-010, FR-012). Confirmar is disabled while the total is 0, with the reason as a tooltip (US1 #5).

### State: own draft from a closed session

```text
┌ ← Ticket de gasto 10198 ─────────────────────────────────────────────────────────────┐
│ Estado (Borrador)   Creó L. Pérez   Fecha 26/11/2026 17:02   Sesión 870 (cerrada)    │
│ ⓘ Este ticket es de una sesión cerrada. Al confirmarlo pasará a tu sesión actual 881.│
│ …lines and totals as above…                                                          │
│ [Cancelar ticket]                                  [Agregar gasto]  [Confirmar]      │
└──────────────────────────────────────────────────────────────────────────────────────┘
```

- An `InfoBanner` warns before confirm (edge case, FR-010). The confirm dialog repeats it.
- If the creator has **no** open session, the banner says "Abre una sesión de caja para confirmar este ticket." Confirmar is hidden. Lines, notes and Cancelar ticket stay editable, because the server asks for a session only to create and confirm (FR-007, clarified).

### State: new draft, no lines

```text
┌ ← Ticket de gasto 10235 ─────────────────────────────────────────────────────────────┐
│ Estado (Borrador)   Creó L. Pérez   Fecha 28/11/2026 13:10   Sesión 881 · Caja 1     │
├──────────────────────────────────────────────────────────────────────────────────────┤
│ Gastos                                                                               │
│                 Agrega al menos un gasto para poder confirmar el ticket.              │
├──────────────────────────────────────────────────────────────────────────────────────┤
│                                                                  Total 0.00         │
│ [Cancelar ticket]                                  [Agregar gasto]  [Confirmar]░░    │
└──────────────────────────────────────────────────────────────────────────────────────┘
```

- "Nuevo ticket" on the list creates the draft right away and opens it here, as 080's flow does after its create dialog. There is no create form, because a voucher has no required header fields (Open Question 7).
- Empty catalog edge case: if the user cannot read Expenses (81), or it has no entries, "Agregar gasto" is disabled with a reason.

### State: confirmed, session open (void available)

```text
┌ ← Ticket de gasto 10233 ─────────────────────────────────────────────────────────────┐
│ Estado (Confirmado)  Creó L. Pérez  Fecha 28/11/2026 11:07  Sesión 881 · Caja 1      │
│ Notas  Material obra San Pedro                                                       │
├──────────────────────────┬───────────────────────────────────────┬───────────────────┤
│ Gasto                    │ Nota                                  │           Importe │
├──────────────────────────┼───────────────────────────────────────┼───────────────────┤
│ ARENA ANDESITA           │ 2 m³ entregados en obra               │            980.00 │
│ VARIOS                   │ Fletes                                │            200.00 │
├──────────────────────────┴───────────────────────────────────────┴───────────────────┤
│                                                              Total 1,180.00         │
├──────────────────────────────────────────────────────────────────────────────────────┤
│ [Anular ticket]                                                    [Imprimir]       │
└──────────────────────────────────────────────────────────────────────────────────────┘
```

- Read-only (FR-011). The date is the confirmation time.
- "Anular ticket" is warning-styled. It is shown only with Delete on 82 and while the voucher's session is open (FR-013). It does not depend on the viewer being the creator or having a session. Knowing whether the session is open is Open Question 8.
- "Imprimir" (Read on 82) opens the server's ticket in the existing document viewer (FR-015, §VII).

### State: confirmed in a closed session / voided / cancelled / not the creator

```text
┌ ← Ticket de gasto 10101 ──────────────────┐ ┌ ← Ticket de gasto 10229 ──────────────────┐
│ Estado (Confirmado)  Sesión 850 (cerrada) │ │ Estado (Anulado)   Sesión 881 · Caja 1    │
│ …lines, total…                            │ │ …lines, total…                            │
│                             [Imprimir]    │ │ (no actions)                              │
└───────────────────────────────────────────┘ └───────────────────────────────────────────┘
  closed session: print only (FR-014)           voided or cancelled: no actions (FR-015)
```

- Someone else's draft renders like the draft state with every action hidden (US5 #2).
- The void reason is not shown, because the server keeps it as an incidence that no screen reads (spec Assumptions).

### State: refusal / loading / not found

```text
┌ ← Ticket de gasto 10233 ─────────────────────────────────────────────────────────────┐
│ ⛔ La sesión de caja de este ticket ya está cerrada; no se puede anular.              │
│ …voucher reloaded, now read-only…                                                    │
└──────────────────────────────────────────────────────────────────────────────────────┘
```

- Refusals from an action show in a `FormErrorBanner`, with Spanish text built from the error code (FR-016). The voucher then reloads (edge case: two tabs).
- Loading shows a centered progress indicator. A 404, or a 403 from another facility, shows the shared not-found state with a back link (edge case).

### Compact tier

```text
┌ ← Ticket 10234 ──────────────┐
│ (Borrador) · L. Pérez        │
│ 28/11 12:40 · Sesión 881     │
│ Notas: Combustible cam… [✎]  │
├──────────────────────────────┤
│ COMBUSTIBLE           350.00 │
│ Gasolina camioneta 3   ✎ 🗑  │
├──────────────────────────────┤
│               Total 350.00   │
│ [Agregar gasto]              │
│ [Cancelar]       [Confirmar] │
└──────────────────────────────┘
```

- The header facts stack. Each line becomes a two-row card: category and amount, then the note and the row icons. The action `Wrap` breaks onto two rows, with Confirmar kept last.

---

## Dialogs (all `ResponsiveDialog`, refusals in `FormErrorBanner`)

```text
┌ Agregar gasto ──────────────────────────┐   ┌ Editar gasto ───────────────────────────┐
│ Gasto*    [ COMBUSTIBLE             ▾ ] │   │ Gasto*    [ COMBUSTIBLE             ▾ ] │
│ Importe*  [ 350.00     ]                │   │ Importe*  [ 350.00     ]                │
│ Nota      [ Gasolina camioneta 3      ] │   │ Nota      [ Gasolina camioneta 3      ] │
│                               20 / 500  │   │                               20 / 500  │
│              [Cancelar] [Agregar]       │   │              [Cancelar] [Guardar]       │
└─────────────────────────────────────────┘   └─────────────────────────────────────────┘
```

- Gasto: `CatalogEntityPicker<Expense>` over the Expenses catalog (81). Picking a category fills Nota with the category's comment, unless the user has already typed a note (FR-008, Open Question 9).
- Importe: above 0, at most 2 decimals, checked before sending (US1 #6). Nota has `maxLength` 500.

```text
┌ Notas del ticket ───────────────────────┐   ┌ ¿Eliminar gasto? ───────────────────────┐
│ Notas  [ Combustible camioneta 3      ] │   │ COMBUSTIBLE · 350.00                    │
│                               23 / 500  │   │            [Volver] [Eliminar]          │
│              [Cancelar] [Guardar]       │   └─────────────────────────────────────────┘
└─────────────────────────────────────────┘
```

```text
┌ ¿Confirmar ticket 10234? ─────────────────────────┐   ┌ Cancelar ticket 10234 ─────────────┐
│ 1 gasto · Total 350.00                            │   │ El ticket queda cancelado y no     │
│ Se descontará del efectivo esperado de la         │   │ cuenta en el corte.                │
│ sesión 881. Ya no se podrá editar.                │   │     [Volver] [Cancelar ticket]     │
│ (closed-session draft: "Pasará de la sesión 870   │   └────────────────────────────────────┘
│  a tu sesión actual 881.")                        │
│                        [Volver] [Confirmar]       │
└───────────────────────────────────────────────────┘
```

- Confirmar always asks, because it cannot be undone (FR-010). After it succeeds, a SnackBar shows "Ticket confirmado", and the detail reloads as confirmed with "Imprimir" in its action area (FR-011, US4). There is no print action in the SnackBar (research R9).
- Cancelar asks for no reason (FR-012).

```text
┌ Anular ticket 10233 ──────────────────────────────┐
│ 2 gastos · Total 1,180.00 · Sesión 881            │
│ El importe regresará al efectivo esperado.        │
│ Motivo*  [                                      ] │
│                                         0 / 500   │
│                      [Volver] [Anular ticket]     │
└───────────────────────────────────────────────────┘
```

- The reason must be 1–500 characters. "Anular ticket" stays disabled while it is empty (FR-013, US2 #2).

---

## Open Questions

Settled by `/speckit-clarify` (2026-11-28, see the spec's Clarifications): 2 → (c), but over **Employees**, because the server records the creator as an employee. 3 → (a), because the server has no `voided` filter. 6 → cancel and edit need no session (checked in mbe-api's service). 7 → (a). Settled in planning (plan.md, research.md): 1 → R3, 4 → (a), R5, 5 → (a), R8, 8 → (a), R6, 9 → as assumed, R7, 10 → no automatic print and **no print action in the SnackBar**; Imprimir is on the confirmed detail (R9).

1. **Facility name.** List rows and the voucher carry a `facility` id only. `creator_name` is already sent. *Assumed:* the facility-name lookup earlier screens use (as in 067/079). It is only needed for the administrator's Sucursal column and filter.
2. **Creator filter's picker.** `creator` is a user id. A user picker needs Read on Users, which most supervisors lack. Options: (a) a user picker, shown only with Read on Users; (b) a "Mostrar: Mis tickets / Todos" toggle; (c) both. *Assumed:* (c). The toggle is always there, and the picker appears for those who can read users.
3. **"Anulado" in the state filter.** The server's `status` filter takes draft, completed or cancelled, and `voided` is a separate flag on the row. A cancelled draft and a voided voucher are both `cancelled`. Options: (a) offer three chips (Borrador, Confirmado, Cancelado/Anulado together); (b) offer four chips and split cancelled on the client within the page, which breaks paging counts; (c) ask mbe-api for a `voided` filter. *Assumed:* (a) for the filter. The list still labels each row Cancelado or Anulado (FR-005). Planning checks whether the server already accepts a `voided` filter.
4. **Nuevo ticket without a session.** Options: (a) disabled, with an `InfoBanner` giving the reason (drawn); (b) hidden. *Assumed:* (a). §VI asks the toolbar action to communicate the state, and the cashier needs to know why they can't create.
5. **Notes editing.** Options: (a) an "✎ Notas" control opening a dialog (drawn); (b) a `ConfirmableTextField` inline in the header. *Assumed:* (a), matching 080's "Editar encabezado". Notes are the only header field.
6. **Cancel without an open session.** The server spec lists only "drafts only, by the creator" for cancel and names no session. *Assumed:* Cancelar ticket stays available without a session. Planning confirms against mbe-api, and hides it if the server refuses.
7. **Create without a dialog.** A voucher has no required header field, so "Nuevo ticket" creates the draft at once and opens it. That can leave empty drafts behind when someone clicks by mistake. Options: (a) create at once (drawn); (b) open a "new" detail that creates on the first added line. *Assumed:* (a). It is simpler, and stray drafts can be cancelled (US5).
8. **Is the voucher's session open?** The voucher carries only a `cash_session` id. Void and the closed-session banner need to know whether that session is open. Options: (a) fetch the cash session when the detail opens; (b) always offer Anular and let the server refuse. *Assumed:* (a). FR-013/FR-014 forbid offering an action that will be refused. The session number and drawer name in the header come from the same fetch.
9. **Note prefill overwrite.** Picking a category prefills its comment. If the user changes category after typing a note, should it be overwritten? *Assumed:* the note is only filled when it is empty or still holds the previous category's comment.
10. **Print after confirm.** The spec doesn't ask for automatic printing. *Assumed:* the success SnackBar offers "Imprimir", with no automatic print. Planning checks whether the POS ticket flow opens its print dialog automatically, and matches it if the cashier expects that.
