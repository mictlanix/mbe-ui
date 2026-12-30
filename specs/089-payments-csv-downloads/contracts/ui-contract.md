# Contract: screens (spec 089)

Labels are Spanish (es); English keys mirror them.

## Pagos (`/sales/payments`, existing gate), extended

**Filter row:** the search box and Registrar pago (unchanged), then **Exportar…** when: a period is set, the user has the payments family and CustomerPayments read, and `unapplied` is empty. It opens 085's export dialog with the payments `DetailExportSource` (title "Pagos").

**Filter panel:** gains **Resumen por** (Forma de pago | Sucursal), only for users who see the summary and only when the summary can span branches. Chip text "Resumen: Sucursal" when not the default.

**Summary** (payments family only), between the filter bar and the table:
- **No period:** a one-line message "Elige un periodo para ver el resumen" (`ListMessageView` compact style), no request.
- **Loading:** `KpiTileRow` skeleton.
- **Error:** the localized message for the code, with Reintentar, in place of the row; the list still shows.
- **Data:** `KpiTileRow` with tiles:
  - Pagos (`payments`), tap → collected detail;
  - Cobrado (`collected`), tap → collected detail;
  - Reembolsos pagados (`refunds_paid_out`), tap → paid_out detail;
  - and an untitled `KpiTileGroup` (it has no title slot; the tile labels name the method or branch): one tile per row (figure: collected; label: method or branch; tooltip: "N pagos"), tap → collected detail of that row; `others` last as "Otros".
- Taps exist only with CustomerPayments read and a non-zero figure.
- **Caption** under the row (one line, wraps): "Cuenta el dinero recibido, como el corte de caja." plus, when they apply, "No aplica: Verificación, búsqueda." and "Solo tu sucursal."

**Compact tier:** one `CustomScrollView`: filter bar, summary, then the table shrink-wrapped (087/088 pattern).

## Drill-down: kind `payments`

Columns: Folio (mono, linking to the payment through the existing `payment_link_providers` route, `/sales/payments/:paymentId`), Fecha (mono), Cliente, Forma de pago (`paymentMethodLabel`), Sucursal, Importe (right, sum in the footer from `sums.amount`). Title from the flag: "Pagos cobrados" | "Reembolsos pagados" | "Saldo a favor emitido".

## Explorar

Cells of `collected`, `payments`, `refunds_paid_out`, `store_credit_issued` open the payments detail with the cell's keys, when `canOpenDetail(payments)`.

## Descargas CSV (`/analytics/downloads`, gate 113), new

Análisis menu entry "Descargas CSV" (icon `download`), after Explorar.

**Header:** title; subtitle "Datos completos para contabilidad o BI."

**Range bar:** Desde, Hasta (085's date range field; default last complete month), Sucursal (picker "Todas" + branches for admin or 101; read-only own branch otherwise). In the URL as `desde`, `hasta`, `sucursal`.

**Cards** (`Card`, wrap at regular width, column at compact), each shown with its rights:
- **Ventas:** "Partidas de venta: pedido, fecha, cliente, vendedor, producto, cantidad e importe."
- **Pagos:** "Pagos de clientes: folio, fecha, cliente, vendedor, forma de pago e importe."
- **Compras:** "Partidas de órdenes de compra: proveedor, producto, cantidad pedida y recibida, precio."

Button "Descargar CSV": busy while starting; ready → saved at once with a SnackBar "Descargado"; pending → SnackBar "Se está preparando; aparecerá en Exportaciones recientes."

**Note:** "Hasta 10,000 filas se descarga al instante. Más grande: se prepara en segundo plano (24 horas, solo para ti)."

**Exportaciones recientes** (`DataTableView`): Archivo, Filas (right), Estado (`StatusChip`), Disponible hasta (mono), action (Descargar | Repetir). Caption "Se muestran las de esta sesión." Empty: "Aún no hay exportaciones en esta sesión." Compact: rows as facts.

**No cards:** if the user has 113 but none of the cards' rights, the message "No tienes acceso a ningún archivo." replaces the cards.

## Reportes

- **Pagos recibidos:** "Pagos recibidos" (subtitle "Pagos"), "Resumen por forma de pago y sucursal" (opens Explorar, #621).
- **Descargas:** "Ventas, pagos y compras en CSV" (subtitle "Descargas CSV").

Each absent without its needs; empty groups absent.
