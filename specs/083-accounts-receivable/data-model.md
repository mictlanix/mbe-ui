# Data Model: Accounts Receivable (Cuentas por cobrar)

**Spec**: [spec.md](spec.md) | **Research**: [research.md](research.md)

These are client-side entities in `lib/features/accounts/domain/entities/party_account.dart`. They are freezed classes mapped from the generated client, read-only, and never computed in the UI (FR-018). Money is `Decimal`, parsed from the API's strings. Dates are wall-clock `DateTime` values from `LocalDateTime`.

The schemas are shared with accounts payable (#80). Fields marked *(customers only)* are null for suppliers.

## Entities

### AgingBuckets

| Field | Type | From | Notes |
|---|---|---|---|
| current | Decimal | `current` | Not yet due |
| days1to30 | Decimal | `1-30` | |
| days31to60 | Decimal | `31-60` | |
| days61to90 | Decimal | `61-90` | |
| over90 | Decimal | `90+` | |

Invariant (server): the five add up to `owed` (SC-001). The UI asserts this only in tests, never at runtime.

### PartyAccountSummary (summary row)

| Field | Type | From | Shown |
|---|---|---|---|
| partyId | int | `party` | Row key; account route |
| name | String | `name` | Cliente |
| salesAgentId | int? | `sales_agent` | *(customers only)* |
| salesAgentName | String? | `sales_agent_name` | Agente, "—" when null |
| owed | Decimal | `owed` | Adeudo |
| overdue | Decimal | `overdue` | Vencido |
| buckets | AgingBuckets | `buckets` | Five columns |
| oldest | DateTime? | `oldest` | Account header |
| credit | Decimal | `credit` | Account header |
| net | Decimal | `net` | Neto; may be negative |
| creditLimit | Decimal? | `credit_limit` | Account header; null = no limit |
| creditDays | int? | `credit_days` | Account header |
| owedCompany | Decimal | `owed_company` | Not shown; the base of utilization |
| utilization | Decimal? | `utilization` | Uso, a ratio (1.12 shows as `112.00 %`); null → "Sin límite" |
| availableCredit | Decimal? | `available_credit` | Uso tooltip and header; null → "Sin límite" |

Derived (display only): `overLimit = utilization != null && utilization > 1`.

### ReceivablesPage

| Field | Type | From |
|---|---|---|
| items | List<PartyAccountSummary> | `items` |
| total | int | `total` (rows across all pages) |
| scope | AccountScope | `scope` |
| totals | AccountTotals | `totals` |

- **AccountScope**: `facilityId` (int?) and `allFacilities` (bool). It drives the scope banner (R6).
- **AccountTotals**: `owed`, `overdue` and `buckets` (AgingBuckets), for the current filter.
- The `cutoff` field is ignored on the customer side. It is always null there.

### PartyAccount (drill-down)

| Field | Type | From |
|---|---|---|
| summary | PartyAccountSummary | `summary` |
| documents | List<OpenDocument> | `documents`, oldest due first, as sent |
| payments | List<ApplicablePayment> | `payments` |

### OpenDocument (open order)

| Field | Type | From | Notes |
|---|---|---|---|
| id | int | `id` | The sale id; link target and apply |
| serial | int? | `serial` | |
| date | DateTime | `date` | |
| dueDate | DateTime? | `due_date` | "—" when null |
| daysPastDue | int | `days_past_due` | 0 when not due |
| bucket | AgingBucket | `bucket` | Enum from the wire values `current`, `1-30`, `31-60`, `61-90`, `90+`; an unknown value maps to `unknown` and is shown raw |
| facilityId | int? | `facility` | |
| facilityCode | String? | `facility_code` | Sucursal and folio prefix |
| salespersonId | int? | `salesperson` | Resolved to a name (R8) |
| salespersonName | String? | — | Filled from `salesperson_name` once mbe-api#363 ships; null until then |
| linked | List<LinkedDocumentRef> | `linked` | `id`, `label` (invoice batch and serial) |
| currency | Currency | `currency` | |
| exchangeRate | Decimal | `exchange_rate` | Not shown |
| total | Decimal | `total` | |
| deductions | Decimal | `deductions` | Refunds and credit notes |
| applied | Decimal | `applied` | |
| balance | Decimal | `balance` | |

Derived: `folio = facilityCode != null && serial != null ? '$facilityCode-$serial' : '#$id'`.

Invariant (server): `total − deductions − applied = balance`, floored at 0 (SC-002).

### ApplicablePayment

| Field | Type | From |
|---|---|---|
| id | int | `id` |
| serial | int? | `serial` |
| date | DateTime | `date` |
| methodCode | int? | `method` (shown with `paymentMethodLabel`) |
| currency | Currency | `currency` |
| amount | Decimal | `amount` |
| unapplied | Decimal | `unapplied` |

### StatementEmailReceipt

| Field | Type | From |
|---|---|---|
| sentAt | DateTime | `sent_at` |
| recipients | List<String> | `to`, as the server normalized it |

## Filter: AccountsFilter

| Field | URL facet | Type | Default (not in the URL) | Shown to |
|---|---|---|---|---|
| sort | `sort` | AccountsSort {owed, overdue, oldest} | owed | everyone |
| overdueOnly | `overdue=1` | bool | false | everyone |
| partyId | `party` | int? | null | customer picker: Read on Customers (R7); a URL value always applies |
| salesAgentId | `agent` | int? | null | administrators, Read on Employees (R8) |
| facilityId | `facility` | int? | null | wide scope only (R6); ignored and dropped for scoped users |

The page index and size come from `ListQuery`. Any filter change resets the page to 0. The badge counts every non-default field, sort included (R5).

Request mapping:
- **Wide scope**: `facility = filter.facilityId` (null = all).
- **Scoped**: `facility = userFacilityId`, always.
- **Paging**: `skip = page × size`, `limit = min(size, 200)`.

## Validation: apply amount (FR-012)

| Rule | Message |
|---|---|
| Empty or not a number | "Escribe un monto." |
| ≤ 0 | "El monto debe ser mayor que cero." |
| More than 2 decimals | "Usa como máximo dos decimales." |
| > order balance | "No puede exceder el saldo del pedido ({balance})." |
| > payment unapplied | "No puede exceder lo que queda del pago ({unapplied})." |

The default is `min(balance, unapplied)`, recomputed when the chosen payment changes, unless the user has edited the amount.

## Validation: statement email (FR-015)

| Rule | Where |
|---|---|
| ≥ 1 recipient after duplicates are removed | Send disabled, plus the line "Elige al menos un destinatario." |
| ≤ 10 recipients | The 11th selection is refused, with "Máximo 10 destinatarios." |
| Each typed address must pass `isPlausibleEmail` (the server's pattern, ≤ 254 characters) | Inline "Correo no válido." |
| Contacts offered only with an address that passes `isPlausibleEmail` | Seeded list |

The request is `{contacts: [contact ids picked], to: [typed addresses picked]}`.

## Action availability

| Action | Where | Shown when |
|---|---|---|
| Open the summary | nav, route | admin, or Read on 18 |
| Facility facet | drawer | admin, or Read on 101 |
| Customer facet | drawer | Read on Customers |
| Agent facet | drawer | admin, or Read on Employees |
| Open an account | summary row | always (the route is under the same gate) |
| Folio link | order row | `orderLinkTargetProvider(id)` gives a target |
| Salesperson name | order row | admin or Read on Employees, else "—" |
| ⊕ Aplicar pago | order row | Update on Customer Payments, and ≥ 1 payment with `currency == order.currency` and `unapplied > 0.01` |
| Open a payment | payment row | Read on Customer Payments |
| Estado de cuenta | account header | Read on 18 (always on this screen) |
| Enviar por correo | account header | Read on 18 (always on this screen) |
| Contacts in the email dialog | email dialog | Read on Customers; otherwise typed addresses only |

Nothing is shown disabled for lack of a right (§IV). The only disabled controls are state, not rights: Send with no recipients, and the apply button while sending.

## State transitions

This feature owns no state machine. One server-side effect is visible after an apply: an order whose balance reaches 0.01 or less is flagged paid and leaves `documents`. A customer with no open order left leaves the summary. Both appear after the refresh in R17.
