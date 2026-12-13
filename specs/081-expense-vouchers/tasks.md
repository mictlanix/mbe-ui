---
description: "Task list for 081-expense-vouchers"
---

# Tasks: Expense Vouchers (Tickets de gasto)

**Input**: Design documents from `specs/081-expense-vouchers/`

**Prerequisites**: plan.md, spec.md (with its Clarifications), research.md (R1–R14), data-model.md, contracts/ui-contract.md, contracts/repository.md, contracts/error-messages.md, quickstart.md, wireframes.md

**Tests**: The spec doesn't ask for a test suite as such, but the constitution's quality gates require tests. Test tasks sit inside each story, after the code they cover.

**Organization**: Grouped by user story (US1–US5, spec.md). US1 (record an expense) and US2 (void) are P1 and together are the MVP. US3 (find vouchers) and US4 (print) are P2. US5 (cancel a draft) is P3. Phase 2 holds what two or more stories share.

**Deviations from the spec's story order**: the list and the detail screen are where every story lands, so each grows story by story (see the shared-files note). The only way to start a voucher is the list's "Nuevo ticket" button, so US1 builds the list's default view (table, pagination, the button, the session banners). US3 adds what makes it searchable: the filter drawer. The list controller already maps every filter in US1, because the filter object is built in Phase 2.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: parallelizable (different files, no dependency on an incomplete task)
- **[Story]**: US1 record · US2 void · US3 find · US4 print · US5 cancel

## Cross-story notes

- **Shared files.** Do these sequentially, not in parallel:
  - `lib/features/sales/presentation/expense_vouchers/expense_voucher_detail_screen.dart`: T017 (US1) creates it with the header, banners, lines table, totals, Agregar gasto, ✎ Notas, line ✎ 🗑 and Confirmar. T020 (US2) adds Anular ticket and the closed-session state. T023 (US4) adds Imprimir. T025 (US5) adds Cancelar ticket. Every control is a nullable callback or a collection-`if`, so an absent right means the control is not in the tree.
  - `lib/features/sales/presentation/expense_vouchers/voucher_dialogs.dart`: T016 (US1) creates it with the confirm and remove-line prompts, T019 (US2) adds the void dialog, T025 (US5) adds the cancel prompt.
  - `lib/features/sales/presentation/expense_vouchers/expense_vouchers_list_screen.dart`: T013 (US1) creates it, T021 (US3) adds the filter drawer.
  - `lib/app/router/app_router.dart` and `lib/core/navigation/nav_destinations.dart`: only T018 (US1) touches them.
  - `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`: T002 adds every key once. If a later task needs another, add it there and run `flutter gen-l10n`. Never hand-edit `lib/l10n/app_localizations*.dart`.
- **Generated code.** After editing a freezed or `@riverpod` file, run `dart run build_runner build --delete-conflicting-outputs` at the repo root. Never run two build_runner processes at once: tasks that both need it are not marked [P] against each other. No client regeneration is needed: `ExpenseVouchersApi` already has every operation this spec calls.
- **Formatting.** Format only the files you changed (`dart format <files>`). Never `dart format .`, and never format `lib/generated/`.
- **Money, amounts and dates** go through `formattersProvider` (constitution §V). No `NumberFormat`, no `toStringAsFixed`. Amounts and totals are `Decimal`, never `double`; the wire carries them as strings.
- **Spacing tokens, not literals** (`Theme.of(context).spacing`). No automated guard catches a literal, so check it in review.
- **Never match or show server prose** (§III). Show refusals through `AppError.localizedMessage` / `ErrorBanner` / `FormErrorBanner`, which build the text from the error's `code`. Recognition keys on the code.
- **State names come from l10n**, never from `enum.name`. The four labels are masculine, for "ticket": Borrador, Confirmado, Cancelado, Anulado.
- **Row icons (§VI document reading).** List rows have no icons; only editable draft line rows get ✎ and 🗑. This is intentional; see Complexity Tracking in plan.md. Don't add a row Edit icon or a View toggle to the list.
- **Rights.** Every control follows the action-availability table in data-model.md. A missing right means the control is absent, never disabled. The disabled exceptions are: Nuevo ticket without a valid session (with the banner), Confirmar on a draft whose total is 0 (with a tooltip), and Agregar gasto when the catalog is empty or unreadable (with a reason). Document the system-object code (ExpenseTicket = 82, Expenses = 81, Employees = 6) in a comment where a route, nav entry or control is gated.
- **Session rules (research R5, R6).** The caller's session is `CurrentSession`: it is valid only when `state == SessionState.open`, so a stale session blocks create and confirm. Re-read it with `ref.refresh(currentSessionControllerProvider.future)` right before posting a create or a confirm (as `refund_editor_controller.dart` does). The voucher's own session is closed when `CashSession.end != null`; a stale session counts as open for void.
- **Simplifications.** Any shortcut carries a comment `// simplified: <ceiling>, <what to do when it binds>`. The ones this plan records: the state filter's "Cancelado/Anulado" is one server value (the server has no `voided` filter); the list has no search or cash-session filter (the API has none, and nothing links to it); a failed session read leaves void offered and lets the server refuse.
- **Precedents to mirror**:
  - Document list, detail, actions and dialogs: spec 080's `lib/features/purchases/presentation/orders/` (`purchase_orders_list_screen.dart`, `purchase_orders_list_controller.dart`, `purchase_orders_filter.dart`, `purchase_order_detail_screen.dart`, `purchase_order_detail_controller.dart`, `purchase_order_actions.dart`, `purchase_order_availability.dart`, `order_dialogs.dart`, `order_line_dialog.dart`) and its tests under `test/unit/features/purchases/` and `test/widget/features/purchases/` (`purchases_harness.dart`, `purchase_order_fixtures.dart`). Read each file's API before copying.
  - Repository with `_toAppError`, `_page`, `_request` and the wire setters for decimals: `lib/features/purchases/data/purchase_order_repository_impl.dart`, `lib/features/sales/data/wire_value_setters.dart`. Amounts go as `anyOf` strings, as in `purchase_request_repository_impl.dart:243`.
  - Cash session reads: `cashSessionRepositoryProvider.get(cashSessionId:)`, `currentSessionControllerProvider`, `CurrentSession.isValid`, and `PosSessionBlockedBanner` in `lib/features/sales/presentation/pos_gate_screen.dart` (copy its message and its link to `/sales/cash-sessions/{id}`).
  - Pickers: `CatalogEntityPicker<EmployeeListItem>` as in `purchase_orders_list_screen.dart` (~:343), gated on `access.can(SystemObject.employees, AccessRight.read)`. There is no Expenses picker yet: build it inline over `expenseRepositoryProvider.list(search:)`.
  - Status chip: the generic `StatusChip` in `lib/core/widgets/status_chip.dart`, reusing `inventoryDocumentStatusLook` for the three document states.
  - Printing: `DocumentRef` / `documentActionsProvider.preview`, example at `purchase_order_detail_screen.dart` (~:274).
