---
description: "Task list for 083-accounts-receivable"
---

# Tasks: Accounts Receivable (Cuentas por cobrar)

**Input**: Design documents from `specs/083-accounts-receivable/`

**Prerequisites**: plan.md, spec.md (with its Clarifications), research.md (R1–R18), data-model.md, contracts/ui-contract.md, contracts/repository.md, contracts/error-messages.md, quickstart.md, wireframes.md

**Tests**: The spec doesn't ask for a test suite as such, but the constitution's quality gates require tests. Test tasks sit inside each story, after the code they cover.

**Organization**: Grouped by user story (US1–US4, spec.md). US1 (summary) and US2 (customer account) are both P1 and together are the MVP. US3 (apply a payment) and US4 (statement) are P2. Phase 2 holds what two or more stories share.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallelizable (different files, no dependency on an incomplete task)
- **[Story]**: US1 summary · US2 account · US3 apply · US4 statement

## Cross-story notes

- **Shared files.** Do these sequentially, not in parallel:
  - `lib/features/accounts/presentation/receivables/open_orders_table.dart`: T019 (US2) creates it with the ⊕ slot as a nullable callback. T024 (US3) passes the callback.
  - `lib/features/accounts/presentation/receivables/receivable_account_screen.dart`: T020 (US2) creates it. T024 (US3) adds the apply flow, and T030 (US4) wires the statement buttons. Every control is a nullable callback or a collection-`if`, so an absent right means the control is not in the tree.
  - `lib/features/accounts/presentation/receivables/receivable_account_header.dart`: T017 (US2) creates it with a `trailing` slot for the statement buttons. T030 fills the slot.
  - `lib/app/router/app_router.dart` and `lib/core/navigation/nav_destinations.dart`: T014 (US1) adds the branch and the summary route. T020 (US2) adds the account route and the gate clause. Nothing else touches them.
  - `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`: T003 adds every key once. If a later task needs another, add it there and run `flutter gen-l10n`. Never hand-edit `lib/l10n/app_localizations*.dart`.
