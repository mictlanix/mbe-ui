# Wireframes: Supplier Payments (Pagos a proveedores)

**Spec**: [spec.md](./spec.md) | **Drawn**: 2026-11-28 | **Fidelity**: low

Drawn from the spec before planning. Layout is indicative, not prescriptive. Every dimension, colour and spacing comes from the design tokens (constitution §V).

The destination joins the Compras group after Órdenes de compra, gated on `PrivilegeGate(SystemObject.supplierPayment, AccessRight.read)` (FR-001).

**Names.** Suppliers come by name on every payment row (`supplier_name`). Facilities, employees and order numbers come as ids. This drawing shows the facility as its code, an order as `#id`, and leaves out who created or applied a payment (Open Question 3).

**Folio** is drawn as `<facility code>-<serial>`, the label receipts already use, and "—" on the five legacy payments.

## Screen: Pagos a proveedores list (`/purchases/supplier-payments`)

### State: populated, user with Create on 21

```text
┌ Compras ▸ Pagos a proveedores ─────────────────────────────────────────────────────────────┐
│                                                       [⚲ Filtros]  [＋ Registrar pago]     │
├─────────┬────────────┬──────────────────────┬──────────┬───────────┬──────────┬──────────┬──────────┤
│ Folio   │ Fecha      │ Proveedor            │ Método   │ Ref.      │    Monto │  Crédito │ Estado   │
├─────────┼────────────┼──────────────────────┼──────────┼───────────┼──────────┼──────────┼──────────┤
│ CEN-118 │ 2026-11-28 │ Tornillería del Ba…  │ Transf.  │ SPEI 8821 │ 9,500.00 │ 1,240.00 │ (Vigente)│
│ CEN-117 │ 2026-11-27 │ Ferretera Norte      │ Efectivo │ —         │   800.00 │     0.00 │ (Vigente)│
│ SUR-042 │ 2026-11-26 │ Aceros Monterrey     │ Cheque   │ 004512    │ 3,000.00 │     0.00 │(Cancelado│
│ —       │ 2025-03-02 │ Ferretera Norte      │ Transf.  │ —         │ 1,100.00 │     0.00 │ (Vigente)│
├─────────┴────────────┴──────────────────────┴──────────┴───────────┴──────────┴──────────┴──────────┤
│                                                        1–20 de 143   ‹  1  2  3  ›                   │
└──────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

- **Filter row:** `CatalogFilterBar` with no search control, because `GET /supplier-payments` has no free-text search (§VI: omit it, don't reserve space). The badged filters button and a filled "Registrar pago" (Create on 21, FR-002) go in `actions`.
- **Table:** `DataTableView<SupplierPaymentSummary>`. Proveedor and Ref. truncate with a tooltip. Folio, Monto, Crédito and Estado never truncate (§VI). Estado is a `StatusChip`: Vigente / Cancelado (FR-003).
- **Row:** no icons, because a payment is never edited. Tapping a row opens the detail (FR-004).
- **Pagination:** `CatalogPagination`, newest first (FR-003).
- **Legacy row:** folio "—", credit 0.00 (FR-005).

### State: filter drawer open

```text
┌───────────────────────────────┐
│ Filtros                    ✕  │
│ Proveedor [ Todos         ▾ ] │
│ Fecha     [ Cualquier fecha ] │
│ Método    [ Todos         ▾ ] │
│ Estado                        │
│ (Todos) (Vigente) (Cancelado) │
│ Sucursal  [ Todas         ▾ ] │
│ [Limpiar]          [Aplicar]  │
└───────────────────────────────┘
```

- `showCatalogFilterSheet` (FR-003).
- **Proveedor:** `CatalogEntityPicker`, shown only with Read on Suppliers. With a supplier preset by "Ver pagos" (FR-005a), the badge counts it.
- **Fecha:** `DateRangeFilterChip`, with no default range, as on Pagos (spec 054).
- **Método:** the SAT `PaymentMethod` labels already used by `paymentMethodLabel`.
- **Sucursal:** a facility picker over every facility. The server has no facility limit on reading (Open Question 5).

### State: loading / empty / filtered-empty / error / no access

```text
┌──────────────────────────────────┐ ┌──────────────────────────────────┐
│        [⚲] [＋ Registrar pago]   │ │       [⚲ ②] [＋ Registrar pago]  │
│  Aún no hay pagos a proveedores. │ │ Ningún pago coincide con los     │
│                                  │ │ filtros. [Limpiar filtros]       │
└──────────────────────────────────┘ └──────────────────────────────────┘
  empty                                filtered-empty
