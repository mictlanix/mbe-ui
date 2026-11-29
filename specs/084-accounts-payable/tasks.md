---
description: "Task list for 084-accounts-payable"
---

# Tasks: Accounts Payable (Cuentas por pagar)

**Input**: Design documents from `specs/084-accounts-payable/`

**Prerequisites**: plan.md, spec.md, research.md (R1–R16), data-model.md, contracts/ui-contract.md, contracts/repository.md, contracts/error-messages.md, quickstart.md, wireframes.md. Spec 083's code in `lib/features/accounts/` and its tasks (`specs/083-accounts-receivable/tasks.md`) are the precedent for nearly every task here.

**Tests**: The spec doesn't ask for a test suite as such, but the constitution's quality gates require tests. Test tasks sit inside each story, after the code they cover.

**Organization**: Grouped by user story (US1–US4, spec.md). US1 (summary) and US2 (supplier account) are both P1 and together are the MVP. US3 (apply a payment) and US4 (statement) are P2. Phase 2 holds what two or more stories share.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallelizable (different files, no dependency on an incomplete task)
- **[Story]**: US1 summary · US2 account · US3 apply · US4 statement

## Cross-story notes

- **Shared files.** Do these sequentially, not in parallel:
  - `lib/features/accounts/presentation/payables/payable_orders_table.dart`: T015 (US2) creates it with the ⊕ slot as a nullable callback. T019 (US3) passes the callback.
  - `lib/features/accounts/presentation/payables/payable_account_screen.dart`: T016 (US2) creates it. T019 (US3) adds the apply flow, and T021 (US4) wires the statement buttons. Every control is a nullable callback or a collection-`if`, so an absent right means the control is not in the tree.
  - `lib/features/accounts/presentation/receivables/receivable_account_header.dart`: T013 (US2) adds `showScopeNote`. It already has a `actions` slot for the statement buttons, which T021 fills.
  - `lib/features/accounts/presentation/receivables/apply_payment_to_order_dialog.dart` and its AR call site in `receivable_account_screen.dart`: only T017 (US3) touches them.
  - `lib/app/router/app_router.dart` and `lib/core/navigation/nav_destinations.dart`: T011 (US1) adds the branch, the summary route and the gate clause. T016 (US2) adds the account route. Nothing else touches them.
  - `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`: T003 adds every key once. If a later task needs another, add it there and run `flutter gen-l10n`. Never hand-edit `lib/l10n/app_localizations*.dart`.
