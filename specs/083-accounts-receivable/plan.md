# Implementation Plan: Accounts Receivable (Cuentas por cobrar)

**Branch**: `083-accounts-receivable` | **Date**: 2026-11-29 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/083-accounts-receivable/spec.md` (mictlanix/mbe-roadmap#78)

## Summary

This adds Cuentas por cobrar to the sales group:

- **Summary**: a server-sorted, paged list of customers with an open credit order. It has totals, five aging buckets, utilization, and facets for sort, overdue, customer, agent and facility. Facility scope follows the caller's rights.
- **Customer account**: a full screen with the customer's figures, open orders and payments to apply. It has a per-order "Aplicar pago", which reuses spec 059's `PaymentEditor.apply`.
- **Statement**: the server PDF in the shared document viewer, and an email dialog. The email dialog is new and shared in `core/` (Clarification Q4).

The summary, account and email routes are in the generated client (`AccountsReceivableApi`). The statement PDF route is typed wrong in the OpenAPI: mbe-api declares it as JSON. It's fetched as raw bytes until mbe-api fixes the declaration (R13, mbe-api#364).

Planning changed two requirements. Both come from the Customers-read rule (spec Clarifications, planning):
- **FR-005**: the customer facet needs Read on Customers (R7).
- **FR-015**: the email dialog's contacts need Read on Customers (R15).

## Technical Context

**Language/Version**: Dart 3 / Flutter (stable channel pinned by the repo)

**Primary Dependencies**: flutter_riverpod + riverpod_generator, go_router, freezed, dio, the generated `mbe_api_client` (built_value), decimal, intl / flutter_localizations

**Storage**: N/A (online-only, §VII)

**Testing**:
- `flutter test`: unit tests, and widget tests with mocktail mocks.
- A live repository test in `test/integration/`, run with `--dart-define-from-file=.env.settings --dart-define-from-file=.env`. Writes are gated by `MBE_WRITE=true`.
- A macOS device walkthrough in `integration_test/`.

**Target Platform**: Desktop (macOS) and web. The Expanded tier comes first, with Compact layouts drawn (§VI).

**Project Type**: Flutter client app (one project)

**Performance Goals**:
- **Summary**: one request per page, with totals and scope in the same response.
- **Account**: one request, plus one cached `getById` per visible order for the folio link (R10) and one cached employee read per distinct salesperson (R8).
- **Statement**: one request per open.

**Constraints**:
- UI text in Spanish, built from codes (§III).
- Money as `Decimal`, never `double`, and never recomputed (FR-018).
- Rights mirrored with `can(18 / 101 / Customers / Employees / CustomerPayments, …)` (§IV).
- The scoped user's facility is always sent explicitly (R6).

**Scale/Scope**:
- 2 new screens (summary, account), 1 new feature dialog (apply to order), and 1 new shared dialog (email recipients).
- 1 nav destination, 1 new `DocumentKind`.
- 3 repository methods over 3 endpoints, plus the raw statement fetch.
- 4 email codes flipped to IN, and 1 new resource label.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result | How |
|---|---|---|
| **I. Feature-first layers** | Pass (couplings recorded) | **New feature** `lib/features/accounts/` with `domain/`, `data/` and `presentation/receivables/`. The shared domain is for #80 too (R1). **New core** `lib/core/email/` (R15). **New cross-feature imports**, all of shipped, tested code: accounts → sales (`paymentEditorProvider`, `orderLinkTargetProvider`, `PaymentAmountField`); accounts → catalog (`customerRepositoryProvider`, `employeeRepositoryProvider`, `employeeDisplayNameProvider`, `facilityRepositoryProvider`, the list-item types). Recorded in Complexity Tracking. |
| **II. Riverpod** | Pass | **Summary**: a `@riverpod` autoDispose controller keyed by the filter and page. **Account**: an autoDispose family. **Writes**: in a `keepAlive` `receivablesActionsProvider` that wraps 059's `PaymentEditor` and adds two invalidations (R11, R17). **Email**: an autoDispose controller per dialog instance. |
| **III. Contract-driven API** | Pass (one documented workaround) | **Calls**: the generated `AccountsReceivableApi` for list, account and email. **Statement**: raw `Dio` bytes, because the generated method is typed `JsonObject` from a server declaration gap (R13). mbe-api#364 is filed, and the call switches to the generated method after regeneration. **Errors**: 4 email codes and 1 resource label, with `es` and `en` ([contracts/error-messages.md](contracts/error-messages.md)), and `code-scope.tsv` updated (238 → 242). **Client checks**: they mirror the server's (apply caps, recipients 1–10, address pattern). |
| **IV. Deny-by-default RBAC** | Pass | **Gates**: the route and nav are gated by Read 18. **Facets**: the facility facet needs admin or Read 101, the customer facet Read on Customers, and the agent facet admin or Read on Employees. **Actions**: ⊕ needs Update on Customer Payments, and payment links need Read on Customer Payments. **Names and links**: salesperson names need Employees read, folio links need Sales Orders or POS read (R10), and email contacts need Customers read. Each is absent without its right ([data-model.md](data-model.md#action-availability)). **Facility**: it mirrors the server's 18/101 rule and reads `scope` back (R6). |
| **V. Material 3 / formatting** | Pass | **Shared components**: `CatalogFilterBar`, `showCatalogFilterSheet`, `DataTableView`, `CatalogPagination`, `CatalogListStateView`, `FactStripRow` + `CompactField` (totals and the account header, wireframe OQ2), `InfoBanner`, `ErrorBanner`, `FormErrorBanner`, `InlineErrorText`, `ResponsiveDialog`, `CatalogEntityPicker`, `PaymentAmountField`, and `DocumentActions.preview`. **Formatting**: money, dates and percent (`display.percent`, rendering `112.00 %`) go through `formattersProvider`. No widget imports `intl` (`formatting_guard_test.dart`). **Largest text**: checked by quickstart step 12. |
| **VI. List and record surface** | Pass | **Summary**: a filter row with no search (the endpoint has none), the scope and totals bands, a table and pagination. Every facet and the sort are in the drawer (R5). **Account**: a full screen, because it owns two collections and needs a URL (R3). **Rows**: no Edit icon and no View toggle (document reading). Order rows carry one direct ⊕. **AppBar**: no actions; the statement actions sit in the header's `FactStripRow.trailing`. **Never truncated**: money, folio, balance and status. **Measured band**: none new, because the header reuses the measured `FactStripRow`. |
| **VII. Online-only** | Pass | Nothing is cached beyond provider lifetimes. The statement is server-rendered. |

**Post-design re-check (after Phase 1)**: Pass.
- **One shared module is added**, `core/email/`, as Clarification Q4 decided. It temporarily duplicates `RecipientChip` and `isPlausibleEmail` from `sales/`, because core can't import sales (§I). mbe-ui#322 removes the duplication.
- **Two shared document files change**: a new `DocumentKind` and one raw-bytes branch.
- **No shared widget changes.** `DataTableView`, `DocumentPreviewDialog` and `FactStripRow` are used as they are (R5, R14).

## Project Structure

### Documentation (this feature)

```text
specs/083-accounts-receivable/
├── plan.md              # This file
├── research.md          # Phase 0: decisions R1–R18
├── data-model.md        # Phase 1: entities, filter, validation, action availability
├── quickstart.md        # Phase 1: validation walkthrough (step 0: receivables data; scoped seed account)
├── wireframes.md        # Drawn before the plan; open questions resolved below
├── contracts/
│   ├── ui-contract.md       # routes, nav, screens, dialogs, keys, changed shared code
│   ├── repository.md        # ReceivablesRepository ↔ endpoints, statement path, providers, core/email
│   └── error-messages.md    # 4 email codes, the receivable resource, screen-side texts
└── tasks.md             # Phase 2 (/speckit-tasks)
```

### Source Code (repository root)

```text
lib/features/accounts/
├── domain/
│   ├── entities/party_account.dart                  # AgingBuckets, AgingBucket, PartyAccountSummary, AccountScope, AccountTotals, ReceivablesPage, PartyAccount, OpenDocument, LinkedDocumentRef, ApplicablePayment, StatementEmailReceipt
│   ├── accounts_filter.dart                         # AccountsFilter, AccountsSort, facets ↔ URL (R4)
│   ├── apply_amount_rules.dart                      # default + validation (data-model)
│   └── repositories/receivables_repository.dart
├── data/
│   ├── party_account_mapper.dart                    # generated → domain (shared with #80)
│   └── receivables_repository_impl.dart             # receivablesRepositoryProvider
└── presentation/receivables/
    ├── receivables_paths.dart
    ├── accounts_scope.dart                          # accountsScopeProvider (R6)
    ├── receivables_summary_screen.dart
    ├── receivables_summary_controller.dart
    ├── receivables_filter_sheet.dart                # sort + facets by rights
    ├── receivables_totals_strip.dart                # FactStripRow of totals
    ├── utilization_cell.dart                        # Sin límite / % / ⚠ + tooltip
    ├── receivable_account_screen.dart
    ├── receivable_account_provider.dart
    ├── receivable_account_header.dart               # three FactStripRows + actions + scope note
    ├── open_orders_table.dart                       # folio link, salesperson name, ⊕
    ├── applicable_payments_table.dart
    ├── order_salesperson_name.dart                  # R8 gate
    ├── apply_payment_to_order_dialog.dart
    ├── receivables_actions.dart                     # apply → PaymentEditor + invalidations
    └── statement_email.dart                         # opens the core dialog with contacts and the send callback