```

- Loading, error with retry, and both empty variants come from `CatalogListStateView`.
- No access: the nav entry is hidden, and the route renders the shared not-permitted view (US2 #6).

### Compact tier

```text
┌ Pagos a proveedores ─────────────────┐
│                    [⚲]  [＋ Pago]    │
│ CEN-118 · 2026-11-28     9,500.00    │
│ Tornillería del Bajío   (Vigente)    │
│ Transf. · Crédito 1,240.00           │
│ ──────────────────────────────────── │
│ CEN-117 · 2026-11-27       800.00    │
│ Ferretera Norte         (Vigente)    │
└──────────────────────────────────────┘
```

- `DataTableView` stacked rows. Ref. is dropped, and crédito shows only when it isn't 0.
- The button takes the short label "Pago", as Pagos does.

## Dialog: Registrar pago (`ResponsiveDialog`, large)

### State: empty

```text
┌ Registrar pago a proveedor ─────────────────────────────────────────────┐
│ Proveedor                                                               │
│ [ Buscar proveedor…                                                  ▾] │
│ Método                              Monto                               │
│ [ Selecciona…                    ▾] [                           0.00]   │
│ Fecha                               Referencia                          │
│ [ 2026-11-28 10:42               📅] [                               ]  │
│ Notas                                                                   │
│ [                                                                    ]  │
│                                                                         │
│                                             [Cancelar]  [Registrar]     │
└─────────────────────────────────────────────────────────────────────────┘
```

- `ResponsiveFormGrid`, two columns at regular width (FR-006).
- **Proveedor:** `CatalogEntityPicker<SupplierListItem>`. It's a required field. Choosing a supplier loads its balance and orders (next state).
- **Método:** a dropdown of SAT payment methods.
- **Monto:** `PaymentAmountField`. Above 0, 2 decimals.
- **Fecha:** a date-time picker that defaults to now and allows no future date.
- **Referencia:** max 50 characters. **Notas:** max 500.
- **"Registrar":** always enabled. Validation runs on press, as in 059.

### State: supplier picked, orders with a balance

```text
┌ Registrar pago a proveedor ─────────────────────────────────────────────┐
│ Proveedor [ Tornillería del Bajío                                    ▾] │
│ ┌ Saldo del proveedor ────────────────────────────────────────────────┐ │
│ │ Debemos 14,300.00     A favor 0.00     Neto 14,300.00               │ │
│ └─────────────────────────────────────────────────────────────────────┘ │
│ Método [ Transferencia ▾]           Monto [                 9,500.00]   │
│ Fecha  [ 2026-11-28 10:42 📅]       Referencia [ SPEI 8821           ]  │
│ Notas  [                                                             ]  │
│ ─────────────────────────────────────────────────────────────────────── │
│ Aplicar a órdenes                                [Aplicar en orden]     │
├────────┬────────────┬────────────┬────────────┬────────────┬────────────┤
│ Orden  │ Confirmada │      Total │   Aplicado │      Saldo │    A pagar │
├────────┼────────────┼────────────┼────────────┼────────────┼────────────┤
│ #11074 │ 2026-11-03 │   8,260.00 │       0.00 │   8,260.00 │[ 8,260.00] │
│ #11080 │ 2026-11-12 │   6,040.00 │       0.00 │   6,040.00 │[ 1,240.00] │
├────────┴────────────┴────────────┴────────────┴────────────┴────────────┤
│                       Aplicado 9,500.00 · Queda como crédito 0.00       │
│                                             [Cancelar]  [Registrar]     │
└─────────────────────────────────────────────────────────────────────────┘
```

- **Saldo del proveedor:** owed / credit / net from the supplier balance (FR-007), as an `InfoBanner`-styled block or a `FactStripRow`.
- **Orders:** the supplier's orders with more than 0.01 left, oldest first (FR-007). The table is bounded in height and scrolls inside the dialog.
- **A pagar:** an amount field in each row (Open Question 1, component gap). A blank field means no application.
- **"Aplicar en orden":** fills A pagar oldest first, each up to its balance, until the amount runs out (FR-008). It overwrites what was typed.
- **Footer:** the running applied total and the credit left (FR-008).
- **Applications** are shown to every user with Create on 21 (Clarification Q1).
- **Changing Proveedor** clears every A pagar (edge case).

### State: validation errors

```text
│ Monto [                    -5.00]                                       │
│ ⚠ Escribe un monto mayor que cero, con dos decimales como máximo.       │
│ …                                                                       │
│ #11074 │ 2026-11-03 │   8,260.00 │       0.00 │   8,260.00 │[ 9,000.00] │
│        ⚠ No puede ser más que el saldo, 8,260.00.                       │
│                      Aplicado 9,000.00 · ⚠ Supera el monto del pago     │
```

- Each error shows under its own field or row. The footer turns into the error when the applied total is over the amount (FR-008).
- More than 50 applications: "Puedes aplicar a 50 órdenes como máximo por pago" in the footer.

### State: supplier has no order with a balance / cutoff not set

```text
│ Aplicar a órdenes                                                       │
│   Este proveedor no tiene órdenes por pagar. El pago quedará como       │
│   crédito a su favor.                                                   │
```
```text
│ ┌─────────────────────────────────────────────────────────────────────┐ │
│ │ ⓘ Aún no hay fecha de corte de saldos: ninguna orden acepta pagos.  │ │
│ │   El pago quedará como crédito a favor del proveedor.               │ │
│ └─────────────────────────────────────────────────────────────────────┘ │
```

- **No orders:** a `CatalogListStateView` empty variant in place of the table (US3 #4).
- **Cutoff not set** (`SupplierBalance.cutoff == null`): an `InfoBanner` replaces the orders block and the fill action (FR-011).

### State: cash method

```text
│ Método [ Efectivo               ▾]  Monto [                   800.00]   │
│ ┌─────────────────────────────────────────────────────────────────────┐ │
│ │ ⓘ Sale de tu caja (Caja 2, abierta hoy 08:05) con fecha y hora      │ │
│ │   actuales. Para un gasto sin orden de compra, usa un ticket de     │ │
│ │   gasto.                                                            │ │
│ └─────────────────────────────────────────────────────────────────────┘ │
│ Referencia [                     ]  (no date field)                     │
```
```text
│ ┌─────────────────────────────────────────────────────────────────────┐ │
│ │ ⚠ Para pagar en efectivo necesitas una caja abierta hoy.            │ │
│ │   [Ir a cajas]                                                      │ │
│ └─────────────────────────────────────────────────────────────────────┘ │
│                                             [Cancelar]  [Registrar̶]     │
```

- **With a session:** the date field is removed, and an `InfoBanner` names the session and carries the ticket-de-gasto hint (FR-009, Clarification Q3).
- **No session or a stale one:** a warning banner with a link (to the sessions list, or the stale session itself), and Registrar is disabled (US6 #2). This is the same check as `PosSessionBlockedBanner`.

### State: administrator without a facility

```text
│ Sucursal *                          Método                              │
│ [ Selecciona…                    ▾] [ Transferencia               ▾]   │
```

- A required facility picker joins the grid, for a non-cash method only (FR-010). With cash, the session decides the facility.

### State: saving / server refusal / unknown result

```text
│ ┌─────────────────────────────────────────────────────────────────────┐ │
│ │ ⚠ La orden #11080 ya no tiene ese saldo. No se registró el pago.    │ │
│ └─────────────────────────────────────────────────────────────────────┘ │
│ …fields still filled; orders reloaded…                                  │
```

- **Saving:** both buttons disabled, and the dialog can't be dismissed (as in 059).
- **Refusal:** `FormErrorBanner` with `localizeProblem` text (FR-018). The supplier's orders reload, and the other inputs stay as typed (edge case).
- **Unknown result** (network lost): 059's wording, "No sabemos si el pago se registró…".

### State: success

The dialog closes, the list refreshes, and the app pushes `/purchases/supplier-payments/<id>` (US1 #4).

### Compact tier

```text
┌ ✕ Registrar pago             [Registrar] ┐
│ Proveedor [ Tornillería del Bajío     ▾] │
│ Debemos 14,300.00 · A favor 0.00         │
│ Método    [ Transferencia             ▾] │
│ Monto     [                   9,500.00 ] │
│ Fecha     [ 2026-11-28 10:42         📅] │
│ Referencia[                            ] │
│ Notas     [                            ] │
│ Aplicar a órdenes     [Aplicar en orden] │
│ #11074 · 2026-11-03                      │
│ Saldo 8,260.00          [   8,260.00 ]   │
│ #11080 · 2026-11-12                      │
│ Saldo 6,040.00          [   1,240.00 ]   │
│ Aplicado 9,500.00 · Crédito 0.00         │
└──────────────────────────────────────────┘
```

- A full-screen `ResponsiveDialog` with one column. Order rows stack, and Total and Aplicado are dropped. The balance is what bounds the amount.

## Screen: Payment detail (`/purchases/supplier-payments/:paymentId`)

A full detail screen, not the panel: the payment owns a child collection (applications) and needs its own URL, so the order's Pagos section can link to it (§VI surface criteria).

### State: populated, credit left, user with Update + Delete

```text
┌ ← Pago a proveedor CEN-118 ────────────────────────────────────────────────────────────┐
│  Monto            Aplicado          Crédito                                            │
│  9,500.00         8,260.00          1,240.00             (Vigente)                     │
├────────────────────────────────────────────────────────────────────────────────────────┤
│ Proveedor  Tornillería del Bajío    Método  Transferencia     Fecha 2026-11-28 10:42   │
│ Sucursal   CEN                      Ref.    SPEI 8821                                  │
│ Notas      Factura A-2231                                                              │
│                                       [⊘ Cancelar pago]  [⊕ Aplicar]                   │
├────────────────────────────────────────────────────────────────────────────────────────┤
│ Aplicaciones                                                                           │
├──────────┬──────────────┬──────────────────┬──────────────┬─────────────────────┬──────┤
│ Orden    │     Aplicado │ Fecha            │ Estado       │                     │      │
├──────────┼──────────────┼──────────────────┼──────────────┼─────────────────────┼──────┤
│ #11074   │     8,260.00 │ 2026-11-28 10:42 │ —            │                     │  ↶   │
│ #11080 ░ │     1,240.00 │ 2026-11-28 10:42 │ (Revertida)  │                     │      │
└──────────┴──────────────┴──────────────────┴──────────────┴─────────────────────┴──────┘
```

- **Summary:** amount / applied / credit (FR-004), as `FactStripRow` figures like 059's payment view. Estado is a `StatusChip`.
- **Facts:** `ResponsiveFormGrid` of read-only values.
- **Actions** sit in the body action area, never the app bar (§VI):
  - "Cancelar pago": warning-styled, Delete on 21, not cancelled (FR-014).
  - "Aplicar": Update on 21, credit > 0.01, not cancelled, not legacy (FR-012).
- **Table:** `DataTableView`. Orden is a `PurchaseOrderLink` (spec 080). Reversed rows stay greyed with a chip (US2 #3). "↶" reverses a live row, Delete on 21 (FR-013). This is the row's single direct icon (§VI).
- **No "Aplicó" column** (Open Question 3).

### State: fully applied

No "Aplicar". The credit shows 0.00. "Cancelar pago" and "↶" stay.

### State: cancelled

```text
│  Monto 3,000.00     Aplicado 0.00     Crédito 0.00          (Cancelado)               │
│ ┌──────────────────────────────────────────────────────────────────────────────────┐   │
│ │ ⓘ Pago cancelado. Sus aplicaciones se revirtieron.                               │   │
│ └──────────────────────────────────────────────────────────────────────────────────┘   │
```

- No actions and no "↶". Every application shows as reversed (US4 #2).
- The cancel reason is recorded as an incidence, which this screen doesn't read (Open Question 6).

### State: cash payment

```text
│ Proveedor  Ferretera Norte          Método  Efectivo          Fecha 2026-11-27 13:10   │
│ Sucursal   CEN                      Caja    Sesión 4471 ›                              │
│ ⓘ La caja de este pago ya se cerró; ya no se puede cancelar.                           │
```

- **Caja:** links to the session detail for users who can read sessions (US2 #5).
- **Session closed:** a note replaces "Cancelar pago" (US4 #3). Whether the session is closed comes from a session read (Open Question 4).

### State: legacy payment

```text
┌ ← Pago a proveedor (anterior al sistema) ───────────────────────────┐
│  Monto 1,100.00     Aplicado 0.00     Crédito 0.00                  │
│ ⓘ Pago registrado en el sistema anterior: sin folio y no se aplica  │
│   a órdenes.                                                        │
│ Aplicaciones: ninguna                                               │
```

- The title has no folio. There is no "Aplicar" (FR-005). "Cancelar pago" stays: the server cancels legacy payments too.

### State: read only (Read on 21 only)

The same screen with no action area and no "↶" column. The column is dropped, not left empty.

### State: after a write

The detail reloads in place, and a `SnackBar` shows "Pago aplicado a 2 órdenes", "Aplicación revertida" or "Pago cancelado" (FR-019).

### State: not found / error

The shared detail not-found view with "Volver a pagos", and the error-with-retry view, as on the purchase order detail.

### Compact tier

```text
┌ ← CEN-118 ───────────────────────────┐
│ Crédito 1,240.00          (Vigente)  │
│ Monto 9,500.00 · Aplicado 8,260.00   │
│ [⊕ Aplicar]  [⊘ Cancelar pago]       │
│ …facts, one column…                  │
│ Aplicaciones                         │
│ #11074          8,260.00         ↶   │
│ 2026-11-28 10:42                     │
│ #11080 ░        1,240.00 (Revertida) │
└──────────────────────────────────────┘
```

## Dialog: Aplicar pago (`ResponsiveDialog`)

### State: populated

```text
┌ Aplicar pago CEN-118 ────────────────────────────────────────────┐
│ Crédito disponible: 1,240.00                [Aplicar en orden]   │
├────────┬────────────┬────────────┬────────────┬──────────────────┤
│ Orden  │ Confirmada │      Total │      Saldo │          A pagar │
├────────┼────────────┼────────────┼────────────┼──────────────────┤
│ #11080 │ 2026-11-12 │   6,040.00 │   6,040.00 │ [      1,240.00] │
│ #11087 │ 2026-11-20 │   2,100.00 │   2,100.00 │ [              ] │
├────────┴────────────┴────────────┴────────────┴──────────────────┤
│              Aplicado 1,240.00 · Queda como crédito 0.00         │
│                                         [Cancelar]  [Aplicar]    │
└──────────────────────────────────────────────────────────────────┘
```

- Built from the record form's orders block. There, the credit is the bound instead of the amount (FR-012).
- **Empty, loading and refusal** states match the record form: an empty variant, a spinner, and `FormErrorBanner` with the orders reloaded (US3 #4, FR-018).
- "Aplicar" stays disabled until at least one A pagar is filled.

## Dialog: Revertir aplicación

```text
┌ Revertir aplicación ──────────────────────────────┐
│ 1,240.00 aplicados a la orden #11080.             │
│ Motivo *                                          │
│ [                                               ] │
│                                            0/500  │
│                         [Cancelar] [Revertir̶]     │
└───────────────────────────────────────────────────┘
```

- This reuses 059's `reverse_application_flow` reason dialog, if its text can be parameterised by document kind (Open Question 2).
- Confirm is disabled while the trimmed reason is empty, and over 500 characters is refused (US4 #4).
- Refused because it's already reversed: a banner, and the detail reloads (US4 #5).

## Dialog: Cancelar pago

```text
┌ Cancelar pago CEN-118 ────────────────────────────┐
│ Se revertirán 2 aplicaciones (9,500.00). El pago  │
│ quedará cancelado y no se puede deshacer.         │
│ Motivo *                                          │
│ [                                               ] │
│                                            0/500  │
│                      [Volver] [Cancelar pago̶]     │
└───────────────────────────────────────────────────┘
```

- The count and sum are of the live applications (FR-014). With none, the first line reads "El pago quedará cancelado…".
- The confirm button is warning-styled. The dismiss label is "Volver", so there aren't two "Cancelar" buttons.

## Screen change: Purchase order detail (`/purchases/orders/:id`), Pagos section

### State: confirmed, counts, balance left, user with Create + Update

```text
│ …order facts, totals, receipts (spec 080)…                                             │
├────────────────────────────────────────────────────────────────────────────────────────┤
│ Pagos                                                                                  │
│  Total 6,040.00     Pagado 1,240.00     Saldo 4,800.00                                 │
│                                   [Aplicar saldo a favor]  [＋ Registrar pago]         │
├──────────┬──────────────┬──────────────────┬──────────────┬────────────────────────────┤
│ Pago     │     Aplicado │ Fecha            │ Estado       │                            │
├──────────┼──────────────┼──────────────────┼──────────────┼────────────────────────────┤
│ CEN-118  │     1,240.00 │ 2026-11-28 10:42 │ —            │                            │
└──────────┴──────────────┴──────────────────┴──────────────┴────────────────────────────┘
```

- Placed after the receipts section, shown only for a confirmed order and with Read on 21 (FR-015, US5 #5).
- **Pago:** links to the payment detail.
- **Reversed applications** stay greyed with a chip. Reversing is not offered here; it lives on the payment (Open Question 7).
- **"Registrar pago"** (Create on 21) opens the record dialog with the supplier fixed. Monto and this order's A pagar are prefilled with the balance (FR-016).
- **"Aplicar saldo a favor"** (Update on 21) is shown only when the supplier has a payment with credit (FR-016).

### State: no balance in the system (before the cutoff, or no cutoff)

```text
│ Pagos                                                                                  │
│ ⓘ Esta orden se confirmó antes del inicio de saldos; no lleva saldo en el sistema.     │
```

- The `counts == false` state, with no actions (US5 #2). With no cutoff at all, the text reads "Aún no hay fecha de corte de saldos".

### State: fully paid

The figures read Saldo 0.00, and "Registrar pago" and "Aplicar saldo a favor" are hidden. The table stays.

### Dialog: Aplicar saldo a favor

```text
┌ Aplicar saldo a favor a la orden #11080 ─────────────────┐
│ Saldo de la orden: 4,800.00                              │
├────┬─────────┬────────────┬────────────┬─────────────────┤
│    │ Pago    │ Fecha      │      Monto │         Crédito │
├────┼─────────┼────────────┼────────────┼─────────────────┤
│ ●  │ CEN-101 │ 2026-10-02 │   2,000.00 │          500.00 │
│ ○  │ SUR-040 │ 2026-11-15 │   1,000.00 │        1,000.00 │
├────┴─────────┴────────────┴────────────┴─────────────────┤
│ Monto a aplicar                                          │
│ [                                                500.00] │
│ Máximo 500.00                                            │
│                                   [Cancelar] [Aplicar]   │
└──────────────────────────────────────────────────────────┘
```

- This is 059's apply-dialog shape the other way round: single choice over the supplier's payments with credit, oldest first, from the supplier balance's `payments[]`.
- The amount is prefilled with `min(credit, order balance)`, and that bound is shown as "Máximo" (US5 #4).

### Compact tier

The figures stack, the two buttons wrap under them, and the table falls back to stacked rows, as in the payment detail.

## Screen change: Supplier record (catalog panel), "Ver pagos"

```text
┌ Proveedor: Tornillería del Bajío ──────────────── ✕ ┐
│ …supplier form (view mode)…                         │
│ …addresses, contacts, bank accounts, agreements…    │
│                                                     │
│ [Ver pagos]                    [Eliminar] [Editar]  │
└─────────────────────────────────────────────────────┘
```

- An `OutlinedButton` in `RecordFormActions.leading`, in view mode only, with Read on 21 (FR-005a, Clarification Q2).
- It opens `/purchases/supplier-payments?supplier=<id>`. This is not a row icon on the suppliers list: one shortcut on the record is enough, and the list row has no spare slot to justify it.

## Screen change: Cash session detail, "Pagos a proveedores"

```text
│ Pagos por método                                                    │
│   Efectivo                                              12,400.00   │
│   Tarjeta de débito                                      3,100.00   │
│ Pagos a proveedores                                       −800.00   │   ← FR-017, see OQ 8
│ …                                                                   │
│ Contado                                                 11,600.00   │
│ Efectivo esperado                                       11,600.00   │
```

- Drawn where FR-017 asks for it, but the session's data has no such figure (Open Question 8).

## Open Questions

1. **Amount per row in a table.** No shared component edits an amount inside `DataTableView` cells; 059's apply dialog picks a single order with a radio. Options:
   - (a) a `DataTableView` with a widget cell holding a compact `PaymentAmountField`;
   - (b) a radio list for one order at a time, losing multi-order apply in one step (US1, FR-008);
   - (c) a new shared editable-amount cell in `core/widgets/`.

   Assumed (a). Check that it holds §VI row alignment, with a measuring test.
2. **Reusing 059's reversal dialog.** `reverse_application_flow` is worded for sales orders ("pedido") and wired to the customer-payment editor. Options:
   - (a) parameterise the shared dialog's text and callback;
   - (b) a purchases-owned copy.

   Assumed (a).
3. **Who created or applied.** The server returns `creator` and `applier` as employee ids with no names, and the spec's assumption says not to show bare ids. Options:
   - (a) leave the columns out;
   - (b) resolve names client-side, gated on Read on Employees (6), as 078 did for audit ids;
   - (c) ask mbe-api for `creator_name` / `applier_name`, as #324–#330 did for other lists.

   Assumed (a).
4. **"Session closed" on a cash payment.** The payment carries `cash_session` as an id only. Hiding "Cancelar pago" needs a session read (`GET /cash-sessions/{id}`), which needs Read on cash sessions. Options:
   - (a) read the session when it's allowed, and otherwise show "Cancelar pago" and let the server refuse it with a localized message;
   - (b) always show it and rely on the server.

   Assumed (a).
5. **Facility filter options.** Reading has no facility limit, so the picker lists every facility, for every user with Read on 21. That differs from customer payments, where only Payments Editors see other facilities (spec 054). Assumed every facility, mirroring the server (FR-002).
6. **The cancel or reverse reason.** It is stored as an incidence that no read on the payment returns, so the cancelled state can't show *why*. Assumed it isn't shown. The same limit exists in spec 060.
7. **Reversing from the order's Pagos section.** The spec puts reverse on the payment detail only (US4). The order section could also carry "↶" (it would be the row's single icon). Assumed not: one place to reverse, linked from the order.
8. **The cash cut figure (FR-017) has no data.** `GET /cash-sessions/{id}` returns `payments_by_method` and `expected_cash` only. "Pagos a proveedores" (`supplier_payments_total`) exists only on the server-rendered cut ticket, which already shows it. It's the same for expense vouchers' `expenses_total`, which spec 081 did not show on screen either. Options:
   - (a) drop FR-017's on-screen figure and rely on the cut ticket ("Ver corte"), where it already appears;
   - (b) ask mbe-api to add `supplier_payments_total` (and `expenses_total`) to the session response, and show them when they ship;
   - (c) compute it client-side. This isn't possible: the payments list has no `cash_session` filter.

   Drawn as asked; **needs a decision before planning**. Leaning (a), with (b) filed as an optional follow-up.
