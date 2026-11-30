# Research: Accounts Payable (084)

Each decision builds on spec 083's (`specs/083-accounts-receivable/research.md`, R1–R18). Only what differs, or what 083 left for #80, is decided here.

## R1. Folder and how much of 083 is shared

**Decision**: add `lib/features/accounts/presentation/payables/` beside `receivables/`. The domain and data layers stay shared, with one rename (R2). The four party-neutral widgets are reused in place, without moving them:

- `ReceivablesTotalsStrip`
- `UtilizationCell`
- `ReceivableAccountHeader`, which gains a `showScopeNote` flag (default `true`).
- `showApplyPaymentToOrderDialog`, whose write becomes an `onApply` callback. It also gets an optional `orderLabel` for its title, which defaults to `order.folio`. Payables passes the PO's bare id (R9). And it gets an `AccountSide side` parameter (`customer` by default, or `supplier`), which picks the three strings that say "pedido" or "orden" ([contracts/error-messages.md](contracts/error-messages.md)).

The screens, controllers, tables, filter sheet and actions are written fresh for payables. They are small, and their receivables twins carry facility, agent and salesperson logic that payables must not have.

**Rationale**: 083's R1 put the domain in `accounts/` for #80. The neutral widgets already use party-neutral Spanish ("Adeudo", "Vencido", "Sin límite"), so payables only needs two small parameters on them. The receivables screens are wired to `accountsScopeProvider`, `orderLinkTargetProvider` and the employee lookups. Parameterizing them for a side that has none of those would add flags and branches to tested code.

**Alternatives considered**:
- **Move the neutral widgets to `presentation/shared/` and rename them** (`PartyAccountHeader` …). It's cleaner naming, but it moves four shipped files and their tests for no change in behaviour. Left for a later tidy-up if a third consumer appears.
- **Parameterize every receivables screen with a side enum**. Rejected: about 10 `if (side == …)` branches across tested code, with each branch tested only from one side.
- **Copy everything**. Rejected: the header, totals strip and apply dialog would drift from 083's tested rules (the amount caps, the compact fold).

## R2. The page entity: `ReceivablesPage` → `AccountsPage` with `cutoff`

**Decision**: rename `ReceivablesPage` to `AccountsPage` and add `DateTime? cutoff`. `mapPage` fills it from `AccountsSummaryResponse.cutoff`, which the AR endpoint always leaves null. The rename touches 7 files (14 references), all inside `accounts/` and its tests.

**Rationale**: the generated response is shared, and so is the mapper. A payables page named `ReceivablesPage` would mislead. Keeping two page types would make the mapper fork for one nullable field.

**Alternatives considered**: a `PayablesPage` that wraps `ReceivablesPage` plus `cutoff`. Rejected as an awkward nesting for one field.

## R3. Placement and routes

**Decision**:
- **Nav**: a destination with id `accounts-payable` in the Compras group, after Pagos a proveedores. Label "Cuentas por pagar", gate `PrivilegeGate(SystemObject.accountsPayable, AccessRight.read)`.
- **Branch**: `NavBranch.accountsPayable = 45`, appended after 083's 44.
- **Routes**: `/purchases/payables` (summary) and `/purchases/payables/:supplierId` (account), in `payables_paths.dart`.
- **Gate**: a `_routeGate` clause on the `/purchases/payables` prefix, Read on 19. It shares no prefix with `/purchases/orders`, `/purchases/requests` or `/purchases/supplier-payments`.

**Rationale**: this is 082's placement rule (beside the documents that move the balances) and 083's route pattern (`/<group>/<collection>/:partyId`).

## R4. Summary query and filter

**Decision**:
- **Filter**: reuse `AccountsFilter`, ignoring `salesAgentId` and `facilityId`. The payables controller never sends them, and the payables sheet never shows them.
- **URL keys**: `sort`, `overdue`, `party`, `page`. An `agent` or `facility` key in a hand-typed URL is ignored, because the payables screen clears both fields on read.
- **Query**: `GET /accounts-payable` with `party`, `overdue`, `sort`, `skip`, `limit` (page size 50, the server's default and 083's).

**Rationale**: the filter's URL round-trip, badge count and first-page reset are tested and fit as they are. A second filter type would duplicate them for two fewer fields.

**Alternatives considered**: a `PayablesFilter` without those fields. It's slightly tidier, but duplicates the tested `fromQuery`/`toQuery`.

