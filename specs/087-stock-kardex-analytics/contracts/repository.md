# Contract: repositories and providers (spec 087)

## Stock

`StockAnalyticsRepository` lives in `lib/features/inventory/domain/repositories/`. Its implementation is in `data/` and goes through `AnalyticsApi`.

| Method | Calls | Returns |
|---|---|---|
| `list(StockAnalyticsQuery, today)` | `POST /analytics/detail` with kind `stock` | `StockPage` |
| `count(StockAnalyticsQuery, StockView, today)` | the same, with `limit 1` | `int` (`total`) |
| `kpis(StockAnalyticsQuery, {required int? facilityForTurnover}, today)` | `POST /analytics/query`, once for all warehouses or twice for one warehouse (see data-model StockKpis) | `StockKpis` |

**Errors:** a `DioException` is mapped through the existing problem mapper to `AppError` with `code`, as 085 does.

**Providers** (riverpod generator):
- `stockPageProvider(StockAnalyticsQuery)`: autoDispose.
- `stockViewCountsProvider(StockAnalyticsQuery)`: keyed on the warehouse, day and product only, so changing the view or page doesn't ask again.
- `stockKpisProvider(StockAnalyticsQuery)`: keyed on the warehouse and day. It isn't built without cost.

071's `stockListControllerProvider`, `StockRepository.list` and their tests are removed. `StockRepository.product` and the product stock view stay as they are.

## Kardex

`KardexRepository.read` is replaced by:

| Method | Calls | Returns |
|---|---|---|
| `page(KardexAnalyticsSelection, {skip, limit = 50})` | `GET /analytics/kardex` | `KardexPage` |
| `totals(KardexAnalyticsSelection)` | `POST /analytics/detail` with kind `movements`, filters `product` and `warehouse`, `limit 1` | `KardexTotals` |

**Providers:**
- `kardexPageProvider(KardexAnalyticsSelection)`: autoDispose; the selection carries the page.
- `kardexTotalsProvider(selection without page)`.

## Export

`ExportSource` (086) gains `KardexExportSource(AnalyticsKardexRequest)`:
- `toRequest(format)` sets `..kardex`;
- the file name is `kardex-<code>-<from>-<to>.<ext>`.

Existencias exports `DetailExportSource` from the list's `DetailQuery` equivalent. The detail export includes `value` only with cost, server-side.

## Errors to localize

All are already localized; `code-scope.tsv` gains the routes.

| Code | Route | Where it shows |
|---|---|---|
| `analytics.before_history` | detail (stock), kardex | the history message with `{earliest}` |
| `kardex.range_reversed` | kardex | caught before asking (the `reversed` state); the server's message is the fallback |
| `facility.other_facility` | kardex, detail | `ErrorBanner` |
| `auth.forbidden` | all | `ErrorBanner` |

## Fakes and fixtures

- `test/unit/features/inventory/`:
  - `fake_stock_analytics_repository.dart`;
  - `stock_analytics_fixtures.dart`: items with and without cost, a past day, each flag;
  - `kardex_fixtures.dart`, updated to the analytics response shape.
- `test/unit/features/analytics/fake_analytics_repository.dart` keeps working for the movements detail and Explorar.
