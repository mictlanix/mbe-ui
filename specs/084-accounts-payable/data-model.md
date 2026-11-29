# Data Model: Accounts Payable (084)

The entities are spec 083's, in `lib/features/accounts/domain/entities/party_account.dart`. They are described in `specs/083-accounts-receivable/data-model.md`. This file lists only what changes or reads differently on the supplier side.

## Changed entity

### `AccountsPage` (was `ReceivablesPage`, research R2)

| Field | Type | Notes |
|---|---|---|
| items | `List<PartyAccountSummary>` | unchanged |
| total | `int` | rows across every page |
| scope | `AccountScope` | always `{facilityId: null, allFacilities: true}` on payables. Not read there (R6) |
| totals | `AccountTotals` | unchanged |
| **cutoff** | `DateTime?` | **new**. `AccountsSummaryResponse.cutoff`. Always null on receivables. On payables, null means "balances start at go-live" (R7) |

## Fields as read on the supplier side

| Entity.field | Supplier-side meaning |
|---|---|
| `PartyAccountSummary.partyId / name` | the supplier |
| `salesAgentId / salesAgentName` | always null. Never shown |
| `credit` | spec 032's payment credit. With `owed` and `net`, it equals `GET /supplier-payments/suppliers/{id}/balance` (SC-002) |
| `creditLimit / creditDays` | `supplier.credit_limit / credit_days`. Informational |
| `owedCompany` | equals `owed` (company-wide). Not shown separately |
| `utilization / availableCredit` | against `creditLimit`. Null with no limit → "Sin límite" |
| `OpenDocument.id` | the purchase order id: the folio (`RecordIdText`), the link target and what an application names |
| `serial / facilityId / facilityCode / salespersonId` | always null. Never shown |
| `dueDate` | first confirmed receipt + credit days. Null with no confirmed receipt → "Sin recepción" (FR-009) |
| `daysPastDue / bucket` | 0 / `current` when there's no due date |
| `linked` | confirmed receipts. `label` is facility code and serial |
| `currency` | MXN on every PO (spec 032) |
| `deductions` | supplier returns, always 0 |
| `ApplicablePayment` | a supplier payment with credit. `currency` is always MXN |

## Filter (`AccountsFilter`, unchanged)

The payables side uses `sort`, `overdueOnly`, `partyId` and `pageIndex`. On read, `salesAgentId` and `facilityId` are reset to null in one place: the payables summary screen builds its filter as `AccountsFilter.fromQuery(query).copyWith(salesAgentId: null, facilityId: null)` (tasks T010). The badge, the drawer's URLs (`filter.toQuery()`) and the controller all get that clean filter. So a stray `agent=` or `facility=` in the URL changes nothing, the badge never counts them, and the next URL the drawer writes drops them.

## Validation (unchanged, `apply_amount_rules.dart`)

- Default amount: `min(order.balance, payment.unapplied)`.
- Refused before sending: empty, ≤ 0, more than 2 decimals, above the order's balance, above the payment's unapplied.
- Recipients (core email): 1–10 after de-duplication, each a plausible address.

## Action availability

| Action / element | Shown when |
|---|---|
| Nav entry, both routes | admin, or `can(accountsPayable, read)` |
| Supplier facet | `can(suppliers, read)` |
| Folio link → `/purchases/orders/:id` | `can(purchasesOrders, read)` |
| Payment number link → `/purchases/supplier-payments/:id` | `can(supplierPayment, read)` |
| ⊕ Aplicar pago on an order | `can(supplierPayment, update)` **and** `account.payments.any((p) => p.currency == order.currency && p.unapplied > 0)` |
| Estado de cuenta, Enviar por correo | the route's gate (Read 19) |
| Contacts in the email dialog | `can(suppliers, read)` and the supplier read succeeded. Otherwise only typed addresses, with the "not available" line |

## State transitions

There are none on new entities. An application moves an order's `applied` and `balance` and a payment's `unapplied`, all computed by the server. After an accepted or refused apply, the account and the summary are invalidated (R11), and 082's actions refresh the supplier-payment views. An order whose balance falls to 0.01 or less leaves the account on refresh. A supplier with no open order left leaves the summary.