- **Test-run traps**: never run the whole suite with the `.env` defines (they flip tests that expect no credentials). Run live and device tests with `--dart-define-from-file=.env.settings --dart-define-from-file=.env` on their own. Device tests need `caffeinate -dims`.

---

## Phase 1: Setup

**Purpose**: a known-good baseline, so later failures are attributable.

- [X] T001 Run `flutter analyze` and the existing tests this feature touches: `test/unit/core/errors/catalog_coverage_test.dart`, `test/unit/core/errors/resource_noun_test.dart`, `test/unit/app/router/app_router_test.dart`, `test/unit/core/navigation/nav_destinations_test.dart`, `test/unit/core/documents/` and `test/unit/core/formatting_guard_test.dart`. Record any failure that predates this feature, so it isn't blamed on the new code. Also check that the live-test account (`MBE_POS_*` in `.env`) has an `employeeId`: sign in through `GET /auth/me` or the app's user menu. Without one it cannot create vouchers or hold a session. If it has none, pick an account that has one from `test/integration/TEST_ACCOUNTS.md`, and update quickstart.md's prerequisites and T027/T028 to use it. **Result (2026-11-28):** analyze clean, 447 touched tests pass; the `MBE_POS_*` account is the admin with `employee_id` 1, so no account change is needed. Its current cash session is `stale` on the dev tenant, so the live write flow will skip until that session is closed (a shared-data action: ask first).

---

## Phase 2: Foundational (blocks all user stories)

**Purpose**: the pieces two or more stories use: strings, error codes, entities, the repository, the list filter, small shared widgets, the controllers and the availability rules.

- [X] T002 Add every new string to `lib/l10n/app_es.arb` and `lib/l10n/app_en.arb`, then run `flutter gen-l10n`. Each key gets an `@key` description starting "spec 081". Check `app_es.arb` first and reuse existing keys (filters button, clear filters, apply, cancel, save, close, back, loading and error texts, the not-found state, the Expenses menu title is NOT reused: "Gastos" names the catalog). Keys use the prefix `expenseVoucher…`; the wording is in contracts/ui-contract.md, contracts/error-messages.md, research R4–R10 and wireframes.md:
  - **Navigation and titles:** `navExpenseVouchers` ("Tickets de gasto"), `expenseVoucherTitle` (placeholder `id`: "Ticket de gasto {id}").
  - **List:** column headers (Número, Fecha, Creó, Estado, Sucursal, Partidas, Total), the facets (Mostrar with "Mis tickets" and "Todos", Estado with "Borrador", "Confirmado" and "Cancelado/Anulado", Creó, Fecha, Sucursal), "Nuevo ticket", the empty ("Aún no hay tickets de gasto.") and filtered-empty ("Ningún ticket coincide con los filtros.") texts.
  - **States:** the four labels (Borrador, Confirmado, Cancelado, Anulado).
  - **Detail:** fact labels (Estado, Creó, Fecha, Sesión "Sesión {id} · {drawer}", "(cerrada)", Notas, Sucursal), the lines table headers (Gasto, Nota, Importe), the totals label, the empty-draft text ("Agrega al menos un gasto para poder confirmar el ticket.").
  - **Banners:** the four session messages in contracts/error-messages.md (no session on the list, stale session with "Ver sesión", no session on a draft, draft that moves into session {n}).
  - **Actions and dialogs:** Agregar gasto, Editar gasto, Notas del ticket, Confirmar, Cancelar ticket, Anular ticket, Imprimir, Eliminar; dialog titles and field labels (Gasto, Importe, Nota, Motivo); the amount error; the Agregar gasto disabled reasons; the Confirmar tooltip; the confirm prompt ("{n} gastos · Total {total}", "Se descontará del efectivo esperado de la sesión {id}.", "Ya no se podrá editar.", "Pasará de la sesión {from} a tu sesión actual {to}."); the cancel prompt ("El ticket queda cancelado y no cuenta en el corte."); the void prompt ("El importe regresará al efectivo esperado."); the remove-line prompt; the SnackBars "Ticket confirmado" and "Ticket anulado".
  - **Error messages:** the four keys in contracts/error-messages.md (T003 wires them).

- [X] T003 [P] Localize the four new codes (contracts/error-messages.md, depends on T002).
  - In `lib/core/errors/localize_problem.dart`, add the generated `api.ErrorCode` members `expenseVoucherPeriodNotCashier`, `expenseVoucherPeriodNotConfirmed`, `expenseVoucherPeriodTotalNotPositive` and `expenseVoucherPeriodUnknownCategory` to `localizedErrorCodes` and to the `localizeProblem` switch. None of the messages uses the server's params.
  - In `test/unit/core/errors/problem_fixtures.dart`, add a fixture for each code.
  - In `specs/058-localized-api-errors/contracts/code-scope.tsv`, flip these four `code` rows (lines ~73–76) from `OUT` to `IN`, setting `example_routes` to a voucher endpoint (for example `POST /expense-vouchers/{}/confirm`) and the note to "reachable from the Tickets de gasto screens (spec 081)".
  - Raise the `checked` count in `test/unit/core/errors/catalog_coverage_test.dart` by four (confirm the current value first; it is 234, so 238).
  - Run `flutter test test/unit/core/errors/`.

