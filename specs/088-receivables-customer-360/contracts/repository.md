# Contract: repositories and providers (spec 088)

## Collection performance

`ReceivablesAnalyticsRepository` lives in `lib/features/accounts/domain/repositories/`. Its implementation goes through `AnalyticsApi`.

| Method | Calls | Returns |
|---|---|---|
| `collection(CollectionPeriod, {int? facilityId, int? salesAgentId}, today)` | `POST /analytics/query`: `dso`, `cei`, `due_in_period`, `due_collected`, `credit_sales`; no dimensions; `comparison: previous_period` | `CollectionPerformance` |

**Provider:** `collectionPerformanceProvider(CollectionKey)`, autoDispose. It is keyed on the period, branch and agent only. Paging, sorting and "Solo vencidos" don't ask again.

## Cliente 360

085's `AnalyticsRepository` gains one method; no new repository.

| Method | Calls | Returns |
|---|---|---|
| `customer(Customer360Query)` | `GET /analytics/customers/{id}` (`readCustomerApiV1AnalyticsCustomersCustomerIdGet`) | `Customer360` |

**Providers:**
- `customer360Provider(Customer360Query)`, autoDispose;
- `customer360HeaderProvider(customerId)`: the existing customer read. It isn't built without Customers (2) read.
- **Refunds:** the existing analytics detail provider with kind `refunds`, a customer filter and the period. It isn't built without 22.

## Receivables drill-down

No new repository. `AnalyticsRepository.detail(DetailQuery)` (085) serves kind `receivables`, and its mapper reads the `figures` keys in data-model ReceivableOrderRow.

## Export

`ExportSource` gains `CustomerExportSource(AnalyticsCustomerRequest)`:
- `toRequest(format)` sets `..customer`;
- the file name is `cliente-<code or id>-<start>-<end>.<ext>`.

Cuentas por cobrar exports a `DetailExportSource` of kind `receivables`.

## Errors to localize

| Code | Route | Where it shows |
|---|---|---|
| `resource.not_found` | customer | Cliente 360 shows "Cliente no encontrado" (`ListMessageView`), with the back button |
| `auth.forbidden` | customer, detail | `ErrorBanner` |
| `facility.other_facility` | customer, query, detail | `ErrorBanner` |
| `analytics.period_invalid` | customer | `ErrorBanner` |
| `analytics.before_history` | query (the customer route never sends it: its aging is always today's, and an early range returns zero sales) | the history message |
| `analytics.period_not_month_end` | query (collection) | `ErrorBanner`; not expected, since every `CollectionPeriod` is valid |

All of these are already localized. `specs/058-localized-api-errors/contracts/code-scope.tsv` gains the customer route on the five codes listed for it, and the query route on `analytics.period_not_month_end` if it is missing.

## Fakes and fixtures

- **`test/unit/features/accounts/`:**
  - `fake_receivables_analytics_repository.dart`;
  - fixtures: a period with DSO and CEI, and one with a null DSO.
- **`test/unit/features/analytics/`:**
  - `fake_analytics_repository.dart` gains `customer()`;
  - `customer360_fixtures.dart`: full; without sales; without margin; without collected; a null `last_purchase`; aging rows unordered, with a missing range.
- **`fake_analytics_repository.dart`** gains a receivables detail page with `figures`.
