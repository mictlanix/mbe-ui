# Contract: UI

The layouts are in [wireframes.md](../wireframes.md). This file states routes, gates, keys and behaviour. It overrides the wireframes in two places:
- the identifier is the payment id, and the serial is a secondary fact (research R2);
- there's no figure on the cash session screen (research R15).

## Routes and navigation

| Route | Kind | Gate | Screen |
|---|---|---|---|
| `/purchases/supplier-payments` | shell branch `NavBranch.supplierPayments = 43` | Read 21 (`_routeGate` + `PrivilegeGate`) | `SupplierPaymentsListScreen` |
| `/purchases/supplier-payments/:paymentId` | top-level `GoRoute` | Read 21 | `SupplierPaymentDetailScreen` |

- **Nav entry:** in the Compras group, after Órdenes de compra. The label is "Pagos a proveedores", with `Icons.payments_outlined` / `Icons.payments`.
- **Path constants:** `supplierPaymentsPath = '/purchases/supplier-payments'` and `supplierPaymentPath(int id)`.
- **Query keys** on the list: `supplier`, `facility`, `method`, `status`, `from`, `to` and `page` (data-model).

## List: `SupplierPaymentsListScreen`

- **Filter row:** `CatalogFilterBar`, no search. Its actions are the filters button (`Key('supplier_payments_filters')`) and "Registrar pago" (`Key('supplier_payments_new')`, Create 21; short label "Pago" at the Compact tier).
- **Table:** `DataTableView<SupplierPaymentSummary>` with Pago, Fecha, Proveedor, Método, Ref., Monto, Crédito and Estado. Tapping a row pushes the detail, and rows have no icons.
- **Pagination:** `CatalogPagination`.
- **States:** `CatalogListStateView` (loading, empty, filtered-empty with "Limpiar filtros", error with retry).

## Dialog: `RecordSupplierPaymentDialog`

- **Opened by:**
  - `showRecordSupplierPaymentDialog(context, {int? fixedSupplierId, int? prefillOrderId, Decimal? prefillAmount})`, which returns the new payment, or `null`.
  - From the list, it pushes the detail on success.
  - From the order section, it stays on the order, with a SnackBar "Pago registrado." (FR-016).
- **Keys:**
  - `sp_record_supplier`, `sp_record_method`, `sp_record_amount`, `sp_record_date`, `sp_record_reference`, `sp_record_notes`, `sp_record_facility`;
  - `sp_orders_fill` (Aplicar en orden), `sp_order_amount_<orderId>`, `sp_orders_footer`;
  - `sp_record_submit`.
- **Behaviour:** as in research R6–R8.
  - Registrar is always enabled, and validation runs on press, except for a cash method with no valid session, which disables it.
  - While saving, the dialog can't be dismissed.

## Screen: `SupplierPaymentDetailScreen`

- **Title:** "Pago a proveedor {id}".
- **Summary:** a `FactStripRow` with Monto / Aplicado / Crédito and the Estado chip.
- **Facts:** a `ResponsiveFormGrid` with Proveedor, Método, Fecha, Sucursal (`InventoryFacilityName`), Folio (serial or "—"), Ref., Notas, and Caja ("Sesión {id}", a link with Read POS).
- **Banners:** legacy, cancelled, and cash session closed (error-messages).
- **Action area:** "Cancelar pago" (`Key('sp_cancel')`, warning-styled), then "Aplicar" (`Key('sp_apply')`). Each needs its availability (data-model), and the AppBar has no actions.
- **Applications table:** `DataTableView<SupplierPaymentApplication>` with Orden (`PurchaseOrderLink`), Aplicado, Fecha and Estado (`PaymentReversedChip` or "—").
  - The row action is "↶" (`Key('sp_reverse_<applicationId>')`), with Delete 21 on a live row. Without the right, the action column is dropped.
- **Not found:** "No encontramos el pago." with "Volver a pagos". There's also the error-with-retry view.

## Dialogs on the detail

- **`ApplySupplierPaymentDialog(payment)`:** the orders block bounded by credit. Its keys are as in the record form, with an `sp_apply_` prefix. It's submitted with `sp_apply_submit`.
- **Reverse:** `showReversalReasonDialog(context, amount:, orderId:, targetLabel:, submit:)`. The new optional `targetLabel` is the only change to the shared sales dialog. Without it, every existing call site keeps its text.
- **`CancelSupplierPaymentDialog(payment)`:**
  - shows the count and sum of the live applications;
  - takes a reason (`Key('sp_cancel_reason')`, 500 max);
  - has the buttons "Volver" and "Cancelar pago" (`Key('sp_cancel_confirm')`).

## Changed: purchase order detail

- **Section:** `OrderPaymentsSection(order)` after `OrderReceiptsSection`, for a `completed` order with Read 21 (`Key('po_payments_section')`).
- **States:**
  - counts: figures, actions, applications table (Pago link `Key('sp_link_<paymentId>')`);
  - not counts: banner;
  - error: inline `ErrorBanner` with retry;
  - loading: a small progress indicator in the section, while the rest of the order renders.
- **Actions:** "Registrar pago" (`Key('po_payments_record')`), and "Aplicar saldo a favor" (`Key('po_payments_apply_credit')`), which opens `ApplyCreditToOrderDialog`.

## Changed: supplier record

- **"Ver pagos":** `supplier_form.dart`'s `RecordFormActions.leading` gets "Ver pagos" (`Key('supplier_view_payments')`), in view mode, for an existing supplier, with Read 21. It pushes `'$supplierPaymentsPath?supplier=<id>'`.

## Changed: shared sales dialogs

- **`showReversalReasonDialog`:** the optional `targetLabel` (above).
- **`VoucherSessionBanner`:** gains a `purpose` parameter (`expenseVoucher` default, `supplierPayment`), which switches its texts only.

## Not changed

- **Cash session detail and close form:** no new figure (research R15).
- **Shared widgets in `core/widgets/`:** none.
