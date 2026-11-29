# Implementation Plan: Accounts Payable (Cuentas por pagar)

**Branch**: `084-accounts-payable` | **Date**: 2026-11-29 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/084-accounts-payable/spec.md` (mictlanix/mbe-roadmap#80)

## Summary

This adds Cuentas por pagar to the Compras group. It's the supplier-side twin of spec 083, built in the folder 083 set up for it (`lib/features/accounts/`):

- **Summary**: a server-sorted, paged list of suppliers with an open purchase order. It has totals, five aging buckets, utilization, and facets for sort, overdue and supplier. It's company-wide, with no facility, agent or scope parts. A band says from which date balances count, or that they start at go-live.
- **Supplier account**: a full screen with the supplier's figures, the open POs and the payments with credit. A per-order "Aplicar pago" goes through spec 082's `SupplierPaymentActions.apply`.
- **Statement**: the server PDF in the shared document viewer, and the core email dialog from 083, fed with the supplier's contacts.

The summary, account and email routes are in the generated client (`AccountsPayableApi`). The statement PDF route has the same typing defect as AR's (mbe-api#364), so it's fetched as raw bytes beside the customer one.

Planning changed one requirement. **FR-017** drops "currency mismatch": every PO and supplier payment is MXN, so the server has no such refusal (R8).

## Technical Context

**Language/Version**: Dart 3 / Flutter (stable channel pinned by the repo)

**Primary Dependencies**: flutter_riverpod + riverpod_generator, go_router, freezed, dio, the generated `mbe_api_client` (built_value), decimal, intl / flutter_localizations

**Storage**: N/A (online-only, §VII)

**Testing**:
- `flutter test`: unit tests, and widget tests with mocktail mocks and fakes.
- A live read-only repository test in `test/integration/`, run with `--dart-define-from-file=.env.settings --dart-define-from-file=.env`. The one email send is gated by `MBE_WRITE=true`.
- A macOS device walkthrough in `integration_test/`.

**Target Platform**: Desktop (macOS) and web. The Expanded tier comes first, with the Compact tier as in 083 (§VI).

**Project Type**: Flutter client app (one project)

**Performance Goals**:
- **Summary**: one request per page, with totals and cutoff in the same response.
- **Account**: one request. Folio links need no per-row lookup (R9).
- **Statement**: one request per open.

**Constraints**:
- UI text in Spanish, built from codes (§III).
- Money as `Decimal`, never recomputed (FR-018).
- Rights mirrored with `can(19 / Suppliers / PurchasesOrders / SupplierPayment, …)` (§IV).
- Never a facility parameter (FR-002).

**Scale/Scope**:
- 2 new screens, 2 new tables, 1 new filter sheet, 1 actions provider, 1 repository (3 methods).
- 1 nav destination (branch 45), 1 new `DocumentKind`.
- 22 new strings.
- 4 small changes to 083 code: a rename, a header flag, and two parameters plus a callback on the apply dialog.
- No new error codes.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result | How |
|---|---|---|
| **I. Feature-first layers** | Pass (couplings recorded) | **Placement**: `presentation/payables/` beside `receivables/`, in the shared `accounts` domain and data (R1). **New cross-feature imports**, all of shipped, tested code: accounts → purchases (`supplierPaymentActionsProvider`, `localizeSupplierPaymentProblem`, `supplierPaymentPath`, `purchaseOrdersPath`) and accounts → catalog (`supplierRepositoryProvider`, `SupplierListItem`). **Within the feature**: `payables/` imports four widgets from `receivables/`. Recorded in Complexity Tracking. |
| **II. Riverpod** | Pass | **Summary**: an autoDispose family controller keyed by filter. **Account**: an autoDispose family. **Writes**: in a `keepAlive` `payablesActionsProvider` that wraps 082's actions and adds two invalidations (R11). |
| **III. Contract-driven API** | Pass (one documented workaround) | **Calls**: the generated `AccountsPayableApi` for list, account and email. **Statement**: raw `Dio` bytes, because of mbe-api#364, in the same branch style as 083's (R12). **Errors**: none new. Every code reachable from these screens is already mapped by 082 and 083 ([contracts/error-messages.md](contracts/error-messages.md)). **Client checks**: the apply caps and recipients mirror the server's (unchanged from 083). |
| **IV. Deny-by-default RBAC** | Pass | **Gates**: the route and nav need Read 19. **Facet and contacts**: Suppliers read. **Links**: the folio link needs PurchasesOrders read, and the payment link SupplierPayment read. **Action**: ⊕ needs SupplierPayment update. Each is absent without its right (data-model "Action availability"). **Facility**: none. The server is company-wide, and the UI adds no restriction (FR-002). |
| **V. Material 3 / formatting** | Pass | **Shared components**: reused as in 083 (`CatalogFilterBar`, `showCatalogFilterSheet`, `DataTableView`, `CatalogPagination`, `CatalogListStateView`, `FactStripRow`, `CompactField`, `InfoBanner`, `ResponsiveDialog`, `CatalogEntityPicker`, `RecordIdText`, `DocumentActions.preview`). **Formatting**: money, dates and percent go through `formattersProvider`. **Largest text**: quickstart step 10. |
| **VI. List and record surface** | Pass | **Summary**: a filter row with no search, the cutoff band in 083's scope-band slot, totals, a table and pagination. **Account**: a full screen with two collections and a URL. **Rows**: no Edit icon or View toggle (document reading, as in 083). Order rows carry one ⊕. **AppBar**: no actions. **Never truncated**: money, PO number and balance. |
| **VII. Online-only** | Pass | The statement is server-rendered. Nothing is cached past provider lifetimes. |

**Post-design re-check (after Phase 1)**: Pass.
- **083 code changes stay additive.** There are four: the rename (R2), `showScopeNote` (default on), and `orderLabel` / `side` (defaults keep AR's behaviour) plus `onApply` on the apply dialog. The receivables call site passes its old write as `onApply`, and 083's tests run unchanged apart from the rename.
- **No shared core widget changes.**
- **Two shared document files** each gain a payables entry beside the customer one.

## Project Structure

### Documentation (this feature)

```text
specs/084-accounts-payable/
├── plan.md              # This file
├── research.md          # Phase 0: decisions R1–R16
├── data-model.md        # Phase 1: AccountsPage + supplier-side field reading, availability
├── quickstart.md        # Phase 1: step 0 cutoff check, qa084payables, commands, 11 steps
├── contracts/
│   ├── ui-contract.md       # routes, nav, screens, dialogs, keys, changed shared code
│   ├── repository.md        # PayablesRepository ↔ endpoints, providers, reuse
│   └── error-messages.md    # no new codes; 22 screen strings
└── tasks.md             # Phase 2 (/speckit-tasks)
```

### Source Code (repository root)

```text
lib/features/accounts/
├── domain/
│   ├── entities/party_account.dart                  # ReceivablesPage → AccountsPage, + cutoff (R2)
│   └── repositories/payables_repository.dart        # new
├── data/
│   ├── party_account_mapper.dart                    # mapPage fills cutoff
│   └── payables_repository_impl.dart                # new, payablesRepositoryProvider
└── presentation/
    ├── receivables/
    │   ├── receivable_account_header.dart           # + showScopeNote
    │   ├── apply_payment_to_order_dialog.dart       # + orderLabel, + side, onApply replaces the internal write
    │   └── receivable_account_screen.dart           # passes its write as onApply
    └── payables/                                    # new
        ├── payables_paths.dart
        ├── payables_summary_screen.dart
        ├── payables_summary_controller.dart
        ├── payables_filter_sheet.dart               # sort + Solo vencidos + Proveedor (Suppliers read)
        ├── payable_account_screen.dart
        ├── payable_account_provider.dart
        ├── payable_orders_table.dart                # PO number link, Sin recepción, receipts, ⊕
        ├── payable_payments_table.dart
        ├── payables_actions.dart                    # apply → SupplierPaymentActions + invalidations
        └── payable_statement_email.dart             # core dialog with supplier contacts

