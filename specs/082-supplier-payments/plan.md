# Implementation Plan: Supplier Payments (Pagos a proveedores)

**Branch**: `082-supplier-payments` | **Date**: 2026-11-28 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/082-supplier-payments/spec.md` (mictlanix/mbe-roadmap#75)

## Summary

This adds supplier payments to the Compras group, at the level of control customer payments already have:

- **Pagos a proveedores:** a list with facets, and a payment detail that shows applications, applies leftover credit, reverses an application and cancels the payment.
- **Registrar pago:** a dialog that records a payment and spreads it over the supplier's open orders, oldest first, in one request. A cash payment comes out of the caller's open session.
- **Purchase order detail:** a Pagos section with total, paid and balance, plus "Registrar pago" and "Aplicar saldo a favor".
- **Supplier record:** a "Ver pagos" link to the filtered list.

Every route is already in the generated client (`SupplierPaymentsApi`, `PurchaseOrdersApi.getPurchaseOrderPayments…`), so nothing blocks the work. There are no mbe-api dependencies.

Planning changed one spec requirement. The cash cut's "Pagos a proveedores" figure exists only on the server-rendered cut ticket, so FR-017 now relies on that ticket and adds no on-screen figure (research R15, spec Clarifications).

## Technical Context

**Language/Version**: Dart 3 / Flutter (stable channel pinned by the repo)

**Primary Dependencies**: flutter_riverpod + riverpod_generator, go_router, freezed, dio, the generated `mbe_api_client` (built_value), decimal, intl / flutter_localizations

**Storage**: N/A (online-only, §VII)

**Testing**:
- `flutter test`: unit tests, and widget tests with mocktail mocks.
- A live repository test in `test/integration/`, run with `--dart-define-from-file=.env.settings --dart-define-from-file=.env`. Writes are gated by `MBE_WRITE=true`, and the apply steps skip without a cutoff.
- A macOS device walkthrough in `integration_test/`.

**Target Platform**: Desktop (macOS) and web. The Expanded tier comes first, with Compact layouts drawn (§VI).

**Project Type**: Flutter client app (one project)

**Performance Goals**:
- Each screen loads in one round trip, plus one supplier-balance read where a supplier is known. That means the record form after choosing a supplier, and the order section when it offers "Aplicar saldo a favor".
- After each write the detail shows the server's response with no extra GET (R16).

**Constraints**:
- UI text in Spanish, built from codes (§III).
- Money as `Decimal` at 2 decimals, never `double`.
- Rights mirrored with `can(21, …)`, `can(20, read)` and `can(44, read)` (§IV).
- No facility restriction beyond the server's.
- Pagination and the filter drawer on the list, with no search (the endpoint has none) (§VI).

**Scale/Scope**:
- 2 new screens (list, detail), 5 dialogs (record, apply, apply credit to order, cancel, plus the shared reverse dialog).
- 1 nav destination.
- 3 changed screens (order detail, supplier record, plus a parameter on each of two shared sales widgets).
- 8 repository methods over 8 endpoints, 10 new error codes, 1 contextual override.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result | How |
|---|---|---|
| **I. Feature-first layers** | Pass (couplings recorded) | **New files:** `lib/features/purchases/` gains `domain/entities/supplier_payment.dart`, `domain/supplier_payment_rules.dart`, `domain/repositories/supplier_payment_repository.dart`, `data/supplier_payment_repository_impl.dart` and `presentation/supplier_payments/`. **New cross-feature imports:** purchases → sales (`current_session_controller.dart`, `cashSessionRepositoryProvider`, `VoucherSessionBanner`, `showReversalReasonDialog`, `PaymentReversedChip`), and catalog → purchases (`supplierPaymentsPath`). Recorded in Complexity Tracking. |
| **II. Riverpod** | Pass | **Controllers:** list and detail are `@riverpod` controllers. **Reads:** supplier balance, order payments and the payment's cash session are autoDispose `FutureProvider.family`s. **Writes:** they live in a `keepAlive` `supplierPaymentActionsProvider` returning `AppError?`. It puts the response into the detail and invalidates the list, the balance, the touched orders' sections and, for cash, the current session (R16). |
| **III. Contract-driven API** | Pass | The generated `SupplierPaymentsApi` and `PurchaseOrdersApi` only. 10 new codes in [contracts/error-messages.md](contracts/error-messages.md) with `es` and `en`. One contextual override for `purchase_order.not_confirmed`, whose shared text is print-specific; 080's text stays. Client validation mirrors the server's 422 rules (amount, date, reference, notes, facility). |
| **IV. Deny-by-default RBAC** | Pass | **Gates:** the route and nav are gated by Read 21. **Actions:** each is gated by its right on 21 (Create also covers applications at record time, Clarification Q1). Each is absent without its right ([data-model.md](data-model.md#action-availability)). **Links:** the order link needs Read 20, the session link and closed check need Read 44, and the pickers need read on their catalogs. **Facility:** no limit, as on the server. The only *disabled* control is Registrar on a cash method without a valid session, which is state, not rights (081 precedent). |
| **V. Material 3 / formatting** | Pass | **Shared components:** `CatalogFilterBar`, `DataTableView`, `CatalogPagination`, `CatalogListStateView`, `StatusChip`, `FactStripRow`, `ResponsiveFormGrid`, `ResponsiveDialog`, `CatalogEntityPicker`, `DateRangeFilterChip`, `InfoBanner`, `ErrorBanner`, `FormErrorBanner`, `RecordIdText`, `RecordFormActions.leading`, `PaymentAmountField`. **Formatting:** money and dates go through `formattersProvider`. **Largest text** is checked by quickstart step 13. |
| **VI. List and record surface** | Pass (one measured band) | **List:** a filter row with no search (§VI: omit it), a table, and pagination. Every facet is in the drawer, and create is toolbar-only. **Surface:** a full detail at `/purchases/supplier-payments/:id`, because it owns applications and is linked to. **Rows:** no Edit icon and no View toggle (document reading, 056–080). The application rows carry one direct icon (↶). **AppBar:** no actions, and Cancelar pago / Aplicar sit in the body action area. **Measured band:** the editable A pagar cell gets a measuring widget test for symmetric padding and baseline (R7). **Never truncated:** amounts, ids and status. |
| **VII. Online-only** | Pass | Nothing is cached. The cut ticket is server-rendered and already shows the figure (R15). The server has no payment document, so there's no print. |

**Post-design re-check (after Phase 1)**: Pass.
- **No shared widget is added**, and `core/widgets/` is unchanged.
- **Two shared sales widgets gain an optional parameter each**, defaulting to their current text: `showReversalReasonDialog.targetLabel` and `VoucherSessionBanner.purpose`.
- **Other shared changes** are ones §III and §IV require: the nav tree, the router, the error codes and the `.arb` strings.
- **The cash cut** needed a spec change rather than a constitution exception.

## Project Structure

### Documentation (this feature)

```text
specs/082-supplier-payments/
├── plan.md              # This file
├── research.md          # Phase 0: decisions R1–R18
├── data-model.md        # Phase 1: entities, filter, validation, states, action availability
├── quickstart.md        # Phase 1: validation walkthrough (step 0: the cutoff)
├── wireframes.md        # Drawn before the plan; open questions resolved below
├── contracts/
│   ├── ui-contract.md       # routes, nav, screens, dialogs, keys, changed screens
│   ├── repository.md        # SupplierPaymentRepository ↔ endpoints, providers
│   └── error-messages.md    # codes → es/en, override, screen-side texts
└── tasks.md             # Phase 2 (/speckit-tasks)
```

### Source Code (repository root)

```text
lib/features/purchases/
├── domain/
│   ├── entities/supplier_payment.dart                # SupplierPaymentSummary, SupplierPayment, SupplierPaymentApplication, PurchaseOrderPayments, OrderPaymentApplication, SupplierBalance, SupplierBalanceOrder, BalancePayment, SupplierPaymentPage, SupplierPaymentStatus
│   ├── supplier_payment_rules.dart                   # parseAmount, spreadOldestFirst, validateApplications (R8)
│   └── repositories/supplier_payment_repository.dart
├── data/
│   └── supplier_payment_repository_impl.dart         # supplierPaymentRepositoryProvider, mapping, Amount1 + PaymentMethod wire
└── presentation/
    ├── supplier_payments/
    │   ├── supplier_payments_paths.dart              # supplierPaymentsPath, supplierPaymentPath(id)
    │   ├── supplier_payments_list_screen.dart
    │   ├── supplier_payments_list_controller.dart
    │   ├── supplier_payments_filter.dart             # facets ↔ URL
    │   ├── supplier_payment_detail_screen.dart
    │   ├── supplier_payment_detail_controller.dart
    │   ├── supplier_payment_actions.dart             # create, apply, reverse, cancel + invalidations
    │   ├── supplier_payment_availability.dart        # rights × state (data-model table)
    │   ├── supplier_payment_providers.dart           # supplierBalanceProvider, purchaseOrderPaymentsProvider, paymentCashSessionProvider
    │   ├── supplier_payment_link.dart                # SupplierPaymentLink
    │   ├── supplier_payment_status_chip.dart
    │   ├── localize_supplier_payment_problem.dart    # the not_confirmed override
    │   ├── record_supplier_payment_dialog.dart
    │   ├── order_applications_block.dart             # shared by record + apply: table, fill, footer
    │   ├── application_amount_cell.dart             # R7
    │   ├── apply_supplier_payment_dialog.dart
    │   ├── apply_credit_to_order_dialog.dart
    │   └── cancel_supplier_payment_dialog.dart
    └── orders/
        ├── order_payments_section.dart               # new (FR-015, FR-016)
        └── purchase_order_detail_screen.dart         # adds the section after receipts