## R5. Sort control and facets

**Decision**: the payables drawer has the same "Ordenar por" radio group as 083's R5, "Solo vencidos", and the supplier facet. The supplier facet is a `CatalogEntityPicker<SupplierListItem>` over `supplierRepositoryProvider`, as on Pagos a proveedores. It's shown only with Read on Suppliers (3). A `party` already in the URL still applies, and its chip shows "Proveedor #id" when the name can't be read. There is no agent or facility facet.

## R6. Scope: company-wide

**Decision**: no `accountsScopeProvider` on this side. The server's `scope` is always `{facility: null, all_facilities: true}` (endpoint `_COMPANY_WIDE`), and the UI doesn't read it back. The summary shows no scope banner. The account header passes `showScopeNote: false`, and the email dialog shows no notice.

**Rationale**: spec FR-002. Every Read-19 user sees everything, so a note would say nothing.

## R7. Cutoff band and empty states

**Decision**: the summary reads `AccountsPage.cutoff`. The table's body has three states:

- **cutoff null**: an `InfoBanner` reads "Los saldos con proveedores comienzan con la puesta en marcha. Aún no hay saldos.", and the list shows nothing (no empty-list text under it). This is the dev tenant's current state (probed 2026-11-29: `total 0, cutoff null`).
- **cutoff set**: a one-line `InfoBanner` reads "Saldos desde el {fecha}." above the totals.
- **cutoff set, 0 rows**: the same banner, plus `CatalogListStateView`'s empty state with "No hay cuentas por pagar." When narrowed, it shows the usual "no matches, clear filters" text instead.

The account screen doesn't get the cutoff (the detail route doesn't send it), so a deep link before go-live shows the account's ordinary "nothing open" state.

**Rationale**: spec FR-007 and SC-008. The band uses the slot where 083 puts its scope banner, so the summary's layout matches.

## R8. Currency

**Decision**:
- **Display**: order and payment rows show their currency as the server sends it.
- **Filter**: the apply dialog keeps 083's same-currency filter. On this side it's a no-op: every PO and supplier payment is MXN (mbe-api spec 032), and the AP endpoint hard-codes `currency=MXN` on payments.
- **Refusals**: FR-017 drops "currency mismatch", because no supplier-payment code exists for it. This is the planning amendment noted in the spec.

## R9. Open order columns, due date and links

**Decision**: the payables open-orders table (`PayableOrdersTable`) has these columns:

- date, folio (`OpenDocument.folio`), due date
- days past due, bucket
- receipts, total, deductions, applied, balance
- the ⊕ action

There is no facility column and no salesperson column. Receipts are `linked[].label` (facility code and serial) as plain text, joined with ", ".

- **Due date**: shows "Sin recepción" when `dueDate` is null (FR-009).
- **Folio**: the PO number is a link to `'$purchaseOrdersPath/$id'` when `can(purchasesOrders, read)`, as 083's folio is (the row itself has no tap). Otherwise it's plain text. `purchaseOrdersPath` is declared in `purchase_order_detail_screen.dart`, so it's imported with `show purchaseOrdersPath` rather than moved (plan Complexity Tracking). It needs no `getById` per row, because a PO's id is the route id and its gate is one right. This is simpler than 083's R10.
- **Folio label**: POs have no serial or facility. The AP detail sends `serial` and `facility_code` as null (mbe-api `accounts_service`, supplier side), so the folio is the PO id. It renders as `RecordIdText('$id')`, the bare id as the Órdenes de compra list shows it (spec 080), not as `OpenDocument.folio`'s `#id`.

**Alternatives considered**: linking receipts to Entradas de almacén (spec 067). Rejected for parity with 083's plain invoices (spec Assumptions).

## R10. Applicable payments

**Decision**: the `PayablePaymentsTable` columns are number, date, method, currency, amount, unapplied. The number links to `supplierPaymentPath(id)` when `can(supplierPayment, read)`. The method label uses the shared `paymentMethodLabel`, as 083 does. Supplier payments use the same `PaymentMethod` wire codes.

## R11. Apply

**Decision**:
- **The write**: a `keepAlive` `PayablesActions.apply(paymentId, orderId, supplierId, amount)` calls 082's `SupplierPaymentActions.apply(paymentId, [(orderId: orderId, amount: amount)], supplierId: supplierId)`. That already refreshes:
  - the payment's detail
  - the Pagos a proveedores list
  - `supplierBalanceProvider(supplierId)`
  - every touched `purchaseOrderPaymentsProvider(orderId)`
