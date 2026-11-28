# Contract: Error messages

New entries in `lib/core/errors/localize_problem.dart`: each goes in the `localizedErrorCodes` set and the `localizeProblem` switch, with `.arb` keys named `apiError<Domain><Code>` (§III).

| Code | Key | es | en |
|---|---|---|---|
| `expense_voucher.not_cashier` | `apiErrorExpenseVoucherNotCashier` | Solo quien hizo el ticket de gasto puede cambiarlo. | Only the cashier who made this expense voucher can change it. |
| `expense_voucher.not_confirmed` | `apiErrorExpenseVoucherNotConfirmed` | El ticket de gasto no está confirmado. | The expense voucher is not confirmed. |
| `expense_voucher.total_not_positive` | `apiErrorExpenseVoucherTotalNotPositive` | El total del ticket debe ser mayor que cero. | The voucher total must be above zero. |
| `expense_voucher.unknown_category` | `apiErrorExpenseVoucherUnknownCategory` | El gasto elegido ya no existe. | The chosen expense category no longer exists. |

Already mapped and reached by this feature: `cash_session.not_open`, `cash_session.closed`, `document.not_editable`, `lock.busy`, and the facility 403.

## Screen-side messages (not server codes)

| Where | es |
|---|---|
| List banner, no valid session | Abre una sesión de caja para registrar tickets de gasto. |
| List and detail banner, stale session | Tu sesión de caja N es de un día anterior. Ciérrala para registrar tickets de gasto. [Ver sesión] |
| Detail banner, own draft, no valid session | Abre una sesión de caja para confirmar este ticket. |
| Detail banner, draft from another session | Al confirmarlo pasará a tu sesión actual N. |
| Line dialog, amount invalid | Escribe un importe mayor que cero, con hasta 2 decimales. |
| Agregar gasto disabled | No hay gastos en el catálogo. / No tienes acceso al catálogo de gastos. |
| Confirmar disabled (tooltip) | Agrega al menos un gasto con importe mayor que cero. |