lib/features/catalog/presentation/supplier_form.dart                          # "Ver pagos" in RecordFormActions.leading
lib/features/sales/presentation/payment/reversal_reason_dialog.dart          # optional targetLabel
lib/features/sales/presentation/expense_vouchers/voucher_session_banner.dart # optional purpose
lib/app/router/app_router.dart                          # branch 43, detail route, _routeGate clause
lib/core/navigation/nav_destinations.dart               # NavBranch.supplierPayments = 43 in 'purchases'
lib/core/errors/localize_problem.dart                   # 10 new codes
lib/l10n/app_es.arb, app_en.arb                         # screen strings + error messages

test/unit/features/purchases/        # repository impl, rules, filter, list/detail controllers, actions, availability (supplier_payment_fixtures.dart)
test/widget/features/purchases/      # list, record dialog states, detail states, apply/cancel dialogs, order section, amount cell measuring, large text
test/widget/features/sales/          # reversal_reason_dialog targetLabel; voucher_session_banner purpose
test/widget/features/catalog/        # supplier_form "Ver pagos"
test/unit/core/navigation, test/unit/app/router, test/unit/core/errors/catalog_coverage_test.dart
test/integration/supplier_payments_live_test.dart
integration_test/supplier_payments_quickstart_test.dart
```

**Structure Decision**: Extend `lib/features/purchases/` with a `presentation/supplier_payments/` folder. Its domain and data sit beside the orders'. Routes go under `/purchases`, and branch index 43 is appended after 081's 42.

## Phase 0 and Phase 1 outputs

- [research.md](research.md): decisions R1–R18:
  - placement, surface and identifier, names, status, list;
  - recording, the per-row amount, rules, applying later, applying credit from the order;
  - the cash session, reverse and cancel, the order section, the supplier link, the cash cut;
  - refresh, errors, tests.
- [data-model.md](data-model.md): entities, filter, validation, state transitions, action availability.
- [contracts/](contracts/): UI, repository, error messages.
- [quickstart.md](quickstart.md): commands, a step-0 cutoff check, and the 13-step walkthrough.

**Wireframe open questions settled here:**
- 1: a widget cell plus a measuring test (R7);
- 2: parameterise the shared reverse dialog (R12);
- 3: no creator or applier column (R3);
- 4: read the session with Read 44, else let the server refuse (R11);
- 5: every facility (R5);
- 6: the reason isn't shown (R12);
- 7: reverse only on the payment (R12);
- 8: the cut ticket only, and the spec was amended (R15).

The wireframe's `<code>-<serial>` folio is replaced by the payment id, with the serial as a fact (R2).

## External dependencies

- **None blocking.**
- **Dev tenant `supplier_balance_cutoff`:** if it's NULL, applying can't be exercised live. Quickstart step 0 checks it, and the live and device tests skip the apply steps with a message.
- **Optional follow-up, not filed:** an mbe-api request for `supplier_payments_total` and `expenses_total` on `CashSessionResponse` (on-screen cut figures), and for `creator_name` / `applier_name` on payments.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| §VI row rules read as catalog-only. Payment rows have no Edit icon or View toggle, and application rows carry one ↶. | A payment is never edited (the server refuses edits; fix by cancel and re-record). This is the document reading recorded in specs 056–080. | An Edit icon and View toggle would open a form with nothing to change. |
| §I: purchases imports sales's `currentSessionControllerProvider`, `cashSessionRepositoryProvider`, `VoucherSessionBanner`, `showReversalReasonDialog` and `PaymentReversedChip`. Catalog imports `supplierPaymentsPath` from purchases. | A cash supplier payment belongs to the caller's cash session, which sales owns. The reverse dialog and reversed chip are exactly what 059 shipped. The supplier link needs the route in one place. | **Copies** of the session check, banner, dialog and chip drift from the cash rules (stale sessions, spec 047). **Moving them to `core/`** relocates shipped sales code for one consumer. Promote them when a third feature needs a session-bound write. |
| Two shared sales widgets each gain an optional parameter (`targetLabel`, `purpose`). | The texts name a sales order and an expense voucher. Supplier payments need "orden de compra" and "pagar en efectivo". | A purchases copy of each duplicates the busy and error handling that 059 and 081 tested. The defaults keep every existing call site's text. |
