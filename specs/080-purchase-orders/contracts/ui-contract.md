# Contract: UI (routes, navigation, screens, dialogs)

Layouts are in [wireframes.md](../wireframes.md); this lists what each surface must expose. Decisions cited as R# are in [research.md](../research.md).

## Routes and navigation

| Route | Where | Gate | Screen |
|---|---|---|---|
| `/purchases/to-purchase` | shell branch 40 | read 20 | `ToPurchaseScreen(query: ListQuery.fromUri)` |
| `/purchases/orders` | shell branch 41 | read 20 | `PurchaseOrdersListScreen(query: ListQuery.fromUri)` |
| `/purchases/orders/:orderId` | top-level `GoRoute` | read 20 (prefix) | `PurchaseOrderDetailScreen(orderId)` |

Compras group order: Solicitudes de compra (38), Aprobación de solicitudes (39), Por comprar (40), Órdenes de compra (41). Labels "Por comprar", "Órdenes de compra".

## Órdenes de compra list

- Filter row: number search, filters button (badged), "Nueva orden" (create 20 + read suppliers).
- Drawer: Mostrar, Estado, Proveedor, Creó, Fecha (R15).
- Table columns: Número, Proveedor, Estado, Entrega, Creó, Fecha, Partidas, Total. No row icons. Row tap → detail.
- States: loading, empty (text per scope), filtered-empty with "Limpiar filtros", error with retry.
- Pagination: 20 per page.

## Por comprar

- Filter row: product search (code or name); filters button with Sucursal (only with read on facilities) and Proveedor ("Sin proveedor" chip; supplier picker with read on suppliers); "Actualizar"; filled "Crear orden" (create 20), disabled until a group is selected.
- One card per group: a radio (supplier groups only), supplier name or "Sin proveedor", facility, "{n} partidas", "est. {total}". "Sin proveedor" groups show "Agrégalas a mano en una orden." and can't be selected.
- Expanded body: Solicitud, Código, Producto, Cantidad, Almacén, Costo ("sin costo" at 0).
- Pagination: 20 groups per page, on the server (mbe-api#354).
- States: loading, empty "No hay partidas pendientes de comprar.", filtered-empty with "Limpiar filtros", error with retry.
- Crear orden → creates the selected group's order, pushes it, SnackBar with the created count and the skipped lines by reason (R5).

## Orden de compra detail

- Title: "Orden de compra {id}". AppBar: back only.
- Header facts: Estado chip, Proveedor, Entrega, Notas, Creó + date; Subtotal / IVA / Total band in every state.
- Draft: warning band for price-0 lines (R10); lines table Código, Producto (+ "Sol. {serial}"), Almacén, Cantidad, Precio, IVA, Importe, ✎ 🗑; action area: Cancelar orden, Editar encabezado, Agregar solicitud, Agregar producto, Enviar cotización (update 20), Imprimir cotización (read 20), Confirmar (filled); Confirmar and both quotation actions disabled with a tooltip when no lines (FR-032).
- Confirmed: "Entradas" section with every receipt of the order (R11, mbe-api#355), each with number, state chip, warehouse, facility, line count, "Abrir" (read 15); lines table Código, Producto, Almacén, Cantidad, Recibido, Pendiente, Importe; action area: Enviar por correo (update 20), Imprimir (read 20).
- Cancelled: draft columns, read-only, no actions.
- Every action absent without its right (data-model action table). Refusals in `ErrorBanner` above the action area; stale codes re-fetch.

## Dialogs (`ResponsiveDialog`, refusals in `ErrorBanner`, as spec 079's dialogs, both buttons disabled while submitting)

| Dialog | Fields | Submit |
|---|---|---|
| Nueva orden de compra | Proveedor*, Entrega (≥ today), Notas (≤ 500) | Crear → push detail |
| Editar encabezado | same, prefilled; clearing Notas or Entrega clears them | Guardar |
| Agregar producto | Producto* (purchasable), Cantidad* (> 0, ≤ 4 dec., default 1) | Agregar |
| Editar partida | Almacén*, Cantidad*, Precio* (≥ 0, ≤ 7 dec., "antes de IVA"), IVA* (R8 options) | Guardar |
| Quitar partida | prompt naming the product | Quitar |
| Agregar partidas de una solicitud | Solicitud* (approved, "{serial} · {facility} · {warehouse}") | Agregar → SnackBar counts |
| ¿Confirmar orden {id}? | summary, warehouses, price-0 lines | Confirmar → SnackBar receipts count |
| Cancelar orden {id} | explanation | Cancelar orden |
| Enviar orden {id} por correo | Para* (1–10 chips, supplier contact suggestions), Mensaje (≤ 1000) | Enviar → SnackBar |

## Changes to existing screens (FR-030)

- `purchase_request_detail_screen.dart`: the order column renders `PurchaseOrderLink(orderId)` + the existing chip.
- `inventory_receipt_detail_screen.dart`: the "Orden de compra" fact renders `PurchaseOrderLink(orderId)`.
- `PurchaseOrderLink`: a link (push the order detail) with read 20, plain text otherwise.

## Printing

- `DocumentKind.purchaseOrder` (gate 20), previewed through `documentActionsProvider.preview` (R13).