- **Generated code.** After editing a freezed or `@riverpod` file, run `dart run build_runner build --delete-conflicting-outputs` at the repo root. Never run two build_runner processes at once, so tasks that both need it are not marked [P] against each other. Never pass `--build-filter`. If the run drifts unrelated freezed files (doc-only changes), revert them. No client regeneration is needed: `AccountsReceivableApi` already has every operation this spec calls.
- **Formatting.** Format only the files you changed (`dart format <files>`). Never `dart format .`, and never format `lib/generated/`.
- **Money, amounts and dates** go through `formattersProvider` (constitution §V). No `NumberFormat` for money, no `toStringAsFixed`. Amounts are `Decimal`, never `double`; the wire carries them as strings. The UI never adds or subtracts server figures (FR-018).
- **Spacing tokens, not literals** (`Theme.of(context).spacing`). No automated guard catches a literal, so check it in review.
- **Never match or show server prose** (§III). Show refusals through `AppError.localizedMessage` / `ErrorBanner` / `FormErrorBanner`, which build the text from the error's `code`.
- **Rights.** Every control follows the action-availability table in data-model.md. A missing right means the control is absent, never disabled. The only disabled controls are state: Send with no recipients, and the apply button while sending. System-object codes to cite in a comment where a route, nav entry or control is gated: AccountsReceivable = 18, SearchCreditsFromAllStores = 101, CustomerPayments (update) for apply, Customers and Employees (read) for the facets and the contacts.
- **Row icons (§VI document reading).** Summary rows have no icons, and no Edit or View toggle. Only an open-order row carries one icon (⊕). See Complexity Tracking in plan.md.
- **Simplifications.** Any shortcut carries a comment `// simplified: <ceiling>, <what to do when it binds>`. The ones this plan records: `core/email/` duplicates `RecipientChip` and `isPlausibleEmail` from `sales/` until mbe-ui#322 (R15); the statement PDF is fetched as raw bytes until mbe-api declares it as a PDF (R13); the account isn't narrowed to one facility (R6).
- **Precedents to mirror** (read each file's API before copying):
  - Payments: `lib/features/sales/presentation/payments/` (`payment_editor_controller.dart`, `payment_link_providers.dart`, `apply_payment_dialog.dart`, `payments_list_screen.dart`), and `lib/features/sales/presentation/payment/payment_amount_field.dart`.
  - Email: `lib/features/purchases/presentation/orders/purchase_order_email_controller.dart` and `purchase_order_email_dialog.dart`, and `lib/features/sales/presentation/quotes/quote_email_controller.dart`.
  - Lists and facets: `lib/features/sales/presentation/orders/sales_orders_list_screen.dart` (the salesperson and facility pickers, `ListQuery`), and `lib/core/navigation/list_query.dart`.
  - Documents: `lib/core/documents/` (`document_kind.dart`, `document_source_impl.dart`, `document_actions.dart`).
  - Headers: `lib/core/widgets/fact_strip_row.dart` and `lib/features/purchases/presentation/orders/order_payments_section.dart` (a `FactStripRow` of `CompactField`s).
  - Tests: `test/widget/features/purchases/supplier_payments_harness.dart` and `purchases_harness.dart` (the harness shape), and `test/unit/features/purchases/` fixtures.
- **Test-run traps**: never run the whole suite with the `.env` defines (they flip tests that expect no credentials). Run live and device tests with `--dart-define-from-file=.env.settings --dart-define-from-file=.env` on their own. Device tests need `caffeinate -dims`.

---

## Phase 1: Setup

**Purpose**: a known-good baseline, test data and the scoped account.

- [X] T001 Run `flutter analyze` and the existing tests this feature touches: `test/unit/core/errors/catalog_coverage_test.dart`, `test/unit/core/errors/resource_noun_test.dart`, `test/unit/app/router/app_router_test.dart`, `test/unit/core/navigation/nav_destinations_test.dart`, `test/unit/core/documents/`, `test/widget/features/sales/apply_payment_dialog_test.dart`, `test/widget/features/sales/payment_detail_screen_test.dart` and `test/unit/core/formatting_guard_test.dart`. Record any failure that predates this feature, so it isn't blamed on the new code. Write the result (date, counts) as a **Result** line under this task. **Result (2026-11-29):** analyze clean, 533 touched tests pass, no failure predates this feature.
- [X] T002 Quickstart step 0 and the scoped account. In `tool/seed_test_accounts.py`, add `('MBE_QA083', 'qa083receivables', {ACCOUNTS_RECEIVABLE: READ, CUSTOMER_PAYMENTS: READ | UPDATE}, True)` (with the `ACCOUNTS_RECEIVABLE` constant at 18), run it, and add the `MBE_QA083_*` pair to `.env` (never commit `.env`). Then, as admin, read `GET /api/v1/accounts-receivable?limit=5` on the dev tenant through the app or `test/integration/` tooling, and record `total`. If it is 0, note what Pedidos and `tool/seed_payment_fixtures.py` must create (a past-due credit order for a customer with a limit and one without, plus an MXN payment with credit). Don't probe credentials by hand. Write the result (date, `total`, the customers found) as a **Result** line under this task. If no open credit order exists, the live and device steps that need one can only be covered by unit and widget tests: ask the user whether to create fixtures. **Result (2026-11-29):** the `qa083receivables` entry is in `tool/seed_test_accounts.py` and `test/integration/TEST_ACCOUNTS.md`, and the account was created and verified on the test tenant (2 grants, facility 51). The tests' `API_BASE_URL` is in `.env.settings` (the shared test server), but the seed script reads only `.env` and so defaults to `127.0.0.1:8000`, whose local server answers every login with 500. It was run with the `.env.settings` URL supplied, unchanged otherwise. That pre-existing quirk is noted, not fixed. Step 0: `GET /accounts-receivable` lists **136** customers with open credit orders (all of them overdue); the first has 17 open orders, all in pesos, and no payment to apply.

---

## Phase 2: Foundational (blocks all user stories)

**Purpose**: strings, errors, domain, repository and filter that every story uses.

- [X] T003 [P] Add every screen string, the four email error messages and the `receivable` resource label to `lib/l10n/app_es.arb` and `lib/l10n/app_en.arb`, from the tables in [contracts/error-messages.md](contracts/error-messages.md) (error keys `apiErrorEmailNoRecipients`, `apiErrorEmailTooManyRecipients` (param `max`), `apiErrorEmailContactNotOfParty`, `apiErrorEmailContactNoAddress`; resource keys `apiResourceReceivable` (count) and `apiResourceGenderReceivable` = feminine; screen keys `receivablesScopeAll`, `receivablesScopeFacility`, `receivablesScopeNoteScoped`, `receivablesEmpty`, `receivablesFilteredEmpty`, `receivablesNoOpenOrders`, `receivablesNoPayments`, `receivablesNoLimit`, `receivablesOverLimit`, `statementEmailNoContacts`, `statementEmailContactsUnavailable`, `statementEmailSent`), the apply validation texts in [data-model.md](data-model.md#validation-apply-amount-fr-012), and the labels the screens in [contracts/ui-contract.md](contracts/ui-contract.md) name (nav "Cuentas por cobrar", column headers, "Ordenar por" and its three options, "Solo vencidos", "Aplicar pago", "Estado de cuenta", "Enviar por correo", "Más detalles", the dialog titles and buttons). Run `flutter gen-l10n`. Spanish text is the source of truth, and the English text mirrors it.
- [X] T004 [P] Create `lib/features/accounts/domain/entities/party_account.dart` with the freezed entities from [data-model.md](data-model.md): `AgingBuckets`, the `AgingBucket` enum (with `unknown`), `PartyAccountSummary` (with `overLimit`), `AccountScope`, `AccountTotals`, `ReceivablesPage`, `PartyAccount`, `OpenDocument` (with `folio`), `LinkedDocumentRef`, `ApplicablePayment` and `StatementEmailReceipt`. Money is `Decimal`. Run build_runner.
- [X] T005 Create `lib/features/accounts/domain/accounts_filter.dart`: freezed `AccountsFilter`, the `AccountsSort` enum (owed, overdue, oldest), and the round trip with `ListQuery` facets (`sort`, `overdue=1`, `party`, `agent`, `facility`), where defaults are never written to the URL. Add `badgeCount` (every non-default field, sort included), and an `activeFilters` description used by the filtered-empty state. Run build_runner. Unit-test the URL round trip, the defaults, the badge count, and that a page reset happens on any change, in `test/unit/features/accounts/accounts_filter_test.dart`.
- [X] T006 Localize the new codes. In `lib/core/errors/localize_problem.dart`, add the four email codes (`emailPeriodNoRecipients`, `emailPeriodTooManyRecipients`, `emailPeriodContactNotOfParty`, `emailPeriodContactNoAddress`) to `localizedErrorCodes` and to the `localizeProblem` switch, and the `receivable` resource to both resource tables (noun and gender). In `specs/058-localized-api-errors/contracts/code-scope.tsv`, flip the four email rows from `OUT` to `IN` with the example route `POST /accounts-receivable/{}/statement/email` and the note `reachable from 1 UI route(s)`, and add the row `resource	receivable		facility.other_facility	IN	GET /accounts-receivable`. In `test/unit/core/errors/catalog_coverage_test.dart`, change `expect(checked, 238)` to 242, and add `email.too_many_recipients` to `needParams` (its message shows `max`). The two contact codes carry `contact_id`, but their messages don't show it, so they're fixed sentences. Extend `test/unit/core/errors/resource_noun_test.dart` for `receivable`. Needs T003.
- [X] T007 Create the repository: `lib/features/accounts/domain/repositories/receivables_repository.dart` (`list`, `account`, `emailStatement`, as in [contracts/repository.md](contracts/repository.md)), `lib/features/accounts/data/party_account_mapper.dart` (generated models → T004's entities: parse strings to `Decimal`, map the bucket wire keys `current`, `1-30`, `31-60`, `61-90`, `90+`, keep `utilization` as a ratio, map an unknown bucket to `AgingBucket.unknown`) and `lib/features/accounts/data/receivables_repository_impl.dart` with `receivablesRepositoryProvider`. `overdue: true` is sent only when set, `limit` is clamped to 200, and `DioException` goes through the shared `AppError` mapper. Needs T004.
- [X] T008 [P] Unit-test the mapper and repository in `test/unit/features/accounts/receivables_repository_test.dart`, with shared fixtures in `test/unit/features/accounts/receivables_fixtures.dart` (a summary page, an account with orders in two currencies and a payment, a no-limit customer, an over-limit customer, a negative net, an unknown bucket). Check that the five buckets map from their wire keys, that nullables stay null, that `overdue` is omitted when off, that `limit` is clamped, and that a 403 `facility.other_facility` surfaces as an `AppError` with its code. Needs T007.

**Checkpoint**: domain, repository, filter, strings and error mapping are done. Stories can start.

---

## Phase 3: User Story 1 - See who owes what, and how late (P1)

**Goal**: the Cuentas por cobrar summary with totals, buckets, utilization, sort and facets, scoped by rights.

**Independent Test**: with seeded credit orders at known due dates, open the screen: each row's buckets add up to its Adeudo, the totals equal the sum of the rows, and "Solo vencidos" leaves only rows with Vencido above 0.01.

- [X] T009 [P] [US1] Create `lib/features/accounts/presentation/receivables/accounts_scope.dart`: a sealed `AccountsScope` (`wide`, or `scoped(facilityId)`) and `accountsScopeProvider`, from `access.isAdministrator || access.can(SystemObject.searchCreditsFromAllStores, AccessRight.read)` and `userFacilityIdProvider` (R6). A scoped user with no facility id is an error state, as in the other lists. Unit-test every combination in `test/unit/features/accounts/accounts_scope_test.dart`.
- [X] T010 [US1] Create `lib/features/accounts/presentation/receivables/receivables_paths.dart` (`receivablesPath`, `receivableAccountPath(id)`) and `receivables_summary_controller.dart`: a `@riverpod` autoDispose controller keyed by `AccountsFilter` and page, holding a `ReceivablesPage`. A scoped user's request always carries their own facility, and a wide user's carries the filter's. A 403 `facility.other_facility` drops the facility facet and reloads once, keeping the banner (R6). Run build_runner. Unit-test the request mapping for each scope, page-to-skip, the 403 fallback, and that a filter change resets the page, in `test/unit/features/accounts/receivables_summary_controller_test.dart`. Needs T005, T007, T009.
- [X] T011 [P] [US1] Create `lib/features/accounts/presentation/receivables/utilization_cell.dart` ("Sin límite" when null, otherwise `ref.watch(formattersProvider).display.percent(utilization.toString())`, which renders `112.00 %` (never `intl` or `NumberFormat` in the widget, §V), ⚠ in the error tone above 100% with the `receivablesOverLimit` semantics label, and the available credit as the tooltip) and `receivables_totals_strip.dart` (a `FactStripRow` of seven `CompactField`s with an empty trailing slot, keys per [contracts/ui-contract.md](contracts/ui-contract.md)). Widget-test both in `test/widget/features/accounts/utilization_cell_test.dart` and `receivables_totals_strip_test.dart`, including a ratio of exactly 1.00 (not over), 1.12 (over, shown as `112.00 %`), null and 0 (no limit), and that the Uso column fits `⚠ 112.00 %` without truncating.
- [X] T012 [US1] Create `lib/features/accounts/presentation/receivables/receivables_filter_sheet.dart` for `showCatalogFilterSheet`: the "Ordenar por" radio group, "Solo vencidos", the customer picker (`CatalogEntityPicker<CustomerListItem>`, only with Read on Customers), the agent picker (`CatalogEntityPicker<EmployeeListItem>` with `salesPerson: true`, only for administrators or Read on Employees) and the facility picker (wide scope only). Keys per the contract. "Limpiar" resets everything. Widget-test the drawer for admin, scoped without Customers or Employees read, and a user with each right alone, and that every change resets the page to 0, in `test/widget/features/accounts/receivables_filter_sheet_test.dart`. Needs T005, T009.
- [X] T013 [US1] Create `lib/features/accounts/presentation/receivables/receivables_summary_screen.dart`: `CatalogFilterBar` with no search and the badged filters button, the scope `InfoBanner` from the response's `scope`, the totals strip, a `DataTableView` with the 11 columns of FR-004 (money right-aligned and never truncated, customer and agent truncating with a tooltip), `CatalogPagination`, and `CatalogListStateView` for loading, empty, filtered-empty (with "Limpiar filtros") and error (with "Reintentar"). A row click pushes `receivableAccountPath`. At the compact tier, two-line tiles as in the wireframe. Widget-test in `test/widget/features/accounts/receivables_summary_screen_test.dart`: populated (admin), scoped (no facility facet), empty (totals hidden), filtered-empty, error and retry, the 403 banner, a row click, a negative net, a no-limit row, an over-limit row, and the compact tile. Needs T010–T012.
- [X] T014 [US1] Wire the destination. In `lib/core/navigation/nav_destinations.dart`, add `NavBranch.accountsReceivable = 44` and a `NavDestination(id: 'receivables', …)` after `refunds`, gated on `PrivilegeGate(SystemObject.accountsReceivable, AccessRight.read)`. In `lib/app/router/app_router.dart`, append a `StatefulShellBranch` at `/sales/receivables` with `ReceivablesSummaryScreen(query: ListQuery.fromUri(state.uri))`, and add the `/sales/receivables` clause to `_routeGate`. Cite SystemObject 18 in a comment. Extend `test/unit/core/navigation/nav_destinations_test.dart` and `test/unit/app/router/app_router_test.dart` (the entry is absent and the route redirects for a user without Read on 18). Needs T013.

**Checkpoint**: US1 works on its own. Run quickstart steps 1–4 as admin, and step 4 as `qa083receivables`.

---

## Phase 4: User Story 2 - Drill into one customer's open orders and payments (P1)

**Goal**: the customer account with its header, open orders and payments to apply.

**Independent Test**: open a seeded customer with three open orders and one payment with credit: orders are oldest due first, each order's total less deductions less applied equals its balance, the balances add up to the header's Adeudo, and the payment's Por aplicar matches its view in Pagos.

- [X] T015 [P] [US2] Create `lib/features/accounts/presentation/receivables/order_salesperson_name.dart`: `orderSalespersonNameProvider` (family by employee id) that returns `employeeDisplayNameProvider(id)` only when the user is an administrator or has Read on Employees, and null otherwise, and a small widget that shows the name or "—" (R8, FR-007a). When `OpenDocument.salespersonName` is set (after mbe-api#363), it is used first. Unit-test the gate (no request without the right), a deleted employee, and the server-name-first order in `test/unit/features/accounts/order_salesperson_name_test.dart`.
- [X] T016 [US2] Create `lib/features/accounts/presentation/receivables/receivable_account_provider.dart`: `receivableAccountProvider` (autoDispose family by customer id). Run build_runner. Unit-test the load and error mapping (404 as not found, 403) in `test/unit/features/accounts/receivable_account_provider_test.dart`. Needs T007.
- [X] T017 [P] [US2] Create `lib/features/accounts/presentation/receivables/receivable_account_header.dart`: three `FactStripRow`s per [contracts/ui-contract.md](contracts/ui-contract.md) (the third has a `trailing` slot for the statement buttons, left empty here), the scope `InfoBanner` (the `receivablesScopeNoteScoped` text for scoped users, "Todas las sucursales" for wide ones), and, at the compact tier, the "Más detalles" disclosure. Negative net shows as negative, and a no-limit customer shows "Sin límite". Widget-test in `test/widget/features/accounts/receivable_account_header_test.dart`.
- [X] T018 [P] [US2] Create `lib/features/accounts/presentation/receivables/applicable_payments_table.dart`: a `DataTableView` of the account's payments (Pago `#id`, Fecha, Método via `paymentMethodLabel`, Moneda, Monto, Por aplicar). A row click opens `/sales/payments/:id`, only with Read on Customer Payments, and the empty state is `receivablesNoPayments`. Widget-test in `test/widget/features/accounts/applicable_payments_table_test.dart`.
- [X] T019 [US2] Create `lib/features/accounts/presentation/receivables/open_orders_table.dart`: a `DataTableView` with the columns in [contracts/ui-contract.md](contracts/ui-contract.md) (Folio as a `TextButton` through `orderLinkTargetProvider` or plain text, Fecha, Vence, Días with the bucket, Sucursal, Vendedor via T015, Facturas truncating with a tooltip, Total, Deducciones, Aplicado and Saldo never truncated, and a currency suffix when not MXN). The ⊕ is an `IconButton` shown only when a nullable `onApply` callback is passed. At the compact tier, two-line tiles. Widget-test in `test/widget/features/accounts/open_orders_table_test.dart`: link vs plain folio, "—" salesperson, a missing due date, an unknown bucket shown raw, and that no ⊕ renders without the callback. Needs T015.
- [X] T020 [US2] Create `lib/features/accounts/presentation/receivables/receivable_account_screen.dart`: an AppBar with the customer name and no actions, the header, the open orders and the payments, with `CatalogListStateView` for loading, 404 ("Cliente no encontrado" with "Volver a Cuentas por cobrar"), error ("Reintentar") and the 403 banner, and the "nothing open" state of the wireframe (statement buttons stay). Add the top-level route `/sales/receivables/:customerId` in `lib/app/router/app_router.dart`, and check that T014's `/sales/receivables` prefix clause in `_routeGate` already covers it (research R2). Extend it only if it matches the exact path. Widget-test in `test/widget/features/accounts/receivable_account_screen_test.dart`: populated (admin), scoped, nothing open, 404, error, 403, a deep link, and the compact tier. Extend `app_router_test.dart` for the gate. Needs T013, T014, T016–T019.

**Checkpoint**: US1 + US2 are the MVP. Run quickstart steps 1–5, 10 and 11.

---

## Phase 5: User Story 3 - Apply a payment to an open order (P2)

**Goal**: "Aplicar pago" on an order row, with the summary and account refreshing after it.

**Independent Test**: apply part of a payment's credit to an order: the order's Saldo, the customer's figures, the summary totals and the payment's Por aplicar all move by that amount, and an order brought to 0.01 or less leaves the list.

- [X] T021 [P] [US3] Create `lib/features/accounts/domain/apply_amount_rules.dart`: `defaultApplyAmount(balance, unapplied)` (the smaller of the two) and `validateApplyAmount(text, balance, unapplied)` returning a typed error (`empty`, `notPositive`, `tooManyDecimals`, `aboveBalance`, `aboveUnapplied`), compared at 2 decimals with `Decimal`. Unit-test every rule and the boundaries (equal to either cap, 0.00, 0.001, a comma-formatted input) in `test/unit/features/accounts/apply_amount_rules_test.dart`.
- [X] T022 [US3] Create `lib/features/accounts/presentation/receivables/receivables_actions.dart`: a `@Riverpod(keepAlive: true)` `receivablesActionsProvider` with `apply({paymentId, saleId, customerId, amount})` that calls `paymentEditorProvider.notifier.apply` (spec 059), then invalidates `receivablesSummaryControllerProvider` and `receivableAccountProvider(customerId)`, and returns the `AppError?` (R11). It also invalidates on a refusal, because a refusal means the screen was out of date. Run build_runner. Unit-test success, refusal and both invalidations in `test/unit/features/accounts/receivables_actions_test.dart`.
- [X] T023 [US3] Create `lib/features/accounts/presentation/receivables/apply_payment_to_order_dialog.dart` (`showApplyPaymentToOrderDialog`): a `ResponsiveDialog` titled "Aplicar pago a {folio}", the order balance line, one radio per payment with `currency == order.currency` and `unapplied > 0.01`, `PaymentAmountField` defaulting to T021's default and following the chosen payment until the user edits it, `InlineErrorText` for the validation, and a `FilledButton` disabled while sending. It returns success or the `AppError`. Widget-test in `test/widget/features/accounts/apply_payment_to_order_dialog_test.dart`: the default, following the payment, each validation text, a double tap sending once, and a refusal. Needs T021, T022.
- [X] T024 [US3] In `receivable_account_screen.dart`, pass `onApply` to the open-orders table only when `can(SystemObject.customerPayments, AccessRight.update)` and the account has at least one payment matching that order's currency with `unapplied > 0.01`. On success show "Pago aplicado". On a refusal show the localized text in an `ErrorBanner`, with the account already reloaded. Widget-test in `test/widget/features/accounts/receivable_account_apply_test.dart`: ⊕ absent without Update, ⊕ absent with no matching payment, ⊕ absent for another currency, success refreshing the account, an order leaving the list at a zero balance, and a refusal (`payment.exceeds_unapplied`) showing the Spanish message. Needs T020, T023.

**Checkpoint**: US3 works. Run quickstart steps 6 and 7.

---

## Phase 6: User Story 4 - Print or email the customer's statement (P2)

**Goal**: "Estado de cuenta" in the shared viewer, and "Enviar por correo" through a shared recipients dialog.

**Independent Test**: open a customer's statement and check that its owed, overdue, credit and net match the header (admin). Email it to one contact and one typed address: the message lists both, and a wrong address is refused before sending.

- [X] T025 [P] [US4] Add `DocumentKind.customerStatement(SystemObject.accountsReceivable)` in `lib/core/documents/domain/document_kind.dart` (with its doc comment, and the `fallbackFilename` `estado-de-cuenta-{id}.pdf`), and the branch in `lib/core/documents/data/document_source_impl.dart`: `dio.get<Uint8List>('/api/v1/accounts-receivable/$id/statement', options: Options(responseType: ResponseType.bytes))`, with the same `_looksLikePdf` and `_filenameFrom` checks and `DioException` mapping, and a `// simplified:` comment naming the mbe-api declaration gap (R13). Extend `test/unit/core/documents/` for the new kind: a PDF body, a non-PDF 200 refused, a `Content-Disposition` filename, and the gate object. Update any exhaustive `switch` over `DocumentKind` the analyzer flags.
- [X] T026 [P] [US4] Create `lib/core/email/recipients.dart`: `RecipientChip` (address, owner, origin, `contactId?`), `RecipientOrigin`, `isPlausibleEmail` (the server's pattern, ≤ 254 characters) and `emailMaxRecipients = 10`, with a `// simplified:` comment noting the copy of the `sales/` versions until mbe-ui#322. Unit-test in `test/unit/core/email/recipients_test.dart`.
- [X] T027 [US4] Create `lib/core/email/email_recipients_controller.dart`: a `@riverpod` autoDispose controller keyed by dialog instance with chips, selected, sending, failure and `sawStale`, plus `seed(contacts)`, `addTyped`, `toggle` (an 11th is refused), `remove` and `send(callback)`, where the callback gets the picked contact ids and the picked typed addresses separately. Duplicates are removed case-insensitively. Run build_runner. Unit-test it in `test/unit/core/email/email_recipients_controller_test.dart`: seeding skips contacts without a plausible address, the 10-recipient cap, duplicates, a typed address that duplicates a contact, a failure keeping the selection, and that a double send sends once. Needs T026.
- [X] T028 [US4] Create `lib/core/email/email_recipients_dialog.dart` (`showEmailRecipientsDialog(context, {title, contactsState, contacts, notice, send})`): a `ResponsiveDialog` with contact chips, the typed-address field, the count line, the optional notice, a `FormErrorBanner` for the failure, and Cancelar / Enviar. States: contacts, no contacts (`statementEmailNoContacts`), contacts unavailable (`statementEmailContactsUnavailable`), sending and failure. Widget-test in `test/widget/core/email/email_recipients_dialog_test.dart`: each state, the invalid-address text, the 11th refused, and a `not_configured` and a `send_failed` failure keeping the recipients. Needs T003, T027.
- [X] T029 [US4] Create `lib/features/accounts/presentation/receivables/statement_email.dart`: open the core dialog for a customer, load the customer's contacts through `customerRepositoryProvider` only with Read on Customers (otherwise the unavailable state), pass the scope note for scoped users, and send through `receivablesRepositoryProvider.emailStatement`, mapping the receipt for the SnackBar (`statementEmailSent` with the recipients and the time). Unit-test the contact loading and the gate in `test/unit/features/accounts/statement_email_test.dart`. Needs T007, T028.
- [X] T030 [US4] Fill the header's `trailing` slot in `receivable_account_header.dart` with "Estado de cuenta" (`ref.read(documentActionsProvider).preview(context, DocumentRef(kind: DocumentKind.customerStatement, recordId: customerId, title: …))`) and "Enviar por correo" (T029), both with Read on 18 as the screen's own gate, and the scoped note beside them. Widget-test in `test/widget/features/accounts/receivable_statement_actions_test.dart`: both buttons present, the preview opened with the right `DocumentRef`, the email SnackBar, a `not_configured` failure, and the scoped note. Needs T025, T029, T020.

**Checkpoint**: US4 works. Run quickstart steps 8 and 9.

---

## Phase 7: Polish and cross-cutting

- [X] T031 [P] Add `test/integration/accounts_receivable_live_test.dart`: read the summary and one account, check the invariants (buckets add up to owed, total − deductions − applied = balance, net = owed − credit) and fetch the statement as a PDF through `DocumentSourceImpl`. With `MBE_WRITE=true`, apply a small amount and, if the server has a mailer and `MBE_TEST_EMAIL` is set in `.env`, email the statement to that typed address only (`contacts: []`), never to a customer contact: dev contacts may belong to real customers. Skip the send with a message when `MBE_TEST_EMAIL` is unset. Never write the address into the repo. Skip the steps that need data when quickstart step 0 found none, with a message. Run it on its own with the `.env` defines. **Result (2026-11-29, read-only, against the test tenant):** 13/13 steps pass. The summary lists 136 customers and every row's buckets add up to owed, with net = owed − credit. Both sorts and "overdue only" check out. One account's 17 orders reconcile (total − deductions − applied = balance) and add up to owed. The statement arrives as a 21 KB PDF through the raw-bytes path. As `qa083receivables`, the summary is scoped to facility 51 (42 customers) and facility 52 is refused with `facility.other_facility`. The writes (an apply of 0.01 then its reversal, and an email to `MBE_TEST_EMAIL`) were not run: this is a shared server, and the user hasn't opted in.
- [X] T032 [P] Add `integration_test/accounts_receivable_quickstart_test.dart`: walk US1–US4 on macOS (navigation, summary and filters, an account, an apply, the statement, the email dialog's validation), read-only unless `MBE_WRITE=true`. Needs `caffeinate -dims`. **Result (2026-11-29, macOS, test tenant):** 6/6 read-only steps pass: navigation, the summary, the filter drawer writing and clearing the address, the account with its statement actions and an empty AppBar, the statement PDF in the shared viewer, and the email dialog refusing an invalid address without sending. Quickstart 4, 6, 7 and 12 are covered by the live test and the large-text test.
- [X] T033 [P] Add the largest-text and compact checks in `test/widget/features/accounts/receivables_large_text_test.dart`: the summary, the account (the "Más detalles" disclosure at phone width), the apply dialog and the email dialog stay readable, and amounts are never cut (§V, §VI). Fix any overflow with a `Wrap` or a flex change, never a literal size. **Result (2026-11-29):** 8/8. At the largest text, on desktop (1280×800) and phone (360×800), the summary, the account, the apply dialog and the email dialog lay out with no overflow, and `$1,234,567.89` and `112.00 %` show whole.
- [X] T034 Track mictlanix/mbe-api#364 (filed 2026-11-29: the statement routes lack `response_class=Response, responses=rendering.PDF_RESPONSE`, plus the analytics export's two success bodies). Once it ships and the client is regenerated, switch T025's branch to the generated `printStatementApiV1AccountsReceivableCustomerIdStatementGet`, delete the raw-bytes code and its `// simplified:` comment, and add the method to `test/unit/core/documents/generated_client_bytes_test.dart`. If it hasn't shipped by merge, leave the workaround and note the issue in the PR. **Status (2026-11-29):** mbe-api#364 is still open, so the raw-bytes branch stays. It was verified live (T031, T032) and is fine to merge. Switch once the issue ships. **Result (2026-12-15):** done in commit 99f9e898 after mbe-api#364 shipped (2026-12-03): the customer statement uses `printStatementApiV1AccountsReceivableCustomerIdStatementGet`, the raw-bytes code is removed, and the method is in `generated_client_bytes_test.dart`.
- [X] T035 Run `flutter analyze`, `dart format` on the files this feature changed (never `dart format .`), and the whole `flutter test` without the `.env` defines. Record the counts and any golden failures that predate this branch (mbe-ui#209), and scan the new code for spacing literals, hand-rolled number or date formatting, and server prose. **Result (2026-11-29):** `flutter analyze` is clean, and `dart format` on the 68 changed Dart files changed nothing. Full `flutter test` without the `.env` defines: 8,354 pass, 89 skipped, 8 fail. All 8 fail the same way with this branch's changes stashed, so none comes from it: six goldens of core widgets and the Casa Maestra logo (the known drift on this Flutter version, mbe-ui#209), the POS sales-list screenshot, and `auth_flow_test` scenario 2, which needs a server. The scan of the new code found no spacing literals, no hand-rolled number or date formatting, and no server prose. Four unused strings were removed (the screens use the shared filtered-empty, clear and retry strings).
- [X] T036 Run the quickstart walkthrough (steps 1–12) against the dev tenant, as admin and as `qa083receivables`, and write a **Coverage notes** section at the end of this file: the requirement coverage table's result, what ran, and what could only be covered by unit tests because of the data (step 0). Add the manual checks that remain (the email with a real mailer, print on a device) as a GitHub issue, as earlier specs did. **Result (2026-11-29):** see Coverage notes below. Manual checks are in mbe-ui#324. **Manual checks (2026-12-16):** mbe-ui#324 run and closed; every check passes, with three follow-ups, all fixed: mbe-ui#474 account stale after a reverse in Pagos (PR #479), #475 cut "Reversed" chip (PR #477), #476 account header as KPI tiles (PR #478). Details in quickstart-results.md.

---

## Dependencies and execution order

- **Phase order:** Phase 1 → Phase 2 → stories → Phase 7.
- **Phase 2 order:** T003 and T004 run in parallel. T005 runs after T004, because both run build_runner. T006 needs T003. T007 needs T004. T008 needs T007.
- **Stories:**
  - US1 (T009–T014) needs Phase 2. T010 needs T005, T007 and T009. T011 runs beside T009 and T010. T012 needs T005 and T009. T013 needs T010–T012. T014 needs T013.
  - US2 (T015–T020) needs Phase 2, and T020 needs US1's T013 and T014. T015 and T017 and T018 are independent files, T016 needs T007, T019 needs T015, and T020 needs T016–T019.
  - US3 (T021–T024): T021 needs nothing, T022 needs T007 and T016, T023 needs T021 and T022, and T024 needs T020 and T023.
  - US4 (T025–T030): T025 and T026 are independent. T027 needs T026, T028 needs T003 and T027, T029 needs T007 and T028, and T030 needs T025, T029 and T020.
- **Shared files** (see the cross-story notes) mean the account-screen tasks T020 → T024 → T030 run in that order, and the open-orders table T019 → T024.
- **Polish:** T031–T033 need every story. T034 waits on mbe-api#364. T035 and T036 come last.

### Parallel opportunities

- Phase 2: T003 + T004; then T005, T006 and T007 (T005 and T007 one after the other, both running build_runner).
- US1: T009 and T011 together; T012 once T009 is done.
- US2: T015, T017 and T018 together, beside T016.
- US3: T021 runs beside any US2 task.
- US4: T025 and T026 run beside US2 and US3 work, because `core/email/` and `core/documents/` touch no feature file.
- Phase 7: T031, T032 and T033 together; T034 whenever mbe-api#364 ships.

### Requirement coverage

| Requirement | Task |
|---|---|
| FR-001 (nav, route, gate) | T014, T020 |
| FR-002 (facility scope) | T009, T010, T012, T013 |
| FR-003 (rights for apply, statement) | T024, T030 |
| FR-004, FR-005, FR-006 (summary, facets, utilization) | T005, T010–T013 |
| FR-007, FR-007a, FR-008, FR-009, FR-010 (account) | T015–T020 |
| FR-011, FR-012, FR-013 (apply) | T021–T024 |
| FR-014 (statement PDF) | T025, T030 |
| FR-015, FR-016 (email, scope note) | T026–T030 |
| FR-017 (error messages) | T003, T006, and every dialog task |
| FR-018 (no recomputing) | T004, T007, T008, and every display task |
| SC-001, SC-002 (invariants) | T008, T031, T036 |
| SC-003, SC-004 (timing) | T036 (manual) |
| SC-005 (scope) | T009, T010, T013, T017 |
| SC-006 (legacy actions) | T036 |
| SC-007 (Spanish refusals) | T006, T024, T028 |
| SC-008 (rights) | T012, T024, T030, and the availability tests |

### Implementation strategy

1. **MVP:** Phase 1, Phase 2, US1 and US2. That lists customers by aging and opens a customer's account. It's a mid-branch checkpoint, not a release: the apply action (US3) is what collections acts with, so it should land before the branch merges.
2. **Next:** US3 (apply), then US4 (statement).
3. **Last:** Phase 7. T034 depends on mbe-api#364; the raw-bytes workaround is fine to merge until then.
4. After each story, run its tests and its slice of the quickstart before starting the next.

## Coverage notes (T035, T036, 2026-11-29)

FR-001 through FR-018, with FR-007a, each have code and tests (see the coverage table above). SC-001, SC-002 and SC-005 were also checked live: the bucket and balance invariants hold on 136 customers and one account's 17 orders, and the scoped reader is held to facility 51, with facility 52 refused. SC-006: Index (summary and account), the "apply payment" shortcut ("Aplicar pago") and Print (the statement) each have an equivalent. Aging, utilization and statement email are new. SC-008: every control is absent, never disabled, without its right, and tested per right.

**What ran**
- `flutter analyze`: clean. `dart format` on the 68 changed Dart files: no change.
- Full `flutter test` without the `.env` defines: 8,354 pass, 89 skipped, 8 fail. All 8 also fail with this branch's changes stashed: six goldens (mbe-ui#209), the POS sales-list screenshot, and `auth_flow_test` scenario 2.
- This feature's own suites: 357 tests across `test/unit/features/accounts`, `test/widget/features/accounts`, `test/unit/core/email`, `test/widget/core/email` and `test/unit/core/documents`, plus the router, navigation, error-coverage and resource-noun updates.
- Live repository test, read-only, test tenant (T031): 13/13.
- Device walkthrough on macOS, read-only (T032): 6/6.
- Largest text, desktop and phone (T033): 8/8.

**Deviations from the plan, and why**
- **Compact tier**: the summary and the open-orders table drop columns at phone width (the tables keep customer, owed, overdue and used; folio, due date, days and balance) instead of turning into two-line tiles. `DataTableView` has no tile mode, and 082 set the same precedent.
- **Apply amount field**: a plain decimal `TextField`, as spec 059's apply dialog uses, not the POS-styled `PaymentAmountField` the UI contract named.
- **Facility facet**: it needs Read on Facilities as well as the wide scope, because its options come from the facility catalog, like the other pickers.
- **Applying**: the account stays on screen while it reloads after an apply (`skipLoadingOnReload`), so a refusal shown above the orders is not lost to a spinner.

**Found along the way**
- `tool/seed_test_accounts.py` reads `API_BASE_URL` only from `.env`, while the tests take it from `.env.settings`, so the script falls back to `127.0.0.1:8000`. It was run with the `.env.settings` URL supplied. That quirk predates this spec and is noted, not fixed.

**Not run** (mbe-ui#324): the writes on the shared test tenant (apply and reverse), a real email send, printing on a device, and a by-hand pass as the scoped reader.