- **Generated code.** After editing a freezed or `@riverpod` file, run `dart run build_runner build --delete-conflicting-outputs` at the repo root. Never run two build_runner processes at once, so tasks that both need it are not marked [P] against each other. Never pass `--build-filter`. If the run drifts unrelated freezed files (doc-only changes), revert them. No client regeneration is needed: `AccountsPayableApi` already has every operation this spec calls.
- **Formatting.** Format only the files you changed (`dart format <files>`). Never `dart format .`, and never format `lib/generated/`.
- **Money, amounts and dates** go through `formattersProvider` (constitution §V). No `NumberFormat` for money, no `toStringAsFixed`. Amounts are `Decimal`, never `double`; the wire carries them as strings. The UI never adds or subtracts server figures (FR-018).
- **Spacing tokens, not literals** (`Theme.of(context).spacing`). No automated guard catches a literal, so check it in review.
- **Never match or show server prose** (§III). Show refusals through `AppError.localizedMessage` / `ErrorBanner` / `FormErrorBanner`, which build the text from the error's `code`. No new codes are added (contracts/error-messages.md).
- **Rights.** Every control follows the action-availability table in data-model.md. A missing right means the control is absent, never disabled. The only disabled controls are state: Send with no recipients, and the apply button while sending. System-object codes to cite in a comment where a route, nav entry or control is gated: AccountsPayable = 19, Suppliers = 3, PurchasesOrders = 20, SupplierPayment = 21 (update for apply, read for the payment link).
- **No facility, anywhere.** Payables never sends a `facility` parameter, reads `scope`, or shows a facility, agent or salesperson (FR-002). A hand-typed `agent=` or `facility=` in the URL is ignored (data-model "Filter").
- **Row icons (§VI document reading).** Summary rows have no icons, and no Edit or View toggle. Only an open-order row carries one icon (⊕).
- **Simplifications.** Any shortcut carries a comment `// simplified: <ceiling>, <what to do when it binds>`. The ones this plan records: the statement PDF is fetched as raw bytes until mbe-api declares it as a PDF (R12); `payables/` imports four widgets from `receivables/` instead of a `shared/` folder (R1).
- **Precedents to mirror** (read each file's API before copying):
  - The 083 twins in `lib/features/accounts/presentation/receivables/` for every screen, table, controller and test, and their tests in `test/unit/features/accounts/` and `test/widget/features/accounts/` (`receivables_harness.dart`, `receivables_fixtures.dart`, `fake_receivables_repository.dart`).
  - Supplier payments: `lib/features/purchases/presentation/supplier_payments/` (`supplier_payment_actions.dart`, `localize_supplier_payment_problem.dart`, `supplier_payments_list_screen.dart` for the supplier picker, `supplier_payments_paths.dart`), and `test/widget/features/purchases/supplier_payments_harness.dart`.
  - Supplier contacts for email: `lib/features/purchases/presentation/orders/purchase_order_email_controller.dart` (`loadSuggestions`).
  - The PO number: `lib/features/purchases/presentation/orders/purchase_orders_list_screen.dart` (`RecordIdText('${o.id}')`).
- **Test-run traps**: never run the whole suite with the `.env` defines (they flip tests that expect no credentials). Run live and device tests with `--dart-define-from-file=.env.settings --dart-define-from-file=.env` on their own. Device tests need `caffeinate -dims`. Riverpod 3 retries failed providers, so test containers need `retry: (_, _) => null`. Create a shared harness in `setUp`, never once per file. Golden failure PNGs are tracked, so check out `test/golden/failures` before a `git stash` pop.

---

## Phase 1: Setup

**Purpose**: a known-good baseline, the rights-limited account and the cutoff check.

- [ ] T001 Run `flutter analyze` and the existing tests this feature touches: `test/unit/features/accounts/`, `test/widget/features/accounts/`, `test/unit/core/errors/catalog_coverage_test.dart`, `test/unit/app/router/app_router_test.dart`, `test/unit/core/navigation/nav_destinations_test.dart`, `test/unit/core/documents/`, `test/widget/features/purchases/` supplier-payment tests and `test/unit/core/formatting_guard_test.dart`. Record any failure that predates this feature (machine-drift golden failures are known: mbe-ui#209), so it isn't blamed on the new code. Write the result (date, counts) as a **Result** line under this task.
- [ ] T002 Quickstart step 0 and the rights-limited account. In `tool/seed_test_accounts.py`, add `ACCOUNTS_PAYABLE = 19` beside `ACCOUNTS_RECEIVABLE` and the entry `('MBE_QA084', 'qa084payables', {ACCOUNTS_PAYABLE: READ}, False)` with a comment like 083's. Add the account's row to `test/integration/TEST_ACCOUNTS.md`. Run the script, with the `.env.settings` API URL supplied as in 083's T002 (the script reads only `.env` and falls back to localhost), and add the `MBE_QA084_*` pair to `.env` (never commit `.env`). Then read `GET /api/v1/accounts-payable?limit=5` as admin through the app or `test/integration/` tooling, and record `cutoff` and `total`. Don't probe credentials by hand. Write the result (date, cutoff, total) as a **Result** line under this task. The 2026-11-29 probe was `cutoff null, total 0`. No API sets the cutoff (it's a DB row, company-wide), so don't try. If it's still null, the populated steps (quickstart 3–7) are covered by unit and widget tests only, and listed as manual checks in T027.

---

## Phase 2: Foundational (blocks all user stories)

**Purpose**: strings, the shared page rename and the payables repository that every story uses.

- [ ] T003 [P] Add every payables string to `lib/l10n/app_es.arb` and `lib/l10n/app_en.arb` from the table in [contracts/error-messages.md](contracts/error-messages.md): `payablesMenuTitle`, `payablesEmpty`, `payablesCutoffNotSet`, `payablesCutoffSince` (param `date`), `payablesColSupplier`, `payablesColOrder`, `payablesColReceipts`, `payablesNoReceipt`, `payablesFilterSupplier`, `payablesSortOldest`, `payableAccountOrdersTitle`, `payableAccountPaymentsTitle`, `payableAccountNothingOpen`, `payableAccountNotFound`, `payableApplyOrderBalance` (param `amount`), `payableApplyNoPayments`, `payableApplyAmountAboveBalance` (param `balance`), `payableStatementEmailNoContacts`, `payableStatementEmailContactsUnavailable`. `payablesFilteredEmpty`, `payableAccountNoPayments` and `payableAccountBackToList`. If a screen needs a label the table lacks, add it to the table and here. Run `flutter gen-l10n`. Spanish text is the source of truth, and the English text mirrors it. Re-check, against `app_es.arb`, that none of the 083 strings you reuse names "cliente", "pedido", "agente" or "sucursal" (contracts/error-messages.md lists the ones checked on 2026-11-29).
- [ ] T004 Rename `ReceivablesPage` to `AccountsPage` and add `DateTime? cutoff` (research R2, data-model). Edit `lib/features/accounts/domain/entities/party_account.dart` (the entity and its doc comment), `lib/features/accounts/data/party_account_mapper.dart` (`mapPage` fills `cutoff` from `AccountsSummaryResponse.cutoff`), `lib/features/accounts/domain/repositories/receivables_repository.dart`, `lib/features/accounts/data/receivables_repository_impl.dart`, `lib/features/accounts/presentation/receivables/receivables_summary_controller.dart`, `test/unit/features/accounts/fake_receivables_repository.dart`, `test/unit/features/accounts/receivables_fixtures.dart` if it names the type, and `test/integration/accounts_receivable_live_test.dart`. Run build_runner. Add a mapper case to `test/unit/features/accounts/receivables_repository_test.dart` that a response with a `cutoff` fills it and one without leaves it null. Then run every test under `test/unit/features/accounts/` and `test/widget/features/accounts/`: they must pass with no change beyond the rename.
- [ ] T005 Create the repository. `lib/features/accounts/domain/repositories/payables_repository.dart` (`list`, `account`, `emailStatement`, as in [contracts/repository.md](contracts/repository.md)) and `lib/features/accounts/data/payables_repository_impl.dart` with `payablesRepositoryProvider` (keepAlive): it calls the generated `AccountsPayableApi` (`listAccountsPayableApiV1AccountsPayableGet` with `party`, `overdue`, `sort`, `skip`, `limit`; the supplier detail; the statement email), maps through `party_account_mapper.dart`, maps `DioException` the way `ReceivablesRepositoryImpl` does, and maps a 404 on `account` to `AppError.notFound`. Mirror `receivables_repository_impl.dart`, without facility or agent parameters. Run build_runner.
- [ ] T006 [P] Unit-test the repository in `test/unit/features/accounts/payables_repository_test.dart`, and add `test/unit/features/accounts/fake_payables_repository.dart` (a scriptable `PayablesRepository`, as `fake_receivables_repository.dart` is) plus payables fixtures (extend `receivables_fixtures.dart` or add `payables_fixtures.dart`: a page with a `cutoff` and one without, an account with three orders (one with no `dueDate` and no receipts), a payment with credit, a no-limit supplier, an over-limit supplier, a negative net). Check that `party`, `overdue`, `sort`, `skip` and `limit` reach the generated call and nothing else does, that `cutoff` and the null due date map through, that a 404 is not-found, and that an unparseable amount is a server error. Needs T005.

**Checkpoint**: strings, the page rename and the payables repository are done. Stories can start.

---

## Phase 3: User Story 1 - See which suppliers we owe, and how late (P1)

**Goal**: the Cuentas por pagar summary with the cutoff band, totals, buckets, utilization, sort and the supplier facet, company-wide.

**Independent Test**: with a test cutoff and seeded confirmed orders at known dates, open the screen: each row's buckets add up to its Adeudo, the totals equal the sum of the rows, owed, credit and net match the supplier's balance in Pagos a proveedores, and "Solo vencidos" leaves only rows with Vencido above 0.01. With the cutoff unset, the band says balances start at go-live.

- [ ] T007 [US1] Create `lib/features/accounts/presentation/payables/payables_paths.dart` (`payablesPath = '/purchases/payables'`, `payableAccountPath(int supplierId)`) and `payables_summary_controller.dart`: a `@riverpod` autoDispose controller keyed by `AccountsFilter` and page, holding an `AccountsPage`. It receives the filter already cleaned by the screen (T010), and sends only `partyId`, `overdueOnly`, `sort`, `skip = pageIndex × 50` and `limit = 50`. Run build_runner. Unit-test in `test/unit/features/accounts/payables_summary_controller_test.dart`: the request never carries a facility or agent parameter (the repository has none), sort and overdue and party pass through, paging, a filter change returns to page 1, `cutoff` reaches the state, and an error surfaces. Needs T005 and T006.
- [ ] T008 [P] [US1] Create the widget harness `test/widget/features/accounts/payables_harness.dart`, shaped like `receivables_harness.dart`: a `ProviderScope` with `FakePayablesRepository`, access control for the rights under test (19, Suppliers read, PurchasesOrders read, SupplierPayment read and update), and `retry: (_, _) => null`. Create it per test in `setUp`.
- [ ] T009 [US1] Create `lib/features/accounts/presentation/payables/payables_filter_sheet.dart` for `showCatalogFilterSheet`: the "Ordenar por" radio group (`receivablesSortOwed`, `receivablesSortOverdue`, `payablesSortOldest`), "Solo vencidos", and the supplier picker (`CatalogEntityPicker<SupplierListItem>` over `supplierRepositoryProvider`, display string `'${s.code} — ${s.name}'`, only with Read on Suppliers, as `supplier_payments_list_screen.dart` does). No agent or facility facet. A `party` already in the URL still applies, with the chip "Proveedor #id" when the name can't be read. Limpiar clears everything and returns to page 1. Widget-test in `test/widget/features/accounts/payables_filter_sheet_test.dart`: the supplier facet is absent without Suppliers read, there is never an agent or facility facet, and changing a control returns to page 1. Needs T007 and T008.
- [ ] T010 [US1] Create `lib/features/accounts/presentation/payables/payables_summary_screen.dart`. It builds the filter with `AccountsFilter.fromQuery(query).copyWith(salesAgentId: null, facilityId: null)`, the one place stray `agent=`/`facility=` keys are dropped (data-model "Filter"), so the badge, the drawer's URLs and the controller all see the clean filter. Layout: `CatalogFilterBar` with no search and the badged filters button; below it, the cutoff `InfoBanner` (key `payables_cutoff`: `payablesCutoffNotSet` when `cutoff` is null, otherwise `payablesCutoffSince(date)` through `formattersProvider`); `ReceivablesTotalsStrip` (hidden while the cutoff is null and in the empty states); a `DataTableView` with the 10 columns of wireframes.md (Proveedor, Adeudo, Vencido, the five buckets, Neto, `UtilizationCell`), money right-aligned and never truncated, the supplier name truncating with a tooltip, rows keyed `payables_row_<supplierId>` and opening `payableAccountPath`; `CatalogPagination`; and `CatalogListStateView` for loading, error (Reintentar), empty (`payablesEmpty`) and filtered-empty (`payablesFilteredEmpty` with Limpiar filtros). With the cutoff null the body shows the band and nothing else. Widget-test in `test/widget/features/accounts/payables_summary_screen_test.dart`: every state in wireframes.md (cutoff null shows the band and no totals or empty text, cutoff set with rows, cutoff set and empty, narrowed-empty, error), large totals, row tap, no agent column, no scope banner, a no-limit supplier reading "Sin límite" and an over-limit one marked (FR-006), and a URL with `agent=` and `facility=` that leaves the badge at 0 and keeps those keys out of the drawer's URLs. Needs T007–T009.
- [ ] T011 [US1] Wire the destination. In `lib/core/navigation/nav_destinations.dart`, add `NavBranch.accountsPayable = 45` and a `NavDestination(id: 'accounts-payable', …)` in the Compras group after `supplier-payments`, icon `Icons.account_balance_wallet_outlined` / `Icons.account_balance_wallet`, gated on `PrivilegeGate(SystemObject.accountsPayable, AccessRight.read)`. In `lib/app/router/app_router.dart`, append a `StatefulShellBranch` at `payablesPath` with `PayablesSummaryScreen(query: ListQuery.fromUri(state.uri))`, and add a `_routeGate` clause on `startsWith(payablesPath)` → Read 19, placed so it shares no prefix with `/purchases/orders`, `/purchases/requests` or `/purchases/supplier-payments`. Extend `test/unit/core/navigation/nav_destinations_test.dart` and `test/unit/app/router/app_router_test.dart`: the entry is absent and the route redirects without Read 19, and present with it. Needs T010.

**Checkpoint**: US1 works on its own. Run quickstart steps 1–3 (step 3 only if T002 found a cutoff), and step 2 as admin.

---

## Phase 4: User Story 2 - Drill into one supplier's open orders and payments (P1)

**Goal**: the supplier account with its header, open orders and payments with credit.

**Independent Test**: open a seeded supplier with three open orders (one without a receipt) and one payment with credit: orders are oldest due first, the order without a receipt reads "Sin recepción", each order's total less deductions less applied equals its balance, the balances add up to the header's Adeudo, and the payment's Por aplicar matches its view in Pagos a proveedores.

- [ ] T012 [US2] Create `lib/features/accounts/presentation/payables/payable_account_provider.dart`: `payableAccountProvider` (autoDispose family by supplier id) over `payablesRepositoryProvider.account`. Run build_runner. Unit-test the load and the error mapping (404 as not found) in `test/unit/features/accounts/payable_account_provider_test.dart`. Needs T005.
- [ ] T013 [P] [US2] In `lib/features/accounts/presentation/receivables/receivable_account_header.dart`, add `final bool showScopeNote` (constructor default `true`) and render the scope `InfoBanner` only when it is true. Nothing else changes: the 083 screen keeps its behaviour. Extend `test/widget/features/accounts/receivable_account_header_test.dart` with a case that `showScopeNote: false` leaves the banner out and the default still shows it. Mind that the header reads `accountsScopeProvider`, so the payables screen must not require it to be overridden: read the provider only when the note is shown (move the read inside the `if`, or guard it) and test that a payables-style tree with no scope override builds.
- [ ] T014 [P] [US2] Create `lib/features/accounts/presentation/payables/payable_payments_table.dart`: a `DataTableView` of the account's payments (Pago `#id`, Fecha, Método via `paymentMethodLabel`, Moneda, Importe, Por aplicar), rows keyed `payable_payment_<id>`. A row click opens `supplierPaymentPath(id)`, only with Read on SupplierPayment (21). The empty state is `payableAccountNoPayments`. Widget-test in `test/widget/features/accounts/payable_payments_table_test.dart`: columns and values, the link only with the right, the empty state. Needs T008.
- [ ] T015 [US2] Create `lib/features/accounts/presentation/payables/payable_orders_table.dart`: a `DataTableView` with the columns in [contracts/ui-contract.md](contracts/ui-contract.md) (Fecha, Orden as `RecordIdText('${order.id}')`, Vence showing `payablesNoReceipt` when `dueDate` is null, Días with the bucket label, Recepciones as the `linked` labels joined ", " (or "—") truncating with a tooltip, Total, Deducciones, Aplicado and Saldo never truncated, and the ⊕ column), rows keyed `payable_order_<id>`. A row click opens `'$purchaseOrdersPath/${order.id}'` only when the caller passes `onOpen`. Import the constant with `import 'package:mbe_ui/features/purchases/presentation/orders/purchase_order_detail_screen.dart' show purchaseOrdersPath;`, because it's declared in that screen file and no separate paths file exists (plan Complexity Tracking). Don't move it (the screen passes it only with Read on PurchasesOrders, 20), and the ⊕ (`payable_order_apply_<id>`) shows only when `onApply` is non-null. No facility or salesperson column. Widget-test in `test/widget/features/accounts/payable_orders_table_test.dart`: the order with no receipt, bucket labels from the wire (an unknown bucket shows raw), receipts text, the row is not clickable without `onOpen`, ⊕ absent without `onApply`, and money never truncated. Needs T008.
- [ ] T016 [US2] Create `lib/features/accounts/presentation/payables/payable_account_screen.dart` and add its route. The screen: an AppBar with the supplier's name and no actions; `ReceivableAccountHeader(summary, showScopeNote: false, actions: <empty for now>)`; the "Órdenes abiertas" section (T015) with `onOpen` only with Read on 20; the "Pagos con saldo a favor" section (T014); and `CatalogListStateView` for loading, 404 (`payableAccountNotFound` with `payableAccountBackToList`), error (Reintentar) and the "nothing open" state (`payableAccountNothingOpen`, with the payments still listed and the statement buttons staying). A non-numeric id shows the not-found state. In `app_router.dart`, add `'$payablesPath/:supplierId'` (the `_routeGate` clause from T011 already covers it). Widget-test in `test/widget/features/accounts/payable_account_screen_test.dart`: populated, nothing open, 404, error, a non-numeric id, no scope note, order and payment links by rights (the `qa084payables` shape: Read 19 only, so plain rows and no ⊕), and that the folio uses the bare PO id. Needs T012–T015.

**Checkpoint**: US1 + US2 are the MVP. Run quickstart steps 1–4 and 7, and 10–11 for the new screens.

---

## Phase 5: User Story 3 - Apply a supplier payment to an open order (P2)

**Goal**: "Aplicar pago" on an order row, with the summary and account refreshing after it.

**Independent Test**: apply part of a payment's credit to an order: the order's Saldo, the supplier's figures, the summary totals and the payment's Por aplicar all move by that amount, and an order brought to 0.01 or less leaves the list.

- [ ] T017 [US3] Make 083's apply dialog reusable. In `lib/features/accounts/presentation/receivables/apply_payment_to_order_dialog.dart`, add an `AccountSide` enum (`customer`, `supplier`; place it next to the dialog or in `lib/features/accounts/domain/`), the optional parameters `String? orderLabel` (default `order.folio`) and `AccountSide side = AccountSide.customer`, and a required `onApply` callback `Future<AppError?> Function(int paymentId, Decimal amount)` that replaces the internal `receivablesActionsProvider` call and the `customerId` parameter. With `side: supplier`, the balance line, the no-payments text and the over-balance error use `payableApplyOrderBalance`, `payableApplyNoPayments` and `payableApplyAmountAboveBalance`. Update the AR call site in `receivable_account_screen.dart` to pass `onApply: (paymentId, amount) => ref.read(receivablesActionsProvider.notifier).apply(paymentId: …, saleId: order.id, customerId: customerId, amount: amount)`. Existing 083 tests (`receivable_account_apply_test.dart`) must pass with only the call shape changed. Add widget tests in `test/widget/features/accounts/apply_payment_dialog_supplier_test.dart` for the supplier side: the title uses `orderLabel`, the three strings use the payable twins, and the AR default is unchanged. Needs T003.
- [ ] T018 [US3] Create `lib/features/accounts/presentation/payables/payables_actions.dart`: a `@Riverpod(keepAlive: true)` `payablesActionsProvider` with `apply({required int paymentId, required int orderId, required int supplierId, required Decimal amount}) → Future<AppError?>` that calls `supplierPaymentActionsProvider.notifier.apply(paymentId, [(orderId: orderId, amount: amount)], supplierId: supplierId)` (spec 082), then invalidates `payableAccountProvider(supplierId)` and `payablesSummaryControllerProvider` whether it went through or was refused (US3 #5), and returns the `AppError?`. Run build_runner. Unit-test in `test/unit/features/accounts/payables_actions_test.dart`, with a fake supplier-payment repository as `receivables_actions_test.dart` does: the request names the order and amount, both views are invalidated on success and on refusal, and the refusal is returned. Needs T007 and T012.
- [ ] T019 [US3] In `payable_account_screen.dart`, pass `onApply` to `PayableOrdersTable` only when `can(SystemObject.supplierPayment, AccessRight.update)` and the account has at least one payment with the order's currency and `unapplied > 0.01`. It opens `showApplyPaymentToOrderDialog(side: AccountSide.supplier, orderLabel: '${order.id}', onApply: …)` over T018. Refusals show through `localizeSupplierPaymentProblem(error, l10n)`, so `purchase_order.not_confirmed` reads as a payment message. On success show `receivableApplied`. Widget-test in `test/widget/features/accounts/payable_account_apply_test.dart`: ⊕ shows only with SupplierPayment update and a matching payment, the amount defaults to the smaller of balance and credit and is refused above either, a success refreshes the account and summary, a refusal shows the localized text and the account reloads, and a double tap sends once. Needs T017, T018 and T016.

**Checkpoint**: US3 works. Run quickstart steps 5 and 6 (only if T002 found a cutoff).

---

## Phase 6: User Story 4 - Print or email the supplier's statement (P2)

**Goal**: "Estado de cuenta" in the shared viewer, and "Enviar por correo" through the core recipients dialog.

**Independent Test**: open a supplier's statement and check that its owed, overdue, credit and net match the header. Email it to one contact and one typed address: the message lists both, and a wrong address is refused before sending.

- [ ] T020 [P] [US4] Add `DocumentKind.supplierStatement(SystemObject.accountsPayable)` in `lib/core/documents/domain/document_kind.dart` (doc comment as `customerStatement`'s, `recordId` is the **supplier** id, fallback filename `estado-de-cuenta-$recordId.pdf`), and the branch in `lib/core/documents/data/document_source_impl.dart`: `_dio.get<Uint8List>('/api/v1/accounts-payable/${ref.recordId}/statement', options: Options(responseType: ResponseType.bytes))`, with the same `// simplified:` comment and mbe-api#364 pointer as the customer branch, so both go when it ships. Cover it in `test/unit/core/documents/`: the URL, the bytes path, the file name, a non-PDF body refused, and the gate object. Update any exhaustive switch over `DocumentKind` the analyzer flags.
- [ ] T021 [US4] Create `lib/features/accounts/presentation/payables/payable_statement_email.dart` and fill the account screen's statement buttons. The email function mirrors `statement_email.dart`: load the supplier's contacts through `supplierRepositoryProvider.get(supplierId:)` only with Read on Suppliers (3), mapping each `Contact` to an `EmailContact` (null when the right is missing or the read fails, so the dialog says the contacts aren't available), and open the core `showEmailRecipientsDialog` with `scope: 'payable-statement'`, `partyId: supplierId`, `noContactsText: l10n.payableStatementEmailNoContacts`, `contactsUnavailableText: l10n.payableStatementEmailContactsUnavailable`, `notice: null`, and `send` over `payablesRepositoryProvider.emailStatement`. On success show `statementEmailSent(recipients, time)` in a SnackBar. In `payable_account_screen.dart`, fill the header's `actions` with "Estado de cuenta" (`payable_statement_view`, `documentActionsProvider.preview(context, DocumentRef(kind: DocumentKind.supplierStatement, recordId: supplierId, title: …))`) and "Enviar por correo" (`payable_statement_email`), both under the screen's own Read-19 gate. Widget-test in `test/widget/features/accounts/payable_statement_actions_test.dart`: the preview opens the statement kind with the supplier id, the dialog lists contacts that have an address with Read on Suppliers, says they're unavailable without it and still accepts typed addresses, refuses none / 11 / invalid before sending, shows the recipients and time on success, and keeps the dialog and recipients on a refusal. Needs T005, T016 and T020.

**Checkpoint**: US4 works. Run quickstart steps 8 and 9.

---

## Phase 7: Polish and cross-cutting

- [ ] T022 [P] Add `test/integration/accounts_payable_live_test.dart`, read-only: read the summary (check the `cutoff` field, and when rows exist the invariants: buckets add up to owed, net = owed − credit, and owed, credit and net equal `GET /supplier-payments/suppliers/{id}/balance`), read one supplier's account (a deep link to a supplier with nothing open must be a normal empty account), fetch the statement through `DocumentSourceImpl` and check it starts with `%PDF`. With `MBE_WRITE=true` and `MBE_TEST_EMAIL` set, email the statement to that address only. Skip, with a printed reason, any step that needs a cutoff the tenant doesn't have. Run with the `.env.settings` and `.env` defines on their own.
- [ ] T023 [P] Add `integration_test/accounts_payable_quickstart_test.dart`: walk US1–US4 on macOS read-only (navigation as admin and the entry's absence for a no-access account, the summary in whichever cutoff state the tenant has, the filter drawer writing and clearing the address, an account deep link, the statement preview, the email dialog's validation). Needs `caffeinate -dims`. Record the result (date, steps passed) as a **Result** line.
- [ ] T024 [P] Add the largest-text and compact checks in `test/widget/features/accounts/payables_large_text_test.dart`: the summary (cutoff band, totals strip), the account (the "Más detalles" disclosure at phone width, the statement buttons still reachable when folded), the apply dialog and the email dialog stay readable, and amounts and PO numbers are never cut (§V, §VI). Fix any overflow with a `Wrap` or a flex change, never a literal size.
- [ ] T025 Extend the tracking of mictlanix/mbe-api#364: once it ships and the client is regenerated, switch T020's branch (and 083's customer branch) to the generated statement methods, delete the raw-bytes code and its `// simplified:` comment, and add the method to the shared source's tests. Until then, check on the issue and record its state as a **Result** line. This task stays open until then, and doesn't block the merge.
- [ ] T026 Run `flutter analyze`, `dart format` on the files this feature changed (never `dart format .`), and the whole `flutter test` without the `.env` defines. Record the counts and the golden failures that predate this branch (mbe-ui#209), and scan the new code for spacing literals, hand-rolled number or date formatting, server prose, and any `facility` or `agent` read on the payables side. Confirm 083's suites still pass unchanged apart from the rename and the dialog call shape (R1).
- [ ] T027 Run the quickstart walkthrough (steps 1–11) against the test tenant as admin and as `qa084payables`, and write a **Coverage notes** section at the end of this file: the requirement coverage table's result, what ran, and what could only be covered by unit and widget tests because of the cutoff (T002). Add the manual checks that remain (the populated summary, aging, links and apply on a tenant with a cutoff, the email with a real mailer, print on a device, English) as a GitHub issue, as earlier specs did. Mark the spec's record with `--step implement --advance` before `--mark-complete` when closing out (plain-speckit specs need it).

---

## Dependencies and execution order

- **Phase order:** Phase 1 → Phase 2 → stories → Phase 7.
- **Phase 2 order:** T003 and T004 run in parallel (T004 runs build_runner). T005 needs T004. T006 needs T005.
- **Stories:**
  - US1 (T007–T011) needs Phase 2. T007 needs T005 and T006. T008 is independent. T009 needs T007 and T008. T010 needs T007–T009. T011 needs T010.
  - US2 (T012–T016) needs Phase 2, and T016 needs US1's T011 (the route gate). T012 needs T005. T013 is independent. T014 needs T008. T015 needs T008. T016 needs T012–T015.
  - US3 (T017–T019): T017 needs T003, T018 needs T007 and T012, and T019 needs T016–T018.
  - US4 (T020–T021): T020 is independent. T021 needs T005, T016 and T020.
- **Shared files** (see the cross-story notes) mean the account-screen tasks T016 → T019 → T021 run in that order, and the orders table T015 → T019.
- **Polish:** T022–T024 need every story. T025 waits on mbe-api#364. T026 and T027 come last.

### Parallel opportunities

- Phase 2: T003 and T004 together; T006 once T005 is done.
- US1: T008 beside T007; T009 once both are done.
- US2: T012, T013, T014 and T015 together (T014 and T015 need T008).
- US3: T017 runs beside US2 work, because it only touches the apply dialog and the AR call site.
- US4: T020 runs beside any earlier story, because `core/documents/` touches no feature file.
- Phase 7: T022, T023 and T024 together; T025 whenever mbe-api#364 ships.

### Requirement coverage

| Requirement | Task |
|---|---|
| FR-001 (nav, route, gate) | T011, T016 |
| FR-002 (company-wide, no facility) | T007, T009, T010, T026 |
| FR-003 (rights for apply, statement) | T019, T021 |
| FR-004, FR-005, FR-006 (summary, facets, utilization) | T007–T010 |
| FR-007 (cutoff band) | T004, T010 |
| FR-008, FR-009, FR-010, FR-011 (account) | T012–T016 |
| FR-012, FR-013, FR-014 (apply) | T017–T019 |
| FR-015 (statement PDF) | T020, T021 |
| FR-016 (email) | T021 |
| FR-017 (error messages) | T003, T017, T019, T021 |
| FR-018 (no recomputing) | T004, T006, and every display task |
| SC-001, SC-002 (invariants) | T006, T022, T027 |
| SC-003, SC-004 (timing) | T027 (manual) |
| SC-005 (legacy action) | T027 |
| SC-006 (Spanish refusals) | T003, T019, T021 |
| SC-007 (rights) | T009, T016, T019, T021, and the availability tests |
| SC-008 (cutoff message) | T010, T016 |

### Implementation strategy

1. **MVP:** Phase 1, Phase 2, US1 and US2. That lists suppliers by aging and opens a supplier's account. It's a mid-branch checkpoint, not a release: apply (US3) is what treasury acts with, so it should land before the branch merges.
2. **Next:** US3 (apply), then US4 (statement).
3. **Last:** Phase 7. T025 depends on mbe-api#364; the raw-bytes workaround is fine to merge until then.
4. After each story, run its tests and its slice of the quickstart before starting the next.