- [X] T004 [P] Create the entities and the amount check (data-model.md, research R4 and R7).
  - In `lib/features/sales/domain/entities/expense_voucher.dart` (freezed): `ExpenseVoucherState` (draft, confirmed, cancelled, voided), `ExpenseVoucherSummary`, `ExpenseVoucher`, `ExpenseVoucherLine`, and `typedef ExpenseVoucherPage = CatalogPage<ExpenseVoucherSummary>`, with the fields in data-model.md.
  - In `lib/features/sales/domain/expense_voucher_amount.dart`: the pure `validateVoucherAmount(String)` returning a small result (valid with the `Decimal`, or invalid). Valid means a decimal above 0 with at most 2 decimals. Accept a leading or trailing space by trimming; reject empty, `0`, `0.00`, negatives, `1.234`, `abc`, and a comma decimal separator unless the formatter's parser already accepts one (read `formattersProvider` first and follow it).
  - Add `test/unit/features/sales/expense_vouchers/expense_voucher_amount_test.dart` covering each case above.
  - Run build_runner.

- [X] T005 Create the repository (contracts/repository.md, research R4, R7, R8, depends on T004).
  - In `lib/features/sales/domain/repositories/expense_voucher_repository.dart` declare every method in contracts/repository.md.
  - In `lib/features/sales/data/expense_voucher_repository_impl.dart`, implement them over the generated `ExpenseVouchersApi(dio, appSerializers)`, with `expenseVoucherRepositoryProvider`, reusing the `_toAppError` pattern of the purchase order repository. Derive `ExpenseVoucherState` from `status` + `voided` (`completed` → confirmed; `cancelled` + `voided` → voided; `cancelled` → cancelled; `draft` → draft; an unknown status is a mapping error, never guessed). Parse the wire strings into `Decimal`. Treat a null `lines` as empty. Read a `''` comment back as null.
  - Send amounts with the `anyOf` setter pattern in `lib/features/sales/data/wire_value_setters.dart` (the generated types are `Amount1` for create and `Amount2` for update; add setters there if one is missing).
  - `updateNotes` and a blank line comment send `''`, because the generated update models drop `null` (research R8). `voidVoucher` sends `ReversalRequest(reason: reason.trim())`.
  - Create `test/unit/features/sales/expense_vouchers/expense_voucher_fixtures.dart` (builders for summaries, vouchers, lines and pages) and `test/unit/features/sales/expense_vouchers/expense_voucher_repository_impl_test.dart`: the list params (`status`, `facility`, `creator`, `from`, `to`, `skip`, `limit`), each of the four state mappings, the decimal strings on the wire, an amount sent as a string, `updateNotes` sending `''` for a null or blank note, a blank line comment sent as `''`, the void reason trimmed, a null `lines` read as empty, a `''` comment read as null, a date round trip (spec 043: a date sent as `2026-11-28` and the `date` read back keeping its calendar day, also near midnight), and a DioException mapped to an `AppError` that keeps its code.

- [X] T006 [P] Create the list filter (data-model.md, research R12, depends on T004): `lib/features/sales/presentation/expense_vouchers/expense_vouchers_filter.dart` (freezed), with `fromQuery(ListQuery)`, `toQuery`, `activeFilterCount`, `isNarrowed` and `cleared()`. Keys: `mine` (bool, `true` only), `creator`, `status`, `facility`, `from`, `to` and the page. Dates use `parsePaymentsDateFacet` / `encodePaymentsDateFacet` from `sales/presentation/payments/payments_filter.dart`; a half-open or reversed range is dropped. Setting `creator` clears `mine`, and setting `mine` clears `creator` (provide `withMine(bool)` and `withCreator(int?)` so both rules live here). An unknown status value in the URL is ignored. `activeFilterCount` counts `mine` or `creator` as one, status, facility and the date range as one. Add `test/unit/features/sales/expense_vouchers/expense_vouchers_filter_test.dart`: the round trip of each key, the mine/creator exclusion, an unknown status, a reversed range, the count, and `cleared()`.

- [X] T007 [P] Create the small shared widgets and the current-employee provider (research R3, R4, R6).
  - `lib/features/sales/presentation/expense_vouchers/expense_voucher_status_chip.dart`: `ExpenseVoucherStatusChip({required ExpenseVoucherState state})` over the generic `StatusChip`, reusing `inventoryDocumentStatusLook` for draft, confirmed (the completed look) and cancelled, and giving voided the cancelled look with its own label. Labels come from l10n.
  - `lib/features/sales/presentation/expense_vouchers/voucher_facility_name.dart`: `VoucherFacilityName({required int facilityId})`, a text that resolves the name with `facilityDisplayNameProvider` and shows `#<id>` while loading or when null.
  - `lib/features/sales/presentation/expense_vouchers/voucher_current_employee.dart`: `currentEmployeeIdProvider`, derived from `authProvider` (`AuthAuthenticated.user.employeeId`), `null` when signed out or when the user has no employee. This is one small file the plan's tree doesn't list: no such provider exists, and both the list's "Mis tickets" and the availability rules need it.
  - Add `test/widget/features/sales/expense_vouchers/expense_voucher_status_chip_test.dart` (four labels, voided distinct from cancelled) and `test/unit/features/sales/expense_vouchers/voucher_current_employee_test.dart` (signed in with and without an employee id, signed out).

