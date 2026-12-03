# Contract: UI (084)

The layout is 083's ([../../083-accounts-receivable/contracts/ui-contract.md](../../083-accounts-receivable/contracts/ui-contract.md)), with supplier wording. Only the differences and the new keys are listed.

## Routes and navigation

| Item | Value |
|---|---|
| Nav destination | id `accounts-payable`, "Cuentas por pagar", Compras group, after `supplier-payments`. Icon `Icons.account_balance_wallet_outlined` / `Icons.account_balance_wallet`. Gate `PrivilegeGate(SystemObject.accountsPayable, AccessRight.read)` |
| Branch | `NavBranch.accountsPayable = 45`, appended last in `StatefulShellRoute` |
| Summary | `/purchases/payables` (`payablesPath`) → `PayablesSummaryScreen` |
| Account | `/purchases/payables/:supplierId` (`payableAccountPath(id)`) → `PayableAccountScreen`. A non-numeric id → the not-found state |
| Route gate | a `_routeGate` clause on `startsWith(payablesPath)` → Read 19 |

## Screen: summary (`PayablesSummaryScreen`)

The layout from top to bottom:
1. **Filter row**: `CatalogFilterBar` with no search field, and the drawer button with a badge.
2. **Cutoff band**: `InfoBanner`, key `payables_cutoff`.
   - cutoff null: `payablesCutoffNotSet`.
   - cutoff set: `payablesCutoffSince(date)`.
3. **Totals strip**: `ReceivablesTotalsStrip`, reused as it is. It is hidden while the cutoff is null.
4. **Table**: `DataTableView`.
5. **Pagination**: `CatalogPagination`.

The table rows are keyed `payables_row_<supplierId>`. The columns are:
- Proveedor, Adeudo, Vencido
- Corriente, 1–30, 31–60, 61–90, +90
- Neto, Utilización (`UtilizationCell`, reused)

That is 10 columns: 083's 11 without the agent column. Tapping a row opens `/purchases/payables/:id`.

The drawer (`PayablesFilterSheet`, `showCatalogFilterSheet`) holds:
- "Ordenar por": an Adeudo / Vencido / Más antiguo radio group.
- "Solo vencidos": a switch.
- Proveedor: `CatalogEntityPicker<SupplierListItem>`, for `can(suppliers, read)` only.
- Limpiar.

There is no facility or agent facet.

The states are:
- **cutoff null**: the band and nothing else in the body. No empty-list text and no totals.
- **0 rows, not narrowed**: `payablesEmpty`.
- **0 rows, narrowed**: the standard "no matches" state with clear-filters.
- **error**: `CatalogListStateView` error with retry.

The compact tier works as in 083. The table scrolls sideways inside the table only, and the totals strip wraps.

## Screen: account (`PayableAccountScreen`)

- **AppBar**: the title is the supplier's name, and there are no actions.
- **Header**: `ReceivableAccountHeader(summary, actions, showScopeNote: false)`. The actions are "Estado de cuenta" (`payable_statement_view`) and "Enviar por correo" (`payable_statement_email`).
- **Section "Órdenes abiertas"**: `PayableOrdersTable`. Its columns are:
  - Fecha, Orden (`RecordIdText('$id')`; the number is a link to the PO only with `can(purchasesOrders, read)`), Vence (`payablesNoReceipt` when null)
  - Días vencido, Antigüedad, Recepciones (labels joined ", ")
  - Total, Deducciones, Aplicado, Saldo
  - ⊕ (`payable_order_apply_<id>`, per data-model availability)
  - Rows are keyed `payable_order_<id>`.
- **Section "Pagos con saldo a favor"**: `PayablePaymentsTable`. Its columns are:
  - Pago (a link with `can(supplierPayment, read)`), Fecha, Método, Moneda
  - Importe, Por aplicar
  - Rows are keyed `payable_payment_<id>`.
- **States**:
  - loading;
  - error with retry;
  - not found: a 404 on the supplier → `payableAccountNotFound`;
  - nothing open: `payableAccountNothingOpen`. The header and statement actions stay.

## Dialog: apply a payment to an order

This is `showApplyPaymentToOrderDialog` from 083, with three new parameters:
- `side: AccountSide.supplier`: picks the `payableApply*` twins for its three "pedido" strings.
- `orderLabel`: the PO's bare id.
- `onApply`: `(paymentId, amount) => PayablesActions.apply(...)`.

Refusals render `localizeSupplierPaymentProblem(error, l10n)` through the dialog's existing `InlineErrorText`. After an accepted apply, the dialog closes and a snackbar reads `receivableApplied` (083's string, which is neutral).

## Statement preview

`DocumentActions.preview(DocumentRef(kind: DocumentKind.supplierStatement, recordId: supplierId))` opens the server's PDF, with print and download. It has no scope note.

## Dialog: statement email

This is core `showEmailRecipientsDialog`, with:
- `scope: 'payable-statement'`
- `partyId: supplierId`
- the supplier's contacts (R12)
- `noContactsText: l10n.payableStatementEmailNoContacts`
- `contactsUnavailableText: l10n.payableStatementEmailContactsUnavailable`
- `notice: null`
- `send` → `PayablesRepository.emailStatement`

On success, a snackbar shows `statementEmailSent(recipients, time)`, which is 083's string.

## Changed shared code

| File | Change |
|---|---|
| `features/accounts/domain/entities/party_account.dart` | `ReceivablesPage` → `AccountsPage`, + `DateTime? cutoff` |
| `features/accounts/data/party_account_mapper.dart` | `mapPage` fills `cutoff` |
| `features/accounts/domain/repositories/receivables_repository.dart`, `data/receivables_repository_impl.dart`, `presentation/receivables/receivables_summary_controller.dart` | the rename only |
| `features/accounts/presentation/receivables/receivable_account_header.dart` | + `bool showScopeNote = true` |
| `features/accounts/presentation/receivables/apply_payment_to_order_dialog.dart` | + `String? orderLabel`, + `AccountSide side = AccountSide.customer`; `customerId` + the internal `receivablesActions` call replaced by `required onApply`. The receivables call site passes its old call as the callback |
| `core/documents/domain/document_kind.dart` | + `supplierStatement(SystemObject.accountsPayable)`, fallback `estado-de-cuenta-$id.pdf` |
| `core/documents/data/document_source_impl.dart` | + raw-bytes branch for `/api/v1/accounts-payable/{id}/statement` (mbe-api#364) |
| `core/navigation/nav_destinations.dart` | + `NavBranch.accountsPayable = 45`, + destination |
| `app/router/app_router.dart` | + branch 45, the account route, the `_routeGate` clause |
| `l10n/app_es.arb`, `app_en.arb` | the strings in [error-messages.md](error-messages.md) |
| `tool/seed_test_accounts.py` | + `qa084payables` |
