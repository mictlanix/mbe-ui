# Wireframes: Accounts Payable (Cuentas por pagar)

**Spec**: [spec.md](./spec.md) | **Drawn**: 2026-11-29 | **Fidelity**: low

**Drawn after planning, not before.** The plan was already committed (38e6b53d) when this ran. The Open Questions below are checked against the plan's decisions, and anything that changes a decision is marked for feedback into the plan before `/speckit-tasks`.

Layout is indicative, not prescriptive. Every dimension, colour and spacing comes from the design tokens (constitution §V). The screens are the supplier-side twin of [083's wireframes](../083-accounts-receivable/wireframes.md). Where a state is identical apart from wording, this file says so and doesn't redraw it.

**Differences from 083 drawn here:**
- **Facility and people**: no facility, agent or salesperson anywhere, and no scope note.
- **Cutoff band**: a band about the balance cutoff.
- **Due date**: "Sin recepción" when an order has no confirmed receipt.
- **Linked documents**: receipts in place of invoices.
- **Order number**: the purchase order number (no folio).
- **Payments**: always MXN.

**Amounts** come from the server and are shown with the app's money format, never recomputed (FR-018).

## Screen: Cuentas por pagar summary (`/purchases/payables`)

### State: before go-live (cutoff not set)

```text
┌ Compras ▸ Cuentas por pagar ───────────────────────────────────────────────────────────────┐
│                                                                        [⚲ Filtros (0)]     │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ (i) Los saldos con proveedores comienzan con la puesta en marcha. Aún no hay saldos.       │
│                                                                                            │
│                                                                                            │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

- **Filter row**: `CatalogFilterBar` with no search and no create. The drawer still opens. FR-005.
- **Band**: `InfoBanner` (`payables_cutoff`). It replaces the empty-list text, and the totals strip is hidden. FR-007, SC-008.
- This is the state of the test tenant today (probed 2026-11-29).

### State: populated (cutoff set)

```text
┌ Compras ▸ Cuentas por pagar ───────────────────────────────────────────────────────────────┐
│                                                                        [⚲ Filtros (0)]     │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│ (i) Saldos desde el 2027-01-04.                                                            │
│ Adeudo 1,204,880.00 · Vencido 310,450.00 · Al corriente 894,430.00 · 1–30 220,000.00 ·     │
│ 31–60 60,450.00 · 61–90 30,000.00 · +90 0.00                                               │
├────────────────────┬────────────┬───────────┬──────────┬─────────┬────────┬───────┬──────┬────────────┬──────────┤
│ Proveedor          │     Adeudo │   Vencido │ Al corr. │    1–30 │  31–60 │ 61–90 │  +90 │       Neto │      Uso │
├────────────────────┼────────────┼───────────┼──────────┼─────────┼────────┼───────┼──────┼────────────┼──────────┤
│ Aceros del Bajío   │ 640,000.00 │220,000.00 │420,000.00│220,000.0│    0.00│   0.00│  0.00│ 615,000.00 │ ⚠ 128.00 %│
│ Tubos y Conexiones │ 380,430.00 │ 90,450.00 │289,980.00│    0.00 │60,450.0│30,000.│  0.00│ 380,430.00 │   38.04 %│
│ Pinturas Norte     │ 184,450.00 │      0.00 │184,450.00│    0.00 │    0.00│   0.00│  0.00│ 184,450.00 │ Sin límite│
│ …                                                                                                        │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│                                              ‹  1–50 de 64  ›   Filas: [50 ▾]              │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

- **Band**: the `InfoBanner` takes the slot of 083's scope line. FR-004, FR-007.
- **Totals**: `ReceivablesTotalsStrip`, reused. FR-004.
- **Table**: `DataTableView`, with 10 columns: 083's 11 without Agente. Money is right-aligned and never ellipsized. The supplier name may truncate, with a tooltip. Row click opens the account. There is no row icon. FR-004.
- **Uso**: `UtilizationCell`, reused: "Sin límite", or "⚠ 128.00 %" above 100%, with available credit in the tooltip. FR-006.
- **Pagination**: `CatalogPagination`, server paged, 50 per page.

### State: filter drawer open

```text
                                         ┌ Filtros ─────────────────────────────┐
                                         │ Ordenar por                          │
                                         │  (•) Mayor adeudo                    │
                                         │  ( ) Mayor vencido                   │
                                         │  ( ) Orden más antigua               │
                                         │ ──────────────────────────────────── │
                                         │ [ ] Solo vencidos                    │
                                         │ Proveedor   [ Buscar proveedor…  ▾ ] │  ← Suppliers read only
                                         │ ──────────────────────────────────── │
                                         │ [Limpiar]                 [Aplicar]  │
                                         └──────────────────────────────────────┘
```

- `showCatalogFilterSheet`. The supplier facet is a `CatalogEntityPicker<SupplierListItem>`. It has no agent or facility facet. FR-002, FR-005.
- The badge counts a non-default sort, "Solo vencidos" and the supplier. A filter or sort change returns to page 1.

### State: user without Suppliers read, with `?party=` in the URL

```text
│ [Proveedor #318 ✕]                                                     [⚲ Filtros (1)]     │
```

- The facet is absent from the drawer, but the URL's supplier still filters. Its chip reads "Proveedor #id", because the name can't be read. FR-005.

### State: loading / empty / filtered-empty / error / no access

```text
│ (i) Saldos desde el 2027-01-04.                                        [⚲ Filtros (2)]     │
├────────────────────────────────────────────────────────────────────────────────────────────┤
│   loading:        ListStateViews.loading                                                   │
│   empty:          "No hay cuentas por pagar."                                              │
│   filtered-empty: "Ningún proveedor coincide con los filtros."   [Limpiar filtros]         │
│   error:          ListStateViews.error  "No se pudo cargar…"   [Reintentar]                │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

- The totals strip is hidden in the empty states. The cutoff band stays.
- There's no 403 facility state: this side never names a facility.
- **No Read on 19**: the destination is absent, and the route answers as not permitted. FR-001.

### Compact tier

```text
┌ Cuentas por pagar ───────── [⚲ (0)] ┐
│ (i) Saldos desde el 2027-01-04.      │
│ Adeudo 1,204,880.00 · Vencido 310,…  │  ← strip wraps
├──────────────────────────────────────┤
│ Aceros del Bajío           640,000.00│
│ Vencido 220,000.00 · Uso ⚠ 128.00 %  │
├──────────────────────────────────────┤
│ Tubos y Conexiones         380,430.00│
│ Vencido 90,450.00 · Uso 38.04 %      │
├──────────────────────────────────────┤
│        ‹ 1–50 de 64 ›                │
└──────────────────────────────────────┘
```

- Two-line tiles show name, owed, overdue and utilization, as in 083. The buckets and net drop to the account.

## Screen: Supplier account (`/purchases/payables/:supplierId`)

### State: populated, user with SupplierPayment update, PurchasesOrders and SupplierPayment read

```text
┌ ← Cuentas por pagar ▸ Aceros del Bajío ────────────────────────────────────────────────────┐
│ Adeudo 640,000.00 · Vencido 220,000.00 · Saldo a favor 25,000.00 · Neto 615,000.00        │
│ Límite 500,000.00 · 30 días · Uso ⚠ 128.00 % · Disponible 0.00 · Más antiguo 2027-01-10   │
│ Al corriente 420,000.00 · 1–30 220,000.00 · 31–60 0.00 · 61–90 0.00 · +90 0.00            │
│                                      [Estado de cuenta]  [✉ Enviar por correo]            │
├─ Órdenes abiertas ─────────────────────────────────────────────────────────────────────────┤
│ Orden    │ Fecha     │ Vence         │ Días       │ Recepciones   │   Total   │Deduc.│ Aplicado │   Saldo   │   │
├──────────┼───────────┼───────────────┼────────────┼───────────────┼───────────┼──────┼──────────┼───────────┼───┤
│ 412      │ 2027-01-10│ 2027-02-14    │ 12 (1–30)  │ CEN-88        │220,000.00 │ 0.00 │     0.00 │220,000.00 │ ⊕ │
│ 431      │ 2027-01-22│ 2027-03-08    │  0 (Al c.) │ CEN-95, SUR-14│300,000.00 │ 0.00 │80,000.00 │220,000.00 │ ⊕ │
│ 447      │ 2027-02-20│ Sin recepción │  0 (Al c.) │ —             │200,000.00 │ 0.00 │     0.00 │200,000.00 │ ⊕ │
├─ Pagos con saldo a favor ──────────────────────────────────────────────────────────────────┤
│ Pago   │ Fecha      │ Método        │ Moneda │      Importe │  Por aplicar │               │
├────────┼────────────┼───────────────┼────────┼──────────────┼──────────────┤               │
│ #212   │ 2027-02-01 │ Transferencia │ MXN    │    25,000.00 │    25,000.00 │               │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

- **Header**: `ReceivableAccountHeader(showScopeNote: false)`, three `FactStripRow` strips. The statement actions sit in its trailing slot. FR-008, FR-015, FR-016.
- **Open orders**: the new `PayableOrdersTable` (`DataTableView`), oldest due first, not paginated. FR-008.
  - **Orden**: `RecordIdText` of the PO id. The number is a link to `/purchases/orders/:id` with Read on 20, as 083's folio is; the row has no tap. FR-011.
  - **Vence**: "Sin recepción" when there's no confirmed receipt. That row is 0 days, "Al corriente". FR-009.
  - **Recepciones**: receipt labels as text, truncating to "CEN-95,+1" with a tooltip when narrow. FR-011.
  - **Deduc.**: always 0.00 (returns aren't modelled), but kept for parity with the statement.
  - **⊕ "Aplicar pago"**: per data-model availability. FR-003, FR-012.
- **Payments**: the new `PayablePaymentsTable`. A row click opens `/purchases/supplier-payments/:id` with Read on 21. FR-010.
- **Moneda**: the column stays, though it's always MXN (research R8).

### State: rights-limited (`qa084payables`: Read 19 only)

```text
├─ Órdenes abiertas ─────────────────────────────────────────────────────────────────────────┤
│ 412      │ 2027-01-10│ 2027-02-14    │ 12 (1–30)  │ CEN-88        │220,000.00 │ 0.00 │     0.00 │220,000.00 │   │
├─ Pagos con saldo a favor ──────────────────────────────────────────────────────────────────┤
│ #212   │ 2027-02-01 │ Transferencia │ MXN    │    25,000.00 │    25,000.00 │               │
```

- The numbers and payments aren't links, and there's no ⊕. The statement actions stay, because they only need Read 19. SC-007.

### State: nothing open (deep link before go-live, or the last order just paid off)

```text
│ Adeudo 0.00 · Vencido 0.00 · Saldo a favor 25,000.00 · Neto -25,000.00                     │
│                                      [Estado de cuenta]  [✉ Enviar por correo]            │
├─ Órdenes abiertas ─────────────────────────────────────────────────────────────────────────┤
│   "Este proveedor no tiene órdenes abiertas."                                              │
├─ Pagos con saldo a favor ──────────────────────────────────────────────────────────────────┤
│ #212   │ 2027-02-01 │ Transferencia │ MXN    │    25,000.00 │    25,000.00 │               │
```

- Before go-live every payment is credit, so this is the common deep-link state today. A negative net shows as negative. US2 #6, Edge Cases.

### State: no payment can be applied / after an apply

- These are the same as 083. With no payments, the section reads "Sin pagos con saldo a favor". After an apply, the account, the summary, the payment and the PO's Pagos section refresh, and an order at 0.01 or less drops off. FR-014.

### State: loading / not found / error

```text
│   loading:   ListStateViews.loading under the header placeholder                           │
│   404:       "No se encontró el proveedor."               [Volver a Cuentas por pagar]     │
│   error:     ErrorBanner "No se pudo cargar…"              [Reintentar]                    │
```

### Compact tier

```text
┌ ← Aceros del Bajío ──────────────────┐
│ Adeudo 640,000.00 · Vencido 220,0…   │
│ Neto 615,000.00 · Uso ⚠ 128.00 %     │
│ [Más detalles ▾]                     │
│ [Estado de cuenta] [✉ Enviar]        │
├─ Órdenes abiertas ───────────────────┤
│ 412 · vence 2027-02-14      220,000.00│
│ 12 días (1–30)                 [⊕]   │
├──────────────────────────────────────┤
│ 447 · Sin recepción         200,000.00│
│ 0 días (Al corriente)          [⊕]   │
├─ Pagos con saldo a favor ────────────┤
│ #212 · 2027-02-01            25,000.00│
└──────────────────────────────────────┘
```

- The header folds as in 083. Order tiles keep the PO number, due date (or "Sin recepción"), days and bucket, and balance. Fecha, Recepciones, Total, Deducciones and Aplicado drop to the PO's own detail.

## Dialog: Aplicar pago (083's `showApplyPaymentToOrderDialog`, `side: supplier`)

```text
┌ Aplicar pago a 412 ─────────────────────────────────────────────┐
│ Saldo de la orden 220,000.00 MXN                                │
│                                                                 │
│ Pago                                                            │
│ (•) #212 · 2027-02-01 · Transferencia · por aplicar 25,000.00   │
│                                                                 │
│ Monto    [ 25,000.00       ]   máx. 25,000.00                   │
│                                                                 │
│                                  [Cancelar]  [Aplicar]          │
└─────────────────────────────────────────────────────────────────┘
```

- The title uses `orderLabel`, the PO number. The balance line and the over-balance error use the `payableApply*` twins. FR-012, FR-013.
- Validation and refusal states are 083's. Refusals render through `localizeSupplierPaymentProblem`. For example, `supplier_payment.order_before_cutoff` gives its 082 text. FR-017.

## Dialog: Estado de cuenta (`DocumentPreviewDialog`)

```text
┌ Estado de cuenta · Aceros del Bajío ─────────────── [⎙] [⤓] [✕] ┐
│ ┌───────────────────────────────────────────────────────────────┐ │
│ │      server-rendered PDF ("Proveedor", "Recepciones")         │ │
│ └───────────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────────┘
```

- `DocumentKind.supplierStatement`. It has no scope note. FR-015.

## Dialog: Enviar estado de cuenta (core `showEmailRecipientsDialog`)

### State: with Suppliers read

```text
┌ Enviar estado de cuenta ────────────────────────────────────────┐
│ Contactos                                                       │
│ [ ] Ventas · ventas@acerosbajio.mx                              │
│ [ ] Cobranza · cobranza@acerosbajio.mx                          │
│                                                                 │
│ Otros destinatarios                                             │
│ [ escribe un correo…                                       ]    │
│                                                                 │
│ 0 destinatarios (máx. 10)                                       │
│                                  [Cancelar]  [Enviar]           │
└─────────────────────────────────────────────────────────────────┘
```

### State: without Suppliers read

```text
│ Contactos                                                       │
│   "Los contactos del proveedor no están disponibles.            │
│    Escribe una dirección."                                      │
│ Otros destinatarios                                             │
│ [ escribe un correo…                                       ]    │
```

- The validation, sending, error and success states are 083's (core dialog). FR-016, FR-017.

## Open Questions

1. **The contacts section heading says "cliente".** The core dialog's section label may be hard-coded as "Contactos del cliente" in 083. The options are a `contactsLabel` parameter on the core dialog, or a neutral "Contactos". The wireframe assumed "Contactos del proveedor", which the plan's string list doesn't include. **→ Feed back into the plan**: check `email_recipients_dialog.dart`, and add a parameter plus a `payableStatementEmailContactsLabel` string if needed.
   **Resolved** (checked 2026-11-29): the core dialog's heading is the neutral `emailRecipientsContacts` ("Contactos"). No parameter or string is needed, and the wireframe now reads "Contactos".
2. **Is the whole order row the link, or only the number?** 083 makes the row clickable when the target allows it. The plan's R9 speaks of the folio link. The wireframe assumed a row click, for parity with 083. **→ The plan's wording should say row.**
   **Resolved** (corrected during implementation): the number is the link, not the row. 083's `OpenOrdersTable` makes the folio a `TextButton` and gives the row no tap, so the payables table does the same. research R9 and the UI contract say so.
3. **Utilization against placeholder limits.** Production data has one supplier limit of $10.0B (mbe-api spec 033 research), so its utilization reads ~0 %, which is true but meaningless. The options are to show it as is, or hide utilization on this side. The wireframe assumed showing it as is, because the spec says the same views and cleaning up data is not the UI's job.
   **Resolved**: recorded in the spec's Assumptions ("Placeholder credit limits").
4. **A cutoff band with filters, when narrowed to nothing.** The wireframe keeps the band above the filtered-empty text. Assumed. It matches 083 keeping its scope line.
   **Resolved**: recorded in the spec's Assumptions ("Cutoff band when filtered").
5. **Cutoff on the account screen.** The detail route doesn't send it, so the account can't say "balances start at go-live". The options are to accept that, read the summary's cutoff from cache when it's there, or ask mbe-api to add `cutoff` to the detail. The wireframe assumed accepting it, as the plan's R7 does. The "nothing open" text is true either way.
   **Resolved**: recorded in the spec's Assumptions ("Cutoff on the account").
6. **PO number format.** The wireframe drew `RecordIdText` as a zero-padded number, assuming the PO list pads it. The plan's R9 says it renders like the Órdenes de compra list. Implementation should confirm `RecordIdText`'s actual format there.
   **Resolved** (checked 2026-11-29): the Órdenes de compra list renders `RecordIdText('${o.id}')`, the bare id with no padding. The wireframe now draws `412`. The apply dialog's `orderLabel` is the bare id.