- [X] T008 Create the detail controller (research R6, depends on T005): `lib/features/sales/presentation/expense_vouchers/expense_voucher_detail_controller.dart`, a `@riverpod` family keyed by the voucher id whose state holds the voucher, its `CashSession?` and the caller's `CurrentSession?`.
  - It loads the voucher first, then in parallel the voucher's session with `cashSessionRepositoryProvider.get(cashSessionId:)` and, only when the voucher is a draft, `currentSessionControllerProvider.future`.
  - A failed session read does **not** fail the screen: the session field stays null, the header shows the number alone, and the availability rules treat the voucher's session as open (with a `// simplified:` comment).
  - It exposes `refresh()` (reloads everything, as the screen does after a refusal) and `put(voucher)` (replaces the voucher with a write's response and reloads nothing else).
  - Add `test/unit/features/sales/expense_vouchers/expense_voucher_detail_controller_test.dart`: a draft loads all three, a confirmed voucher skips the caller's session, a failed session read keeps the voucher, a failed voucher read is an error, a 403/404 on the voucher surfaces as the not-found case, `put` and `refresh`.

- [X] T009 [P] Create the availability rules (data-model.md § Action availability, depends on T004): `lib/features/sales/presentation/expense_vouchers/expense_voucher_availability.dart`, a pure `ExpenseVoucherAvailability.of({voucher, access, employeeId, callerSession, voucherSession})` with the booleans `canCreate`, `canEditDraft`, `canAddLine` (also needs Read on 81), `canConfirm`, `canCancel`, `canVoid`, `canPrint`, plus the `confirmBlockedReason` and `moveNotice` (draft whose session differs from the caller's valid session) the banners need. Add `test/unit/features/sales/expense_vouchers/expense_voucher_availability_test.dart` covering every row of the table: each state × creator or not × each right × valid, stale or no caller session × voucher session open, closed or unknown. Include that a stale caller session blocks confirm but not edit or cancel, and that a stale voucher session still allows void.

- [X] T010 Create the write controller (contracts/repository.md, research R13, depends on T005, T008): `lib/features/sales/presentation/expense_vouchers/expense_voucher_actions.dart`, a `keepAlive` notifier with `create`, `updateNotes`, `addLine`, `updateLine`, `removeLine`, `confirm`, `cancel` and `voidVoucher`.
  - Each returns `AppError?` (null on success), except `create` (also returns the new id).
  - `create` and `confirm` first `ref.refresh(currentSessionControllerProvider.future)` and return a session-required error without calling the API when the session is not valid (research R5). A failed re-read counts as not valid.
  - On success a method writes the returned voucher into `expenseVoucherDetailControllerProvider(id)` and invalidates the vouchers list family. `confirm` and `voidVoucher` also invalidate `cashSessionDetailControllerProvider(voucher.cashSessionId)` (in `lib/features/sales/presentation/cash_session_detail_controller.dart`), so the Cortes de caja detail re-reads its expected cash (SC-002). For `confirm`, use the session id in the response, which is the caller's current session; it can differ from the draft's.
  - After a refusal with `expense_voucher.not_cashier`, `.not_confirmed`, `document.not_editable`, `cash_session.closed`, `cash_session.not_open` or `lock.busy`, the method refreshes the detail controller if it is loaded (spec edge case: two tabs).
  - Add `test/unit/features/sales/expense_vouchers/expense_voucher_actions_test.dart`: each action's success and refusal, the invalidations (the list on every write; `cashSessionDetailControllerProvider` for the response's session on `confirm` and `voidVoucher`, and not on the other writes), the id returned by `create`, no API call when the session is invalid, and the refresh after each of the six codes.

**Checkpoint**: Run `flutter test test/unit/features/sales/expense_vouchers test/widget/features/sales/expense_vouchers test/unit/core/errors`.

---

## Phase 3: User Story 1 — Record a cash expense during a session (Priority: P1) 🎯 MVP

**Goal**: a cashier with an open session starts a voucher from the list, adds, edits and removes lines, edits the notes, and confirms it. The confirmed voucher is read-only.

**Independent Test**: With an open session, create a voucher with two lines and confirm it. It shows as Confirmado with the right total, and the session's expected cash drops by that total (quickstart steps 1–6).

- [X] T011 [US1] Create the list controller (research R12, depends on T005, T006, T007): `lib/features/sales/presentation/expense_vouchers/expense_vouchers_list_controller.dart`, a `@riverpod` controller over the filter. `mine` sends `currentEmployeeIdProvider` as `creator` (a signed-in user without an employee id sends nothing and the screen shows the filter as unavailable); a picked `creator` wins. `facility` is sent only when `accessControl.isAdministrator`. The page size is 20. Add `test/unit/features/sales/expense_vouchers/expense_vouchers_list_controller_test.dart`: the default sends no filters, `mine` sends the employee id, a picked creator overrides it, the facility is sent for an administrator and dropped for anyone else, the status and dates reach the repository, and paging maps to `skip`.

- [X] T012 [P] [US1] Create the session banners (research R5, contracts/error-messages.md): `lib/features/sales/presentation/expense_vouchers/voucher_session_banner.dart`, an `InfoBanner` widget with three kinds: no session ("Abre una sesión de caja para …"), stale session (names it and links to `/sales/cash-sessions/{id}` like `PosSessionBlockedBanner`), and a draft that moves into the caller's current session. The text differs for the list ("registrar tickets de gasto") and for a draft ("confirmar este ticket"). Add `test/widget/features/sales/expense_vouchers/voucher_session_banner_test.dart`: each kind, the link target, and that a valid session shows nothing.

- [X] T013 [US1] Create the list screen v1 (wireframes list; depends on T007, T011, T012): `lib/features/sales/presentation/expense_vouchers/expense_vouchers_list_screen.dart`, with `expenseVouchersPath = '/sales/expense-vouchers'`.
  - **Filter row:** `CatalogFilterBar` with no search control (§VI: the API has none) holding the filters button (drawer comes in T021, so the button is added there) and a filled "Nuevo ticket" (Create on 82). Nuevo ticket is disabled when the caller has no valid session, with `VoucherSessionBanner` below the row. It calls `expenseVoucherActionsProvider.create` and goes to the new voucher's detail, or shows the refusal.
  - **Table:** `DataTableView` with Número (`RecordIdText`), Fecha, Creó (`creatorName`, `#<id>` when null), Estado (`ExpenseVoucherStatusChip`), Sucursal (`VoucherFacilityName`, **administrators only**), Partidas and Total (never truncated). No row icons; a row tap opens the detail.
  - **Below:** `CatalogPagination`, and `CatalogListStateView` for loading, empty, filtered-empty (clear-filters button) and error (`ErrorBanner` with retry).
  - Add `test/widget/features/sales/expense_vouchers/expense_vouchers_list_screen_test.dart` (use `purchases_harness.dart` as the model; add `expense_vouchers_harness.dart` beside the test): populated; Sucursal shown to an administrator and absent for anyone else; no search control; Nuevo ticket enabled with a valid session, disabled with a banner without one, disabled with the stale banner and link for a stale one, absent without Create on 82; tapping it creates and navigates; a refusal shows; the four row states with distinct chips (Anulado vs Cancelado); empty, filtered-empty, loading and error.

- [X] T014 [US1] Create the line dialog (research R7, wireframes dialogs): `lib/features/sales/presentation/expense_vouchers/expense_line_dialog.dart`, one `ResponsiveDialog` for add and edit.
  - Gasto: a `CatalogEntityPicker<Expense>` built inline over `expenseRepositoryProvider.list(search:)`. Importe: validated with `validateVoucherAmount` before sending, showing the amount error. Nota: `maxLength` 500.
  - Picking a category fills Nota only when it is empty or still equals the previous category's comment (wireframe Open Question 9). Changing the category after the user typed a note leaves the note alone.
  - A refusal from the server shows in a `FormErrorBanner` and keeps the input. Success closes the dialog.
  - Add `test/widget/features/sales/expense_vouchers/expense_line_dialog_test.dart`: add and edit, `0` and `1.234` refused before any call, the prefill rules (empty, untouched, edited), the 500 limit, a server refusal kept in the banner (`expense_voucher.unknown_category`), and the picker's search.

- [X] T015 [P] [US1] Create the notes dialog: `lib/features/sales/presentation/expense_vouchers/voucher_notes_dialog.dart`, a `ResponsiveDialog` with one Notas field (`maxLength` 500) that calls `updateNotes`. A blank value clears the note. Add `test/widget/features/sales/expense_vouchers/voucher_notes_dialog_test.dart`: save, clear, the limit, a refusal kept in the banner.

- [X] T016 [US1] Create the dialogs file with the confirm and remove-line prompts (research R9, depends on T010): `lib/features/sales/presentation/expense_vouchers/voucher_dialogs.dart`.
  - **Confirm:** shows the line count, the total and the session it lands in. When the draft's session differs from the caller's valid session, it also shows "Pasará de la sesión A a tu sesión actual B". It calls `confirm`. On success it shows the SnackBar "Ticket confirmado", and a refusal shows in its `FormErrorBanner`.
  - **Remove line:** names the category and amount, then calls `removeLine`.
  - Add `test/widget/features/sales/expense_vouchers/voucher_dialogs_test.dart`: both prompts, the move notice present and absent, success and refusal for each, and that Volver changes nothing.

- [X] T017 [US1] Create the detail screen v1 (wireframes detail; depends on T008, T009, T012, T014, T015, T016): `lib/features/sales/presentation/expense_vouchers/expense_voucher_detail_screen.dart`.
  - **AppBar:** back and the title "Ticket de gasto N", with no actions (§VI).
  - **Header:** `FactStripRow`s in a `ResponsiveFormGrid`: Estado chip, Creó, Fecha, Sesión "N · drawer" (from the voucher's session; the number alone if that read failed), Sucursal for administrators, and Notas with "✎ Notas" when editable.
  - **Banners:** `VoucherSessionBanner` for an own draft (no valid session, stale, or moves-into).
  - **Lines:** `DataTableView` with Gasto, Nota and Importe, plus ✎ 🗑 from `buildCatalogRowActions` when the availability says the draft is editable. The empty-draft text when there are no lines.
  - **Totals band** in every state.
  - **Action area** (`Wrap`): Agregar gasto (disabled with a reason when Expenses is unreadable or empty), and Confirmar last and filled, disabled with a tooltip while the total is 0. Every control is a nullable callback, so an absent right means it is not in the tree.
  - **Refusals** in a `FormErrorBanner` at the top. The detail reloads after one (T010 refreshes the controller).
  - **Loading** shows a centered progress indicator, and a 404 or 403 shows the shared not-found state with a back link.
  - Add `test/widget/features/sales/expense_vouchers/expense_voucher_detail_screen_test.dart`: own draft with lines (header, lines, totals, controls); a draft from a closed session (moves-into banner); an own draft with no valid session (Confirmar absent, edit still there, banner); a stale session (banner with link); a new draft with no lines (empty text, Confirmar disabled with its tooltip); someone else's draft (no controls); a confirmed voucher (read-only, no controls yet); a refusal in the banner followed by a reload; loading; not found; no Update right (no controls).

- [X] T018 [US1] Wire the route and the navigation (research R1, contracts/ui-contract.md, depends on T013, T017).
  - In `lib/core/navigation/nav_destinations.dart`, add `NavBranch.expenseVouchers = 42` with the same "appended last" comment the others carry, and a `NavDestination(id: 'expense-vouchers', label: 'Tickets de gasto', route: expenseVouchersPath, branchIndex: NavBranch.expenseVouchers, gate: PrivilegeGate(SystemObject.expenseTicket, AccessRight.read))` in the `operation` group right after `cash-sessions`, with a receipt-style outlined/filled icon pair. Comment the gate "ExpenseTicket = 82".
  - In `lib/app/router/app_router.dart`, add the shell branch (index 42) for the list with `ExpenseVouchersListScreen(query: ListQuery.fromUri(state.uri))`, the top-level detail route `'$expenseVouchersPath/:voucherId'` (`int.tryParse` the id; an invalid id shows not-found), and a `_routeGate` clause `if (location.startsWith(expenseVouchersPath)) return PrivilegeGate(SystemObject.expenseTicket, AccessRight.read);`. Place the clause where no earlier `/sales/*` prefix check can catch the path first.
  - Extend `test/unit/core/navigation/nav_destinations_test.dart` (the entry sits right after Cortes de caja, gated on 82, branch 42, no duplicate branch index) and `test/unit/app/router/app_router_test.dart` (the list and detail resolve for a user with Read on 82, and redirect home without it; an invalid id is not-found).

**Checkpoint**: US1 works alone. Run `flutter test test/unit/features/sales/expense_vouchers test/widget/features/sales/expense_vouchers test/unit/core/navigation test/unit/app/router`, then quickstart steps 1–6.

---

## Phase 4: User Story 2 — Void a confirmed voucher while its session is open (Priority: P1) 🎯 MVP

**Goal**: a user with Delete on 82 voids a confirmed voucher with a reason while its session is open. After the session closes, the voucher is read-only.

**Independent Test**: Confirm a voucher, void it with a reason, and check that it shows as Anulado and that the session's expected cash goes back up. Close the session and check that a remaining confirmed voucher offers no void (quickstart steps 8 and 13).

- [X] T019 [US2] Add the void dialog to `lib/features/sales/presentation/expense_vouchers/voucher_dialogs.dart` (research R10, depends on T016): a `ResponsiveDialog` showing the line count, total and session, the notice "El importe regresará al efectivo esperado", and a Motivo field with a 0 / 500 counter. "Anular ticket" stays disabled while the trimmed reason is empty or over 500. It calls `voidVoucher`; on success it closes and shows the SnackBar "Ticket anulado", and a refusal (`cash_session.closed`, `expense_voucher.not_confirmed`) shows in its `FormErrorBanner` and keeps the reason. Extend `test/widget/features/sales/expense_vouchers/voucher_dialogs_test.dart`: the disabled and enabled states, whitespace-only reason, 500 and 501 characters, success, and each refusal.

- [X] T020 [US2] Extend the detail screen with void and the closed-session state (depends on T017, T019).
  - In `expense_voucher_detail_screen.dart`, add a warning-styled "Anular ticket" at the left of the action area, shown on a confirmed voucher whose session is open (stale included) to users with Delete on 82. It opens the void dialog.
  - A voucher whose session is closed shows "(cerrada)" in the header and no actions at all (print comes in T023). A confirmed voucher with an unreadable session still offers void (T008's fallback), and the server's refusal explains.
  - A voided voucher shows the Anulado chip and no actions.
  - Extend `expense_voucher_detail_screen_test.dart`: Anular shown for a confirmed voucher with an open session and Delete on 82; absent without Delete; absent when the session is closed ("(cerrada)" shown); present when the session read failed; present for a stale open session; absent on a voided or cancelled voucher; the full void flow updates the screen to Anulado; a `cash_session.closed` refusal shows in the dialog, the screen reloads and then shows the voucher without Anular. A non-creator with Delete can void someone else's voucher, and needs no session of their own.

**Checkpoint**: US1 and US2 work: vouchers can be recorded and corrected. Run `flutter test test/unit/features/sales/expense_vouchers test/widget/features/sales/expense_vouchers`, then quickstart steps 8 and 13.

---

## Phase 5: User Story 3 — Find vouchers (Priority: P2)

**Goal**: a supervisor or cashier filters the list by who made it, state, date range and (for administrators) facility.

**Independent Test**: With vouchers in several states, dates and creators, filter by each of them. The list shows only matching vouchers, newest first, and a non-administrator never sees another facility's vouchers (quickstart steps 10 and 11).

- [X] T021 [US3] Add the filter drawer to the list screen (research R12, depends on T013).
  - In `expense_vouchers_list_screen.dart`, add the badged filters button to the filter row and open `showCatalogFilterSheet` with: Mostrar (Mis tickets / Todos chips), Estado (single-select Borrador, Confirmado, Cancelado/Anulado), Creó (`CatalogEntityPicker<EmployeeListItem>` shown only with Read on Employees (6), as in `purchase_orders_list_screen.dart`), Fecha (`DateRangeFilterChip`, `isToday: false`) and Sucursal (a `CatalogEntityPicker` over facilities, **administrators only**; read `facility_repository_impl.dart` for its list method).
  - The badge uses `activeFilterCount`. Clear and Apply go through `ExpenseVouchersFilter` (T006), so the URL carries the state and a reload keeps it. "Mis tickets" is hidden if the user has no employee id.
  - Add the filtered-empty state's clear-filters button wiring if T013 left it stubbed.
  - Extend `expense_vouchers_list_screen_test.dart`: the drawer shows each control; Creó picker absent without Read on 6; Sucursal absent for a non-administrator; applying Mis tickets, a state, a date range, a creator and a facility each sends the right call and updates the URL and badge; picking a creator clears Mis tickets and the reverse; clearing resets; "Cancelado/Anulado" shows both kinds of row; a non-administrator's request never carries `facility`; the filter row has no search control (a regression guard for §VI).

**Checkpoint**: Run `flutter test test/unit/features/sales/expense_vouchers test/widget/features/sales/expense_vouchers`, then quickstart steps 10 and 11.

---

## Phase 6: User Story 4 — Print a voucher (Priority: P2)

**Goal**: after confirming, the cashier prints the voucher ticket from the voucher's detail.

**Independent Test**: Print a confirmed voucher and check that the ticket shows the facility header, number, cashier, date, lines, total and the "Entregó" and "Recibió" lines (quickstart step 7).

- [X] T022 [US4] Add the document kind (research R11, depends on T005).
  - In `lib/core/documents/domain/document_kind.dart`, add `expenseVoucher(SystemObject.expenseTicket)` with the fallback filename `ticket-gasto-<id padded to 8>.pdf`, following the `purchaseOrder` arm.
  - In `lib/core/documents/data/document_source_impl.dart`, add an `ExpenseVouchersApi` field and the arm that calls `printExpenseVoucherApiV1ExpenseVouchersVoucherIdTicketGet(voucherId: ref.recordId)`, with the same PDF check the other arms apply to the bytes.
  - Extend the tests in `test/unit/core/documents/` (the kind, its gate, the filename, the source arm calling the right endpoint, a non-PDF body refused).

- [X] T023 [US4] Add Imprimir to the detail screen (depends on T020, T022): in `expense_voucher_detail_screen.dart`, add "Imprimir" on the right of the action area for a confirmed, non-voided voucher when `canOpenDocument(access, DocumentKind.expenseVoucher)`. It calls `documentActionsProvider.preview(context, DocumentRef(kind: DocumentKind.expenseVoucher, recordId: id, title: …))`. It stays available when the voucher's session is closed. It is absent on a draft, a cancelled voucher and a voided one. Extend `expense_voucher_detail_screen_test.dart`: shown for a confirmed voucher (open and closed session), absent for the other three states and without Read on 82, and tapping it calls `preview` with the right `DocumentRef`. A server refusal (`expense_voucher.not_confirmed`) shows in the screen's banner and the voucher reloads.

**Checkpoint**: Run `flutter test test/unit/core/documents test/unit/features/sales/expense_vouchers test/widget/features/sales/expense_vouchers`, then quickstart step 7.

---

## Phase 7: User Story 5 — Cancel a draft (Priority: P3)

**Goal**: the creator cancels a draft they no longer need, with no reason.

**Independent Test**: Create a draft, cancel it, and check that it shows as Cancelado, read-only, and is not counted in the cut (quickstart step 9).

- [X] T024 [US5] Add the cancel prompt to `lib/features/sales/presentation/expense_vouchers/voucher_dialogs.dart` (research R10, depends on T019): a `ResponsiveDialog` titled "Cancelar ticket N" with the text "El ticket queda cancelado y no cuenta en el corte." and the buttons Volver and Cancelar ticket (warning-styled). It asks no reason. It calls `cancel`; a refusal shows in its `FormErrorBanner`. Extend `voucher_dialogs_test.dart`: success, Volver changes nothing, a `document.not_editable` refusal shown and the voucher reloaded.

- [X] T025 [US5] Add Cancelar ticket to the detail screen (depends on T023, T024): in `expense_voucher_detail_screen.dart`, add a warning-styled "Cancelar ticket" at the left of the action area for the creator's own draft with Update on 82, **whether or not the creator has an open session** (clarified: the server asks for a session only on create and confirm). Extend `expense_voucher_detail_screen_test.dart`: shown for an own draft with a valid session, with a stale one and with none; absent for someone else's draft, without Update on 82, and for confirmed, cancelled and voided vouchers; the flow ends on a Cancelado voucher with no actions; the list entry shows Cancelado after returning.

**Checkpoint**: All five stories work. Run `flutter test test/unit/features/sales/expense_vouchers test/widget/features/sales/expense_vouchers test/unit/core`, then quickstart steps 9 and 14.

---

## Phase 8: Polish & cross-cutting concerns

- [X] T026 [P] Add the compact-tier and large-text widget tests: `test/widget/features/sales/expense_vouchers/expense_vouchers_large_text_test.dart`. At phone width, the list drops Fecha, Sucursal and Partidas and shows the two-line rows, and the detail stacks the header and turns each line into a two-row card (wireframes compact tiers). At the largest text scale, neither screen overflows, the action area wraps with Confirmar last, and Total is never truncated. Fix any overflow in the screens, not in the test. (Follow `purchase_orders_large_text_test.dart`.)

- [X] T027 [P] Add the live repository test `test/integration/expense_vouchers_live_test.dart`, gated as `purchase_orders_live_test.dart` is (`MBE_POS_USERNAME`, `MBE_POS_PASSWORD`, `MBE_WRITE`).
  - **Always runs (read-only):** the list with each filter parameter, newest-first order, a get by id, and the ticket bytes of a confirmed voucher starting with `%PDF`.
  - **Write flow** (`MBE_WRITE=true`): skip with a message when the account has no valid open session (`getCurrent().state != open`), so a test never opens or leaves a session. Then create → add two lines → edit a line → update and clear the notes → remove a line → confirm → print → void with a reason; also create → cancel. Assert each response's state and total, the `''` clearing, that an amount of `0` and one with 3 decimals are refused (422), and that confirming a voucher with no lines is refused with `expense_voucher.total_not_positive`.
  - Run it once read-only and once with `MBE_WRITE=true`, each with `--dart-define-from-file=.env.settings --dart-define-from-file=.env`, and note both results in the task's commit message. **Result (2026-11-28):** read-only 1 test passed (11 checks passed, 0 skipped); write: skipped the write flow because the account's session is `stale` (expected), read-only checks passed. The write flow itself is unexercised against the live server.

- [X] T028 [P] Add the device walkthrough `integration_test/expense_vouchers_quickstart_test.dart` automating quickstart steps 1–10 and 13 on macOS (follow `integration_test/purchase_orders_quickstart_test.dart` and its handling of the frame-stall watchdog, the hit-testable login, and the picker and back-button finders). It needs an open session on the account and skips with a message without one. Steps 11, 12 and 14 need other accounts or a session close, and stay manual (T031). Run with `caffeinate -dims`. **Result (2026-11-28):** passes in 14 s of test time (about 40 s with build). Steps 1, 2 and 10 ran and passed on the dev tenant with the account's session `stale` (#10446): nav entry after Cortes de caja, banner with the view-session link and Nuevo ticket disabled, drawer facets, Estado Confirmado narrowing the list to the API's confirmed set, and a confirmed voucher read-only with Imprimir. Steps 3-9 are written but skipped (session not open, so they have not run against a live backend yet); step 13 is never automated (closing a session is a shared-data action).

- [X] T029 Check requirement coverage against the spec: walk FR-001–FR-016 and SC-001–SC-005 against the code and tests, and list any gap in a short note at the end of this file (or fix it). SC-005 asks that each of the 9 legacy actions is covered or listed as dropped: write `specs/081-expense-vouchers/legacy-actions.md` mapping each legacy action to its screen control, with "set cashier" marked dropped (removed in 2025-08, spec Assumptions). Before writing it, read two sources: mbe-api's `docs/specs/05-purchases.md` §5 (sibling repo `../mbe-api`), and the legacy `mictlanix/mbe` repo (sibling `../mbe`). In the legacy repo, read its `docs/specs/05-purchases.md` and the expense-ticket controller in the C# source; find the controller with `grep -ril ExpenseTicket ../mbe --include=*.cs`. The roadmap issue counts 9 actions. If the sources give a different number, say so in the file.

- [X] T030 Run the whole feature's checks: `flutter analyze` with no new issues against the T001 baseline; `dart format` on the changed files only; `flutter test` for `test/unit/features/sales/expense_vouchers`, `test/widget/features/sales/expense_vouchers`, `test/unit/core` and `test/unit/app` (never with the `.env` defines); then confirm the formatting guard and the error catalog coverage still pass. Fix anything the new code broke. **Result (2026-11-28):** analyze clean; changed files formatted; 1,250 tests (feature unit + widget, `test/unit/core`, `test/unit/app`) and 2,871 tests (`test/widget/app`, `test/widget/core`, all sales unit + widget) pass, no defines.

- [X] T031 Manual checks (they need a real printer, a second account or a session close): quickstart steps 11 (a non-administrator's scoping and a cross-facility URL), 12 (someone else's draft, as a second user), 14 (a draft left in a closed session, confirmed into the new one), the ticket on a real printer, and a visual pass of both screens at the largest text size. Record the result in `quickstart-results.md`. **Result (2026-12-12, mbe-ui#314):** all passed. The write flow ran live for the first time (live test 25/25, device test 10/10 after three test-harness fixes; `lib/` unchanged). Steps 11–14, SC-001, print, large text and both languages passed by hand. Bugs filed: mbe-ui#415, #416, #421, #422. See `quickstart-results.md`.

---

## Dependencies & execution order

- **Phase 1 → Phase 2 → stories.** T001 first. Phase 2 blocks every story.
- **Phase 2 order:** T002 first (strings). Then T003, T004 in parallel (T003 needs T002). T005 needs T004. T006, T007 and T009 need T004 and run beside T005. T008 needs T005. T010 needs T005 and T008.
- **Stories:** US1 (T011–T018) needs Phase 2. US2 (T019–T020) needs US1's dialogs file (T016) and detail screen (T017). US3 (T021) needs US1's list (T013). US4 (T022–T023) needs T005, and T023 needs the detail screen after US2 (T020). US5 (T024–T025) needs the dialogs file after US2 (T019) and the detail screen after US4 (T023).
- **Shared files** (see the cross-story notes) mean the detail-screen tasks T017 → T020 → T023 → T025 run in that order, the dialogs-file tasks T016 → T019 → T024, and the list-screen tasks T013 → T021. If the stories are split between people, agree that order. US3 and US4's T022 can run beside US2 as they touch different files.
- **Polish** needs every story it covers: T026 needs US1–US3, T027 and T028 need US1–US5, T029 and T031 need all of them.

### Parallel opportunities

- Phase 2: after T002, T003 and T004 run together. T006, T007 and T009 follow T004 and run beside T005 (different files).
- Within US1: T012 runs beside T011. T014, T015 and T016 are different files and run in parallel once Phase 2 is done; T013 follows T011 and T012; T017 follows them all; T018 last.
- US3's T021 and US4's T022 are independent of US2's tasks (different files), so with two people they run beside US2.
- Phase 8: T026, T027 and T028 are parallel.

### Requirement coverage

| Requirement | Task |
|---|---|
| FR-001, FR-002 (nav, rights) | T009, T018 |
| FR-003, FR-005 (list, state labels) | T007, T013 |
| FR-004 (filters, mine, creator, facility) | T006, T011, T021 |
| FR-006 (create, session needed, create at once) | T010, T012, T013 |
| FR-007, FR-008, FR-009 (edit, lines, running total) | T014, T015, T017 |
| FR-010, FR-011 (confirm, read-only after) | T009, T016, T017 |
| FR-012 (cancel) | T024, T025 |
| FR-013, FR-014 (void, closed session read-only) | T019, T020 |
| FR-015 (print) | T022, T023 |
| FR-016 (localized refusals, reload) | T003, T010 and every dialog task |
| SC-001–SC-004 | T028, T013, T021, T031 |
| SC-005 (legacy actions) | T029 |

### Implementation strategy

1. **MVP:** Phase 1, Phase 2, US1 and US2. That records, confirms and corrects cash expenses, which is what the cut needs. The MVP checkpoint is a mid-branch state, not a release: §VI forbids shipping a list screen without filtering, and the list gets its filter drawer only in US3 (T021). US3 must land before the branch merges.
2. **Next:** US3 (find) and US4 (print), in either order.
3. **Last:** US5 (cancel a draft), the least frequent action.
4. After each story, run its tests and its slice of the quickstart before starting the next.

## Coverage notes (T029, 2026-11-28)

FR-001 through FR-016 each have code and tests (see the coverage table above), and `legacy-actions.md` maps all 18 legacy controller methods (SC-005). The constitution scan of the new screens found no spacing literals, no hand-rolled number or date formatting, and no server prose. Every refusal renders through `AppError.userMessage`, which builds the text from the code. What is not fully covered:

- **Print refusal location (T023).** A refused ticket (`expense_voucher.not_confirmed`) shows its Spanish message inside the shared document preview dialog, not in a banner on the detail screen. `DocumentActions.preview` never throws, and 080 behaves the same. Changing it means changing `lib/core/documents/`, so it was left as is.
- **Live write flow not yet exercised.** The dev tenant's test account holds a stale cash session, which by design blocks create and confirm. So T027's write flow and T028's write steps skipped. Run them once that session is closed and a new one is opened today. Both are covered by unit and widget tests in the meantime.
- **SC-001 (under a minute)** is a timing target with no automated check. It is part of the manual pass (T031).
- **Compact tier cards (T026).** At phone width the list and the detail's lines drop columns, but they don't reflow into the two-row cards the wireframes draw. `DataTableView` has no card mode yet (its own comment says so), and every list in the app behaves this way. Phone layout is verified free of overflow at the largest text size. The card form belongs to a shared `DataTableView` change, not to this feature.

