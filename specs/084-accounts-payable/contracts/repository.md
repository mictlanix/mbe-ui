# Contract: Repository and providers (084)

## `PayablesRepository` (`features/accounts/domain/repositories/payables_repository.dart`)

| Method | Endpoint (generated `AccountsPayableApi`) | Returns |
|---|---|---|
| `list({required AccountsSort sort, required bool overdueOnly, int? partyId, required int skip, required int limit})` | `listAccountsPayableApiV1AccountsPayableGet(party, overdue, sort: sort.name, skip, limit)` | `AccountsPage` (via `mapPage`, with `cutoff`) |
| `account({required int supplierId})` | `getAccountPayableApiV1AccountsPayableSupplierIdGet(supplierId)` | `PartyAccount` (via `mapAccount`) |
| `emailStatement({required int supplierId, required List<int> contactIds, required List<String> to})` | `emailStatement…AccountsPayableSupplierIdStatementEmailPost(StatementEmailRequest(contacts, to))` | `StatementEmailReceipt` |

The implementation is `PayablesRepositoryImpl` (`data/payables_repository_impl.dart`), exposed as `payablesRepositoryProvider` (keepAlive). `DioException` maps to `AppError` the same way as in `ReceivablesRepositoryImpl`, and a 404 on `account` maps to `AppError.notFound`.

The statement PDF is not here. It's `DocumentKind.supplierStatement` through the shared document source, fetched as raw bytes from `/api/v1/accounts-payable/{supplierId}/statement` until mbe-api#364 is fixed and the client regenerated.

## Providers (`presentation/payables/`)

| Provider | Kind | Notes |
|---|---|---|
| `payablesSummaryControllerProvider(AccountsFilter)` | autoDispose family, `AsyncValue<AccountsPage>` | sends `partyId`, `overdueOnly`, `sort`, `skip = pageIndex × 50`, `limit = 50` |
| `payableAccountProvider(int supplierId)` | autoDispose family, `Future<PartyAccount>` | |
| `payablesActionsProvider` | keepAlive notifier | `apply({paymentId, orderId, supplierId, amount}) → Future<AppError?>`: calls `supplierPaymentActionsProvider.notifier.apply(paymentId, [(orderId: orderId, amount: amount)], supplierId: supplierId)`, then invalidates `payableAccountProvider(supplierId)` and `payablesSummaryControllerProvider` |

## Reused

- `party_account_mapper.dart`: everything, with `mapPage` extended.
- `supplierRepositoryProvider.get(supplierId:)`: the email contacts. `supplierRepositoryProvider.list…`: the facet picker, as on Pagos a proveedores.
- `SupplierPaymentActions.apply` (082): the write and its supplier-side invalidations.
- `localizeSupplierPaymentProblem` (082): refusal text in the apply dialog.
