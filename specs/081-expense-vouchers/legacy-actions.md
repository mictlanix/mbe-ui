# Legacy actions: Expense Vouchers (081)

SC-005: each legacy expense-voucher action is either covered by the new screens or listed as intentionally dropped.

**Sources:**
- `mictlanix/mbe`, `Web/Controllers/Mvc/ExpenseVoucherController.cs` (18 public actions);
- `mbe/docs/specs/05-purchases.md` §5;
- mbe-api's `docs/specs/05-purchases.md` §5.

**On the count of 9:** mictlanix/mbe-roadmap#73 weighs this feature at 9 legacy actions, but the controller has 18 public methods. Nine of them are helpers for the old server-rendered pages: a search post, partial views, a PDF twin, totals, and an autocomplete. These map onto 9 user-facing actions: list, create, edit notes, set cashier, cancel, lines (add, change, remove), confirm, print, view. The table lists all 18, so nothing is lost in the grouping.

| # | Legacy method | What it did | New screen | Covered by |
|---|---|---|---|---|
| 1 | `Index()` | List vouchers | Tickets de gasto list | FR-003, T013 |
| 2 | `Index(Search)` (POST) | Search and paginate the list | List filter drawer and pagination (no free text: the API has no search) | FR-004, T021 |
| 3 | `New()` | Create a voucher in the open session | "Nuevo ticket" (creates the draft at once) | FR-006, T013 |
| 4 | `Edit(id)` | Open a voucher for editing | Detail screen, editable for the creator's own draft | FR-007, T017 |
| 5 | `GetSuggestions(...)` | Autocomplete expense categories | Gasto picker in the line dialog | FR-008, T014 |
| 6 | `SetComment(id, value)` | Edit the notes | "✎ Notas" dialog | FR-007, T015 |
| 7 | `SetCashier(id, value)` | Set another cashier on the voucher | **Dropped.** The button was removed in 2025-08 and mbe-api doesn't build it. The cashier is always the creator. | spec Assumptions |
| 8 | `Cancel(id)` | Cancel a voucher (drafts only) | "Cancelar ticket" | FR-012, T024, T025 |
| 9 | `AddItem(voucher, expense)` | Add a line | "Agregar gasto" dialog | FR-008, T014 |
| 10 | `Item(id)` | Render a line (partial view) | Lines table row | T017 |
| 11 | `RemoveItem(id)` | Remove a line | Line 🗑 and its prompt | FR-007, T016, T017 |
| 12 | `SetItemAmount(id, value)` | Change a line's amount | Line ✎ (Editar gasto dialog) | FR-008, T014 |
| 13 | `SetItemComment(id, value)` | Change a line's note | Line ✎ (Editar gasto dialog) | FR-008, T014 |
| 14 | `Confirm(id)` | Confirm into the session | "Confirmar" | FR-010, T016, T017 |
| 15 | `Totals(id)` | Render the totals (partial view) | Totals band | FR-009, T017 |
| 16 | `Print(id)` | Print the ticket | "Imprimir" (server PDF preview) | FR-015, T022, T023 |
| 17 | `View(id)` | Read-only view | Detail screen, read-only by state, rights or ownership | FR-011, FR-014, T017 |
| 18 | `Pdf(id)` | The ticket as PDF | Same server PDF as Print | FR-015, T022 |

**New, not in the legacy system:** voiding a confirmed voucher with a reason while its session is open (FR-013, T019, T020). The legacy system could never void a confirmed voucher (mbe-api spec 032).