- **Added invalidations**: `payableAccountProvider(supplierId)` and `payablesSummaryControllerProvider`, either way (083 R11 / US3 #5).
- **The dialog**: 083's `showApplyPaymentToOrderDialog`, with the write passed in as `onApply`. Errors go through `localizeSupplierPaymentProblem`, so `purchase_order.not_confirmed` reads as a payment message (082).
- **Gate**: ⊕ shows with `can(supplierPayment, update)` and at least one listed payment in the order's currency (FR-003, FR-012).

**Rationale**: 082's write path already knows every view a supplier application moves, so reusing it keeps FR-014 true without a new invalidation list.

## R12. Statement

**Decision**: a new `DocumentKind.supplierStatement(SystemObject.accountsPayable)`, with fallback filename `estado-de-cuenta-$recordId.pdf` (the server's own name). `document_source_impl.dart` gets a second raw-bytes branch for `/api/v1/accounts-payable/{id}/statement`, beside the customer one and under the same mbe-api#364 comment. Both branches go when #364 ships.

The email uses the core `showEmailRecipientsDialog`, with these inputs:
- **Contacts**: from `supplierRepositoryProvider.get(supplierId)`, with Read on Suppliers (3), as `PurchaseOrderEmail.loadSuggestions` does.
- **Send**: `PayablesRepository.emailStatement`.
- **Copy**: `notice: null` and the 083 dialog strings. The contacts-unavailable line is parameterized for "proveedor" (R14).

## R13. Repository

**Decision**: a new `PayablesRepository` with `list({sort, overdueOnly, partyId, skip, limit}) → AccountsPage`, `account({supplierId}) → PartyAccount`, and `emailStatement({supplierId, contactIds, to}) → StatementEmailReceipt`. They go over `AccountsPayableApi`, reusing `party_account_mapper.dart` and 083's error mapping. Its implementation mirrors `ReceivablesRepositoryImpl` without the facility and agent parameters.

## R14. Strings

**Decision**: reuse 083's neutral strings: the column labels, buckets, "Sin límite", the tooltip, the apply dialog and the email dialog's generic strings. New strings:

- the menu and screen titles
- the empty state
- the cutoff band (both variants)
- "Sin recepción", "Recepciones" and "Proveedor"
- the "nothing open for this supplier" text
- the supplier-specific variants of `statementEmailNoContacts` / `statementEmailContactsUnavailable`

The 083 email strings name "el cliente". All of these go in `es` and `en`.

## R15. Rights summary

| Thing | Right |
|---|---|
| Nav, routes, summary, account, statement view and email | Read on AccountsPayable (19), or admin |
| Supplier facet, email contacts | Read on Suppliers (3) |
| Folio link | Read on PurchasesOrders (20) |
| Payment link | Read on SupplierPayment (21) |
| ⊕ Aplicar pago | Update on SupplierPayment (21) |

## R16. Tests and data

**Decision**:
- **Unit tests**:
  - the payables mapper (the cutoff)
  - `PayablesRepositoryImpl` against a fake API
  - the summary controller (sort, overdue, party, paging, cutoff states)
  - action availability by rights
  - `PayablesActions`, checking its invalidations
- **Widget tests**:
  - the summary's states (cutoff null, cutoff set and empty, rows, narrowed)
  - the drawer by rights
  - the account (rows, "Sin recepción", links by rights, ⊕ by rights)
  - the header without a scope note
  - the apply dialog through `onApply`
  - large text and the compact tier
- **The rename** (R2) updates 083's fake repository and live test.
- **Live read-only test** (`test/integration/accounts_payable_live_test.dart`):
  - the cutoff-null summary
  - a deep-linked account of a real supplier ("nothing open")
  - the statement PDF bytes, which start with `%PDF`
  - an email to `MBE_TEST_EMAIL`, only under `MBE_WRITE=true`
- **Seed account**: `qa084payables`, with Read on 19 and nothing else (no 3, 20 or 21). It checks that the facet, links, contacts and ⊕ are hidden.

**Data gap**: no API sets `supplier_balance_cutoff`; it's a DB row. So the populated summary, aging, links and apply can't be seeded by the tests. They're covered by unit and widget tests with fakes. Live checks of the populated path wait for go-live, or for a tenant where someone with DB access set a cutoff by agreement. They're listed as manual checks.
