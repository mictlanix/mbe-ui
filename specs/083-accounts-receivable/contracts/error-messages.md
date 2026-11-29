# Contract: Error messages

Each new entry goes in `lib/core/errors/localize_problem.dart`, in both the `localizedErrorCodes` set and the `localizeProblem` switch. Its `.arb` key is named `apiError<Domain><Code>` (§III). `test/unit/core/errors/catalog_coverage_test.dart` checks that each one is present.

The four email codes become reachable from a UI route here (`POST /accounts-receivable/{}/statement/email`). Their rows in `specs/058-localized-api-errors/contracts/code-scope.tsv` flip from `OUT` to `IN`, with that example route. The test's `expect(checked, 238)` becomes 242. The three codes with params also join `needParams`.

## Codes that are new to the UI (all 422)

| Code | Params | Key | es | en |
|---|---|---|---|---|
| `email.no_recipients` | — | `apiErrorEmailNoRecipients` | Elige al menos un contacto o escribe un correo. | Choose at least one contact or type an address. |
| `email.too_many_recipients` | `max: int` | `apiErrorEmailTooManyRecipients` | Puedes enviar a {max} destinatarios como máximo. | You can send to at most {max} recipients. |
| `email.contact_not_of_party` | `contact_id: int` | `apiErrorEmailContactNotOfParty` | Uno de los contactos elegidos ya no pertenece a este cliente. Vuelve a abrir el envío. | One of the chosen contacts no longer belongs to this customer. Open the dialog again. |
| `email.contact_no_address` | `contact_id: int` | `apiErrorEmailContactNoAddress` | Uno de los contactos elegidos ya no tiene correo. Vuelve a abrir el envío. | One of the chosen contacts no longer has an email address. Open the dialog again. |

The client already refuses the first two before sending (data-model). The server texts cover a race or a bypass. The two contact codes mean the customer's contacts changed while the dialog was open. `contact_id` isn't shown, because a bare id means nothing to the user (§III).

## New resource label

`facility.other_facility` from `GET /accounts-receivable` names `resource: 'receivable'`:

| Resource | Label key (count) | Gender key | es | en |
|---|---|---|---|---|
| `receivable` | `apiResourceReceivable` | `apiResourceGenderReceivable` = feminine | cuenta por cobrar / cuentas por cobrar | receivable / receivables |

The message reads "Esta cuenta por cobrar pertenece a otra sucursal, y no tienes acceso a otras sucursales." It also adds a `resource	receivable		facility.other_facility	IN	GET /accounts-receivable` row to `code-scope.tsv`.

## Already mapped and reached here

- **Statement email**: `email.not_configured` (503) and `email.send_failed` (502). The dialog keeps the recipients for a retry (US4 #6).
- **Apply** (through spec 059's `PaymentEditor`):
  - `payment.exceeds_order_balance`, `payment.exceeds_unapplied`, `payment.order_settled`;
  - `payment.currency_mismatch`, `payment.customer_mismatch`;
  - `payment.order_cancelled`, `payment.order_not_completed`;
  - `payment.already_applied`.
- **Facility**: `facility.other_facility` (403) on the summary, the account and the apply.
- **Records**: `resource.not_found` (404) on the account, with resource `customer`.

## Screen-side texts (not server codes)

| Key | es | en | Where |
|---|---|---|---|
| `receivablesScopeAll` | Todas las sucursales | All facilities | Summary scope banner |
| `receivablesScopeFacility` | Sucursal {name} | Facility {name} | Summary scope banner |
| `receivablesScopeNoteScoped` | Uso, disponible y el estado de cuenta consideran todas las sucursales. | Utilization, available credit and the statement include every facility. | Account banner, email dialog (FR-010, FR-016) |
| `receivablesEmpty` | No hay cuentas por cobrar abiertas. | There are no open receivables. | Summary |
| `receivablesNoOpenOrders` | Este cliente no tiene pedidos abiertos en tu alcance. | This customer has no open orders in your scope. | Account |
| `receivablesNoPayments` | Sin pagos por aplicar. | No payments to apply. | Account |
| `receivablesNoLimit` | Sin límite | No limit | Uso, Disponible |
| `receivablesOverLimit` | Sobre el límite | Over the limit | Uso cell's semantics label |
| `statementEmailNoContacts` | Este cliente no tiene contactos con correo. | This customer has no contacts with an email address. | Email dialog |
| `statementEmailContactsUnavailable` | No tienes acceso a los contactos del cliente; escribe el correo. | You can't see the customer's contacts; type the address. | Email dialog, without Customers read |
| `statementEmailSent` | Enviado a {recipients} · {time} | Sent to {recipients} · {time} | SnackBar (US4 #5) |

The filtered-empty, clear-filters and retry texts are the shared list strings (`filteredEmptyTitle`, `clearFiltersButton`, `retryButton`), not new keys. The apply-dialog validation texts are listed in [data-model.md](../data-model.md#validation-apply-amount-fr-012).
