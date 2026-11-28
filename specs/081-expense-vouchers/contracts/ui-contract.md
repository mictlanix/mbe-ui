# Contract: UI

Layout as in [wireframes.md](../wireframes.md). Rights are listed in [data-model.md § Action availability](../data-model.md#action-availability).

## Routes and navigation

| Route | Screen | Shell | Gate |
|---|---|---|---|
| `/sales/expense-vouchers` (`expenseVouchersPath`) | `ExpenseVouchersListScreen(query: ListQuery.fromUri(...))` | branch `NavBranch.expenseVouchers = 42` | Read on `SystemObject.expenseTicket` |
| `/sales/expense-vouchers/:voucherId` | `ExpenseVoucherDetailScreen(voucherId:)` | top-level, outside the shell | same, through `_routeGate`'s prefix clause |

Nav: `NavDestination(id: 'expense-vouchers', label: 'Tickets de gasto', route: expenseVouchersPath, branchIndex: 42, gate: Read on 82)` goes in the `operation` group right after `cash-sessions`. The icon is a receipt-style outlined/filled pair from Material icons.

## List screen

- `CatalogFilterBar` with no search slot. It holds the badged filters button and "Nuevo ticket" (Create on 82). Below it is an `InfoBanner` when the caller's session is missing or stale (R5).
- The filter drawer (`showCatalogFilterSheet`) has, in order:
  - Mostrar (Mis tickets / Todos);
  - Estado (Borrador, Confirmado, Cancelado/Anulado);
  - Creó (`CatalogEntityPicker<EmployeeListItem>`, Read on 6);
  - Fecha (`DateRangeFilterChip`);
  - Sucursal (`CatalogEntityPicker` over facilities, administrators only).
- `DataTableView` columns: Número (`RecordIdText`), Fecha, Creó, Estado (`ExpenseVoucherStatusChip`), Sucursal (administrators only), Partidas, Total (never truncated). Rows have no icons, and a row tap goes to the detail.
- `CatalogPagination`, 20 a page. `CatalogListStateView` covers loading, empty, filtered-empty and error.
- Compact tier: two-line rows (number · creator / chip + total).

## Detail screen

- AppBar: "Ticket de gasto N", back, and no actions.
- Header (`FactStripRow`s in a `ResponsiveFormGrid`): Estado chip, Creó, Fecha, Sesión N · drawer name, "(cerrada)" when closed, and Sucursal for administrators. Notes follow, with "✎ Notas" when editable.
- Banners (`InfoBanner`): no valid session, stale session, or a draft from another session (data-model).
- Lines: `DataTableView` with Gasto, Nota and Importe, plus ✎ 🗑 when editable. Empty draft: "Agrega al menos un gasto para poder confirmar el ticket."
- Totals band: Total, in every state.
- Action area (`Wrap`): on the left, a warning-styled Cancelar ticket or Anular ticket. On the right, Agregar gasto, then Confirmar (filled, last), or Imprimir.
- Refusals: `FormErrorBanner` at the top. The voucher and its session reload afterwards.
- Load 404/403: the shared not-found state with a back link.

## Dialogs (`ResponsiveDialog`)

| Dialog | Fields | Result |
|---|---|---|
| Agregar gasto / Editar gasto (`ExpenseLineDialog`) | Gasto*, Importe*, Nota (500) | `addLine` / `updateLine` |
| Notas del ticket | Notas (500) | `updateNotes` |
| ¿Eliminar gasto? | — | `removeLine` |
| ¿Confirmar ticket N? | — (line count, total, target session, move notice) | `confirm` → SnackBar "Ticket confirmado" |
| Cancelar ticket N | — | `cancel` |
| Anular ticket N | Motivo* (1–500) | `voidVoucher` → SnackBar "Ticket anulado" |

A refusal inside a dialog shows in its `FormErrorBanner`, and the dialog keeps its input.

## Shared changes

- `lib/core/documents/domain/document_kind.dart`: `expenseVoucher(SystemObject.expenseTicket)`, fallback `ticket-gasto-<8-digit id>.pdf`.
- `lib/core/documents/data/document_source_impl.dart`: an `ExpenseVouchersApi` field and the print arm.
- `lib/core/navigation/nav_destinations.dart`, `lib/app/router/app_router.dart`: the branch, the detail route and the gate clause.
- `lib/core/errors/localize_problem.dart` and `lib/l10n/app_{es,en}.arb`: [error-messages.md](error-messages.md) and the screen strings.