lib/core/documents/domain/document_kind.dart             # + supplierStatement
lib/core/documents/data/document_source_impl.dart        # + raw-bytes branch (mbe-api#364)
lib/app/router/app_router.dart                           # branch 45, account route, _routeGate clause
lib/core/navigation/nav_destinations.dart                # NavBranch.accountsPayable = 45, Compras after supplier-payments
lib/l10n/app_es.arb, app_en.arb                          # 19 strings
tool/seed_test_accounts.py                               # qa084payables (+ ACCOUNTS_PAYABLE constant if missing)

test/unit/features/accounts/        # payables mapper/cutoff, repository, controller, availability, actions; rename in fakes
test/widget/features/accounts/      # payables summary states, drawer by rights, account, apply via onApply, header without note, large text, compact
test/unit/core/documents             # supplierStatement bytes path
test/unit/core/navigation, test/unit/app/router
test/integration/accounts_payable_live_test.dart
integration_test/accounts_payable_quickstart_test.dart
```

**Structure Decision**: payables is a sibling presentation folder in the shared `accounts` feature, as 083's plan anticipated. Routes go under `/purchases/payables`, and branch index 45 is appended after 083's 44.

## Phase 0 and Phase 1 outputs

- [research.md](research.md): decisions R1–R16:
  - sharing and the rename, placement;
  - filter, facets, scope, cutoff states, currency;
  - order columns and links, payments, apply;
  - statement and email, repository, strings, rights, tests.
- [data-model.md](data-model.md): the changed page entity, how the shared fields read on the supplier side, and action availability.
- [contracts/](contracts/): UI, repository, error codes and strings.
- [quickstart.md](quickstart.md): the step-0 cutoff check, the rights-limited seed account, commands and the 11-step walkthrough.

**Found while planning:**
- **The test tenant's cutoff is unset** (probed read-only 2026-11-29: `total 0, cutoff null`). No API sets it; it's a DB row. The populated path is proved by widget tests until a tenant has a cutoff by agreement (R16).
- **POs carry no serial or facility in the AP detail**, so the order number is the PO id via `RecordIdText` (R9). The apply dialog therefore needs an `orderLabel`.
- **Every PO and supplier payment is MXN** (spec 032), so the currency filter is a no-op and FR-017 drops its currency refusal (R8).
- **Four reused AR strings say "pedido"**, so they get `payable*` twins chosen by a `side` parameter. The AR copy is unchanged.
- **The AP list sends `scope` as always company-wide**, and `credit` equals the 082 supplier balance (SC-002).

## External dependencies

- **Blocking**: none.
- **mbe-api#364** (open): the statement PDF typing. The raw-bytes workaround applies until it's fixed.
- **Tenant cutoff**: needed only for live checks of the populated path (quickstart steps 3–7). Setting it is a company-wide DB change, agreed before it's done.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| §VI row rules read as catalog-only. Rows have no Edit icon or View toggle, and order rows carry one ⊕. | A payable is a server-computed view, not a record. This is the document reading of specs 056–083. | An Edit icon would open a form with nothing to change. |
| §I: accounts imports purchases (`supplierPaymentActionsProvider`, `localizeSupplierPaymentProblem`, the PO and supplier-payment paths) and catalog (`supplierRepositoryProvider`, `SupplierListItem`). | Applying is 082's write and refresh, and the refusal override is 082's. The picker and contacts are the supplier catalog's. | **Copies** drift from 082's invalidation list. **Moving them to `core/`** relocates shipped code for one consumer. |
| `payables/` imports four widgets from `receivables/` (totals strip, utilization cell, account header, apply dialog) instead of a `shared/` folder. | They're party-neutral already, and need only additive parameters. | Moving and renaming four shipped files and their tests changes no behaviour. It's left until a third consumer appears (R1). |
| §I: payables imports `purchaseOrdersPath` from `purchases/presentation/orders/purchase_order_detail_screen.dart`, a screen file, with `show purchaseOrdersPath`. | The constant is declared only there, and the order rows link to it (R9). | A new `purchase_orders_paths.dart` would move shipped code (the screen, the router and their imports) for one consumer. The `show` import brings in no symbol but the constant. |
| §III: the statement PDF is fetched with raw `Dio`. | The server declares the route as JSON (mbe-api#364), so the generated method can't read a PDF. | Hand-patching the generated client is lost on regeneration. |
| §VI "a filter row, a list, and pagination": the summary adds a cutoff band and a totals strip. | Before go-live, the band is the only thing that explains an empty view (FR-007, SC-008). The totals are what treasury reads first (FR-004). | A footer total hides on long pages. An empty list with no reason looks broken. |
