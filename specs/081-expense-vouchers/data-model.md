# Data Model: Expense Vouchers (Tickets de gasto)

**Spec**: [spec.md](spec.md) | **Research**: [research.md](research.md)

Client-side entities (freezed) mapped from the generated `ExpenseVoucher*` models. Nothing is stored locally (§VII).

## Entities

### ExpenseVoucherState

| Value | From the server | Label (es) |
|---|---|---|
| `draft` | `status = draft` | Borrador |
| `confirmed` | `status = completed` | Confirmado |
| `cancelled` | `status = cancelled`, `voided = false` | Cancelado |
| `voided` | `status = cancelled`, `voided = true` | Anulado |

### ExpenseVoucherSummary (list row)

| Field | Type | From | Notes |
|---|---|---|---|
| `id` | int | `expense_voucher_id` | The voucher number. Global, with no serial |
| `state` | ExpenseVoucherState | `status` + `voided` | R4 |
| `facilityId` | int | `facility` | Named through `facilityDisplayNameProvider` |
| `cashSessionId` | int | `cash_session` | |
| `creatorId` | int | `creator` | An employee id |
| `creatorName` | String? | `creator_name` | `#<id>` when null |
| `date` | DateTime | `date` | Creation time, then confirmation time |
| `comment` | String? | `comment` | `''` reads as null |
| `total` | Decimal | `total` | Money, 2 decimals |
| `lineCount` | int | `line_count` | |

### ExpenseVoucher (detail)

The summary's fields plus `lines: List<ExpenseVoucherLine>`.

### ExpenseVoucherLine

| Field | Type | From | Validation (client, before sending) |
|---|---|---|---|
| `id` | int | `expense_voucher_detail_id` | |
| `expenseId` | int | `expense` | Required. Picked from Expenses (81) |
| `expenseName` | String? | `expense_name` | `#<id>` when null |
| `amount` | Decimal | `amount` | Above 0, at most 2 decimals (`validateVoucherAmount`) |
| `comment` | String? | `comment` | At most 500 characters. `''` reads as null |

### ExpenseVoucherPage

`items: List<ExpenseVoucherSummary>`, `total: int` (for `CatalogPagination`).

### Reused, not new

- `CashSession` (`sales/domain/entities/cash_session.dart`): `cashSessionId`, `cashDrawerName`, `end`. The voucher's session is **closed** when `end != null`.
- `CurrentSession` (`sales/domain/entities/current_session.dart`): the caller's session. It is **valid** only when `state == open`. A stale session blocks create and confirm (R5).
- `Expense` (`catalog/domain/entities/expense.dart`): `expenseId`, `name`, `comment`.

## Filters

### ExpenseVouchersFilter (URL query via `ListQuery`)

| Field | Facet | Sent as | Notes |
|---|---|---|---|
| `mine` | `mine=true` | `creator = signed-in employeeId` | Default absent = Todos. Cleared when `creator` is set |
| `creator` | `creator=<id>` | `creator` | Picker shown only with Read on Employees (6). Clears `mine` |
| `status` | `status=draft\|completed\|cancelled` | `status` | "Cancelado/Anulado" = `cancelled` |
| `facility` | `facility=<id>` | `facility` | Administrators only. Ignored for anyone else |
| `from`, `to` | dates | `from`, `to` | A half-open or reversed range is dropped (080 helper) |
| page | `page` | `skip`, `limit` 20 | |

The filters-button badge counts `mine`/`creator` (as one), `status`, `facility` and the date range.

## State transitions

```text
            create (valid session)
                    │
                    ▼
               ┌─────────┐  cancel (creator)         ┌───────────┐
               │  draft  │──────────────────────────▶│ cancelled │
               └─────────┘                           └───────────┘
                    │ confirm (creator, valid session, total > 0)
                    │ → moves into the caller's current session
                    ▼
              ┌───────────┐  void (Delete on 82, reason,  ┌────────┐
              │ confirmed │  voucher's session open)      │ voided │
              └───────────┘──────────────────────────────▶└────────┘
                    │ session closes
                    ▼
              read-only for good (print only)
```

## Action availability

`isCreator` = `voucher.creatorId == signed-in employeeId`. `sessionValid` = the caller's `CurrentSession.isValid`. `voucherSessionOpen` = the voucher's session has `end == null`. When the session read failed, `voucherSessionOpen` is treated as unknown → true (R6).

| Action | Where | Shown when | Enabled when |
|---|---|---|---|
| Nuevo ticket | list filter row | Create on 82 | `sessionValid`. Otherwise an `InfoBanner` explains, with a link to the stale session if there is one |
| Notas (✎), Agregar gasto, line ✎ 🗑 | detail | `draft` ∧ `isCreator` ∧ Update on 82 | Agregar gasto also needs Read on 81 |
| Confirmar | detail action area | `draft` ∧ `isCreator` ∧ Update on 82 ∧ `sessionValid` | total > 0 |
| Cancelar ticket | detail action area | `draft` ∧ `isCreator` ∧ Update on 82 | always |
| Anular ticket | detail action area | `confirmed` ∧ `voucherSessionOpen` ∧ Delete on 82 | always (the dialog needs a reason) |
| Imprimir | detail action area | `confirmed` ∧ `canOpenDocument(expenseVoucher)` | always |

A banner on an own draft:
- **No valid session**: "Abre una sesión de caja para confirmar este ticket", with the stale-session link when stale.
- **Valid session, different from the draft's**: "Al confirmarlo pasará a tu sesión actual N".
