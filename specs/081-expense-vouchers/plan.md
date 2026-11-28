# Implementation Plan: Expense Vouchers (Tickets de gasto)

**Branch**: `081-expense-vouchers` | **Date**: 2026-11-28 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/081-expense-vouchers/spec.md` (mictlanix/mbe-roadmap#73)

## Summary

This adds petty-cash expense vouchers to the Operación group, right after Cortes de caja. The feature has three parts:

- **Tickets de gasto list**: filters for Mostrar (mine/all), state, creator, dates, and facility for administrators. There is no search, because the API has none.
- **Voucher detail**: the creator edits a draft in place (notes, lines), then confirms it into their open session or cancels it. A user with Delete on 82 voids a confirmed voucher with a reason while its session is open. A confirmed voucher prints the server's ticket.
- **Create**: "Nuevo ticket" creates the draft at once and opens it.

Every route is already in the generated client (`ExpenseVouchersApi`), so nothing blocks the work and no mbe-api issue is needed. The feature lives in `lib/features/sales/`, beside the cash session code it reads. It adds a `DocumentKind` for the ticket and four error codes.

## Technical Context

**Language/Version**: Dart 3 / Flutter (stable channel pinned by the repo)

**Primary Dependencies**: flutter_riverpod + riverpod_generator, go_router, freezed, dio, the generated `mbe_api_client` (built_value), decimal, intl / flutter_localizations, printing (via `lib/core/documents/`)

**Storage**: N/A (online-only, §VII)

**Testing**:
- `flutter test`: unit tests, plus widget tests with mocktail mocks;
- a live repository test in `test/integration/`, whose writes are gated by `MBE_WRITE=true` and an open session on the account;
- a macOS device walkthrough in `integration_test/`.

**Target Platform**: Desktop (macOS) and web, Expanded tier first (§VI)

**Project Type**: Flutter client app (one project)

**Performance Goals**: The list loads in one round trip. The detail loads the voucher, then its session in parallel with the caller's current session. After each write the screen shows the server's response with no extra GET (SC-001: a one-line voucher in under a minute).

**Constraints**:
- §III: Spanish UI text built from codes.
- §V: one formatting surface (money, dates).
- §IV: rights mirrored with `can(82|81|6, …)` and `isAdministrator`.
- §VI: pagination and the filter drawer on the list, with no search slot.
- A stale session blocks create and confirm, as in POS and refunds (R5).

**Scale/Scope**:
- 2 screens (list, detail) and 6 dialogs;
- 1 nav destination;
- 10 repository methods over 10 endpoints, plus the ticket through `lib/core/documents/`;
- 4 new error codes and 1 new `DocumentKind`.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Result | How |
|---|---|---|
| **I. Feature-first layers** | Pass (convention recorded) | Everything is inside `lib/features/sales/` (domain, data, `presentation/expense_vouchers/`). It reuses the sales cash-session repository and controller. It reads the catalog's `expenseRepositoryProvider`, `employeeRepositoryProvider` and `facilityDisplayNameProvider`, as other features do. No new cross-feature import beyond the catalog. Those providers are declared in `data/*_impl.dart` files, so presentation imports a `data` file for the provider. This is the repo's established convention (080 and earlier), not new here, and is mentioned in the PR notes. |
| **II. Riverpod** | Pass | The list and detail are `@riverpod` controllers. The detail state holds the voucher, its `CashSession?` and, for an own draft, the caller's `CurrentSession`. Writes live in a `keepAlive` `expenseVoucherActionsProvider` that returns `AppError?`, publishes the response into the detail and invalidates the list (080 pattern). |
| **III. Contract-driven API** | Pass | Only the generated `ExpenseVouchersApi`. Clearing sends `''`, because the generated update models drop `null` (R8, 080 precedent). The 4 new codes are in [contracts/error-messages.md](contracts/error-messages.md), with `es` and `en`. |
| **IV. Deny-by-default RBAC** | Pass | The route and nav entry are gated by Read on 82. Every action is absent without its right ([data-model.md](data-model.md#action-availability)). The creator picker needs Read on 6, Agregar gasto needs Read on 81, and Sucursal is for administrators only. The client mirrors creator ownership. Facility scoping is the server's. |
| **V. Material 3 / formatting** | Pass | Shared components: `CatalogFilterBar`, `showCatalogFilterSheet`, `DataTableView`, `CatalogPagination`, `CatalogListStateView`, `StatusChip`, `FactStripRow`, `ResponsiveFormGrid`, `InfoBanner`, `ErrorBanner`, `FormErrorBanner`, `CatalogEntityPicker`, `DateRangeFilterChip`, `ResponsiveDialog`, `RecordIdText`, `buildCatalogRowActions`, `documentActionsProvider`. Money and dates go through `formattersProvider`. Large text is checked (quickstart step 15). |
| **VI. List and record surface** | Pass (document reading recorded) | **List**: a filter row (no search, because the endpoint has none; badged filters button; Nuevo ticket), a table and pagination. Every facet is in the drawer. Nuevo ticket shows its disabled state with an `InfoBanner` reason. **Control bands**: only the shared `CatalogFilterBar`, which `catalog_filter_bar_test.dart` already measures. **Surface**: a full detail at `/sales/expense-vouchers/:voucherId`, because it owns lines and needs a URL. **Rows**: no Edit icon or View toggle (document reading). Draft line rows carry ✎ 🗑. **AppBar actions**: none. **Delete**: none; cancel and void are status actions in the action area. |
| **VII. Online-only** | Pass | The ticket PDF is rendered by mbe-api and previewed through `lib/core/documents/`. No caching. |

**Post-design re-check (after Phase 1)**: Pass. The design adds no shared widget and doesn't change `DataTableView` or `StatusChip`. The shared changes are the ones §III, §IV and §VII require: the nav tree, the router, `DocumentKind` and its source arm, the 4 error messages, and the `.arb` strings. One spec assumption changes: a stale session no longer counts as open for create and confirm (R5). The spec's Assumptions are updated to match.

## Project Structure

### Documentation (this feature)

```text
specs/081-expense-vouchers/
├── plan.md              # This file
├── research.md          # Phase 0: decisions R1–R14
├── data-model.md        # Phase 1: entities, filters, states, action availability
├── quickstart.md        # Phase 1: validation walkthrough
├── wireframes.md        # Drawn before the plan; open questions resolved below
├── contracts/
│   ├── ui-contract.md       # routes, nav, screens, dialogs, shared changes
│   ├── repository.md        # ExpenseVoucherRepository ↔ endpoints, refusals
│   └── error-messages.md    # new error codes + screen messages, es/en
└── tasks.md             # Phase 2 (/speckit-tasks)
```

### Source Code (repository root)

```text
lib/features/sales/
├── domain/
│   ├── entities/expense_voucher.dart                 # ExpenseVoucherState, ExpenseVoucherSummary, ExpenseVoucher, ExpenseVoucherLine, ExpenseVoucherPage
│   ├── expense_voucher_amount.dart                   # validateVoucherAmount(String)  (US1 #6)
│   └── repositories/expense_voucher_repository.dart
├── data/
│   └── expense_voucher_repository_impl.dart          # expenseVoucherRepositoryProvider, mapping, DioException→AppError
└── presentation/expense_vouchers/
    ├── expense_vouchers_list_screen.dart             # expenseVouchersPath = '/sales/expense-vouchers'
    ├── expense_vouchers_list_controller.dart
    ├── expense_vouchers_filter.dart                  # mine, status, creator, facility, dates in the URL
    ├── expense_voucher_detail_screen.dart
    ├── expense_voucher_detail_controller.dart        # voucher + its session + caller's session
    ├── expense_voucher_actions.dart                  # create, notes, lines, confirm, cancel, void
    ├── expense_voucher_availability.dart             # rights × state × session (data-model table)
    ├── expense_voucher_status_chip.dart              # StatusChip over the four states
    ├── voucher_session_banner.dart                   # no session / stale / moves-into banners
    ├── voucher_facility_name.dart                    # facilityDisplayNameProvider text
    ├── voucher_current_employee.dart                 # currentEmployeeIdProvider (from authProvider)
    ├── expense_line_dialog.dart                      # add + edit, category prefill
    ├── voucher_notes_dialog.dart
    └── voucher_dialogs.dart                          # remove line, confirm, cancel, void prompts

lib/core/documents/domain/document_kind.dart          # DocumentKind.expenseVoucher
lib/core/documents/data/document_source_impl.dart     # its print arm
lib/app/router/app_router.dart                        # branch 42, detail route, _routeGate clause
lib/core/navigation/nav_destinations.dart             # NavBranch.expenseVouchers = 42 in 'operation' after cash-sessions
lib/core/errors/localize_problem.dart                 # 4 new codes
lib/l10n/app_es.arb, app_en.arb                       # screen strings + error messages

test/unit/features/sales/expense_vouchers/            # repository impl, amount, filter, controllers, actions, availability (expense_voucher_fixtures.dart)
test/widget/features/sales/expense_vouchers/          # list, detail states, dialogs, large text (expense_vouchers_harness.dart)
test/unit/core/documents/                             # DocumentKind.expenseVoucher
test/integration/expense_vouchers_live_test.dart
integration_test/expense_vouchers_quickstart_test.dart
```

**Structure Decision**: The screens go in a new `presentation/expense_vouchers/` folder under `lib/features/sales/`, with domain and data files at that feature's top level, as its other documents have. Routes are under `/sales`. The branch index 42 is appended after 080's 41.

## Phase 0 and Phase 1 outputs

- [research.md](research.md): R1–R14 (placement, surface, names, status, creating and the stale session, sessions, lines, notes, confirm, cancel and void, print, list, errors, tests).
- [data-model.md](data-model.md): entities, filters, state transitions, action availability.
- [contracts/](contracts/): UI, repository, error messages.
- [quickstart.md](quickstart.md): commands and the 15-step walkthrough.

Wireframe open questions settled here: 1 (facility name, R3), 4 (disabled Nuevo ticket plus a banner, R5), 5 (notes dialog, R8), 8 (fetch the voucher's session, R6), 9 (prefill only an empty or untouched note, R7) and 10 (no automatic print, R9). Settled by `/speckit-clarify`: 2, 3, 6 and 7.

## External dependencies

None. mbe-api spec 032 (roadmap#72) is shipped, and the generated client has every route.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| §VI row rules read as catalog-only: list rows have no Edit icon or View toggle, and draft line rows carry ✎ 🗑. | A voucher is a document with a lifecycle. It is editable only as a draft, and only by its creator, in place on its detail. This is the reading recorded in specs 056–080. | A row Edit icon and View toggle would lead, for every confirmed, cancelled or voided voucher, and for every voucher someone else created, to a form with nothing to change. |
