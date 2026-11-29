# Research: Supplier Payments (082)

**Sources:**
- mbe-api `docs/specs/05-purchases.md` §6, `specs/032-expense-supplier-payments/contracts/payments.md`, `app/api/v1/endpoints/supplier_payments.py`, `app/services/supplier_payment_service.py`, `app/schemas/supplier_payments.py`, `app/services/cash_session_service.py`.
- The generated `SupplierPaymentsApi` and `PurchaseOrdersApi.getPurchaseOrderPayments…`.
- mbe-ui precedents:
  - customer payments, specs 054, 055, 059 (`lib/features/sales/presentation/payments/`, `…/payment/reversal_reason_dialog.dart`, `customer_payment_repository_impl.dart`);
  - expense vouchers, spec 081 (session availability, `VoucherSessionBanner`, the `Amount1` setter);
  - purchase orders, spec 080 (`lib/features/purchases/`, `PurchaseOrderLink`, the detail screen's sections).

## R1. Placement, routes and navigation

- **Decision:** `lib/features/purchases/`, in a new `presentation/supplier_payments/` folder, with the domain and data next to the order's.
  - **Routes:** `/purchases/supplier-payments` (list, a shell branch) and `/purchases/supplier-payments/:paymentId` (detail, a top-level `GoRoute` outside the shell, like the order detail).
  - **Nav:** `NavBranch.supplierPayments = 43`, appended after 42 (`expenseVouchers`). It shows in the Compras group after Órdenes de compra, with `Icons.payments_outlined` / `Icons.payments`, gated by `PrivilegeGate(SystemObject.supplierPayment, AccessRight.read)`.
  - **Route gate:** `_routeGate` gets one clause for `/purchases/supplier-payments`, which is not a prefix of any other purchases route.
- **Why:** The spec puts the screen in Compras. Branch indexes are positional, so the new branch goes last.

## R2. Record surface and identifier

- **Surface:** a full detail screen. It owns the applications and needs a URL, because the order's Pagos section links to it (§VI).
  - The list row opens it. Rows have no Edit icon and no View toggle: a payment is never edited, and the document reading of 056–080 applies.
  - The AppBar has no actions. The screen's own actions sit in the body action area.
- **Identifier:** the payment id (`supplier_payment_id`), shown as `RecordIdText`. The title reads "Pago a proveedor {id}".
  - This matches customer payments, where the id is the folio (054), and every purchases document.
  - The facility's serial shows as a secondary fact on the detail ("Folio": `serial`, with `InventoryFacilityName`).
  - This replaces the wireframe's `<code>-<serial>` folio. Facilities have no code lookup today: `facilityDisplayNameProvider` returns the name. Legacy payments (no facility or serial) show "—".
- **Alternatives considered:** a `code-serial` folio in the list. Rejected: it needs a facility read for every row, for a label that no other screen uses for payments.

## R3. Names for ids

- **Supplier:** comes as `supplier_name` on payment rows and on the supplier balance, so it needs no lookup.
- **Facility:** `InventoryFacilityName`, the same import from `inventory/presentation/shared/` that 079 and 080 already use.
- **Orders:** `PurchaseOrderLink(orderId)`, which falls back to plain text without Read on 20.
- **Payments**, in the order's Pagos section: a local `SupplierPaymentLink` with the same shape, plain text without Read on 21.
- **Creator and applier** (wireframe Open Question 3): not shown. The server sends employee ids only. The spec says bare ids are not shown as names, and nothing in this feature needs them.
  - Precedent: 081 left `creator` off rows until a name is available.
  - A later `creator_name` / `applier_name` from mbe-api (the #324–#330 pattern) would add the columns. It isn't filed: there's no user ask yet.

## R4. Status

- **Wire:** `PaymentStatus` (`completed` / `cancelled`), mapped to a domain `SupplierPaymentStatus { active, cancelled }`.
- **Chip:** a `StatusChip` with Vigente / Cancelado, using the same tones as the customer payment chips. There is no draft state.
- **Applications:** `cancelled` maps to `reversed`, shown with 059's public `PaymentReversedChip` ("Revertida") from `sales/presentation/payments/payment_widgets.dart`. It's imported, not copied, and recorded with the other sales imports in Complexity Tracking.
- **Legacy:** `facility == null && serial == null` gives `isLegacy`. The server's own test is `legacy`, which it computes from the same nulls (migration 029).

## R5. List and filters (FR-003)

- **Filter row:** `CatalogFilterBar` with no search slot. `GET /supplier-payments` has no free-text parameter, and §VI says to omit the control. The `actions` slot holds the badged filters button and "Registrar pago" (`FilledButton.icon`, Create on 21).
- **Drawer facets**, with every value in the URL (`ListQuery`):
  - `supplier`: `CatalogEntityPicker` over suppliers, shown with Read on Suppliers;
  - `from`/`to`: `DateRangeFilterChip`, with no default range, as on Pagos;
  - `method`: a dropdown of `PaymentMethod.values`, labelled by `paymentMethodLabel`;
  - `status`: Todos / Vigente / Cancelado, defaulting to Todos;
  - `facility`: a facility picker, shown with Read on Facilities.
- **Facility facet** (wireframe Open Question 5): every facility, for every reader. The server has no facility limit on reading, and §IV mirrors the server. This differs from customer payments, where the server does limit facility.
- **Columns:** Pago (id), Fecha, Proveedor (truncates), Método, Ref. (truncates), Monto, Crédito, Estado. The money and Estado columns never truncate.
- **Compact tier:** stacked rows, dropping Ref., with Crédito shown only when it's above 0.
- **Pagination:** `CatalogPagination`, 20 per page, newest first (the server's order).

## R6. Recording (FR-006–FR-011, Clarifications Q1, Q3)

- **Surface:** a large `ResponsiveDialog`, full screen at the Compact tier, launched from three places:
  - the list's "Registrar pago";
  - the order's Pagos section, with the supplier fixed and the order prefilled (FR-016);
  - nowhere else.

  On success it closes and pushes the new payment's detail, except from the order section, where it stays on the order and refreshes the section.
- **Fields:** `ResponsiveFormGrid` with two columns.
  - Proveedor: `CatalogEntityPicker<SupplierListItem>`, shown as `'{code} — {name}'`, as in 080's new-order dialog. It's fixed and read-only when launched from an order.
  - Método: a dropdown of `PaymentMethod.values` minus `na(0)` and `toBeDefined(99)`. Neither is a way money left the company, and the server accepts any enum member.
  - Monto: `PaymentAmountField` with no currency label (MXN only).
  - Fecha: a date-time picker, `lastDate` now. It's hidden for cash.
  - Referencia: 50 characters max. Notas: 500 characters max.
  - Sucursal: only for an administrator with no facility (`auth.user.settings?.facilityId == null`), required, and only for a non-cash method (FR-010, the server's `facility_not_nameable` rule).
- **Supplier balance block:** loads `supplierBalanceProvider(supplierId)` once a supplier is chosen. It shows owed / credit / net as a `FactStripRow`, then the orders block.
- **Orders block:** a bounded-height `DataTableView<SupplierBalanceOrder>` (Orden, Confirmada, Total, Aplicado, Saldo, A pagar).
  - A pagar is a widget cell with a compact amount `TextField` (R7).
  - Above the table: "Aplicar en orden" (`OutlinedButton`). Below it: the running footer.
  - The block shows to every user with Create on 21 (Q1).
- **Cutoff:** `balance.cutoff == null` replaces the orders block with an `InfoBanner` (FR-011).
  - The supplier balance's `orders[]` already holds only counting orders with more than 0.01 left, oldest first, so the client doesn't filter them.
- **Cash method** (FR-009, Q3): watches `currentSessionControllerProvider`. Showing the cash state:
  - **Valid session:** the date row is removed, and an `InfoBanner` names the session and carries the ticket-de-gasto hint.
  - **No session:** `VoucherSessionBanner`'s no-session wording, adapted (R11), and Registrar is disabled.
  - **Stale session:** the stale wording, with a link to that session, and Registrar is disabled.
- **Submit:** `create(...)` with the non-blank applications, in the order shown.
  - **On a refusal:** `FormErrorBanner`, the supplier balance is invalidated and reloaded, the typed amounts are kept, and rows whose order is no longer offered are dropped.
  - **On a network or timeout failure:** the "unknown result" wording from 059.
- **Changing the supplier** clears every A pagar (edge case).

## R7. Amount per row (wireframe Open Question 1)

- **Decision:** a widget cell in `DataTableView`, holding a dense `TextField` (`isDense`, right-aligned, numeric keyboard, `inputFormatters` for 2 decimals). It's a purchases-local `ApplicationAmountCell`.
  - `DataTableView` already supports widget cells (080 used them for line actions), so no shared component changes.
  - One measuring widget test asserts the row's symmetric padding and the cell's baseline against the Saldo text (§VI's measured-band rule).
- **Alternatives considered:**
  - A radio list (059's single-order shape). It loses applying to several orders in one step (FR-008, US1 #3).
  - A new shared editable cell. It's premature with only one screen using it.

## R8. Validation and the fill (FR-008)

- **Pure functions** in `lib/features/purchases/domain/supplier_payment_rules.dart`:
  - `spreadOldestFirst(Decimal amount, List<SupplierBalanceOrder> orders) → Map<int, Decimal>` fills each order up to its balance, in the order given, until the amount runs out.
  - `validateApplications(...)` returns per-row errors (above balance, not positive, more than 2 decimals) and footer errors (total above the bound, more than 50 rows).
  - `parseAmount(String) → Decimal?` accepts at most 2 decimals and a value above 0.
- **The bound** is the payment amount when recording, and the payment's `credit` when applying.
- **Comparison:** at 2 decimals with `Decimal`, never `double`.

## R9. Apply later (FR-012, US3)

- **Dialog:** `ApplySupplierPaymentDialog`, the record dialog's orders block on its own, bounded by `payment.credit`. It needs Update on 21, the payment `active`, not legacy, and `credit > 0.01`.
- **Request:** `POST /{id}/applications` with 1–50 items. On success, the detail takes the response, and the affected order sections and the supplier balance are invalidated.

## R10. Apply credit from the order (FR-016, US5 #4)

- **Dialog:** `ApplyCreditToOrderDialog`. It's a single choice (`RadioListTile`) over `supplierBalance.payments[]` (oldest first, `credit > 0`), with an amount prefilled `min(credit, order balance)`, as in 059's apply dialog.
- **Request:** `POST /supplier-payments/{chosen}/applications` with one item `{purchase_order, amount}`.
- **"Aplicar saldo a favor"** shows only with Update on 21, a counting order with `balance > 0.01`, and `supplierBalance.payments` not empty. That needs a supplier balance read when the section loads, which is cheap: one GET per order view.

## R11. Cash session for cancel (FR-014, US4 #3, wireframe Open Question 4)

- **Read:** a cash payment's `cash_session` is read with the sales `cashSessionRepository.get(id)` only when the user has Read on POS (44), the right `GET /cash-sessions/{id}` needs.
  - `end != null` means closed. Then "Cancelar pago" is replaced by the closed note.
  - Without Read on POS, or if the read fails, "Cancelar pago" shows. The server refuses with `cash_session.closed`, which is already localized.
  - The session fact links to `/sales/cash-sessions/{id}` only with Read on POS (US2 #5).
- **Banner:** the record dialog's no-session / stale banner reuses `VoucherSessionBanner`'s layout with new texts. It gains a `purpose` parameter (voucher, or supplier payment), so 081's texts stay as they are.
- **Coupling:** purchases imports `sales/presentation/current_session_controller.dart`, the sales cash-session repository provider, and the banner. Recorded in plan Complexity Tracking.

## R12. Reverse and cancel (FR-013, FR-014)

- **Reverse:** reuses `showReversalReasonDialog`. It gains an optional `targetLabel` String. When given, it replaces the order line's wording: "1,240.00 aplicados a la orden de compra #11080." With `orderHasRefunds` false, the refunds warning never shows.
  - `submit` calls the purchases actions provider, so the dialog stays open on a refusal and shows the localized banner (wireframe Open Question 2: parameterise).
- **Cancel:** a purchases-local `CancelSupplierPaymentDialog`.
  - It shows the live applications' count and sum, a reason of 1–500 characters, and a warning-styled confirm.
  - The dismiss label is "Volver", so there aren't two "Cancelar" buttons.
  - Same `submit` pattern.
- **Where:** reverse is on the payment detail only (wireframe Open Question 7). The order section links to the payment. Cancel is on the detail.
- **Legacy payments:** cancel is still offered. The server cancels them, and they have no applications, so the count line reads "El pago quedará cancelado…".
- **Reason:** not shown afterwards (wireframe Open Question 6). It's stored as an incidence that no payment read returns.

## R13. Purchase order Pagos section (FR-015)

- **Widget:** `OrderPaymentsSection(orderId)`, added to `purchase_order_detail_screen.dart` after `OrderReceiptsSection`.
  - It shows only for a `completed` order, with Read on 21.
  - It watches `purchaseOrderPaymentsProvider(orderId)` (`GET /purchase-orders/{id}/payments`).
- **States:**
  - `counts == false`: an `InfoBanner`, "se confirmó antes del inicio de saldos", or "Aún no hay fecha de corte de saldos" when the supplier balance's `cutoff` is null.
  - Otherwise: a `FactStripRow` (Total / Pagado / Saldo), the actions, and a `DataTableView` of applications (Pago link, Aplicado, Fecha, reversed chip).
  - Load error: an inline `ErrorBanner` with retry. The rest of the order still renders.

## R14. Supplier record link (FR-005a, Clarification Q2)

- **Button:** `supplier_form.dart` passes `RecordFormActions.leading: [OutlinedButton('Ver pagos')]`, in view mode only, for an existing supplier, with Read on 21. It does `context.push('/purchases/supplier-payments?supplier=<id>')`.
- **Coupling:** catalog imports the path constant `supplierPaymentsPath` from purchases. Recorded in Complexity Tracking; the precedent is 080's receipt → order link.

## R15. Cash cut (FR-017, wireframe Open Question 8)

- **Decision:** no change to the cash session screens. `CashSessionResponse` has no `supplier_payments_total`: the server puts it only on the rendered cut ticket (`cash_cut.html`), which "Ver corte" already opens. `expected_cash` is already net of these payments.
  - The spec was amended in planning (Clarifications).
  - Spec 081's `expenses_total` has the same limit and also isn't shown on screen.
- **Follow-up, not filed:** an mbe-api request to add `supplier_payments_total` and `expenses_total` to `CashSessionResponse`. It's offered to the user, not filed unasked.

## R16. Writes, refresh and providers (FR-019)

- **Actions:** `supplierPaymentActionsProvider` (`keepAlive`) has `create`, `apply`, `reverse` and `cancel`. Each returns `AppError?`, or a result record for `create` (the new id).
- **After each write:**
  - the detail takes the response (no extra GET);
  - the list, `supplierBalanceProvider(supplier)`, and `purchaseOrderPaymentsProvider(o)` for every order touched (in the request or the response's applications) are invalidated;
  - for a cash payment, `currentSessionControllerProvider` too, so expected cash refreshes.
- **Stale refusals** (`already_cancelled`, `application_already_reversed`, `amount_exceeds_balance`, `amounts_exceed_credit`) also reload the detail behind the dialog (edge case "concurrent cancel").

## R17. Errors (FR-018)

- **New:** 10 new `supplier_payment.*` codes in `localizedErrorCodes` and the switch ([contracts/error-messages.md](contracts/error-messages.md)).
- **Already mapped and reached here:** `purchase_order.not_confirmed`, `facility.required`, `cash_session.not_open`, `cash_session.closed`, `lock.busy`, and the 404 resource name `supplier_payment`.
- **Client-side validation messages** are new `.arb` keys.

## R18. Tests

- **Unit:**
  - the repository impl (mapping, `Amount1` and `PaymentMethod` wire, `DioException → AppError`);
  - `supplier_payment_rules`;
  - the filter ↔ URL mapping;
  - the list and detail controllers;
  - the actions (invalidations);
  - availability (rights × state table);
  - error-code coverage.
- **Widget:**
  - list states;
  - the record dialog (empty, supplier picked, fill, validation, cutoff null, cash valid / none / stale, admin facility, refusal);
  - detail states (credit, fully applied, cancelled, legacy, cash closed, read-only);
  - the apply, reverse and cancel dialogs;
  - the order Pagos section (counts, not counts, fully paid, apply credit);
  - the supplier "Ver pagos";
  - the measuring test for `ApplicationAmountCell`;
  - large text.
- **Live** (`test/integration/supplier_payments_live_test.dart`): reads always. Writes only with `MBE_WRITE=true`: record a 1.00 non-cash payment as credit, then cancel it.
  - The apply / reverse steps run only when the supplier balance has a `cutoff` and an order with a balance, and otherwise skip with a message.
  - Each run leaves one cancelled payment. Payments can't be deleted.
- **Device** (`integration_test/supplier_payments_quickstart_test.dart`): the quickstart walkthrough, with the same cutoff skip.
- **Cutoff on the dev tenant:** unknown at planning (the credential probe wasn't allowed). Quickstart step 0 checks it.
