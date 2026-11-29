# Contract: Repository

`lib/features/accounts/domain/repositories/receivables_repository.dart`, implemented in `lib/features/accounts/data/receivables_repository_impl.dart` over the generated `AccountsReceivableApi`. Every method maps `DioException` to `AppError` through the shared mapper (§III).

| Method | Endpoint | Generated call | Returns |
|---|---|---|---|
| `list({AccountsSort sort, bool overdueOnly, int? partyId, int? salesAgentId, int? facilityId, int skip, int limit})` | `GET /accounts-receivable` | `listAccountsReceivableApiV1AccountsReceivableGet(party, overdue, facility, salesAgent, sort, skip, limit)` | `ReceivablesPage` |
| `account({required int customerId})` | `GET /accounts-receivable/{customer_id}` | `getAccountReceivableApiV1AccountsReceivableCustomerIdGet(customerId)` | `PartyAccount` |
| `emailStatement({required int customerId, required List<int> contactIds, required List<String> to})` | `POST /accounts-receivable/{customer_id}/statement/email` | `emailStatementApiV1AccountsReceivableCustomerIdStatementEmailPost(StatementEmailRequest(contacts, to))` | `StatementEmailReceipt` |

- **`overdueOnly`**: sent as `overdue: true` only when it is set. Otherwise the parameter is omitted (server default `false` = all).
- **`limit`**: clamped to 200 by the caller.
- **`facilityId`**: for a scoped user the controller always passes their own (R6). The repository passes through what it is given.
- **`account` has no facility parameter**: the generated detail call takes only `customerId`. The server scopes it to the caller, so wide users always see every facility there (R6).

## Statement PDF

The statement PDF is not on this repository. It goes through the shared document path (spec 044):

- **Kind**: `DocumentKind.customerStatement(SystemObject.accountsReceivable)` in `lib/core/documents/domain/document_kind.dart`, with `DocumentRef(kind: customerStatement, recordId: customerId, title: 'Estado de cuenta · {name}')`.
- **Fetch**: `DocumentSourceImpl` fetches it with `dio.get<Uint8List>('/api/v1/accounts-receivable/{id}/statement', options: Options(responseType: ResponseType.bytes))`, because the generated method is typed `JsonObject` (R13). Then it runs the same `_looksLikePdf` and `_filenameFrom` checks.
- **Fallback filename**: `estado-de-cuenta-{id}.pdf`.

## Apply

Apply is not on this repository either. It goes through spec 059's `paymentEditorProvider.notifier.apply(paymentId:, saleId:, amount:)` (`POST /customer-payments/{id}/applications`).

## Providers

| Provider | Kind | Keyed by | Notes |
|---|---|---|---|
| `receivablesRepositoryProvider` | `Provider` | — | Over the shared `Dio` |
| `receivablesSummaryControllerProvider` | `@riverpod` autoDispose `AsyncNotifier` | `AccountsFilter`, page | One call per page; holds `ReceivablesPage` |
| `receivableAccountProvider` | `@riverpod` autoDispose `FutureProvider.family` | `customerId` | `PartyAccount` |
| `receivablesActionsProvider` | `@Riverpod(keepAlive: true)` | — | `apply(...)` → `AppError?`: calls `PaymentEditor.apply`, then invalidates the two above |
| `accountsScopeProvider` | `Provider` | — | `wide` or `scoped(facilityId)` from rights (R6) |
| `orderSalespersonNameProvider` | `FutureProvider.family` | employee id | `employeeDisplayNameProvider` behind the Employees-read gate (R8) |

## Shared email (core)

`lib/core/email/` (R15):

| Unit | Role |
|---|---|
| `recipients.dart` | `RecipientChip` (address, owner, origin, contactId?), `RecipientOrigin`, `isPlausibleEmail`, `emailMaxRecipients` |
| `email_recipients_controller.dart` | `@riverpod` autoDispose, keyed by dialog instance: chips, selected, sending, failure. It has `seed(contacts)`, `addTyped`, `toggle`, and `send(callback)` |
| `email_recipients_dialog.dart` | `showEmailRecipientsDialog(context, {title, contactsState, contacts, notice, send})` → `EmailReceipt?` |

`send` gets the picked contact ids and the picked typed addresses separately, so the statement call can fill `contacts` and `to`.
