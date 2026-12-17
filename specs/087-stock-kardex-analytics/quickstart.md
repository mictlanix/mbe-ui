# Quickstart: Stock and kardex analytics (spec 087)

## Accounts

| Account | Env prefix | Rights | Use |
|---|---|---|---|
| admin | `MBE_POS_*` | all, cost | figures, value, every chip, reports |
| `qa071s` | `MBE_QA071S_*` | 67, branch-scoped, no cost | Existencias without cost; own branch only |
| `qa071k` | `MBE_QA071K_*` | 32, branch-scoped, no cost | Kardex without cost |
| `qanoaccess` | `MBE_TEST_*` | none | menus absent |

## Step 0: the server's figures

As admin, for warehouse 7 today:
- `POST /analytics/detail` with `{kind: "stock", start: T, end: T, filters: [{dimension: "warehouse", values: ["7"]}], limit: 50}`, with and without each flag;
- `POST /analytics/query` with the KPI measures of data-model StockKpis;
- `GET /analytics/kardex` for a product with movements over the last year;
- the `movements` detail with that product and warehouse.

On 2026-12-17 the stock list had 6,963 pairs, a value of 6,159,998.60, and these flag totals:
- stock_out 57;
- below_reorder 79;
- dead 4,468;
- slow 383;
- uncosted 283.

## Automated

- **Unit and widget tests**, without the `.env` defines:

  ```sh
  flutter test test/unit/features/inventory test/widget/features/inventory test/unit/features/analytics test/widget/features/analytics
  ```

- **Live test**, on its own:

  ```sh
  flutter test test/integration/stock_kardex_live_test.dart --dart-define-from-file=.env.settings --dart-define-from-file=.env
  ```

- **macOS device test:**

  ```sh
  caffeinate -dims flutter test integration_test/stock_kardex_quickstart_test.dart -d macos --dart-define-from-file=.env.settings --dart-define-from-file=.env
  ```

## Manual walkthrough (desktop, web, phone)

1. **Existencias as admin**, warehouse 7, today:
   - the columns, the KPIs, the scope line and the total row equal step 0;
   - "Todos los almacenes" adds Almacén.
2. **Chips:** each count equals its flag's total. Por reabastecer shows Sugerido on every row and "N por pedir". Agotados reads "Agotado".
3. **Al día**:
   - set 2025-06-30: Apartado and Disponible read "—";
   - set 2025-02-01: the history message, with no list.
4. **Without cost**, as `qa071s`: no Valor, no KPI row, no Sin costo chip, no Parámetros link. Only own-branch warehouses.
5. **Product picker:** choosing a product limits the list. "Todos los almacenes" with a product lists each warehouse.
6. **Kardex** over a year as admin:
   - the cards equal step 0;
   - page 2's first balance continues page 1's last;
   - Saldo valor shows, and the current unit cost card shows;
   - as `qa071k`, quantities only.
7. **Kardex limits:** a 2-year range is accepted; a start before 2025-02-07 shows the history message.
8. **Documento links** open the document, as in 071.
9. **Reportes › Inventario:**
   - each of the eight opens its target;
   - Por reabastecer is two taps from Reportes (SC-003);
   - Resumen de movimientos shows named movement types.
10. **Explorar:** units in by warehouse, Sin movimiento by warehouse: tapping a cell opens a list whose sums equal the cell (SC-007).
11. **Export:** Existencias and Kardex to XLSX; the files hold the rows (and value only as admin).
12. **Phone and largest text:** steps 1, 2 and 6. The chips scroll, the KPIs wrap, the tables scroll inside themselves, and nothing clips.
