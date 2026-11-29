# Contract: UI

## Routes and navigation

| Route | Kind | Gate | Screen |
|---|---|---|---|
| `/sales/receivables` | shell branch `NavBranch.accountsReceivable = 44` | Read on AccountsReceivable (18) | `ReceivablesSummaryScreen(query: ListQuery.fromUri(...))` |
| `/sales/receivables/:customerId` | top-level route | same, via `_routeGate` | `ReceivableAccountScreen(customerId)` |

- **Nav**: `NavDestination(id: 'receivables', label: 'Cuentas por cobrar', icon: Icons.account_balance_wallet_outlined, selectedIcon: Icons.account_balance_wallet)`, after `refunds` in the sales group. Its gate is `PrivilegeGate(SystemObject.accountsReceivable, AccessRight.read)`.
- **Paths**: `receivablesPath` and `receivableAccountPath(id)` live in `lib/features/accounts/presentation/receivables/receivables_paths.dart`.
- **No access**: the route answers as not permitted, like every gated route (FR-001).

## Screen: summary (`ReceivablesSummaryScreen`)

Layout (§VI): a filter row, the scope banner, the totals strip, the table and pagination.

| Region | Component | Key |
|---|---|---|
| Filter row | `CatalogFilterBar(search: null, filters: [badged filters button])` | `receivables_filters_button` |
| Scope line | `InfoBanner` | `receivables_scope` |
| Totals | `FactStripRow(facts: [CompactField × 7], trailing: SizedBox.shrink())` | `receivables_totals_{owed,overdue,current,1_30,31_60,61_90,90_plus}` |
| Table | `DataTableView` | `receivables_row_{partyId}` |
| Pagination | `CatalogPagination` | — |
| States | `CatalogListStateView` (loading, empty, filtered-empty with "Limpiar filtros", error with "Reintentar") | `receivables_empty`, `receivables_filtered_empty` |

**Columns** (FR-004):
- Cliente: text, may truncate, with a tooltip.
- Adeudo, Vencido, Al corriente, 1–30, 31–60, 61–90, +90 and Neto: money, right-aligned, never truncated.
- Uso: `display.percent` of the ratio (`112.00 %`), or "Sin límite". Above 100% it shows ⚠ in the error tone, with "Disponible {amount}" as the tooltip.
- Agente: text, or "—".

A row click pushes `receivableAccountPath(partyId)`. Rows have no row icons.

**Drawer** (`showCatalogFilterSheet`), in order:
1. Ordenar por: a radio group (owed / overdue / oldest). Key `receivables_sort_{value}`.
2. Solo vencidos: a checkbox. Key `receivables_overdue_only`.
3. Cliente: `CatalogEntityPicker<CustomerListItem>`, Read on Customers only. Key `receivables_filter_customer`.
4. Agente: `CatalogEntityPicker<EmployeeListItem>` (`salesPerson: true`), admin or Read on Employees. Key `receivables_filter_agent`.
5. Sucursal: `CatalogEntityPicker<FacilityListItem>`, wide scope only. Key `receivables_filter_facility`.

"Limpiar" resets every facet and the sort. Any change resets the page to 0.

**Compact tier**: two-line tiles with name, owed, overdue and utilization. The totals strip wraps. Buckets, net and agent drop.

## Screen: account (`ReceivableAccountScreen`)

A full detail screen. The AppBar shows the customer name and has no actions (§VI).

| Region | Component | Key |
|---|---|---|
| Header, line 1 | `FactStripRow`: Adeudo, Vencido, Saldo a favor, Neto | `receivable_account_{owed,overdue,credit,net}` |
| Header, line 2 | `FactStripRow`: Límite, Días de crédito, Uso, Disponible, Más antiguo | `receivable_account_{limit,days,utilization,available,oldest}` |
| Header, line 3 | `FactStripRow`: five buckets; `trailing`: the two action buttons | `receivable_account_bucket_*` |
| Actions | `OutlinedButton` "Estado de cuenta"; `OutlinedButton.icon` "Enviar por correo" | `receivable_statement_view`, `receivable_statement_email` |
| Scope note | `InfoBanner`: scoped users always; wide users "Todas las sucursales" | `receivable_account_scope` |
| Open orders | `DataTableView`, not paginated | `receivable_order_{id}` |
| Payments | `DataTableView`, not paginated | `receivable_payment_{id}` |
| Errors | `ErrorBanner` (refusal, 403); `CatalogListStateView` for loading, 404 and error | — |

**Open orders columns**:
- Folio: a link via `orderLinkTargetProvider`, otherwise text. Key `receivable_order_link_{id}`.
- Fecha, Vence and Días ("77 (61–90)").
- Sucursal and Vendedor.
- Facturas: truncates, with a tooltip.
- Total, Deducciones, Aplicado and Saldo: money, never truncated, with a currency suffix when not MXN.
- ⊕: an `IconButton`, tooltip "Aplicar pago". Key `receivable_apply_{id}`.

**Payment columns**: Pago (`#id`), Fecha, Método, Moneda, Monto and Por aplicar. A row click opens `/sales/payments/:id`, with Read on Customer Payments only.

**Compact tier**: the header collapses behind the `FactStripRow` disclosure, as in the order header (spec 049). Orders and payments become tiles, as in the wireframe.

## Dialog: apply a payment to an order (`showApplyPaymentToOrderDialog`)

A `ResponsiveDialog` titled "Aplicar pago a {folio}".

| Element | Key |
|---|---|
| Order balance line | `apply_to_order_balance` |
| Payment radio per payment | `apply_to_order_payment_{id}` |
| Amount (`PaymentAmountField`, from `sales/presentation/payment/`) | `apply_to_order_amount` |
| Cap hint and inline error (`InlineErrorText`) | `apply_to_order_error` |
| Cancelar / Aplicar (`FilledButton`, disabled while sending) | `apply_to_order_submit` |

- **Success**: it returns `true`, and the screen shows "Pago aplicado".
- **Refusal**: it returns the `AppError`, the screen shows the localized text in an `ErrorBanner`, and the account has already reloaded (R11, R12).

## Statement preview

`ref.read(documentActionsProvider).preview(context, DocumentRef(kind: DocumentKind.customerStatement, recordId: customerId, title: ...))` opens the shared spec 044 `DocumentPreviewDialog`, with print and download. Nothing about it changes.

## Dialog: statement email (`showEmailRecipientsDialog`, core)

| Element | Key |
|---|---|
| Contact chips (selectable) | `email_recipient_{address}` |
| Typed address field | `email_recipient_input` |
| Count line ("{n} destinatarios (máx. 10)") | `email_recipient_count` |
| Notice (scoped note) | `email_notice` |
| Failure banner (`FormErrorBanner`) | `email_failure` |
| Cancelar / Enviar | `email_send` |

The no-contacts and no-permission lines use `statementEmailNoContacts` and `statementEmailContactsUnavailable`. On success the dialog closes, and the screen shows `statementEmailSent` in a SnackBar.

## Changed shared code

- `lib/core/documents/domain/document_kind.dart`: adds `customerStatement`.
- `lib/core/documents/data/document_source_impl.dart`: the raw-bytes branch (R13).
- `lib/core/email/`: new (R15).
- `lib/core/navigation/nav_destinations.dart`, `lib/app/router/app_router.dart`: the branch, the route and the gate clause.
- `lib/core/errors/localize_problem.dart`, `.arb` files, `code-scope.tsv`: the codes, the resource label and the screen strings.
