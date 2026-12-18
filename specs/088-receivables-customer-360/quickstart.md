# Quickstart: Receivables analytics and Cliente 360 (spec 088)

## Accounts

| Account | Env prefix | Rights | Use |
|---|---|---|---|
| admin | `MBE_POS_*` | all | figures, drill-down, export, every section |
| `qa083` | `MBE_QA083_*` | 18 plus payments, branch 51, no 7 | scoped figures, no taps, Cliente 360 without sales |
| `qa085sales` | `MBE_QA085SALES_*` | sales family only | Cliente 360 without aging, credit or collection reports |
| `qanoaccess` | `MBE_TEST_*` | none | menus and links absent |

## Step 0: the server's figures

As admin:
1. `POST /analytics/query` with `dso`, `cei`, `due_in_period`, `due_collected` and `credit_sales` for the last complete month, with `comparison: previous_period`. Repeat for Sep 1–Nov 30, 2026, which gave DSO 66.5 and CEI 0.6152 on 2026-12-18.
2. `POST /analytics/detail` with kind `receivables`, today, a customer with a balance (10135 on dev), unflagged and with `overdue`. Note `sums.amount`.
3. `GET /analytics/customers/10135` for the last 12 months.
4. Receivables by `customer` × `aging_bucket` at the last month-end.

## Automated

- **Unit and widget tests**, without the `.env` defines:

  ```sh
  flutter test test/unit/features/accounts test/widget/features/accounts test/unit/features/analytics test/widget/features/analytics test/widget/features/catalog
  ```

- **Live test**, on its own:

  ```sh
  flutter test test/integration/receivables_customer360_live_test.dart --dart-define-from-file=.env.settings --dart-define-from-file=.env
  ```

- **macOS device test:**

  ```sh
  caffeinate -dims flutter test integration_test/receivables_customer360_quickstart_test.dart -d macos --dart-define-from-file=.env.settings --dart-define-from-file=.env
  ```

## Manual walkthrough (desktop, web, phone)

1. **Cuentas por cobrar as admin:**
   - DSO, CEI and the three collection amounts equal step 0.1 for the default period;
   - changing the period to Sep–Nov ("Últimos 3 meses" on a December date) equals the second figure.
2. **Taps:**
   - 10135's 90+ cell opens a list whose Saldo equals the cell;
   - the Vencido tile opens the overdue orders, whose Saldo equals the tile (SC-002).
3. **Export:** Exportar… gives the open orders file.
4. **Without 7**, as `qa083`: the cells are plain, the tiles don't tap, and there's no Exportar…. Figures are branch 51's only.
5. **Cliente 360:**
   - reach it from the 360 column, the account's button, the customer record's "Ver análisis", Explorar's customer label, and Reportes;
   - its figures equal step 0.3;
   - the aging rows are in order, with all five shown.
6. **Cliente 360 by right:**
   - as `qa083`: aging and credit only, with the company-wide note;
   - as `qa085sales`: sales and top products only.
7. **Reportes › Clientes y cobranza:**
   - each of the five opens its target;
   - Cartera al cierre de mes shows the month-end used;
   - a 2025 end shows the note.
8. **Explorar:** `receivable_overdue` by customer; tapping a cell reconciles. Ranges are in order and named.
9. **Phone and largest text:** steps 1, 2 and 5. The KPI row pages, the tables scroll inside themselves, and nothing clips.