lib/core/email/recipients.dart, email_recipients_controller.dart, email_recipients_dialog.dart   # R15
lib/core/documents/domain/document_kind.dart             # + customerStatement
lib/core/documents/data/document_source_impl.dart        # raw-bytes branch (R13)
lib/app/router/app_router.dart                           # branch 44, account route, _routeGate clause
lib/core/navigation/nav_destinations.dart                # NavBranch.accountsReceivable = 44 in 'sales', after refunds
lib/core/errors/localize_problem.dart                    # 4 email codes, receivable resource label + gender
lib/l10n/app_es.arb, app_en.arb                          # screen strings + error messages
specs/058-localized-api-errors/contracts/code-scope.tsv  # 4 rows OUT → IN, 1 resource row
tool/seed_test_accounts.py                               # qa083receivables (quickstart)

test/unit/features/accounts/        # mapper, filter ↔ URL, controllers, scope, availability, apply rules, actions (receivables_fixtures.dart)
test/widget/features/accounts/      # summary states, drawer by rights, account states, apply dialog, utilization cell, large text, compact tier
test/unit/core/email, test/widget/core/email      # recipients controller and dialog
test/unit/core/documents             # customerStatement bytes path, non-PDF refusal
test/unit/core/navigation, test/unit/app/router, test/unit/core/errors/catalog_coverage_test.dart
test/integration/accounts_receivable_live_test.dart
integration_test/accounts_receivable_quickstart_test.dart
```

**Structure Decision**: a new feature folder, `lib/features/accounts/` (R1). Its domain and data are written to serve both receivables and payables, and accounts payable (#80) adds `presentation/payables/`. Routes go under `/sales/receivables`, and branch index 44 is appended after 082's 43.

## Phase 0 and Phase 1 outputs

- [research.md](research.md): decisions R1–R18:
  - folder, placement, surface;
  - summary query, sort control, facility scope, customer and agent facets, salesperson names;
  - order columns and link, apply and its refusals;
  - statement fetch and scope note, the shared email dialog;
  - money, refresh, tests.
- [data-model.md](data-model.md): entities, filter, validation, action availability, state transitions.
- [contracts/](contracts/): UI, repository, error messages.
- [quickstart.md](quickstart.md): a step-0 data check, the scoped seed account, commands and the 12-step walkthrough.

**Wireframe open questions settled here** (1, 4, 5, 6 and 8 were settled at clarify):
- **2**: `FactStripRow` + `CompactField` with an empty trailing slot. No new widget.
- **3**: an "Ordenar por" radio group in the drawer (R5).
- **7**: the scope note sits in the account banner and the email dialog, and the preview dialog is unchanged (R14).

**Found while planning:**
- The account route takes no `facility`, so wide users see every facility there (R6).
- `utilization` is a ratio (R16).
- `facility.other_facility` names `resource: 'receivable'`, which needs a label.

## External dependencies

- **Blocking**: none.
- **mbe-api#364** (filed 2026-11-29): the statement routes (`/accounts-receivable/{id}/statement` and `/accounts-payable/{id}/statement`) lack `response_class=Response, responses=rendering.PDF_RESPONSE`, so the client types them `JsonObject` (R13). Until it's fixed, the PDF is fetched as raw bytes.
- **mbe-api#363** (filed at clarify): `salesperson_name` on open documents. Until then, the employee lookup fills in (R8).
- **Dev tenant**: it needs open credit orders and a payment with credit (quickstart step 0), plus the `qa083receivables` seed account.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| §VI row rules read as catalog-only. Summary and account rows have no Edit icon or View toggle, and order rows carry one ⊕. | A receivable is a server-computed view, not a record. Nothing on it is edited. This is the document reading recorded in specs 056–082. | An Edit icon and View toggle would open a form with nothing to change. |
| §I: accounts imports sales (`paymentEditorProvider`, `orderLinkTargetProvider`, `PaymentAmountField`) and catalog (customer, employee and facility repositories and display-name providers). | Applying is 059's write and refresh, the order-link rule is 054/059's, and the pickers are the catalogs'. | **Copies** drift from tested rules (the order origin fallback, the payment invalidations). **Moving them to `core/`** relocates shipped code for one new consumer. |
| §VI "a filter row, a list, and pagination": the summary adds a scope banner and a totals strip between the filter row and the table. | The totals are what collections reads first (FR-004), and the scope tells a scoped user what they're seeing (FR-002). Both are read-only, not forms. Pedidos already shows a scope banner there. | Putting the totals in a footer row of the table hides them on a long page. Moving them to another screen splits one view in two. |
| `core/email/` duplicates `RecipientChip` and `isPlausibleEmail` from `sales/` until mbe-ui#322. | Core can't import sales (§I), and Clarification Q4 kept the quote and PO dialogs out of this change. | Moving them now would touch two shipped dialogs and their tests, which Q4 rejected. |
| §III: the statement PDF is fetched with raw `Dio`, not the generated method. | The server declares the route as JSON, so the generated method would parse PDF bytes as JSON and fail. | Hand-patching the generated client is lost on regeneration. Waiting on mbe-api would block US4 for a one-line upstream fix. |
