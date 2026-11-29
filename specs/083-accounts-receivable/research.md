# Research: Accounts Receivable (Cuentas por cobrar)

**Spec**: [spec.md](spec.md) | **Plan**: [plan.md](plan.md) | **Date**: 2026-11-29

Each decision gives what was chosen, why, and what was rejected. Facts were checked against mbe-api `origin/main` (a566409) and this repo's generated client.

## R1. Feature folder: `lib/features/accounts/`

**Decision**: Create a new feature folder, `lib/features/accounts/`. It has a shared `domain/` and `data/` for party accounts, and `presentation/receivables/` for this spec. Accounts payable (#80) will add `presentation/payables/` beside it.

**Rationale**:
- mbe-api models both sides with the same schemas (`PartySummary`, `OpenDocument`, `AccountPayment`, `AccountsSummaryResponse`, `PartyDetail`, `Buckets`). One domain mapping serves both.
- `commissions` is the precedent for a feature folder of its own.
- Putting receivables in `sales/` would make #80 either import sales or copy the domain.

**Alternatives**: `lib/features/sales/presentation/receivables/` was rejected, because #80 would then depend on sales. Moving generic parts to `core/` was also rejected: these aren't app-wide primitives.

## R2. Placement, route and branch

**Decision**:
- **Nav**: `NavDestination(id: 'receivables')` in the sales group, after "Devoluciones" (refunds). It is gated on `PrivilegeGate(SystemObject.accountsReceivable, AccessRight.read)` (FR-001).
- **Summary route**: `/sales/receivables`, as shell branch `NavBranch.accountsReceivable = 44`, appended after 082's 43.
- **Account route**: `/sales/receivables/:customerId`, a top-level full-screen route with the same gate in `_routeGate`.

**Rationale**:
- **Branch index**: branches are append-only (each one's comment in `app_router.dart` says so). 44 is next.
- **Account route**: the account needs its own URL for deep links (US2 #6, §VI). It sits under the same path prefix, so `_routeGate` covers both with one clause, as payments do.

## R3. Account surface: a full detail screen

**Decision**: The customer account is a full screen, not a side panel.

**Rationale**: It owns two child collections (open orders, payments to apply) and needs a per-record URL. Both are §VI full-screen criteria.

**Row rules**:
- Summary rows have no Edit icon and no View toggle, because a receivable isn't edited. This is the document reading recorded since 056 (Complexity Tracking).
- Order rows carry one direct icon, ⊕ "Aplicar pago".
- Payment rows carry none.

## R4. Summary list: query, URL state, paging

**Decision**:
- **Filter state**: `AccountsFilter` (freezed) round-trips through `ListQuery` facets: `party`, `agent`, `facility`, `overdue=1`, `sort=owed|overdue|oldest`.
- **Paging**: `pageIndex`/`pageSize` map to `skip`/`limit`, capped at 200.
- **Totals**: they come from the same response (`totals`, `scope`). There is no second call.
- **Defaults**: `sort=owed` and `overdue` off are never written to the URL.

**Rationale**: This is the `ListQuery` pattern every list screen uses (`list_url_state_test.dart`). One round trip gives the page, the totals and the scope.

## R5. Sort control: a radio group in the filter drawer

**Decision**: Put an "Ordenar por" group (Mayor adeudo / Mayor vencido / Pedido más antiguo) at the top of the drawer opened by `showCatalogFilterSheet`. A non-default sort counts toward the filter badge.

**Rationale**:
- **Not the table headers**: `DataTableView` sorts client-side, and only when unpaginated (its doc comment). This list is server-sorted and paged.
- **Not the filter row**: §VI keeps that row for search and entity actions.
- **No new shared widget**: the drawer already takes any controls.

**Alternatives**:
- Teaching `DataTableView` server-sort headers was rejected for now. It would be a shared-table change for one consumer, so it waits for a second one (#80 is the candidate).
- A dropdown in the filter row would break §VI.

## R6. Facility scope

**Decision**: There are two modes, decided by `access.isAdministrator || access.can(SystemObject.searchCreditsFromAllStores, AccessRight.read)`.

- **Wide** (administrator or 101):
  - The default sends no `facility`, and the server covers every facility (`scope.all_facilities = true`).
  - The drawer offers the facility `CatalogEntityPicker` over `facilityRepositoryProvider`, the picker Pedidos uses.
- **Scoped** (Read on 18 only):
  - The app always sends `userFacilityIdProvider`. Like the other lists, it never relies on the server's default (mbe-api#271 lesson).
  - There is no facility facet.
- **Scope line**: the `InfoBanner` text comes from the response's `scope`, not from the client's guess.
- **Refused facility**: a URL `facility` that the server answers with 403 `facility.other_facility` gets a banner, and the app reloads without the facet.
- **The account isn't narrowed**: `GET /accounts-receivable/{customer_id}` takes no `facility` (generated client, mbe-api 07 §1). It is the caller's facility for a scoped user and every facility for a wide one.
  - So a wide user who narrowed the summary to one facility sees the customer's orders from every facility in the account.
  - The account shows "Todas las sucursales" in its own scope line, and the Sucursal column shows each order's facility.
  - Asking mbe-api for a `facility` on the detail was considered. It isn't needed for FR-007, which says "in scope", and the scope is the caller's.

**Rationale**: The client mirrors the server's rule (mbe-api 07 §1 Facility Scope) and reads the outcome back from `scope`.

## R7. Customer facet needs Read on Customers

**Decision**: The customer facet is a `CatalogEntityPicker` over the customer catalog list. It is shown only with `can(SystemObject.customers, AccessRight.read)`. A `party` already in the URL (a deep link) still filters, and its label comes from the summary row's `name`.

**Rationale**: The picker's options come from `GET /customers`, which needs Customers read. A reader of 18 without it would get a picker that fails. This is the same rule the clarified sales-agent facet follows.

**Spec change**: FR-005 says so (spec Clarifications, planning).

## R8. Sales agent facet and salesperson names

**Decision**:
- **Facet**: reuse the Pedidos `CatalogEntityPicker<EmployeeListItem>` over `employeeRepositoryProvider.list(salesPerson: true)`. It is shown to administrators and to holders of `can(SystemObject.employees, AccessRight.read)` (Clarification Q3).
- **Summary rows**: the agent shows from `sales_agent_name`, and "—" when it is null.
- **Order rows**: the salesperson name comes from `employeeDisplayNameProvider(id)`, watched only when the user can read Employees. Otherwise, or when it returns null, the row shows "—". This is one cached request per distinct id, and an account has few (Clarification Q2).
- **After mbe-api#363**: once it ships and the client is regenerated, `OpenDocument.salesperson_name` comes first and the lookup stays only as a fallback (FR-007a).

**Rationale**: Both pieces already exist and are tested. The rights gate avoids firing requests that would be refused with 403.

## R9. Open orders table columns

**Decision**: The columns are Folio, Fecha, Vence, Días (days and bucket), Sucursal (`facility_code`), Vendedor, Facturas, Total, Deducciones, Aplicado, Saldo, and the ⊕ icon.

- **Currency**: a non-MXN currency shows as a suffix on the money cells, not as its own column.
- **Facturas**: lists `linked[].label`, joined and ellipsized with a tooltip, as secondary text (§VI).
- **Folio**: `<facility_code>-<serial>`, or `#id` when the serial is null.
- **Compact tier**: two-line tiles, as in the wireframe.

**Rationale**: This is the wireframe plus the salesperson column that Q2 brought back. Money, folio and balance are never truncated (§VI).

## R10. Order link: reuse `orderLinkTargetProvider`

**Decision**: The folio cell watches `orderLinkTargetProvider(saleId)`, from `sales/presentation/payments/payment_link_providers.dart`. It is a `TextButton` when the provider gives a target and plain text when it is null (FR-009).

**Rationale**: It already encodes the whole rule: Sales Orders read, register sale vs Pedidos, and POS read. The cost is one `getById` per visible order, which is acceptable for one customer's open orders.

**Cross-feature import**: accounts → sales (Complexity Tracking).

## R11. Applying a payment from an order row

**Decision**:
- **Dialog**: a new `ApplyPaymentToOrderDialog`, a `ResponsiveDialog`.
  - It lists the account's `payments` filtered to `currency == order.currency && unapplied > 0.01`. No extra request is needed, because the detail already returns them, facility-filtered by the server (#271).
  - **Amount**: it defaults to min(order balance, unapplied) and follows the chosen payment. It is refused above either, at ≤ 0, or with more than 2 decimals (FR-012).
- **Write**: `paymentEditorProvider.notifier.apply(paymentId, saleId, amount)` (spec 059). The editor already invalidates the payment detail, its applications, the payments list, the order's payments and the order editor.
- **Extra refresh**: the accounts actions add invalidations for `receivablesSummaryControllerProvider` and `receivableAccountProvider(customerId)` (FR-013).
- **When ⊕ shows**: only with `can(SystemObject.customerPayments, AccessRight.update)` and at least one matching payment (FR-011, US3 #4).

**Rationale**: It reuses 059's tested write and refresh, and adds only the two new views.

**Alternatives**: Reusing 059's payment-side `ApplyPaymentDialog` was rejected. It starts from a payment and lists outstanding orders, which is the reverse direction.

## R12. Refusals while applying

**Decision**: These codes are already localized (spec 058/059):
- `payment.exceeds_order_balance`, `payment.exceeds_unapplied`, `payment.order_settled`;
- `payment.currency_mismatch`, `payment.customer_mismatch`;
- `payment.order_cancelled`, `payment.order_not_completed`;
- `facility.other_facility`.

On any refusal the dialog closes, an `ErrorBanner`/SnackBar shows the localized text, and the account reloads, because the editor already invalidated it (US3 #5).

**Rationale**: No new apply code exists on the server. §III texts come from codes.

## R13. Statement PDF: new `DocumentKind`, raw bytes until mbe-api fixes the declaration

**Decision**:
- **Kind**: add `DocumentKind.customerStatement(SystemObject.accountsReceivable)`, with `recordId = customerId` and the fallback filename `estado-de-cuenta-{id}.pdf`. It opens through the existing `DocumentPreviewDialog` with print and download (FR-014).
- **Fetch**: the generated `printStatementApiV1AccountsReceivableCustomerIdStatementGet` returns `Response<JsonObject>`. On mbe-api main, `@router.get('/{customer_id}/statement')` lacks the `response_class=Response, responses=rendering.PDF_RESPONSE` that every other print route declares, so the OpenAPI says JSON. The AP statement route has the same gap.
  - Until it's fixed, `DocumentSourceImpl` fetches this one kind with the shared `Dio`: `get<Uint8List>('/api/v1/accounts-receivable/$id/statement', options: Options(responseType: ResponseType.bytes))`.
  - It then runs the same `_looksLikePdf` and `_filenameFrom` checks.
- **mbe-api#364**: declare the PDF response on both statement routes. After the regeneration, the call switches to the generated method, one line in the switch.

**Rationale**: This is the smallest change that works today and keeps every PDF on the one shared path (spec 044).

**Alternatives**:
- Patching the generated client by hand was rejected: a regeneration overwrites it.
- Blocking on mbe-api was rejected: the fix is upstream and trivial, but nothing else in this spec waits on it.

## R14. Scope note on the statement

**Decision**: `DocumentPreviewDialog` takes only a `DocumentRef` and has no notice slot.
- **Account screen**: for a scoped user, the `InfoBanner` under the header says that utilization, available credit and the statement cover every facility. It sits directly above "Estado de cuenta".
- **Email dialog**: it repeats the line, because that dialog is new (FR-016).
- **Shared preview dialog**: unchanged.

**Rationale**: FR-016 asks for the note "when the statement is opened or sent". The banner is on screen when the user taps "Estado de cuenta". Adding a slot to a shared dialog for one caller isn't justified.

## R15. Shared recipients dialog in core

**Decision** (Clarification Q4): add the email recipients dialog to `lib/core/email/`.
- **`recipients.dart`**: `RecipientChip`, `RecipientOrigin`, `isPlausibleEmail`, `emailMaxRecipients = 10`.
- **`email_recipients_controller.dart`**: a generic chips/selected/sending/failure state. Contacts are seeded by the caller.
- **`email_recipients_dialog.dart`**: a `ResponsiveDialog`.
  - It takes a title, the seeded contacts (or a "no permission/none" state), an optional notice, and a `Future<EmailReceipt> Function(List<int> contactIds, List<String> to) send`.
  - The contacts are sent as ids (`contacts`), and only typed addresses go in `to`, which is what `StatementEmailRequest` wants.
  - There is no message field: the statement endpoint has none.
- **Contacts**: they need Customers read, because they come from `customerRepository.get`, as the PO dialog does for Suppliers. Without it, only typed addresses are offered, with a line saying contacts aren't available. The spec is amended in FR-015 (planning).
- **Quote and purchase-order dialogs**: untouched. Their `RecipientChip` and `isPlausibleEmail` stay in `sales/`, and mbe-ui#322 merges them.
- **Error codes**: the email codes reachable here are `email.no_recipients`, `email.too_many_recipients`, `email.contact_not_of_party`, `email.contact_no_address`, `email.not_configured` and `email.send_failed`. The first four flip from OUT to IN in 058's `code-scope.tsv`, with texts ([contracts/error-messages.md](contracts/error-messages.md)).

**Rationale**:
- `core/` can't import `sales/` (§I), so the shared dialog carries its own copies of `RecipientChip` and `isPlausibleEmail`. That duplication is temporary and tracked by #322.
- Sending contact ids lets the server resolve the address and record the incidence correctly. It also matches the request shape.

## R16. Money and numbers

**Decision**:
- **Parsing**: the generated client gives amounts as strings. They are parsed to `Decimal` in the mapper and shown through `formattersProvider` (`display.currency`).
- **Utilization**: it is a ratio, `owed_company / credit_limit`, quantized by the server (`accounts_service.py:120`), so "1.12" means 112%. It shows through `formattersProvider`'s `display.percent`, which takes the ratio and renders `112.00 %`. That method is deliberately not `NumberFormat.percentPattern`, and §V forbids a widget building a `NumberFormat`. Above 1.00, the cell uses the error tone with a ⚠ prefix (FR-006).
- **No recomputing**: the UI never adds or subtracts any of these figures (FR-018).

## R17. Refresh

**Decision**: The summary controller and the account are autoDispose `@riverpod` providers. `ReceivablesActions` (keepAlive) wraps `paymentEditor.apply`, then invalidates both (FR-013). An open payment view or order refreshes through 059's existing invalidations. Other users' changes appear on the next load (Assumptions).

## R18. Tests

**Decision**:
- **Unit**: mapper (buckets wire keys, nullables, decimals), `AccountsFilter` ↔ URL, summary and account controllers, availability (rights × state), apply amount rules, the statement kind in `DocumentSourceImpl` (bytes path and non-PDF refusal), and the recipients controller.
- **Widget**: summary populated/scoped/empty/filtered-empty/error, drawer facets by rights, account populated/scoped/nothing-open, the apply dialog, the email dialog states, and the large-text check.
- **Coverage**: `catalog_coverage_test` counts 238 → 242 for the four email codes.
- **Live**: `test/integration/accounts_receivable_live_test.dart` reads the summary, a detail and the statement PDF. It writes an application and an email only with `MBE_WRITE=true`, and skips when no open order exists.
- **Device**: `integration_test/accounts_receivable_quickstart_test.dart` walks US1–US4.

**Rationale**: This is the same pyramid as 080–082.
