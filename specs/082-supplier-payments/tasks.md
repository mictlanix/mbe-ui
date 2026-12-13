---
description: "Task list for 082-supplier-payments"
---

# Tasks: Supplier Payments (Pagos a proveedores)

**Input**: Design documents from `specs/082-supplier-payments/`

**Prerequisites**: plan.md, spec.md (with its Clarifications), research.md (R1–R18), data-model.md, contracts/ui-contract.md, contracts/repository.md, contracts/error-messages.md, quickstart.md, wireframes.md

**Tests**: The spec doesn't ask for a test suite as such, but the constitution's quality gates require tests. Test tasks sit inside each story, after the code they cover.

**Organization**: Grouped by user story (US1–US6, spec.md). US1 (record and apply) and US2 (find and detail) are both P1 and together are the MVP. US3 (apply later), US4 (reverse and cancel) and US5 (the order's Pagos section) are P2. US6 (cash from the drawer) is P3. Phase 2 holds what two or more stories share.

**Deviation from the spec's story order**: US2 is built before US1. Both are P1, and the record dialog is launched from the list and lands on the detail, so the read-only list and detail come first. US1 then adds the "Registrar pago" button and the dialog. The record dialog's cash branch is US6, so US1 records non-cash payments only.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallelizable (different files, no dependency on an incomplete task)
- **[Story]**: US1 record · US2 find · US3 apply later · US4 reverse/cancel · US5 order section · US6 cash

## Cross-story notes

- **Shared files.** Do these sequentially, not in parallel:
  - `lib/features/purchases/presentation/supplier_payments/supplier_payments_list_screen.dart`: T015 (US2) creates it with the filter row, drawer, table, pagination and states. T023 (US1) adds "Registrar pago".
  - `lib/features/purchases/presentation/supplier_payments/supplier_payment_detail_screen.dart`: T017 (US2) creates it read-only (facts, banners, applications table). T026 (US3) adds Aplicar. T029 (US4) adds ↶, Cancelar pago and the closed-session note. Every control is a nullable callback or a collection-`if`, so an absent right means the control is not in the tree.
  - `lib/features/purchases/presentation/supplier_payments/record_supplier_payment_dialog.dart`: T022 (US1) creates it for non-cash payments, with the `fixedSupplierId`, `prefillOrderId` and `prefillAmount` parameters. T034 (US6) adds the cash branch.
  - `lib/app/router/app_router.dart` and `lib/core/navigation/nav_destinations.dart`: only T018 (US2) touches them.
  - `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`: T003 adds every key once. If a later task needs another, add it there and run `flutter gen-l10n`. Never hand-edit `lib/l10n/app_localizations*.dart`.
- **Generated code.** After editing a freezed or `@riverpod` file, run `dart run build_runner build --delete-conflicting-outputs` at the repo root. Never run two build_runner processes at once, so tasks that both need it are not marked [P] against each other. Never pass `--build-filter`. If the run drifts unrelated freezed files (doc-only changes), revert them. No client regeneration is needed: `SupplierPaymentsApi` and `PurchaseOrdersApi` already have every operation this spec calls.
- **Formatting.** Format only the files you changed (`dart format <files>`). Never `dart format .`, and never format `lib/generated/`.
- **Money, amounts and dates** go through `formattersProvider` (constitution §V). No `NumberFormat`, no `toStringAsFixed`. Amounts are `Decimal`, never `double`; the wire carries them as strings. Compare at 2 decimals.
- **Spacing tokens, not literals** (`Theme.of(context).spacing`). No automated guard catches a literal, so check it in review.
- **Never match or show server prose** (§III). Show refusals through `AppError.localizedMessage` / `ErrorBanner` / `FormErrorBanner`, which build the text from the error's `code`. Dialogs that write supplier payments localize through `localizeSupplierPaymentProblem` (the `purchase_order.not_confirmed` override).
- **Rights.** Every control follows the action-availability table in data-model.md. A missing right means the control is absent, never disabled. The one disabled exception is Registrar on a cash method without a valid session (with the banner). System-object codes to cite in a comment where a route, nav entry or control is gated: SupplierPayment = 21, PurchaseOrder = 20, POS (cash sessions) = 44.
- **Row icons (§VI document reading).** Payment list rows have no icons, and no Edit or View toggle. Only a live application row on the detail carries one icon (↶). See Complexity Tracking in plan.md.
- **Simplifications.** Any shortcut carries a comment `// simplified: <ceiling>, <what to do when it binds>`. The ones this plan records: no creator or applier columns (the server sends ids only, R3); the reversal reason isn't shown afterwards (R12); no balance panel on the supplier record (accounts payable is roadmap#80); the cash cut figure is on the server-rendered ticket only (R15).
- **Precedents to mirror** (read each file's API before copying):
  - Customer payments: `lib/features/sales/presentation/payments/` (including `payment_widgets.dart`'s public `PaymentReversedChip`), `lib/features/sales/presentation/payment/reversal_reason_dialog.dart`, `lib/features/sales/data/customer_payment_repository_impl.dart` (`_methodToApi`).
  - Expense vouchers (spec 081): `lib/features/sales/presentation/expense_vouchers/` (`VoucherSessionBanner`, session availability) and `lib/features/sales/data/expense_voucher_repository_impl.dart` (the `Amount1` setter `_setAmount1`, copied as a private helper).
  - Purchase orders (spec 080): `lib/features/purchases/` (`purchase_order_repository_impl.dart` for `_toAppError`/`_page`, `purchase_orders_list_screen.dart`, `purchase_orders_filter.dart`, `purchase_order_detail_screen.dart`, `purchase_order_actions.dart`, `PurchaseOrderLink`) and its tests under `test/unit/features/purchases/` and `test/widget/features/purchases/` (`purchases_harness.dart`, `purchase_order_fixtures.dart`).
  - Cash session reads: `currentSessionControllerProvider`, `CurrentSession.isValid`, and the sales `cashSessionRepositoryProvider.get`.
- **Test-run traps**: never run the whole suite with the `.env` defines (they flip tests that expect no credentials). Run live and device tests with `--dart-define-from-file=.env.settings --dart-define-from-file=.env` on their own. Device tests need `caffeinate -dims`.

---

## Phase 1: Setup

**Purpose**: a known-good baseline, and the one external unknown.

- [X] T001 Run `flutter analyze` and the existing tests this feature touches: `test/unit/core/errors/catalog_coverage_test.dart`, `test/unit/core/errors/resource_noun_test.dart`, `test/unit/app/router/app_router_test.dart`, `test/unit/core/navigation/nav_destinations_test.dart`, `test/widget/features/sales/reversal_reason_dialog_test.dart`, `test/widget/features/sales/expense_vouchers/`, `test/widget/features/catalog/supplier_form_test.dart`, `test/widget/features/catalog/supplier_detail_screen_test.dart` and `test/unit/core/formatting_guard_test.dart`. Record any failure that predates this feature, so it isn't blamed on the new code. **Result (2026-11-28):** analyze clean, 538 touched tests pass, no failure predates this feature.
- [X] T002 Quickstart step 0: read a supplier's balance (`GET /supplier-payments/suppliers/{id}/balance`) on the dev tenant through the app or `test/integration/` tooling, and record whether `cutoff` is set. Don't probe credentials by hand. Write the result (date, set or null, the supplier used) as a **Result** line under this task. **Result (2026-11-28, read-only live run):** the cutoff is **NOT SET** on the dev tenant, and it holds only the 5 legacy payments (no non-legacy payment, no open order on the sampled supplier). So the apply, reverse and per-order steps are covered by unit and widget tests only, until `supplier_balance_cutoff` is set (a DB row; no route changes it) and an order is confirmed after it; the user has not been asked to set it. If it is `null`, the apply, reverse and per-order steps (T025, T029, T030–T032, T036, T037) can only be covered by unit and widget tests: and ask the user whether to have `supplier_balance_cutoff` set (it is a DB row; no route changes it).

---

## Phase 2: Foundational (blocks all user stories)

**Purpose**: strings, errors, domain, repository, providers and actions that every story uses.

- [X] T003 [P] Add every screen string and the 10 `supplier_payment.*` error messages plus `apiErrorSupplierPaymentOrderNotConfirmed` to `lib/l10n/app_es.arb` and `lib/l10n/app_en.arb`, from the tables in [contracts/error-messages.md](contracts/error-messages.md) (error keys `apiErrorSupplierPayment<Code>`, screen keys such as `supplierPaymentSupplierRequired`, `supplierPaymentAmountInvalid`, `supplierPaymentDateFuture`, `supplierPaymentFacilityRequired`, `supplierPaymentRowAboveBalance(balance)`, `supplierPaymentTotalAboveBound`, `supplierPaymentTooManyRows`) and the labels the screens in [contracts/ui-contract.md](contracts/ui-contract.md) name (nav "Pagos a proveedores", column headers, Vigente/Cancelado, "Registrar pago", "Aplicar", "Aplicar en orden", "Aplicar saldo a favor", "Cancelar pago", "Volver", "Ver pagos", "Revertir", the banners, dialogs, snackbars, and the cash banner texts for `VoucherSessionBanner`'s `supplierPayment` purpose). Run `flutter gen-l10n`. Spanish text is the source of truth, and the English text mirrors it.
- [X] T004 [P] Create `lib/features/purchases/domain/entities/supplier_payment.dart` (freezed) with `SupplierPaymentStatus`, `SupplierPaymentSummary`, `SupplierPayment`, `SupplierPaymentApplication`, `SupplierPaymentPage`, `PurchaseOrderPayments`, `OrderPaymentApplication`, `SupplierBalance`, `SupplierBalanceOrder` (research R8's name; data-model.md calls it `BalanceOrder`, use `SupplierBalanceOrder` throughout) and `BalancePayment`, with the fields, derived `isLegacy` / `isCash`, and nullability in [data-model.md](data-model.md). Run build_runner.
- [X] T005 Register the 10 new codes in `lib/core/errors/localize_problem.dart` (in both the `localizedErrorCodes` set and the `localizeProblem` switch, using `api.ErrorCode` members), and create `lib/features/purchases/presentation/supplier_payments/localize_supplier_payment_problem.dart` with `localizeSupplierPaymentProblem`, which maps `purchase_order.not_confirmed` to `apiErrorSupplierPaymentOrderNotConfirmed` and defers to `localizeProblem` for everything else. Run `test/unit/core/errors/catalog_coverage_test.dart` and `resource_noun_test.dart`, and add a unit test `test/unit/features/purchases/localize_supplier_payment_problem_test.dart` for the override (080's text stays unchanged). Needs T003.
- [X] T006 [P] Create `lib/features/purchases/domain/supplier_payment_rules.dart` with `parseAmount(String) → Decimal?` (above 0, at most 2 decimals), `spreadOldestFirst(Decimal amount, List<BalanceOrder> orders) → Map<int, Decimal>` and `validateApplications(...)`, which returns per-row errors (not positive, more than 2 decimals, above the row's balance) and footer errors (total above the bound, more than 50 rows) (research R8). Add `test/unit/features/purchases/supplier_payment_rules_test.dart` covering the oldest-first fill (exact fit, partial last row, amount larger than all balances, no orders), 2-decimal rounding, and the 50-row limit. Needs T004.
- [X] T007 Create `lib/features/purchases/domain/repositories/supplier_payment_repository.dart` and `lib/features/purchases/data/supplier_payment_repository_impl.dart` (`supplierPaymentRepositoryProvider`) with the 8 methods in [contracts/repository.md](contracts/repository.md): `list`, `get`, `create`, `apply`, `reverse`, `cancel`, `supplierBalance`, `orderPayments`. Map the generated models to the entities. Send amounts through a private `_setAmount1` copied from `expense_voucher_repository_impl.dart`, the method as `api.PaymentMethod.valueOf('number$code')`, no `date` for cash or "now", `facility` only when the caller passes it, blank `reference` and `comment` as `null`, and `api.ReasonRequest { reason }`. Throw `AppError` through `mapDioException`. Needs T004.
- [X] T008 Create `test/unit/features/purchases/supplier_payment_fixtures.dart` (summary, payment with live and reversed applications, legacy payment, cash payment, supplier balance with and without `cutoff`, order payments counting and not counting) and `test/unit/features/purchases/supplier_payment_repository_impl_test.dart` covering the mapping, the `Amount1` and `PaymentMethod` wire, the omitted `date`, the facility rule, and `DioException → AppError`. Needs T007.
- [X] T009 [P] Create `lib/features/purchases/presentation/supplier_payments/supplier_payment_availability.dart` (a pure class implementing the action-availability table in data-model.md: rights × state, with the cash-session-closed input optional) and `test/unit/features/purchases/supplier_payment_availability_test.dart` covering each row of the table, including Create without Update, and a legacy, cancelled and fully applied payment. Needs T004.
- [X] T010 Create `lib/features/purchases/presentation/supplier_payments/supplier_payments_paths.dart` (`supplierPaymentsPath`, `supplierPaymentPath(int id)`) and `supplier_payment_providers.dart` with `supplierBalanceProvider(supplierId)`, `purchaseOrderPaymentsProvider(orderId)` and `paymentCashSessionProvider(sessionId)` (the last reads the sales `cashSessionRepositoryProvider.get` only with Read on POS 44, and resolves to "unknown" otherwise or on failure, research R11). Run build_runner if the file uses `@riverpod`. Needs T007.
- [X] T016 Create `supplier_payment_detail_controller.dart` (`@riverpod` family by id, loaded by `get`, takes a write's response without another GET) in `lib/features/purchases/presentation/supplier_payments/` and `test/unit/features/purchases/supplier_payment_detail_controller_test.dart` (loaded, not found, error, take-response). Run build_runner. Needs T010. (Kept as T016, in Phase 2, because T011 needs it.)
- [X] T011 Create `lib/features/purchases/presentation/supplier_payments/supplier_payment_actions.dart`: the `keepAlive` `supplierPaymentActionsProvider` with `create` (returns the new payment id or an `AppError`), `apply`, `reverse` and `cancel`. After each write, put the response into the detail provider's state and invalidate the list, `supplierBalanceProvider(supplier)`, `purchaseOrderPaymentsProvider(o)` for each order touched (in the request or the response), and for a cash payment `currentSessionControllerProvider`. On the stale refusals (`already_cancelled`, `application_already_reversed`, `amount_exceeds_balance`, `amounts_exceed_credit`) also reload the detail (research R16). Add `test/unit/features/purchases/supplier_payment_actions_test.dart` covering each write's invalidations and the stale-refusal reload. Needs T010 and T016.

**Checkpoint**: domain, repository, providers, the detail controller and the actions compile and are tested. No screen exists yet.

---

## Phase 3: User Story 2 - Find payments and see one in detail (P1)

**Goal**: A user with Read on 21 lists payments with facets, and opens one to see its facts and applications.

**Independent Test**: Filter by one supplier and a date range, check each row matches, open a payment and check its amount equals applied plus credit and each live application links to its order.

- [X] T012 [P] [US2] Create `lib/features/purchases/presentation/supplier_payments/supplier_payments_filter.dart` (`SupplierPaymentsFilter`: `supplier`, `facility`, `method`, `status`, `from`, `to`, `page` ↔ URL query, badge count of the set facets) and `test/unit/features/purchases/supplier_payments_filter_test.dart` for the round trip and the count (data-model's filter table).
- [X] T013 [P] [US2] Create `supplier_payment_status_chip.dart` (a `StatusChip`, Vigente / Cancelado, same tones as customer payments) and `supplier_payment_link.dart` (`SupplierPaymentLink(paymentId)`, a link with `Key('sp_link_<id>')` that is plain text without Read on 21) in `lib/features/purchases/presentation/supplier_payments/`, and `test/widget/features/purchases/supplier_payment_link_test.dart` for both rights cases and the chip labels.
- [X] T014 [US2] Create `supplier_payments_list_controller.dart` (`@riverpod`, filter from the URL, newest first, 20 per page, `skip = page × 20`) in `lib/features/purchases/presentation/supplier_payments/` and `test/unit/features/purchases/supplier_payments_list_controller_test.dart` (loading, items, empty, filtered-empty, error, retry). Run build_runner. Needs T010, T012.
- [X] T015 [US2] Create `supplier_payments_list_screen.dart` per [contracts/ui-contract.md](contracts/ui-contract.md): `CatalogFilterBar` with no search, the badged filters button (`Key('supplier_payments_filters')`) opening the drawer (supplier `CatalogEntityPicker` with Read on Suppliers, `DateRangeFilterChip`, method dropdown over `PaymentMethod.values`, Todos/Vigente/Cancelado, facility picker with Read on Facilities), `DataTableView<SupplierPaymentSummary>` with Pago, Fecha, Proveedor, Método, Ref., Monto, Crédito, Estado (money and Estado never truncate, tap pushes `supplierPaymentPath`), `CatalogPagination`, and `CatalogListStateView` states with "Limpiar filtros". At the Compact tier drop Ref. and show Crédito only above 0. Add `test/widget/features/purchases/supplier_payments_list_screen_test.dart`. Needs T013, T014.
- [X] T017 [US2] Create `supplier_payment_detail_screen.dart`, read-only: title "Pago a proveedor {id}" with `RecordIdText`, a `FactStripRow` (Monto / Aplicado / Crédito) with the status chip, a `ResponsiveFormGrid` of facts (Proveedor, Método, Fecha, Sucursal via `InventoryFacilityName`, Folio or "—", Ref., Notas, Caja as "Sesión {id}" linking to `/sales/cash-sessions/{id}` only with Read on POS), the legacy and cancelled banners, the applications `DataTableView<SupplierPaymentApplication>` (Orden via `PurchaseOrderLink`, Aplicado, Fecha, Estado with the sales `PaymentReversedChip` or "—"), the not-found view ("No encontramos el pago." with "Volver a pagos") and the error-with-retry view. The AppBar has no actions. Add `test/widget/features/purchases/supplier_payment_detail_screen_test.dart` for credit, fully applied, cancelled, legacy, cash, not found and read-only states, and assert on each fixture that Monto equals Aplicado plus Crédito to the cent (SC-002). Needs T013, T016.
- [X] T018 [US2] Wire the destination: add `NavBranch.supplierPayments = 43` in `lib/core/navigation/nav_destinations.dart` (Compras group, after Órdenes de compra, `Icons.payments_outlined` / `Icons.payments`, `PrivilegeGate(SystemObject.supplierPayment, AccessRight.read)`), and in `lib/app/router/app_router.dart` the branch 43 route `/purchases/supplier-payments`, the top-level detail `GoRoute` `/purchases/supplier-payments/:paymentId` and one `_routeGate` clause (Read 21). Update `test/unit/core/navigation/nav_destinations_test.dart` and `test/unit/app/router/app_router_test.dart`: the entry for a user with Read 21, absent without it, and the route redirecting without the right. Needs T015, T017.
- [X] T019 [P] [US2] In `lib/features/catalog/presentation/supplier_form.dart`, pass `RecordFormActions.leading` an `OutlinedButton` "Ver pagos" (`Key('supplier_view_payments')`) in view mode, for an existing supplier, with Read on 21. It does `context.push('$supplierPaymentsPath?supplier=<id>')`, importing the constant from purchases (recorded in plan Complexity Tracking). Extend `test/widget/features/catalog/supplier_form_test.dart` with: shown with Read 21 in view mode, absent without the right, absent when creating or editing, and pushes the filtered route. Needs T010.

**Checkpoint**: the list, the detail and the nav work read-only. US2 is independently testable.

---

## Phase 4: User Story 1 - Record a payment and apply it to the supplier's orders (P1)

**Goal**: Record a non-cash payment, spread over the supplier's open orders, in one request, and land on its detail.

**Independent Test**: With a supplier that has two orders with a balance, record a payment larger than the first order's balance, apply the first in full and part of the second, and check the payment shows the right applied and credit and both balances dropped.

- [X] T020 [P] [US1] Create `lib/features/purchases/presentation/supplier_payments/application_amount_cell.dart`: a dense, right-aligned numeric `TextField` for a table cell (`isDense`, numeric keyboard, 2-decimal `inputFormatters`, row error shown), and `test/widget/features/purchases/application_amount_cell_test.dart`, a measuring test that asserts symmetric vertical padding and a baseline equal to the Saldo text beside it (§VI's measured-band rule, research R7).
- [X] T021 [US1] Create `order_applications_block.dart` in `lib/features/purchases/presentation/supplier_payments/`: the bounded-height `DataTableView` (Orden, Confirmada, Total, Aplicado, Saldo, A pagar via `ApplicationAmountCell`), the "Aplicar en orden" button (`sp_orders_fill`, calling `spreadOldestFirst`), and the running footer (`sp_orders_footer`: "Aplicado {applied} · Queda como crédito {left}", with the over-bound and more-than-50 errors from `validateApplications`). It takes the bound (payment amount when recording, credit when applying), the orders, and a `keyPrefix` (`sp_` / `sp_apply_`) so both dialogs get distinct keys. Add `test/widget/features/purchases/order_applications_block_test.dart` for the fill, row error, footer error, 50-row refusal and the empty state ("Este proveedor no tiene órdenes por pagar…"). Needs T006, T020.
- [X] T022 [US1] Create `record_supplier_payment_dialog.dart` with `showRecordSupplierPaymentDialog(context, {int? fixedSupplierId, int? prefillOrderId, Decimal? prefillAmount})`, returning the new payment or `null`. A large `ResponsiveDialog` (full screen at Compact) with a `ResponsiveFormGrid`: Proveedor (`CatalogEntityPicker`, `'{code} — {name}'`, read-only when fixed), Método (`PaymentMethod.values` minus `na(0)` and `toBeDefined(99)`), Monto (`PaymentAmountField`), Fecha (date-time picker, `lastDate` now), Referencia (50), Notas (500), Sucursal (only for an administrator whose `auth.user.settings?.facilityId` is null and a non-cash method). Once a supplier is chosen, show the balance `FactStripRow` (owed / credit / net) from `supplierBalanceProvider`, then `OrderApplicationsBlock`, or the cutoff `InfoBanner` when `cutoff == null` (FR-011). Changing the supplier clears the A pagar amounts. Registrar is enabled and validation runs on press. On a refusal keep the typed values, show `FormErrorBanner` through `localizeSupplierPaymentProblem`, reload the balance, and drop rows whose order is no longer offered. A network or timeout failure shows the "unknown result" text. The dialog can't be dismissed while saving. With `prefillOrderId` and `prefillAmount`, prefill the amount and that order's application. This task builds the non-cash form only (T034 adds cash). Keys: `sp_record_supplier`, `sp_record_method`, `sp_record_amount`, `sp_record_date`, `sp_record_reference`, `sp_record_notes`, `sp_record_facility`, `sp_record_submit`. Needs T011, T021.
- [X] T023 [US1] In `supplier_payments_list_screen.dart`, add "Registrar pago" (`Key('supplier_payments_new')`, `FilledButton.icon`, shown only with Create on 21, short label "Pago" at Compact) to the filter bar's actions. On a returned payment it pushes `supplierPaymentPath`. Extend `supplier_payments_list_screen_test.dart` for presence with and without the right and the push. Needs T015, T022.
- [X] T024 [US1] Add `test/widget/features/purchases/record_supplier_payment_dialog_test.dart`: empty form; supplier picked (balance and orders shown); the fill; row and footer errors; the validation messages (supplier, method, amount, future date, admin facility); cutoff null (banner and no orders block, credit-only record); the supplier change clearing amounts; Create without Update still shows the orders block (Clarification Q1); success returns the payment; a server refusal keeps the input and shows the Spanish message; an unknown-result failure. Needs T022.

**Checkpoint**: US1 + US2 are the MVP: record, apply, find and open a payment.

---

## Phase 5: User Story 3 - Apply a payment's credit later (P2)

**Goal**: From a payment's detail, apply its remaining credit to one or more of the supplier's open orders.

**Independent Test**: Open a payment with credit, apply part of it to an order, and check the payment's credit and the order's balance both drop by that amount.

- [X] T025 [US3] Create `apply_supplier_payment_dialog.dart` in `lib/features/purchases/presentation/supplier_payments/`: `ApplySupplierPaymentDialog(payment)` with `OrderApplicationsBlock` (key prefix `sp_apply_`) bounded by `payment.credit`, loaded from `supplierBalanceProvider(payment.supplierId)`, the empty state when the supplier has no open orders, and the cutoff banner. Submit (`sp_apply_submit`) is disabled until there is at least one row and calls `apply` (1–50 rows). A refusal keeps the dialog open with the localized banner. Add `test/widget/features/purchases/apply_supplier_payment_dialog_test.dart`. Needs T021.
- [X] T026 [US3] In `supplier_payment_detail_screen.dart`, add "Aplicar" (`Key('sp_apply')`) to the action area, offered only per `SupplierPaymentAvailability` (Update 21, active, not legacy, credit above 0.01), opening `ApplySupplierPaymentDialog`. Extend `supplier_payment_detail_screen_test.dart` for the four absent cases in US3 scenario 3 and for the detail refreshing from the response. Needs T017, T025.

**Checkpoint**: US3 works from the detail.

---

## Phase 6: User Story 4 - Reverse an application or cancel a payment (P2)

**Goal**: With Delete on 21, reverse one live application or cancel a payment, each with a reason.

**Independent Test**: Reverse one application and check credit and the order's balance go back up. Cancel another payment and check every application shows reversed and its credit is 0.

- [X] T027 [P] [US4] In `lib/features/sales/presentation/payment/reversal_reason_dialog.dart`, add an optional `String? targetLabel` to `showReversalReasonDialog`. When given, it replaces the order line's text. Without it, every existing call site keeps its text. Extend `test/widget/features/sales/reversal_reason_dialog_test.dart` with a case for the label and confirm the existing cases still pass unchanged.
- [X] T028 [P] [US4] Create `cancel_supplier_payment_dialog.dart` in `lib/features/purchases/presentation/supplier_payments/`: `CancelSupplierPaymentDialog(payment)` showing the live applications' count and sum ("Se revertirán {count} aplicaciones ({sum})…" or "El pago quedará cancelado y no se puede deshacer."), a reason field (`Key('sp_cancel_reason')`, 1–500 after trim, with a counter), and the buttons "Volver" and "Cancelar pago" (`Key('sp_cancel_confirm')`, warning-styled, disabled until the reason is valid). A refusal keeps the dialog open with the localized banner. Add `test/widget/features/purchases/cancel_supplier_payment_dialog_test.dart` (with and without applications, empty and over-long reason, refusal). Needs T011.
- [X] T029 [US4] In `supplier_payment_detail_screen.dart`, add the ↶ action (`Key('sp_reverse_<applicationId>')`) on live application rows with Delete 21 (the action column is dropped without the right), calling `showReversalReasonDialog(context, amount:, orderId:, targetLabel:, submit:)` with `submit` going through the actions provider, and "Cancelar pago" (`Key('sp_cancel')`) before "Aplicar". Read the payment's cash session through `paymentCashSessionProvider`: when `end != null`, replace "Cancelar pago" with the closed note ("La caja de este pago ya se cerró; ya no se puede cancelar."). When the session can't be read, still offer cancel and let the server refuse. Extend `supplier_payment_detail_screen_test.dart` for reverse, cancel, a stale refusal reloading the detail, cash closed, unknown session, and no Delete right. Needs T026, T027, T028.

**Checkpoint**: US4 works. Payments can be corrected.

---

## Phase 7: User Story 5 - See and pay an order's balance from the order (P2)

**Goal**: A confirmed purchase order shows its total, paid and balance and its applications, and offers recording a payment or applying credit from there.

**Independent Test**: Open a confirmed order with a balance, record a payment from it, and check the order's balance and Pagos section update without leaving the order.

- [X] T030 [P] [US5] Create `apply_credit_to_order_dialog.dart` in `lib/features/purchases/presentation/supplier_payments/`: `ApplyCreditToOrderDialog` with a `RadioListTile` list of `supplierBalance.payments` (oldest first), an amount prefilled `min(credit, order balance)`, a "Máximo" bound, and a single `apply` request `{purchase_order, amount}` on the chosen payment. Add `test/widget/features/purchases/apply_credit_to_order_dialog_test.dart` (choice, prefilled amount, above-bound error, refusal). Needs T011.
- [X] T031 [US5] Create `lib/features/purchases/presentation/orders/order_payments_section.dart`: `OrderPaymentsSection(order)` (`Key('po_payments_section')`), watching `purchaseOrderPaymentsProvider(orderId)`. Counting: a `FactStripRow` (Total / Pagado / Saldo), the actions, and a `DataTableView` of applications (Pago via `SupplierPaymentLink`, Aplicado, Fecha, reversed chip). Not counting: the banner ("se confirmó antes del inicio de saldos", or the no-cutoff text when the supplier balance's `cutoff` is null). Error: an inline `ErrorBanner` with retry. Loading: a small progress indicator in the section. Actions: "Registrar pago" (`po_payments_record`, Create 21, balance above 0.01) calling `showRecordSupplierPaymentDialog(fixedSupplierId:, prefillOrderId:, prefillAmount: balance)`, staying on the order with the snackbar "Pago registrado."; and "Aplicar saldo a favor" (`po_payments_apply_credit`, Update 21, balance above 0.01 and the supplier has a payment with credit) opening `ApplyCreditToOrderDialog`. Add `test/widget/features/purchases/order_payments_section_test.dart` (counts, not counts, fully paid, cutoff null, error, no rights, both actions), and assert on each counting fixture that Total equals Pagado plus Saldo to the cent (SC-002). Needs T022, T030.
- [X] T032 [US5] In `lib/features/purchases/presentation/orders/purchase_order_detail_screen.dart`, render `OrderPaymentsSection` after `OrderReceiptsSection`, only for a `completed` order and a user with Read on 21. The cases live in `test/widget/features/purchases/order_payments_section_test.dart` (T031), which drives the real order detail, instead of extending `purchase_order_detail_screen_test.dart`: shown for a completed order with the right, absent for a draft or cancelled order, absent without Read on 21, and the rest of the order still rendering when the section errors. Needs T031.

**Checkpoint**: US5 works from the order.

---

## Phase 8: User Story 6 - Pay a supplier in cash from the drawer (P3)

**Goal**: With an open session, record a cash payment that belongs to the session, dated now.

**Independent Test**: With an open session, record a cash payment and check the session's expected cash dropped by its amount and the cut ticket lists it under "Pagos a proveedores".

- [X] T033 [P] [US6] In `lib/features/sales/presentation/expense_vouchers/voucher_session_banner.dart`, add a `purpose` parameter (`expenseVoucher` default, `supplierPayment`) that switches the no-session and stale texts only ("Para pagar en efectivo necesitas una sesión de caja abierta hoy. [Ir a cajas]" / "Tu sesión de caja {id} es de un día anterior. Ciérrala para pagar en efectivo. [Ver sesión]"). Extend `test/widget/features/sales/expense_vouchers/voucher_session_banner_test.dart` with the new purpose, and confirm 081's cases still pass unchanged. Needs T003.
- [X] T034 [US6] In `record_supplier_payment_dialog.dart`, add the cash branch (FR-009): watching `currentSessionControllerProvider`, a cash method with a valid session removes the Fecha row and the Sucursal field and shows an `InfoBanner` ("Sale de tu caja (sesión {id}) con la fecha y hora actuales. Para un gasto sin orden de compra, usa un ticket de gasto."). No session or a stale session shows `VoucherSessionBanner(purpose: supplierPayment)` and disables Registrar. Re-read the session right before posting (`ref.refresh(currentSessionControllerProvider.future)`) and send no `date`. Needs T022, T033.
- [X] T035 [US6] Extend `test/widget/features/purchases/record_supplier_payment_dialog_test.dart` with cash valid, none and stale (Registrar disabled), the date row hidden, the hint, no `date` on the request, and the admin-without-facility case (cash needs a session, the Sucursal field is absent for cash). Extend `supplier_payment_actions_test.dart` to confirm the current session is invalidated after a cash write. Needs T034.

**Checkpoint**: US6 works. All stories are done.

---

## Phase 9: Polish and cross-cutting

- [X] T036 [P] Add `test/integration/supplier_payments_live_test.dart`: reads always (list, filters, get, supplier balance, order payments). Writes only with `MBE_WRITE=true`: record a 1.00 non-cash payment as credit, then cancel it. The apply and reverse steps run only when the supplier balance has a `cutoff` and an order with a balance, and otherwise skip with a message (T002). Find a supplier at runtime, not by a hard-coded id. Needs T011.
- [X] T037 [P] Add `integration_test/supplier_payments_quickstart_test.dart`: the quickstart walkthrough (steps 1–11) on macOS, with the same cutoff skip and the macOS traps in memory (frame-stall watchdog, picker finders). Needs all stories.
- [X] T038 [P] Add large-text widget tests in `test/widget/features/purchases/` for the list, the record dialog and the detail at the largest text scale and at the Compact tier: no overflow, amounts and status never truncated (§V, §VI, quickstart step 13). Needs all stories.
- [X] T039 Final checks: `flutter analyze` clean; `dart format` on the changed files only; run the unit, widget and router tests listed in quickstart.md's "Automated checks" (without the `.env` defines); run `dart run build_runner build --delete-conflicting-outputs` once and revert any unrelated freezed drift; grep the new files for spacing literals, hand-rolled number or date formatting, and server prose (§III, §V).
- [X] T040 Run the quickstart against the dev tenant (steps 0–13) and record in this file what was exercised, what skipped (cutoff, a stale cash session) and what remains for a manual pass. Confirm SC-005 (Index, Details, NewPay, Delete→cancel each have an equivalent) and SC-006 (no action shown without its right). SC-004 is a manual check: after a cash payment, the session's expected cash and its cut ticket's "Pagos a proveedores" line. If the tenant's session is stale, record it as pending, not passed. Needs T036–T039. **Result (2026-12-13, mbe-ui#319):** all steps passed except step 10, whose navigator crash (mbe-ui#426) is fixed in PR #427. The write flow ran live for the first time (live test 21/21 with `MBE_SP_SUPPLIER=86`, after a cutoff was set on dev). Cash and the cut ticket (SC-004), rights with two scratch accounts, the two-tab refusal, SC-001 (about 31 s), large text and both languages passed by hand. Filed: mbe-ui#424, #425, #426, #428, #429. See `quickstart-results.md`.

---

## Dependencies and execution order

- **Phase order:** Phase 1 → Phase 2 → stories → Phase 9.
- **Phase 2 order:** T003 and T004 run in parallel. T005 needs T003. T006, T007 and T009 need T004 and run beside each other (T005 too). T008 needs T007. T010 needs T007. T016 (the detail controller, kept at its ID but placed in Phase 2) needs T010, and T011 needs T016.
- **Stories:**
  - US2 (T012–T015, T017–T019) needs Phase 2. T015 needs T013 and T014. T017 needs T013 and T016. T018 needs T015 and T017.
  - US1 (T020–T024) needs Phase 2, and T023 needs the list screen from T015.
  - US3 (T025–T026) needs T021 and the detail screen from T017.
  - US4 (T027–T029): T027 and T028 are independent, and T029 needs the detail screen after US3 (T026).
  - US5 (T030–T032) needs T022 (the record dialog) and T011.
  - US6 (T033–T035) needs T022.
- **Shared files** (see the cross-story notes) mean the detail-screen tasks T017 → T026 → T029 run in that order, the list-screen tasks T015 → T023, and the record-dialog tasks T022 → T034.
- **Polish:** T036 needs T011; T037 and T038 need every story; T039 needs everything; T040 last.

### Parallel opportunities

- Phase 2: T003 + T004; then T005, T006, T007 and T009 together.
- US2: T012, T013 and T019 are independent files and run together; T014 follows Phase 2.
- US1: T020 runs beside US2's tasks. US3's T025 and US4's T027 and T028 touch different files from the detail screen and can run beside other work.
- US5's T030 and US6's T033 are independent of the detail-screen chain.
- Phase 9: T036, T037 and T038 run together.

### Requirement coverage

| Requirement | Task |
|---|---|
| FR-001, FR-002 (nav, rights) | T009, T018, and the availability gate in every story's controls |
| FR-003 (list and facets) | T012, T014, T015 |
| FR-004, FR-005 (detail, legacy) | T016, T017 |
| FR-005a (supplier "Ver pagos") | T019 |
| FR-006, FR-007, FR-008 (record, balance, checks) | T006, T020–T022, T024 |
| FR-009 (cash) | T033–T035 |
| FR-010 (admin facility) | T022, T024, T035 |
| FR-011 (cutoff) | T022, T024, T025 |
| FR-012 (apply later) | T025, T026 |
| FR-013, FR-014 (reverse, cancel) | T027–T029 |
| FR-015, FR-016 (order section) | T030–T032 |
| FR-017 (cash cut) | no new UI (research R15); T040 checks the cut ticket |
| FR-018 (localized refusals) | T003, T005, and every dialog task |
| FR-019 (refresh after writes) | T011, T035 |
| SC-001–SC-006 | T040 (SC-001 timing and SC-004 cut, both manual), T017 and T031 (SC-002), T005 (SC-003), T040 (SC-005, SC-006) |

### Implementation strategy

1. **MVP:** Phase 1, Phase 2, US2 and US1. That lists, opens and records payments with applications. It's a mid-branch checkpoint, not a release: §VI forbids a list without filtering, and the filter drawer is part of US2, so the MVP is complete at that point. The order's Pagos section (US5) is how purchasing actually uses it, so it should land before the branch merges.
2. **Next:** US4 (reverse and cancel) and US3 (apply later), then US5 (the order section).
3. **Last:** US6 (cash), the least frequent and the only one that depends on the cash session.
4. After each story, run its tests and its slice of the quickstart before starting the next.

## Coverage notes (T039, T040, 2026-11-29)

FR-001 through FR-019 each have code and tests (see the coverage table above). SC-005: Index (list), Details (detail), NewPay (Registrar pago) and Delete (Cancelar pago) each have an equivalent, plus apply, reverse and the order's section. SC-006: every control follows `SupplierPaymentAvailability`, tested row by row. The scan of the new code found no spacing literals, hand-rolled number or date formatting, or server prose.

**What ran**
- `flutter analyze`: clean. `dart format` on the 58 changed files: no change.
- Full `flutter test` without the `.env` defines: 8,079 pass, 88 skipped. The 7 failures are all goldens of core widgets this branch doesn't touch (DataTableView, DateRangeFilterChip, label picker, brand header, Casa Maestra logo). That is the known golden drift on this machine's Flutter version; goldens are checked in CI only (mbe-ui#209).
- Live repository test, read-only (T036): every step passes. The dev tenant has only the 5 legacy payments and **no balance cutoff**.
- Device walkthrough on macOS, read-only (T037): steps 1, 2, 2b and 10 pass.
- The largest-text test (T038) found a real overflow on a phone, the orders block's header row, fixed with a `Wrap`.

**Not run, and why**
- **Write steps** of the live and device tests (`MBE_WRITE=true`): they leave a cancelled payment on the shared dev tenant, which can't be deleted, so they wait for the user's OK.
- **Apply, reverse, the order section and its two actions, live**: need `supplier_balance_cutoff` set on the tenant (a DB row) and an order confirmed after it. Covered by unit and widget tests meanwhile.
- **Cash, live** (quickstart step 9): needs an open cash session today; the tests never open one.
- **Rights with the other QA accounts** (step 11) and **SC-001 timing**: manual.
- **SC-004** (the cut ticket shows "Pagos a proveedores"): manual, needs a cash payment in an open session, then "Ver corte".

**Deviations from the plan**
- **Monto** is a plain amount `TextField`, not `PaymentAmountField`: that widget is the POS capture's headline field (hero type, fixed key), wrong for a form row.
- **Fecha** is a date picker with no time of day: today means "now" (the server's default), an earlier day is sent at noon (`// simplified:` in the code). Future dates can't be picked, so the "La fecha no puede ser futura." string was dropped.
- **"Cancelar pago"** in the detail is error-tinted; the dialog's confirm is the standard filled button, since `ResponsiveDialog` has no tone for its primary action.
- **Row errors** in the orders block are listed under the table, not inside the row, so the measured control band never grows.
- **SC-002** now says the identity holds for active payments: credit is 0 once a payment is cancelled or legacy.

